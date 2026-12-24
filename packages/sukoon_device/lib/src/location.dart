// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// SukoonLocation — position in two lines, plus a Sukoon location
// card. Service-off, denied and unsupported states are data, not
// exceptions.

import 'dart:async';
import 'dart:math' as math;

import 'package:geolocator/geolocator.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import 'device_common.dart';

/// Why a location reading looks the way it does.
enum SukoonLocationStatus {
  available('الموقع متاح'),
  serviceDisabled('خدمة الموقع مغلقة'),
  denied('إذن الموقع مرفوض'),
  deniedForever('إذن الموقع مرفوض نهائيًا'),
  unavailable('الموقع غير متاح على هذا الجهاز'),
  demo('موقع تجريبي');

  const SukoonLocationStatus(this.arabicLabel);

  /// Arabic display name.
  final String arabicLabel;
}

/// One location reading: coordinates when available, plus the reason
/// when they are not.
class SukoonLocationSnapshot {
  const SukoonLocationSnapshot({
    required this.status,
    this.position,
    this.permission,
  });

  /// Outcome of the reading.
  final SukoonLocationStatus status;

  /// Raw geolocator position, when available.
  final Position? position;

  /// Permission state observed, when known.
  final LocationPermission? permission;

  /// Whether coordinates are present.
  bool get isAvailable => position != null;

  /// Latitude, when available.
  double? get latitude => position?.latitude;

  /// Longitude, when available.
  double? get longitude => position?.longitude;

  /// Horizontal accuracy in metres, when reported.
  double? get accuracyMeters =>
      (position?.hasAccuracy ?? false) ? position!.accuracy : null;

  /// «٣٠٫٠٤٤٤، ٣١٫٢٣٥٧» style coordinates (Arabic digits), or the
  /// status label when unavailable.
  String get arabicCoordinates {
    final Position? p = position;
    if (p == null) return status.arabicLabel;
    String fmt(double v) =>
        sukoonArabicDigits(v.toStringAsFixed(4)).replaceAll('.', '٫');
    return '${fmt(p.latitude)}، ${fmt(p.longitude)}';
  }

  /// «دقة ±١٠ م» when accuracy is known.
  String? get arabicAccuracy {
    final double? a = accuracyMeters;
    if (a == null) return null;
    return 'دقة ±${sukoonArabicDigits(a.round())} م';
  }

  /// OpenStreetMap link for the coordinates (no API key needed).
  String? get mapsUrl {
    final Position? p = position;
    if (p == null) return null;
    return 'https://www.openstreetmap.org/'
        '?mlat=${p.latitude}&mlon=${p.longitude}#map=16/'
        '${p.latitude}/${p.longitude}';
  }

  @override
  String toString() => 'SukoonLocationSnapshot($status, $latitude, $longitude)';
}

/// Location in two lines:
///
/// ```dart
/// final snap = await SukoonLocation.current();
/// SukoonLocationCard.live()
/// ```
abstract final class SukoonLocation {
  /// Demo coordinates (Cairo) for [current]'s `demoFallback`, clearly
  /// labelled [SukoonLocationStatus.demo] so fake data never poses
  /// as real.
  static SukoonLocationSnapshot demoSnapshot() => SukoonLocationSnapshot(
    status: SukoonLocationStatus.demo,
    position: Position(
      latitude: 30.0444,
      longitude: 31.2357,
      timestamp: DateTime.now(),
      accuracy: 25,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
      hasAccuracy: true,
    ),
  );

