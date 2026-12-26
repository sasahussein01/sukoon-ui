// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v24 — live activities you can share, icons you can ship,
/// and a bundle merge you can verify.
///
///  * **Everyday live activities** — [SukoonDeliveryLive] (order stages,
///    ETA countdown, courier), [SukoonWorkoutLive] (heart-rate zones,
///    elapsed, calories, pause), [SukoonCookingTimerLive] (multi-step
///    timers, next step). Each model knows its progress and urgency,
///    renders as a black island pill or expanded card, and shares via
///    [SukoonLiveShareLink]: a deep link carrying a checksummed,
///    expiring payload that parses back losslessly.
///  * **Real PNG icons** — [SukoonPngIconGenerator] is a pure-Dart PNG
///    encoder (CRC32 + stored zlib blocks, no `dart:io`) drawing the
///    petal + gold-seed mark pixel by pixel at 48/72/96/144/192/512/
///    1024 (or any size), with Android mipmap + iOS AppIcon manifest
///    JSON from [SukoonPngIconManifest]. Stored blocks are valid
///    everywhere but uncompressed (~4.2 MB at 1024px) — optimize the
///    bytes before shipping if size matters; the pixels are final.
///  * **Manifest merge check** — [SukoonManifestMergeChecker] reads an
///    existing `AndroidManifest.xml` / `Info.plist` as text (regex, no
///    XML package) and reports what the v23 bundle still needs:
///    missing permissions/services/meta-data/keys, conflicts and
///    duplicates, in Arabic, each with a paste-ready fix snippet.
///
/// Honesty: the live models are the in-app mirror; real iOS Live
/// Activities / Android ongoing notifications are owned by the OS.
/// Share links carry a snapshot, not a live socket. Demo data is
/// simulated. Calm frosted glass, black island, petal corners, one
/// gold seed, Arabic RTL first, **no glow anywhere**.
library;

import 'dart:convert';
import 'dart:math' show atan2, max, min, pi, sqrt;
import 'dart:typed_data';

import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';

import '../v23/sukoon_system_bundle_v23.dart';

/// Version stamp for v24 live/bundle artifacts.
const String sukoonLiveBundleVersion = '24.0.0';

// Shared chrome (file-local, mirrors the v20–v23 palette) --------------------

const Color _gold = Color(0xFFC9A86A);
const Color _deep = Color(0xFF3E5C48);
const Color _sage = Color(0xFF9DB8A4);
const Color _clay = Color(0xFF8C4A3C);
const Color _island = Color(0xFF0B0F0C);
const Color _ivory = Color(0xFFF4F1E6);
const List<String> _fontFallback = <String>[
  'packages/sukoon_ui/SukoonArabic', 'SukoonArabic',
];

TextStyle _style(double size, FontWeight w, Color c, {double height = 1.35}) =>
    TextStyle(fontFamilyFallback: _fontFallback, fontSize: size,
        fontWeight: w, color: c, height: height);

/// Petal corner: three generous corners, one quiet small corner.
BorderRadius _petal(double r) => BorderRadius.only(
      topRight: Radius.circular(r), topLeft: Radius.circular(r),
      bottomLeft: Radius.circular(r),
      bottomRight: Radius.circular(r * 0.32));

String _fmtClock(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// «12:40» under an hour, «1:05:20» beyond; past-deadline gets «+».
String _fmtDuration(Duration d, {bool overduePlus = false}) {
  final Duration a = d.isNegative ? -d : d;
  final String mm = (a.inMinutes % 60).toString().padLeft(2, '0');
  final String ss = (a.inSeconds % 60).toString().padLeft(2, '0');
  final String core = a.inHours > 0 ? '${a.inHours}:$mm:$ss' : '$mm:$ss';
  if (!d.isNegative) return core;
  return overduePlus ? '+$core' : '-$core';
}

/// Friendly Arabic ETA: «خلال 14 دقيقة», «وصل تقريبًا», «متأخر 6 دقائق».
String _fmtEtaAr(Duration remaining) {
  if (remaining <= const Duration(seconds: -60)) {
    return 'متأخر ${-remaining.inMinutes} دقيقة';
  }
  if (remaining <= const Duration(seconds: 60)) return 'وصل تقريبًا';
  final int minutes = remaining.inMinutes;
  if (minutes < 60) return 'خلال $minutes دقيقة';
  final int hours = minutes ~/ 60, rest = minutes % 60;
  final String hourWord = hours == 1 ? 'ساعة' : '$hours ساعات';
  return rest == 0 ? 'خلال $hourWord' : 'خلال $hourWord و$rest دقيقة';
}

// Tiny JSON readers shared by every model's fromJson.
String _jStr(Map<String, Object?> j, String k, [String fallback = '']) =>
    (j[k] as String?) ?? fallback;
int? _jInt(Map<String, Object?> j, String k) => (j[k] as num?)?.toInt();
DateTime _jDate(Map<String, Object?> j, String k) =>
    DateTime.tryParse(_jStr(j, k)) ?? DateTime.fromMillisecondsSinceEpoch(0);

class _SeedDot extends StatelessWidget {
  const _SeedDot({this.size = 8, this.color = _gold});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
      width: size, height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

/// Black island shell shared by every expanded card in this file.
class _IslandShell extends StatelessWidget {
  const _IslandShell({required this.child, this.semanticLabelAr});
  final Widget child;
  final String? semanticLabelAr;
  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Semantics(
          label: semanticLabelAr,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
            decoration: BoxDecoration(
              color: _island, borderRadius: _petal(32),
              border: Border.all(color: _ivory.withValues(alpha: 0.08)),
            ),
            child: child,
          ),
        ),
      );
}

/// Compact black pill: the island at rest, one line of truth.
class _PillShell extends StatelessWidget {
  const _PillShell({required this.child, this.onTap, this.semanticLabelAr});
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabelAr;
  @override
  Widget build(BuildContext context) {
    final Widget body = Directionality(
      textDirection: TextDirection.rtl,
      child: Semantics(
        label: semanticLabelAr, button: onTap != null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: _island, borderRadius: BorderRadius.circular(99),
            border: Border.all(color: _ivory.withValues(alpha: 0.08)),
          ),
          child: child,
        ),
      ),
    );
    return onTap == null ? body : GestureDetector(onTap: onTap, child: body);
  }
}

class _IslandProgress extends StatelessWidget {
  const _IslandProgress({required this.progress, this.color = _gold});
  final double progress;
  final Color color;
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: Container(
          height: 5, color: _ivory.withValues(alpha: 0.12),
          child: FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: progress.clamp(0.0, 1.0),
            child: Container(color: color),
          ),
        ),
      );
}

class _IslandChip extends StatelessWidget {
  const _IslandChip({required this.text, this.color = _gold});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(99)),
        child: Text(text, style: _style(12, FontWeight.w700, color)),
      );
}

class _IslandHeader extends StatelessWidget {
  const _IslandHeader({required this.icon, required this.labelAr,
      required this.trailingAr, this.trailingColor = _gold});
  final IconData icon;
  final String labelAr;
  final String trailingAr;
  final Color trailingColor;
  @override
  Widget build(BuildContext context) => Row(children: <Widget>[
        Icon(icon, size: 17, color: _sage),
        const SizedBox(width: 7),
        Expanded(child: Text(labelAr, maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _style(13, FontWeight.w600, _ivory.withValues(alpha: 0.75)))),
        _IslandChip(text: trailingAr, color: trailingColor),
      ]);
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({required this.labelAr, required this.value});
  final String labelAr;
  final String value;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(value, style: _style(17, FontWeight.w800, _ivory),
              textDirection: TextDirection.ltr),
          const SizedBox(height: 1),
          Text(labelAr,
              style: _style(11.5, FontWeight.w600, _ivory.withValues(alpha: 0.6))),
        ],
      );
}

/// How much attention a live activity deserves right now — one shared
/// language for delivery, workout and cooking.
enum SukoonLiveUrgency {
  calm('هادئ', _sage),
  soon('قريب', _gold),
  urgent('عاجل', _clay),
  overdue('متأخر', _clay);

  const SukoonLiveUrgency(this.labelAr, this.color);
  final String labelAr;

  /// Calm palette only: sage → gold → clay. Never a flashing red.
  final Color color;
  bool get needsAttention =>
      this == SukoonLiveUrgency.urgent || this == SukoonLiveUrgency.overdue;
}

// 1a. Delivery live activity -------------------------------------------------

/// Order stages, in the order a kitchen and a courier walk them.
enum SukoonDeliveryStage {
  placed('استلمنا الطلب', Icons.receipt_long_rounded, 0.08),
  confirmed('تم التأكيد', Icons.check_circle_rounded, 0.18),
  preparing('بيتجهّز دلوقتي', Icons.restaurant_rounded, 0.38),
  pickedUp('المندوب استلمه', Icons.shopping_bag_rounded, 0.55),
  onTheWay('في الطريق إليك', Icons.delivery_dining_rounded, 0.72),
  nearby('المندوب قريب منك', Icons.near_me_rounded, 0.90),
  delivered('تم التوصيل', Icons.celebration_rounded, 1.0),
  cancelled('أُلغي الطلب', Icons.cancel_rounded, 0.0);

  const SukoonDeliveryStage(this.labelAr, this.icon, this.progress);
  final String labelAr;
  final IconData icon;

  /// Stage-only 0–1 progress (time can only push it forward).
  final double progress;
  bool get isDone =>
      this == SukoonDeliveryStage.delivered ||
      this == SukoonDeliveryStage.cancelled;
  bool get isWithCourier =>
      this == SukoonDeliveryStage.pickedUp ||
      this == SukoonDeliveryStage.onTheWay ||
      this == SukoonDeliveryStage.nearby;
}

/// The courier carrying the order. [phoneMasked] is display-only —
/// never put a real number in a share payload.
@immutable
class SukoonCourier {
  const SukoonCourier({required this.nameAr, this.vehicleAr, this.rating,
      this.tripsCount, this.phoneMasked});
  final String nameAr;

  /// e.g. «موتوسيكل», «عجلة», «عربية».
  final String? vehicleAr;

  /// 0–5, when the provider reports it.
  final double? rating;
  final int? tripsCount;

  /// e.g. «0100•••4567» — masked by the provider, shown as-is.
  final String? phoneMasked;

  String get initialAr => nameAr.trim().isEmpty ? '؟' : nameAr.trim()[0];
  String get detailAr => <String>[
        if (vehicleAr != null) vehicleAr!,
        if (rating != null) '★ ${rating!.toStringAsFixed(1)}',
        if (tripsCount != null) '$tripsCount رحلة',
      ].join(' • ');

  Map<String, Object?> toJson() => <String, Object?>{
        'nameAr': nameAr, 'vehicleAr': vehicleAr, 'rating': rating,
        'tripsCount': tripsCount, 'phoneMasked': phoneMasked,
      };
  factory SukoonCourier.fromJson(Map<String, Object?> json) => SukoonCourier(
        nameAr: _jStr(json, 'nameAr', 'المندوب'),
        vehicleAr: json['vehicleAr'] as String?,
        rating: (json['rating'] as num?)?.toDouble(),
        tripsCount: _jInt(json, 'tripsCount'),
        phoneMasked: json['phoneMasked'] as String?,
      );
}

/// A live delivery order. Feed stage/ETA/courier from your provider;
/// the model derives progress, countdown and urgency at any [now].
@immutable
class SukoonDeliveryLive {
  const SukoonDeliveryLive({
    required this.id, required this.storeAr, required this.orderCode,
    required this.placedAt, required this.etaAt,
    this.stage = SukoonDeliveryStage.preparing, this.courier,
    this.itemsCount = 1, this.addressAr, this.courierDistanceMeters,
  });
  final String id;

  /// Restaurant / store name, Arabic first.
  final String storeAr;

  /// Short human code shown to the courier, e.g. «A-4821».
  final String orderCode;
  final DateTime placedAt;
  final DateTime etaAt;
  final SukoonDeliveryStage stage;
  final SukoonCourier? courier;
  final int itemsCount;

  /// Drop-off label, e.g. «البيت — مدينة نصر». Keep it coarse in
  /// share payloads; never a precise address.
  final String? addressAr;
  final int? courierDistanceMeters;

  bool get isDone => stage.isDone;
  Duration remainingAt(DateTime now) => etaAt.difference(now);
  bool isLateAt(DateTime now) => !isDone && now.isAfter(etaAt);

  /// 0–1: the furthest of stage progress and elapsed-time progress
  /// (time alone never claims more than 95% — only delivery does).
  double progressAt(DateTime now) {
    if (stage == SukoonDeliveryStage.delivered) return 1;
    if (stage == SukoonDeliveryStage.cancelled) return 0;
    final int span = etaAt.difference(placedAt).inMilliseconds;
    final double byTime = span <= 0
        ? stage.progress
        : (now.difference(placedAt).inMilliseconds / span).clamp(0.0, 0.95);
    return max(stage.progress, byTime);
  }

