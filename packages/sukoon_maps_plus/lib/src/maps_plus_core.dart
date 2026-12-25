// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// قلب خرائط سكون بلس: أماكن، اتجاهات، فك تشفير خط المسار، وتنسيق عربي.
// Sukoon Maps Plus core: places, directions models, Google polyline
// decoding, bounds/distance math and Arabic formatters. Pure logic —
// no platform view, fully unit-testable.

import 'dart:math' as math;

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

/// مكان على خريطة جوجل بهوية سكون — a place pin (seed marker).
@immutable
class SukoonGooglePlace {
  const SukoonGooglePlace({
    required this.id,
    required this.position,
    required this.title,
    this.subtitle,
    this.rating,
    this.hue,
  });

  final String id;
  final LatLng position;

  /// اسم المكان — e.g. «ميدان التحرير».
  final String title;
  final String? subtitle;

  /// 0..5 when known.
  final double? rating;

  /// Marker hue override (0..360); defaults to the Sukoon seed green.
  final double? hue;

  @override
  bool operator ==(Object other) =>
      other is SukoonGooglePlace &&
      other.id == id &&
      other.position == position;

  @override
  int get hashCode => Object.hash(id, position);
}

/// وسيلة التنقل — travel mode for directions.
enum SukoonTravelMode {
  driving('driving', 'بالعربية', Icons.directions_car_rounded),
  walking('walking', 'مشيًا', Icons.directions_walk_rounded),
  bicycling('bicycling', 'بالعجلة', Icons.directions_bike_rounded),
  transit('transit', 'مواصلات', Icons.directions_bus_rounded);

  const SukoonTravelMode(this.apiValue, this.arabicLabel, this.icon);

  /// Google Directions API `mode` value.
  final String apiValue;
  final String arabicLabel;
  final IconData icon;
}

/// خطوة في الطريق — one directions step.
@immutable
class SukoonRouteStep {
  const SukoonRouteStep({
    required this.instruction,
    required this.distanceMeters,
    required this.duration,
    this.start,
    this.end,
    this.maneuver,
  });

  /// Plain-text instruction (HTML stripped), Arabic when the API
  /// returns Arabic (`language=ar`).
  final String instruction;
  final double distanceMeters;
  final Duration duration;
  final LatLng? start;
  final LatLng? end;

  /// Google maneuver name, e.g. `turn-left`, `roundabout-right`.
  final String? maneuver;

  IconData get icon => sukoonManeuverIcon(maneuver);
}

/// أيقونة المناورة — maneuver → calm directional icon. Pure.
IconData sukoonManeuverIcon(String? maneuver) {
  final String m = (maneuver ?? '').toLowerCase();
  if (m.contains('uturn')) return Icons.u_turn_left_rounded;
  if (m.contains('roundabout')) return Icons.roundabout_left_rounded;
  if (m.contains('sharp-left')) return Icons.turn_sharp_left_rounded;
  if (m.contains('sharp-right')) return Icons.turn_sharp_right_rounded;
  if (m.contains('slight-left')) return Icons.turn_slight_left_rounded;
  if (m.contains('slight-right')) return Icons.turn_slight_right_rounded;
  if (m.contains('left')) return Icons.turn_left_rounded;
  if (m.contains('right')) return Icons.turn_right_rounded;
  if (m.contains('merge')) return Icons.merge_rounded;
  if (m.contains('fork')) return Icons.fork_right_rounded;
  if (m.contains('ferry')) return Icons.directions_boat_rounded;
  if (m.contains('straight') || m.isEmpty) {
    return Icons.straight_rounded;
  }
  return Icons.navigation_rounded;
}

/// مسار كامل — a full route: polyline + totals + steps.
@immutable
class SukoonDirections {
  const SukoonDirections({
    required this.points,
    required this.distanceMeters,
    required this.duration,
    required this.steps,
    this.summary = '',
    this.mode = SukoonTravelMode.driving,
    this.mock = false,
  });

  final List<LatLng> points;
  final double distanceMeters;
  final Duration duration;
  final List<SukoonRouteStep> steps;
  final String summary;
  final SukoonTravelMode mode;

  /// True when produced by the mock client (no API key / tests).
  final bool mock;

  String get distanceLabel => sukoonFormatDistanceAr(distanceMeters);
  String get durationLabel => sukoonFormatDurationAr(duration);

  LatLngBounds? get bounds => sukoonBoundsOf(points);
}

/// تنسيق مسافة عربي — «٨٥٠ م» / «٤٫٢ كم» (Western digits, calm).
String sukoonFormatDistanceAr(double meters) {
  if (meters.isNaN || meters < 0) return '—';
  if (meters < 1000) return '${meters.round()} م';
  final double km = meters / 1000;
  final String text = km >= 100
      ? km.round().toString()
      : km.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
  return '$text كم';
}