  /// Pure haversine distance in metres. Unit-tested.
  static double distanceMeters(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadius = 6371000;
    double rad(double deg) => deg * math.pi / 180;
    final double dLat = rad(lat2 - lat1);
    final double dLon = rad(lon2 - lon1);
    final double a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(rad(lat1)) *
            math.cos(rad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return earthRadius * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  /// «على بعد ٣٥٠ م» / «على بعد ٢٫٤ كم». Pure.
  static String arabicDistance(double meters) {
    if (meters < 1000) {
      return 'على بعد ${sukoonArabicDigits(meters.round())} م';
    }
    final String km = (meters / 1000).toStringAsFixed(1);
    return 'على بعد ${sukoonArabicDigits(km).replaceAll('.', '٫')} كم';
  }

  /// One guarded reading. Requests permission when needed (unless
  /// [requestIfNeeded] is false). Never throws; with [demoFallback]
  /// an unavailable reading becomes the labelled Cairo demo point —
  /// handy for screenshots and desktop development.
  static Future<SukoonLocationSnapshot> current({
    LocationAccuracy accuracy = LocationAccuracy.high,
    bool requestIfNeeded = true,
    Duration? timeLimit = const Duration(seconds: 15),
    bool demoFallback = false,
  }) async {
    final SukoonLocationSnapshot snap = await _current(
      accuracy: accuracy,
      requestIfNeeded: requestIfNeeded,
      timeLimit: timeLimit,
    );
    if (!snap.isAvailable && demoFallback) return demoSnapshot();
    return snap;
  }

  static Future<SukoonLocationSnapshot> _current({
    required LocationAccuracy accuracy,
    required bool requestIfNeeded,
    required Duration? timeLimit,
  }) async {
    final bool serviceEnabled = await sukoonDeviceGuard(
      () => Geolocator.isLocationServiceEnabled(),
      false,
    );
    if (!serviceEnabled) {
      return const SukoonLocationSnapshot(
        status: SukoonLocationStatus.serviceDisabled,
      );
    }
    LocationPermission permission = await sukoonDeviceGuard(
      () => Geolocator.checkPermission(),
      LocationPermission.unableToDetermine,
    );
    if (permission == LocationPermission.denied && requestIfNeeded) {
      permission = await sukoonDeviceGuard(
        () => Geolocator.requestPermission(),
        LocationPermission.denied,
      );
    }
    switch (permission) {
      case LocationPermission.denied:
        return SukoonLocationSnapshot(
          status: SukoonLocationStatus.denied,
          permission: permission,
        );
      case LocationPermission.deniedForever:
        return SukoonLocationSnapshot(
          status: SukoonLocationStatus.deniedForever,
          permission: permission,
        );
      case LocationPermission.unableToDetermine:
        return SukoonLocationSnapshot(
          status: SukoonLocationStatus.unavailable,
          permission: permission,
        );
      case LocationPermission.whileInUse:
      case LocationPermission.always:
        break;
    }
    final Position? position = await sukoonDeviceGuard<Position?>(
      () => Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: accuracy,
          timeLimit: timeLimit,
        ),
      ),
      null,
    );
    if (position == null) {
      // Last known is better than nothing, still labelled available.
      final Position? last = await sukoonDeviceGuard<Position?>(
        () => Geolocator.getLastKnownPosition(),
        null,
      );
      if (last != null) {
        return SukoonLocationSnapshot(
          status: SukoonLocationStatus.available,
          position: last,
          permission: permission,
        );
      }
      return SukoonLocationSnapshot(
        status: SukoonLocationStatus.unavailable,
        permission: permission,
      );
    }
    return SukoonLocationSnapshot(
      status: SukoonLocationStatus.available,
      position: position,
      permission: permission,
    );
  }

