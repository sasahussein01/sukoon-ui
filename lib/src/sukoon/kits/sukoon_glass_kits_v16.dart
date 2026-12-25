// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v16 — flagship Glass Island kits, second wave.
///
/// Four complete, reusable flagship experiences on the calm Glass Island
/// identity: frosted matte glass over [SukoonBackdrop], the black island,
/// petal seed corners, one small gold seed, sage / olive / gold only,
/// Arabic RTL first, and deliberately **no glow, aurora or neon** —
/// depth comes from blur, hairline specular edges and one quiet shadow.
///
/// 1. [SukoonGlassTravelKit] — destinations, date/guest sheet, flight and
///    hotel results, booking summary, island confirmation state.
/// 2. [SukoonGlassFoodKit] — restaurants, menu, cart sheet, order
///    tracking timeline and island live-tracking state.
/// 3. [SukoonGlassCameraKit] — glass camera *chrome only* (viewfinder
///    overlay, modes, seed shutter, zoom, flash/timer). It does not open
///    a camera; wire [SukoonGlassCameraKit.onCapture] to your camera
///    plugin and put its preview under the overlay.
/// 4. [SukoonGlassMapsKit] — glass maps over a *procedural* calm-streets
///    canvas (no real map tiles), glass search, place sheet, route
///    summary and island navigation state. Wire the callbacks to your
///    maps provider for real data.
///
/// Every kit is a Scaffold-less body widget with simulated demo data and
/// callbacks, so a real app replaces the data and listens:
///
/// ```dart
/// Scaffold(body: SukoonGlassTravelKit(onBooked: (summary) { /* … */ }))
/// ```
///
/// Or one line for a whole app: `runApp(const SukoonGlassTravelApp());`
/// (same pattern: `…FoodApp`, `…CameraApp`, `…MapsApp`).
///
/// `islandTopPadding` reserves space for the floating black island;
/// `preset` picks the backdrop + frost family and each kit re-themes its
/// subtree brightness to match, so glass controls always read correctly.
/// All layouts are RTL-safe and overflow-safe at 390 logical pixels wide.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../icons.dart';
import '../../scaffold.dart';
import '../../theme.dart';
import '../app/sukoon_app.dart';
import '../glass/sukoon_glass_components_v15.dart';
import '../glass/sukoon_glass_controls.dart';
import '../glass/sukoon_glass_surface.dart';
import '../glass/sukoon_glass_tokens.dart';
import '../glass/sukoon_island_v5.dart';

// ---------------------------------------------------------------------------
// Shared formatting + palette accents (matte, desaturated)
// ---------------------------------------------------------------------------

const Color _clay = Color(0xFFB07A5B);
const Color _slate = Color(0xFF6E7F8D);
const Color _plum = Color(0xFF7D6B7A);
const Color _sand = Color(0xFFC2A878);

bool _isDark(SukoonGlassPreset preset) => preset.isDark;
SukoonGlassTokens _tok(SukoonGlassPreset preset) =>
    preset.tokens(preset.isDark);

/// Formats [amount] calmly for Arabic price labels: thousands separated,
/// no decimals unless the amount has a fraction. `sukoonGlassMoney(12500)`
/// → `'12,500 ج.م'`.
String sukoonGlassMoney(num amount, {String currency = 'ج.م'}) {
  final bool negative = amount < 0;
  final double abs = amount.abs().toDouble();
  final String fixed = abs == abs.roundToDouble()
      ? abs.round().toString()
      : abs.toStringAsFixed(2);
  final List<String> parts = fixed.split('.');
  final StringBuffer grouped = StringBuffer();
  final String digits = parts.first;
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) grouped.write(',');
    grouped.write(digits[i]);
  }
  final String number = parts.length > 1
      ? '$grouped.${parts[1]}'
      : grouped.toString();
  return '${negative ? '−' : ''}$number $currency';
}

/// Arabic short date label, e.g. `'الخميس ١٢ مارس'`-style with western
/// digits kept for prices/times consistency: `'الخميس 12 مارس'`.
String sukoonGlassDateLabel(DateTime date) {
  const List<String> weekdays = <String>[
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];
  const List<String> months = <String>[
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];
  return '${weekdays[date.weekday - 1]} ${date.day} ${months[date.month - 1]}';
}

TextStyle _eyebrowStyle(bool dark) => TextStyle(
  fontSize: 12.5,
  fontWeight: FontWeight.w700,
  height: 1.35,
  color: dark ? SukoonGlassColors.goldSoft : SukoonGlassColors.olive,
);

TextStyle _titleStyle(bool dark) => TextStyle(
  fontSize: 30,
  fontWeight: FontWeight.w800,
  height: 1.25,
  color: sukoonGlassInk(dark),
);

TextStyle _sectionStyle(bool dark) => TextStyle(
  fontSize: 17,
  fontWeight: FontWeight.w800,
  height: 1.35,
  color: sukoonGlassInk(dark),
);

TextStyle _bodyStyle(bool dark, {double size = 14.5, FontWeight? weight}) =>
    TextStyle(
      fontSize: size,
      fontWeight: weight ?? FontWeight.w500,
      height: 1.5,
      color: sukoonGlassInk(dark),
    );

TextStyle _mutedStyle(bool dark, {double size = 12.5}) => TextStyle(
  fontSize: size,
  fontWeight: FontWeight.w500,
  height: 1.45,
  color: sukoonGlassMutedInk(dark),
);

// ---------------------------------------------------------------------------
// Travel models
// ---------------------------------------------------------------------------

/// One destination in the travel kit. [accent] tints its procedural
/// glass artwork; no photo asset is required.
@immutable
class SukoonTravelDestination {
  const SukoonTravelDestination({
    required this.id,
    required this.name,
    required this.country,
    this.tagline = '',
    this.rating = 4.8,
    this.pricePerNight = 2400,
    this.currency = 'ج.م',
    this.accent = SukoonGlassColors.sage,
    this.icon = Icons.landscape_rounded,
    this.tags = const <String>[],
  });

  final String id;
  final String name;
  final String country;
  final String tagline;
  final double rating;

  /// Indicative nightly price shown on the card («من … / الليلة»).
  final double pricePerNight;
  final String currency;
  final Color accent;
  final IconData icon;
  final List<String> tags;

  SukoonTravelDestination copyWith({
    String? name,
    String? country,
    String? tagline,
    double? rating,
    double? pricePerNight,
    List<String>? tags,
  }) => SukoonTravelDestination(
    id: id,
    name: name ?? this.name,
    country: country ?? this.country,
    tagline: tagline ?? this.tagline,
    rating: rating ?? this.rating,
    pricePerNight: pricePerNight ?? this.pricePerNight,
    currency: currency,
    accent: accent,
    icon: icon,
    tags: tags ?? this.tags,
  );

  /// Calm simulated destinations (replace with your catalogue).
  static const List<SukoonTravelDestination> demo = <SukoonTravelDestination>[
    SukoonTravelDestination(
      id: 'siwa',
      name: 'سيوة',
      country: 'مصر',
      tagline: 'واحة هادئة بين النخيل والملح',
      rating: 4.9,
      pricePerNight: 1850,
      accent: _sand,
      icon: Icons.wb_sunny_outlined,
      tags: <String>['واحة', 'استرخاء'],
    ),
    SukoonTravelDestination(
      id: 'dahab',
      name: 'دهب',
      country: 'مصر',
      tagline: 'بحر صافٍ وإيقاع بطيء',
      rating: 4.8,
      pricePerNight: 2200,
      accent: _slate,
      icon: Icons.waves_rounded,
      tags: <String>['بحر', 'غوص'],
    ),
    SukoonTravelDestination(
      id: 'aswan',
      name: 'أسوان',
      country: 'مصر',
      tagline: 'نيل ذهبي وشتاء دافئ',
      rating: 4.9,
      pricePerNight: 2600,
      accent: SukoonGlassColors.olive,
      icon: Icons.sailing_outlined,
      tags: <String>['نيل', 'تاريخ'],
    ),
    SukoonTravelDestination(
      id: 'fayoum',
      name: 'الفيوم',
      country: 'مصر',
      tagline: 'بحيرات وقرى فخّار على بُعد ساعة',
      rating: 4.7,
      pricePerNight: 1400,
      accent: _plum,
      icon: Icons.park_outlined,
      tags: <String>['طبيعة', 'قريب'],
    ),
  ];

  @override
  bool operator ==(Object other) =>
      other is SukoonTravelDestination && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// One flight result row. Times are display strings so any provider's
/// formatting drops in unchanged.
@immutable
class SukoonFlightOffer {
  const SukoonFlightOffer({
    required this.id,
    required this.airline,
    required this.fromCode,
    required this.toCode,
    required this.departText,
    required this.arriveText,
    this.durationText = '',
    this.stops = 0,
    required this.price,
    this.currency = 'ج.م',
    this.cabin = 'اقتصادية',
  });

  final String id;
  final String airline;
  final String fromCode;
  final String toCode;
  final String departText;
  final String arriveText;
  final String durationText;

  /// 0 = direct («مباشرة»).
  final int stops;

  /// Price per traveller.
  final double price;
  final String currency;
  final String cabin;

  String get stopsLabel => switch (stops) {
    0 => 'مباشرة',
    1 => 'توقف واحد',
    _ => '$stops توقفات',
  };

  static const List<SukoonFlightOffer> demo = <SukoonFlightOffer>[
    SukoonFlightOffer(
      id: 'f1',
      airline: 'طيران السكون',
      fromCode: 'CAI',
      toCode: 'SSH',
      departText: '08:10',
      arriveText: '09:15',
      durationText: '١ س ٥ د',
      price: 3450,
    ),
    SukoonFlightOffer(
      id: 'f2',
      airline: 'نيل إير',
      fromCode: 'CAI',
      toCode: 'SSH',
      departText: '13:40',
      arriveText: '14:50',
      durationText: '١ س ١٠ د',
      price: 2980,
    ),
    SukoonFlightOffer(
      id: 'f3',
      airline: 'طيران السكون',
      fromCode: 'CAI',
      toCode: 'HRG',
      departText: '18:25',
      arriveText: '20:40',
      durationText: '٢ س ١٥ د',
      stops: 1,
      price: 2610,
      cabin: 'اقتصادية مميزة',
    ),
  ];

  @override
  bool operator ==(Object other) =>
      other is SukoonFlightOffer && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// One hotel result row.
@immutable
class SukoonHotelOffer {
  const SukoonHotelOffer({
    required this.id,
    required this.name,
    this.area = '',
    this.rating = 4.8,
    this.reviews = 0,
    required this.pricePerNight,
    this.currency = 'ج.م',
    this.accent = SukoonGlassColors.sage,
    this.icon = Icons.hotel_outlined,
    this.perks = const <String>[],
    this.freeCancellation = true,
  });

  final String id;
  final String name;
  final String area;
  final double rating;
  final int reviews;
  final double pricePerNight;
  final String currency;
  final Color accent;
  final IconData icon;
  final List<String> perks;
  final bool freeCancellation;

  static const List<SukoonHotelOffer> demo = <SukoonHotelOffer>[
    SukoonHotelOffer(
      id: 'h1',
      name: 'بيت النخيل',
      area: 'وسط الواحة',
      rating: 4.9,
      reviews: 1284,
      pricePerNight: 1850,
      accent: _sand,
      perks: <String>['إفطار', 'مسبح ملحي', 'واي فاي'],
    ),
    SukoonHotelOffer(
      id: 'h2',
      name: 'زجاج البحر',
      area: 'على الشاطئ',
      rating: 4.8,
      reviews: 932,
      pricePerNight: 2640,
      accent: _slate,
      icon: Icons.waves_rounded,
      perks: <String>['إطلالة بحر', 'سبا'],
    ),
    SukoonHotelOffer(
      id: 'h3',
      name: 'دار الزيتون',
      area: 'الحي القديم',
      rating: 4.7,
      reviews: 517,
      pricePerNight: 1490,
      accent: SukoonGlassColors.olive,
      icon: Icons.park_outlined,
      perks: <String>['حديقة', 'إفطار'],
      freeCancellation: false,
    ),
  ];

  @override
  bool operator ==(Object other) => other is SukoonHotelOffer && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// The traveller's current choice: where, when, how many.
@immutable
class SukoonTravelSelection {
  SukoonTravelSelection({
    required this.destination,
    DateTime? checkIn,
    DateTime? checkOut,
    this.guests = 2,
    this.rooms = 1,
  }) : checkIn = checkIn ?? DateTime.now().add(const Duration(days: 7)),
       checkOut =
           checkOut ??
           (checkIn ?? DateTime.now().add(const Duration(days: 7))).add(
             const Duration(days: 3),
           );

  final SukoonTravelDestination destination;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final int rooms;

  /// Whole nights between check-in and check-out (at least 1).
  int get nights => math.max(
    1,
    DateTime(
      checkOut.year,
      checkOut.month,
      checkOut.day,
    ).difference(DateTime(checkIn.year, checkIn.month, checkIn.day)).inDays,
  );

  String get dateRangeLabel =>
      '${sukoonGlassDateLabel(checkIn)} ← ${sukoonGlassDateLabel(checkOut)}';

  String get guestsLabel => guests == 1 ? 'ضيف واحد' : '$guests ضيوف';

  SukoonTravelSelection copyWith({
    SukoonTravelDestination? destination,
    DateTime? checkIn,
    DateTime? checkOut,
    int? guests,
    int? rooms,
  }) => SukoonTravelSelection(
    destination: destination ?? this.destination,
    checkIn: checkIn ?? this.checkIn,
    checkOut: checkOut ?? this.checkOut,
    guests: guests ?? this.guests,
    rooms: rooms ?? this.rooms,
  );
}

/// Priced booking summary. Pure arithmetic — unit-testable, and the same
/// numbers the summary card and island confirmation display.
@immutable
class SukoonBookingSummary {
  const SukoonBookingSummary({
    required this.selection,
    this.flight,
    this.hotel,
    required this.flightTotal,
    required this.hotelTotal,
    required this.taxesAndFees,
    this.currency = 'ج.م',
    this.confirmationCode = 'SKN-2601',
  });

