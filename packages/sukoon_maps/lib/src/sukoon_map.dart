// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// خريطة سكون — SukoonMap: calm tiles, seed pins, route, clustering,
// camera controls and attribution in one widget. Guarded by design:
// with tiles disabled (tests / offline) it renders a quiet surface with
// the same pins and controls instead of hitting the network.

import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:latlong2/latlong.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import 'clustering.dart';
import 'geo.dart';
import 'seed_pin.dart';
import 'tiles.dart';

/// Camera handle for a [SukoonMap]. Create one, pass it in, then call
/// [moveTo]/[zoomIn]/[zoomOut] from anywhere. All calls are guarded —
/// using it before the map mounts (or after dispose) is a calm no-op.
class SukoonMapController {
  final fm.MapController _inner = fm.MapController();
  bool _attached = false;
  double _zoom = 13;
  LatLng _center = SukoonCairoDemo.center;

  fm.MapController get _map => _inner;

  void _attach(double zoom, LatLng center) {
    _attached = true;
    _zoom = zoom;
    _center = center;
  }

  void _sync(LatLng center, double zoom) {
    _center = center;
    _zoom = zoom;
  }

  /// Current camera centre (last known; Cairo before first mount).
  LatLng get center => _center;

  /// Current zoom level (last known).
  double get zoom => _zoom;

  /// حرّك الكاميرا — animate-free move (flutter_map moves instantly).
  void moveTo(LatLng target, {double? zoom}) {
    _center = target;
    if (zoom != null) _zoom = zoom;
    if (!_attached) return;
    try {
      _inner.move(target, _zoom);
    } catch (_) {
      // Map not mounted yet / already disposed: stay calm.
    }
  }

  void zoomIn() => moveTo(_center, zoom: (_zoom + 1).clamp(2, 20));
  void zoomOut() => moveTo(_center, zoom: (_zoom - 1).clamp(2, 20));

  /// Fit all [points] in view (single point → move at zoom 15).
  void fitPoints(List<SukoonMapPoint> points, {double padding = 48}) {
    if (points.isEmpty) return;
    if (points.length == 1) {
      moveTo(points.first.position, zoom: 15);
      return;
    }
    if (!_attached) {
      moveTo(points.first.position);
      return;
    }
    try {
      final fm.LatLngBounds bounds = fm.LatLngBounds.fromPoints(<LatLng>[
        for (final SukoonMapPoint p in points) p.position,
      ]);
      _inner.fitCamera(
        fm.CameraFit.bounds(bounds: bounds, padding: EdgeInsets.all(padding)),
      );
    } catch (_) {
      moveTo(points.first.position);
    }
  }

  void dispose() {
    _attached = false;
    try {
      _inner.dispose();
    } catch (_) {}
  }
}

/// خريطة هادئة بأسلوب سكون — the Sukoon map widget.
///
/// ```dart
/// SukoonMap(
///   points: SukoonCairoDemo.points,
///   route: SukoonCairoDemo.route,
///   onPointTap: (point) => showPlace(point),
///   onLocate: () async { /* your position source */ },
/// )
/// ```
///
/// Tiles need internet + the `INTERNET` Android permission (see README).
/// Set [enableTiles] to false for tests/offline: pins, route, controls
/// and attribution still render over a calm Sukoon surface.
class SukoonMap extends StatefulWidget {
  const SukoonMap({
    super.key,
    this.points = const <SukoonMapPoint>[],
    this.route = const <LatLng>[],
    this.initialCenter,
    this.initialZoom = 12,
    this.tileStyle = SukoonTileStyle.auto,
    this.enableTiles = true,
    this.cluster = true,
    this.selectedId,
    this.controller,
    this.onPointTap,
    this.onClusterTap,
    this.onMapTap,
    this.onLocate,
    this.showControls = true,
    this.userAgentPackageName = 'com.sukoon.app',
    this.borderRadius,
  });

  final List<SukoonMapPoint> points;

  /// مسار مرسوم — polyline drawn under the pins (primary + pale casing).
  final List<LatLng> route;

  /// Defaults to the first point, else central Cairo.
  final LatLng? initialCenter;
  final double initialZoom;
  final SukoonTileStyle tileStyle;

  /// False → no tile network requests (tests, offline, previews).
  final bool enableTiles;

  /// تجميع النقاط القريبة في فقاعات — grid clustering on/off.
  final bool cluster;

  /// Id of the selected point (pin grows + turns golden).
  final String? selectedId;

  final SukoonMapController? controller;
  final ValueChanged<SukoonMapPoint>? onPointTap;

  /// Default cluster tap zooms into the cluster; override to customize.
  final ValueChanged<SukoonCluster>? onClusterTap;
  final ValueChanged<LatLng>? onMapTap;

  /// زر «موقعي» — shown only when provided. Wire your own position
  /// source (e.g. sukoon_device's location) and call
  /// `controller.moveTo(position)` inside.
  final VoidCallback? onLocate;