  SukoonLiveUrgency urgencyAt(DateTime now) {
    if (isDone) return SukoonLiveUrgency.calm;
    final Duration left = remainingAt(now);
    if (left.isNegative) return SukoonLiveUrgency.overdue;
    if (stage == SukoonDeliveryStage.nearby ||
        left <= const Duration(minutes: 5)) return SukoonLiveUrgency.urgent;
    if (stage.isWithCourier || left <= const Duration(minutes: 15)) {
      return SukoonLiveUrgency.soon;
    }
    return SukoonLiveUrgency.calm;
  }

  String get headlineAr => '$storeAr • ${stage.labelAr}';
  String etaLabelAr(DateTime now) => switch (stage) {
        SukoonDeliveryStage.delivered => 'وصل بالسلامة',
        SukoonDeliveryStage.cancelled => 'أُلغي',
        _ => _fmtEtaAr(remainingAt(now)),
      };

  /// «المندوب على بُعد 450 م» / «1.2 كم», when distance is known.
  String? get courierDistanceLabelAr {
    final int? m = courierDistanceMeters;
    if (m == null || !stage.isWithCourier) return null;
    return m < 1000
        ? 'المندوب على بُعد $m م'
        : 'المندوب على بُعد ${(m / 1000).toStringAsFixed(1)} كم';
  }

  SukoonDeliveryLive copyWith({SukoonDeliveryStage? stage, DateTime? etaAt,
          SukoonCourier? courier, int? courierDistanceMeters}) =>
      SukoonDeliveryLive(
        id: id, storeAr: storeAr, orderCode: orderCode,
        placedAt: placedAt, etaAt: etaAt ?? this.etaAt,
        stage: stage ?? this.stage, courier: courier ?? this.courier,
        itemsCount: itemsCount, addressAr: addressAr,
        courierDistanceMeters:
            courierDistanceMeters ?? this.courierDistanceMeters,
      );

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id, 'storeAr': storeAr, 'orderCode': orderCode,
        'placedAt': placedAt.toIso8601String(),
        'etaAt': etaAt.toIso8601String(), 'stage': stage.name,
        'courier': courier?.toJson(), 'itemsCount': itemsCount,
        'addressAr': addressAr,
        'courierDistanceMeters': courierDistanceMeters,
      };
  factory SukoonDeliveryLive.fromJson(Map<String, Object?> json) {
    final Object? c = json['courier'];
    return SukoonDeliveryLive(
      id: _jStr(json, 'id'), storeAr: _jStr(json, 'storeAr', 'طلبك'),
      orderCode: _jStr(json, 'orderCode'),
      placedAt: _jDate(json, 'placedAt'), etaAt: _jDate(json, 'etaAt'),
      stage: SukoonDeliveryStage.values.firstWhere(
          (SukoonDeliveryStage s) => s.name == json['stage'],
          orElse: () => SukoonDeliveryStage.preparing),
      courier: c is Map
          ? SukoonCourier.fromJson(c.cast<String, Object?>()) : null,
      itemsCount: _jInt(json, 'itemsCount') ?? 1,
      addressAr: json['addressAr'] as String?,
      courierDistanceMeters: _jInt(json, 'courierDistanceMeters'),
    );
  }

  /// SIMULATED demo order (times relative to [now]).
  factory SukoonDeliveryLive.sample(DateTime now) => SukoonDeliveryLive(
        id: 'order-4821', storeAr: 'مطعم البيت', orderCode: 'A-4821',
        placedAt: now.subtract(const Duration(minutes: 18)),
        etaAt: now.add(const Duration(minutes: 14)),
        stage: SukoonDeliveryStage.onTheWay,
        courier: const SukoonCourier(nameAr: 'محمود', vehicleAr: 'موتوسيكل',
            rating: 4.9, tripsCount: 1280, phoneMasked: '0100•••4567'),
        itemsCount: 3, addressAr: 'البيت — مدينة نصر',
        courierDistanceMeters: 2400,
      );
}

// 1b. Workout live activity --------------------------------------------------

enum SukoonWorkoutKind {
  run('جري', Icons.directions_run_rounded),
  walk('مشي', Icons.directions_walk_rounded),
  cycling('عجل', Icons.directions_bike_rounded),
  swim('سباحة', Icons.pool_rounded),
  strength('تمارين قوة', Icons.fitness_center_rounded),
  yoga('يوجا', Icons.self_improvement_rounded);

  const SukoonWorkoutKind(this.labelAr, this.icon);
  final String labelAr;
  final IconData icon;
}

/// Heart-rate zones as a share of max heart rate; effort reads
/// sage → gold → clay, never alarm red.
enum SukoonHeartRateZone {
  rest('راحة', 'أقل من 50%', _sage),
  warmUp('إحماء', '50–60%', _sage),
  fatBurn('حرق هادئ', '60–70%', _deep),
  cardio('قلب نشط', '70–80%', _gold),
  peak('ذروة', '80–90%', _clay),
  max('أقصى جهد', 'أكثر من 90%', _clay);

  const SukoonHeartRateZone(this.labelAr, this.rangeLabelAr, this.color);
  final String labelAr;
  final String rangeLabelAr;
  final Color color;
  bool get isHard =>
      this == SukoonHeartRateZone.peak || this == SukoonHeartRateZone.max;

  static SukoonHeartRateZone fromBpm(int bpm, {int maxHeartRate = 190}) {
    if (maxHeartRate <= 0) return SukoonHeartRateZone.rest;
    final double share = bpm / maxHeartRate;
    if (share < 0.50) return SukoonHeartRateZone.rest;
    if (share < 0.60) return SukoonHeartRateZone.warmUp;
    if (share < 0.70) return SukoonHeartRateZone.fatBurn;
    if (share < 0.80) return SukoonHeartRateZone.cardio;
    if (share < 0.90) return SukoonHeartRateZone.peak;
    return SukoonHeartRateZone.max;
  }
}

/// A live workout snapshot. The host ticks it (health kit, watch, GPS)
/// via [ticked]/[paused]/[resumed]; the island just reads.
@immutable
class SukoonWorkoutLive {
  const SukoonWorkoutLive({
    required this.id, required this.kind, this.elapsed = Duration.zero,
    this.heartRateBpm = 0, this.maxHeartRate = 190, this.caloriesKcal = 0,
    this.distanceMeters, this.targetDuration, this.targetCaloriesKcal,
    this.isPaused = false, this.isFinished = false,
  });
  final String id;
  final SukoonWorkoutKind kind;

  /// Active time so far (paused stretches excluded by the host).
  final Duration elapsed;
  final int heartRateBpm;
  final int maxHeartRate;
  final int caloriesKcal;
  final int? distanceMeters;
  final Duration? targetDuration;
  final int? targetCaloriesKcal;
  final bool isPaused;
  final bool isFinished;

  SukoonHeartRateZone get zone =>
      SukoonHeartRateZone.fromBpm(heartRateBpm, maxHeartRate: maxHeartRate);

  /// 0–1 toward the duration target (calorie target as fallback; an
  /// open-ended workout reports no fake progress).
  double get progress {
    final Duration? target = targetDuration;
    if (target != null && target > Duration.zero) {
      return (elapsed.inMilliseconds / target.inMilliseconds).clamp(0.0, 1.0);
    }
    final int? kcal = targetCaloriesKcal;
    if (kcal != null && kcal > 0) return (caloriesKcal / kcal).clamp(0.0, 1.0);
    return isFinished ? 1 : 0;
  }

  bool get hasTarget => targetDuration != null || targetCaloriesKcal != null;
  SukoonLiveUrgency get urgency {
    if (isFinished || isPaused) return SukoonLiveUrgency.calm;
    if (zone.isHard) return SukoonLiveUrgency.urgent;
    if (hasTarget && progress >= 0.9) return SukoonLiveUrgency.soon;
    return SukoonLiveUrgency.calm;
  }

  String get headlineAr =>
      '${kind.labelAr} • ${_fmtDuration(elapsed)} • $heartRateBpm نبضة';
  String get elapsedLabel => _fmtDuration(elapsed);
  String get distanceLabelAr {
    final int? m = distanceMeters;
    if (m == null) return '—';
    return m < 1000 ? '$m م' : '${(m / 1000).toStringAsFixed(2)} كم';
  }

  /// Average pace «5:42 /كم» for distance workouts, else null.
  String? get paceLabelAr {
    final int? m = distanceMeters;
    if (m == null || m < 100 || elapsed == Duration.zero) return null;
    final double secPerKm = elapsed.inSeconds / (m / 1000);
    return '${_fmtDuration(Duration(seconds: secPerKm.round()))} /كم';
  }

  SukoonWorkoutLive paused() => copyWith(isPaused: true);
  SukoonWorkoutLive resumed() => copyWith(isPaused: false);
  SukoonWorkoutLive finished() => copyWith(isPaused: false, isFinished: true);

  /// One host tick; a paused or finished workout ignores ticks.
  SukoonWorkoutLive ticked({Duration step = const Duration(seconds: 1),
      int? heartRateBpm, int? caloriesKcal, int? distanceMeters}) {
    if (isPaused || isFinished) return this;
    return copyWith(elapsed: elapsed + step, heartRateBpm: heartRateBpm,
        caloriesKcal: caloriesKcal, distanceMeters: distanceMeters);
  }

  SukoonWorkoutLive copyWith({Duration? elapsed, int? heartRateBpm,
          int? caloriesKcal, int? distanceMeters, bool? isPaused,
          bool? isFinished}) =>
      SukoonWorkoutLive(
        id: id, kind: kind, elapsed: elapsed ?? this.elapsed,
        heartRateBpm: heartRateBpm ?? this.heartRateBpm,
        maxHeartRate: maxHeartRate,
        caloriesKcal: caloriesKcal ?? this.caloriesKcal,
        distanceMeters: distanceMeters ?? this.distanceMeters,
        targetDuration: targetDuration,
        targetCaloriesKcal: targetCaloriesKcal,
        isPaused: isPaused ?? this.isPaused,
        isFinished: isFinished ?? this.isFinished,
      );

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id, 'kind': kind.name, 'elapsedSeconds': elapsed.inSeconds,
        'heartRateBpm': heartRateBpm, 'maxHeartRate': maxHeartRate,
        'caloriesKcal': caloriesKcal, 'distanceMeters': distanceMeters,
        'targetSeconds': targetDuration?.inSeconds,
        'targetCaloriesKcal': targetCaloriesKcal,
        'isPaused': isPaused, 'isFinished': isFinished,
      };
  factory SukoonWorkoutLive.fromJson(Map<String, Object?> json) =>
      SukoonWorkoutLive(
        id: _jStr(json, 'id'),
        kind: SukoonWorkoutKind.values.firstWhere(
            (SukoonWorkoutKind k) => k.name == json['kind'],
            orElse: () => SukoonWorkoutKind.walk),
        elapsed: Duration(seconds: _jInt(json, 'elapsedSeconds') ?? 0),
        heartRateBpm: _jInt(json, 'heartRateBpm') ?? 0,
        maxHeartRate: _jInt(json, 'maxHeartRate') ?? 190,
        caloriesKcal: _jInt(json, 'caloriesKcal') ?? 0,
        distanceMeters: _jInt(json, 'distanceMeters'),
        targetDuration: json['targetSeconds'] == null
            ? null : Duration(seconds: _jInt(json, 'targetSeconds') ?? 0),
        targetCaloriesKcal: _jInt(json, 'targetCaloriesKcal'),
        isPaused: (json['isPaused'] as bool?) ?? false,
        isFinished: (json['isFinished'] as bool?) ?? false,
      );

  /// SIMULATED demo run, mid-workout in the cardio zone.
  static const SukoonWorkoutLive sample = SukoonWorkoutLive(
    id: 'workout-1', kind: SukoonWorkoutKind.run,
    elapsed: Duration(minutes: 24, seconds: 36), heartRateBpm: 148,
    caloriesKcal: 312, distanceMeters: 4320,
    targetDuration: Duration(minutes: 40),
  );
}

// 1c. Cooking timer live activity --------------------------------------------

/// One timed step of a recipe («سيّب الصوص يتسبّك», 12 minutes).
@immutable
class SukoonCookingStep {
  const SukoonCookingStep({required this.titleAr, required this.duration,
      this.noteAr, this.temperatureC});
  final String titleAr;
  final Duration duration;
  final String? noteAr;

  /// Oven / pan temperature when the step has one.
  final int? temperatureC;

  String get durationLabelAr {
    final int minutes = duration.inMinutes;
    if (minutes >= 60) {
      final int rest = minutes % 60;
      return rest == 0
          ? '${minutes ~/ 60} ساعة' : '${minutes ~/ 60} ساعة و$rest دقيقة';
    }
    return minutes > 0 ? '$minutes دقيقة' : '${duration.inSeconds} ثانية';
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'titleAr': titleAr, 'seconds': duration.inSeconds,
        'noteAr': noteAr, 'temperatureC': temperatureC,
      };
  factory SukoonCookingStep.fromJson(Map<String, Object?> json) =>
      SukoonCookingStep(
        titleAr: _jStr(json, 'titleAr', 'خطوة'),
        duration: Duration(seconds: _jInt(json, 'seconds') ?? 0),
        noteAr: json['noteAr'] as String?,
        temperatureC: _jInt(json, 'temperatureC'),
      );
}

