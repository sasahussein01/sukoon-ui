// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// أنماط البلاطات — calm tile styles. No API key needed for any of these;
// respect each provider's usage policy and always show attribution
// (SukoonMap does it for you).

import 'package:sukoon_ui/sukoon_ui.dart';

/// Tile style for [SukoonMap].
///
/// [auto] follows the theme brightness: CARTO Positron (light) /
/// Dark Matter (dark) — quiet basemaps that let Sukoon pins carry the
/// color. [osm] is the classic OpenStreetMap rendering.
enum SukoonTileStyle {
  /// يتبع سمة التطبيق — light/dark CARTO automatically.
  auto,

  /// OpenStreetMap standard tiles.
  osm,

  /// CARTO Positron — فاتح وهادئ.
  cartoLight,

  /// CARTO Dark Matter — داكن وهادئ.
  cartoDark,
}

/// Resolved tile configuration for one concrete style.
@immutable
class SukoonTileConfig {
  const SukoonTileConfig({
    required this.urlTemplate,
    required this.attribution,
    this.subdomains = const <String>[],
    this.maxZoom = 19,
  });

  final String urlTemplate;

  /// نص الإسناد المطلوب قانونيًا — rendered on the map, never hidden.
  final String attribution;

  final List<String> subdomains;
  final double maxZoom;
}

/// Tile URL/attribution table. Pure data — unit-testable, no network.
abstract final class SukoonTiles {
  static const SukoonTileConfig osm = SukoonTileConfig(
    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    attribution: '© OpenStreetMap contributors',
    maxZoom: 19,
  );

  static const SukoonTileConfig cartoLight = SukoonTileConfig(
    urlTemplate:
        'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
    attribution: '© OpenStreetMap contributors © CARTO',
    subdomains: <String>['a', 'b', 'c', 'd'],
    maxZoom: 20,
  );

  static const SukoonTileConfig cartoDark = SukoonTileConfig(
    urlTemplate:
        'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
    attribution: '© OpenStreetMap contributors © CARTO',
    subdomains: <String>['a', 'b', 'c', 'd'],
    maxZoom: 20,
  );

  /// Resolves [style] against the current [brightness] ([SukoonTileStyle.auto]
  /// picks CARTO light/dark; explicit styles ignore brightness).
  static SukoonTileConfig resolve(
    SukoonTileStyle style,
    Brightness brightness,
  ) {
    return switch (style) {
      SukoonTileStyle.osm => osm,
      SukoonTileStyle.cartoLight => cartoLight,
      SukoonTileStyle.cartoDark => cartoDark,
      SukoonTileStyle.auto =>
        brightness == Brightness.dark ? cartoDark : cartoLight,
    };
  }
}