/// تنسيق مدة عربي — «٥ د» / «١ س ٢٠ د» with Western digits.
String sukoonFormatDurationAr(Duration duration) {
  final int minutes = duration.inMinutes;
  if (minutes < 1) return 'أقل من دقيقة';
  if (minutes < 60) return '$minutes د';
  final int hours = minutes ~/ 60;
  final int rest = minutes % 60;
  return rest == 0 ? '$hours س' : '$hours س $rest د';
}

/// Great-circle distance in metres (haversine). Pure.
double sukoonGoogleDistanceMeters(LatLng a, LatLng b) {
  const double earthRadius = 6371000;
  double rad(double d) => d * math.pi / 180;
  final double dLat = rad(b.latitude - a.latitude);
  final double dLng = rad(b.longitude - a.longitude);
  final double h =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(a.latitude)) *
          math.cos(rad(b.latitude)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * earthRadius * math.asin(math.min(1, math.sqrt(h)));
}

/// Bounds covering [points], or null when empty. Pure.
LatLngBounds? sukoonBoundsOf(List<LatLng> points) {
  if (points.isEmpty) return null;
  double minLat = points.first.latitude;
  double maxLat = points.first.latitude;
  double minLng = points.first.longitude;
  double maxLng = points.first.longitude;
  for (final LatLng p in points) {
    minLat = math.min(minLat, p.latitude);
    maxLat = math.max(maxLat, p.latitude);
    minLng = math.min(minLng, p.longitude);
    maxLng = math.max(maxLng, p.longitude);
  }
  return LatLngBounds(
    southwest: LatLng(minLat, minLng),
    northeast: LatLng(maxLat, maxLng),
  );
}

/// Decode a Google encoded polyline (precision 5). Pure + testable.
List<LatLng> sukoonDecodePolyline(String encoded) {
  final List<LatLng> points = <LatLng>[];
  int index = 0;
  int lat = 0;
  int lng = 0;
  while (index < encoded.length) {
    int shift = 0;
    int result = 0;
    int byte;
    do {
      byte = encoded.codeUnitAt(index++) - 63;
      result |= (byte & 0x1f) << shift;
      shift += 5;
    } while (byte >= 0x20);
    lat += (result & 1) != 0 ? ~(result >> 1) : (result >> 1);

    shift = 0;
    result = 0;
    do {
      byte = encoded.codeUnitAt(index++) - 63;
      result |= (byte & 0x1f) << shift;
      shift += 5;
    } while (byte >= 0x20);
    lng += (result & 1) != 0 ? ~(result >> 1) : (result >> 1);

    points.add(LatLng(lat / 1e5, lng / 1e5));
  }
  return points;
}