/// A multi-step cooking timer. The current step counts down to
/// [stepEndsAt]; pausing freezes [pausedRemaining]. [advance] walks
/// to the next step (or finishes the recipe).
@immutable
class SukoonCookingTimerLive {
  const SukoonCookingTimerLive({
    required this.id, required this.recipeAr, required this.steps,
    this.currentStepIndex = 0, this.stepEndsAt, this.pausedRemaining,
    this.isFinished = false,
  }) : assert(steps.length > 0, 'a recipe needs at least one step');
  final String id;
  final String recipeAr;
  final List<SukoonCookingStep> steps;
  final int currentStepIndex;

  /// When the current step rings (null while paused / finished).
  final DateTime? stepEndsAt;

  /// Frozen countdown while paused (null while running).
  final Duration? pausedRemaining;
  final bool isFinished;

  bool get isPaused => pausedRemaining != null && !isFinished;
  SukoonCookingStep get currentStep =>
      steps[currentStepIndex.clamp(0, steps.length - 1)];
  SukoonCookingStep? get nextStep =>
      currentStepIndex + 1 < steps.length ? steps[currentStepIndex + 1] : null;
  bool get isLastStep => nextStep == null;
  Duration get totalDuration => steps.fold<Duration>(
      Duration.zero, (Duration s, SukoonCookingStep e) => s + e.duration);
  Duration get completedDuration => steps
      .take(currentStepIndex.clamp(0, steps.length))
      .fold<Duration>(
          Duration.zero, (Duration s, SukoonCookingStep e) => s + e.duration);

  /// Countdown of the current step (negative once it rings over).
  Duration remainingAt(DateTime now) {
    if (isFinished) return Duration.zero;
    if (pausedRemaining != null) return pausedRemaining!;
    return stepEndsAt?.difference(now) ?? currentStep.duration;
  }

  /// 0–1 across the whole recipe, not just the current step.
  double progressAt(DateTime now) {
    if (isFinished) return 1;
    final int total = totalDuration.inMilliseconds;
    if (total <= 0) return 0;
    final int stepDoneMs = (currentStep.duration - remainingAt(now))
        .inMilliseconds.clamp(0, currentStep.duration.inMilliseconds);
    return ((completedDuration.inMilliseconds + stepDoneMs) / total)
        .clamp(0.0, 1.0);
  }

  SukoonLiveUrgency urgencyAt(DateTime now) {
    if (isFinished || isPaused) return SukoonLiveUrgency.calm;
    final Duration left = remainingAt(now);
    if (left.isNegative) return SukoonLiveUrgency.overdue;
    if (left <= const Duration(minutes: 1)) return SukoonLiveUrgency.urgent;
    if (left <= const Duration(minutes: 3)) return SukoonLiveUrgency.soon;
    return SukoonLiveUrgency.calm;
  }

  String get headlineAr =>
      '$recipeAr • خطوة ${currentStepIndex + 1} من ${steps.length}';

  SukoonCookingTimerLive startedAt(DateTime now) => copyWith(
      stepEndsAt: now.add(currentStep.duration),
      clearPaused: true, isFinished: false);
  SukoonCookingTimerLive pausedAt(DateTime now) => isFinished
      ? this : copyWith(pausedRemaining: remainingAt(now), clearEndsAt: true);
  SukoonCookingTimerLive resumedAt(DateTime now) => pausedRemaining == null
      ? this
      : copyWith(stepEndsAt: now.add(pausedRemaining!), clearPaused: true);

  /// Next step + its timer; past the last step, «بالهنا والشفا».
  SukoonCookingTimerLive advance(DateTime now) {
    final SukoonCookingStep? next = nextStep;
    if (next == null) {
      return copyWith(isFinished: true, clearEndsAt: true, clearPaused: true);
    }
    return copyWith(currentStepIndex: currentStepIndex + 1,
        stepEndsAt: now.add(next.duration), clearPaused: true);
  }

  SukoonCookingTimerLive copyWith({int? currentStepIndex,
          DateTime? stepEndsAt, Duration? pausedRemaining, bool? isFinished,
          bool clearEndsAt = false, bool clearPaused = false}) =>
      SukoonCookingTimerLive(
        id: id, recipeAr: recipeAr, steps: steps,
        currentStepIndex: currentStepIndex ?? this.currentStepIndex,
        stepEndsAt: clearEndsAt ? null : (stepEndsAt ?? this.stepEndsAt),
        pausedRemaining:
            clearPaused ? null : (pausedRemaining ?? this.pausedRemaining),
        isFinished: isFinished ?? this.isFinished,
      );

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id, 'recipeAr': recipeAr,
        'steps': steps.map((SukoonCookingStep s) => s.toJson()).toList(),
        'currentStepIndex': currentStepIndex,
        'stepEndsAt': stepEndsAt?.toIso8601String(),
        'pausedRemainingSeconds': pausedRemaining?.inSeconds,
        'isFinished': isFinished,
      };
  factory SukoonCookingTimerLive.fromJson(Map<String, Object?> json) {
    final List<SukoonCookingStep> steps =
        ((json['steps'] as List<Object?>?) ?? const <Object?>[])
            .whereType<Map<Object?, Object?>>()
            .map((Map<Object?, Object?> s) =>
                SukoonCookingStep.fromJson(s.cast<String, Object?>()))
            .toList(growable: false);
    return SukoonCookingTimerLive(
      id: _jStr(json, 'id'), recipeAr: _jStr(json, 'recipeAr', 'وصفة'),
      steps: steps.isEmpty
          ? const <SukoonCookingStep>[SukoonCookingStep(
              titleAr: 'خطوة', duration: Duration(minutes: 5))]
          : steps,
      currentStepIndex: _jInt(json, 'currentStepIndex') ?? 0,
      stepEndsAt: DateTime.tryParse(_jStr(json, 'stepEndsAt')),
      pausedRemaining: json['pausedRemainingSeconds'] == null
          ? null
          : Duration(seconds: _jInt(json, 'pausedRemainingSeconds') ?? 0),
      isFinished: (json['isFinished'] as bool?) ?? false,
    );
  }

  /// SIMULATED demo recipe, simmering step with ~7 minutes left.
  factory SukoonCookingTimerLive.sample(DateTime now) => SukoonCookingTimerLive(
        id: 'recipe-1', recipeAr: 'مكرونة بالصوص الأحمر',
        steps: const <SukoonCookingStep>[
          SukoonCookingStep(titleAr: 'اسلق المكرونة',
              duration: Duration(minutes: 9),
              noteAr: 'ملح في المية، وسيّب كبشة من مية السلق'),
          SukoonCookingStep(titleAr: 'سيّب الصوص يتسبّك',
              duration: Duration(minutes: 12),
              noteAr: 'نار هادية وقلّب كل شوية', temperatureC: 160),
          SukoonCookingStep(titleAr: 'اخلط وسيّبها ترتاح',
              duration: Duration(minutes: 3), noteAr: 'رشة ريحان على الوش'),
        ],
        currentStepIndex: 1,
        stepEndsAt: now.add(const Duration(minutes: 7, seconds: 24)),
      );
}

// Live widgets — black pill at rest, expanded island card on demand ----------

Widget _pill({required IconData icon, required String labelAr,
    String? trailing, Color trailingColor = _gold, VoidCallback? onTap,
    String? semanticLabelAr}) =>
    _PillShell(
      onTap: onTap, semanticLabelAr: semanticLabelAr ?? labelAr,
      child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
        Icon(icon, size: 18, color: _gold),
        const SizedBox(width: 8),
        Flexible(child: Text(labelAr, maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _style(14, FontWeight.w700, _ivory))),
        if (trailing != null) ...<Widget>[
          const SizedBox(width: 8), const _SeedDot(size: 5),
          const SizedBox(width: 8),
          Text(trailing, style: _style(13, FontWeight.w800, trailingColor)),
        ],
      ]),
    );

Widget _roundButton(IconData icon, VoidCallback onTap,
        {bool filled = false, double size = 40}) =>
    GestureDetector(
      onTap: onTap,
      child: Container(
        width: size, height: size, alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? _gold : _gold.withValues(alpha: 0.16),
          borderRadius: filled ? _petal(15) : BorderRadius.circular(99),
        ),
        child: Icon(icon, size: 20, color: filled ? _island : _gold),
      ),
    );

Widget _tappable(Widget body, VoidCallback? onTap) =>
    onTap == null ? body : GestureDetector(onTap: onTap, child: body);

/// Compact delivery pill: stage + ETA. The island at rest.
/// Pin [now] for tests/goldens; defaults to real time.
class SukoonDeliveryLivePill extends StatelessWidget {
  const SukoonDeliveryLivePill({super.key, required this.delivery,
      this.now, this.onTap});
  final SukoonDeliveryLive delivery;
  final DateTime? now;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final DateTime at = now ?? DateTime.now();
    return _pill(icon: delivery.stage.icon, labelAr: delivery.stage.labelAr,
        trailing: delivery.etaLabelAr(at),
        trailingColor: delivery.urgencyAt(at).color, onTap: onTap,
        semanticLabelAr: '${delivery.headlineAr}، ${delivery.etaLabelAr(at)}');
  }
}

/// Expanded delivery island: stage stepper, ETA countdown, courier.
/// [onCallCourier] only shows the affordance; the host places the call.
class SukoonDeliveryLiveIslandCard extends StatelessWidget {
  const SukoonDeliveryLiveIslandCard({super.key, required this.delivery,
      this.now, this.onTap, this.onCallCourier});
  final SukoonDeliveryLive delivery;
  final DateTime? now;
  final VoidCallback? onTap;
  final VoidCallback? onCallCourier;

  @override
  Widget build(BuildContext context) {
    final DateTime at = now ?? DateTime.now();
    final SukoonLiveUrgency urgency = delivery.urgencyAt(at);
    final SukoonCourier? courier = delivery.courier;
    return _tappable(
      _IslandShell(
        semanticLabelAr: '${delivery.headlineAr}، ${delivery.etaLabelAr(at)}',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _IslandHeader(
              icon: Icons.delivery_dining_rounded,
              labelAr: '${delivery.storeAr} • طلب ${delivery.orderCode} • '
                  '${delivery.itemsCount} صنف',
              trailingAr: delivery.etaLabelAr(at),
              trailingColor: urgency.color,
            ),
            const SizedBox(height: 13),
            Row(children: <Widget>[
              Icon(delivery.stage.icon, size: 26, color: _gold),
              const SizedBox(width: 11),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(delivery.stage.labelAr,
                      style: _style(18, FontWeight.w800, _ivory)),
                  Text(
                    delivery.isDone
                        ? (delivery.addressAr ?? '')
                        : 'الوصول المتوقع ${_fmtClock(delivery.etaAt)}'
                            '${delivery.addressAr == null ? '' : ' • ${delivery.addressAr}'}',
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: _style(12.5, FontWeight.w600,
                        _ivory.withValues(alpha: 0.65)),
                  ),
                ],
              )),
              if (!delivery.isDone)
                Text(_fmtDuration(delivery.remainingAt(at), overduePlus: true),
                    style: _style(20, FontWeight.w800, urgency.color),
                    textDirection: TextDirection.ltr),
            ]),
            const SizedBox(height: 13),
            _StageStepper(stage: delivery.stage),
            const SizedBox(height: 9),
            _IslandProgress(progress: delivery.progressAt(at),
                color: urgency.needsAttention ? _clay : _gold),
            if (courier != null && delivery.stage.isWithCourier) ...<Widget>[
              const SizedBox(height: 14),
              Row(children: <Widget>[
                Container(
                  width: 38, height: 38, alignment: Alignment.center,
                  decoration:
                      BoxDecoration(color: _deep, borderRadius: _petal(13)),
                  child: Text(courier.initialAr,
                      style: _style(16, FontWeight.w800, _ivory)),
                ),
                const SizedBox(width: 10),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text('المندوب ${courier.nameAr}',
                        style: _style(14.5, FontWeight.w700, _ivory)),
                    Text(
                      <String>[courier.detailAr,
                        if (delivery.courierDistanceLabelAr != null)
                          delivery.courierDistanceLabelAr!]
                          .where((String s) => s.isNotEmpty).join(' • '),
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: _style(12, FontWeight.w600,
                          _ivory.withValues(alpha: 0.65)),
                    ),
                  ],
                )),
                if (onCallCourier != null)
                  _roundButton(Icons.call_rounded, onCallCourier!, size: 38),
              ]),
            ],
          ],
        ),
      ),
      onTap,
    );
  }
}

