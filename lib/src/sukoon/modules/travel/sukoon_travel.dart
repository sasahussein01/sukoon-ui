// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 travel — flight cards, seat picker grid (occupied /
// selected / extra-legroom), hotel cards, itinerary timeline,
// boarding pass v2 with perforation + painted barcode, destination
// cards and a currency converter with swap. Arabic RTL first.
// وحدة السفر: رحلات ومقاعد وفنادق وخط سير وبطاقة صعود وتحويل عملات.

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../divider.dart';
import '../../../icons.dart';
import '../../../input_decorator.dart';
import '../../../list_tile.dart';
import '../../../text_field.dart';
import '../../../theme.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';
import '../sukoon_life_common.dart';
import '../../../color_scheme.dart';
import '../../../bottom_sheet.dart';
import '../../../input_border.dart';

/// A flight offer. عرض رحلة طيران.
@immutable
class SukoonTravelFlight {
  const SukoonTravelFlight({
    required this.id,
    required this.airline,
    required this.fromCode,
    required this.fromCity,
    required this.toCode,
    required this.toCity,
    required this.departLabel,
    required this.arriveLabel,
    required this.durationLabel,
    required this.price,
    this.stops = 0,
    this.stopCity,
    this.cabin = 'اقتصادية',
    this.baggageKg = 23,
    this.aircraft,
    this.currency = 'ج.م',
    this.refundable = false,
  });

  final String id;
  final String airline;
  final String fromCode;
  final String fromCity;
  final String toCode;
  final String toCity;
  final String departLabel;
  final String arriveLabel;
  final String durationLabel;
  final double price;
  final int stops;
  final String? stopCity;
  final String cabin;
  final int baggageKg;
  final String? aircraft;
  final String currency;
  final bool refundable;

  String get stopsLabel => stops == 0
      ? 'مباشرة'
      : stops == 1
      ? 'توقف واحد${stopCity == null ? '' : ' في $stopCity'}'
      : '${SukoonLifeFormat.digits(stops)} توقفات';
}

/// Flight card with route arc, times, stops and price. بطاقة رحلة.
class SukoonTravelFlightCard extends StatelessWidget {
  const SukoonTravelFlightCard({
    super.key,
    required this.flight,
    this.onTap,
    this.selected = false,
    this.cheapest = false,
  });