  /// Computes totals: flight × guests, hotel × nights × rooms, plus
  /// [taxRate] (default 12٪) on the subtotal.
  factory SukoonBookingSummary.compute({
    required SukoonTravelSelection selection,
    SukoonFlightOffer? flight,
    SukoonHotelOffer? hotel,
    double taxRate = 0.12,
    String confirmationCode = 'SKN-2601',
  }) {
    final double flightTotal = (flight?.price ?? 0) * selection.guests;
    final double hotelTotal =
        (hotel?.pricePerNight ?? selection.destination.pricePerNight) *
        selection.nights *
        selection.rooms;
    final double taxes = (flightTotal + hotelTotal) * taxRate;
    return SukoonBookingSummary(
      selection: selection,
      flight: flight,
      hotel: hotel,
      flightTotal: flightTotal,
      hotelTotal: hotelTotal,
      taxesAndFees: taxes,
      currency: hotel?.currency ?? flight?.currency ?? 'ج.م',
      confirmationCode: confirmationCode,
    );
  }

  final SukoonTravelSelection selection;
  final SukoonFlightOffer? flight;
  final SukoonHotelOffer? hotel;
  final double flightTotal;
  final double hotelTotal;
  final double taxesAndFees;
  final String currency;

  /// Shown on the island once booked. Supply your real reference.
  final String confirmationCode;

  double get subtotal => flightTotal + hotelTotal;
  double get grandTotal => subtotal + taxesAndFees;

  /// Island content for the confirmed state — feed it to a
  /// [SukoonIslandV5Controller] or render [SukoonTravelIslandConfirmation].
  SukoonIslandV5Data toIslandData() => SukoonIslandV5Data(
    kind: SukoonIslandV5Kind.generic,
    title: 'تم تأكيد الحجز',
    subtitle:
        '${selection.destination.name} • ${selection.nights} ليالٍ • '
        '${selection.guestsLabel}',
    icon: Icons.check_rounded,
    valueText: confirmationCode,
    accent: SukoonGlassColors.goldSoft,
  );
}

// ---------------------------------------------------------------------------
// Food models
// ---------------------------------------------------------------------------

/// One restaurant in the food kit.
@immutable
class SukoonRestaurant {
  const SukoonRestaurant({
    required this.id,
    required this.name,
    this.cuisine = '',
    this.rating = 4.8,
    this.deliveryMinutes = 30,
    this.deliveryFee = 25,
    this.minOrder = 0,
    this.currency = 'ج.م',
    this.accent = SukoonGlassColors.sage,
    this.icon = Icons.restaurant_outlined,
    this.tags = const <String>[],
    this.openNow = true,
  });

  final String id;
  final String name;
  final String cuisine;
  final double rating;
  final int deliveryMinutes;
  final double deliveryFee;
  final double minOrder;
  final String currency;
  final Color accent;
  final IconData icon;
  final List<String> tags;
  final bool openNow;

  static const List<SukoonRestaurant> demo = <SukoonRestaurant>[
    SukoonRestaurant(
      id: 'r1',
      name: 'مطبخ الزيتون',
      cuisine: 'مصري هادئ',
      rating: 4.9,
      deliveryMinutes: 25,
      deliveryFee: 20,
      minOrder: 120,
      accent: SukoonGlassColors.olive,
      icon: Icons.soup_kitchen_outlined,
      tags: <String>['الأكثر طلبًا', 'حلال'],
    ),
    SukoonRestaurant(
      id: 'r2',
      name: 'فرن البتلة',
      cuisine: 'بيتزا ومخبوزات',
      rating: 4.8,
      deliveryMinutes: 35,
      deliveryFee: 30,
      accent: _clay,
      icon: Icons.local_pizza_outlined,
      tags: <String>['فرن حجري'],
    ),
    SukoonRestaurant(
      id: 'r3',
      name: 'بحر وسكون',
      cuisine: 'مأكولات بحرية',
      rating: 4.7,
      deliveryMinutes: 40,
      deliveryFee: 35,
      minOrder: 200,
      accent: _slate,
      icon: Icons.set_meal_outlined,
      tags: <String>['طازج يوميًا'],
    ),
    SukoonRestaurant(
      id: 'r4',
      name: 'حلوى الذهب',
      cuisine: 'حلويات وقهوة',
      rating: 4.9,
      deliveryMinutes: 20,
      deliveryFee: 15,
      accent: _sand,
      icon: Icons.cake_outlined,
      tags: <String>['قهوة مختصة'],
    ),
  ];

  @override
  bool operator ==(Object other) => other is SukoonRestaurant && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// One dish on a menu.
@immutable
class SukoonMenuItem {
  const SukoonMenuItem({
    required this.id,
    required this.name,
    this.description = '',
    required this.price,
    this.currency = 'ج.م',
    this.accent = SukoonGlassColors.sage,
    this.icon = Icons.dinner_dining_outlined,
    this.popular = false,
    this.spicy = false,
  });

  final String id;
  final String name;
  final String description;
  final double price;
  final String currency;
  final Color accent;
  final IconData icon;
  final bool popular;
  final bool spicy;

  static const List<SukoonMenuItem> demo = <SukoonMenuItem>[
    SukoonMenuItem(
      id: 'm1',
      name: 'ملوخية بالفراخ',
      description: 'ثوم محمّص وأرز بالشعيرية',
      price: 185,
      accent: SukoonGlassColors.olive,
      icon: Icons.soup_kitchen_outlined,
      popular: true,
    ),
    SukoonMenuItem(
      id: 'm2',
      name: 'طاجن بامية باللحمة',
      description: 'يُطهى ببطء في الفخّار',
      price: 240,
      accent: _clay,
      icon: Icons.dinner_dining_outlined,
    ),
    SukoonMenuItem(
      id: 'm3',
      name: 'سلطة بلدي بالجبنة القريش',
      description: 'طماطم وخيار ونعناع طازج',
      price: 85,
      accent: SukoonGlassColors.sage,
      icon: Icons.eco_outlined,
    ),
    SukoonMenuItem(
      id: 'm4',
      name: 'أم علي بالمكسرات',
      description: 'تُقدَّم دافئة مع القشطة',
      price: 95,
      accent: _sand,
      icon: Icons.cake_outlined,
      popular: true,
    ),
  ];

  @override
  bool operator ==(Object other) => other is SukoonMenuItem && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// One cart line: an item and how many of it.
@immutable
class SukoonCartLine {
  const SukoonCartLine({required this.item, this.quantity = 1});

  final SukoonMenuItem item;
  final int quantity;

  double get lineTotal => item.price * quantity;

  SukoonCartLine copyWith({int? quantity}) =>
      SukoonCartLine(item: item, quantity: quantity ?? this.quantity);
}

/// Immutable cart with pure add/remove helpers — the kit keeps one of
/// these in state and every mutation returns a new cart.
@immutable
class SukoonCart {
  const SukoonCart({this.lines = const <SukoonCartLine>[]});

  final List<SukoonCartLine> lines;

  bool get isEmpty => lines.isEmpty;
  int get itemCount =>
      lines.fold<int>(0, (int sum, SukoonCartLine l) => sum + l.quantity);
  double get subtotal => lines.fold<double>(
    0,
    (double sum, SukoonCartLine l) => sum + l.lineTotal,
  );

  double total({double deliveryFee = 0}) =>
      isEmpty ? 0 : subtotal + deliveryFee;

  int quantityOf(String itemId) {
    for (final SukoonCartLine line in lines) {
      if (line.item.id == itemId) return line.quantity;
    }
    return 0;
  }

  /// Returns a cart with [quantity] of [item] (0 removes the line).
  SukoonCart withQuantity(SukoonMenuItem item, int quantity) {
    final List<SukoonCartLine> next = <SukoonCartLine>[];
    bool seen = false;
    for (final SukoonCartLine line in lines) {
      if (line.item.id == item.id) {
        seen = true;
        if (quantity > 0) next.add(line.copyWith(quantity: quantity));
      } else {
        next.add(line);
      }
    }
    if (!seen && quantity > 0) {
      next.add(SukoonCartLine(item: item, quantity: quantity));
    }
    return SukoonCart(lines: List<SukoonCartLine>.unmodifiable(next));
  }

  SukoonCart add(SukoonMenuItem item) =>
      withQuantity(item, quantityOf(item.id) + 1);

  SukoonCart removeOne(SukoonMenuItem item) =>
      withQuantity(item, math.max(0, quantityOf(item.id) - 1));

  SukoonCart get cleared => const SukoonCart();
}

/// Order lifecycle stages, in order.
enum SukoonOrderStage {
  confirmed('تم تأكيد الطلب', Icons.receipt_long_outlined),
  preparing('يُحضَّر الآن', Icons.soup_kitchen_outlined),
  onTheWay('في الطريق إليك', Icons.delivery_dining_outlined),
  delivered('تم التوصيل', Icons.check_circle_outline_rounded);

  const SukoonOrderStage(this.labelAr, this.icon);

  final String labelAr;
  final IconData icon;

  /// 0–1 progress through the lifecycle.
  double get progress => index / (SukoonOrderStage.values.length - 1);

  SukoonOrderStage get next =>
      SukoonOrderStage.values[math.min(
        index + 1,
        SukoonOrderStage.values.length - 1,
      )];

  bool get isDelivered => this == SukoonOrderStage.delivered;
}

/// Live order-tracking state (simulated unless you feed real updates).
@immutable
class SukoonOrderTracking {
  const SukoonOrderTracking({
    this.stage = SukoonOrderStage.preparing,
    this.etaMinutes = 18,
    this.courierName = 'كريم',
    this.courierVehicle = 'دراجة نارية',
    this.orderCode = 'SKN-1042',
    this.progressOverride,
  });

  final SukoonOrderStage stage;
  final int etaMinutes;
  final String courierName;
  final String courierVehicle;
  final String orderCode;

  /// Fine-grained 0–1 progress when your backend knows better than the
  /// stage fraction.
  final double? progressOverride;

  double get progress => (progressOverride ?? stage.progress).clamp(0.0, 1.0);

  String get etaLabel =>
      stage.isDelivered ? 'وصل بالسلامة' : 'يصل خلال $etaMinutes دقيقة';

  SukoonOrderTracking copyWith({
    SukoonOrderStage? stage,
    int? etaMinutes,
    String? courierName,
    String? courierVehicle,
    String? orderCode,
    double? progressOverride,
  }) => SukoonOrderTracking(
    stage: stage ?? this.stage,
    etaMinutes: etaMinutes ?? this.etaMinutes,
    courierName: courierName ?? this.courierName,
    courierVehicle: courierVehicle ?? this.courierVehicle,
    orderCode: orderCode ?? this.orderCode,
    progressOverride: progressOverride ?? this.progressOverride,
  );

  /// Advances one stage and shrinks the ETA (demo simulation helper).
  SukoonOrderTracking advance() {
    final SukoonOrderStage nextStage = stage.next;
    return copyWith(
      stage: nextStage,
      etaMinutes: nextStage.isDelivered ? 0 : math.max(3, etaMinutes - 7),
    );
  }

  /// Island live-tracking content: progress bar, ETA and courier.
  SukoonIslandV5Data toIslandData() => SukoonIslandV5Data(
    kind: SukoonIslandV5Kind.share,
    title: stage.labelAr,
    subtitle: stage.isDelivered
        ? 'طلب $orderCode'
        : '$courierName • $courierVehicle',
    icon: stage.icon,
    progress: progress,
    valueText: stage.isDelivered ? 'تم' : '$etaMinutes د',
    accent: SukoonGlassColors.goldSoft,
  );
}

// ---------------------------------------------------------------------------
// Camera models (chrome only — no camera is opened by this library)
// ---------------------------------------------------------------------------

/// Camera modes shown in the mode bar.
enum SukoonGlassCameraMode {
  night('ليلي', Icons.nightlight_outlined),
  portrait('بورتريه', Icons.person_outline_rounded),
  photo('صورة', Icons.photo_camera_outlined),
  video('فيديو', Icons.videocam_outlined),
  panorama('بانوراما', Icons.panorama_outlined);

  const SukoonGlassCameraMode(this.labelAr, this.icon);

  final String labelAr;
  final IconData icon;

  bool get isVideo => this == SukoonGlassCameraMode.video;
}

/// Flash behaviour cycled by the flash toggle.
enum SukoonFlashMode {
  off('إيقاف', Icons.flash_off_outlined),
  auto('تلقائي', Icons.flash_auto_outlined),
  on('تشغيل', Icons.flash_on_outlined);

  const SukoonFlashMode(this.labelAr, this.icon);

  final String labelAr;
  final IconData icon;

  SukoonFlashMode get next =>
      SukoonFlashMode.values[(index + 1) % SukoonFlashMode.values.length];
}

/// Immutable camera-chrome settings handed to your camera plugin via
/// callbacks. [zoom] is a factor (0.5–5).
@immutable
class SukoonCameraSettings {
  const SukoonCameraSettings({
    this.mode = SukoonGlassCameraMode.photo,
    this.zoom = 1,
    this.flash = SukoonFlashMode.auto,
    this.timerSeconds = 0,
    this.grid = false,
    this.frontCamera = false,
  });

  final SukoonGlassCameraMode mode;
  final double zoom;
  final SukoonFlashMode flash;

  /// Self-timer delay: 0, 3 or 10 seconds.
  final int timerSeconds;
  final bool grid;
  final bool frontCamera;

  String get zoomLabel =>
      '${zoom == zoom.roundToDouble() ? zoom.round() : zoom.toStringAsFixed(1)}×';

  int get nextTimerSeconds => switch (timerSeconds) {
    0 => 3,
    3 => 10,
    _ => 0,
  };

  SukoonCameraSettings copyWith({
    SukoonGlassCameraMode? mode,
    double? zoom,
    SukoonFlashMode? flash,
    int? timerSeconds,
    bool? grid,
    bool? frontCamera,
  }) => SukoonCameraSettings(
    mode: mode ?? this.mode,
    zoom: (zoom ?? this.zoom).clamp(0.5, 5.0),
    flash: flash ?? this.flash,
    timerSeconds: timerSeconds ?? this.timerSeconds,
    grid: grid ?? this.grid,
    frontCamera: frontCamera ?? this.frontCamera,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonCameraSettings &&
      other.mode == mode &&
      other.zoom == zoom &&
      other.flash == flash &&
      other.timerSeconds == timerSeconds &&
      other.grid == grid &&
      other.frontCamera == frontCamera;

  @override
  int get hashCode =>
      Object.hash(mode, zoom, flash, timerSeconds, grid, frontCamera);
}

// ---------------------------------------------------------------------------
// Maps models (procedural canvas — no real tiles)
// ---------------------------------------------------------------------------

/// One place pin / place card. [position] is normalised (0–1) over the
/// procedural canvas so pins land calmly without a real projection.
@immutable
class SukoonPlace {
  const SukoonPlace({
    required this.id,
    required this.name,
    this.category = '',
    this.distanceText = '',
    this.rating = 4.8,
    this.address = '',
    this.accent = SukoonGlassColors.sage,
    this.icon = Icons.place_outlined,
    this.openNow = true,
    this.position = const Offset(0.5, 0.42),
  });