/// Five quiet dots for the journey kitchen → door.
class _StageStepper extends StatelessWidget {
  const _StageStepper({required this.stage});
  final SukoonDeliveryStage stage;
  static const List<SukoonDeliveryStage> _journey = <SukoonDeliveryStage>[
    SukoonDeliveryStage.confirmed, SukoonDeliveryStage.preparing,
    SukoonDeliveryStage.pickedUp, SukoonDeliveryStage.onTheWay,
    SukoonDeliveryStage.delivered,
  ];
  @override
  Widget build(BuildContext context) {
    final int current =
        stage == SukoonDeliveryStage.nearby ? 3 : _journey.indexOf(stage);
    return Row(children: <Widget>[
      for (int i = 0; i < _journey.length; i++) ...<Widget>[
        if (i > 0)
          Expanded(child: Container(
            height: 2, margin: const EdgeInsets.symmetric(horizontal: 5),
            color: i <= current
                ? _gold.withValues(alpha: 0.65)
                : _ivory.withValues(alpha: 0.14),
          )),
        Container(
          width: i == current ? 11 : 8, height: i == current ? 11 : 8,
          decoration: BoxDecoration(
            color: i < current
                ? _sage
                : i == current ? _gold : _ivory.withValues(alpha: 0.22),
            shape: BoxShape.circle,
          ),
        ),
      ],
    ]);
  }
}

/// Compact workout pill: kind, elapsed, heart rate in its zone color.
class SukoonWorkoutLivePill extends StatelessWidget {
  const SukoonWorkoutLivePill({super.key, required this.workout, this.onTap});
  final SukoonWorkoutLive workout;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => _PillShell(
        onTap: onTap, semanticLabelAr: workout.headlineAr,
        child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
          Icon(workout.kind.icon, size: 18, color: _gold),
          const SizedBox(width: 8),
          Text(workout.elapsedLabel,
              style: _style(14, FontWeight.w800, _ivory),
              textDirection: TextDirection.ltr),
          const SizedBox(width: 8),
          Icon(workout.isPaused
                  ? Icons.pause_circle_rounded : Icons.favorite_rounded,
              size: 15, color: workout.zone.color),
          const SizedBox(width: 4),
          Text('${workout.heartRateBpm}',
              style: _style(13, FontWeight.w700, workout.zone.color),
              textDirection: TextDirection.ltr),
        ]),
      );
}

/// Expanded workout island: heart-rate zone, stats, pause affordance.
/// [onPauseToggle] flips the model in the host; the card shows it.
class SukoonWorkoutLiveIslandCard extends StatelessWidget {
  const SukoonWorkoutLiveIslandCard({super.key, required this.workout,
      this.onTap, this.onPauseToggle});
  final SukoonWorkoutLive workout;
  final VoidCallback? onTap;
  final VoidCallback? onPauseToggle;

  @override
  Widget build(BuildContext context) {
    final SukoonHeartRateZone zone = workout.zone;
    return _tappable(
      _IslandShell(
        semanticLabelAr: workout.headlineAr,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _IslandHeader(
              icon: workout.kind.icon,
              labelAr: workout.isFinished
                  ? '${workout.kind.labelAr} — خلصت، أحسنت'
                  : workout.isPaused
                      ? '${workout.kind.labelAr} — واقف مؤقتًا'
                      : '${workout.kind.labelAr} — شغال دلوقتي',
              trailingAr: '${zone.labelAr} • ${zone.rangeLabelAr}',
              trailingColor: zone.color,
            ),
            const SizedBox(height: 13),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
              Icon(Icons.favorite_rounded, size: 24, color: zone.color),
              const SizedBox(width: 8),
              Text('${workout.heartRateBpm}',
                  style: _style(34, FontWeight.w800, _ivory, height: 1),
                  textDirection: TextDirection.ltr),
              const SizedBox(width: 5),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('نبضة/دقيقة',
                    style: _style(12, FontWeight.w600,
                        _ivory.withValues(alpha: 0.65))),
              ),
              const Spacer(),
              Text(workout.elapsedLabel,
                  style: _style(24, FontWeight.w800, _gold, height: 1),
                  textDirection: TextDirection.ltr),
            ]),
            const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
              for (final SukoonHeartRateZone z
                  in SukoonHeartRateZone.values) ...<Widget>[
                if (z != SukoonHeartRateZone.rest) const SizedBox(width: 4),
                Expanded(child: Container(
                  height: z == zone ? 12 : 6,
                  decoration: BoxDecoration(
                    color: z == zone ? z.color : _ivory.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(99),
                  ),
                )),
              ],
            ]),
            const SizedBox(height: 14),
            Row(children: <Widget>[
              Expanded(child: _StatColumn(
                  labelAr: 'سعرات (kcal)', value: '${workout.caloriesKcal}')),
              Expanded(child: _StatColumn(
                  labelAr: 'المسافة', value: workout.distanceLabelAr)),
              Expanded(child: _StatColumn(
                  labelAr: 'السرعة', value: workout.paceLabelAr ?? '—')),
              if (onPauseToggle != null && !workout.isFinished)
                _roundButton(
                    workout.isPaused
                        ? Icons.play_arrow_rounded : Icons.pause_rounded,
                    onPauseToggle!, filled: true, size: 44),
            ]),
            if (workout.hasTarget) ...<Widget>[
              const SizedBox(height: 13),
              _IslandProgress(progress: workout.progress),
              const SizedBox(height: 6),
              Text('وصلت ${(workout.progress * 100).round()}% من هدفك',
                  style: _style(12, FontWeight.w600,
                      _ivory.withValues(alpha: 0.65))),
            ],
          ],
        ),
      ),
      onTap,
    );
  }
}

/// Compact cooking pill: current step and its countdown.
class SukoonCookingTimerLivePill extends StatelessWidget {
  const SukoonCookingTimerLivePill({super.key, required this.timer,
      this.now, this.onTap});
  final SukoonCookingTimerLive timer;
  final DateTime? now;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final DateTime at = now ?? DateTime.now();
    return _pill(
      icon: Icons.soup_kitchen_rounded,
      labelAr: timer.isFinished ? 'بالهنا والشفا' : timer.currentStep.titleAr,
      trailing: timer.isFinished
          ? null
          : timer.isPaused
              ? 'واقف ${_fmtDuration(timer.remainingAt(at))}'
              : _fmtDuration(timer.remainingAt(at), overduePlus: true),
      trailingColor: timer.urgencyAt(at).color, onTap: onTap,
      semanticLabelAr: '${timer.headlineAr}، باقي '
          '${_fmtDuration(timer.remainingAt(at), overduePlus: true)}',
    );
  }
}

/// Expanded cooking island: current-step countdown, all steps, and
/// what comes next — so the cook never has to open the app.
/// [onAdvance] calls [SukoonCookingTimerLive.advance] in the host.
class SukoonCookingTimerLiveIslandCard extends StatelessWidget {
  const SukoonCookingTimerLiveIslandCard({super.key, required this.timer,
      this.now, this.onTap, this.onAdvance});
  final SukoonCookingTimerLive timer;
  final DateTime? now;
  final VoidCallback? onTap;
  final VoidCallback? onAdvance;

  @override
  Widget build(BuildContext context) {
    final DateTime at = now ?? DateTime.now();
    final SukoonLiveUrgency urgency = timer.urgencyAt(at);
    final SukoonCookingStep step = timer.currentStep;
    final SukoonCookingStep? next = timer.nextStep;
    return _tappable(
      _IslandShell(
        semanticLabelAr: timer.headlineAr,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _IslandHeader(
              icon: Icons.soup_kitchen_rounded, labelAr: timer.recipeAr,
              trailingAr: timer.isFinished
                  ? 'خلصت'
                  : 'خطوة ${timer.currentStepIndex + 1} من ${timer.steps.length}',
              trailingColor: urgency.color,
            ),
            const SizedBox(height: 13),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(timer.isFinished ? 'بالهنا والشفا' : step.titleAr,
                      style: _style(18, FontWeight.w800, _ivory)),
                  if (!timer.isFinished)
                    Text(
                      <String>[
                        if (step.noteAr != null) step.noteAr!,
                        if (step.temperatureC != null) '${step.temperatureC}° مئوية',
                      ].join(' • '),
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: _style(12.5, FontWeight.w600,
                          _ivory.withValues(alpha: 0.65)),
                    ),
                ],
              )),
              if (!timer.isFinished)
                Text(_fmtDuration(timer.remainingAt(at), overduePlus: true),
                    style: _style(30, FontWeight.w800, urgency.color, height: 1),
                    textDirection: TextDirection.ltr),
            ]),
            const SizedBox(height: 12),
            _IslandProgress(progress: timer.progressAt(at),
                color: urgency.needsAttention ? _clay : _gold),
            const SizedBox(height: 13),
            for (int i = 0; i < timer.steps.length; i++)
              Padding(
                padding: EdgeInsets.only(
                    bottom: i == timer.steps.length - 1 ? 0 : 7),
                child: Row(children: <Widget>[
                  Icon(
                    timer.isFinished || i < timer.currentStepIndex
                        ? Icons.check_circle_rounded
                        : i == timer.currentStepIndex
                            ? Icons.timer_rounded
                            : Icons.radio_button_unchecked_rounded,
                    size: 16,
                    color: i == timer.currentStepIndex && !timer.isFinished
                        ? _gold : _sage,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(timer.steps[i].titleAr, maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _style(13,
                          i == timer.currentStepIndex
                              ? FontWeight.w800 : FontWeight.w600,
                          i == timer.currentStepIndex && !timer.isFinished
                              ? _ivory : _ivory.withValues(alpha: 0.6)))),
                  Text(timer.steps[i].durationLabelAr,
                      style: _style(12, FontWeight.w600,
                          _ivory.withValues(alpha: 0.55))),
                ]),
              ),
            if (!timer.isFinished && (next != null || onAdvance != null)) ...<Widget>[
              const SizedBox(height: 13),
              Row(children: <Widget>[
                Expanded(child: Text(
                  next == null
                      ? 'دي آخر خطوة — جهّز الأطباق'
                      : 'بعدها: ${next.titleAr} (${next.durationLabelAr})',
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: _style(12.5, FontWeight.w700,
                      _ivory.withValues(alpha: 0.8)),
                )),
                if (onAdvance != null)
                  GestureDetector(
                    onTap: onAdvance,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(color: _gold,
                          borderRadius: BorderRadius.circular(99)),
                      child: Text(next == null ? 'خلصنا' : 'الخطوة التالية',
                          style: _style(12.5, FontWeight.w800, _island)),
                    ),
                  ),
              ]),
            ],
          ],
        ),
      ),
      onTap,
    );
  }
}

// 1d. Share links — a live snapshot that travels and expires -----------------

enum SukoonLiveShareKind {
  delivery('توصيل', Icons.delivery_dining_rounded),
  workout('تمرين', Icons.favorite_rounded),
  cooking('طبخ', Icons.soup_kitchen_rounded);

  const SukoonLiveShareKind(this.labelAr, this.icon);
  final String labelAr;
  final IconData icon;
}

/// The snapshot inside a share link. [data] carries the full model
/// JSON so the receiver rebuilds the exact island card; [expiresAt]
/// is enforced on parse — an old link refuses politely.
@immutable
class SukoonLiveSharePayload {
  const SukoonLiveSharePayload({
    required this.kind, required this.id, required this.titleAr,
    required this.headlineAr, required this.progress, required this.urgency,
    required this.createdAt, required this.expiresAt,
    this.data = const <String, Object?>{},
  });
  final SukoonLiveShareKind kind;
  final String id;
  final String titleAr;
  final String headlineAr;

  /// 0–1 at share time.
  final double progress;
  final SukoonLiveUrgency urgency;
  final DateTime createdAt;
  final DateTime expiresAt;
  final Map<String, Object?> data;

  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);
  Duration remainingAt(DateTime now) => expiresAt.difference(now);

  /// Rebuild the shared model, when [kind] matches.
  SukoonDeliveryLive? get asDelivery =>
      kind == SukoonLiveShareKind.delivery
          ? SukoonDeliveryLive.fromJson(data) : null;
  SukoonWorkoutLive? get asWorkout => kind == SukoonLiveShareKind.workout
      ? SukoonWorkoutLive.fromJson(data) : null;
  SukoonCookingTimerLive? get asCooking =>
      kind == SukoonLiveShareKind.cooking
          ? SukoonCookingTimerLive.fromJson(data) : null;

  Map<String, Object?> toJson() => <String, Object?>{
        'v': 24, 'kind': kind.name, 'id': id, 'titleAr': titleAr,
        'headlineAr': headlineAr, 'progress': progress,
        'urgency': urgency.name, 'createdAt': createdAt.toIso8601String(),
        'expiresAt': expiresAt.toIso8601String(), 'data': data,
      };
  String toJsonString() => jsonEncode(toJson());

  factory SukoonLiveSharePayload.fromJson(Map<String, Object?> json) {
    final Object? rawData = json['data'];
    return SukoonLiveSharePayload(
      kind: SukoonLiveShareKind.values.firstWhere(
          (SukoonLiveShareKind k) => k.name == json['kind'],
          orElse: () => SukoonLiveShareKind.delivery),
      id: _jStr(json, 'id'), titleAr: _jStr(json, 'titleAr', 'سكون'),
      headlineAr: _jStr(json, 'headlineAr'),
      progress: ((json['progress'] as num?)?.toDouble() ?? 0).clamp(0.0, 1.0),
      urgency: SukoonLiveUrgency.values.firstWhere(
          (SukoonLiveUrgency u) => u.name == json['urgency'],
          orElse: () => SukoonLiveUrgency.calm),
      createdAt: _jDate(json, 'createdAt'),
      expiresAt: _jDate(json, 'expiresAt'),
      data: rawData is Map
          ? rawData.cast<String, Object?>() : const <String, Object?>{},
    );
  }
}

