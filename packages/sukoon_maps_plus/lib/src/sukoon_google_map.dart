// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// جسر خرائط جوجل بهوية سكون: ستايل هادئ، علامات بذرة، وبديل آمن بدون مفتاح.
// Google Maps bridge (google_maps_flutter ^2.20): Sukoon-styled map,
// seed markers, route polyline, clustering, and a guarded placeholder
// when no API key is configured — never a grey crash tile.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import 'maps_plus_core.dart';

/// Calm Sukoon map style (light): soft land, quiet labels, seed water.
const String sukoonGoogleMapStyleLight = '''
[
  {"elementType":"geometry","stylers":[{"color":"#f4f1e8"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#5c6650"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#f4f1e8"}]},
  {"featureType":"poi","elementType":"labels","stylers":[{"visibility":"off"}]},
  {"featureType":"poi.park","elementType":"geometry","stylers":[{"color":"#dfe8d2"}]},
  {"featureType":"road","elementType":"geometry","stylers":[{"color":"#ffffff"}]},
  {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#e9dfc3"}]},
  {"featureType":"transit","stylers":[{"visibility":"off"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#cfe0d8"}]}
]
''';

/// Calm Sukoon map style (dark): deep olive night, quiet labels.
const String sukoonGoogleMapStyleDark = '''
[
  {"elementType":"geometry","stylers":[{"color":"#1c211a"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#a9b39b"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#1c211a"}]},
  {"featureType":"poi","elementType":"labels","stylers":[{"visibility":"off"}]},
  {"featureType":"poi.park","elementType":"geometry","stylers":[{"color":"#26301f"}]},
  {"featureType":"road","elementType":"geometry","stylers":[{"color":"#2c332a"}]},
  {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#3d4634"}]},
  {"featureType":"transit","stylers":[{"visibility":"off"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#16211d"}]}
]
''';

/// إعداد خريطة جوجل — whether the native API key is wired.
///
/// The key itself lives in AndroidManifest / AppDelegate (see README),
/// Dart cannot read it back — so the host app declares it here, e.g.
/// `apiKeyConfigured: const bool.fromEnvironment('GOOGLE_MAPS_KEY')`
/// alongside the native key, or simply `true` once setup is done.
/// When false, [SukoonGoogleMap] renders a calm placeholder with the
/// places list instead of a broken platform view.
@immutable
class SukoonGoogleMapConfig {
  const SukoonGoogleMapConfig({
    this.apiKeyConfigured = false,
    this.mapType = MapType.normal,
    this.myLocationEnabled = false,
    this.compassEnabled = false,
    this.zoomControlsEnabled = false,
    this.trafficEnabled = false,
    this.styleLight = sukoonGoogleMapStyleLight,
    this.styleDark = sukoonGoogleMapStyleDark,
  });

  final bool apiKeyConfigured;
  final MapType mapType;

  /// Needs location permission in the host app — off by default, this
  /// package never requests permission itself.
  final bool myLocationEnabled;
  final bool compassEnabled;
  final bool zoomControlsEnabled;
  final bool trafficEnabled;

  /// Map style JSON per brightness; pass null for Google defaults.
  final String? styleLight;
  final String? styleDark;
}

/// متحكم خريطة محمي — guarded camera controller (no-op unmounted).
class SukoonGoogleMapController {
  GoogleMapController? _inner;

  bool get isAttached => _inner != null;

  void _attach(GoogleMapController controller) => _inner = controller;
  void _detach() => _inner = null;

  Future<void> animateTo(LatLng target, {double zoom = 15}) async {
    await _inner?.animateCamera(CameraUpdate.newLatLngZoom(target, zoom));
  }

  Future<void> fitBounds(LatLngBounds bounds, {double padding = 48}) async {
    await _inner?.animateCamera(CameraUpdate.newLatLngBounds(bounds, padding));
  }

  Future<void> fitPlaces(List<SukoonGooglePlace> places) async {
    final LatLngBounds? bounds = sukoonBoundsOf(
      places.map((SukoonGooglePlace p) => p.position).toList(),
    );
    if (bounds != null) await fitBounds(bounds);
  }