  final bool showControls;

  /// Sent as the tile User-Agent — set your real application id; tile
  /// providers may block generic agents (see README).
  final String userAgentPackageName;

  final BorderRadius? borderRadius;

  @override
  State<SukoonMap> createState() => _SukoonMapState();
}

class _SukoonMapState extends State<SukoonMap> {
  late final SukoonMapController _controller =
      widget.controller ?? SukoonMapController();
  late double _zoom = widget.initialZoom;

  LatLng get _initialCenter =>
      widget.initialCenter ??
      (widget.points.isNotEmpty
          ? widget.points.first.position
          : SukoonCairoDemo.center);

  @override
  void initState() {
    super.initState();
    _controller._attach(widget.initialZoom, _initialCenter);
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _handleClusterTap(SukoonCluster cluster) {
    if (widget.onClusterTap != null) {
      widget.onClusterTap!(cluster);
    } else {
      _controller.moveTo(cluster.center, zoom: (_zoom + 2).clamp(2, 18));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonTileConfig tiles = SukoonTiles.resolve(
      widget.tileStyle,
      scheme.brightness,
    );
    final List<SukoonCluster> clusters = widget.cluster
        ? SukoonClusterer.cluster(widget.points, zoom: _zoom)
        : <SukoonCluster>[
            for (final SukoonMapPoint p in widget.points)
              SukoonCluster(points: <SukoonMapPoint>[p], center: p.position),
          ];

    final Widget map = fm.FlutterMap(
      mapController: _controller._map,
      options: fm.MapOptions(
        initialCenter: _initialCenter,
        initialZoom: widget.initialZoom,
        minZoom: 2,
        maxZoom: tiles.maxZoom,
        backgroundColor: scheme.surfaceContainerLowest,
        onTap: widget.onMapTap == null
            ? null
            : (_, LatLng latLng) => widget.onMapTap!(latLng),
        onPositionChanged: (fm.MapCamera camera, bool hasGesture) {
          _controller._sync(camera.center, camera.zoom);
          // Re-cluster only when the grid cell actually changes size.
          if (SukoonClusterer.cellDegreesForZoom(camera.zoom) !=
              SukoonClusterer.cellDegreesForZoom(_zoom)) {
            setState(() => _zoom = camera.zoom);
          } else {
            _zoom = camera.zoom;
          }
        },
      ),
      children: <Widget>[
        if (widget.enableTiles)
          fm.TileLayer(
            urlTemplate: tiles.urlTemplate,
            subdomains: tiles.subdomains,
            userAgentPackageName: widget.userAgentPackageName,
            maxZoom: tiles.maxZoom,
          ),
        if (widget.route.length > 1)
          fm.PolylineLayer(
            polylines: <fm.Polyline>[
              fm.Polyline(
                points: widget.route,
                strokeWidth: 9,
                color: scheme.surface.withValues(alpha: 0.85),
                strokeCap: StrokeCap.round,
                strokeJoin: StrokeJoin.round,
              ),
              fm.Polyline(
                points: widget.route,
                strokeWidth: 5,
                color: scheme.primary,
                strokeCap: StrokeCap.round,
                strokeJoin: StrokeJoin.round,
              ),
            ],
          ),
        fm.MarkerLayer(
          markers: <fm.Marker>[
            for (final SukoonCluster cluster in clusters)
              if (cluster.isSingle)
                fm.Marker(
                  point: cluster.center,
                  width: 48,
                  height: 48,
                  alignment: Alignment.topCenter,
                  child: GestureDetector(
                    onTap: () => widget.onPointTap?.call(cluster.first),
                    child: SukoonSeedPin(
                      icon: cluster.first.icon,
                      color: cluster.first.color,
                      selected: cluster.first.id == widget.selectedId,
                    ),
                  ),
                )
              else
                fm.Marker(
                  point: cluster.center,
                  width: 48,
                  height: 48,
                  child: GestureDetector(
                    onTap: () => _handleClusterTap(cluster),
                    child: SukoonClusterBubble(count: cluster.count),
                  ),
                ),
          ],
        ),
      ],
    );

    return ClipRRect(
      borderRadius: widget.borderRadius ?? BorderRadius.zero,
      child: Stack(
        children: <Widget>[
          Positioned.fill(child: map),
          if (widget.showControls)
            PositionedDirectional(
              end: 14,
              top: 14,
              child: SukoonMapControls(
                onZoomIn: _controller.zoomIn,
                onZoomOut: _controller.zoomOut,
                onLocate: widget.onLocate,
              ),
            ),
          // الإسناد — attribution is a provider requirement, always shown.
          PositionedDirectional(
            start: 10,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: scheme.surface.withValues(alpha: 0.82),
                borderRadius: BorderRadius.circular(SukoonRadius.pill),
              ),
              child: Text(
                tiles.attribution,
                textDirection: TextDirection.ltr,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontSize: 10,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