/// A generated share link: deep link, payload JSON, Arabic share text.
@immutable
class SukoonLiveShare {
  const SukoonLiveShare({required this.link, required this.payload,
      required this.payloadJson, required this.shareTextAr});

  /// e.g. `sukoon://live/delivery/order-4821?p=…&s=…`
  final String link;
  final SukoonLiveSharePayload payload;

  /// The same payload as standalone JSON (QR codes, clipboard, API).
  final String payloadJson;

  /// «تابع طلبك…» + link + expiry, ready for the share sheet.
  final String shareTextAr;
  DateTime get expiresAt => payload.expiresAt;
}

/// Generates and parses [SukoonLiveShare] links. The payload rides
/// base64url in `?p=` with an FNV-1a checksum in `&s=`, so a mangled
/// or hand-edited link fails loudly. Integrity, not secrecy: anyone
/// holding the link can read the snapshot — keep addresses coarse
/// and phone numbers masked (the models already do).
abstract final class SukoonLiveShareLink {
  /// Default deep-link base; pass a universal-link host instead
  /// (e.g. `https://sukoon.example/live`) for messenger-proof links.
  static const String defaultBase = 'sukoon://live';
  static const Duration defaultTtl = Duration(hours: 2);

  static SukoonLiveShare create({
    required SukoonLiveShareKind kind, required String id,
    required String titleAr, required String headlineAr,
    required double progress,
    SukoonLiveUrgency urgency = SukoonLiveUrgency.calm,
    Map<String, Object?> data = const <String, Object?>{},
    Duration ttl = defaultTtl, DateTime? now, String base = defaultBase,
  }) {
    final DateTime at = now ?? DateTime.now();
    final SukoonLiveSharePayload payload = SukoonLiveSharePayload(
      kind: kind, id: id, titleAr: titleAr, headlineAr: headlineAr,
      progress: progress.clamp(0.0, 1.0), urgency: urgency,
      createdAt: at, expiresAt: at.add(ttl), data: data,
    );
    final String payloadJson = payload.toJsonString();
    final String encoded =
        base64Url.encode(utf8.encode(payloadJson)).replaceAll('=', '');
    final String link = '$base/${kind.name}/${Uri.encodeComponent(id)}'
        '?p=$encoded&s=${_checksum(payloadJson)}';
    return SukoonLiveShare(
      link: link, payload: payload, payloadJson: payloadJson,
      shareTextAr: 'تابع ${kind.labelAr} «$titleAr» مباشرة على سكون\n'
          '$headlineAr\n$link\n'
          'الرابط شغال لحد ${_fmtClock(payload.expiresAt)} بس.',
    );
  }

  static SukoonLiveShare fromDelivery(SukoonDeliveryLive delivery,
      {Duration ttl = defaultTtl, DateTime? now, String base = defaultBase}) {
    final DateTime at = now ?? DateTime.now();
    return create(
      kind: SukoonLiveShareKind.delivery, id: delivery.id,
      titleAr: delivery.storeAr,
      headlineAr: '${delivery.headlineAr} • ${delivery.etaLabelAr(at)}',
      progress: delivery.progressAt(at), urgency: delivery.urgencyAt(at),
      data: delivery.toJson(), ttl: ttl, now: at, base: base,
    );
  }

  static SukoonLiveShare fromWorkout(SukoonWorkoutLive workout,
          {Duration ttl = defaultTtl, DateTime? now,
          String base = defaultBase}) =>
      create(
        kind: SukoonLiveShareKind.workout, id: workout.id,
        titleAr: workout.kind.labelAr, headlineAr: workout.headlineAr,
        progress: workout.progress, urgency: workout.urgency,
        data: workout.toJson(), ttl: ttl, now: now, base: base,
      );

  static SukoonLiveShare fromCooking(SukoonCookingTimerLive timer,
      {Duration ttl = defaultTtl, DateTime? now, String base = defaultBase}) {
    final DateTime at = now ?? DateTime.now();
    return create(
      kind: SukoonLiveShareKind.cooking, id: timer.id,
      titleAr: timer.recipeAr,
      headlineAr: '${timer.headlineAr} • باقي '
          '${_fmtDuration(timer.remainingAt(at), overduePlus: true)}',
      progress: timer.progressAt(at), urgency: timer.urgencyAt(at),
      data: timer.toJson(), ttl: ttl, now: at, base: base,
    );
  }

  /// Parse a deep link **or** bare payload JSON back into a payload.
  /// Throws [FormatException] (Arabic) when malformed, checksum-
  /// broken, or expired at [now].
  static SukoonLiveSharePayload parse(String linkOrPayload, {DateTime? now}) {
    final DateTime at = now ?? DateTime.now();
    final String input = linkOrPayload.trim();
    final String payloadJson;
    if (input.startsWith('{')) {
      payloadJson = input;
    } else {
      final Uri? uri = Uri.tryParse(input);
      final String? encoded = uri?.queryParameters['p'];
      if (uri == null || encoded == null || encoded.isEmpty) {
        throw const FormatException('رابط المشاركة مش مفهوم — ناقص البيانات');
      }
      try {
        final String padded = encoded.padRight(
            encoded.length + (4 - encoded.length % 4) % 4, '=');
        payloadJson = utf8.decode(base64Url.decode(padded));
      } on FormatException {
        throw const FormatException('رابط المشاركة تالف — البيانات مش سليمة');
      }
      final String? sum = uri.queryParameters['s'];
      if (sum != null && sum != _checksum(payloadJson)) {
        throw const FormatException(
            'رابط المشاركة اتعدّل أو اتقطع في الطريق — اطلب رابط جديد');
      }
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(payloadJson);
    } on FormatException {
      throw const FormatException('بيانات المشاركة مش JSON سليم');
    }
    if (decoded is! Map) {
      throw const FormatException('بيانات المشاركة مش في شكلها المتوقع');
    }
    final SukoonLiveSharePayload payload =
        SukoonLiveSharePayload.fromJson(decoded.cast<String, Object?>());
    if (payload.isExpiredAt(at)) {
      throw FormatException('انتهت صلاحية رابط المشاركة الساعة '
          '${_fmtClock(payload.expiresAt)} — اطلب رابط جديد');
    }
    return payload;
  }

  /// [parse] without the throw: null for malformed/expired links.
  static SukoonLiveSharePayload? tryParse(String linkOrPayload,
      {DateTime? now}) {
    try {
      return parse(linkOrPayload, now: now);
    } on FormatException {
      return null;
    }
  }