  Future<void> zoomIn() async => _inner?.animateCamera(CameraUpdate.zoomIn());
  Future<void> zoomOut() async => _inner?.animateCamera(CameraUpdate.zoomOut());

  /// Raw controller escape hatch (null until the map is created).
  GoogleMapController? get raw => _inner;
}

/// مجموعة أماكن متقاربة — one cluster of nearby places.
@immutable
class SukoonPlaceCluster {
  const SukoonPlaceCluster({required this.places, required this.center});

  final List<SukoonGooglePlace> places;
  final LatLng center;

  int get count => places.length;
  bool get isMultiple => places.length > 1;

  String get id =>
      'cluster-${center.latitude.toStringAsFixed(5)}-'
      '${center.longitude.toStringAsFixed(5)}-$count';
}

/// تجميع شبكي بسيط — own grid clustering (google_maps_cluster_manager
/// 3.1.0 does not compile against google_maps_flutter 2.20's platform
/// interface, which now exports its own ClusterManager/Cluster types
/// that clash inside that package — verified 2026-12-24, so clustering
/// is implemented here instead).
///
/// Cell size halves per zoom level; at/above [stopClusteringZoom]
/// every place is its own cluster. Pure + testable.
List<SukoonPlaceCluster> sukoonClusterPlaces(
  List<SukoonGooglePlace> places, {
  required double zoom,
  double stopClusteringZoom = 16,
}) {
  if (places.isEmpty) return const <SukoonPlaceCluster>[];
  if (zoom >= stopClusteringZoom) {
    return places
        .map(
          (SukoonGooglePlace p) => SukoonPlaceCluster(
            places: <SukoonGooglePlace>[p],
            center: p.position,
          ),
        )
        .toList();
  }
  // ~0.02 degrees at zoom 13, halving per zoom level.
  final double cell = 0.02 / math.pow(2, zoom - 13);
  final Map<String, List<SukoonGooglePlace>> buckets =
      <String, List<SukoonGooglePlace>>{};
  for (final SukoonGooglePlace place in places) {
    final int latCell = (place.position.latitude / cell).floor();
    final int lngCell = (place.position.longitude / cell).floor();
    buckets
        .putIfAbsent('$latCell:$lngCell', () => <SukoonGooglePlace>[])
        .add(place);
  }
  return buckets.values.map((List<SukoonGooglePlace> group) {
    final double lat =
        group.fold<double>(
          0,
          (double a, SukoonGooglePlace p) => a + p.position.latitude,
        ) /
        group.length;
    final double lng =
        group.fold<double>(
          0,
          (double a, SukoonGooglePlace p) => a + p.position.longitude,
        ) /
        group.length;
    return SukoonPlaceCluster(places: group, center: LatLng(lat, lng));
  }).toList();
}