  final String id;
  final String name;
  final String category;
  final String distanceText;
  final double rating;
  final String address;
  final Color accent;
  final IconData icon;
  final bool openNow;

  /// Normalised canvas position, x/y in 0–1.
  final Offset position;

  static const List<SukoonPlace> demo = <SukoonPlace>[
    SukoonPlace(
      id: 'p1',
      name: 'مقهى البتلة',
      category: 'قهوة مختصة',
      distanceText: '٤٥٠ م',
      rating: 4.9,
      address: 'شارع الزيتون ١٢',
      accent: _sand,
      icon: Icons.local_cafe_outlined,
      position: Offset(0.62, 0.34),
    ),
    SukoonPlace(
      id: 'p2',
      name: 'حديقة السكون',
      category: 'حديقة عامة',
      distanceText: '٨٠٠ م',
      rating: 4.8,
      address: 'ميدان النخيل',
      accent: SukoonGlassColors.sage,
      icon: Icons.park_outlined,
      position: Offset(0.30, 0.26),
    ),
    SukoonPlace(
      id: 'p3',
      name: 'مكتبة الزجاج',
      category: 'مكتبة ومساحة عمل',
      distanceText: '١٫٢ كم',
      rating: 4.9,
      address: 'شارع البحر ٤',
      accent: _slate,
      icon: Icons.menu_book_outlined,
      position: Offset(0.74, 0.58),
    ),
    SukoonPlace(
      id: 'p4',
      name: 'سوق الحرف',
      category: 'حرف يدوية',
      distanceText: '١٫٦ كم',
      rating: 4.7,
      address: 'الحي القديم',
      accent: _clay,
      icon: Icons.storefront_outlined,
      openNow: false,
      position: Offset(0.22, 0.62),
    ),
  ];

  @override
  bool operator ==(Object other) => other is SukoonPlace && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// One turn instruction in a route.
@immutable
class SukoonRouteStep {
  const SukoonRouteStep({
    required this.instruction,
    this.distanceText = '',
    this.icon = Icons.straight_rounded,
  });

  final String instruction;
  final String distanceText;
  final IconData icon;

  /// Island navigation content for this step.
  SukoonIslandV5Data toIslandData() => SukoonIslandRecipes.navigation(
    instruction: instruction,
    distance: distanceText,
    turnIcon: icon,
  );
}

/// Route totals plus turn steps (simulated unless you feed a provider).
@immutable
class SukoonRouteSummary {
  const SukoonRouteSummary({
    this.distanceText = '١٫٢ كم',
    this.durationText = '٦ دقائق',
    this.etaText = 'الوصول ٠٩:٤٢',
    this.modeLabel = 'بالسيارة',
    this.steps = demoSteps,
  });

  final String distanceText;
  final String durationText;
  final String etaText;
  final String modeLabel;
  final List<SukoonRouteStep> steps;

  static const List<SukoonRouteStep> demoSteps = <SukoonRouteStep>[
    SukoonRouteStep(
      instruction: 'تابع في شارع الزيتون',
      distanceText: '٢٥٠ م',
      icon: Icons.straight_rounded,
    ),
    SukoonRouteStep(
      instruction: 'انعطف يمينًا عند النخلة',
      distanceText: '١٨٠ م',
      icon: Icons.turn_right_rounded,
    ),
    SukoonRouteStep(
      instruction: 'انعطف يسارًا نحو الميدان',
      distanceText: '٤٠٠ م',
      icon: Icons.turn_left_rounded,
    ),
    SukoonRouteStep(
      instruction: 'وصلت إلى وجهتك',
      distanceText: '٠ م',
      icon: Icons.flag_outlined,
    ),
  ];

  SukoonRouteStep stepAt(int index) => steps[index.clamp(0, steps.length - 1)];
}

// ---------------------------------------------------------------------------
// Shared kit chrome
// ---------------------------------------------------------------------------

/// Scaffold-less scrolling shell: backdrop, island-safe column, header.
class _KitShell extends StatelessWidget {
  const _KitShell({
    required this.preset,
    required this.islandTopPadding,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.headerAction,
    required this.children,
  });

  final SukoonGlassPreset preset;
  final double islandTopPadding;
  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget? headerAction;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final bool dark = _isDark(preset);
    final ThemeData theme = Theme.of(context)
        .copyWith(brightness: dark ? Brightness.dark : Brightness.light);
    return SukoonBackdrop(
      preset: preset,
      child: Theme(
        data: theme,
        child: SukoonBlurGuard(
          child: ListView(
            padding: EdgeInsets.fromLTRB(20, islandTopPadding, 20, 36),
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            const SukoonGlassSeed(size: 7),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                eyebrow,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _eyebrowStyle(dark),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(title, style: _titleStyle(dark)),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: _mutedStyle(dark, size: 13.5),
                        ),
                      ],
                    ),
                  ),
                  if (headerAction != null) ...<Widget>[
                    const SizedBox(width: 12),
                    headerAction!,
                  ],
                ],
              ),
              const SizedBox(height: 22),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// Round frosted icon button (header / map / camera actions).
class _CircleBtn extends StatelessWidget {
  const _CircleBtn({
    required this.icon,
    required this.dark,
    this.tokens,
    this.onTap,
    this.size = 46,
    this.filled = false,
    this.semanticLabel,
    this.badgeText,
  });

  final IconData icon;
  final bool dark;
  final SukoonGlassTokens? tokens;
  final VoidCallback? onTap;
  final double size;
  final bool filled;
  final String? semanticLabel;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    final Color fg = filled ? Colors.white : sukoonGlassInk(dark);
    final Widget face = filled
        ? Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: SukoonGlassColors.sage,
              borderRadius: sukoonGlassPetalRadius(
                size * 0.42,
                Directionality.of(context),
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: const Color(0xFF1E241E).withValues(alpha: 0.18),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(icon, size: size * 0.46, color: fg),
          )
        : SukoonGlassSurface(
            tokens: tokens,
            radius: size * 0.42,
            petal: true,
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(icon, size: size * 0.46, color: fg),
            ),
          );
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            face,
            if (badgeText != null)
              PositionedDirectional(
                top: -5,
                end: -5,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 20),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: SukoonGlassColors.gold,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: Colors.white, width: 1.4),
                  ),
                  child: Text(
                    badgeText!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Section heading with an optional quiet trailing label.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.dark, this.trailing});

  final String title;
  final bool dark;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _sectionStyle(dark),
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _mutedStyle(dark),
            ),
        ],
      ),
    );
  }
}

/// Procedural calm artwork tile: matte accent wash, soft petal hills,
/// one gold seed sun and a centred glyph. Stands in for photos so kits
/// look finished with zero assets; swap in your images via your own
/// cards if you prefer.
class _Artwork extends StatelessWidget {
  const _Artwork({
    required this.accent,
    required this.icon,
    this.height = 120,
    this.iconSize = 40,
  });

  final Color accent;
  final IconData icon;
  final double height;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: sukoonGlassPetalRadius(20, Directionality.of(context)),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _ArtworkPainter(accent),
          child: Center(
            child: Icon(
              icon,
              size: iconSize,
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArtworkPainter extends CustomPainter {
  const _ArtworkPainter(this.accent);

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[
            Color.lerp(accent, Colors.white, 0.28)!,
            accent,
            Color.lerp(accent, SukoonGlassColors.ink, 0.22)!,
          ],
        ).createShader(rect),
    );
    // Gold seed sun, matte.
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.26),
      math.min(size.width, size.height) * 0.11,
      Paint()..color = SukoonGlassColors.goldSoft.withValues(alpha: 0.9),
    );
    // Two quiet petal hills.
    for (final (double base, double alpha) in <(double, double)>[
      (0.78, 0.20),
      (0.92, 0.30),
    ]) {
      final Path hill = Path()
        ..moveTo(0, size.height)
        ..quadraticBezierTo(
          size.width * 0.30,
          size.height * (base - 0.24),
          size.width * 0.58,
          size.height * base,
        )
        ..quadraticBezierTo(
          size.width * 0.82,
          size.height * (base + 0.10),
          size.width,
          size.height * (base - 0.06),
        )
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(
        hill,
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_ArtworkPainter old) => old.accent != accent;
}

/// Small frosted/tonal pill (tags, perks, meta).
class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.dark,
    this.icon,
    this.tonal = false,
  });

  final String label;
  final bool dark;
  final IconData? icon;
  final bool tonal;

  @override
  Widget build(BuildContext context) {
    final Color fg = tonal
        ? (dark ? SukoonGlassColors.goldSoft : SukoonGlassColors.olive)
        : sukoonGlassMutedInk(dark);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: (tonal ? SukoonGlassColors.gold : sukoonGlassInk(dark))
            .withValues(alpha: tonal ? 0.16 : 0.07),
        borderRadius: sukoonGlassPetalRadius(12, Directionality.of(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                height: 1.3,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Star + rating text.
class _Rating extends StatelessWidget {
  const _Rating({required this.rating, required this.dark, this.suffix});

  final double rating;
  final bool dark;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const Icon(Icons.star_rounded, size: 15, color: SukoonGlassColors.gold),
        const SizedBox(width: 3),
        Text(
          rating.toStringAsFixed(1),
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            height: 1.3,
            color: sukoonGlassInk(dark),
          ),
        ),
        if (suffix != null) ...<Widget>[
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              suffix!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _mutedStyle(dark, size: 12),
            ),
          ),
        ],
      ],
    );
  }
}

/// Label/value row for summaries and sheets.
class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    required this.dark,
    this.strong = false,
  });

  final String label;
  final String value;
  final bool dark;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: strong
                  ? _bodyStyle(dark, size: 15.5, weight: FontWeight.w800)
                  : _mutedStyle(dark, size: 13.5),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            maxLines: 1,
            style: _bodyStyle(
              dark,
              size: strong ? 17 : 14,
              weight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

/// Hosts a [SukoonIslandV5] whose content follows [data] across rebuilds
/// (the island widget itself only reads its initial data).
class _IslandState extends StatefulWidget {
  const _IslandState({required this.data, this.onTap});

  final SukoonIslandV5Data data;
  final VoidCallback? onTap;

  @override
  State<_IslandState> createState() => _IslandStateState();
}

class _IslandStateState extends State<_IslandState> {
  late final SukoonIslandV5Controller _controller = SukoonIslandV5Controller(
    data: widget.data,
    expanded: true,
  );

  @override
  void didUpdateWidget(_IslandState old) {
    super.didUpdateWidget(old);
    _controller.update(widget.data);
    if (!_controller.expanded) _controller.expand();
    if (!_controller.isVisible) _controller.restore();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SukoonIslandV5(
        controller: _controller,
        onTap: widget.onTap,
        swipeDismiss: false,
      ),
    );
  }
}

/// Honest simulated-data caption used at the foot of demo kits.
class _DemoCaption extends StatelessWidget {
  const _DemoCaption({required this.dark, required this.text});

  final bool dark;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const SukoonGlassSeed(size: 6),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              maxLines: 2,
              textAlign: TextAlign.center,
              style: _mutedStyle(dark, size: 12),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Travel widgets
// ---------------------------------------------------------------------------

/// Glass destination card with procedural artwork, rating and from-price.
/// Selected cards carry the gold seed and a sage edge.
class SukoonTravelDestinationCard extends StatelessWidget {
  const SukoonTravelDestinationCard({
    super.key,
    required this.destination,
    this.selected = false,
    this.onTap,
    this.width = 232,
    this.tokens,
  });

  final SukoonTravelDestination destination;
  final bool selected;
  final VoidCallback? onTap;
  final double width;
  final SukoonGlassTokens? tokens;

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final SukoonTravelDestination d = destination;
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: '${d.name}، ${d.country}',
      child: SizedBox(
        width: width,
        child: SukoonGlassSurface(
          tokens: tokens,
          radius: 28,
          petal: true,
          seedDot: selected,
          onTap: onTap,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _Artwork(accent: d.accent, icon: d.icon, height: 104),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      d.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _bodyStyle(
                        dark,
                        size: 18,
                        weight: FontWeight.w800,
                      ),
                    ),
                  ),
                  _Rating(rating: d.rating, dark: dark),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                d.tagline.isEmpty ? d.country : '${d.country} • ${d.tagline}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: _mutedStyle(dark),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  if (selected) ...<Widget>[
                    const SukoonGlassSeed(size: 7),
                    const SizedBox(width: 7),
                  ],
                  Expanded(
                    child: Text(
                      'من ${sukoonGlassMoney(d.pricePerNight, currency: d.currency)} / الليلة',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _bodyStyle(
                        dark,
                        size: 13.5,
                        weight: FontWeight.w800,
                      ),
                    ),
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

/// Glass flight result card: route arc, times, stops and price.
class SukoonFlightOfferCard extends StatelessWidget {
  const SukoonFlightOfferCard({
    super.key,
    required this.offer,
    this.selected = false,
    this.onTap,
    this.tokens,
  });

  final SukoonFlightOffer offer;
  final bool selected;
  final VoidCallback? onTap;
  final SukoonGlassTokens? tokens;

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final SukoonFlightOffer o = offer;
    Widget endpoint(String time, String code, CrossAxisAlignment align) {
      return Column(
        crossAxisAlignment: align,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            time,
            style: _bodyStyle(dark, size: 19, weight: FontWeight.w800),
          ),
          Text(code, style: _mutedStyle(dark, size: 12)),
        ],
      );
    }

