// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// اتجاهات سكون: عميل REST (جوجل) مع وضع وهمي + بطاقة خطوات عربية.
// Sukoon Directions: REST directions abstraction (Google Directions
// API, Arabic instructions) with mock mode, plus the steps card UI.

import 'dart:async';
import 'dart:convert';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
// Hide core names that collide with this package's own public API
// (the package's SukoonRouteStep, SukoonTravelMode is the one used here).
import 'package:sukoon_ui/sukoon_ui.dart'
    hide SukoonRouteStep, SukoonTravelMode;

import 'maps_plus_core.dart';

/// عميل اتجاهات — directions client abstraction.
///
/// ```dart
/// final client = SukoonDirectionsClient.google(
///   apiKey: const String.fromEnvironment('GOOGLE_DIRECTIONS_KEY'));
/// final route = await client.route(
///   origin: SukoonGoogleCairoDemo.center,
///   destination: place.position,
///   mode: SukoonTravelMode.walking,
/// );
/// // feed route.points into SukoonGoogleMap(route: ...) and
/// // SukoonDirectionsCard(directions: route)
/// ```
///
/// No key = mock routes (curved polyline + Arabic steps), so the UI
/// works in design reviews and tests. Note: the Directions **web
/// service** key is separate from the Maps SDK key; restrict it by
/// API + app signature in Google Cloud Console, and consider proxying
/// through your backend for production.
class SukoonDirectionsClient {
  SukoonDirectionsClient._({
    required this.mock,
    this._apiKey = '',
    this._httpClient,
    this.language = 'ar',
  });

  factory SukoonDirectionsClient.google({
    String apiKey = '',
    http.Client? httpClient,
    String language = 'ar',
  }) {
    final bool hasKey = apiKey.trim().isNotEmpty && !apiKey.contains('YOUR_');
    return SukoonDirectionsClient._(
      mock: !hasKey,
      apiKey: apiKey.trim(),
      httpClient: httpClient,
      language: language,
    );
  }

  factory SukoonDirectionsClient.mock() => SukoonDirectionsClient._(mock: true);

  /// True when serving mock routes (no key).
  final bool mock;
  final String _apiKey;
  final http.Client? _httpClient;

  /// Instruction language sent to the API (`ar` default).
  final String language;

  Future<SukoonDirections> route({
    required LatLng origin,
    required LatLng destination,
    SukoonTravelMode mode = SukoonTravelMode.driving,
    String originLabel = 'نقطة البداية',
    String destinationLabel = 'الوجهة',
  }) async {
    if (mock) {
      await Future<void>.delayed(const Duration(milliseconds: 60));
      return sukoonMockDirections(
        origin: origin,
        destination: destination,
        mode: mode,
        originLabel: originLabel,
        destinationLabel: destinationLabel,
      );
    }
    final http.Client client = _httpClient ?? http.Client();
    final bool ownClient = _httpClient == null;
    try {
      final Uri uri = Uri.https(
        'maps.googleapis.com',
        '/maps/api/directions/json',
        <String, String>{
          'origin': '${origin.latitude},${origin.longitude}',
          'destination': '${destination.latitude},${destination.longitude}',
          'mode': mode.apiValue,
          'language': language,
          'key': _apiKey,
        },
      );
      final http.Response res = await client.get(uri);
      if (res.statusCode != 200) {
        throw SukoonDirectionsException(
          messageAr: 'تعذّر جلب الاتجاهات (${res.statusCode})، جرّب تاني.',
          code: '${res.statusCode}',
        );
      }
      final Map<String, dynamic> json = Map<String, dynamic>.from(
        jsonDecode(utf8.decode(res.bodyBytes)) as Map,
      );
      final String status = '${json['status'] ?? ''}';
      final SukoonDirections? directions = sukoonParseGoogleDirections(
        json,
        mode: mode,
      );
      if (directions == null) {
        throw SukoonDirectionsException(
          messageAr: status == 'ZERO_RESULTS'
              ? 'ما لقيناش طريق بين النقطتين دول.'
              : 'تعذّر جلب الاتجاهات، راجع المفتاح والحصّة.',
          code: status,
        );
      }
      return directions;
    } on SukoonDirectionsException {
      rethrow;
    } catch (e) {
      throw SukoonDirectionsException(
        messageAr: 'الاتصال بالإنترنت مش مستقر، اتأكد من الشبكة وجرّب تاني.',
        cause: e,
      );
    } finally {
      if (ownClient) client.close();
    }
  }
}

/// خطأ اتجاهات عربي — Arabic directions failure.
class SukoonDirectionsException implements Exception {
  const SukoonDirectionsException({
    required this.messageAr,
    this.code,
    this.cause,
  });

  final String messageAr;
  final String? code;
  final Object? cause;

  @override
  String toString() => 'SukoonDirectionsException($code): $messageAr';
}

/// بطاقة اتجاهات سكون — route summary + travel-mode chips + steps.
///
/// Controlled widget: pass [directions] (null = loading seed), react
/// to [onModeChanged] by re-routing in the host.
class SukoonDirectionsCard extends StatelessWidget {
  const SukoonDirectionsCard({
    super.key,
    required this.directions,
    this.mode = SukoonTravelMode.driving,
    this.onModeChanged,
    this.destinationLabel,
    this.onStart,
    this.maxSteps = 6,
  });