/// Draw a Sukoon seed cluster badge (petal-green disc + count) as a
/// marker bitmap. Cached by count+color. Pure dart:ui — testable.
Future<BitmapDescriptor> sukoonClusterBitmap({
  required int count,
  required Color color,
  required Color onColor,
}) async {
  final String key = '$count-${color.toARGB32()}-${onColor.toARGB32()}';
  final BitmapDescriptor? cached = _clusterBitmapCache[key];
  if (cached != null) return cached;

  const double size = 112;
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder);
  final Paint fill = Paint()..color = color;
  final Paint ring = Paint()
    ..color = onColor.withValues(alpha: 0.85)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5;
  canvas.drawCircle(const Offset(size / 2, size / 2), size / 2 - 4, fill);
  canvas.drawCircle(const Offset(size / 2, size / 2), size / 2 - 10, ring);
  final TextPainter painter = TextPainter(
    text: TextSpan(
      text: count > 99 ? '99+' : '$count',
      style: TextStyle(
        color: onColor,
        fontSize: count > 9 ? 40 : 46,
        fontWeight: FontWeight.w700,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  painter.paint(
    canvas,
    Offset((size - painter.width) / 2, (size - painter.height) / 2),
  );
  final ui.Image image = await recorder.endRecording().toImage(
    size.toInt(),
    size.toInt(),
  );
  final ByteData? bytes = await image.toByteData(
    format: ui.ImageByteFormat.png,
  );
  final BitmapDescriptor descriptor = BitmapDescriptor.bytes(
    bytes!.buffer.asUint8List(),
    width: 56,
    height: 56,
  );
  _clusterBitmapCache[key] = descriptor;
  return descriptor;
}

final Map<String, BitmapDescriptor> _clusterBitmapCache =
    <String, BitmapDescriptor>{};

/// خريطة جوجل بهوية سكون — the Sukoon Google Map.
///
/// ```dart
/// SukoonGoogleMap(
///   config: const SukoonGoogleMapConfig(apiKeyConfigured: true),
///   places: SukoonGoogleCairoDemo.places,
///   selectedId: selected?.id,
///   route: directions?.points,
///   clustered: true,
///   onPlaceTap: (place) => setState(() => selected = place),
/// )
/// ```
///
/// With `apiKeyConfigured: false` (default) it renders
/// [SukoonGoogleMapPlaceholder] — places as calm chips + setup hint —
/// so design reviews and tests never touch a platform view.
class SukoonGoogleMap extends StatefulWidget {
  const SukoonGoogleMap({
    super.key,
    this.config = const SukoonGoogleMapConfig(),
    this.places = const <SukoonGooglePlace>[],
    this.selectedId,
    this.route,
    this.initialCenter = SukoonGoogleCairoDemo.center,
    this.initialZoom = 13,
    this.clustered = false,
    this.controller,
    this.onPlaceTap,
    this.onMapTap,
    this.onCameraIdle,
  });

  final SukoonGoogleMapConfig config;
  final List<SukoonGooglePlace> places;
  final String? selectedId;

  /// Route polyline points (e.g. from `SukoonDirections.points`).
  final List<LatLng>? route;
  final LatLng initialCenter;
  final double initialZoom;

  /// Cluster nearby markers into seed badges (own grid clustering).
  final bool clustered;
  final SukoonGoogleMapController? controller;
  final ValueChanged<SukoonGooglePlace>? onPlaceTap;
  final ValueChanged<LatLng>? onMapTap;
  final VoidCallback? onCameraIdle;

  @override
  State<SukoonGoogleMap> createState() => _SukoonGoogleMapState();
}

class _SukoonGoogleMapState extends State<SukoonGoogleMap> {
  Set<Marker> _clusterMarkers = <Marker>{};
  GoogleMapController? _mapController;
  double _zoom = 13;

  @override
  void didUpdateWidget(SukoonGoogleMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.clustered &&
        (oldWidget.places != widget.places || !oldWidget.clustered)) {
      unawaited(_refreshClusters());
    }
  }

  @override
  void dispose() {
    widget.controller?._detach();
    _mapController?.dispose();
    super.dispose();
  }

  Marker _placeMarker(SukoonGooglePlace place, ColorScheme colors) {
    final bool selected = place.id == widget.selectedId;
    final double hue =
        place.hue ??
        HSLColor.fromColor(selected ? colors.secondary : colors.primary).hue;
    return Marker(
      markerId: MarkerId(place.id),
      position: place.position,
      icon: BitmapDescriptor.defaultMarkerWithHue(hue),
      infoWindow: InfoWindow(title: place.title, snippet: place.subtitle),
      zIndexInt: selected ? 2 : 1,
      onTap: () => widget.onPlaceTap?.call(place),
    );
  }

  Future<void> _refreshClusters() async {
    if (!widget.clustered) return;
    final ColorScheme colors = context.colors;
    final List<SukoonPlaceCluster> clusters = sukoonClusterPlaces(
      widget.places,
      zoom: _zoom,
    );
    final Set<Marker> markers = <Marker>{};
    for (final SukoonPlaceCluster cluster in clusters) {
      if (!cluster.isMultiple) {
        markers.add(_placeMarker(cluster.places.first, colors));
      } else {
        markers.add(
          Marker(
            markerId: MarkerId(cluster.id),
            position: cluster.center,
            icon: await sukoonClusterBitmap(
              count: cluster.count,
              color: colors.primary,
              onColor: colors.onPrimary,
            ),
            anchor: const Offset(0.5, 0.5),
            onTap: () {
              unawaited(
                widget.controller?.animateTo(cluster.center, zoom: _zoom + 2),
              );
            },
          ),
        );
      }
    }
    if (mounted) setState(() => _clusterMarkers = markers);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.config.apiKeyConfigured) {
      return SukoonGoogleMapPlaceholder(
        places: widget.places,
        selectedId: widget.selectedId,
        onPlaceTap: widget.onPlaceTap,
      );
    }
    final ColorScheme colors = context.colors;
    final bool dark = context.isDark;
    final Set<Marker> markers = widget.clustered
        ? _clusterMarkers
        : widget.places
              .map((SukoonGooglePlace p) => _placeMarker(p, colors))
              .toSet();
    final Set<Polyline> polylines = <Polyline>{
      if (widget.route != null && widget.route!.length > 1) ...<Polyline>[
        Polyline(
          polylineId: const PolylineId('sukoon-route-casing'),
          points: widget.route!,
          color: colors.surface,
          width: 11,
          startCap: Cap.roundCap,
          endCap: Cap.roundCap,
          jointType: JointType.round,
        ),
        Polyline(
          polylineId: const PolylineId('sukoon-route'),
          points: widget.route!,
          color: colors.primary,
          width: 6,
          startCap: Cap.roundCap,
          endCap: Cap.roundCap,
          jointType: JointType.round,
        ),
      ],
    };
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: widget.initialCenter,
        zoom: widget.initialZoom,
      ),
      style: dark ? widget.config.styleDark : widget.config.styleLight,
      mapType: widget.config.mapType,
      myLocationEnabled: widget.config.myLocationEnabled,
      myLocationButtonEnabled: false,
      compassEnabled: widget.config.compassEnabled,
      zoomControlsEnabled: widget.config.zoomControlsEnabled,
      trafficEnabled: widget.config.trafficEnabled,
      markers: markers,
      polylines: polylines,
      onMapCreated: (GoogleMapController controller) {
        _mapController = controller;
        widget.controller?._attach(controller);
        if (widget.clustered) unawaited(_refreshClusters());
      },
      onCameraMove: (CameraPosition position) {
        _zoom = position.zoom;
      },
      onCameraIdle: () {
        if (widget.clustered) unawaited(_refreshClusters());
        widget.onCameraIdle?.call();
      },
      onTap: widget.onMapTap,
    );
  }
}

