// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// تجميع النقاط القريبة — simple, deterministic grid clustering.
//
// No plugin, no isolate: points are bucketed into a lat/lng grid whose
// cell shrinks as you zoom in. Good enough for hundreds of pins and
// trivially unit-testable; swap in a real clusterer later if you ever
// render tens of thousands.

import 'package:latlong2/latlong.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import 'geo.dart';

/// A group of nearby points rendered as one seed bubble (or a single pin
/// when [isSingle]).
@immutable
class SukoonCluster {
  const SukoonCluster({required this.points, required this.center});

  final List<SukoonMapPoint> points;

  /// Centroid of [points] — where the bubble sits.
  final LatLng center;

  bool get isSingle => points.length == 1;
  int get count => points.length;
  SukoonMapPoint get first => points.first;
}

/// Grid clustering helper — pure functions, safe to call in build for
/// modest point counts (it is O(n)).
abstract final class SukoonClusterer {
  /// Grid cell size in degrees for a map [zoom] level.
  ///
  /// zoom 10 → 0.088° (~9 km), 13 → 0.011° (~1.2 km), 16 → 0.0014°
  /// (~150 m): pins merge when they would visually overlap.
  static double cellDegreesForZoom(double zoom) {
    final double z = zoom.clamp(0, 20);
    // 90 / 2^z, computed without dart:math pow for exactness at integers.
    double cell = 90;
    for (int i = 0; i < z.floor(); i++) {
      cell /= 2;
    }
    return cell;
  }

  /// Groups [points] that fall into the same grid cell at [zoom].
  ///
  /// Order is stable: clusters appear in first-seen order and points keep
  /// their input order inside a cluster. Pass [cellDegrees] to override
  /// the zoom-derived cell (e.g. in tests).
  static List<SukoonCluster> cluster(
    List<SukoonMapPoint> points, {
    required double zoom,
    double? cellDegrees,
  }) {
    if (points.isEmpty) return const <SukoonCluster>[];
    final double cell = cellDegrees ?? cellDegreesForZoom(zoom);
    if (cell <= 0) {
      return <SukoonCluster>[
        for (final SukoonMapPoint p in points)
          SukoonCluster(points: <SukoonMapPoint>[p], center: p.position),
      ];
    }
    final Map<(int, int), List<SukoonMapPoint>> buckets =
        <(int, int), List<SukoonMapPoint>>{};
    for (final SukoonMapPoint point in points) {
      final (int, int) key = (
        (point.position.latitude / cell).floor(),
        (point.position.longitude / cell).floor(),
      );
      buckets.putIfAbsent(key, () => <SukoonMapPoint>[]).add(point);
    }
    return <SukoonCluster>[
      for (final List<SukoonMapPoint> group in buckets.values)
        SukoonCluster(points: group, center: _centroid(group)),
    ];
  }

  static LatLng _centroid(List<SukoonMapPoint> points) {
    double lat = 0;
    double lng = 0;
    for (final SukoonMapPoint p in points) {
      lat += p.position.latitude;
      lng += p.position.longitude;
    }
    return LatLng(lat / points.length, lng / points.length);
  }
}