  /// Live position stream (guarded: platform errors become an
  /// unavailable snapshot, never a stream error).
  static Stream<SukoonLocationSnapshot> watch({
    LocationAccuracy accuracy = LocationAccuracy.high,
    int distanceFilterMeters = 10,
  }) {
    late StreamController<SukoonLocationSnapshot> controller;
    StreamSubscription<Position>? sub;
    controller = StreamController<SukoonLocationSnapshot>(
      onListen: () {
        unawaited(current(accuracy: accuracy).then(controller.add));
        sub = sukoonDeviceGuardSync<StreamSubscription<Position>?>(
          () =>
              Geolocator.getPositionStream(
                locationSettings: LocationSettings(
                  accuracy: accuracy,
                  distanceFilter: distanceFilterMeters,
                ),
              ).listen(
                (Position p) {
                  if (!controller.isClosed) {
                    controller.add(
                      SukoonLocationSnapshot(
                        status: SukoonLocationStatus.available,
                        position: p,
                      ),
                    );
                  }
                },
                onError: (Object _) {
                  if (!controller.isClosed) {
                    controller.add(
                      const SukoonLocationSnapshot(
                        status: SukoonLocationStatus.unavailable,
                      ),
                    );
                  }
                },
              ),
          null,
        );
      },
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }

  /// Opens OS location settings. Guarded.
  static Future<bool> openLocationSettings() =>
      sukoonDeviceGuard(() => Geolocator.openLocationSettings(), false);

  /// Opens this app's OS settings page. Guarded.
  static Future<bool> openAppSettings() =>
      sukoonDeviceGuard(() => Geolocator.openAppSettings(), false);
}

/// A Sukoon location card: petal medallion, coordinates, accuracy
/// chip and a refresh action. Use [SukoonLocationCard.live] to fetch
/// on its own, or pass a [snapshot] you already have.
class SukoonLocationCard extends StatefulWidget {
  /// Card bound to an existing [snapshot] (refresh calls [onRefresh]).
  const SukoonLocationCard({
    super.key,
    required this.snapshot,
    this.title = 'موقعك الحالي',
    this.onRefresh,
    this.onTap,
  }) : live = false,
       demoFallback = false;

  /// Card that fetches (and refreshes) the position itself.
  const SukoonLocationCard.live({
    super.key,
    this.title = 'موقعك الحالي',
    this.onTap,
    this.demoFallback = false,
  }) : snapshot = null,
       onRefresh = null,
       live = true;

  /// Reading to display (null in live mode until fetched).
  final SukoonLocationSnapshot? snapshot;

  /// Card headline.
  final String title;

  /// Refresh handler for the bound constructor.
  final VoidCallback? onRefresh;

  /// Tap handler (e.g. open a map).
  final VoidCallback? onTap;

  /// Whether this card fetches by itself.
  final bool live;

  /// Live mode: fall back to the labelled demo point when the
  /// platform has no location (desktop screenshots).
  final bool demoFallback;

  @override
  State<SukoonLocationCard> createState() => _SukoonLocationCardState();
}

class _SukoonLocationCardState extends State<SukoonLocationCard> {
  SukoonLocationSnapshot? _snap;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _snap = widget.snapshot;
    if (widget.live) unawaited(_fetch());
  }

  @override
  void didUpdateWidget(SukoonLocationCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.snapshot != null) _snap = widget.snapshot;
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    final SukoonLocationSnapshot snap = await SukoonLocation.current(
      demoFallback: widget.demoFallback,
    );
    if (!mounted) return;
    setState(() {
      _snap = snap;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonLocationSnapshot? snap = _snap;
    final bool available = snap?.isAvailable ?? false;
    return SukoonGlassCard(
      onTap: widget.onTap,
      child: Row(
        children: <Widget>[
          Container(
            width: 52,
            height: 52,
            decoration: ShapeDecoration(
              color: available
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHighest,
              shape: const SukoonPetalBorder(radius: 20, seedRadius: 9),
            ),
            child: Icon(
              available
                  ? Icons.location_on_rounded
                  : Icons.location_off_rounded,
              size: 27,
              color: available
                  ? scheme.onPrimaryContainer
                  : scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: SukoonSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        widget.title,
                        style: theme.textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (snap?.status == SukoonLocationStatus.demo) ...<Widget>[
                      const SizedBox(width: SukoonSpacing.xs),
                      Chip(
                        label: const Text('تجريبي'),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  _loading && snap == null
                      ? 'جارٍ تحديد الموقع…'
                      : (snap?.arabicCoordinates ?? 'الموقع غير متاح'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (snap?.arabicAccuracy != null)
                  Text(
                    snap!.arabicAccuracy!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'تحديث الموقع',
            onPressed: _loading
                ? null
                : (widget.live ? _fetch : widget.onRefresh),
            icon: _loading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  )
                : const Icon(Icons.my_location_rounded),
          ),
        ],
      ),
    );
  }
}