/// بديل هادئ بدون مفتاح — no-key placeholder: calm surface, seed pins
/// as tappable chips, and the one-line setup hint. Also what tests see.
class SukoonGoogleMapPlaceholder extends StatelessWidget {
  const SukoonGoogleMapPlaceholder({
    super.key,
    this.places = const <SukoonGooglePlace>[],
    this.selectedId,
    this.onPlaceTap,
    this.message =
        'خرائط جوجل غير مُعدّة بعد — أضف مفتاح API في '
        'AndroidManifest و AppDelegate (شوف README الحزمة).',
  });

  final List<SukoonGooglePlace> places;
  final String? selectedId;
  final ValueChanged<SukoonGooglePlace>? onPlaceTap;
  final String message;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return Container(
      color: colors.surfaceContainerLow,
      padding: const EdgeInsets.all(SukoonSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 64,
            height: 64,
            decoration: ShapeDecoration(
              color: colors.primaryContainer,
              shape: const SukoonPetalBorder(radius: 22, seedRadius: 10),
            ),
            child: Icon(
              Icons.map_rounded,
              size: 30,
              color: colors.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Text(
            'الخريطة بهدوء…',
            style: context.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: SukoonSpacing.xs),
          Text(
            message,
            style: context.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          if (places.isNotEmpty) ...<Widget>[
            const SizedBox(height: SukoonSpacing.lg),
            Wrap(
              spacing: SukoonSpacing.xs,
              runSpacing: SukoonSpacing.xs,
              alignment: WrapAlignment.center,
              children: <Widget>[
                for (final SukoonGooglePlace place in places)
                  ChoiceChip(
                    avatar: const SukoonSeedDot(size: 7),
                    label: Text(place.title),
                    selected: place.id == selectedId,
                    onSelected: onPlaceTap == null
                        ? null
                        : (_) => onPlaceTap!(place),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