/// Strip HTML tags/entities from a Directions instruction. Pure.
String sukoonStripHtml(String html) {
  return html
      .replaceAll(RegExp(r'<[^>]*>'), ' ')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

/// Parse a Google Directions API JSON body into [SukoonDirections].
/// Returns null when the API reports no route. Pure + testable.
SukoonDirections? sukoonParseGoogleDirections(
  Map<String, dynamic> json, {
  SukoonTravelMode mode = SukoonTravelMode.driving,
}) {
  final List<dynamic> routes =
      (json['routes'] as List<dynamic>?) ?? const <dynamic>[];
  if (routes.isEmpty) return null;
  final Map<String, dynamic> route = Map<String, dynamic>.from(
    routes.first as Map,
  );
  final List<dynamic> legs =
      (route['legs'] as List<dynamic>?) ?? const <dynamic>[];
  if (legs.isEmpty) return null;

  double totalMeters = 0;
  int totalSeconds = 0;
  final List<SukoonRouteStep> steps = <SukoonRouteStep>[];
  for (final dynamic legRaw in legs) {
    final Map<String, dynamic> leg = Map<String, dynamic>.from(legRaw as Map);
    totalMeters +=
        ((leg['distance'] as Map?)?['value'] as num?)?.toDouble() ?? 0;
    totalSeconds += ((leg['duration'] as Map?)?['value'] as num?)?.toInt() ?? 0;
    for (final dynamic stepRaw
        in (leg['steps'] as List<dynamic>?) ?? const <dynamic>[]) {
      final Map<String, dynamic> step = Map<String, dynamic>.from(
        stepRaw as Map,
      );
      LatLng? pointOf(String key) {
        final Object? v = step[key];
        if (v is Map && v['lat'] is num && v['lng'] is num) {
          return LatLng(
            (v['lat'] as num).toDouble(),
            (v['lng'] as num).toDouble(),
          );
        }
        return null;
      }

      steps.add(
        SukoonRouteStep(
          instruction: sukoonStripHtml('${step['html_instructions'] ?? ''}'),
          distanceMeters:
              ((step['distance'] as Map?)?['value'] as num?)?.toDouble() ?? 0,
          duration: Duration(
            seconds:
                ((step['duration'] as Map?)?['value'] as num?)?.toInt() ?? 0,
          ),
          start: pointOf('start_location'),
          end: pointOf('end_location'),
          maneuver: step['maneuver'] as String?,
        ),
      );
    }
  }

  final String encoded =
      ((route['overview_polyline'] as Map?)?['points'] as String?) ?? '';
  List<LatLng> points = encoded.isEmpty
      ? const <LatLng>[]
      : sukoonDecodePolyline(encoded);
  if (points.isEmpty && steps.isNotEmpty) {
    points = <LatLng>[
      for (final SukoonRouteStep s in steps)
        if (s.start != null) s.start!,
      if (steps.last.end != null) steps.last.end!,
    ];
  }

  return SukoonDirections(
    points: points,
    distanceMeters: totalMeters,
    duration: Duration(seconds: totalSeconds),
    steps: steps,
    summary: '${route['summary'] ?? ''}',
    mode: mode,
  );
}

/// Mock route between two points: a gently curved polyline with
/// Arabic steps. Deterministic — used with no API key and in tests.
SukoonDirections sukoonMockDirections({
  required LatLng origin,
  required LatLng destination,
  SukoonTravelMode mode = SukoonTravelMode.driving,
  String originLabel = 'نقطة البداية',
  String destinationLabel = 'الوجهة',
}) {
  const int segments = 24;
  final double dLat = destination.latitude - origin.latitude;
  final double dLng = destination.longitude - origin.longitude;
  final List<LatLng> points = <LatLng>[
    for (int i = 0; i <= segments; i++)
      LatLng(
        origin.latitude +
            dLat * (i / segments) +
            math.sin(i / segments * math.pi) * dLng * 0.08,
        origin.longitude +
            dLng * (i / segments) -
            math.sin(i / segments * math.pi) * dLat * 0.08,
      ),
  ];
  double meters = 0;
  for (int i = 1; i < points.length; i++) {
    meters += sukoonGoogleDistanceMeters(points[i - 1], points[i]);
  }
  final double speedKmh = switch (mode) {
    SukoonTravelMode.driving => 32,
    SukoonTravelMode.walking => 4.8,
    SukoonTravelMode.bicycling => 14,
    SukoonTravelMode.transit => 22,
  };
  final Duration duration = Duration(
    seconds: (meters / 1000 / speedKmh * 3600).round(),
  );
  final List<SukoonRouteStep> steps = <SukoonRouteStep>[
    SukoonRouteStep(
      instruction: 'ابدأ من $originLabel واتجه بهدوء نحو الشمال الشرقي',
      distanceMeters: meters * 0.35,
      duration: duration * 0.35,
      start: points.first,
      maneuver: 'straight',
    ),
    SukoonRouteStep(
      instruction: 'كمّل على الطريق الرئيسي',
      distanceMeters: meters * 0.45,
      duration: duration * 0.45,
      start: points[segments ~/ 2],
      maneuver: 'turn-slight-right',
    ),
    SukoonRouteStep(
      instruction: 'الوصول إلى $destinationLabel على يمينك',
      distanceMeters: meters * 0.20,
      duration: duration * 0.20,
      start: points[segments - 4],
      end: points.last,
      maneuver: 'turn-right',
    ),
  ];
  return SukoonDirections(
    points: points,
    distanceMeters: meters,
    duration: duration,
    steps: steps,
    summary: 'مسار تجريبي هادئ',
    mode: mode,
    mock: true,
  );
}

/// Cairo demo places (same landmarks as sukoon_maps, Google flavour).
abstract final class SukoonGoogleCairoDemo {
  static const LatLng center = LatLng(30.0444, 31.2357);

  static const List<SukoonGooglePlace> places = <SukoonGooglePlace>[
    SukoonGooglePlace(
      id: 'tahrir',
      position: LatLng(30.0444, 31.2357),
      title: 'ميدان التحرير',
      subtitle: 'وسط البلد، القاهرة',
      rating: 4.6,
    ),
    SukoonGooglePlace(
      id: 'museum',
      position: LatLng(30.0478, 31.2336),
      title: 'المتحف المصري',
      subtitle: 'ميدان التحرير',
      rating: 4.7,
    ),
    SukoonGooglePlace(
      id: 'tower',
      position: LatLng(30.0459, 31.2243),
      title: 'برج القاهرة',
      subtitle: 'الزمالك',
      rating: 4.5,
    ),
    SukoonGooglePlace(
      id: 'citadel',
      position: LatLng(30.0299, 31.2611),
      title: 'قلعة صلاح الدين',
      subtitle: 'الخليفة',
      rating: 4.8,
    ),
    SukoonGooglePlace(
      id: 'khan',
      position: LatLng(30.0477, 31.2623),
      title: 'خان الخليلي',
      subtitle: 'الجمالية',
      rating: 4.6,
    ),
    SukoonGooglePlace(
      id: 'opera',
      position: LatLng(30.0425, 31.2244),
      title: 'دار الأوبرا',
      subtitle: 'الجزيرة',
      rating: 4.7,
    ),
  ];
}
