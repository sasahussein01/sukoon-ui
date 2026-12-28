// Sukoon Maps tests — clustering/distance/tiles are pure logic; the
// widget test runs with tiles disabled so no network is touched.

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_maps/sukoon_maps.dart';
// Hide core names that collide with this package's own public API
// (the package's SukoonPlaceCard is the one used here).
import 'package:sukoon_ui/sukoon_ui.dart' hide SukoonPlaceCard;

SukoonMapPoint _point(String id, double lat, double lng) =>
    SukoonMapPoint(id: id, position: LatLng(lat, lng), title: id);

void main() {
  group('SukoonClusterer', () {
    test('empty input clusters to nothing', () {
      expect(SukoonClusterer.cluster(const [], zoom: 12), isEmpty);
    });

    test('nearby points merge, far points stay separate', () {
      final List<SukoonCluster> clusters = SukoonClusterer.cluster(
        <SukoonMapPoint>[
          _point('a', 30.0444, 31.2357),
          _point('b', 30.0446, 31.2359), // ~30 m from a
          _point('giza', 29.9792, 31.1342), // ~12 km away
        ],
        zoom: 12,
      );
      expect(clusters.length, 2);
      final SukoonCluster merged = clusters.firstWhere(
        (SukoonCluster c) => !c.isSingle,
      );
      expect(merged.count, 2);
      expect(merged.points.map((SukoonMapPoint p) => p.id), <String>['a', 'b']);
      // Centroid sits between the two points.
      expect(merged.center.latitude, closeTo(30.0445, 0.0002));
    });

    test('zooming in splits clusters', () {
      final List<SukoonMapPoint> points = <SukoonMapPoint>[
        _point('a', 30.0444, 31.2357),
        _point('b', 30.0500, 31.2400), // ~750 m away
      ];
      expect(SukoonClusterer.cluster(points, zoom: 11).length, 1);
      expect(SukoonClusterer.cluster(points, zoom: 17).length, 2);
    });

    test('cell size halves per zoom level', () {
      expect(
        SukoonClusterer.cellDegreesForZoom(11),
        SukoonClusterer.cellDegreesForZoom(10) / 2,
      );
    });
  });

  group('distance helpers', () {
    test('Cairo centre to the Pyramids is roughly 12 km', () {
      final double meters = sukoonDistanceMeters(
        SukoonCairoDemo.center,
        const LatLng(29.9792, 31.1342),
      );
      expect(meters, inInclusiveRange(10000, 14000));
    });

    test('route length sums segments; empty route is zero', () {
      expect(sukoonRouteLengthMeters(const <LatLng>[]), 0);
      expect(sukoonRouteLengthMeters(SukoonCairoDemo.route), greaterThan(2000));
    });

    test('Arabic distance formatting', () {
      expect(sukoonArabicDistance(450), '٤٥٠ م');
      expect(sukoonArabicDistance(2400), '٢٫٤ كم');
      expect(sukoonArabicDistance(-1), '—');
    });
  });

  group('SukoonTiles', () {
    test('auto follows brightness, explicit styles do not', () {
      expect(
        SukoonTiles.resolve(SukoonTileStyle.auto, Brightness.light),
        SukoonTiles.cartoLight,
      );
      expect(
        SukoonTiles.resolve(SukoonTileStyle.auto, Brightness.dark),
        SukoonTiles.cartoDark,
      );
      expect(
        SukoonTiles.resolve(SukoonTileStyle.osm, Brightness.dark),
        SukoonTiles.osm,
      );
    });

    test('every style carries attribution', () {
      for (final SukoonTileConfig config in <SukoonTileConfig>[
        SukoonTiles.osm,
        SukoonTiles.cartoLight,
        SukoonTiles.cartoDark,
      ]) {
        expect(config.attribution, contains('OpenStreetMap'));
        expect(config.urlTemplate, contains('{z}/{x}/{y}'));
      }
    });
  });

  testWidgets('SukoonMap renders pins, controls, attribution offline', (
    WidgetTester tester,
  ) async {
    SukoonMapPoint? tapped;
    await tester.pumpWidget(
      MaterialApp(
        theme: SukoonTheme.light(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: SukoonMap(
              points: SukoonCairoDemo.points,
              route: SukoonCairoDemo.route,
              enableTiles: false, // no network in tests
              onPointTap: (SukoonMapPoint p) => tapped = p,
              onLocate: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(SukoonSeedPin), findsWidgets);
    expect(find.byType(SukoonMapControls), findsOneWidget);
    expect(find.textContaining('OpenStreetMap'), findsOneWidget);
    expect(tapped, isNull);
  });

  testWidgets('SukoonPlaceCard shows Arabic title, rating, distance', (
    WidgetTester tester,
  ) async {
    bool directions = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: SukoonTheme.light(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: SukoonPlaceCard(
              point: SukoonCairoDemo.points.first,
              distanceMeters: 2400,
              onDirections: () => directions = true,
            ),
          ),
        ),
      ),
    );
    expect(find.text('ميدان التحرير'), findsOneWidget);
    expect(find.text('٢٫٤ كم'), findsOneWidget);
    await tester.tap(find.text('الاتجاهات'));
    expect(directions, isTrue);
  });

  test('unmounted controller is a calm no-op', () {
    final SukoonMapController controller = SukoonMapController();
    controller.moveTo(const LatLng(30, 31), zoom: 10);
    controller.zoomIn();
    expect(controller.zoom, 11);
    controller.fitPoints(SukoonCairoDemo.points);
    controller.dispose();
  });
}