    return Semantics(
      button: onTap != null,
      selected: selected,
      label: 'رحلة ${o.airline} من ${o.fromCode} إلى ${o.toCode}',
      child: SukoonGlassSurface(
        tokens: tokens,
        radius: 26,
        petal: true,
        seedDot: selected,
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.flight_takeoff_rounded,
                  size: 18,
                  color: dark
                      ? SukoonGlassColors.sageSoft
                      : SukoonGlassColors.sage,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${o.airline} • ${o.cabin}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _bodyStyle(
                      dark,
                      size: 13.5,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
                _Pill(label: o.stopsLabel, dark: dark, tonal: o.stops == 0),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                endpoint(o.departText, o.fromCode, CrossAxisAlignment.start),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          o.durationText,
                          maxLines: 1,
                          style: _mutedStyle(dark, size: 11.5),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: <Widget>[
                            const SukoonGlassSeed(size: 6),
                            Expanded(
                              child: Container(
                                height: 1.6,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                color: sukoonGlassInk(dark)
                                    .withValues(alpha: 0.22),
                              ),
                            ),
                            Icon(
                              Icons.flight_rounded,
                              size: 15,
                              color: dark
                                  ? SukoonGlassColors.goldSoft
                                  : SukoonGlassColors.gold,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                endpoint(o.arriveText, o.toCode, CrossAxisAlignment.end),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'للمسافر الواحد',
                    style: _mutedStyle(dark, size: 12),
                  ),
                ),
                Text(
                  sukoonGlassMoney(o.price, currency: o.currency),
                  style: _bodyStyle(dark, size: 17, weight: FontWeight.w800),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Glass hotel result card with perks and free-cancellation note.
class SukoonHotelOfferCard extends StatelessWidget {
  const SukoonHotelOfferCard({
    super.key,
    required this.offer,
    this.selected = false,
    this.onTap,
    this.tokens,
  });

  final SukoonHotelOffer offer;
  final bool selected;
  final VoidCallback? onTap;
  final SukoonGlassTokens? tokens;

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final SukoonHotelOffer o = offer;
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: 'فندق ${o.name}',
      child: SukoonGlassSurface(
        tokens: tokens,
        radius: 26,
        petal: true,
        seedDot: selected,
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: 92,
              child: _Artwork(
                accent: o.accent,
                icon: o.icon,
                height: 92,
                iconSize: 32,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          o.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _bodyStyle(
                            dark,
                            size: 16.5,
                            weight: FontWeight.w800,
                          ),
                        ),
                      ),
                      _Rating(
                        rating: o.rating,
                        dark: dark,
                        suffix: o.reviews > 0 ? '(${o.reviews})' : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    o.reviews > 0 ? '${o.area} • ${o.reviews} تقييم' : o.area,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _mutedStyle(dark),
                  ),
                  if (o.perks.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 9),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        for (final String perk in o.perks.take(3))
                          _Pill(label: perk, dark: dark),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          o.freeCancellation
                              ? 'إلغاء مجاني'
                              : 'غير قابل للإلغاء',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                            color: o.freeCancellation
                                ? (dark
                                      ? SukoonGlassColors.sageSoft
                                      : SukoonGlassColors.sage)
                                : sukoonGlassMutedInk(dark),
                          ),
                        ),
                      ),
                      Flexible(
                        child: Text(
                          '${sukoonGlassMoney(o.pricePerNight, currency: o.currency)} / ليلة',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: _bodyStyle(
                            dark,
                            size: 14.5,
                            weight: FontWeight.w800,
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
      ),
    );
  }
}

/// Date + guests picker sheet content. Use [SukoonTravelDateGuestSheet.show]
/// to present it, or embed it directly. Check-in is chosen from the next
/// seven days, length from a nights stepper.
class SukoonTravelDateGuestSheet extends StatefulWidget {
  const SukoonTravelDateGuestSheet({
    super.key,
    required this.selection,
    this.onChanged,
    this.onConfirm,
  });

  final SukoonTravelSelection selection;

  /// Fires on every adjustment (live preview).
  final ValueChanged<SukoonTravelSelection>? onChanged;

  /// Fires when «تأكيد التواريخ» is tapped, with the final selection.
  final ValueChanged<SukoonTravelSelection>? onConfirm;

  /// Presents the sheet over a calm scrim; resolves with the confirmed
  /// selection, or null when dismissed.
  static Future<SukoonTravelSelection?> show(
    BuildContext context, {
    required SukoonTravelSelection selection,
    SukoonGlassTokens? tokens,
  }) {
    return SukoonGlassSheet.show<SukoonTravelSelection>(
      context,
      title: 'التواريخ والضيوف',
      tokens: tokens,
      child: Builder(
        builder: (BuildContext sheetContext) => SukoonTravelDateGuestSheet(
          selection: selection,
          onConfirm: (SukoonTravelSelection s) =>
              Navigator.of(sheetContext).pop(s),
        ),
      ),
    );
  }

  @override
  State<SukoonTravelDateGuestSheet> createState() =>
      _SukoonTravelDateGuestSheetState();
}

class _SukoonTravelDateGuestSheetState
    extends State<SukoonTravelDateGuestSheet> {
  late SukoonTravelSelection _selection = widget.selection;
  late final DateTime _baseDay = DateTime(
    widget.selection.checkIn.year,
    widget.selection.checkIn.month,
    widget.selection.checkIn.day,
  );

  void _update(SukoonTravelSelection next) {
    setState(() => _selection = next);
    widget.onChanged?.call(next);
  }

  void _setCheckIn(DateTime day) {
    final int nights = _selection.nights;
    _update(
      _selection.copyWith(
        checkIn: day,
        checkOut: day.add(Duration(days: nights)),
      ),
    );
  }

  void _setNights(int nights) {
    _update(
      _selection.copyWith(
        checkOut: _selection.checkIn.add(Duration(days: nights)),
      ),
    );
  }

  Widget _stepperRow({
    required String label,
    required String hint,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
    required bool dark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _bodyStyle(dark, size: 15, weight: FontWeight.w700),
                ),
                Text(
                  hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _mutedStyle(dark, size: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SukoonGlassStepper(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final DateTime today = DateTime.now();
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.72,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'يوم الوصول',
              style: _bodyStyle(dark, weight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 7,
                separatorBuilder: (BuildContext context, int i) =>
                    const SizedBox(width: 8),
                itemBuilder: (BuildContext context, int i) {
                  final DateTime day = _baseDay.add(Duration(days: i));
                  final bool selected =
                      day.year == _selection.checkIn.year &&
                      day.month == _selection.checkIn.month &&
                      day.day == _selection.checkIn.day;
                  return SukoonGlassDateChip.fromDate(
                    day,
                    selected: selected,
                    isToday:
                        day.year == today.year &&
                        day.month == today.month &&
                        day.day == today.day,
                    onTap: () => _setCheckIn(day),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            _stepperRow(
              label: 'عدد الليالي',
              hint: 'المغادرة ${sukoonGlassDateLabel(_selection.checkOut)}',
              value: _selection.nights,
              min: 1,
              max: 30,
              onChanged: _setNights,
              dark: dark,
            ),
            _stepperRow(
              label: 'الضيوف',
              hint: _selection.guestsLabel,
              value: _selection.guests,
              min: 1,
              max: 10,
              onChanged: (int v) => _update(_selection.copyWith(guests: v)),
              dark: dark,
            ),
            _stepperRow(
              label: 'الغرف',
              hint: _selection.rooms == 1
                  ? 'غرفة واحدة'
                  : '${_selection.rooms} غرف',
              value: _selection.rooms,
              min: 1,
              max: 5,
              onChanged: (int v) => _update(_selection.copyWith(rooms: v)),
              dark: dark,
            ),
            const SizedBox(height: 14),
            SukoonGlassButton(
              label: 'تأكيد التواريخ',
              primary: true,
              onPressed: () => widget.onConfirm?.call(_selection),
            ),
          ],
        ),
      ),
    );
  }
}

/// Booking summary glass card: line items, taxes and the confirm action.
/// When [confirmed] the action becomes a calm confirmed state.
class SukoonBookingSummaryCard extends StatelessWidget {
  const SukoonBookingSummaryCard({
    super.key,
    required this.summary,
    this.confirmed = false,
    this.onConfirm,
    this.tokens,
  });

  final SukoonBookingSummary summary;
  final bool confirmed;
  final VoidCallback? onConfirm;
  final SukoonGlassTokens? tokens;

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final SukoonBookingSummary s = summary;
    final SukoonTravelSelection sel = s.selection;
    return SukoonGlassSurface(
      tokens: tokens,
      radius: 28,
      petal: true,
      seedDot: true,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'ملخص الحجز',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _sectionStyle(dark),
                ),
              ),
              _Pill(
                label: '${sel.nights} ليالٍ • ${sel.guestsLabel}',
                dark: dark,
                tonal: true,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${sel.destination.name}، ${sel.destination.country} • '
            '${sel.dateRangeLabel}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _mutedStyle(dark, size: 13),
          ),
          const SizedBox(height: 12),
          if (s.flight != null)
            _SummaryRow(
              label: 'الطيران × ${sel.guests}',
              value: sukoonGlassMoney(s.flightTotal, currency: s.currency),
              dark: dark,
            ),
          _SummaryRow(
            label:
                '${s.hotel?.name ?? 'الإقامة'} × ${sel.nights} ليالٍ'
                '${sel.rooms > 1 ? ' × ${sel.rooms} غرف' : ''}',
            value: sukoonGlassMoney(s.hotelTotal, currency: s.currency),
            dark: dark,
          ),
          _SummaryRow(
            label: 'ضرائب ورسوم',
            value: sukoonGlassMoney(s.taxesAndFees, currency: s.currency),
            dark: dark,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Container(
              height: 1,
              color: sukoonGlassInk(dark).withValues(alpha: 0.12),
            ),
          ),
          _SummaryRow(
            label: 'الإجمالي',
            value: sukoonGlassMoney(s.grandTotal, currency: s.currency),
            dark: dark,
            strong: true,
          ),
          const SizedBox(height: 14),
          SukoonGlassButton(
            label: confirmed ? 'تم تأكيد الحجز' : 'تأكيد الحجز',
            icon: confirmed ? Icons.check_rounded : null,
            primary: true,
            onPressed: confirmed ? null : onConfirm,
          ),
        ],
      ),
    );
  }
}

/// The island confirmation state for a booked trip. Renders the real
/// black [SukoonIslandV5] with [SukoonBookingSummary.toIslandData].
class SukoonTravelIslandConfirmation extends StatelessWidget {
  const SukoonTravelIslandConfirmation({
    super.key,
    required this.summary,
    this.onTap,
  });

  final SukoonBookingSummary summary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return _IslandState(data: summary.toIslandData(), onTap: onTap);
  }
}

/// Flagship travel / booking kit: destination glass cards, date/guest
/// sheet, flight + hotel results, booking summary and the island
/// confirmation state. Simulated data with callbacks — replace
/// [destinations]/[flights]/[hotels] and listen to [onBooked].
class SukoonGlassTravelKit extends StatefulWidget {
  const SukoonGlassTravelKit({
    super.key,
    this.destinations,
    this.flights,
    this.hotels,
    this.preset = SukoonGlassPreset.sageGlass,
    this.islandTopPadding = 64,
    this.islandController,
    this.onDestinationSelected,
    this.onSelectionChanged,
    this.onBooked,
  });

  /// Null → [SukoonTravelDestination.demo].
  final List<SukoonTravelDestination>? destinations;

  /// Null → [SukoonFlightOffer.demo].
  final List<SukoonFlightOffer>? flights;

  /// Null → [SukoonHotelOffer.demo].
  final List<SukoonHotelOffer>? hotels;

  final SukoonGlassPreset preset;
  final double islandTopPadding;

  /// When given, booking confirmation is also pushed to this island
  /// (your floating [SukoonIslandV5]).
  final SukoonIslandV5Controller? islandController;

  final ValueChanged<SukoonTravelDestination>? onDestinationSelected;
  final ValueChanged<SukoonTravelSelection>? onSelectionChanged;

  /// Fires once per confirmation with the priced summary.
  final ValueChanged<SukoonBookingSummary>? onBooked;

  @override
  State<SukoonGlassTravelKit> createState() => _SukoonGlassTravelKitState();
}

class _SukoonGlassTravelKitState extends State<SukoonGlassTravelKit> {
  late final List<SukoonTravelDestination> _destinations =
      widget.destinations ?? SukoonTravelDestination.demo;
  late final List<SukoonFlightOffer> _flights =
      widget.flights ?? SukoonFlightOffer.demo;
  late final List<SukoonHotelOffer> _hotels =
      widget.hotels ?? SukoonHotelOffer.demo;

  late SukoonTravelSelection _selection = SukoonTravelSelection(
    destination: _destinations.first,
  );
  SukoonFlightOffer? _flight;
  SukoonHotelOffer? _hotel;
  bool _showFlights = true;
  bool _confirmed = false;

  @override
  void initState() {
    super.initState();
    _flight = _flights.isEmpty ? null : _flights.first;
    _hotel = _hotels.isEmpty ? null : _hotels.first;
  }

  SukoonBookingSummary get _summary => SukoonBookingSummary.compute(
    selection: _selection,
    flight: _flight,
    hotel: _hotel,
  );

  void _selectDestination(SukoonTravelDestination d) {
    setState(() {
      _selection = _selection.copyWith(destination: d);
      _confirmed = false;
    });
    widget.onDestinationSelected?.call(d);
    widget.onSelectionChanged?.call(_selection);
  }

  Future<void> _openDateGuestSheet() async {
    final SukoonTravelSelection? next = await SukoonTravelDateGuestSheet.show(
      context,
      selection: _selection,
      tokens: _tok(widget.preset),
    );
    if (next == null || !mounted) return;
    setState(() {
      _selection = next;
      _confirmed = false;
    });
    widget.onSelectionChanged?.call(next);
  }

