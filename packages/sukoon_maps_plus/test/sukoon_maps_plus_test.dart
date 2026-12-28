// Logic + widget tests for sukoon_maps_plus. No real map rendering:
// the no-key placeholder, directions card, parsers, polyline decode,
// clustering model and bitmap generation are what is under test.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sukoon_maps_plus/sukoon_maps_plus.dart';
// Hide core names that collide with this package's own public API
// (the package's SukoonRouteStep, SukoonTravelMode is the one used here).
import 'package:sukoon_ui/sukoon_ui.dart'
    hide SukoonRouteStep, SukoonTravelMode;

Widget _host(Widget child) => MaterialApp(
  theme: SukoonTheme.light(),
  home: Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(body: child),
  ),
);

void main() {
  group('formatters + math', () {
    test('Arabic distance/duration labels', () {
      expect(sukoonFormatDistanceAr(850), '850 م');
      expect(sukoonFormatDistanceAr(4200), '4.2 كم');
      expect(sukoonFormatDistanceAr(12000), '12 كم');
      expect(sukoonFormatDurationAr(const Duration(minutes: 5)), '5 د');
      expect(
        sukoonFormatDurationAr(const Duration(hours: 1, minutes: 20)),
        '1 س 20 د',
      );
      expect(sukoonFormatDurationAr(Duration.zero), 'أقل من دقيقة');
    });

    test('haversine + bounds', () {
      const LatLng a = LatLng(30.0444, 31.2357);
      const LatLng b = LatLng(30.0478, 31.2336);
      final double d = sukoonGoogleDistanceMeters(a, b);
      expect(d, greaterThan(300));
      expect(d, lessThan(600));
      final LatLngBounds? bounds = sukoonBoundsOf(<LatLng>[a, b]);
      expect(bounds!.southwest.latitude, a.latitude);
      expect(bounds.northeast.latitude, b.latitude);
      expect(sukoonBoundsOf(const <LatLng>[]), isNull);
    });

    test('maneuver icons', () {
      expect(sukoonManeuverIcon('turn-left'), Icons.turn_left_rounded);
      expect(
        sukoonManeuverIcon('roundabout-right'),
        Icons.roundabout_left_rounded,
      );
      expect(sukoonManeuverIcon(null), Icons.straight_rounded);
    });
  });

  group('polyline + directions parsing', () {
    test('decodes the canonical Google example polyline', () {
      // Google's documented example encoding.
      final List<LatLng> points = sukoonDecodePolyline(
        '_p~iF~ps|U_ulLnnqC_mqNvxq`@',
      );
      expect(points.length, 3);
      expect(points[0].latitude, closeTo(38.5, 0.0001));
      expect(points[0].longitude, closeTo(-120.2, 0.0001));
      expect(points[2].latitude, closeTo(43.252, 0.0001));
      expect(points[2].longitude, closeTo(-126.453, 0.0001));
    });

    test('strips HTML instructions', () {
      expect(
        sukoonStripHtml('اتجه <b>شمالًا</b> على <div>الكورنيش</div>'),
        'اتجه شمالًا على الكورنيش',
      );
    });

    test('parses a Directions API body', () {
      final SukoonDirections? route = sukoonParseGoogleDirections(
        <String, dynamic>{
          'status': 'OK',
          'routes': <Map<String, dynamic>>[
            <String, dynamic>{
              'summary': 'كورنيش النيل',
              'overview_polyline': <String, dynamic>{
                'points': '_p~iF~ps|U_ulLnnqC_mqNvxq`@',
              },
              'legs': <Map<String, dynamic>>[
                <String, dynamic>{
                  'distance': <String, dynamic>{'value': 4200},
                  'duration': <String, dynamic>{'value': 900},
                  'steps': <Map<String, dynamic>>[
                    <String, dynamic>{
                      'html_instructions': 'اتجه <b>شمالًا</b>',
                      'distance': <String, dynamic>{'value': 1200},
                      'duration': <String, dynamic>{'value': 300},
                      'maneuver': 'turn-left',
                      'start_location': <String, dynamic>{
                        'lat': 30.04,
                        'lng': 31.23,
                      },
                      'end_location': <String, dynamic>{
                        'lat': 30.05,
                        'lng': 31.24,
                      },
                    },
                  ],
                },
              ],
            },
          ],
        },
      );
      expect(route, isNotNull);
      expect(route!.distanceMeters, 4200);
      expect(route.duration, const Duration(minutes: 15));
      expect(route.points.length, 3);
      expect(route.steps.single.instruction, 'اتجه شمالًا');
      expect(route.summary, 'كورنيش النيل');
      expect(route.mock, isFalse);
    });

    test('no routes = null', () {
      expect(
        sukoonParseGoogleDirections(<String, dynamic>{
          'status': 'ZERO_RESULTS',
          'routes': <dynamic>[],
        }),
        isNull,
      );
    });

    test('mock directions are deterministic + Arabic', () {
      final SukoonDirections route = sukoonMockDirections(
        origin: SukoonGoogleCairoDemo.center,
        destination: SukoonGoogleCairoDemo.places[3].position,
        destinationLabel: 'القلعة',
      );
      expect(route.mock, isTrue);
      expect(route.points.length, greaterThan(10));
      expect(route.points.first, SukoonGoogleCairoDemo.center);
      expect(route.distanceMeters, greaterThan(1000));
      expect(route.steps.last.instruction, contains('القلعة'));
      expect(route.distanceLabel, contains('كم'));
    });
  });

  group('directions client', () {
    test('no key = mock route', () async {
      final SukoonDirectionsClient client = SukoonDirectionsClient.google();
      expect(client.mock, isTrue);
      final SukoonDirections route = await client.route(
        origin: SukoonGoogleCairoDemo.center,
        destination: SukoonGoogleCairoDemo.places[1].position,
      );
      expect(route.mock, isTrue);
    });

    test('live path parses REST response (injected client)', () async {
      late http.Request captured;
      final SukoonDirectionsClient client = SukoonDirectionsClient.google(
        apiKey: 'test-key',
        httpClient: MockClient((http.Request req) async {
          captured = req;
          return http.Response.bytes(
            utf8.encode(
              jsonEncode(<String, dynamic>{
                'status': 'OK',
                'routes': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'summary': 'طريق حي',
                    'overview_polyline': <String, dynamic>{'points': ''},
                    'legs': <Map<String, dynamic>>[
                      <String, dynamic>{
                        'distance': <String, dynamic>{'value': 1000},
                        'duration': <String, dynamic>{'value': 600},
                        'steps': <Map<String, dynamic>>[],
                      },
                    ],
                  },
                ],
              }),
            ),
            200,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }),
      );
      expect(client.mock, isFalse);
      final SukoonDirections route = await client.route(
        origin: SukoonGoogleCairoDemo.center,
        destination: SukoonGoogleCairoDemo.places[1].position,
        mode: SukoonTravelMode.walking,
      );
      expect(route.summary, 'طريق حي');
      expect(captured.url.queryParameters['mode'], 'walking');
      expect(captured.url.queryParameters['language'], 'ar');
      expect(captured.url.queryParameters['key'], 'test-key');
    });
  });

  group('clustering model', () {
    test('nearby places cluster at low zoom, split at high zoom', () {
      final List<SukoonPlaceCluster> low = sukoonClusterPlaces(
        SukoonGoogleCairoDemo.places,
        zoom: 11,
      );
      expect(low.length, lessThan(SukoonGoogleCairoDemo.places.length));
      expect(
        low.fold<int>(0, (int a, SukoonPlaceCluster c) => a + c.count),
        SukoonGoogleCairoDemo.places.length,
      );
      final List<SukoonPlaceCluster> high = sukoonClusterPlaces(
        SukoonGoogleCairoDemo.places,
        zoom: 17,
      );
      expect(high.length, SukoonGoogleCairoDemo.places.length);
      expect(high.every((SukoonPlaceCluster c) => !c.isMultiple), isTrue);
      expect(
        sukoonClusterPlaces(const <SukoonGooglePlace>[], zoom: 12),
        isEmpty,
      );
    });

    test('cluster center is the mean position', () {
      const List<SukoonGooglePlace> places = <SukoonGooglePlace>[
        SukoonGooglePlace(id: 'a', position: LatLng(30.0, 31.0), title: 'أ'),
        SukoonGooglePlace(
          id: 'b',
          position: LatLng(30.001, 31.001),
          title: 'ب',
        ),
      ];
      final List<SukoonPlaceCluster> clusters = sukoonClusterPlaces(
        places,
        zoom: 12,
      );
      expect(clusters.length, 1);
      expect(clusters.single.count, 2);
      expect(clusters.single.center.latitude, closeTo(30.0005, 0.0001));
    });

    test('cluster bitmap generates + caches', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final BitmapDescriptor a = await sukoonClusterBitmap(
        count: 12,
        color: const Color(0xFF3E5C3A),
        onColor: const Color(0xFFFFFFFF),
      );
      final BitmapDescriptor b = await sukoonClusterBitmap(
        count: 12,
        color: const Color(0xFF3E5C3A),
        onColor: const Color(0xFFFFFFFF),
      );
      expect(identical(a, b), isTrue);
    });
  });

  group('widgets (no platform view)', () {
    testWidgets('no-key map renders placeholder with place chips', (
      WidgetTester tester,
    ) async {
      SukoonGooglePlace? tapped;
      await tester.pumpWidget(
        _host(
          SukoonGoogleMap(
            places: SukoonGoogleCairoDemo.places,
            onPlaceTap: (SukoonGooglePlace p) => tapped = p,
          ),
        ),
      );
      expect(find.text('الخريطة بهدوء…'), findsOneWidget);
      expect(find.text('ميدان التحرير'), findsOneWidget);
      await tester.tap(find.text('برج القاهرة'));
      expect(tapped?.id, 'tower');
    });

    testWidgets('directions card shows summary, modes and steps', (
      WidgetTester tester,
    ) async {
      final SukoonDirections route = sukoonMockDirections(
        origin: SukoonGoogleCairoDemo.center,
        destination: SukoonGoogleCairoDemo.places[3].position,
        destinationLabel: 'قلعة صلاح الدين',
      );
      SukoonTravelMode? changed;
      await tester.pumpWidget(
        _host(
          SingleChildScrollView(
            child: SukoonDirectionsCard(
              directions: route,
              destinationLabel: 'قلعة صلاح الدين',
              onModeChanged: (SukoonTravelMode m) => changed = m,
            ),
          ),
        ),
      );
      expect(find.text('إلى قلعة صلاح الدين'), findsOneWidget);
      expect(find.text('تجريبي'), findsOneWidget);
      expect(find.text(route.durationLabel), findsOneWidget);
      expect(find.textContaining('الوصول إلى'), findsOneWidget);
      await tester.tap(find.text('مشيًا'));
      expect(changed, SukoonTravelMode.walking);
    });

    testWidgets('place card shows rating + directions action', (
      WidgetTester tester,
    ) async {
      bool directions = false;
      await tester.pumpWidget(
        _host(
          SukoonGooglePlaceCard(
            place: SukoonGoogleCairoDemo.places.first,
            onDirections: () => directions = true,
          ),
        ),
      );
      expect(find.text('ميدان التحرير'), findsOneWidget);
      expect(find.text('4.6'), findsOneWidget);
      await tester.tap(find.text('الاتجاهات'));
      expect(directions, isTrue);
    });

    test('guarded controller is a no-op unmounted', () async {
      final SukoonGoogleMapController controller = SukoonGoogleMapController();
      expect(controller.isAttached, isFalse);
      await controller.animateTo(SukoonGoogleCairoDemo.center);
      await controller.fitPlaces(SukoonGoogleCairoDemo.places);
      await controller.zoomIn();
    });
  });
}