  /// FNV-1a 32-bit, 8 hex chars. Integrity check, not a signature.
  static String _checksum(String text) {
    int hash = 0x811C9DC5;
    for (final int byte in utf8.encode(text)) {
      hash ^= byte;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}

// 2. Bundle studio: actual PNG icons, pure Dart ------------------------------

/// Colors of the generated mark as ARGB ints (no Flutter [Color]
/// needed, so the generator also runs in a plain Dart tool).
@immutable
class SukoonPngIconStyle {
  const SukoonPngIconStyle({
    this.deepArgb = 0xFF3E5C48, this.deepShadeArgb = 0xFF2F4636,
    this.sageArgb = 0xFF9DB8A4, this.goldArgb = 0xFFC9A86A,
    this.goldLightArgb = 0xFFD8BC85, this.cornerArgb = 0xFF0B0F0C,
  });

  /// Petal background (top) and its calm bottom shade.
  final int deepArgb;
  final int deepShadeArgb;

  /// Petal arc stroke.
  final int sageArgb;

  /// The one gold seed (edge + lighter heart).
  final int goldArgb;
  final int goldLightArgb;

  /// Corner fill when the icon must be opaque (iOS AppIcon).
  final int cornerArgb;

  /// Palette from a v23 bundle config, so studio/manifest/icon agree.
  factory SukoonPngIconStyle.fromBundleConfig(
          SukoonSystemBundleConfig config) =>
      SukoonPngIconStyle(
        deepArgb: _argbFromHex(config.deepColorHex),
        goldArgb: _argbFromHex(config.seedColorHex),
        cornerArgb: _argbFromHex(config.islandColorHex),
      );

  static int _argbFromHex(String hex) =>
      0xFF000000 | (int.tryParse(hex.replaceAll('#', ''), radix: 16) ?? 0x3E5C48);
  static String _hex(int argb) =>
      '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
  String get deepHex => _hex(deepArgb);
  String get goldHex => _hex(goldArgb);
  String get sageHex => _hex(sageArgb);
  String get cornerHex => _hex(cornerArgb);
}

/// Pure-Dart PNG encoder + petal/seed icon renderer. [generate]
/// draws the mark pixel by pixel (deep-green petal background with
/// one quiet small corner, sage petal arc with a gap, one gold seed
/// resting in the gap) with distance-based anti-aliasing, then
/// encodes real PNG bytes: signature, IHDR, IDAT (zlib stream of
/// stored blocks), IEND, table-driven CRC32 + Adler32. No `dart:io`,
/// no packages — app, web and CLI alike. Stored blocks are valid
/// everywhere; the price is size (RGBA raw: ~9 KB at 48px, ~4.2 MB
/// at 1024px). Optimize the bytes before shipping if that matters.
abstract final class SukoonPngIconGenerator {
  /// The bundle size set: Android densities, Play Store, App Store.
  static const List<int> sizes = <int>[48, 72, 96, 144, 192, 512, 1024];
  static const List<int> _signature = <int>[
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
  ];

  /// Render + encode one icon; [size] is the square edge (16–2048,
  /// so every iOS manifest size works). Corners are transparent
  /// unless [opaque] fills them with the island color — iOS
  /// AppIcons must be opaque, Android prefers the transparent petal.
  static Uint8List generate(int size,
      {SukoonPngIconStyle style = const SukoonPngIconStyle(),
      bool opaque = false}) {
    if (size < 16 || size > 2048) {
      throw ArgumentError.value(size, 'size', 'icon size must be 16..2048');
    }
    final int stride = 1 + size * 4;
    final Uint8List raw = Uint8List(stride * size);
    for (int y = 0; y < size; y++) {
      final int row = y * stride;
      raw[row] = 0; // filter: none
      for (int x = 0; x < size; x++) {
        final int argb = _pixel(x, y, size, style, opaque);
        final int o = row + 1 + x * 4;
        raw[o] = (argb >> 16) & 0xFF;
        raw[o + 1] = (argb >> 8) & 0xFF;
        raw[o + 2] = argb & 0xFF;
        raw[o + 3] = (argb >> 24) & 0xFF;
      }
    }
    return (BytesBuilder(copy: false)
          ..add(_signature)
          ..add(_chunk('IHDR', <int>[
            ..._be32(size), ..._be32(size),
            8, // bit depth
            6, // color type: RGBA
            0, 0, 0, // compression, filter, interlace
          ]))
          ..add(_chunk('IDAT', _zlibStored(raw)))
          ..add(_chunk('IEND', const <int>[])))
        .toBytes();
  }

  /// Every bundle size at once, keyed by edge pixels.
  static Map<int, Uint8List> generateAll(
          {SukoonPngIconStyle style = const SukoonPngIconStyle(),
          bool opaque = false}) =>
      <int, Uint8List>{
        for (final int size in sizes)
          size: generate(size, style: style, opaque: opaque),
      };

  /// Exact encoded length for [size] without rendering — stored
  /// blocks make the size a pure function of the edge.
  static int encodedLength(int size) {
    final int rawLength = size * (1 + size * 4);
    final int blocks = (rawLength + 65534) ~/ 65535;
    return 8 + (12 + 13) + (12 + 2 + blocks * 5 + rawLength + 4) + 12;
  }

  /// True when [bytes] start with the PNG signature.
  static bool isPng(List<int> bytes) {
    if (bytes.length < _signature.length) return false;
    for (int i = 0; i < _signature.length; i++) {
      if (bytes[i] != _signature[i]) return false;
    }
    return true;
  }

  /// IHDR header, or null when [bytes] are not a PNG whose first
  /// chunk is a well-formed IHDR.
  static ({int width, int height, int bitDepth, int colorType})? readIhdr(
      List<int> bytes) {
    if (!isPng(bytes) || bytes.length < 8 + 8 + 13) return null;
    if (String.fromCharCodes(bytes.sublist(12, 16)) != 'IHDR') return null;
    int be32(int o) => (bytes[o] << 24) | (bytes[o + 1] << 16) |
        (bytes[o + 2] << 8) | bytes[o + 3];
    return (width: be32(16), height: be32(20),
        bitDepth: bytes[24], colorType: bytes[25]);
  }

  /// Structural self-check: signature, IHDR (size + CRC), IEND tail.
  static bool verify(List<int> bytes, {int? expectedSize}) {
    final ({int width, int height, int bitDepth, int colorType})? ihdr =
        readIhdr(bytes);
    if (ihdr == null || ihdr.bitDepth != 8 || ihdr.colorType != 6) {
      return false;
    }
    if (expectedSize != null &&
        (ihdr.width != expectedSize || ihdr.height != expectedSize)) {
      return false;
    }
    final int storedCrc = (bytes[29] << 24) | (bytes[30] << 16) |
        (bytes[31] << 8) | bytes[32];
    if (storedCrc != crc32(bytes.sublist(12, 29))) return false;
    return bytes.length >= 12 &&
        String.fromCharCodes(bytes.sublist(bytes.length - 8, bytes.length - 4)) ==
            'IEND';
  }

  /// PNG CRC32 (IEEE polynomial), table-driven. Public for tests and
  /// for verifying chunks this generator did not write.
  static int crc32(List<int> bytes) {
    int crc = 0xFFFFFFFF;
    for (final int byte in bytes) {
      crc = _crcTable[(crc ^ byte) & 0xFF] ^ (crc >> 8);
    }
    return crc ^ 0xFFFFFFFF;
  }

  static final List<int> _crcTable = List<int>.generate(256, (int n) {
    int c = n;
    for (int k = 0; k < 8; k++) {
      c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
    }
    return c;
  }, growable: false);

  static List<int> _be32(int v) =>
      <int>[(v >> 24) & 0xFF, (v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF];

  static Uint8List _chunk(String type, List<int> data) {
    final List<int> typeBytes = type.codeUnits;
    return (BytesBuilder(copy: false)
          ..add(_be32(data.length))
          ..add(typeBytes)
          ..add(data)
          ..add(_be32(crc32(<int>[...typeBytes, ...data]))))
        .toBytes();
  }

  /// zlib stream (RFC 1950) of stored DEFLATE blocks (RFC 1951
  /// §3.2.4): header 0x78 0x01, ≤65535-byte blocks (final-flag byte,
  /// LEN, one's-complement NLEN), Adler32 tail.
  static Uint8List _zlibStored(Uint8List raw) {
    final BytesBuilder out = BytesBuilder(copy: false)..add(<int>[0x78, 0x01]);
    int offset = 0;
    while (true) {
      final int length = min(65535, raw.length - offset);
      final bool isFinal = offset + length >= raw.length;
      out.add(<int>[
        isFinal ? 1 : 0, length & 0xFF, (length >> 8) & 0xFF,
        (~length) & 0xFF, ((~length) >> 8) & 0xFF,
      ]);
      out.add(Uint8List.sublistView(raw, offset, offset + length));
      offset += length;
      if (isFinal) break;
    }
    out.add(_be32(_adler32(raw)));
    return out.toBytes();
  }

  static int _adler32(List<int> bytes) {
    int a = 1, b = 0;
    for (int i = 0; i < bytes.length; i++) {
      a += bytes[i];
      b += a;
      if (i % 4096 == 4095) {
        a %= 65521;
        b %= 65521;
      }
    }
    return ((b % 65521) << 16) | (a % 65521);
  }

  // Drawing, unit space (origin top-left): petal background r=0.30
  // with bottom-right r=0.096 (the 0.32 ratio); sage ring r=0.285
  // with a gap toward the small corner; gold seed at (0.62, 0.62),
  // r=0.085, inside the gap. Signed distances anti-alias every size.
  static int _pixel(int x, int y, int size, SukoonPngIconStyle style,
      bool opaque) {
    final double u = (x + 0.5) / size, v = (y + 0.5) / size;
    int argb = opaque ? style.cornerArgb : 0x00000000;

    final double bgCoverage = _coverage(_petalDistance(u, v), size);
    if (bgCoverage > 0) {
      argb = _over(argb, _lerpArgb(style.deepArgb, style.deepShadeArgb, v),
          bgCoverage);
    }

    final double dx = u - 0.5, dy = v - 0.5;
    final double dist = sqrt(dx * dx + dy * dy);
    double arcCoverage = _coverage((dist - 0.285).abs() - 0.027, size);
    if (arcCoverage > 0) {
      double gapDistance = (atan2(dy, dx) * 180 / pi - 45).abs();
      if (gapDistance > 180) gapDistance = 360 - gapDistance;
      arcCoverage *= ((gapDistance - 34) / 12).clamp(0.0, 1.0);
      if (arcCoverage > 0) argb = _over(argb, style.sageArgb, arcCoverage);
    }

    final double sx = u - 0.62, sy = v - 0.62;
    final double seedDist = sqrt(sx * sx + sy * sy);
    final double seedCoverage = _coverage(seedDist - 0.085, size);
    if (seedCoverage > 0) {
      argb = _over(argb,
          seedDist < 0.058 ? style.goldLightArgb : style.goldArgb,
          seedCoverage);
    }
    return opaque ? (0xFF000000 | (argb & 0xFFFFFF)) : argb;
  }

  /// Signed distance to the petal rounded square (negative inside).
  static double _petalDistance(double u, double v) {
    final double r = (u > 0.5 && v > 0.5) ? 0.30 * 0.32 : 0.30;
    final double qx = (u - 0.5).abs() - (0.5 - r);
    final double qy = (v - 0.5).abs() - (0.5 - r);
    final double outside =
        sqrt(max(qx, 0) * max(qx, 0) + max(qy, 0) * max(qy, 0));
    return outside + min(max(qx, qy), 0) - r;
  }

  /// Distance (unit space) → pixel coverage 0–1, one-pixel feather.
  static double _coverage(double distance, int size) =>
      (0.5 - distance * size).clamp(0.0, 1.0);

  static int _lerpArgb(int a, int b, double t) {
    int channel(int shift) {
      final int ca = (a >> shift) & 0xFF, cb = (b >> shift) & 0xFF;
      return (ca + (cb - ca) * t).round().clamp(0, 255);
    }

    return (channel(24) << 24) | (channel(16) << 16) |
        (channel(8) << 8) | channel(0);
  }

  /// Source-over composite of opaque [src] at [coverage] onto [dst].
  static int _over(int dst, int src, double coverage) {
    final double dstAlpha = ((dst >> 24) & 0xFF) / 255;
    final double outAlpha = coverage + dstAlpha * (1 - coverage);
    if (outAlpha <= 0) return 0;
    int channel(int shift) {
      final double s = ((src >> shift) & 0xFF).toDouble();
      final double d = ((dst >> shift) & 0xFF).toDouble();
      return ((s * coverage + d * dstAlpha * (1 - coverage)) / outAlpha)
          .round().clamp(0, 255);
    }

    return ((outAlpha * 255).round().clamp(0, 255) << 24) |
        (channel(16) << 16) | (channel(8) << 8) | channel(0);
  }
}

/// Where the generated PNGs belong: Android mipmap folders and the
/// iOS `AppIcon.appiconset/Contents.json`, as ready JSON listings.
abstract final class SukoonPngIconManifest {
  /// Android density → edge pixels for `ic_launcher.png`.
  static const Map<String, int> androidDensities = <String, int>{
    'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192,
  };

  static Map<String, Object?> androidMipmap(
          {SukoonPngIconStyle style = const SukoonPngIconStyle()}) =>
      <String, Object?>{
        'generator': 'SukoonPngIconGenerator (Sukoon UI v24)',
        'markAr': 'بتلة خضراء عميقة وقوس مريمي وبذرة ذهبية واحدة — بدون توهج',
        'colors': <String, Object?>{
          'deep': style.deepHex, 'sage': style.sageHex,
          'gold': style.goldHex, 'corner': style.cornerHex,
        },
        'mipmap': <Map<String, Object?>>[
          for (final MapEntry<String, int> e in androidDensities.entries)
            <String, Object?>{
              'density': e.key, 'sizePx': e.value,
              'path': 'android/app/src/main/res/mipmap-${e.key}/ic_launcher.png',
              'roundPath':
                  'android/app/src/main/res/mipmap-${e.key}/ic_launcher_round.png',
              'bytes': SukoonPngIconGenerator.encodedLength(e.value),
            },
        ],
        'playStore': <String, Object?>{
          'sizePx': 512, 'path': 'store/play/icon-512.png',
          'bytes': SukoonPngIconGenerator.encodedLength(512), 'opaque': true,
        },
        'adaptiveIconNoteAr': 'للأيقونة المتكيفة: نفس الرسم كطبقة أمامية داخل '
            'منطقة الأمان 66% وخلفية ثابتة بلون الجزيرة — البذرة والقوس داخلها أصلًا',
      };

  static String androidMipmapJson(
          {SukoonPngIconStyle style = const SukoonPngIconStyle()}) =>
      '${const JsonEncoder.withIndent('  ').convert(androidMipmap(style: style))}\n';

  /// `Contents.json` for `AppIcon.appiconset`; every entry is one
  /// [SukoonPngIconGenerator.generate] call with `opaque: true`
  /// (App Store icons carry no alpha).
  static Map<String, Object?> iosAppIconContents() {
    const List<(String, String, String, int)> entries =
        <(String, String, String, int)>[
      ('iphone', '20x20', '2x', 40), ('iphone', '20x20', '3x', 60),
      ('iphone', '29x29', '2x', 58), ('iphone', '29x29', '3x', 87),
      ('iphone', '40x40', '2x', 80), ('iphone', '40x40', '3x', 120),
      ('iphone', '60x60', '2x', 120), ('iphone', '60x60', '3x', 180),
      ('ipad', '20x20', '1x', 20), ('ipad', '20x20', '2x', 40),
      ('ipad', '29x29', '1x', 29), ('ipad', '29x29', '2x', 58),
      ('ipad', '40x40', '1x', 40), ('ipad', '40x40', '2x', 80),
      ('ipad', '76x76', '1x', 76), ('ipad', '76x76', '2x', 152),
      ('ipad', '83.5x83.5', '2x', 167), ('ios-marketing', '1024x1024', '1x', 1024),
    ];
    return <String, Object?>{
      'images': <Map<String, Object?>>[
        for (final (String idiom, String size, String scale, int px) in entries)
          <String, Object?>{'idiom': idiom, 'size': size, 'scale': scale,
              'filename': 'AppIcon-$px.png'},
      ],
      'info': <String, Object?>{'version': 1, 'author': 'Sukoon UI v24'},
    };
  }

  static String iosAppIconContentsJson() =>
      '${const JsonEncoder.withIndent('  ').convert(iosAppIconContents())}\n';

  /// One listing for the whole icon set (studio preview / CI check).
  static String bundleManifestJson(
      {SukoonPngIconStyle style = const SukoonPngIconStyle()}) {
    final Map<String, Object?> json = <String, Object?>{
      'sukoonLiveBundleVersion': sukoonLiveBundleVersion,
      'sizesPx': SukoonPngIconGenerator.sizes,
      'encodedBytes': <String, Object?>{
        for (final int size in SukoonPngIconGenerator.sizes)
          '$size': SukoonPngIconGenerator.encodedLength(size),
      },
      'android': androidMipmap(style: style),
      'iosAppIconContents': iosAppIconContents(),
      'noteAr': 'الملفات PNG حقيقية بمكعبات zlib مخزّنة بدون ضغط — '
          'مرّرها على مُحسِّن صور قبل النشر لو الحجم يهمك',
    };
    return '${const JsonEncoder.withIndent('  ').convert(json)}\n';
  }
}

/// Studio preview: the actual generated PNG (192px, rendered once)
/// on a frosted card with its size set. What you see is the file.
class SukoonPngIconPreview extends StatelessWidget {
  const SukoonPngIconPreview({super.key,
      this.style = const SukoonPngIconStyle(), this.iconSize = 96});
  final SukoonPngIconStyle style;
  final double iconSize;
  static Uint8List? _cached;
  static SukoonPngIconStyle? _cachedStyle;

  Uint8List get _bytes {
    if (_cached == null || !identical(_cachedStyle, style)) {
      _cached = SukoonPngIconGenerator.generate(192, style: style);
      _cachedStyle = style;
    }
    return _cached!;
  }

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: _ivory.withValues(alpha: 0.72), borderRadius: _petal(28),
            border: Border.all(color: _sage.withValues(alpha: 0.45)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
            Image.memory(_bytes, width: iconSize, height: iconSize,
                filterQuality: FilterQuality.medium),
            const SizedBox(width: 16),
            Flexible(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text('أيقونة البتلة والبذرة',
                    style: _style(16, FontWeight.w800, _island)),
                const SizedBox(height: 3),
                Text('PNG حقيقي بيتولّد دلوقتي — بدون أي مكتبة صور',
                    style: _style(12.5, FontWeight.w600, _deep)),
                const SizedBox(height: 9),
                Wrap(spacing: 6, runSpacing: 6, children: <Widget>[
                  for (final int size in SukoonPngIconGenerator.sizes)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _deep.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text('$size',
                          style: _style(11.5, FontWeight.w700, _deep),
                          textDirection: TextDirection.ltr),
                    ),
                ]),
              ],
            )),
          ]),
        ),
      );
}

// 3. Manifest merge check ----------------------------------------------------

enum SukoonManifestIssueSeverity {
  error('لازم يتصلّح', _clay),
  warning('يُفضّل يتصلّح', _gold),
  info('ملحوظة', _sage);