  void _book() {
    final SukoonBookingSummary summary = _summary;
    setState(() => _confirmed = true);
    widget.islandController?.show(summary.toIslandData());
    widget.onBooked?.call(summary);
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = _isDark(widget.preset);
    final SukoonGlassTokens tokens = _tok(widget.preset);
    return _KitShell(
      preset: widget.preset,
      islandTopPadding: widget.islandTopPadding,
      eyebrow: 'رحلات سكون',
      title: 'سافر بهدوء',
      subtitle: 'وجهات هادئة، حجز واضح، وجزيرة تؤكّد لك كل خطوة.',
      headerAction: _CircleBtn(
        icon: Icons.luggage_outlined,
        dark: dark,
        tokens: tokens,
        semanticLabel: 'رحلاتي',
        onTap: () {},
      ),
      children: <Widget>[
        if (_confirmed) ...<Widget>[
          SukoonTravelIslandConfirmation(summary: _summary),
          const SizedBox(height: 18),
        ],
        SukoonGlassSearchField(
          hint: 'ابحث عن وجهة هادئة…',
          tokens: tokens,
          onSubmitted: (String _) {},
        ),
        _Section(title: 'وجهات مختارة', dark: dark, trailing: 'بيانات تجريبية'),
        SizedBox(
          height: 262,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: _destinations.length,
            separatorBuilder: (BuildContext context, int i) =>
                const SizedBox(width: 14),
            itemBuilder: (BuildContext context, int i) {
              final SukoonTravelDestination d = _destinations[i];
              return SukoonTravelDestinationCard(
                destination: d,
                selected: d.id == _selection.destination.id,
                tokens: tokens,
                onTap: () => _selectDestination(d),
              );
            },
          ),
        ),
        _Section(title: 'تواريخك وضيوفك', dark: dark),
        SukoonGlassSurface(
          tokens: tokens,
          radius: 26,
          petal: true,
          onTap: _openDateGuestSheet,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Row(
            children: <Widget>[
              _CircleBtn(
                icon: Icons.calendar_month_outlined,
                dark: dark,
                tokens: tokens,
                size: 44,
                filled: true,
                semanticLabel: 'اختيار التواريخ والضيوف',
                onTap: _openDateGuestSheet,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      _selection.dateRangeLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _bodyStyle(
                        dark,
                        size: 15,
                        weight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_selection.nights} ليالٍ • ${_selection.guestsLabel}'
                      ' • ${_selection.rooms == 1 ? 'غرفة واحدة' : '${_selection.rooms} غرف'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _mutedStyle(dark),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_left_rounded,
                size: 22,
                color: sukoonGlassMutedInk(dark),
              ),
            ],
          ),
        ),
        _Section(title: 'نتائج البحث', dark: dark),
        SukoonGlassSegmented<bool>(
          segments: const <SukoonGlassSegment<bool>>[
            SukoonGlassSegment<bool>(
              value: true,
              label: 'الطيران',
              icon: Icons.flight_takeoff_rounded,
            ),
            SukoonGlassSegment<bool>(
              value: false,
              label: 'الفنادق',
              icon: Icons.hotel_outlined,
            ),
          ],
          selected: _showFlights,
          tokens: tokens,
          onChanged: (bool v) => setState(() => _showFlights = v),
        ),
        const SizedBox(height: 14),
        if (_showFlights)
          for (final SukoonFlightOffer offer in _flights) ...<Widget>[
            SukoonFlightOfferCard(
              offer: offer,
              selected: offer.id == _flight?.id,
              tokens: tokens,
              onTap: () => setState(() {
                _flight = offer;
                _confirmed = false;
              }),
            ),
            const SizedBox(height: 12),
          ]
        else
          for (final SukoonHotelOffer offer in _hotels) ...<Widget>[
            SukoonHotelOfferCard(
              offer: offer,
              selected: offer.id == _hotel?.id,
              tokens: tokens,
              onTap: () => setState(() {
                _hotel = offer;
                _confirmed = false;
              }),
            ),
            const SizedBox(height: 12),
          ],
        const SizedBox(height: 6),
        SukoonBookingSummaryCard(
          summary: _summary,
          confirmed: _confirmed,
          tokens: tokens,
          onConfirm: _book,
        ),
        _DemoCaption(
          dark: dark,
          text: 'بيانات تجريبية — اربط مزوّد الحجز عبر onBooked.',
        ),
      ],
    );
  }
}

/// One-liner travel app: `runApp(const SukoonGlassTravelApp());`
class SukoonGlassTravelApp extends StatelessWidget {
  const SukoonGlassTravelApp({
    super.key,
    this.title = 'رحلات سكون',
    this.onBooked,
  });

  final String title;
  final ValueChanged<SukoonBookingSummary>? onBooked;

  @override
  Widget build(BuildContext context) {
    return SukoonApp(
      title: title,
      home: Scaffold(body: SukoonGlassTravelKit(onBooked: onBooked)),
    );
  }
}

// ---------------------------------------------------------------------------
// Food widgets
// ---------------------------------------------------------------------------

/// Glass restaurant card: artwork, rating, delivery time/fee.
class SukoonRestaurantCard extends StatelessWidget {
  const SukoonRestaurantCard({
    super.key,
    required this.restaurant,
    this.selected = false,
    this.onTap,
    this.width = 248,
    this.tokens,
  });

  final SukoonRestaurant restaurant;
  final bool selected;
  final VoidCallback? onTap;
  final double width;
  final SukoonGlassTokens? tokens;

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final SukoonRestaurant r = restaurant;
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: 'مطعم ${r.name}',
      child: SizedBox(
        width: width,
        child: SukoonGlassSurface(
          tokens: tokens,
          radius: 28,
          petal: true,
          seedDot: selected,
          onTap: onTap,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _Artwork(accent: r.accent, icon: r.icon, height: 96),
              const SizedBox(height: 13),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      r.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _bodyStyle(
                        dark,
                        size: 17,
                        weight: FontWeight.w800,
                      ),
                    ),
                  ),
                  _Rating(rating: r.rating, dark: dark),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                r.openNow ? r.cuisine : '${r.cuisine} • مغلق الآن',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _mutedStyle(dark),
              ),
              const SizedBox(height: 11),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  _Pill(
                    label: '${r.deliveryMinutes} دقيقة',
                    icon: Icons.schedule_outlined,
                    dark: dark,
                  ),
                  _Pill(
                    label:
                        'توصيل ${sukoonGlassMoney(r.deliveryFee, currency: r.currency)}',
                    icon: Icons.delivery_dining_outlined,
                    dark: dark,
                  ),
                  if (r.tags.isNotEmpty)
                    _Pill(label: r.tags.first, dark: dark, tonal: true),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Glass menu-item card with add / quantity stepper.
class SukoonMenuItemCard extends StatelessWidget {
  const SukoonMenuItemCard({
    super.key,
    required this.item,
    this.quantity = 0,
    this.onAdd,
    this.onRemove,
    this.tokens,
  });