  final SukoonTravelFlight flight;
  final VoidCallback? onTap;
  final bool selected;
  final bool cheapest;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonTravelFlight f = flight;
    Widget endpoint(String time, String code, String city, bool start) {
      return Column(
        crossAxisAlignment: start
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            time,
            style: theme.textTheme.titleLarge?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            code,
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            city,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }

    return Semantics(
      button: onTap != null,
      selected: selected,
      label:
          'رحلة ${f.airline} من ${f.fromCity} إلى ${f.toCity}، ${f.stopsLabel}، ${SukoonLifeFormat.money(f.price, currency: f.currency)}',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : SukoonMotion.quick,
          padding: const EdgeInsetsDirectional.all(SukoonSpacing.md),
          decoration: ShapeDecoration(
            color: selected
                ? scheme.primaryContainer.withValues(alpha: 0.55)
                : scheme.surfaceContainerLowest,
            shape: SukoonPetalBorder(
              side: BorderSide(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: selected ? 1.6 : 1,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.flight_rounded,
                      size: 19,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: SukoonSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          f.airline,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          <String?>[
                            f.cabin,
                            f.aircraft,
                          ].whereType<String>().join(' • '),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (cheapest)
                    const SukoonLifeChip(
                      label: 'الأرخص',
                      icon: Icons.savings_rounded,
                      selected: true,
                    ),
                  if (selected) ...<Widget>[
                    const SizedBox(width: SukoonSpacing.xs),
                    Icon(
                      Icons.check_circle_rounded,
                      color: scheme.primary,
                      size: 22,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: SukoonSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  endpoint(f.departLabel, f.fromCode, f.fromCity, true),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: SukoonSpacing.sm,
                      ),
                      child: Column(
                        children: <Widget>[
                          Text(
                            f.durationLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          SizedBox(
                            height: 26,
                            child: CustomPaint(
                              size: Size.infinite,
                              painter: _RouteArcPainter(
                                color: scheme.primary,
                                dotColor: scheme.tertiary,
                                stops: f.stops,
                              ),
                            ),
                          ),
                          Text(
                            f.stopsLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: f.stops == 0
                                  ? scheme.primary
                                  : scheme.tertiary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  endpoint(f.arriveLabel, f.toCode, f.toCity, false),
                ],
              ),
              const SizedBox(height: SukoonSpacing.sm),
              Divider(height: 1, color: scheme.outlineVariant),
              const SizedBox(height: SukoonSpacing.sm),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Wrap(
                      spacing: SukoonSpacing.sm,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.luggage_rounded,
                              size: 16,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${SukoonLifeFormat.digits(f.baggageKg)} كجم',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              f.refundable
                                  ? Icons.assignment_return_rounded
                                  : Icons.block_rounded,
                              size: 16,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              f.refundable ? 'استرداد متاح' : 'بدون استرداد',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: SukoonSpacing.sm),
                  SukoonLifePrice(
                    amount: f.price,
                    currency: f.currency,
                    large: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RouteArcPainter extends CustomPainter {
  const _RouteArcPainter({
    required this.color,
    required this.dotColor,
    required this.stops,
  });

  final Color color;
  final Color dotColor;
  final int stops;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset start = Offset(4, size.height - 6);
    final Offset end = Offset(size.width - 4, size.height - 6);
    final Path arc = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(size.width / 2, -size.height * 0.7, end.dx, end.dy);
    // Dashed arc.
    final Paint paint = Paint()
      ..color = color.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    for (final metric in arc.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double next = math.min(distance + 6, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + 5;
      }
      // Stop dots along the arc.
      for (int i = 0; i < stops; i++) {
        final double t = (i + 1) / (stops + 1);
        final tangent = metric.getTangentForOffset(metric.length * t);
        if (tangent != null) {
          canvas.drawCircle(tangent.position, 3.4, Paint()..color = dotColor);
        }
      }
    }
    canvas.drawCircle(start, 4, Paint()..color = color);
    canvas.drawCircle(end, 4, Paint()..color = dotColor);
    // Plane glyph at the arc apex.
    final TextPainter plane = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(Icons.flight_rounded.codePoint),
        style: TextStyle(
          fontFamily: Icons.flight_rounded.fontFamily,
          package: Icons.flight_rounded.fontPackage,
          fontSize: 17,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    plane.paint(canvas, Offset(size.width / 2 - plane.width / 2, -2));
  }

  @override
  bool shouldRepaint(_RouteArcPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.stops != stops;
}

/// Seat kind. نوع المقعد.
enum SukoonTravelSeatKind {
  standard('قياسي'),
  extraLegroom('مساحة أرجل إضافية'),
  exitRow('صف مخرج طوارئ'),
  premium('مميز');

  const SukoonTravelSeatKind(this.label);

  final String label;
}

/// One aircraft seat. مقعد طائرة.
@immutable
class SukoonTravelSeat {
  const SukoonTravelSeat({
    required this.id,
    required this.row,
    required this.column,
    this.kind = SukoonTravelSeatKind.standard,
    this.occupied = false,
    this.price = 0,
  });

  /// e.g. «14A». رقم المقعد.
  final String id;
  final int row;

  /// Column letter A..F. حرف العمود.
  final String column;
  final SukoonTravelSeatKind kind;
  final bool occupied;

  /// Seat selection fee. رسوم اختيار المقعد.
  final double price;
}

/// Seat picker grid with aisle, legend and fee summary.
/// شبكة اختيار مقاعد مع ممر ودليل ألوان.
class SukoonTravelSeatPicker extends StatefulWidget {
  const SukoonTravelSeatPicker({
    super.key,
    required this.seats,
    this.columns = const <String>['A', 'B', 'C', 'D', 'E', 'F'],
    this.aisleAfter = 2,
    this.maxSelectable = 1,
    this.initiallySelected = const <String>{},
    this.onChanged,
    this.currency = 'ج.م',
  });

  final List<SukoonTravelSeat> seats;
  final List<String> columns;

  /// Aisle sits after this column index. الممر بعد هذا العمود.
  final int aisleAfter;
  final int maxSelectable;
  final Set<String> initiallySelected;
  final ValueChanged<Set<String>>? onChanged;
  final String currency;

  /// Generates a simulated cabin map. يولّد خريطة مقصورة تجريبية.
  static List<SukoonTravelSeat> sampleCabin({int rows = 12, int startRow = 8}) {
    const List<String> cols = <String>['A', 'B', 'C', 'D', 'E', 'F'];
    final math.Random random = math.Random(42);
    return <SukoonTravelSeat>[
      for (int r = 0; r < rows; r++)
        for (final String c in cols)
          SukoonTravelSeat(
            id: '${startRow + r}$c',
            row: startRow + r,
            column: c,
            kind: r == 0
                ? SukoonTravelSeatKind.premium
                : r == 4
                ? SukoonTravelSeatKind.exitRow
                : (c == 'A' || c == 'F') && r < 3
                ? SukoonTravelSeatKind.extraLegroom
                : SukoonTravelSeatKind.standard,
            occupied: random.nextDouble() < 0.38,
            price: r == 0
                ? 450
                : r == 4
                ? 250
                : (c == 'A' || c == 'F') && r < 3
                ? 180
                : 0,
          ),
    ];
  }

  @override
  State<SukoonTravelSeatPicker> createState() => _SukoonTravelSeatPickerState();
}

class _SukoonTravelSeatPickerState extends State<SukoonTravelSeatPicker> {
  late final Set<String> _selected = Set<String>.of(widget.initiallySelected);

  List<int> get _rows {
    final List<int> rows = <int>[];
    for (final SukoonTravelSeat seat in widget.seats) {
      if (!rows.contains(seat.row)) {
        rows.add(seat.row);
      }
    }
    rows.sort();
    return rows;
  }

  SukoonTravelSeat? _seatAt(int row, String column) {
    for (final SukoonTravelSeat seat in widget.seats) {
      if (seat.row == row && seat.column == column) {
        return seat;
      }
    }
    return null;
  }

  double get _fees => widget.seats
      .where((SukoonTravelSeat s) => _selected.contains(s.id))
      .fold<double>(0, (double a, SukoonTravelSeat s) => a + s.price);

  void _toggle(SukoonTravelSeat seat) {
    if (seat.occupied) {
      return;
    }
    setState(() {
      if (_selected.contains(seat.id)) {
        _selected.remove(seat.id);
      } else {
        if (_selected.length >= widget.maxSelectable) {
          if (widget.maxSelectable == 1) {
            _selected.clear();
          } else {
            return;
          }
        }
        _selected.add(seat.id);
      }
    });
    widget.onChanged?.call(Set<String>.of(_selected));
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    Widget legend(Color color, String label, {bool border = false}) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 18,
            height: 18,
            decoration: ShapeDecoration(
              color: color,
              shape: SukoonPetalBorder(
                radius: 6,
                seedRadius: 3,
                side: border
                    ? BorderSide(color: scheme.outlineVariant)
                    : BorderSide.none,
              ),
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(Icons.flight_rounded, size: 18, color: scheme.primary),
            const SizedBox(width: SukoonSpacing.xs),
            Text(
              'اختر مقعدك',
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            Text(
              'مقدمة الطائرة ↑',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: SukoonSpacing.sm),
        Wrap(
          spacing: SukoonSpacing.md,
          runSpacing: 6,
          children: <Widget>[
            legend(scheme.surfaceContainerLow, 'متاح', border: true),
            legend(scheme.primary, 'مختار'),
            legend(scheme.surfaceContainerHighest, 'محجوز'),
            legend(scheme.tertiaryContainer, 'مساحة إضافية', border: true),
          ],
        ),
        const SizedBox(height: SukoonSpacing.md),
        // Column letters.
        Row(
          children: <Widget>[
            const SizedBox(width: 30),
            for (int i = 0; i < widget.columns.length; i++) ...<Widget>[
              if (i == widget.aisleAfter + 1) const SizedBox(width: 26),
              Expanded(
                child: Text(
                  widget.columns[i],
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: SukoonSpacing.xs),
        for (final int row in _rows) ...<Widget>[
          Row(
            children: <Widget>[
              SizedBox(
                width: 30,
                child: Text(
                  SukoonLifeFormat.digits(row),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              for (int i = 0; i < widget.columns.length; i++) ...<Widget>[
                if (i == widget.aisleAfter + 1) const SizedBox(width: 26),
                Expanded(
                  child: _seatCell(context, _seatAt(row, widget.columns[i])),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
        ],
        const SizedBox(height: SukoonSpacing.sm),
        Container(
          padding: const EdgeInsetsDirectional.all(SukoonSpacing.md),
          decoration: ShapeDecoration(
            color: _selected.isEmpty
                ? scheme.surfaceContainerLow
                : scheme.primaryContainer.withValues(alpha: 0.6),
            shape: const SukoonPetalBorder(),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.event_seat_rounded,
                color: _selected.isEmpty
                    ? scheme.onSurfaceVariant
                    : scheme.onPrimaryContainer,
              ),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: Text(
                  _selected.isEmpty
                      ? 'لم تختر مقعدًا بعد — سيتم التعيين تلقائيًا مجانًا'
                      : 'مقعدك: ${(_selected.toList()..sort()).join('، ')}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                _fees == 0
                    ? 'مجانًا'
                    : SukoonLifeFormat.money(_fees, currency: widget.currency),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _seatCell(BuildContext context, SukoonTravelSeat? seat) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    if (seat == null) {
      return const SizedBox(height: 40);
    }
    final bool selected = _selected.contains(seat.id);
    final bool extra =
        seat.kind == SukoonTravelSeatKind.extraLegroom ||
        seat.kind == SukoonTravelSeatKind.exitRow ||
        seat.kind == SukoonTravelSeatKind.premium;
    final Color bg = seat.occupied
        ? scheme.surfaceContainerHighest
        : selected
        ? scheme.primary
        : extra
        ? scheme.tertiaryContainer
        : scheme.surfaceContainerLow;
    return Semantics(
      button: !seat.occupied,
      selected: selected,
      enabled: !seat.occupied,
      label:
          'مقعد ${seat.id}، ${seat.kind.label}${seat.occupied ? '، محجوز' : ''}${seat.price > 0 ? '، رسوم ${SukoonLifeFormat.money(seat.price, currency: widget.currency)}' : ''}',
      child: GestureDetector(
        onTap: seat.occupied ? null : () => _toggle(seat),
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : SukoonMotion.quick,
          curve: SukoonMotion.bloomCurve,
          height: 40,
          margin: const EdgeInsetsDirectional.symmetric(horizontal: 2.5),
          decoration: ShapeDecoration(
            color: bg,
            shape: SukoonPetalBorder(
              radius: 11,
              seedRadius: 5,
              side: BorderSide(
                color: selected ? scheme.primary : scheme.outlineVariant,
              ),
            ),
          ),
          alignment: Alignment.center,
          child: seat.occupied
              ? Icon(
                  Icons.close_rounded,
                  size: 15,
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.55),
                )
              : selected
              ? Icon(Icons.check_rounded, size: 17, color: scheme.onPrimary)
              : Text(
                  seat.column,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: extra
                        ? scheme.onTertiaryContainer
                        : scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ),
    );
  }
}

/// A hotel offer. عرض فندق.
@immutable
class SukoonTravelHotel {
  const SukoonTravelHotel({
    required this.id,
    required this.name,
    required this.city,
    required this.pricePerNight,
    this.stars = 4,
    this.rating = 0,
    this.reviewCount = 0,
    this.image,
    this.imageSeed = 0,
    this.amenities = const <String>[],
    this.freeCancellation = false,
    this.breakfastIncluded = false,
    this.distanceLabel,
    this.currency = 'ج.م',
    this.nights = 1,
  });

  final String id;
  final String name;
  final String city;
  final double pricePerNight;
  final int stars;
  final double rating;
  final int reviewCount;
  final ImageProvider? image;
  final int imageSeed;
  final List<String> amenities;
  final bool freeCancellation;
  final bool breakfastIncluded;
  final String? distanceLabel;
  final String currency;
  final int nights;

  double get totalPrice => pricePerNight * nights;
}

/// Hotel card with stars, amenities and per-night/total price.
/// بطاقة فندق مع نجوم ومرافق وسعر الليلة والإجمالي.
class SukoonTravelHotelCard extends StatelessWidget {
  const SukoonTravelHotelCard({
    super.key,
    required this.hotel,
    this.onTap,
    this.onToggleWishlist,
    this.wishlisted = false,
  });

  final SukoonTravelHotel hotel;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onToggleWishlist;
  final bool wishlisted;

  IconData _amenityIcon(String amenity) {
    if (amenity.contains('واي فاي') || amenity.contains('إنترنت')) {
      return Icons.wifi_rounded;
    }
    if (amenity.contains('مسبح') || amenity.contains('حمام سباحة')) {
      return Icons.pool_rounded;
    }
    if (amenity.contains('جيم') || amenity.contains('رياضة')) {
      return Icons.fitness_center_rounded;
    }
    if (amenity.contains('شاطئ') || amenity.contains('بحر')) {
      return Icons.beach_access_rounded;
    }
    if (amenity.contains('موقف') || amenity.contains('جراج')) {
      return Icons.local_parking_rounded;
    }
    if (amenity.contains('سبا')) {
      return Icons.spa_rounded;
    }
    return Icons.check_circle_outline_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonTravelHotel h = hotel;
    return SukoonLifeCard(
      padding: EdgeInsetsDirectional.zero,
      onTap: onTap,
      semanticLabel: '${h.name}، ${h.city}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Stack(
            children: <Widget>[
              AspectRatio(
                aspectRatio: 2.0,
                child: SukoonLifeThumb(
                  image: h.image,
                  icon: Icons.hotel_rounded,
                  seed: h.imageSeed,
                  radius: SukoonRadius.lg,
                ),
              ),
              if (onToggleWishlist != null)
                PositionedDirectional(
                  top: SukoonSpacing.sm,
                  end: SukoonSpacing.sm,
                  child: Semantics(
                    button: true,
                    label: wishlisted
                        ? 'إزالة ${h.name} من المفضلة'
                        : 'حفظ ${h.name} في المفضلة',
                    child: GestureDetector(
                      onTap: () => onToggleWishlist!(!wishlisted),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: scheme.surface.withValues(alpha: 0.92),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          wishlisted
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 19,
                          color: wishlisted ? scheme.error : scheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              PositionedDirectional(
                bottom: SukoonSpacing.sm,
                start: SukoonSpacing.sm,
                child: Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: ShapeDecoration(
                    color: scheme.surfaceContainerLowest.withValues(
                      alpha: 0.94,
                    ),
                    shape: const StadiumBorder(),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: scheme.tertiary,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${SukoonLifeFormat.digits(h.rating.toStringAsFixed(1))} (${SukoonLifeFormat.compactCount(h.reviewCount)})',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.all(SukoonSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        h.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        for (int i = 0; i < h.stars; i++)
                          Icon(
                            Icons.star_rounded,
                            size: 13,
                            color: scheme.tertiary,
                          ),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.location_on_rounded,
                      size: 14,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      <String?>[
                        h.city,
                        h.distanceLabel,
                      ].whereType<String>().join(' • '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                if (h.amenities.isNotEmpty) ...<Widget>[
                  const SizedBox(height: SukoonSpacing.sm),
                  Wrap(
                    spacing: SukoonSpacing.xs,
                    runSpacing: SukoonSpacing.xs,
                    children: <Widget>[
                      for (final String amenity in h.amenities)
                        SukoonLifeChip(
                          label: amenity,
                          icon: _amenityIcon(amenity),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: SukoonSpacing.sm),
                Wrap(
                  spacing: SukoonSpacing.md,
                  children: <Widget>[
                    if (h.freeCancellation)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.assignment_return_rounded,
                            size: 15,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'إلغاء مجاني',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    if (h.breakfastIncluded)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.free_breakfast_rounded,
                            size: 15,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'فطار مشمول',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: SukoonSpacing.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      SukoonLifeFormat.money(
                        h.pricePerNight,
                        currency: h.currency,
                      ),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(bottom: 3),
                      child: Text(
                        '/ ليلة',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: SukoonSpacing.sm),
                    if (h.nights > 1)
                      Expanded(
                        child: Text(
                          '${SukoonLifeFormat.money(h.totalPrice, currency: h.currency)} لـ ${SukoonLifeFormat.digits(h.nights)} ليالي',
                          textAlign: TextAlign.end,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One itinerary entry. عنصر في خط السير.
@immutable
class SukoonTravelItineraryItem {
  const SukoonTravelItineraryItem({
    required this.timeLabel,
    required this.title,
    this.detail,
    this.icon = Icons.place_rounded,
    this.tag,
  });

  final String timeLabel;
  final String title;
  final String? detail;
  final IconData icon;

  /// e.g. «حجز مؤكد». وسم اختياري.
  final String? tag;
}

/// One itinerary day. يوم في خط السير.
@immutable
class SukoonTravelItineraryDay {
  const SukoonTravelItineraryDay({
    required this.dayLabel,
    required this.items,
    this.dateLabel,
  });

  final String dayLabel;
  final String? dateLabel;
  final List<SukoonTravelItineraryItem> items;
}

/// Itinerary timeline grouped by day. خط سير الرحلة مجمّع بالأيام.
class SukoonTravelItinerary extends StatelessWidget {
  const SukoonTravelItinerary({super.key, required this.days, this.onItemTap});

  final List<SukoonTravelItineraryDay> days;
  final void Function(int dayIndex, SukoonTravelItineraryItem item)? onItemTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int d = 0; d < days.length; d++) ...<Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: SukoonSpacing.sm,
                  vertical: 5,
                ),
                decoration: ShapeDecoration(
                  color: scheme.primary,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  days[d].dayLabel,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (days[d].dateLabel != null) ...<Widget>[
                const SizedBox(width: SukoonSpacing.sm),
                Text(
                  days[d].dateLabel!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: SukoonSpacing.md),
          for (int i = 0; i < days[d].items.length; i++)
            _ItineraryRow(
              item: days[d].items[i],
              isLast: i == days[d].items.length - 1,
              onTap: onItemTap == null
                  ? null
                  : () => onItemTap!(d, days[d].items[i]),
            ),
          if (d < days.length - 1) const SizedBox(height: SukoonSpacing.lg),
        ],
      ],
    );
  }
}

class _ItineraryRow extends StatelessWidget {
  const _ItineraryRow({required this.item, required this.isLast, this.onTap});

  final SukoonTravelItineraryItem item;
  final bool isLast;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 52,
            child: Text(
              item.timeLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Column(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  item.icon,
                  size: 18,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2.5,
                    margin: const EdgeInsetsDirectional.symmetric(vertical: 3),
                    decoration: ShapeDecoration(
                      color: scheme.surfaceContainerHighest,
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: SukoonSpacing.sm),
          Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                bottom: isLast ? 0 : SukoonSpacing.md,
              ),
              child: GestureDetector(
                onTap: onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            item.title,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (item.tag != null) ...<Widget>[
                          const SizedBox(width: 6),
                          SukoonLifeChip(label: item.tag!, selected: true),
                        ],
                      ],
                    ),
                    if (item.detail != null)
                      Text(
                        item.detail!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Painted Code-39-ish barcode from a string seed. باركود مرسوم.
class SukoonTravelBarcodePainter extends CustomPainter {
  const SukoonTravelBarcodePainter({required this.data, required this.color});

  final String data;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;
    // Deterministic pseudo-random bar widths from the data hash.
    int seed = data.codeUnits.fold<int>(7, (int a, int b) => a * 31 + b);
    double x = 0;
    bool draw = true;
    while (x < size.width) {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      final double w = 1.2 + (seed % 4) * 1.1;
      if (draw) {
        canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), paint);
      }
      x += w + 1.1;
      draw = !draw;
    }
  }

  @override
  bool shouldRepaint(SukoonTravelBarcodePainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.color != color;
}

/// Boarding pass v2: route hero, perforation line with punched
/// notches, seat/gate/boarding grid and painted barcode.
/// بطاقة صعود طائرة مع خط تقطيع وباركود.
class SukoonTravelBoardingPass extends StatelessWidget {
  const SukoonTravelBoardingPass({
    super.key,
    required this.passenger,
    required this.flight,
    required this.seat,
    required this.gate,
    required this.boardingLabel,
    this.group = 'A',
    this.bookingCode = 'SKN7A2',
    this.dateLabel,
  });

  final String passenger;
  final SukoonTravelFlight flight;
  final String seat;
  final String gate;
  final String boardingLabel;
  final String group;
  final String bookingCode;
  final String? dateLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    Widget field(
      String label,
      String value, {
      bool big = false,
      bool alignEnd = false,
    }) {
      return Expanded(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: alignEnd
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                value,
                style:
                    (big
                            ? theme.textTheme.headlineSmall
                            : theme.textTheme.titleMedium)
                        ?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
              ),
            ],
          ),
        ),
      );
    }

    return Semantics(
      label:
          'بطاقة صعود $passenger، من ${flight.fromCity} إلى ${flight.toCity}، مقعد $seat، بوابة $gate',
      child: Container(
        decoration: ShapeDecoration(
          color: scheme.surfaceContainerLowest,
          shape: SukoonPetalBorder(
            side: BorderSide(color: scheme.outlineVariant),
          ),
          shadows: <BoxShadow>[
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.10),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsetsDirectional.all(SukoonSpacing.md),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: <Color>[
                    scheme.primary,
                    scheme.primary.withValues(alpha: 0.82),
                  ],
                ),
                borderRadius: const BorderRadiusDirectional.only(
                  topStart: Radius.circular(SukoonRadius.lg),
                  topEnd: Radius.circular(SukoonRadius.lg),
                ),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.flight_takeoff_rounded,
                    color: scheme.onPrimary,
                    size: 22,
                  ),
                  const SizedBox(width: SukoonSpacing.sm),
                  Expanded(
                    child: Text(
                      flight.airline,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  SukoonLifeChip(
                    label: flight.cabin,
                    selected: true,
                    filledColor: scheme.tertiary,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.all(SukoonSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      field(flight.fromCity, flight.fromCode, big: true),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(top: 10),
                        child: Icon(
                          Icons.flight_rounded,
                          color: scheme.primary,
                          size: 24,
                        ),
                      ),
                      field(
                        flight.toCity,
                        flight.toCode,
                        big: true,
                        alignEnd: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: SukoonSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      field('الإقلاع', flight.departLabel),
                      field('الوصول', flight.arriveLabel),
                      if (dateLabel != null) field('التاريخ', dateLabel!),
                      field('المدة', flight.durationLabel),
                    ],
                  ),
                ],
              ),
            ),
            const _Perforation(),
            Padding(
              padding: const EdgeInsetsDirectional.all(SukoonSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      field('المقعد', seat, big: true),
                      field('البوابة', gate, big: true),
                      field('الصعود', boardingLabel, big: true),
                      field('المجموعة', group, big: true),
                    ],
                  ),
                  const SizedBox(height: SukoonSpacing.md),
                  Row(
                    children: <Widget>[
                      SukoonLifeAvatar(name: passenger, size: 36),
                      const SizedBox(width: SukoonSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              passenger,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: scheme.onSurface,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'رمز الحجز $bookingCode',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SukoonSeedDot(size: 10),
                    ],
                  ),
                  const SizedBox(height: SukoonSpacing.md),
                  SizedBox(
                    height: 56,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: SukoonTravelBarcodePainter(
                        data: '$bookingCode$seat$gate',
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: Text(
                      bookingCode,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        letterSpacing: 4,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Perforation extends StatelessWidget {
  const _Perforation();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 24,
      child: Stack(
        children: <Widget>[
          Center(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final int dashes = (constraints.maxWidth / 14).floor();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    for (int i = 0; i < dashes; i++)
                      Container(
                        width: 7,
                        height: 1.8,
                        color: scheme.outlineVariant,
                      ),
                  ],
                );
              },
            ),
          ),
          PositionedDirectional(
            start: -12,
            top: 0,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: scheme.surface,
                shape: BoxShape.circle,
                border: Border.all(color: scheme.outlineVariant),
              ),
            ),
          ),
          PositionedDirectional(
            end: -12,
            top: 0,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: scheme.surface,
                shape: BoxShape.circle,
                border: Border.all(color: scheme.outlineVariant),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A travel destination spot. وجهة سفر.
@immutable
class SukoonTravelDestinationSpot {
  const SukoonTravelDestinationSpot({
    required this.id,
    required this.name,
    required this.country,
    this.image,
    this.imageSeed = 0,
    this.rating = 0,
    this.priceFrom,
    this.tagline,
    this.currency = 'ج.م',
  });

  final String id;
  final String name;
  final String country;
  final ImageProvider? image;
  final int imageSeed;
  final double rating;
  final double? priceFrom;
  final String? tagline;
  final String currency;
}

/// Destination card with overlay name/rating/price. بطاقة وجهة.
class SukoonTravelDestinationCard extends StatelessWidget {
  const SukoonTravelDestinationCard({
    super.key,
    required this.spot,
    this.onTap,
    this.width = 210,
    this.height = 270,
  });

  final SukoonTravelDestinationSpot spot;
  final VoidCallback? onTap;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Semantics(
      button: onTap != null,
      label: '${spot.name}، ${spot.country}',
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              SukoonLifeThumb(
                image: spot.image,
                icon: Icons.landscape_rounded,
                seed: spot.imageSeed,
                radius: SukoonRadius.xl,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: SukoonRadius.petalLarge,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      scheme.scrim.withValues(alpha: 0),
                      scheme.scrim.withValues(alpha: 0.62),
                    ],
                    stops: const <double>[0.45, 1],
                  ),
                ),
              ),
              if (spot.rating > 0)
                PositionedDirectional(
                  top: SukoonSpacing.sm,
                  start: SukoonSpacing.sm,
                  child: Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: ShapeDecoration(
                      color: scheme.surfaceContainerLowest.withValues(
                        alpha: 0.92,
                      ),
                      shape: const StadiumBorder(),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.star_rounded,
                          size: 13,
                          color: scheme.tertiary,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          SukoonLifeFormat.digits(
                            spot.rating.toStringAsFixed(1),
                          ),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              PositionedDirectional(
                bottom: SukoonSpacing.md,
                start: SukoonSpacing.md,
                end: SukoonSpacing.md,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      spot.name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: scheme.surface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      <String?>[
                        spot.country,
                        spot.tagline,
                      ].whereType<String>().join(' • '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.surface.withValues(alpha: 0.85),
                      ),
                    ),
                    if (spot.priceFrom != null) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        'رحلات تبدأ من ${SukoonLifeFormat.money(spot.priceFrom!, currency: spot.currency)}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.surface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One currency with its rate to the base currency. عملة وسعر صرفها.
@immutable
class SukoonTravelCurrencyRate {
  const SukoonTravelCurrencyRate({
    required this.code,
    required this.name,
    required this.symbol,
    required this.rateToBase,
    this.flag = '🌍',
  });

  /// ISO code, e.g. USD. رمز العملة.
  final String code;
  final String name;
  final String symbol;

  /// How many base-currency units one unit buys. سعر الوحدة بالأساسية.
  final double rateToBase;
  final String flag;
}

/// Currency converter: two amount fields, currency pickers, swap
/// button and live rate line. محوّل عملات مع زر تبديل.
class SukoonTravelCurrencyConverter extends StatefulWidget {
  const SukoonTravelCurrencyConverter({
    super.key,
    this.rates = SukoonTravelSamples.rates,
    this.initialFrom = 'EGP',
    this.initialTo = 'USD',
    this.initialAmount = 1000,
    this.onConverted,
  });

  final List<SukoonTravelCurrencyRate> rates;
  final String initialFrom;
  final String initialTo;
  final double initialAmount;
  final void Function(double amount, String from, String to, double result)?
  onConverted;

  @override
  State<SukoonTravelCurrencyConverter> createState() =>
      _SukoonTravelCurrencyConverterState();
}

class _SukoonTravelCurrencyConverterState
    extends State<SukoonTravelCurrencyConverter> {
  late SukoonTravelCurrencyRate _from;
  late SukoonTravelCurrencyRate _to;
  late final TextEditingController _fromController;
  late final TextEditingController _toController;
  bool _editingFrom = true;

  @override
  void initState() {
    super.initState();
    _from = _byCode(widget.initialFrom);
    _to = _byCode(widget.initialTo);
    _fromController = TextEditingController(
      text: _formatInput(widget.initialAmount),
    );
    _toController = TextEditingController();
    _recalculate(fromChanged: true, notify: false);
  }

  SukoonTravelCurrencyRate _byCode(String code) {
    for (final SukoonTravelCurrencyRate rate in widget.rates) {
      if (rate.code == code) {
        return rate;
      }
    }
    return widget.rates.first;
  }

  double get _rate => _from.rateToBase / _to.rateToBase;

  String _formatInput(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }

  void _recalculate({required bool fromChanged, bool notify = true}) {
    if (fromChanged) {
      final double amount = double.tryParse(_fromController.text) ?? 0;
      final double result = amount * _rate;
      _toController.text = _formatInput(result);
      if (notify) {
        widget.onConverted?.call(amount, _from.code, _to.code, result);
      }
    } else {
      final double amount = double.tryParse(_toController.text) ?? 0;
      final double result = _rate == 0 ? 0 : amount / _rate;
      _fromController.text = _formatInput(result);
      if (notify) {
        widget.onConverted?.call(result, _from.code, _to.code, amount);
      }
    }
  }

  void _swap() {
    setState(() {
      final SukoonTravelCurrencyRate temp = _from;
      _from = _to;
      _to = temp;
      final String tempText = _fromController.text;
      _fromController.text = _toController.text;
      _toController.text = tempText;
    });
    _recalculate(fromChanged: true);
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    Widget amountField({
      required String label,
      required SukoonTravelCurrencyRate currency,
      required TextEditingController controller,
      required bool isFrom,
    }) {
      return Container(
        padding: const EdgeInsetsDirectional.all(SukoonSpacing.md),
        decoration: ShapeDecoration(
          color: scheme.surfaceContainerLow,
          shape: SukoonPetalBorder(
            side: BorderSide(
              color: (_editingFrom == isFrom)
                  ? scheme.primary
                  : scheme.outlineVariant,
              width: (_editingFrom == isFrom) ? 1.6 : 1,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: SukoonSpacing.xs),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: controller,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
                    ],
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsetsDirectional.zero,
                    ),
                    onTap: () => setState(() => _editingFrom = isFrom),
                    onChanged: (_) {
                      _editingFrom = isFrom;
                      _recalculate(fromChanged: isFrom);
                      setState(() {});
                    },
                  ),
                ),
                _CurrencyPickerButton(
                  rates: widget.rates,
                  selected: currency,
                  onPick: (SukoonTravelCurrencyRate picked) {
                    setState(() {
                      if (isFrom) {
                        _from = picked;
                      } else {
                        _to = picked;
                      }
                    });
                    _recalculate(fromChanged: true);
                  },
                ),
              ],
            ),
            Text(
              currency.name,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return SukoonLifeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SukoonLifeSectionTitle(
            title: 'محوّل العملات',
            subtitle: 'أسعار استرشادية للسفر',
          ),
          const SizedBox(height: SukoonSpacing.md),
          amountField(
            label: 'من',
            currency: _from,
            controller: _fromController,
            isFrom: true,
          ),
          Center(
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(vertical: 6),
              child: Semantics(
                button: true,
                label: 'تبديل العملتين',
                child: GestureDetector(
                  onTap: _swap,
                  child: AnimatedRotation(
                    turns: _editingFrom ? 0 : 0.5,
                    duration: reduced ? Duration.zero : SukoonMotion.bloom,
                    curve: SukoonMotion.bloomCurve,
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        shape: BoxShape.circle,
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: scheme.shadow.withValues(alpha: 0.2),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.swap_vert_rounded,
                        color: scheme.onPrimary,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          amountField(
            label: 'إلى',
            currency: _to,
            controller: _toController,
            isFrom: false,
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            children: <Widget>[
              Icon(
                Icons.currency_exchange_rounded,
                size: 17,
                color: scheme.primary,
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Expanded(
                child: Text(
                  '١ ${_from.code} = ${SukoonLifeFormat.grouped(_rate, decimals: _rate < 1 ? 4 : 2)} ${_to.code}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SukoonSeedDot(size: 8),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          Wrap(
            spacing: SukoonSpacing.xs,
            children: <Widget>[
              for (final int quick in <int>[100, 500, 1000, 5000])
                SukoonLifeChip(
                  label: SukoonLifeFormat.grouped(quick),
                  onTap: () {
                    _fromController.text = quick.toString();
                    _editingFrom = true;
                    _recalculate(fromChanged: true);
                    setState(() {});
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CurrencyPickerButton extends StatelessWidget {
  const _CurrencyPickerButton({
    required this.rates,
    required this.selected,
    required this.onPick,
  });

  final List<SukoonTravelCurrencyRate> rates;
  final SukoonTravelCurrencyRate selected;
  final ValueChanged<SukoonTravelCurrencyRate> onPick;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Semantics(
      button: true,
      label: 'اختيار العملة، الحالية ${selected.name}',
      child: GestureDetector(
        onTap: () async {
          final SukoonTravelCurrencyRate? picked =
              await showModalBottomSheet<SukoonTravelCurrencyRate>(
                context: context,
                builder: (BuildContext sheetContext) {
                  return SafeArea(
                    child: ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsetsDirectional.all(
                        SukoonSpacing.md,
                      ),
                      children: <Widget>[
                        const SukoonLifeSectionTitle(title: 'اختر العملة'),
                        const SizedBox(height: SukoonSpacing.sm),
                        for (final SukoonTravelCurrencyRate rate in rates)
                          ListTile(
                            leading: Text(
                              rate.flag,
                              style: const TextStyle(fontSize: 22),
                            ),
                            title: Text('${rate.name} (${rate.code})'),
                            trailing: rate.code == selected.code
                                ? Icon(
                                    Icons.check_circle_rounded,
                                    color: scheme.primary,
                                  )
                                : null,
                            onTap: () => Navigator.of(sheetContext).pop(rate),
                          ),
                      ],
                    ),
                  );
                },
              );
          if (picked != null) {
            onPick(picked);
          }
        },
        child: Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: SukoonSpacing.sm,
            vertical: SukoonSpacing.xs,
          ),
          decoration: ShapeDecoration(
            color: scheme.surfaceContainerLowest,
            shape: StadiumBorder(
              side: BorderSide(color: scheme.outlineVariant),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(selected.flag, style: const TextStyle(fontSize: 17)),
              const SizedBox(width: 5),
              Text(
                selected.code,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Icon(
                Icons.expand_more_rounded,
                size: 17,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Simulated travel content. محتوى سفر تجريبي.
abstract final class SukoonTravelSamples {
  static const List<SukoonTravelFlight> flights = <SukoonTravelFlight>[
    SukoonTravelFlight(
      id: 'f1',
      airline: 'طيران سكون',
      fromCode: 'CAI',
      fromCity: 'القاهرة',
      toCode: 'DXB',
      toCity: 'دبي',
      departLabel: '٩:٣٠ ص',
      arriveLabel: '٢:٤٥ م',
      durationLabel: '٣ س ١٥ د',
      price: 8450,
      cabin: 'اقتصادية',
      baggageKg: 30,
      aircraft: 'إيرباص A321',
      refundable: true,
    ),
    SukoonTravelFlight(
      id: 'f2',
      airline: 'النيل للطيران',
      fromCode: 'CAI',
      fromCity: 'القاهرة',
      toCode: 'DXB',
      toCity: 'دبي',
      departLabel: '١١:٥٥ م',
      arriveLabel: '٧:٢٠ ص',
      durationLabel: '٥ س ٢٥ د',
      price: 6980,
      stops: 1,
      stopCity: 'الدوحة',
      baggageKg: 23,
    ),
    SukoonTravelFlight(
      id: 'f3',
      airline: 'طيران سكون',
      fromCode: 'CAI',
      fromCity: 'القاهرة',
      toCode: 'HRG',
      toCity: 'الغردقة',
      departLabel: '٧:٠٠ ص',
      arriveLabel: '٨:١٠ ص',
      durationLabel: '١ س ١٠ د',
      price: 2950,
      cabin: 'اقتصادية مميزة',
      baggageKg: 23,
      refundable: true,
    ),
  ];

  static const List<SukoonTravelHotel> hotels = <SukoonTravelHotel>[
    SukoonTravelHotel(
      id: 'h1',
      name: 'منتجع بتلة البحر الأحمر',
      city: 'الغردقة',
      pricePerNight: 4200,
      stars: 5,
      rating: 4.8,
      reviewCount: 5210,
      imageSeed: 0,
      amenities: <String>['شاطئ خاص', 'مسبح', 'واي فاي', 'سبا'],
      freeCancellation: true,
      breakfastIncluded: true,
      distanceLabel: 'على البحر مباشرة',
      nights: 3,
    ),
    SukoonTravelHotel(
      id: 'h2',
      name: 'فندق بيت سكون التراثي',
      city: 'القاهرة — الزمالك',
      pricePerNight: 2650,
      stars: 4,
      rating: 4.7,
      reviewCount: 1890,
      imageSeed: 1,
      amenities: <String>['واي فاي', 'جيم', 'موقف سيارات'],
      freeCancellation: true,
      distanceLabel: '٥ دقائق من النيل',
      nights: 2,
    ),
  ];

  static const List<SukoonTravelItineraryDay> itinerary =
      <SukoonTravelItineraryDay>[
        SukoonTravelItineraryDay(
          dayLabel: 'اليوم الأول',
          dateLabel: 'الخميس ١٢ مارس',
          items: <SukoonTravelItineraryItem>[
            SukoonTravelItineraryItem(
              timeLabel: '٧:٠٠ ص',
              title: 'رحلة القاهرة → الغردقة',
              detail: 'طيران سكون SK-204 • مقعد 14A • بوابة B7',
              icon: Icons.flight_takeoff_rounded,
              tag: 'حجز مؤكد',
            ),
            SukoonTravelItineraryItem(
              timeLabel: '٩:٣٠ ص',
              title: 'تسجيل الدخول بالمنتجع',
              detail: 'منتجع بتلة البحر الأحمر • غرفة بإطلالة بحرية',
              icon: Icons.hotel_rounded,
              tag: 'حجز مؤكد',
            ),
            SukoonTravelItineraryItem(
              timeLabel: '٤:٠٠ م',
              title: 'غروب على الشاطئ',
              detail: 'جلسة هادية على رصيف المنتجع',
              icon: Icons.wb_twilight_rounded,
            ),
          ],
        ),
        SukoonTravelItineraryDay(
          dayLabel: 'اليوم الثاني',
          dateLabel: 'الجمعة ١٣ مارس',
          items: <SukoonTravelItineraryItem>[
            SukoonTravelItineraryItem(
              timeLabel: '٩:٠٠ ص',
              title: 'رحلة بحرية لجزيرة الجفتون',
              detail: 'سنوركلينج وغداء على المركب • التجمع في اللوبي',
              icon: Icons.sailing_rounded,
              tag: 'مدفوع',
            ),
            SukoonTravelItineraryItem(
              timeLabel: '٧:٣٠ م',
              title: 'عشاء مأكولات بحرية',
              detail: 'مطعم بيت سكون على الممشى السياحي',
              icon: Icons.restaurant_rounded,
            ),
          ],
        ),
      ];

  static const List<SukoonTravelDestinationSpot> destinations =
      <SukoonTravelDestinationSpot>[
        SukoonTravelDestinationSpot(
          id: 'hurghada',
          name: 'الغردقة',
          country: 'مصر',
          imageSeed: 0,
          rating: 4.8,
          priceFrom: 2950,
          tagline: 'بحر أحمر هادئ',
        ),
        SukoonTravelDestinationSpot(
          id: 'luxor',
          name: 'الأقصر',
          country: 'مصر',
          imageSeed: 1,
          rating: 4.9,
          priceFrom: 3400,
          tagline: 'معابد ونيل',
        ),
        SukoonTravelDestinationSpot(
          id: 'dubai',
          name: 'دبي',
          country: 'الإمارات',
          imageSeed: 2,
          rating: 4.7,
          priceFrom: 8450,
          tagline: 'مدينة المستقبل',
        ),
        SukoonTravelDestinationSpot(
          id: 'istanbul',
          name: 'إسطنبول',
          country: 'تركيا',
          imageSeed: 3,
          rating: 4.8,
          priceFrom: 11200,
          tagline: 'بين قارتين',
        ),
      ];

  /// Rates to EGP (base). أسعار الصرف مقابل الجنيه.
  static const List<SukoonTravelCurrencyRate> rates =
      <SukoonTravelCurrencyRate>[
        SukoonTravelCurrencyRate(
          code: 'EGP',
          name: 'جنيه مصري',
          symbol: 'ج.م',
          rateToBase: 1,
          flag: '🇪🇬',
        ),
        SukoonTravelCurrencyRate(
          code: 'USD',
          name: 'دولار أمريكي',
          symbol: r'$',
          rateToBase: 48.5,
          flag: '🇺🇸',
        ),
        SukoonTravelCurrencyRate(
          code: 'EUR',
          name: 'يورو',
          symbol: '€',
          rateToBase: 52.3,
          flag: '🇪🇺',
        ),
        SukoonTravelCurrencyRate(
          code: 'SAR',
          name: 'ريال سعودي',
          symbol: 'ر.س',
          rateToBase: 12.93,
          flag: '🇸🇦',
        ),
        SukoonTravelCurrencyRate(
          code: 'AED',
          name: 'درهم إماراتي',
          symbol: 'د.إ',
          rateToBase: 13.2,
          flag: '🇦🇪',
        ),
        SukoonTravelCurrencyRate(
          code: 'GBP',
          name: 'جنيه إسترليني',
          symbol: '£',
          rateToBase: 61.4,
          flag: '🇬🇧',
        ),
      ];
}