  const SukoonManifestIssueSeverity(this.labelAr, this.color);
  final String labelAr;
  final Color color;
}

enum SukoonManifestIssueKind {
  missingPermission, missingService, missingMetaData, missingKey,
  missingValue, conflict, duplicate, unexpectedDeclaration,
}

/// One merge problem, in Arabic, with the exact snippet that fixes it.
@immutable
class SukoonManifestIssue {
  const SukoonManifestIssue({required this.severity, required this.kind,
      required this.target, required this.messageAr, required this.fixSnippet});
  final SukoonManifestIssueSeverity severity;
  final SukoonManifestIssueKind kind;

  /// The permission / service / meta-data / key concerned.
  final String target;
  final String messageAr;

  /// Paste-ready XML (empty when the fix is a deletion).
  final String fixSnippet;

  Map<String, Object?> toJson() => <String, Object?>{
        'severity': severity.name, 'kind': kind.name, 'target': target,
        'messageAr': messageAr, 'fixSnippet': fixSnippet,
      };
}

/// The verdict of a merge check: every issue, plus how much of the
/// bundle was already in place.
@immutable
class SukoonManifestCheckReport {
  const SukoonManifestCheckReport({required this.platformAr,
      required this.issues, required this.requirementsChecked,
      required this.satisfiedCount});
  final String platformAr;
  final List<SukoonManifestIssue> issues;
  final int requirementsChecked;
  final int satisfiedCount;

  List<SukoonManifestIssue> get errors => issues
      .where((SukoonManifestIssue i) =>
          i.severity == SukoonManifestIssueSeverity.error)
      .toList(growable: false);
  List<SukoonManifestIssue> get warnings => issues
      .where((SukoonManifestIssue i) =>
          i.severity == SukoonManifestIssueSeverity.warning)
      .toList(growable: false);
  bool get isClean => errors.isEmpty && warnings.isEmpty;

  String get summaryAr => isClean
      ? 'سليم — كل متطلبات حزمة سكون موجودة في $platformAr '
          '($satisfiedCount من $requirementsChecked)'
      : '$platformAr: ${errors.length} لازم يتصلّح، '
          '${warnings.length} يُفضّل يتصلّح '
          '(موجود $satisfiedCount من $requirementsChecked)';

  /// Every fix snippet, de-duplicated, ready to paste in order.
  String get fixSnippets => <String>{
        for (final SukoonManifestIssue i in issues)
          if (i.fixSnippet.isNotEmpty) i.fixSnippet,
      }.join('\n');

  Map<String, Object?> toJson() => <String, Object?>{
        'platformAr': platformAr, 'isClean': isClean,
        'requirementsChecked': requirementsChecked,
        'satisfiedCount': satisfiedCount,
        'issues': issues.map((SukoonManifestIssue i) => i.toJson()).toList(),
      };
}

/// Verifies that a v23 system bundle actually landed in the app's
/// real `AndroidManifest.xml` / `Info.plist`.
///
/// Parsing is regex-based on the raw text (comments stripped first,
/// so the bundle's own explanatory comments never count as
/// declarations). It understands the shapes the bundle generates and
/// the shapes real manifests have — attribute order, self-closing
/// vs paired tags, fully-qualified service names — and reports
/// missing pieces, conflicts (wrong value, `exported="false"`,
/// sensitive declarations the bundle never asked for) and duplicates.
/// It reads strings only: it writes nothing and merges nothing.
abstract final class SukoonManifestMergeChecker {
  /// Check both files against one bundle config, one combined report.
  static SukoonManifestCheckReport checkBundle({
    required String androidManifestXml, required String infoPlistXml,
    SukoonSystemBundleConfig config = const SukoonSystemBundleConfig(),
  }) {
    final SukoonManifestCheckReport android =
        checkAndroidManifest(androidManifestXml, config: config);
    final SukoonManifestCheckReport ios =
        checkInfoPlist(infoPlistXml, config: config);
    return SukoonManifestCheckReport(
      platformAr: 'المانيفست وInfo.plist',
      issues: <SukoonManifestIssue>[...android.issues, ...ios.issues],
      requirementsChecked:
          android.requirementsChecked + ios.requirementsChecked,
      satisfiedCount: android.satisfiedCount + ios.satisfiedCount,
    );
  }

  static SukoonManifestCheckReport checkAndroidManifest(String xml,
      {SukoonSystemBundleConfig config = const SukoonSystemBundleConfig()}) {
    config.validate();
    final String text = _stripComments(xml);
    final List<SukoonManifestIssue> issues = <SukoonManifestIssue>[];
    int checked = 0, satisfied = 0;
    void issue(SukoonManifestIssueSeverity sev, SukoonManifestIssueKind kind,
            String target, String messageAr, String fix) =>
        issues.add(SukoonManifestIssue(severity: sev, kind: kind,
            target: target, messageAr: messageAr, fixSnippet: fix));

    // Permissions (uses-permission and its sdk-23 sibling).
    final Map<String, int> permissions = <String, int>{};
    for (final RegExpMatch m in RegExp(
            r'<uses-permission(?:-sdk-\d+)?\b([^>]*?)/?>').allMatches(text)) {
      final String? name = _attrs(m.group(1)! )['android:name'];
      if (name != null) permissions[name] = (permissions[name] ?? 0) + 1;
    }
    permissions.forEach((String name, int count) {
      if (count > 1) {
        issue(SukoonManifestIssueSeverity.warning,
            SukoonManifestIssueKind.duplicate, name,
            'التصريح $name متكرر $count مرات — سيب نسخة واحدة بس', '');
      }
    });
    void requirePermission(String name, String whyAr) {
      checked++;
      if (permissions.containsKey(name)) {
        satisfied++;
      } else {
        issue(SukoonManifestIssueSeverity.error,
            SukoonManifestIssueKind.missingPermission, name,
            'ناقص تصريح $name — $whyAr',
            '    <uses-permission android:name="$name" />');
      }
    }

    if (config.notifications) {
      requirePermission('android.permission.POST_NOTIFICATIONS',
          'من غيره الإشعارات مش هتظهر على أندرويد 13+');
    }
    if (config.foregroundService) {
      requirePermission('android.permission.FOREGROUND_SERVICE',
          'لازم لتشغيل خدمة المقدمة');
      if (config.mediaSession) {
        requirePermission(
            'android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK',
            'أندرويد 14+ بيطلب تصريح نوع الخدمة نفسه');
      }
    }
    if (config.backgroundAudio) {
      requirePermission('android.permission.WAKE_LOCK',
          'بيخلي التشغيل مكمل والشاشة مطفية');
    }
    if (config.smartNotifications) {
      requirePermission('android.permission.RECEIVE_BOOT_COMPLETED',
          'عشان ملخص الصباح يتعاد جدولته بعد إعادة التشغيل');
    }

    // Application element + icon.
    checked++;
    final RegExpMatch? appMatch =
        RegExp(r'<application\b([^>]*)>').firstMatch(text);
    if (appMatch == null) {
      issue(SukoonManifestIssueSeverity.error,
          SukoonManifestIssueKind.conflict, '<application>',
          'مفيش عنصر <application> أصلًا — ده مش مانيفست كامل',
          '    <application android:label="${config.appName}" '
              'android:icon="@mipmap/ic_launcher">');
    } else {
      satisfied++;
      if (config.appIcon &&
          !_attrs(appMatch.group(1)!).containsKey('android:icon')) {
        checked++;
        issue(SukoonManifestIssueSeverity.warning,
            SukoonManifestIssueKind.missingValue, 'android:icon',
            'عنصر <application> من غير android:icon — '
            'أيقونة البتلة مش مربوطة',
            '        android:icon="@mipmap/ic_launcher" '
                'android:roundIcon="@mipmap/ic_launcher_round"');
      } else if (config.appIcon) {
        checked++;
        satisfied++;
      }
    }

    // Meta-data (notification icon + seed color).
    final Map<String, Map<String, String>> meta = <String, Map<String, String>>{};
    final Map<String, int> metaCounts = <String, int>{};
    for (final RegExpMatch m
        in RegExp(r'<meta-data\b([^>]*?)/?>').allMatches(text)) {
      final Map<String, String> attrs = _attrs(m.group(1)!);
      final String? name = attrs['android:name'];
      if (name == null) continue;
      meta[name] = attrs;
      metaCounts[name] = (metaCounts[name] ?? 0) + 1;
    }
    metaCounts.forEach((String name, int count) {
      if (count > 1) {
        issue(SukoonManifestIssueSeverity.warning,
            SukoonManifestIssueKind.duplicate, name,
            'الـmeta-data ‏$name متكررة $count مرات — الأخيرة هي اللي بتكسب، '
            'سيب واحدة', '');
      }
    });
    if (config.notifications) {
      checked++;
      if (meta.containsKey('sukoon.notification.icon')) {
        satisfied++;
      } else {
        issue(SukoonManifestIssueSeverity.error,
            SukoonManifestIssueKind.missingMetaData, 'sukoon.notification.icon',
            'ناقصة أيقونة الإشعارات الافتراضية (بذرة سكون)',
            '        <meta-data android:name="sukoon.notification.icon"\n'
                '            android:resource="@drawable/ic_sukoon_seed" />');
      }
      checked++;
      final String? color = meta['sukoon.notification.color']?['android:value'];
      if (color == null) {
        issue(SukoonManifestIssueSeverity.error,
            SukoonManifestIssueKind.missingMetaData, 'sukoon.notification.color',
            'ناقص لون الإشعارات الذهبي',
            '        <meta-data android:name="sukoon.notification.color"\n'
                '            android:value="${config.seedColorHex}" />');
      } else if (color.toUpperCase() != config.seedColorHex.toUpperCase()) {
        issue(SukoonManifestIssueSeverity.warning,
            SukoonManifestIssueKind.conflict, 'sukoon.notification.color',
            'لون الإشعارات $color مختلف عن بذرة الحزمة '
            '${config.seedColorHex} — وحّدهم عشان الهوية متتشتتش',
            '        <meta-data android:name="sukoon.notification.color"\n'
                '            android:value="${config.seedColorHex}" />');
      } else {
        satisfied++;
      }
    }

    // Services.
    final List<({String name, Map<String, String> attrs, String body})>
        services = <({String name, Map<String, String> attrs, String body})>[];
    for (final RegExpMatch m in RegExp(
            r'<service\b([^>]*?)(/>|>(.*?)</service>)', dotAll: true)
        .allMatches(text)) {
      final Map<String, String> attrs = _attrs(m.group(1)!);
      services.add((name: attrs['android:name'] ?? '', attrs: attrs,
          body: m.group(3) ?? ''));
    }
    final Map<String, int> serviceCounts = <String, int>{};
    for (final ({String name, Map<String, String> attrs, String body}) s
        in services) {
      if (s.name.isNotEmpty) {
        serviceCounts[s.name] = (serviceCounts[s.name] ?? 0) + 1;
      }
    }
    serviceCounts.forEach((String name, int count) {
      if (count > 1) {
        issue(SukoonManifestIssueSeverity.error,
            SukoonManifestIssueKind.duplicate, name,
            'الخدمة $name معرّفة $count مرات — أندرويد هيتلخبط، سيب تعريف واحد',
            '');
      }
    });
    ({String name, Map<String, String> attrs, String body})? findService(
        String simpleName) {
      for (final ({String name, Map<String, String> attrs, String body}) s
          in services) {
        if (s.name == simpleName || s.name.endsWith('.$simpleName')) return s;
      }
      return null;
    }

    if (config.mediaSession || config.foregroundService) {
      checked++;
      final ({String name, Map<String, String> attrs, String body})? svc =
          findService('SukoonMediaSessionService');
      if (svc == null) {
        issue(SukoonManifestIssueSeverity.error,
            SukoonManifestIssueKind.missingService, 'SukoonMediaSessionService',
            'ناقصة خدمة جلسة الوسائط — أزرار شاشة القفل والبلوتوث '
            'مش هيشتغلوا',
            '        <service\n'
                '            android:name=".SukoonMediaSessionService"\n'
                '            android:exported="true"\n'
                '${config.foregroundService && config.mediaSession ? '            android:foregroundServiceType="mediaPlayback"\n' : ''}'
                '            android:label="${config.appName}">\n'
                '            <intent-filter>\n'
                '                <action android:name="androidx.media3.session.MediaSessionService" />\n'
                '                <action android:name="android.media.session.MediaSessionService" />\n'
                '            </intent-filter>\n'
                '        </service>');
      } else {
        satisfied++;
        checked++;
        if (svc.attrs['android:exported'] != 'true') {
          issue(SukoonManifestIssueSeverity.error,
              SukoonManifestIssueKind.conflict, 'SukoonMediaSessionService',
              'خدمة الوسائط مش exported="true" — النظام والبلوتوث '
              'مش هيقدروا يتصلوا بيها',
              '            android:exported="true"');
        } else {
          satisfied++;
        }
        if (config.foregroundService && config.mediaSession) {
          checked++;
          final String type = svc.attrs['android:foregroundServiceType'] ?? '';
          if (!type.split('|').contains('mediaPlayback')) {
            issue(SukoonManifestIssueSeverity.error,
                SukoonManifestIssueKind.conflict, 'SukoonMediaSessionService',
                'ناقص android:foregroundServiceType="mediaPlayback" — '
                'أندرويد 14+ هيرفض تشغيل الخدمة',
                '            android:foregroundServiceType="mediaPlayback"');
          } else {
            satisfied++;
          }
        }
        checked++;
        if (!svc.body.contains('androidx.media3.session.MediaSessionService')) {
          issue(SukoonManifestIssueSeverity.warning,
              SukoonManifestIssueKind.missingValue, 'SukoonMediaSessionService',
              'الخدمة من غير intent-filter بتاع Media3 — '
              'أندرويد أوتو وشاشة القفل مش هيلاقوها',
              '            <intent-filter>\n'
                  '                <action android:name="androidx.media3.session.MediaSessionService" />\n'
                  '                <action android:name="android.media.session.MediaSessionService" />\n'
                  '            </intent-filter>');
        } else {
          satisfied++;
        }
      }
    }

    final ({String name, Map<String, String> attrs, String body})? listener =
        findService('SukoonNotificationListenerService');
    if (config.notificationListener) {
      checked++;
      if (listener == null) {
        issue(SukoonManifestIssueSeverity.error,
            SukoonManifestIssueKind.missingService,
            'SukoonNotificationListenerService',
            'المركز الذكي مفعّل في الحزمة بس خدمة قراءة الإشعارات '
            'مش معرّفة في المانيفست',
            '        <service\n'
                '            android:name=".SukoonNotificationListenerService"\n'
                '            android:exported="true"\n'
                '            android:permission="android.permission.BIND_NOTIFICATION_LISTENER_SERVICE">\n'
                '            <intent-filter>\n'
                '                <action android:name="android.service.notification.NotificationListenerService" />\n'
                '            </intent-filter>\n'
                '        </service>');
      } else {
        satisfied++;
        checked++;
        if (listener.attrs['android:permission'] !=
            'android.permission.BIND_NOTIFICATION_LISTENER_SERVICE') {
          issue(SukoonManifestIssueSeverity.error,
              SukoonManifestIssueKind.conflict,
              'SukoonNotificationListenerService',
              'خدمة قراءة الإشعارات من غير تصريح '
              'BIND_NOTIFICATION_LISTENER_SERVICE — النظام مش هيشغّلها',
              '            android:permission="android.permission.'
                  'BIND_NOTIFICATION_LISTENER_SERVICE"');
        } else {
          satisfied++;
        }
      }
    } else if (listener != null) {
      issue(SukoonManifestIssueSeverity.warning,
          SukoonManifestIssueKind.unexpectedDeclaration,
          'SukoonNotificationListenerService',
          'خدمة قراءة إشعارات التطبيقات التانية معرّفة رغم إن الحزمة '
          'مش مفعّلاها — دي صلاحية حساسة وسياسة المتجر بتطلب تبرير، '
          'شيلها لو مش مقصودة', '');
    }

    return SukoonManifestCheckReport(platformAr: 'AndroidManifest.xml',
        issues: issues, requirementsChecked: checked,
        satisfiedCount: satisfied);
  }