  final SukoonMenuItem item;
  final int quantity;
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;
  final SukoonGlassTokens? tokens;

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final SukoonMenuItem item = this.item;
    return SukoonGlassSurface(
      tokens: tokens,
      radius: 26,
      petal: true,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 78,
            child: _Artwork(
              accent: item.accent,
              icon: item.icon,
              height: 78,
              iconSize: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _bodyStyle(
                          dark,
                          size: 15.5,
                          weight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (item.popular)
                      _Pill(label: 'الأكثر طلبًا', dark: dark, tonal: true),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  item.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _mutedStyle(dark),
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        sukoonGlassMoney(item.price, currency: item.currency),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _bodyStyle(
                          dark,
                          size: 15.5,
                          weight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (quantity == 0)
                      _CircleBtn(
                        icon: Icons.add_rounded,
                        dark: dark,
                        size: 42,
                        filled: true,
                        semanticLabel: 'إضافة ${item.name}',
                        onTap: onAdd,
                      )
                    else
                      SukoonGlassStepper(
                        value: quantity,
                        min: 0,
                        max: 20,
                        tokens: tokens,
                        onChanged: (int v) {
                          if (v > quantity) {
                            onAdd?.call();
                          } else if (v < quantity) {
                            onRemove?.call();
                          }
                        },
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

/// Cart sheet content: lines with steppers, totals and checkout.
/// Present with [SukoonFoodCartSheet.show] or embed directly.
class SukoonFoodCartSheet extends StatelessWidget {
  const SukoonFoodCartSheet({
    super.key,
    required this.cart,
    this.restaurant,
    this.onQuantityChanged,
    this.onCheckout,
    this.tokens,
  });

  final SukoonCart cart;

  /// Supplies the delivery fee / minimum-order note when given.
  final SukoonRestaurant? restaurant;

  /// (item, newQuantity) — 0 removes the line.
  final void Function(SukoonMenuItem item, int quantity)? onQuantityChanged;

  /// Checkout tapped with the current cart.
  final ValueChanged<SukoonCart>? onCheckout;
  final SukoonGlassTokens? tokens;

  /// Presents the cart over a calm scrim. Quantity edits are reported
  /// through [onQuantityChanged]; the caller owns the cart, so pass a
  /// [ValueListenableBuilder]-style rebuild via [cartBuilder] when you
  /// need the sheet to refresh in place — or simply embed
  /// [SukoonFoodCartSheet] in your own sheet.
  static Future<void> show(
    BuildContext context, {
    required SukoonCart cart,
    SukoonRestaurant? restaurant,
    void Function(SukoonMenuItem item, int quantity)? onQuantityChanged,
    ValueChanged<SukoonCart>? onCheckout,
    SukoonGlassTokens? tokens,
  }) {
    return SukoonGlassSheet.show<void>(
      context,
      title: 'سلة الطلب',
      tokens: tokens,
      child: SukoonFoodCartSheet(
        cart: cart,
        restaurant: restaurant,
        onQuantityChanged: onQuantityChanged,
        onCheckout: onCheckout,
        tokens: tokens,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final double fee = restaurant?.deliveryFee ?? 0;
    final String currency = restaurant?.currency ?? 'ج.م';
    if (cart.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.shopping_basket_outlined,
              size: 40,
              color: sukoonGlassMutedInk(dark),
            ),
            const SizedBox(height: 10),
            Text(
              'سلتك فارغة بهدوء',
              style: _bodyStyle(dark, size: 16, weight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text('أضف طبقًا من القائمة وسيظهر هنا.', style: _mutedStyle(dark)),
          ],
        ),
      );
    }
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.72,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final SukoonCartLine line in cart.lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            line.item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _bodyStyle(
                              dark,
                              size: 14.5,
                              weight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            sukoonGlassMoney(
                              line.lineTotal,
                              currency: line.item.currency,
                            ),
                            style: _mutedStyle(dark, size: 12.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    SukoonGlassStepper(
                      value: line.quantity,
                      min: 0,
                      max: 20,
                      tokens: tokens,
                      onChanged: (int v) =>
                          onQuantityChanged?.call(line.item, v),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Container(
                height: 1,
                color: sukoonGlassInk(dark).withValues(alpha: 0.12),
              ),
            ),
            _SummaryRow(
              label: 'المجموع الفرعي',
              value: sukoonGlassMoney(cart.subtotal, currency: currency),
              dark: dark,
            ),
            _SummaryRow(
              label: 'التوصيل',
              value: fee == 0
                  ? 'مجاني'
                  : sukoonGlassMoney(fee, currency: currency),
              dark: dark,
            ),
            _SummaryRow(
              label: 'الإجمالي',
              value: sukoonGlassMoney(
                cart.total(deliveryFee: fee),
                currency: currency,
              ),
              dark: dark,
              strong: true,
            ),
            const SizedBox(height: 14),
            SukoonGlassButton(
              label: 'إتمام الطلب',
              primary: true,
              onPressed: onCheckout == null ? null : () => onCheckout!(cart),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vertical order-tracking timeline with the gold seed on the live stage.
class SukoonOrderTimeline extends StatelessWidget {
  const SukoonOrderTimeline({super.key, required this.tracking, this.tokens});

  final SukoonOrderTracking tracking;
  final SukoonGlassTokens? tokens;

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return SukoonGlassSurface(
      tokens: tokens,
      radius: 28,
      petal: true,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'تتبّع الطلب',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _sectionStyle(dark),
                ),
              ),
              _Pill(label: tracking.orderCode, dark: dark, tonal: true),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${tracking.etaLabel} • ${tracking.courierName} '
            '(${tracking.courierVehicle})',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _mutedStyle(dark, size: 13),
          ),
          const SizedBox(height: 16),
          SukoonGlassProgress(value: tracking.progress),
          const SizedBox(height: 18),
          for (int i = 0; i < SukoonOrderStage.values.length; i++)
            _stageRow(context, SukoonOrderStage.values[i], dark),
        ],
      ),
    );
  }

  Widget _stageRow(BuildContext context, SukoonOrderStage stage, bool dark) {
    final bool done = stage.index < tracking.stage.index;
    final bool current = stage == tracking.stage;
    final Color dotColor = done || current
        ? SukoonGlassColors.sage
        : sukoonGlassInk(dark).withValues(alpha: 0.16);
    final bool last = stage.index == SukoonOrderStage.values.length - 1;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Column(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: dotColor,
                  borderRadius: sukoonGlassPetalRadius(
                    13,
                    Directionality.of(context),
                  ),
                ),
                child: Icon(
                  done ? Icons.check_rounded : stage.icon,
                  size: 17,
                  color: done || current
                      ? Colors.white
                      : sukoonGlassMutedInk(dark),
                ),
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: done
                        ? SukoonGlassColors.sage.withValues(alpha: 0.55)
                        : sukoonGlassInk(dark).withValues(alpha: 0.12),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 6, bottom: last ? 4 : 18),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      stage.labelAr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          _bodyStyle(
                            dark,
                            size: 14.5,
                            weight: current ? FontWeight.w800 : FontWeight.w600,
                          ).copyWith(
                            color: done || current
                                ? sukoonGlassInk(dark)
                                : sukoonGlassMutedInk(dark),
                          ),
                    ),
                  ),
                  if (current) const SukoonGlassSeed(size: 7),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Island live-tracking state: stage, courier, ETA and progress bar on
/// the real black [SukoonIslandV5].
class SukoonOrderIslandLive extends StatelessWidget {
  const SukoonOrderIslandLive({super.key, required this.tracking, this.onTap});

  final SukoonOrderTracking tracking;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return _IslandState(data: tracking.toIslandData(), onTap: onTap);
  }
}

/// Flagship food-delivery kit: restaurant glass cards, menu with cart
/// steppers, cart sheet, order tracking timeline and the island
/// live-tracking state. Simulated data with callbacks.
class SukoonGlassFoodKit extends StatefulWidget {
  const SukoonGlassFoodKit({
    super.key,
    this.restaurants,
    this.menu,
    this.preset = SukoonGlassPreset.ivoryGlass,
    this.islandTopPadding = 64,
    this.islandController,
    this.onRestaurantSelected,
    this.onCartChanged,
    this.onPlaceOrder,
    this.onTrackingChanged,
  });

  /// Null → [SukoonRestaurant.demo].
  final List<SukoonRestaurant>? restaurants;

  /// Menu of the selected restaurant. Null → [SukoonMenuItem.demo].
  final List<SukoonMenuItem>? menu;

  final SukoonGlassPreset preset;
  final double islandTopPadding;

  /// When given, live tracking is also pushed to this island.
  final SukoonIslandV5Controller? islandController;

  final ValueChanged<SukoonRestaurant>? onRestaurantSelected;
  final ValueChanged<SukoonCart>? onCartChanged;

  /// Checkout confirmed with the final cart.
  final ValueChanged<SukoonCart>? onPlaceOrder;
  final ValueChanged<SukoonOrderTracking>? onTrackingChanged;

  @override
  State<SukoonGlassFoodKit> createState() => _SukoonGlassFoodKitState();
}

class _SukoonGlassFoodKitState extends State<SukoonGlassFoodKit> {
  static const List<String> _categories = <String>[
    'الكل',
    'مصري',
    'بيتزا',
    'بحري',
    'حلويات',
  ];

  late final List<SukoonRestaurant> _restaurants =
      widget.restaurants ?? SukoonRestaurant.demo;
  late final List<SukoonMenuItem> _menu = widget.menu ?? SukoonMenuItem.demo;

  late SukoonRestaurant _restaurant = _restaurants.first;
  String _category = _categories.first;
  SukoonCart _cart = const SukoonCart();
  SukoonOrderTracking _tracking = const SukoonOrderTracking();

  List<SukoonRestaurant> get _visibleRestaurants {
    if (_category == _categories.first) return _restaurants;
    final List<SukoonRestaurant> filtered = _restaurants
        .where(
          (SukoonRestaurant r) =>
              r.cuisine.contains(_category) ||
              r.tags.any((String t) => t.contains(_category)),
        )
        .toList();
    return filtered.isEmpty ? _restaurants : filtered;
  }

  void _setCart(SukoonCart cart) {
    setState(() => _cart = cart);
    widget.onCartChanged?.call(cart);
  }

  void _placeOrder(SukoonCart cart) {
    final SukoonOrderTracking tracking = SukoonOrderTracking(
      stage: SukoonOrderStage.confirmed,
      etaMinutes: _restaurant.deliveryMinutes,
    );
    setState(() {
      _tracking = tracking;
      _cart = const SukoonCart();
    });
    widget.islandController?.show(tracking.toIslandData());
    widget.onPlaceOrder?.call(cart);
    widget.onTrackingChanged?.call(tracking);
  }

  void _advanceTracking() {
    final SukoonOrderTracking next = _tracking.advance();
    setState(() => _tracking = next);
    widget.islandController?.update(next.toIslandData());
    widget.onTrackingChanged?.call(next);
  }

  Future<void> _openCart() async {
    SukoonCart sheetCart = _cart;
    await SukoonGlassSheet.show<void>(
      context,
      title: 'سلة الطلب',
      tokens: _tok(widget.preset),
      child: StatefulBuilder(
        builder: (BuildContext sheetContext, StateSetter setSheetState) {
          return SukoonFoodCartSheet(
            cart: sheetCart,
            restaurant: _restaurant,
            tokens: _tok(widget.preset),
            onQuantityChanged: (SukoonMenuItem item, int quantity) {
              sheetCart = sheetCart.withQuantity(item, quantity);
              setSheetState(() {});
              _setCart(sheetCart);
            },
            onCheckout: (SukoonCart cart) {
              Navigator.of(sheetContext).pop();
              _placeOrder(cart);
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = _isDark(widget.preset);
    final SukoonGlassTokens tokens = _tok(widget.preset);
    return _KitShell(
      preset: widget.preset,
      islandTopPadding: widget.islandTopPadding,
      eyebrow: 'توصيل سكون',
      title: 'طعام يصل بهدوء',
      subtitle: 'مطاعم مختارة، سلة واضحة، وتتبّع حي على الجزيرة.',
      headerAction: _CircleBtn(
        icon: Icons.shopping_basket_outlined,
        dark: dark,
        tokens: tokens,
        semanticLabel: 'فتح السلة',
        badgeText: _cart.isEmpty ? null : '${_cart.itemCount}',
        onTap: _openCart,
      ),
      children: <Widget>[
        SukoonOrderIslandLive(tracking: _tracking),
        const SizedBox(height: 18),
        SukoonGlassSearchField(
          hint: 'ابحث عن مطعم أو طبق…',
          tokens: tokens,
          onSubmitted: (String _) {},
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: _categories.length,
            separatorBuilder: (BuildContext context, int i) =>
                const SizedBox(width: 8),
            itemBuilder: (BuildContext context, int i) {
              final String category = _categories[i];
              return SukoonGlassChip(
                label: category,
                selected: category == _category,
                tokens: tokens,
                onTap: () => setState(() => _category = category),
              );
            },
          ),
        ),
        _Section(title: 'مطاعم قريبة', dark: dark, trailing: 'بيانات تجريبية'),
        SizedBox(
          height: 296,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: _visibleRestaurants.length,
            separatorBuilder: (BuildContext context, int i) =>
                const SizedBox(width: 14),
            itemBuilder: (BuildContext context, int i) {
              final SukoonRestaurant r = _visibleRestaurants[i];
              return SukoonRestaurantCard(
                restaurant: r,
                selected: r.id == _restaurant.id,
                tokens: tokens,
                onTap: () {
                  setState(() => _restaurant = r);
                  widget.onRestaurantSelected?.call(r);
                },
              );
            },
          ),
        ),
        _Section(title: 'قائمة ${_restaurant.name}', dark: dark),
        for (final SukoonMenuItem item in _menu) ...<Widget>[
          SukoonMenuItemCard(
            item: item,
            quantity: _cart.quantityOf(item.id),
            tokens: tokens,
            onAdd: () => _setCart(_cart.add(item)),
            onRemove: () => _setCart(_cart.removeOne(item)),
          ),
          const SizedBox(height: 12),
        ],
        if (!_cart.isEmpty) ...<Widget>[
          const SizedBox(height: 4),
          SukoonGlassButton(
            label:
                'عرض السلة • ${_cart.itemCount} • '
                '${sukoonGlassMoney(_cart.subtotal, currency: _restaurant.currency)}',
            icon: Icons.shopping_basket_outlined,
            primary: true,
            onPressed: _openCart,
          ),
        ],
        _Section(title: 'طلبك الحالي', dark: dark),
        SukoonOrderTimeline(tracking: _tracking, tokens: tokens),
        const SizedBox(height: 14),
        SukoonGlassButton(
          label: _tracking.stage.isDelivered
              ? 'تم توصيل الطلب'
              : 'محاكاة تقدّم الطلب',
          icon: Icons.delivery_dining_outlined,
          tokens: tokens,
          onPressed: _tracking.stage.isDelivered ? null : _advanceTracking,
        ),
        _DemoCaption(
          dark: dark,
          text: 'بيانات تجريبية — اربط مطعمك عبر onPlaceOrder والتتبّع الحي.',
        ),
      ],
    );
  }
}

/// One-liner food app: `runApp(const SukoonGlassFoodApp());`
class SukoonGlassFoodApp extends StatelessWidget {
  const SukoonGlassFoodApp({
    super.key,
    this.title = 'توصيل سكون',
    this.onPlaceOrder,
  });

  final String title;
  final ValueChanged<SukoonCart>? onPlaceOrder;

  @override
  Widget build(BuildContext context) {
    return SukoonApp(
      title: title,
      home: Scaffold(body: SukoonGlassFoodKit(onPlaceOrder: onPlaceOrder)),
    );
  }
}

// ---------------------------------------------------------------------------
// Camera widgets (chrome only — no camera is opened by this library)
// ---------------------------------------------------------------------------

/// Glass camera viewfinder overlay: a calm procedural scene (stand-in
/// for a real preview), optional rule-of-thirds grid and a petal-corner
/// focus reticle. Put your camera plugin's preview *under* this widget
/// and set [showScene] to false to keep only grid + reticle.
class SukoonCameraViewfinder extends StatelessWidget {
  const SukoonCameraViewfinder({
    super.key,
    this.settings = const SukoonCameraSettings(),
    this.showScene = true,
    this.showReticle = true,
    this.child,
  });

  final SukoonCameraSettings settings;

  /// Paint the procedural placeholder scene. Disable over a real preview.
  final bool showScene;
  final bool showReticle;

  /// Optional real preview placed under the overlay.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        if (child != null) child!,
        if (showScene)
          Transform(
            alignment: Alignment.center,
            transform: Matrix4.diagonal3Values(
              settings.frontCamera ? -1 : 1,
              1,
              1,
            ),
            child: CustomPaint(
              painter: _CameraScenePainter(zoom: settings.zoom),
            ),
          ),
        if (settings.grid) CustomPaint(painter: const _CameraGridPainter()),
        if (showReticle)
          Center(
            child: CustomPaint(
              size: const Size(86, 86),
              painter: const _FocusReticlePainter(),
            ),
          ),
      ],
    );
  }
}

/// Matte dusk scene: sage sky, gold seed sun, layered petal hills.
/// [zoom] scales the hills so the zoom slider visibly does something
/// in the demo chrome.
class _CameraScenePainter extends CustomPainter {
  const _CameraScenePainter({required this.zoom});

  final double zoom;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF2E3B33),
            Color(0xFF4A5D4C),
            Color(0xFF7A8461),
            Color(0xFFC2A878),
          ],
          stops: <double>[0, 0.42, 0.72, 1],
        ).createShader(rect),
    );
    // Gold seed sun, low and matte.
    final Offset sun = Offset(size.width * 0.68, size.height * 0.34);
    canvas.drawCircle(
      sun,
      size.width * 0.085,
      Paint()..color = SukoonGlassColors.goldSoft.withValues(alpha: 0.92),
    );
    canvas.drawCircle(
      sun,
      size.width * 0.13,
      Paint()..color = SukoonGlassColors.goldSoft.withValues(alpha: 0.16),
    );

    final double scale = 0.82 + (zoom.clamp(0.5, 5.0) - 0.5) * 0.10;
    canvas.save();
    canvas.translate(size.width / 2, size.height);
    canvas.scale(scale);
    canvas.translate(-size.width / 2, -size.height);
    const List<(double, Color)> hills = <(double, Color)>[
      (0.58, Color(0xFF5C6E57)),
      (0.70, Color(0xFF44543F)),
      (0.84, Color(0xFF2C382A)),
    ];
    for (int i = 0; i < hills.length; i++) {
      final (double base, Color color) = hills[i];
      final double sway = i.isEven ? 0.30 : 0.66;
      final Path hill = Path()
        ..moveTo(-size.width * 0.1, size.height * 1.05)
        ..lineTo(-size.width * 0.1, size.height * (base + 0.10))
        ..quadraticBezierTo(
          size.width * sway,
          size.height * (base - 0.16),
          size.width * (sway + 0.34),
          size.height * base,
        )
        ..quadraticBezierTo(
          size.width * 0.92,
          size.height * (base + 0.12),
          size.width * 1.1,
          size.height * (base - 0.02),
        )
        ..lineTo(size.width * 1.1, size.height * 1.05)
        ..close();
      canvas.drawPath(hill, Paint()..color = color);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CameraScenePainter old) => old.zoom != zoom;
}

class _CameraGridPainter extends CustomPainter {
  const _CameraGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint line = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 1;
    for (final double f in <double>[1 / 3, 2 / 3]) {
      canvas.drawLine(
        Offset(size.width * f, 0),
        Offset(size.width * f, size.height),
        line,
      );
      canvas.drawLine(
        Offset(0, size.height * f),
        Offset(size.width, size.height * f),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_CameraGridPainter old) => false;
}

/// Petal-corner focus reticle with the gold seed at its centre.
class _FocusReticlePainter extends CustomPainter {
  const _FocusReticlePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..color = SukoonGlassColors.goldSoft
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    const double arm = 22;
    const double r = 14;
    final double w = size.width;
    final double h = size.height;
    // Four corner brackets.
    final List<Path> corners = <Path>[
      Path()
        ..moveTo(0, arm)
        ..lineTo(0, r)
        ..quadraticBezierTo(0, 0, r, 0)
        ..lineTo(arm, 0),
      Path()
        ..moveTo(w - arm, 0)
        ..lineTo(w - r, 0)
        ..quadraticBezierTo(w, 0, w, r)
        ..lineTo(w, arm),
      Path()
        ..moveTo(w, h - arm)
        ..lineTo(w, h - r)
        ..quadraticBezierTo(w, h, w - r, h)
        ..lineTo(w - arm, h),
      Path()
        ..moveTo(arm, h)
        ..lineTo(r, h)
        ..quadraticBezierTo(0, h, 0, h - r)
        ..lineTo(0, h - arm),
    ];
    for (final Path corner in corners) {
      canvas.drawPath(corner, stroke);
    }
    canvas.drawCircle(
      Offset(w / 2, h / 2),
      3,
      Paint()..color = SukoonGlassColors.goldSoft,
    );
  }

  @override
  bool shouldRepaint(_FocusReticlePainter old) => false;
}

/// The seed shutter: white ring, petal core, gold seed centre. In video
/// mode the core is matte clay and becomes a rounded square while
/// [recording].
class SukoonCameraShutterButton extends StatelessWidget {
  const SukoonCameraShutterButton({
    super.key,
    this.mode = SukoonGlassCameraMode.photo,
    this.recording = false,
    this.onPressed,
    this.size = 78,
  });

