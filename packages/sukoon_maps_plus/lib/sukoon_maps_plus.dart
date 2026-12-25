// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Maps Plus — optional Google Maps bridge for Sukoon UI v13.
///
/// Sukoon-styled Google Map (calm light/dark styles), seed markers,
/// marker clustering, route polylines, and directions UI with a
/// mockable REST client — Arabic RTL first. Companion to
/// `sukoon_maps` (flutter_map / OSM, no key needed).
///
/// ```dart
/// import 'package:sukoon_maps_plus/sukoon_maps_plus.dart';
///
/// SukoonGoogleMap(
///   config: const SukoonGoogleMapConfig(apiKeyConfigured: true),
///   places: SukoonGoogleCairoDemo.places,
///   clustered: true,
///   onPlaceTap: (place) => showPlace(place),
/// )
/// ```
///
/// Guarded: with no API key configured the map renders a calm
/// placeholder (places as chips + setup hint) instead of a broken
/// platform view. Native key setup: see the README.
library;

export 'src/maps_plus_core.dart';
export 'src/sukoon_directions.dart';
export 'src/sukoon_google_map.dart';

// Convenience re-export: LatLng appears throughout the public API.
export 'package:google_maps_flutter/google_maps_flutter.dart'
    show LatLng, LatLngBounds, MapType;