  final SukoonDirections? directions;
  final SukoonTravelMode mode;
  final ValueChanged<SukoonTravelMode>? onModeChanged;
  final String? destinationLabel;
  final VoidCallback? onStart;

  /// Steps shown before collapsing into «+N خطوة أخرى».
  final int maxSteps;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final SukoonDirections? route = directions;
    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.lg),
      decoration: ShapeDecoration(
        color: colors.surfaceContainerLow,
        shape: const SukoonPetalBorder(
          radius: SukoonRadius.lg,
          seedRadius: SukoonRadius.sm,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.route_rounded, color: colors.primary),
              const SizedBox(width: SukoonSpacing.xs),
              Expanded(
                child: Text(
                  destinationLabel == null
                      ? 'الاتجاهات'
                      : 'إلى $destinationLabel',
                  style: context.textTheme.titleMedium,
                ),
              ),
              if (route != null && route.mock)
                Chip(
                  label: const Text('تجريبي'),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: colors.secondaryContainer,
                ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          Wrap(
            spacing: SukoonSpacing.xs,
            children: <Widget>[
              for (final SukoonTravelMode m in SukoonTravelMode.values)
                ChoiceChip(
                  avatar: Icon(m.icon, size: 16),
                  label: Text(m.arabicLabel),
                  selected: m == mode,
                  onSelected: onModeChanged == null
                      ? null
                      : (_) => onModeChanged!(m),
                ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.md),
          if (route == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: SukoonSpacing.md),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...<Widget>[
            Row(
              children: <Widget>[
                _Stat(
                  icon: Icons.schedule_rounded,
                  value: route.durationLabel,
                  label: 'الوقت المتوقع',
                ),
                const SizedBox(width: SukoonSpacing.lg),
                _Stat(
                  icon: Icons.straighten_rounded,
                  value: route.distanceLabel,
                  label: 'المسافة',
                ),
                const Spacer(),
                if (onStart != null)
                  FilledButton.icon(
                    onPressed: onStart,
                    icon: const Icon(Icons.navigation_rounded),
                    label: const Text('ابدأ'),
                  ),
              ],
            ),
            if (route.summary.isNotEmpty) ...<Widget>[
              const SizedBox(height: SukoonSpacing.xs),
              Text(
                route.summary,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: SukoonSpacing.md),
            for (final SukoonRouteStep step in route.steps.take(maxSteps))
              Padding(
                padding: const EdgeInsets.only(bottom: SukoonSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: 36,
                      height: 36,
                      decoration: ShapeDecoration(
                        color: colors.primaryContainer,
                        shape: const SukoonPetalBorder(
                          radius: 13,
                          seedRadius: 6,
                        ),
                      ),
                      child: Icon(
                        step.icon,
                        size: 18,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: SukoonSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            step.instruction,
                            style: context.textTheme.bodyMedium,
                          ),
                          Text(
                            '${sukoonFormatDistanceAr(step.distanceMeters)}'
                            ' • ${sukoonFormatDurationAr(step.duration)}',
                            style: context.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            if (route.steps.length > maxSteps)
              Text(
                '+${route.steps.length - maxSteps} خطوة أخرى بهدوء…',
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 20, color: colors.primary),
        const SizedBox(width: SukoonSpacing.xs),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(value, style: context.textTheme.titleSmall),
            Text(
              label,
              style: context.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// بطاقة مكان مختصرة — compact place card for the map bottom sheet.
class SukoonGooglePlaceCard extends StatelessWidget {
  const SukoonGooglePlaceCard({
    super.key,
    required this.place,
    this.onDirections,
    this.onClose,
  });

  final SukoonGooglePlace place;
  final VoidCallback? onDirections;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.lg),
      decoration: ShapeDecoration(
        color: colors.surfaceContainerLow,
        shape: const SukoonPetalBorder(
          radius: SukoonRadius.lg,
          seedRadius: SukoonRadius.sm,
        ),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 52,
            height: 52,
            decoration: ShapeDecoration(
              color: colors.primaryContainer,
              shape: const SukoonPetalBorder(radius: 18, seedRadius: 8),
            ),
            child: Icon(
              Icons.place_rounded,
              color: colors.onPrimaryContainer,
              size: 26,
            ),
          ),
          const SizedBox(width: SukoonSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(place.title, style: context.textTheme.titleMedium),
                if (place.subtitle != null)
                  Text(
                    place.subtitle!,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                if (place.rating != null)
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.star_rounded,
                        size: 15,
                        color: colors.secondary,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        place.rating!.toStringAsFixed(1),
                        style: context.textTheme.bodySmall,
                      ),
                    ],
                  ),
              ],
            ),
          ),
          if (onDirections != null)
            FilledButton.tonalIcon(
              onPressed: onDirections,
              icon: const Icon(Icons.directions_rounded),
              label: const Text('الاتجاهات'),
            ),
          if (onClose != null)
            IconButton(
              onPressed: onClose,
              icon: const Icon(Icons.close_rounded),
              tooltip: 'إغلاق',
            ),
        ],
      ),
    );
  }
}