  static SukoonManifestCheckReport checkInfoPlist(String plist,
      {SukoonSystemBundleConfig config = const SukoonSystemBundleConfig()}) {
    config.validate();
    final String text = _stripComments(plist);
    final List<SukoonManifestIssue> issues = <SukoonManifestIssue>[];
    int checked = 0, satisfied = 0;
    void issue(SukoonManifestIssueSeverity sev, SukoonManifestIssueKind kind,
            String target, String messageAr, String fix) =>
        issues.add(SukoonManifestIssue(severity: sev, kind: kind,
            target: target, messageAr: messageAr, fixSnippet: fix));

    // key → (kind, string value, array values); duplicates counted.
    final Map<String, ({String kind, String? value, List<String> array})>
        entries = <String, ({String kind, String? value, List<String> array})>{};
    final Map<String, int> keyCounts = <String, int>{};
    for (final RegExpMatch m in RegExp(r'<key>([^<]+)</key>').allMatches(text)) {
      final String key = m.group(1)!.trim();
      keyCounts[key] = (keyCounts[key] ?? 0) + 1;
    }
    keyCounts.forEach((String key, int count) {
      if (count > 1) {
        issue(SukoonManifestIssueSeverity.warning,
            SukoonManifestIssueKind.duplicate, key,
            'المفتاح $key متكرر $count مرات في Info.plist — '
            'الأخير بيكسب وده بيلخبط، سيب نسخة واحدة', '');
      }
    });
    final RegExp entryPattern = RegExp(
        r'<key>([^<]+)</key>\s*(<true\s*/>|<false\s*/>|'
        r'<string>([^<]*)</string>|<array>(.*?)</array>)',
        dotAll: true);
    for (final RegExpMatch m in entryPattern.allMatches(text)) {
      final String key = m.group(1)!.trim();
      final String raw = m.group(2)!;
      if (raw.startsWith('<true')) {
        entries[key] = (kind: 'true', value: null, array: const <String>[]);
      } else if (raw.startsWith('<false')) {
        entries[key] = (kind: 'false', value: null, array: const <String>[]);
      } else if (raw.startsWith('<array')) {
        entries[key] = (
          kind: 'array', value: null,
          array: RegExp(r'<string>([^<]*)</string>')
              .allMatches(m.group(4) ?? '')
              .map((RegExpMatch s) => s.group(1)!.trim())
              .toList(growable: false),
        );
      } else {
        entries[key] =
            (kind: 'string', value: m.group(3)?.trim(), array: const <String>[]);
      }
    }

    checked++;
    final String? displayName = entries['CFBundleDisplayName']?.value;
    if (displayName == null) {
      issue(SukoonManifestIssueSeverity.warning,
          SukoonManifestIssueKind.missingKey, 'CFBundleDisplayName',
          'ناقص اسم التطبيق المعروض CFBundleDisplayName',
          '<key>CFBundleDisplayName</key>\n<string>${config.appName}</string>');
    } else if (displayName != config.appName) {
      issue(SukoonManifestIssueSeverity.info,
          SukoonManifestIssueKind.conflict, 'CFBundleDisplayName',
          'الاسم المعروض «$displayName» مختلف عن اسم الحزمة '
          '«${config.appName}» — لو مقصود سيبه',
          '<key>CFBundleDisplayName</key>\n<string>${config.appName}</string>');
      satisfied++;
    } else {
      satisfied++;
    }

    // Background modes: required ones present, unasked ones flagged
    // (App Review checks every declared mode).
    final Map<String, bool> modes = <String, bool>{
      'audio': config.backgroundAudio,
      'remote-notification': config.pushNotifications,
      'fetch': config.smartNotifications,
    };
    final List<String> declaredModes =
        entries['UIBackgroundModes']?.array ?? const <String>[];
    modes.forEach((String mode, bool required) {
      if (required) {
        checked++;
        if (declaredModes.contains(mode)) {
          satisfied++;
        } else {
          issue(SukoonManifestIssueSeverity.error,
              SukoonManifestIssueKind.missingValue, 'UIBackgroundModes:$mode',
              'ناقص وضع الخلفية $mode في UIBackgroundModes — '
              'الميزة هتقف أول ما التطبيق يروح الخلفية',
              '<key>UIBackgroundModes</key>\n<array>\n'
                  '${modes.entries.where((MapEntry<String, bool> e) => e.value).map((MapEntry<String, bool> e) => '    <string>${e.key}</string>').join('\n')}\n'
                  '</array>');
        }
      } else if (declaredModes.contains(mode)) {
        issue(SukoonManifestIssueSeverity.warning,
            SukoonManifestIssueKind.unexpectedDeclaration,
            'UIBackgroundModes:$mode',
            'وضع الخلفية $mode معلن رغم إن الحزمة مش مفعّلاه — '
            'مراجعة آبل بتسأل عن كل وضع، شيله لو مش مستخدم', '');
      }
    });

    if (config.liveActivities) {
      checked++;
      final String? live = entries['NSSupportsLiveActivities']?.kind;
      if (live == null) {
        issue(SukoonManifestIssueSeverity.error,
            SukoonManifestIssueKind.missingKey, 'NSSupportsLiveActivities',
            'ناقص NSSupportsLiveActivities — الجزيرة الحية مش هتظهر '
            'على الآيفون',
            '<key>NSSupportsLiveActivities</key>\n<true/>');
      } else if (live != 'true') {
        issue(SukoonManifestIssueSeverity.error,
            SukoonManifestIssueKind.conflict, 'NSSupportsLiveActivities',
            'NSSupportsLiveActivities مقفولة (false) رغم إن الحزمة '
            'مفعّلة الأنشطة الحية',
            '<key>NSSupportsLiveActivities</key>\n<true/>');
      } else {
        satisfied++;
      }
      if (!entries.containsKey('NSSupportsLiveActivitiesFrequentUpdates')) {
        issue(SukoonManifestIssueSeverity.info,
            SukoonManifestIssueKind.missingKey,
            'NSSupportsLiveActivitiesFrequentUpdates',
            'مفتاح التحديثات المتكررة مش مكتوب — الافتراضي مقفول، '
            'وهو الصح للاستخدام الهادئ',
            '<key>NSSupportsLiveActivitiesFrequentUpdates</key>\n<false/>');
      }
    } else if (entries['NSSupportsLiveActivities']?.kind == 'true') {
      issue(SukoonManifestIssueSeverity.info,
          SukoonManifestIssueKind.unexpectedDeclaration,
          'NSSupportsLiveActivities',
          'الأنشطة الحية مفعّلة في Info.plist رغم إن الحزمة قافلاها — '
          'لو مقصود سيبها', '');
    }

    if (config.smartNotifications) {
      checked++;
      final String identifier =
          '${config.effectiveIosBundleId}.morning-summary';
      final List<String> permitted =
          entries['BGTaskSchedulerPermittedIdentifiers']?.array ??
              const <String>[];
      if (permitted.contains(identifier)) {
        satisfied++;
      } else {
        issue(SukoonManifestIssueSeverity.error,
            SukoonManifestIssueKind.missingValue,
            'BGTaskSchedulerPermittedIdentifiers',
            'ناقص معرّف مهمة ملخص الصباح $identifier — '
            'iOS هيرفض جدولتها',
            '<key>BGTaskSchedulerPermittedIdentifiers</key>\n<array>\n'
                '    <string>$identifier</string>\n</array>');
      }
    }

    return SukoonManifestCheckReport(platformAr: 'Info.plist',
        issues: issues, requirementsChecked: checked,
        satisfiedCount: satisfied);
  }

  static String _stripComments(String xml) =>
      xml.replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '');

  static Map<String, String> _attrs(String tagBody) {
    final Map<String, String> attrs = <String, String>{};
    for (final RegExpMatch m
        in RegExp(r'''([\w:.-]+)\s*=\s*"([^"]*)"|([\w:.-]+)\s*=\s*[']([^']*)[']''')
            .allMatches(tagBody)) {
      final String? name = m.group(1) ?? m.group(3);
      final String? value = m.group(2) ?? m.group(4);
      if (name != null && value != null) attrs[name] = value;
    }
    return attrs;
  }
}

/// Frosted report card for a merge check — summary first, then the
/// issues in severity order with their targets.
class SukoonManifestCheckCard extends StatelessWidget {
  const SukoonManifestCheckCard({super.key, required this.report,
      this.maxIssues = 6});
  final SukoonManifestCheckReport report;
  final int maxIssues;

  @override
  Widget build(BuildContext context) {
    final List<SukoonManifestIssue> shown =
        report.issues.take(maxIssues).toList(growable: false);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _ivory.withValues(alpha: 0.72), borderRadius: _petal(28),
          border: Border.all(color: _sage.withValues(alpha: 0.45)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(children: <Widget>[
              Icon(report.isClean
                      ? Icons.verified_rounded : Icons.fact_check_rounded,
                  size: 20, color: report.isClean ? _deep : _clay),
              const SizedBox(width: 8),
              Expanded(child: Text('فحص دمج حزمة النظام',
                  style: _style(15.5, FontWeight.w800, _island))),
              const _SeedDot(size: 7),
            ]),
            const SizedBox(height: 7),
            Text(report.summaryAr,
                style: _style(13, FontWeight.w700, _deep)),
            for (final SukoonManifestIssue issue in shown) ...<Widget>[
              const SizedBox(height: 10),
              Row(crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: _SeedDot(size: 7, color: issue.severity.color),
                ),
                const SizedBox(width: 8),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(issue.messageAr,
                        style: _style(12.5, FontWeight.w600, _island)),
                    Text(issue.target,
                        style: _style(11, FontWeight.w700,
                            _deep.withValues(alpha: 0.75)),
                        textDirection: TextDirection.ltr),
                  ],
                )),
              ]),
            ],
            if (report.issues.length > shown.length) ...<Widget>[
              const SizedBox(height: 10),
              Text('و${report.issues.length - shown.length} ملحوظة كمان…',
                  style: _style(12, FontWeight.w700, _deep)),
            ],
          ],
        ),
      ),
    );
  }
}
