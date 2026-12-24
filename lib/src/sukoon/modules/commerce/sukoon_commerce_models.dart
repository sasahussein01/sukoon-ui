// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 commerce module — data models: products, variants, cart
// lines, coupons, reviews, orders and price offers, plus calm simulated
// sample data so every commerce surface renders beautifully before a
// real backend is wired. نماذج بيانات التجارة مع بيانات تجريبية هادئة.

import 'package:flutter/widgets.dart';

import '../../../icons.dart';

/// A purchasable variant axis value (colour swatch or size label).
/// قيمة محور تنويع: لون أو مقاس.
@immutable
class SukoonCommerceVariant {
  const SukoonCommerceVariant({
    required this.id,
    required this.label,
    this.swatch,
    this.priceDelta = 0,
    this.inStock = true,
  });

  final String id;
  final String label;

  /// Colour for colour pickers; null for size/text variants.
  /// لون العيّنة، أو فارغ للمقاسات.
  final Color? swatch;

  /// Added to the base price when chosen. يُضاف إلى السعر الأساسي.
  final double priceDelta;
  final bool inStock;

  @override
  bool operator ==(Object other) =>
      other is SukoonCommerceVariant && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// A product in the Sukoon commerce kit. منتج في وحدة التجارة.
@immutable
class SukoonCommerceProduct {
  const SukoonCommerceProduct({
    required this.id,
    required this.name,
    required this.price,
    this.originalPrice,
    this.brand,
    this.description,
    this.currency = 'ج.م',
    this.rating = 0,
    this.reviewCount = 0,
    this.soldCount = 0,
    this.images = const <ImageProvider>[],
    this.gallerySeeds = const <int>[0, 1, 2],
    this.galleryIcon = Icons.shopping_bag_rounded,
    this.colors = const <SukoonCommerceVariant>[],
    this.sizes = const <SukoonCommerceVariant>[],
    this.badges = const <String>[],
    this.freeShipping = false,
    this.stockLeft,
  });

  final String id;
  final String name;
  final double price;
  final double? originalPrice;
  final String? brand;
  final String? description;
  final String currency;

  /// 0..5 average rating. متوسط التقييم.
  final double rating;
  final int reviewCount;
  final int soldCount;

  /// Real photos; when empty, painted thumbs from [gallerySeeds] show.
  /// صور حقيقية، أو عناصر مرسومة عند فراغها.
  final List<ImageProvider> images;
  final List<int> gallerySeeds;
  final IconData galleryIcon;
  final List<SukoonCommerceVariant> colors;
  final List<SukoonCommerceVariant> sizes;
  final List<String> badges;
  final bool freeShipping;

  /// "Only N left" urgency hint; null hides it. تنبيه نفاد المخزون.
  final int? stockLeft;

  bool get hasDiscount =>
      originalPrice != null && originalPrice! > price && originalPrice! > 0;

  int? get discountPercent =>
      hasDiscount ? ((1 - price / originalPrice!) * 100).round() : null;

  int get galleryCount =>
      images.isNotEmpty ? images.length : gallerySeeds.length;

