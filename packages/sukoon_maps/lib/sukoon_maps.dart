// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Maps — the optional maps adapter for Sukoon UI v12.
///
/// Calm flutter_map tiles (OSM / CARTO light+dark following the theme),
/// signature seed pins, route polylines, grid clustering, a place card
/// and floating camera controls — Arabic RTL first, attribution always
/// shown, and a no-network mode (`enableTiles: false`) for tests and
/// offline previews.
///
/// ```dart
/// import 'package:sukoon_maps/sukoon_maps.dart';
///
/// SukoonMap(
///   points: SukoonCairoDemo.points,
///   route: SukoonCairoDemo.route,
///   onPointTap: (point) => showPlace(point),
/// )
/// ```
///
/// Contract: guarded APIs — an unmounted controller is a no-op, tiles
/// degrade to a calm surface offline, and nothing here requests location
/// permission (wire your own source into `onLocate`).
library;

export 'src/clustering.dart';
export 'src/geo.dart';
export 'src/place_card.dart';
export 'src/seed_pin.dart';
export 'src/sukoon_map.dart';
export 'src/tiles.dart';

// Convenience re-export: LatLng appears throughout the public API.
export 'package:latlong2/latlong.dart' show LatLng;