  final SukoonGlassCameraMode mode;
  final bool recording;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final bool video = mode.isVideo;
    return Semantics(
      button: true,
      label: video
          ? (recording ? 'إيقاف التسجيل' : 'بدء التسجيل')
          : 'التقاط صورة',
      child: GestureDetector(
        onTap: onPressed,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4),
            color: Colors.white.withValues(alpha: 0.14),
          ),
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: recording ? size * 0.36 : size * 0.72,
              height: recording ? size * 0.36 : size * 0.72,
              decoration: BoxDecoration(
                color: video ? _clay : Colors.white,
                borderRadius: recording
                    ? BorderRadius.circular(10)
                    : sukoonGlassPetalRadius(
                        size * 0.34,
                        Directionality.of(context),
                      ),
              ),
              child: video
                  ? null
                  : const Center(child: SukoonGlassSeed(size: 11)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Horizontal camera mode selector; the active mode is gold with seed.
class SukoonCameraModeBar extends StatelessWidget {
  const SukoonCameraModeBar({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final SukoonGlassCameraMode mode;
  final ValueChanged<SukoonGlassCameraMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (final SukoonGlassCameraMode m in SukoonGlassCameraMode.values)
          Flexible(
            child: Semantics(
              button: true,
              selected: m == mode,
              label: 'وضع ${m.labelAr}',
              child: GestureDetector(
                onTap: () => onChanged(m),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 8,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        m.labelAr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: m == mode
                              ? FontWeight.w800
                              : FontWeight.w600,
                          height: 1.3,
                          color: m == mode
                              ? SukoonGlassColors.goldSoft
                              : Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                      const SizedBox(height: 5),
                      if (m == mode)
                        const SukoonGlassSeed(size: 6)
                      else
                        const SizedBox(height: 6),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Flagship glass camera kit — **UI chrome only**. It never opens a
/// camera: [onCapture]/[onRecordToggle] hand the current
/// [SukoonCameraSettings] to your camera plugin, and [preview] lets you
/// place its real preview under the glass overlay.
class SukoonGlassCameraKit extends StatefulWidget {
  const SukoonGlassCameraKit({
    super.key,
    this.initialSettings = const SukoonCameraSettings(),
    this.preview,
    this.islandTopPadding = 64,
    this.onSettingsChanged,
    this.onCapture,
    this.onRecordToggle,
    this.onThumbnailTap,
  });

  final SukoonCameraSettings initialSettings;

  /// Real camera preview from your plugin. Null → procedural scene.
  final Widget? preview;

  final double islandTopPadding;
  final ValueChanged<SukoonCameraSettings>? onSettingsChanged;

  /// Shutter tapped in a still mode.
  final ValueChanged<SukoonCameraSettings>? onCapture;

  /// Recording started/stopped in video mode: (recording, settings).
  final void Function(bool recording, SukoonCameraSettings settings)?
  onRecordToggle;

  /// Last-capture thumbnail tapped (open your gallery).
  final VoidCallback? onThumbnailTap;

  @override
  State<SukoonGlassCameraKit> createState() => _SukoonGlassCameraKitState();
}

class _SukoonGlassCameraKitState extends State<SukoonGlassCameraKit> {
  late SukoonCameraSettings _settings = widget.initialSettings;
  bool _recording = false;
  int _captures = 0;

  static const SukoonGlassTokens _darkTokens = SukoonGlassTokens.midnight;

  void _update(SukoonCameraSettings next) {
    setState(() => _settings = next);
    widget.onSettingsChanged?.call(next);
  }

  void _shutter() {
    if (_settings.mode.isVideo) {
      setState(() => _recording = !_recording);
      widget.onRecordToggle?.call(_recording, _settings);
    } else {
      setState(() => _captures++);
      widget.onCapture?.call(_settings);
    }
  }

  Widget _topButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool active = false,
  }) {
    return _CircleBtn(
      icon: icon,
      dark: true,
      tokens: _darkTokens,
      size: 44,
      filled: active,
      semanticLabel: label,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context)
        .copyWith(brightness: Brightness.dark);
    return Theme(
      data: theme,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          SukoonCameraViewfinder(
            settings: _settings,
            showScene: widget.preview == null,
            child: widget.preview,
          ),
          // Matte scrims for chrome legibility (no glow).
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 170,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[Color(0x660B0C0B), Color(0x000B0C0B)],
                ),
              ),
            ),
          ),
          const Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 280,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: <Color>[Color(0x730B0C0B), Color(0x000B0C0B)],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(18, widget.islandTopPadding, 18, 26),
            child: Column(
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    _topButton(
                      icon: _settings.flash.icon,
                      label: 'الفلاش: ${_settings.flash.labelAr}',
                      active: _settings.flash == SukoonFlashMode.on,
                      onTap: () => _update(
                        _settings.copyWith(flash: _settings.flash.next),
                      ),
                    ),
                    _topButton(
                      icon: Icons.timer_outlined,
                      label: _settings.timerSeconds == 0
                          ? 'المؤقّت: إيقاف'
                          : 'المؤقّت: ${_settings.timerSeconds} ثوانٍ',
                      active: _settings.timerSeconds > 0,
                      onTap: () => _update(
                        _settings.copyWith(
                          timerSeconds: _settings.nextTimerSeconds,
                        ),
                      ),
                    ),
                    _topButton(
                      icon: Icons.grid_3x3_outlined,
                      label: 'شبكة التكوين',
                      active: _settings.grid,
                      onTap: () =>
                          _update(_settings.copyWith(grid: !_settings.grid)),
                    ),
                    _topButton(
                      icon: Icons.cameraswitch_outlined,
                      label: _settings.frontCamera
                          ? 'الكاميرا الأمامية'
                          : 'الكاميرا الخلفية',
                      active: _settings.frontCamera,
                      onTap: () => _update(
                        _settings.copyWith(frontCamera: !_settings.frontCamera),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_recording)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: SukoonGlassColors.island.withValues(alpha: 0.82),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            color: _clay,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'جارٍ التسجيل',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  )
                else if (_settings.timerSeconds > 0)
                  _Pill(
                    label: 'المؤقّت ${_settings.timerSeconds} ثوانٍ',
                    icon: Icons.timer_outlined,
                    dark: true,
                    tonal: true,
                  ),
                const Spacer(),
                // Zoom: preset chips + leaf slider in one glass pill.
                SukoonGlassSurface(
                  tokens: _darkTokens,
                  radius: 26,
                  petal: true,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                for (final double z in <double>[0.5, 1, 2, 3])
                                  SukoonGlassChip(
                                    label: z == 0.5 ? '٠٫٥×' : '${z.round()}×',
                                    selected: _settings.zoom == z,
                                    tokens: _darkTokens,
                                    onTap: () =>
                                        _update(_settings.copyWith(zoom: z)),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            _settings.zoomLabel,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              height: 1.3,
                              color: SukoonGlassColors.goldSoft,
                            ),
                          ),
                        ],
                      ),
                      SukoonGlassSlider(
                        value: _settings.zoom,
                        min: 0.5,
                        max: 5,
                        label: 'التكبير',
                        onChanged: (double v) =>
                            _update(_settings.copyWith(zoom: v)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SukoonCameraModeBar(
                  mode: _settings.mode,
                  onChanged: (SukoonGlassCameraMode m) {
                    if (_recording) setState(() => _recording = false);
                    _update(_settings.copyWith(mode: m));
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Semantics(
                      button: true,
                      label: 'آخر لقطة، $_captures لقطات',
                      child: GestureDetector(
                        onTap: widget.onThumbnailTap,
                        behavior: HitTestBehavior.opaque,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: <Widget>[
                            SizedBox(
                              width: 52,
                              height: 52,
                              child: _Artwork(
                                accent: SukoonGlassColors.olive,
                                icon: Icons.photo_outlined,
                                height: 52,
                                iconSize: 22,
                              ),
                            ),
                            if (_captures > 0)
                              PositionedDirectional(
                                top: -6,
                                end: -6,
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minWidth: 20,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: SukoonGlassColors.gold,
                                    borderRadius: BorderRadius.circular(99),
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1.4,
                                    ),
                                  ),
                                  child: Text(
                                    '$_captures',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      height: 1.2,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    SukoonCameraShutterButton(
                      mode: _settings.mode,
                      recording: _recording,
                      onPressed: _shutter,
                    ),
                    _CircleBtn(
                      icon: Icons.flip_camera_ios_outlined,
                      dark: true,
                      tokens: _darkTokens,
                      size: 52,
                      semanticLabel: 'تبديل الكاميرا',
                      onTap: () => _update(
                        _settings.copyWith(frontCamera: !_settings.frontCamera),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'واجهة كاميرا زجاجية فقط — اربط كاميرتك عبر onCapture و preview.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One-liner camera app: `runApp(const SukoonGlassCameraApp());`
class SukoonGlassCameraApp extends StatelessWidget {
  const SukoonGlassCameraApp({
    super.key,
    this.title = 'كاميرا سكون',
    this.onCapture,
  });

  final String title;
  final ValueChanged<SukoonCameraSettings>? onCapture;

  @override
  Widget build(BuildContext context) {
    return SukoonApp(
      title: title,
      home: Scaffold(body: SukoonGlassCameraKit(onCapture: onCapture)),
    );
  }
}

// ---------------------------------------------------------------------------
// Maps widgets (procedural canvas — no real tiles)
// ---------------------------------------------------------------------------

/// Procedural calm-streets painter: matte blocks, park petal blobs, a
/// quiet river, ivory roads and a sage route to [destination].
/// This is an illustrated placeholder, **not** real map data.
class SukoonGlassMapPainter extends CustomPainter {
  const SukoonGlassMapPainter({
    this.dark = false,
    this.destination,
    this.routeProgress = 0,
    this.showRoute = true,
  });

  final bool dark;

  /// Normalised (0–1) route destination; null hides the route end.
  final Offset? destination;

  /// 0–1 travelled fraction, drawn gold over the sage route.
  final double routeProgress;
  final bool showRoute;

  /// Route start, normalised.
  static const Offset routeStart = Offset(0.50, 0.80);

  List<Offset> _routePoints(Size size) {
    final Offset end = destination ?? const Offset(0.62, 0.34);
    Offset at(Offset o) => Offset(o.dx * size.width, o.dy * size.height);
    return <Offset>[
      at(routeStart),
      at(Offset(routeStart.dx, (routeStart.dy + end.dy) / 2 + 0.06)),
      at(Offset(end.dx, (routeStart.dy + end.dy) / 2 + 0.06)),
      at(end),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()..color = dark ? const Color(0xFF1B201B) : const Color(0xFFEDF0E2),
    );

    // City blocks: deterministic calm grid with jitter.
    final Paint block = Paint()
      ..color = dark ? const Color(0xFF242B22) : const Color(0xFFE2E7D2);
    const double cell = 74;
    for (double y = -cell; y < size.height + cell; y += cell) {
      for (double x = -cell; x < size.width + cell; x += cell) {
        final int seed = ((x / cell).round() * 31 + (y / cell).round() * 17)
            .abs();
        final double inset = 7 + (seed % 5) * 2.2;
        final RRect r = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            x + inset,
            y + inset,
            cell - inset * 2,
            cell - inset * 2,
          ),
          const Radius.circular(14),
        );
        canvas.drawRRect(r, block);
      }
    }

    // Park petal blobs.
    final Paint park = Paint()
      ..color = (dark ? SukoonGlassColors.sage : SukoonGlassColors.sageSoft)
          .withValues(alpha: dark ? 0.34 : 0.42);
    for (final (Offset c, double r) in <(Offset, double)>[
      (const Offset(0.24, 0.20), 0.17),
      (const Offset(0.84, 0.72), 0.15),
      (const Offset(0.12, 0.78), 0.12),
    ]) {
      canvas.drawCircle(
        Offset(c.dx * size.width, c.dy * size.height),
        r * size.width,
        park,
      );
      canvas.drawCircle(
        Offset((c.dx + 0.07) * size.width, (c.dy + 0.05) * size.height),
        r * size.width * 0.62,
        park,
      );
    }

    // Quiet river curve.
    final Path river = Path()
      ..moveTo(-20, size.height * 0.52)
      ..cubicTo(
        size.width * 0.30,
        size.height * 0.40,
        size.width * 0.58,
        size.height * 0.64,
        size.width + 20,
        size.height * 0.46,
      );
    canvas.drawPath(
      river,
      Paint()
        ..color = _slate.withValues(alpha: dark ? 0.30 : 0.34)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 17
        ..strokeCap = StrokeCap.round,
    );

    // Roads: ivory casing + soft centre, a calm irregular grid.
    void road(List<Offset> points, double width) {
      final Path path = Path()
        ..moveTo(points.first.dx * size.width, points.first.dy * size.height);
      for (final Offset p in points.skip(1)) {
        path.lineTo(p.dx * size.width, p.dy * size.height);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = dark ? const Color(0xFF39412F) : const Color(0xFFD8DEC6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = width + 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = dark ? const Color(0xFF4A5340) : const Color(0xFFFBF9EF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    road(const <Offset>[
      Offset(0.16, -0.05),
      Offset(0.22, 0.45),
      Offset(0.18, 1.05),
    ], 13);
    road(const <Offset>[Offset(0.50, -0.05), Offset(0.50, 1.05)], 15);
    road(const <Offset>[
      Offset(0.82, -0.05),
      Offset(0.76, 0.5),
      Offset(0.84, 1.05),
    ], 13);
    road(const <Offset>[
      Offset(-0.05, 0.24),
      Offset(0.5, 0.28),
      Offset(1.05, 0.22),
    ], 13);
    road(const <Offset>[
      Offset(-0.05, 0.58),
      Offset(0.55, 0.62),
      Offset(1.05, 0.56),
    ], 15);
    road(const <Offset>[Offset(-0.05, 0.86), Offset(1.05, 0.82)], 12);
    road(const <Offset>[Offset(0.34, -0.05), Offset(0.36, 1.05)], 7);
    road(const <Offset>[Offset(-0.05, 0.42), Offset(1.05, 0.40)], 7);

    if (!showRoute || destination == null) return;

    // Sage route with white casing; travelled part turns gold.
    final List<Offset> points = _routePoints(size);
    Path routePath(List<Offset> pts) {
      final Path path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (final Offset p in pts.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      return path;
    }

    final Path full = routePath(points);
    canvas.drawPath(
      full,
      Paint()
        ..color = Colors.white.withValues(alpha: dark ? 0.75 : 0.95)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      full,
      Paint()
        ..color = SukoonGlassColors.sage
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    if (routeProgress > 0) {
      double total = 0;
      for (int i = 1; i < points.length; i++) {
        total += (points[i] - points[i - 1]).distance;
      }
      double remaining = total * routeProgress.clamp(0.0, 1.0);
      final List<Offset> travelled = <Offset>[points.first];
      for (int i = 1; i < points.length && remaining > 0; i++) {
        final double segment = (points[i] - points[i - 1]).distance;
        if (remaining >= segment) {
          travelled.add(points[i]);
          remaining -= segment;
        } else {
          travelled.add(
            Offset.lerp(points[i - 1], points[i], remaining / segment)!,
          );
          remaining = 0;
        }
      }
      canvas.drawPath(
        routePath(travelled),
        Paint()
          ..color = SukoonGlassColors.gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Start: white ring + gold seed. End: sage petal pin base.
    final Offset start = points.first;
    canvas.drawCircle(start, 11, Paint()..color = Colors.white);
    canvas.drawCircle(start, 6, Paint()..color = SukoonGlassColors.gold);
    canvas.drawCircle(points.last, 10, Paint()..color = SukoonGlassColors.sage);
    canvas.drawCircle(points.last, 4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(SukoonGlassMapPainter old) =>
      old.dark != dark ||
      old.destination != destination ||
      old.routeProgress != routeProgress ||
      old.showRoute != showRoute;
}

/// Glass maps canvas: procedural streets + tappable place pins.
/// Illustrated placeholder — feed real tiles under your own stack for
/// production, or keep this calm canvas for previews/onboarding.
class SukoonGlassMapCanvas extends StatelessWidget {
  const SukoonGlassMapCanvas({
    super.key,
    this.places = SukoonPlace.demo,
    this.selectedPlace,
    this.onPlaceTap,
    this.dark = false,
    this.routeProgress = 0,
    this.showRoute = true,
  });

  final List<SukoonPlace> places;
  final SukoonPlace? selectedPlace;
  final ValueChanged<SukoonPlace>? onPlaceTap;
  final bool dark;
  final double routeProgress;
  final bool showRoute;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double w = constraints.maxWidth;
        final double h = constraints.maxHeight;
        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            CustomPaint(
              painter: SukoonGlassMapPainter(
                dark: dark,
                destination: selectedPlace?.position,
                routeProgress: routeProgress,
                showRoute: showRoute,
              ),
            ),
            for (final SukoonPlace place in places)
              Positioned(
                left: (place.position.dx * w - 21).clamp(4, w - 46),
                top: (place.position.dy * h - 42).clamp(4, h - 50),
                child: _MapPin(
                  place: place,
                  selected: place.id == selectedPlace?.id,
                  onTap: onPlaceTap == null ? null : () => onPlaceTap!(place),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({required this.place, required this.selected, this.onTap});

  final SukoonPlace place;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final double size = selected ? 46 : 38;
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: place.name,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: selected ? SukoonGlassColors.sage : Colors.white,
                borderRadius: sukoonGlassPetalRadius(
                  size * 0.42,
                  Directionality.of(context),
                ),
                border: Border.all(
                  color: selected
                      ? Colors.white
                      : place.accent.withValues(alpha: 0.55),
                  width: 1.4,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF1E241E).withValues(alpha: 0.20),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                place.icon,
                size: size * 0.48,
                color: selected ? Colors.white : place.accent,
              ),
            ),
            if (selected) ...<Widget>[
              const SizedBox(height: 3),
              const SukoonGlassSeed(size: 7),
            ],
          ],
        ),
      ),
    );
  }
}

/// Glass place card sheet: identity, rating, open state, directions.
class SukoonPlaceCard extends StatelessWidget {
  const SukoonPlaceCard({
    super.key,
    required this.place,
    this.onDirections,
    this.onSave,
    this.tokens,
  });

  final SukoonPlace place;
  final VoidCallback? onDirections;
  final VoidCallback? onSave;
  final SukoonGlassTokens? tokens;

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final SukoonPlace p = place;
    return SukoonGlassSurface(
      tokens: tokens,
      radius: 30,
      petal: true,
      seedDot: true,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                width: 64,
                child: _Artwork(
                  accent: p.accent,
                  icon: p.icon,
                  height: 64,
                  iconSize: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _bodyStyle(
                              dark,
                              size: 18,
                              weight: FontWeight.w800,
                            ),
                          ),
                        ),
                        _Rating(rating: p.rating, dark: dark),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${p.category} • ${p.distanceText}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _mutedStyle(dark),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      p.openNow
                          ? 'مفتوح الآن • ${p.address}'
                          : 'مغلق الآن • ${p.address}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                        color: p.openNow
                            ? (dark
                                  ? SukoonGlassColors.sageSoft
                                  : SukoonGlassColors.sage)
                            : sukoonGlassMutedInk(dark),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: SukoonGlassButton(
                  label: 'الاتجاهات',
                  icon: Icons.directions_outlined,
                  primary: true,
                  height: 52,
                  onPressed: onDirections,
                ),
              ),
              const SizedBox(width: 10),
              _CircleBtn(
                icon: Icons.bookmark_border_rounded,
                dark: dark,
                tokens: tokens,
                size: 52,
                semanticLabel: 'حفظ المكان',
                onTap: onSave ?? () {},
              ),
              const SizedBox(width: 10),
              _CircleBtn(
                icon: Icons.ios_share_outlined,
                dark: dark,
                tokens: tokens,
                size: 52,
                semanticLabel: 'مشاركة المكان',
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Glass route summary: duration, distance, ETA and turn steps with the
/// current step carrying the seed.
class SukoonRouteSummaryCard extends StatelessWidget {
  const SukoonRouteSummaryCard({
    super.key,
    required this.route,
    this.destinationName = '',
    this.currentStep = 0,
    this.navigating = false,
    this.onStart,
    this.onNextStep,
    this.tokens,
  });

  final SukoonRouteSummary route;
  final String destinationName;
  final int currentStep;
  final bool navigating;
  final VoidCallback? onStart;
  final VoidCallback? onNextStep;
  final SukoonGlassTokens? tokens;

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final bool lastStep = currentStep >= route.steps.length - 1;
    return SukoonGlassSurface(
      tokens: tokens,
      radius: 30,
      petal: true,
      seedDot: true,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      route.durationText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _bodyStyle(
                        dark,
                        size: 24,
                        weight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      destinationName.isEmpty
                          ? route.etaText
                          : 'إلى $destinationName • ${route.etaText}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _mutedStyle(dark, size: 13),
                    ),
                  ],
                ),
              ),
              _Pill(
                label: '${route.modeLabel} • ${route.distanceText}',
                icon: Icons.route_outlined,
                dark: dark,
                tonal: true,
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < route.steps.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: <Widget>[
                  Icon(
                    route.steps[i].icon,
                    size: 19,
                    color: i == currentStep && navigating
                        ? (dark
                              ? SukoonGlassColors.goldSoft
                              : SukoonGlassColors.gold)
                        : sukoonGlassMutedInk(dark),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      route.steps[i].instruction,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          _bodyStyle(
                            dark,
                            size: 13.5,
                            weight: i == currentStep && navigating
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ).copyWith(
                            color: i < currentStep
                                ? sukoonGlassMutedInk(dark)
                                : sukoonGlassInk(dark),
                          ),
                    ),
                  ),
                  if (i == currentStep && navigating)
                    const SukoonGlassSeed(size: 7)
                  else
                    Text(
                      route.steps[i].distanceText,
                      style: _mutedStyle(dark, size: 12),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          SukoonGlassButton(
            label: !navigating
                ? 'بدء التنقّل'
                : (lastStep ? 'إنهاء الرحلة' : 'الخطوة التالية (محاكاة)'),
            icon: Icons.navigation_outlined,
            primary: true,
            height: 54,
            onPressed: navigating ? onNextStep : onStart,
          ),
        ],
      ),
    );
  }
}

/// Island navigation state: turn instruction + distance on the real
/// black [SukoonIslandV5] (navigation recipe).
class SukoonNavigationIsland extends StatelessWidget {
  const SukoonNavigationIsland({super.key, required this.step, this.onTap});

  final SukoonRouteStep step;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return _IslandState(data: step.toIslandData(), onTap: onTap);
  }
}

/// Flagship glass maps kit: procedural calm-streets canvas (**no real
/// tiles**), glass search bar, place pins + card sheet, route summary
/// and the island navigation state. Simulated data with callbacks —
/// wire [onPlaceSelected]/[onRouteStarted] to your maps provider.
class SukoonGlassMapsKit extends StatefulWidget {
  const SukoonGlassMapsKit({
    super.key,
    this.places,
    this.route = const SukoonRouteSummary(),
    this.preset = SukoonGlassPreset.sageGlass,
    this.islandTopPadding = 64,
    this.islandController,
    this.onPlaceSelected,
    this.onRouteStarted,
    this.onStepChanged,
  });

  /// Null → [SukoonPlace.demo].
  final List<SukoonPlace>? places;
  final SukoonRouteSummary route;
  final SukoonGlassPreset preset;
  final double islandTopPadding;

  /// When given, turn instructions are also pushed to this island.
  final SukoonIslandV5Controller? islandController;

  final ValueChanged<SukoonPlace>? onPlaceSelected;

  /// Navigation started toward [place] on [route].
  final void Function(SukoonPlace place, SukoonRouteSummary route)?
  onRouteStarted;
  final ValueChanged<SukoonRouteStep>? onStepChanged;

  @override
  State<SukoonGlassMapsKit> createState() => _SukoonGlassMapsKitState();
}

class _SukoonGlassMapsKitState extends State<SukoonGlassMapsKit> {
  late final List<SukoonPlace> _places = widget.places ?? SukoonPlace.demo;
  late SukoonPlace _place = _places.first;
  bool _navigating = false;
  int _step = 0;
  bool _darkMap = false;

  double get _routeProgress => widget.route.steps.length <= 1
      ? 0
      : _step / (widget.route.steps.length - 1);

  void _selectPlace(SukoonPlace place) {
    setState(() {
      _place = place;
      _navigating = false;
      _step = 0;
    });
    widget.onPlaceSelected?.call(place);
  }

  void _startRoute() {
    setState(() {
      _navigating = true;
      _step = 0;
    });
    widget.islandController?.show(widget.route.stepAt(0).toIslandData());
    widget.onRouteStarted?.call(_place, widget.route);
    widget.onStepChanged?.call(widget.route.stepAt(0));
  }

  void _nextStep() {
    if (_step >= widget.route.steps.length - 1) {
      setState(() {
        _navigating = false;
        _step = 0;
      });
      widget.islandController?.dismiss();
      return;
    }
    setState(() => _step++);
    final SukoonRouteStep step = widget.route.stepAt(_step);
    widget.islandController?.update(step.toIslandData());
    widget.onStepChanged?.call(step);
  }

  void _search(String query) {
    final String q = query.trim();
    if (q.isEmpty) return;
    for (final SukoonPlace place in _places) {
      if (place.name.contains(q) || place.category.contains(q)) {
        _selectPlace(place);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = _darkMap || _isDark(widget.preset);
    final SukoonGlassTokens tokens = dark
        ? SukoonGlassTokens.onyxOlive
        : _tok(widget.preset);
    final ThemeData theme = Theme.of(context)
        .copyWith(brightness: dark ? Brightness.dark : Brightness.light);
    return Theme(
      data: theme,
      child: SukoonBlurGuard(
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            SukoonGlassMapCanvas(
              places: _places,
              selectedPlace: _place,
              dark: dark,
              routeProgress: _navigating ? _routeProgress : 0,
              onPlaceTap: _selectPlace,
            ),
            // Top: search + island navigation state.
            Positioned(
              top: widget.islandTopPadding,
              left: 16,
              right: 16,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (_navigating) ...<Widget>[
                    SukoonNavigationIsland(step: widget.route.stepAt(_step)),
                    const SizedBox(height: 12),
                  ],
                  SukoonGlassSearchField(
                    hint: 'ابحث عن مكان هادئ…',
                    tokens: tokens,
                    onSubmitted: _search,
                  ),
                ],
              ),
            ),
            // Side glass controls.
            PositionedDirectional(
              top: widget.islandTopPadding + (_navigating ? 168 : 84),
              end: 16,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _CircleBtn(
                    icon: Icons.layers_outlined,
                    dark: dark,
                    tokens: tokens,
                    semanticLabel: _darkMap ? 'خريطة فاتحة' : 'خريطة داكنة',
                    onTap: () => setState(() => _darkMap = !_darkMap),
                  ),
                  const SizedBox(height: 10),
                  _CircleBtn(
                    icon: Icons.my_location_outlined,
                    dark: dark,
                    tokens: tokens,
                    semanticLabel: 'موقعي الحالي',
                    onTap: () => _selectPlace(_places.first),
                  ),
                  const SizedBox(height: 10),
                  _CircleBtn(
                    icon: Icons.explore_outlined,
                    dark: dark,
                    tokens: tokens,
                    semanticLabel: 'البوصلة',
                    onTap: () {},
                  ),
                ],
              ),
            ),
            // Bottom: place chips + card sheet.
            Positioned(
              left: 16,
              right: 16,
              bottom: 18,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      itemCount: _places.length,
                      separatorBuilder: (BuildContext context, int i) =>
                          const SizedBox(width: 8),
                      itemBuilder: (BuildContext context, int i) {
                        final SukoonPlace place = _places[i];
                        return SukoonGlassChip(
                          label: place.name,
                          icon: place.icon,
                          selected: place.id == _place.id,
                          tokens: tokens,
                          onTap: () => _selectPlace(place),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 320),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: _navigating
                        ? SukoonRouteSummaryCard(
                            key: const ValueKey<String>('route'),
                            route: widget.route,
                            destinationName: _place.name,
                            currentStep: _step,
                            navigating: true,
                            tokens: tokens,
                            onNextStep: _nextStep,
                          )
                        : SukoonPlaceCard(
                            key: ValueKey<String>('place-${_place.id}'),
                            place: _place,
                            tokens: tokens,
                            onDirections: _startRoute,
                          ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'خريطة مرسومة تجريبية — ليست بلاطات حقيقية.',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _mutedStyle(dark, size: 11.5),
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

/// One-liner maps app: `runApp(const SukoonGlassMapsApp());`
class SukoonGlassMapsApp extends StatelessWidget {
  const SukoonGlassMapsApp({
    super.key,
    this.title = 'خرائط سكون',
    this.onPlaceSelected,
  });

  final String title;
  final ValueChanged<SukoonPlace>? onPlaceSelected;

  @override
  Widget build(BuildContext context) {
    return SukoonApp(
      title: title,
      home: Scaffold(
        body: SukoonGlassMapsKit(onPlaceSelected: onPlaceSelected),
      ),
    );
  }
}