  SukoonCommerceProduct copyWith({double? price, int? stockLeft}) {
    return SukoonCommerceProduct(
      id: id,
      name: name,
      price: price ?? this.price,
      originalPrice: originalPrice,
      brand: brand,
      description: description,
      currency: currency,
      rating: rating,
      reviewCount: reviewCount,
      soldCount: soldCount,
      images: images,
      gallerySeeds: gallerySeeds,
      galleryIcon: galleryIcon,
      colors: colors,
      sizes: sizes,
      badges: badges,
      freeShipping: freeShipping,
      stockLeft: stockLeft ?? this.stockLeft,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonCommerceProduct && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// One line in the cart: a product plus chosen variants and quantity.
/// سطر في سلة التسوق.
@immutable
class SukoonCommerceCartLine {
  const SukoonCommerceCartLine({
    required this.product,
    this.color,
    this.size,
    this.quantity = 1,
  });

  final SukoonCommerceProduct product;
  final SukoonCommerceVariant? color;
  final SukoonCommerceVariant? size;
  final int quantity;

  /// Stable identity for list keys / swipe removal. معرّف ثابت للسطر.
  String get lineId => '${product.id}|${color?.id ?? '-'}|${size?.id ?? '-'}';

  double get unitPrice =>
      product.price + (color?.priceDelta ?? 0) + (size?.priceDelta ?? 0);

  double get total => unitPrice * quantity;

  String get variantSummary {
    final List<String> parts = <String>[
      if (color != null) color!.label,
      if (size != null) size!.label,
    ];
    return parts.join(' • ');
  }

  SukoonCommerceCartLine copyWith({int? quantity}) {
    return SukoonCommerceCartLine(
      product: product,
      color: color,
      size: size,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonCommerceCartLine && other.lineId == lineId;

  @override
  int get hashCode => lineId.hashCode;
}

/// Coupon validation outcome. نتيجة التحقق من كوبون الخصم.
enum SukoonCommerceCouponStatus {
  /// Not checked yet. لم يتم التحقق بعد.
  idle,

  /// Checking with the server (simulated). جارٍ التحقق.
  checking,

  /// Accepted — discount applies. مقبول.
  valid,

  /// Unknown / expired code. كود غير صالح أو منتهٍ.
  invalid,

  /// Valid code, but the cart is below its minimum spend.
  /// كود صحيح لكن السلة أقل من الحد الأدنى.
  belowMinimum,
}

/// Result of applying a coupon. نتيجة تطبيق الكوبون.
@immutable
class SukoonCommerceCouponResult {
  const SukoonCommerceCouponResult({
    required this.status,
    this.code = '',
    this.percentOff = 0,
    this.amountOff = 0,
    this.minimumSpend = 0,
    this.message,
  });

  const SukoonCommerceCouponResult.idle()
    : status = SukoonCommerceCouponStatus.idle,
      code = '',
      percentOff = 0,
      amountOff = 0,
      minimumSpend = 0,
      message = null;

  final SukoonCommerceCouponStatus status;
  final String code;

  /// Percentage discount (0..100). نسبة الخصم.
  final double percentOff;

  /// Fixed amount discount. خصم بمبلغ ثابت.
  final double amountOff;
  final double minimumSpend;
  final String? message;

  bool get isValid => status == SukoonCommerceCouponStatus.valid;

  /// Discount in currency for a given [subtotal]. قيمة الخصم بالعملة.
  double discountFor(double subtotal) {
    if (!isValid) {
      return 0;
    }
    final double byPercent = subtotal * percentOff / 100;
    return (byPercent + amountOff).clamp(0, subtotal).toDouble();
  }
}

/// A customer review with optional photo thumbs. تقييم عميل.
@immutable
class SukoonCommerceReview {
  const SukoonCommerceReview({
    required this.id,
    required this.author,
    required this.rating,
    required this.text,
    this.dateLabel,
    this.helpfulCount = 0,
    this.photoSeeds = const <int>[],
    this.photos = const <ImageProvider>[],
    this.verifiedPurchase = false,
    this.variantLabel,
  });

  final String id;
  final String author;

  /// 1..5 stars. من نجمة إلى خمس.
  final int rating;
  final String text;
  final String? dateLabel;
  final int helpfulCount;

  /// Painted photo thumbs when [photos] is empty. صور مرسومة بديلة.
  final List<int> photoSeeds;
  final List<ImageProvider> photos;
  final bool verifiedPurchase;
  final String? variantLabel;
}

/// Order lifecycle stage. مرحلة دورة حياة الطلب.
enum SukoonCommerceOrderStage {
  placed('تم استلام الطلب', 'استلمنا طلبك ونجهّزه'),
  preparing('قيد التجهيز', 'بنغلّف منتجاتك بعناية'),
  shipped('خرج للتوصيل', 'الطلب في الطريق إليك'),
  outForDelivery('قريب منك', 'المندوب على بُعد خطوات'),
  delivered('تم التوصيل', 'استمتع بطلبك');

  const SukoonCommerceOrderStage(this.label, this.detail);

  final String label;
  final String detail;
}

/// One step on the order-tracking timeline. خطوة في تتبّع الطلب.
@immutable
class SukoonCommerceOrderStep {
  const SukoonCommerceOrderStep({
    required this.stage,
    this.timeLabel,
    this.location,
  });

  final SukoonCommerceOrderStage stage;
  final String? timeLabel;
  final String? location;
}

/// A competing seller offer for price comparison. عرض بائع للمقارنة.
@immutable
class SukoonCommercePriceOffer {
  const SukoonCommercePriceOffer({
    required this.seller,
    required this.price,
    this.shipping = 0,
    this.deliveryLabel,
    this.sellerRating = 0,
    this.isOfficial = false,
    this.inStock = true,
  });

  final String seller;
  final double price;
  final double shipping;
  final String? deliveryLabel;
  final double sellerRating;
  final bool isOfficial;
  final bool inStock;

  double get total => price + shipping;
}

/// A saved delivery address. عنوان توصيل محفوظ.
@immutable
class SukoonCommerceAddress {
  const SukoonCommerceAddress({
    required this.id,
    required this.label,
    required this.line,
    this.city,
    this.phone,
    this.isDefault = false,
  });

  final String id;

  /// e.g. «البيت» / «الشغل». اسم العنوان.
  final String label;
  final String line;
  final String? city;
  final String? phone;
  final bool isDefault;

  String get summary => <String?>[line, city].whereType<String>().join('، ');
}

/// Payment method kind. نوع وسيلة الدفع.
enum SukoonCommercePaymentKind { card, wallet, cashOnDelivery, installments }

/// A selectable payment method. وسيلة دفع قابلة للاختيار.
@immutable
class SukoonCommercePaymentMethod {
  const SukoonCommercePaymentMethod({
    required this.id,
    required this.kind,
    required this.label,
    this.detail,
    this.badge,
  });

  final String id;
  final SukoonCommercePaymentKind kind;
  final String label;
  final String? detail;

  /// e.g. «بدون فوائد». شارة اختيارية.
  final String? badge;
}

/// Simulated catalogue + helpers so commerce surfaces work out of the box.
/// بيانات تجريبية جاهزة للعرض الفوري.
abstract final class SukoonCommerceSamples {
  static const List<SukoonCommerceVariant> shoeColors = <SukoonCommerceVariant>[
    SukoonCommerceVariant(
      id: 'sage',
      label: 'أخضر مريمي',
      swatch: Color(0xFF5B7268),
    ),
    SukoonCommerceVariant(id: 'sand', label: 'رملي', swatch: Color(0xFFD8C7A3)),
    SukoonCommerceVariant(id: 'ink', label: 'حبري', swatch: Color(0xFF17211D)),
    SukoonCommerceVariant(
      id: 'clay',
      label: 'طيني',
      swatch: Color(0xFFB57E24),
      priceDelta: 50,
    ),
  ];

  static const List<SukoonCommerceVariant> shoeSizes = <SukoonCommerceVariant>[
    SukoonCommerceVariant(id: '40', label: '٤٠'),
    SukoonCommerceVariant(id: '41', label: '٤١'),
    SukoonCommerceVariant(id: '42', label: '٤٢'),
    SukoonCommerceVariant(id: '43', label: '٤٣', inStock: false),
    SukoonCommerceVariant(id: '44', label: '٤٤'),
    SukoonCommerceVariant(id: '45', label: '٤٥'),
  ];

  static const SukoonCommerceProduct heroProduct = SukoonCommerceProduct(
    id: 'sukoon-runner',
    name: 'حذاء سكون رانر — إصدار البتلة',
    brand: 'سكون',
    price: 1899,
    originalPrice: 2499,
    rating: 4.7,
    reviewCount: 1284,
    soldCount: 5600,
    description:
        'نعل مرن يمتص الصدمات بخفة، وخامة تسمح بالتنفس طوال اليوم. '
        'مصمم للمشي الطويل في المدينة بهدوء وراحة.',
    gallerySeeds: <int>[0, 1, 2, 3],
    colors: shoeColors,
    sizes: shoeSizes,
    badges: <String>['الأكثر مبيعًا', 'شحن مجاني'],
    freeShipping: true,
    stockLeft: 7,
  );

  static const List<SukoonCommerceProduct> catalogue = <SukoonCommerceProduct>[
    heroProduct,
    SukoonCommerceProduct(
      id: 'seed-backpack',
      name: 'شنطة ظهر البذرة',
      brand: 'سكون',
      price: 1249,
      originalPrice: 1599,
      rating: 4.8,
      reviewCount: 642,
      soldCount: 2100,
      gallerySeeds: <int>[1, 2],
      badges: <String>['جديد'],
      freeShipping: true,
    ),
    SukoonCommerceProduct(
      id: 'calm-bottle',
      name: 'زجاجة هادئة ستانلس ٧٥٠ مل',
      brand: 'سكون',
      price: 449,
      rating: 4.6,
      reviewCount: 918,
      soldCount: 4300,
      gallerySeeds: <int>[2, 3],
    ),
    SukoonCommerceProduct(
      id: 'petal-hoodie',
      name: 'هودي البتلة القطني',
      brand: 'سكون',
      price: 899,
      originalPrice: 1199,
      rating: 4.5,
      reviewCount: 377,
      soldCount: 1500,
      gallerySeeds: <int>[3, 0],
      stockLeft: 12,
    ),
    SukoonCommerceProduct(
      id: 'desk-lamp',
      name: 'مصباح مكتب ضوء البذرة',
      brand: 'سكون',
      price: 749,
      rating: 4.9,
      reviewCount: 205,
      soldCount: 860,
      gallerySeeds: <int>[0, 2],
      badges: <String>['اختيار المحرر'],
    ),
    SukoonCommerceProduct(
      id: 'travel-pouch',
      name: 'محفظة سفر صغيرة',
      brand: 'سكون',
      price: 329,
      originalPrice: 429,
      rating: 4.4,
      reviewCount: 154,
      soldCount: 990,
      gallerySeeds: <int>[1, 3],
    ),
  ];

  static List<SukoonCommerceCartLine> get cart => <SukoonCommerceCartLine>[
    SukoonCommerceCartLine(
      product: heroProduct,
      color: shoeColors.first,
      size: shoeSizes[2],
      quantity: 1,
    ),
    SukoonCommerceCartLine(product: catalogue[2], quantity: 2),
  ];

  static const List<SukoonCommerceReview> reviews = <SukoonCommerceReview>[
    SukoonCommerceReview(
      id: 'r1',
      author: 'مريم أحمد',
      rating: 5,
      text: 'مريح جدًا في المشي الطويل، والمقاس مضبوط. التغليف كان جميل وهادي.',
      dateLabel: 'منذ ٣ أيام',
      helpfulCount: 42,
      photoSeeds: <int>[0, 2],
      verifiedPurchase: true,
      variantLabel: 'أخضر مريمي • ٤٢',
    ),
    SukoonCommerceReview(
      id: 'r2',
      author: 'كريم سامي',
      rating: 4,
      text:
          'خامة ممتازة وخفيف، بس كنت أتمنى ألوان أكتر. التوصيل وصل قبل معاده.',
      dateLabel: 'منذ أسبوع',
      helpfulCount: 18,
      photoSeeds: <int>[1],
      verifiedPurchase: true,
      variantLabel: 'رملي • ٤٤',
    ),
    SukoonCommerceReview(
      id: 'r3',
      author: 'نور الدين',
      rating: 5,
      text: 'ثاني مرة أشتريه. النعل ما بيهبطش مع الوقت زي غيره.',
      dateLabel: 'منذ أسبوعين',
      helpfulCount: 9,
      verifiedPurchase: true,
    ),
    SukoonCommerceReview(
      id: 'r4',
      author: 'هبة محمود',
      rating: 3,
      text: 'كويس عمومًا لكن المقاس صغير شوية، خد مقاس أكبر.',
      dateLabel: 'منذ شهر',
      helpfulCount: 27,
      photoSeeds: <int>[3, 1, 2],
    ),
  ];

  /// Star distribution 5→1 as fractions of total. توزيع النجوم.
  static const List<double> ratingDistribution = <double>[
    0.72,
    0.18,
    0.06,
    0.02,
    0.02,
  ];

  static const List<SukoonCommercePriceOffer> offers =
      <SukoonCommercePriceOffer>[
        SukoonCommercePriceOffer(
          seller: 'متجر سكون الرسمي',
          price: 1899,
          shipping: 0,
          deliveryLabel: 'غدًا',
          sellerRating: 4.9,
          isOfficial: true,
        ),
        SukoonCommercePriceOffer(
          seller: 'سوق المدينة',
          price: 1849,
          shipping: 60,
          deliveryLabel: 'خلال ٣ أيام',
          sellerRating: 4.6,
        ),
        SukoonCommercePriceOffer(
          seller: 'رياضة بلس',
          price: 1799,
          shipping: 85,
          deliveryLabel: 'خلال ٥ أيام',
          sellerRating: 4.3,
        ),
        SukoonCommercePriceOffer(
          seller: 'أوتليت النيل',
          price: 1699,
          shipping: 70,
          deliveryLabel: 'غير متاح حاليًا',
          sellerRating: 4.1,
          inStock: false,
        ),
      ];

  static const List<SukoonCommerceAddress> addresses = <SukoonCommerceAddress>[
    SukoonCommerceAddress(
      id: 'home',
      label: 'البيت',
      line: '١٢ شارع الهدوء، عمارة البتلة، شقة ٥',
      city: 'القاهرة — مدينة نصر',
      phone: '٠١٠٠١٢٣٤٥٦٧',
      isDefault: true,
    ),
    SukoonCommerceAddress(
      id: 'work',
      label: 'الشغل',
      line: 'برج الأعمال، الدور الثامن',
      city: 'القاهرة — التجمع الخامس',
      phone: '٠١٠٠١٢٣٤٥٦٧',
    ),
  ];

  static const List<SukoonCommercePaymentMethod> payments =
      <SukoonCommercePaymentMethod>[
        SukoonCommercePaymentMethod(
          id: 'card',
          kind: SukoonCommercePaymentKind.card,
          label: 'بطاقة بنكية',
          detail: 'فيزا •••• ٤٢٤٢',
        ),
        SukoonCommercePaymentMethod(
          id: 'wallet',
          kind: SukoonCommercePaymentKind.wallet,
          label: 'محفظة إلكترونية',
          detail: 'رصيدك يكفي للطلب',
        ),
        SukoonCommercePaymentMethod(
          id: 'installments',
          kind: SukoonCommercePaymentKind.installments,
          label: 'تقسيط على ٦ شهور',
          detail: 'بدون مقدم',
          badge: 'بدون فوائد',
        ),
        SukoonCommercePaymentMethod(
          id: 'cod',
          kind: SukoonCommercePaymentKind.cashOnDelivery,
          label: 'الدفع عند الاستلام',
          detail: 'كاش أو بطاقة عند الباب',
        ),
      ];

  static const List<SukoonCommerceOrderStep> orderSteps =
      <SukoonCommerceOrderStep>[
        SukoonCommerceOrderStep(
          stage: SukoonCommerceOrderStage.placed,
          timeLabel: '٩:١٥ ص',
          location: 'متجر سكون',
        ),
        SukoonCommerceOrderStep(
          stage: SukoonCommerceOrderStage.preparing,
          timeLabel: '١٠:٠٢ ص',
          location: 'مخزن مدينة نصر',
        ),
        SukoonCommerceOrderStep(
          stage: SukoonCommerceOrderStage.shipped,
          timeLabel: '١٢:٤٠ م',
          location: 'مركز توزيع القاهرة',
        ),
        SukoonCommerceOrderStep(
          stage: SukoonCommerceOrderStage.outForDelivery,
          location: 'قريب من عنوانك',
        ),
        SukoonCommerceOrderStep(stage: SukoonCommerceOrderStage.delivered),
      ];

  /// Simulated coupon book: SUKOON10 = 10% off, SEED200 = 200 off ≥1000.
  /// كوبونات تجريبية للتجربة الفورية.
  static SukoonCommerceCouponResult validateCoupon(
    String code,
    double subtotal,
  ) {
    final String normalized = code.trim().toUpperCase();
    switch (normalized) {
      case 'SUKOON10':
        return const SukoonCommerceCouponResult(
          status: SukoonCommerceCouponStatus.valid,
          code: 'SUKOON10',
          percentOff: 10,
          message: 'خصم ١٠٪ اتطبّق على طلبك',
        );
      case 'SEED200':
        if (subtotal < 1000) {
          return const SukoonCommerceCouponResult(
            status: SukoonCommerceCouponStatus.belowMinimum,
            code: 'SEED200',
            amountOff: 200,
            minimumSpend: 1000,
            message: 'الكوبون ده محتاج طلب بـ ١٬٠٠٠ ج.م على الأقل',
          );
        }
        return const SukoonCommerceCouponResult(
          status: SukoonCommerceCouponStatus.valid,
          code: 'SEED200',
          amountOff: 200,
          minimumSpend: 1000,
          message: 'خصم ٢٠٠ ج.م اتطبّق على طلبك',
        );
      default:
        return SukoonCommerceCouponResult(
          status: SukoonCommerceCouponStatus.invalid,
          code: normalized,
          message: 'الكوبون ده مش صالح أو انتهت مدته',
        );
    }
  }
}
