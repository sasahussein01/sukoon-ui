// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// بطاقة المكان — the bottom card that rises when a seed pin is tapped.

import 'package:sukoon_ui/sukoon_ui.dart';

import 'geo.dart';
import 'seed_pin.dart';

/// بطاقة مكان هادئة — place summary card, typically pinned to the bottom
/// of a [SukoonMap] stack. Shows the seed pin, Arabic title/subtitle,
/// rating + distance chips, and calm actions. Null callbacks hide their
/// buttons; the card itself never navigates anywhere on its own.
class SukoonPlaceCard extends StatelessWidget {
  const SukoonPlaceCard({
    super.key,
    required this.point,
    this.distanceMeters,
    this.onDirections,
    this.onClose,
    this.directionsLabel = 'الاتجاهات',
  });

  final SukoonMapPoint point;

  /// مسافة من موقع المستخدم — rendered as «٢٫٤ كم» when provided.
  final double? distanceMeters;

  final VoidCallback? onDirections;
  final VoidCallback? onClose;
  final String directionsLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.97),
        borderRadius: BorderRadius.circular(SukoonRadius.xl),
        border: Border.all(color: scheme.outlineVariant),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.14),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SukoonSeedPin(icon: point.icon, color: point.color, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      point.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (point.subtitle != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        point.subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (onClose != null)
                IconButton(
                  onPressed: onClose,
                  icon: const Icon(Icons.close_rounded, size: 20),
                  tooltip: 'إغلاق',
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          if (point.rating != null || distanceMeters != null) ...<Widget>[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: <Widget>[
                if (point.rating != null)
                  _Chip(
                    icon: Icons.star_rounded,
                    label: sukoonArabicDigits(point.rating!.toStringAsFixed(1)),
                  ),
                if (distanceMeters != null)
                  _Chip(
                    icon: Icons.near_me_rounded,
                    label: sukoonArabicDistance(distanceMeters!),
                  ),
              ],
            ),
          ],
          if (onDirections != null) ...<Widget>[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onDirections,
                icon: const Icon(Icons.directions_rounded, size: 19),
                label: Text(directionsLabel),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(SukoonRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 15, color: scheme.onPrimaryContainer),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
