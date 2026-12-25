// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// نقاط الخريطة وحسابات المسافة — map points + calm Arabic distance labels.

import 'dart:math' as math;

import 'package:latlong2/latlong.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

/// A place on a [SukoonMap]: a seed pin with an Arabic-first label.
///
/// [id] must be stable/unique within one map (used for selection and
/// clustering identity). [rating] is 0..5 when known.
@immutable
class SukoonMapPoint {
  const SukoonMapPoint({
    required this.id,
    required this.position,
    required this.title,
    this.subtitle,
    this.icon,
    this.color,
    this.rating,
  });

  final String id;
  final LatLng position;

  /// اسم المكان — shown on the pin card, e.g. «ميدان التحرير».
  final String title;

  /// وصف قصير — e.g. «وسط البلد، القاهرة».
  final String? subtitle;

  /// Optional glyph inside the seed pin (defaults to a seed dot).
  final IconData? icon;

  /// Pin color override; defaults to the theme primary / seed accent.
  final Color? color;

  /// 0..5 star rating when the place has one.
  final double? rating;

  @override
  bool operator ==(Object other) =>
      other is SukoonMapPoint &&
      other.id == id &&
      other.position == position &&
      other.title == title;

  @override
  int get hashCode => Object.hash(id, position, title);
}

/// Great-circle distance in metres between two coordinates (haversine).
double sukoonDistanceMeters(LatLng a, LatLng b) {
  const double earthRadius = 6371000;
  final double dLat = _rad(b.latitude - a.latitude);
  final double dLng = _rad(b.longitude - a.longitude);
  final double h =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(_rad(a.latitude)) *
          math.cos(_rad(b.latitude)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * earthRadius * math.asin(math.min(1, math.sqrt(h)));
}

double _rad(double degrees) => degrees * math.pi / 180;

/// Total length in metres of a route polyline (0 for fewer than 2 points).
double sukoonRouteLengthMeters(List<LatLng> route) {
  double total = 0;
  for (int i = 1; i < route.length; i++) {
    total += sukoonDistanceMeters(route[i - 1], route[i]);
  }
  return total;
}

/// مسافة بصياغة عربية هادئة: «٤٥٠ م» / «٢٫٤ كم» (Arabic-Indic digits).
String sukoonArabicDistance(double meters) {
  if (meters.isNaN || meters < 0) return '—';
  final String value = meters < 1000
      ? '${meters.round()} م'
      : '${(meters / 1000).toStringAsFixed(meters < 10000 ? 1 : 0)} كم';
  return sukoonArabicDigits(value);
}

/// Converts Latin digits (and the decimal point) to Arabic-Indic form.
String sukoonArabicDigits(String input) {
  const List<String> digits = <String>[
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];
  final StringBuffer out = StringBuffer();
  for (final int rune in input.runes) {
    if (rune >= 0x30 && rune <= 0x39) {
      out.write(digits[rune - 0x30]);
    } else if (rune == 0x2E) {
      out.write('٫');
    } else {
      out.writeCharCode(rune);
    }
  }
  return out.toString();
}

/// بيانات تجريبية: معالم القاهرة — ready-made demo points + a calm route,
/// so a first screen looks alive before any backend exists.
abstract final class SukoonCairoDemo {
  /// وسط القاهرة — a good default camera target.
  static const LatLng center = LatLng(30.0444, 31.2357);

  static const List<SukoonMapPoint> points = <SukoonMapPoint>[
    SukoonMapPoint(
      id: 'tahrir',
      position: LatLng(30.0444, 31.2357),
      title: 'ميدان التحرير',
      subtitle: 'وسط البلد، القاهرة',
      rating: 4.6,
    ),
    SukoonMapPoint(
      id: 'cairo-tower',
      position: LatLng(30.0459, 31.2243),
      title: 'برج القاهرة',
      subtitle: 'الجزيرة، الزمالك',
      rating: 4.5,
    ),
    SukoonMapPoint(
      id: 'khan',
      position: LatLng(30.0477, 31.2623),
      title: 'خان الخليلي',
      subtitle: 'الجمالية، القاهرة الإسلامية',
      rating: 4.7,
    ),
    SukoonMapPoint(
      id: 'citadel',
      position: LatLng(30.0299, 31.2611),
      title: 'قلعة صلاح الدين',
      subtitle: 'الخليفة، القاهرة',
      rating: 4.8,
    ),
    SukoonMapPoint(
      id: 'coptic',
      position: LatLng(30.0053, 31.2299),
      title: 'مجمع الأديان',
      subtitle: 'مصر القديمة',
      rating: 4.7,
    ),
    SukoonMapPoint(
      id: 'pyramids',
      position: LatLng(29.9792, 31.1342),
      title: 'أهرامات الجيزة',
      subtitle: 'نزلة السمان، الجيزة',
      rating: 4.9,
    ),
    SukoonMapPoint(
      id: 'zamalek',
      position: LatLng(30.0609, 31.2194),
      title: 'الزمالك',
      subtitle: 'حي هادئ على النيل',
      rating: 4.4,
    ),
  ];

  /// مسار تجريبي: التحرير ← برج القاهرة ← الزمالك (تقريبي، للعرض فقط).
  static const List<LatLng> route = <LatLng>[
    LatLng(30.0444, 31.2357),
    LatLng(30.0452, 31.2300),
    LatLng(30.0459, 31.2243),
    LatLng(30.0520, 31.2210),
    LatLng(30.0609, 31.2194),
  ];
}
