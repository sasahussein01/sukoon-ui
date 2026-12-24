// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 commerce — product experience: swipeable gallery with seed
// dots, colour/size variant pickers, quantity, a sticky buy bar, flash
// sale countdown and a price-comparison table. Arabic RTL first,
// petal corners, reduced-motion aware.
// تجربة صفحة المنتج: معرض، تنويعات، شريط شراء ثابت، عدّاد ومقارنة أسعار.

import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../divider.dart';
import '../../../filled_button.dart';
import '../../../icon_button.dart';
import '../../../icons.dart';
import '../../../theme.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';
import '../sukoon_life_common.dart';
import '../../../color_scheme.dart';
import 'sukoon_commerce_models.dart';

/// Swipeable product gallery with seed-dot indicators and badges.
/// معرض صور المنتج مع مؤشرات على شكل بذور.
class SukoonCommerceGallery extends StatefulWidget {
  const SukoonCommerceGallery({
    super.key,
    required this.product,
    this.height = 340,
    this.onPageChanged,
  });

  final SukoonCommerceProduct product;
  final double height;
  final ValueChanged<int>? onPageChanged;

  @override
  State<SukoonCommerceGallery> createState() => _SukoonCommerceGalleryState();
}

class _SukoonCommerceGalleryState extends State<SukoonCommerceGallery> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonCommerceProduct product = widget.product;
    final int count = product.galleryCount;
    return Semantics(
      label:
          'معرض صور ${product.name}، صورة ${SukoonLifeFormat.digits(_page + 1)} من ${SukoonLifeFormat.digits(count)}',
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: <Widget>[
            PageView.builder(
              controller: _controller,
              itemCount: count,
              onPageChanged: (int i) {
                setState(() => _page = i);
                widget.onPageChanged?.call(i);
              },
              itemBuilder: (BuildContext context, int i) {
                return Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: SukoonSpacing.xxs,
                  ),
                  child: SukoonLifeThumb(
                    image: product.images.isNotEmpty ? product.images[i] : null,
                    icon: product.galleryIcon,
                    seed: product.gallerySeeds.isEmpty
                        ? i
                        : product.gallerySeeds[i % product.gallerySeeds.length],
                    radius: SukoonRadius.xl,
                    semanticLabel: 'صورة ${SukoonLifeFormat.digits(i + 1)}',
                  ),
                );
              },
            ),
            if (product.badges.isNotEmpty)
              PositionedDirectional(
                top: SukoonSpacing.md,
                start: SukoonSpacing.md,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    for (final String badge in product.badges)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(bottom: 6),
                        child: Container(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: ShapeDecoration(
                            color: scheme.primary,
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            badge,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            PositionedDirectional(
              bottom: SukoonSpacing.md,
              start: 0,
              end: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  for (int i = 0; i < count; i++)
                    GestureDetector(
                      onTap: () => _controller.animateToPage(
                        i,
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : SukoonMotion.bloom,
                        curve: SukoonMotion.travelCurve,
                      ),
                      child: AnimatedContainer(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : SukoonMotion.quick,
                        margin: const EdgeInsetsDirectional.symmetric(
                          horizontal: 3,
                        ),
                        width: i == _page ? 22 : 8,
                        height: 8,
                        decoration: ShapeDecoration(
                          color: i == _page
                              ? scheme.primary
                              : scheme.surface.withValues(alpha: 0.75),
                          shape: const StadiumBorder(),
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

/// Colour swatch picker with a blooming selection ring. منتقي ألوان.
class SukoonCommerceColorPicker extends StatelessWidget {
  const SukoonCommerceColorPicker({
    super.key,
    required this.colors,
    required this.selected,
    required this.onChanged,
  });

  final List<SukoonCommerceVariant> colors;
  final SukoonCommerceVariant? selected;
  final ValueChanged<SukoonCommerceVariant> onChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              'اللون',
              style: theme.textTheme.titleSmall?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (selected != null) ...<Widget>[
              const SizedBox(width: SukoonSpacing.xs),
              Text(
                selected!.label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (selected!.priceDelta != 0)
                Text(
                  ' (+${SukoonLifeFormat.money(selected!.priceDelta)})',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ],
        ),
        const SizedBox(height: SukoonSpacing.sm),
        Wrap(
          spacing: SukoonSpacing.sm,
          runSpacing: SukoonSpacing.sm,
          children: <Widget>[
            for (final SukoonCommerceVariant color in colors)
              Semantics(
                button: true,
                selected: color == selected,
                enabled: color.inStock,
                label: 'لون ${color.label}${color.inStock ? '' : '، غير متاح'}',
                child: GestureDetector(
                  onTap: color.inStock ? () => onChanged(color) : null,
                  child: AnimatedContainer(
                    duration: reduced ? Duration.zero : SukoonMotion.quick,
                    curve: SukoonMotion.bloomCurve,
                    width: 46,
                    height: 46,
                    padding: const EdgeInsetsDirectional.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: color == selected
                            ? scheme.primary
                            : scheme.outlineVariant,
                        width: color == selected ? 2.5 : 1,
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        Container(
                          decoration: BoxDecoration(
                            color: color.swatch ?? scheme.surfaceContainerHigh,
                            shape: BoxShape.circle,
                          ),
                        ),
                        if (!color.inStock)
                          Icon(
                            Icons.block_rounded,
                            size: 20,
                            color: scheme.error.withValues(alpha: 0.8),
                          )
                        else if (color == selected)
                          const Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: SukoonColors.lightSurface,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Size / text variant picker. منتقي مقاسات.
class SukoonCommerceSizePicker extends StatelessWidget {
  const SukoonCommerceSizePicker({
    super.key,
    required this.sizes,
    required this.selected,
    required this.onChanged,
    this.title = 'المقاس',
    this.onSizeGuide,
  });

  final List<SukoonCommerceVariant> sizes;
  final SukoonCommerceVariant? selected;
  final ValueChanged<SukoonCommerceVariant> onChanged;
  final String title;
  final VoidCallback? onSizeGuide;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            if (onSizeGuide != null)
              Semantics(
                button: true,
                label: 'دليل المقاسات',
                child: GestureDetector(
                  onTap: onSizeGuide,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.straighten_rounded,
                        size: 15,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'دليل المقاسات',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: SukoonSpacing.sm),
        Wrap(
          spacing: SukoonSpacing.xs,
          runSpacing: SukoonSpacing.xs,
          children: <Widget>[
            for (final SukoonCommerceVariant size in sizes)
              Semantics(
                button: true,
                selected: size == selected,
                enabled: size.inStock,
                label:
                    '$title ${size.label}${size.inStock ? '' : '، نفد من المخزون'}',
                child: GestureDetector(
                  onTap: size.inStock ? () => onChanged(size) : null,
                  child: AnimatedContainer(
                    duration: reduced ? Duration.zero : SukoonMotion.quick,
                    curve: SukoonMotion.bloomCurve,
                    constraints: const BoxConstraints(minWidth: 54),
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: SukoonSpacing.sm,
                      vertical: SukoonSpacing.sm,
                    ),
                    decoration: ShapeDecoration(
                      color: size == selected
                          ? scheme.primary
                          : scheme.surfaceContainerLow,
                      shape: SukoonPetalBorder(
                        radius: SukoonRadius.sm,
                        seedRadius: 6,
                        side: BorderSide(
                          color: size == selected
                              ? scheme.primary
                              : scheme.outlineVariant,
                        ),
                      ),
                    ),
                    child: Text(
                      size.label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: !size.inStock
                            ? scheme.onSurfaceVariant.withValues(alpha: 0.45)
                            : size == selected
                            ? scheme.onPrimary
                            : scheme.onSurface,
                        fontWeight: FontWeight.w700,
                        decoration: size.inStock
                            ? null
                            : TextDecoration.lineThrough,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Flash-sale countdown with flip-ish digit boxes. عدّاد عرض خاطف.
class SukoonCommerceFlashSaleTimer extends StatefulWidget {
  const SukoonCommerceFlashSaleTimer({
    super.key,
    required this.endsAt,
    this.title = 'عرض خاطف ينتهي خلال',
    this.onFinished,
    this.now,
  });

  final DateTime endsAt;
  final String title;
  final VoidCallback? onFinished;

  /// Injectable clock for tests. ساعة قابلة للحقن للاختبارات.
  final DateTime Function()? now;

  @override
  State<SukoonCommerceFlashSaleTimer> createState() =>
      _SukoonCommerceFlashSaleTimerState();
}

class _SukoonCommerceFlashSaleTimerState
    extends State<SukoonCommerceFlashSaleTimer> {
  Timer? _timer;
  Duration _remaining = Duration.zero;
  bool _finishedFired = false;

  DateTime get _now => widget.now?.call() ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void didUpdateWidget(SukoonCommerceFlashSaleTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.endsAt != widget.endsAt) {
      _finishedFired = false;
      _tick();
    }
  }

  void _tick() {
    final Duration left = widget.endsAt.difference(_now);
    if (!mounted) {
      return;
    }
    setState(() => _remaining = left.isNegative ? Duration.zero : left);
    if (left <= Duration.zero && !_finishedFired) {
      _finishedFired = true;
      _timer?.cancel();
      widget.onFinished?.call();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    final int h = _remaining.inHours;
    final int m = _remaining.inMinutes.remainder(60);
    final int s = _remaining.inSeconds.remainder(60);
    Widget box(int value, String label) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            constraints: const BoxConstraints(minWidth: 46),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 8,
              vertical: 7,
            ),
            decoration: ShapeDecoration(
              color: scheme.onErrorContainer,
              shape: const SukoonPetalBorder(
                radius: SukoonRadius.sm,
                seedRadius: 6,
              ),
            ),
            child: AnimatedSwitcher(
              duration: reduced ? Duration.zero : SukoonMotion.quick,
              transitionBuilder: (Widget child, Animation<double> anim) =>
                  SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.45),
                      end: Offset.zero,
                    ).animate(anim),
                    child: FadeTransition(opacity: anim, child: child),
                  ),
              child: Text(
                SukoonLifeFormat.twoDigits(value),
                key: ValueKey<int>(value),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.errorContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onErrorContainer,
            ),
          ),
        ],
      );
    }

    Widget colon() => Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 16),
      child: Text(
        ':',
        style: theme.textTheme.titleMedium?.copyWith(
          color: scheme.onErrorContainer,
          fontWeight: FontWeight.w800,
        ),
      ),
    );

    return Semantics(
      label: '${widget.title} ${SukoonLifeFormat.clock(_remaining)}',
      child: Container(
        padding: const EdgeInsetsDirectional.all(SukoonSpacing.md),
        decoration: ShapeDecoration(
          color: scheme.errorContainer,
          shape: const SukoonPetalBorder(),
        ),
        child: Row(
          children: <Widget>[
            Icon(Icons.bolt_rounded, color: scheme.onErrorContainer, size: 26),
            const SizedBox(width: SukoonSpacing.sm),
            Expanded(
              child: Text(
                _remaining == Duration.zero ? 'انتهى العرض' : widget.title,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.onErrorContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            // Clock reads left-to-right even inside RTL.
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  box(h, 'ساعة'),
                  colon(),
                  box(m, 'دقيقة'),
                  colon(),
                  box(s, 'ثانية'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Price-comparison table across sellers, cheapest total highlighted.
/// جدول مقارنة أسعار بين البائعين.
class SukoonCommercePriceComparison extends StatelessWidget {
  const SukoonCommercePriceComparison({
    super.key,
    required this.offers,
    this.currency = 'ج.م',
    this.onSelectOffer,
  });

  final List<SukoonCommercePriceOffer> offers;
  final String currency;
  final ValueChanged<SukoonCommercePriceOffer>? onSelectOffer;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<SukoonCommercePriceOffer> sorted =
        List<SukoonCommercePriceOffer>.of(offers)..sort(
          (SukoonCommercePriceOffer a, SukoonCommercePriceOffer b) =>
              a.total.compareTo(b.total),
        );
    final double? bestTotal = sorted
        .where((SukoonCommercePriceOffer o) => o.inStock)
        .map((SukoonCommercePriceOffer o) => o.total)
        .fold<double?>(
          null,
          (double? a, double b) => a == null || b < a ? b : a,
        );
    return SukoonLifeCard(
      padding: const EdgeInsetsDirectional.all(SukoonSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SukoonLifeSectionTitle(
            title: 'مقارنة الأسعار',
            subtitle: 'السعر شامل الشحن',
          ),
          const SizedBox(height: SukoonSpacing.sm),
          for (int i = 0; i < sorted.length; i++) ...<Widget>[
            if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
            _offerRow(context, sorted[i], sorted[i].total == bestTotal),
          ],
        ],
      ),
    );
  }

  Widget _offerRow(
    BuildContext context,
    SukoonCommercePriceOffer offer,
    bool isBest,
  ) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Semantics(
      button: onSelectOffer != null && offer.inStock,
      label:
          '${offer.seller}، الإجمالي ${SukoonLifeFormat.money(offer.total, currency: currency)}${isBest ? '، الأرخص' : ''}${offer.inStock ? '' : '، غير متاح'}',
      child: GestureDetector(
        onTap: offer.inStock && onSelectOffer != null
            ? () => onSelectOffer!(offer)
            : null,
        child: Container(
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: SukoonSpacing.sm,
            horizontal: SukoonSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: isBest && offer.inStock
                ? scheme.primaryContainer.withValues(alpha: 0.55)
                : null,
            borderRadius: SukoonRadius.petalSmall,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            offer.seller,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: offer.inStock
                                  ? scheme.onSurface
                                  : scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (offer.isOfficial) ...<Widget>[
                          const SizedBox(width: 5),
                          Icon(
                            Icons.verified_rounded,
                            size: 15,
                            color: scheme.primary,
                          ),
                        ],
                        if (isBest && offer.inStock) ...<Widget>[
                          const SizedBox(width: 6),
                          SukoonLifeChip(
                            label: 'الأرخص',
                            selected: true,
                            filledColor: scheme.primary,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      <String>[
                        if (offer.deliveryLabel != null) offer.deliveryLabel!,
                        if (offer.sellerRating > 0)
                          'تقييم البائع ${SukoonLifeFormat.digits(offer.sellerRating.toStringAsFixed(1))}',
                        offer.shipping == 0
                            ? 'شحن مجاني'
                            : 'شحن ${SukoonLifeFormat.money(offer.shipping, currency: currency)}',
                      ].join(' • '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                SukoonLifeFormat.money(offer.total, currency: currency),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: offer.inStock
                      ? scheme.onSurface
                      : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                  decoration: offer.inStock ? null : TextDecoration.lineThrough,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sticky bottom buy bar: price, quantity summary and add-to-cart.
/// شريط شراء ثابت أسفل صفحة المنتج.
class SukoonCommerceStickyBuyBar extends StatelessWidget {
  const SukoonCommerceStickyBuyBar({
    super.key,
    required this.totalPrice,
    required this.onAddToCart,
    this.currency = 'ج.م',
    this.quantity = 1,
    this.onBuyNow,
    this.addLabel = 'أضف إلى السلة',
    this.enabled = true,
  });

  final double totalPrice;
  final VoidCallback? onAddToCart;
  final String currency;
  final int quantity;
  final VoidCallback? onBuyNow;
  final String addLabel;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        SukoonSpacing.md,
        SukoonSpacing.sm,
        SukoonSpacing.md,
        SukoonSpacing.sm + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                'الإجمالي',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                SukoonLifeFormat.money(totalPrice, currency: currency),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (quantity > 1)
                Text(
                  '× ${SukoonLifeFormat.digits(quantity)}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(width: SukoonSpacing.md),
          Expanded(
            child: FilledButton.icon(
              onPressed: enabled ? onAddToCart : null,
              icon: const Icon(Icons.shopping_bag_rounded),
              label: Text(addLabel),
            ),
          ),
          if (onBuyNow != null) ...<Widget>[
            const SizedBox(width: SukoonSpacing.xs),
            IconButton.filledTonal(
              onPressed: enabled ? onBuyNow : null,
              icon: const Icon(Icons.bolt_rounded),
              tooltip: 'اشترِ الآن',
            ),
          ],
        ],
      ),
    );
  }
}

/// Full product page: gallery, rating, price, variants, quantity,
/// description, optional flash timer + price comparison, sticky buy bar.
/// صفحة منتج كاملة جاهزة للاستخدام.
class SukoonCommerceProductPage extends StatefulWidget {
  const SukoonCommerceProductPage({
    super.key,
    required this.product,
    this.onAddToCart,
    this.onBuyNow,
    this.onToggleWishlist,
    this.initiallyWishlisted = false,
    this.flashSaleEndsAt,
    this.offers,
    this.onSelectOffer,
    this.onReviewsTap,
    this.footer,
  });

  final SukoonCommerceProduct product;

  /// Receives the built cart line. يستقبل سطر السلة الجاهز.
  final ValueChanged<SukoonCommerceCartLine>? onAddToCart;
  final ValueChanged<SukoonCommerceCartLine>? onBuyNow;
  final ValueChanged<bool>? onToggleWishlist;
  final bool initiallyWishlisted;
  final DateTime? flashSaleEndsAt;
  final List<SukoonCommercePriceOffer>? offers;
  final ValueChanged<SukoonCommercePriceOffer>? onSelectOffer;
  final VoidCallback? onReviewsTap;

  /// Extra content (reviews, related…) below the fold. محتوى إضافي.
  final Widget? footer;

  @override
  State<SukoonCommerceProductPage> createState() =>
      _SukoonCommerceProductPageState();
}

class _SukoonCommerceProductPageState extends State<SukoonCommerceProductPage> {
  SukoonCommerceVariant? _color;
  SukoonCommerceVariant? _size;
  int _quantity = 1;
  bool _wishlisted = false;
  bool _showVariantHint = false;

  @override
  void initState() {
    super.initState();
    _wishlisted = widget.initiallyWishlisted;
    for (final SukoonCommerceVariant c in widget.product.colors) {
      if (c.inStock) {
        _color = c;
        break;
      }
    }
  }

  SukoonCommerceCartLine get _line => SukoonCommerceCartLine(
    product: widget.product,
    color: _color,
    size: _size,
    quantity: _quantity,
  );

  bool get _needsSize => widget.product.sizes.isNotEmpty && _size == null;

  void _submit(ValueChanged<SukoonCommerceCartLine>? callback) {
    if (_needsSize) {
      setState(() => _showVariantHint = true);
      return;
    }
    callback?.call(_line);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonCommerceProduct product = widget.product;
    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              SukoonSpacing.md,
              SukoonSpacing.md,
              SukoonSpacing.md,
              SukoonSpacing.xl,
            ),
            children: <Widget>[
              Stack(
                children: <Widget>[
                  SukoonCommerceGallery(product: product),
                  PositionedDirectional(
                    top: SukoonSpacing.sm,
                    end: SukoonSpacing.sm,
                    child: Semantics(
                      button: true,
                      label: _wishlisted
                          ? 'إزالة من المفضلة'
                          : 'إضافة إلى المفضلة',
                      child: IconButton.filledTonal(
                        onPressed: () {
                          setState(() => _wishlisted = !_wishlisted);
                          widget.onToggleWishlist?.call(_wishlisted);
                        },
                        icon: Icon(
                          _wishlisted
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: _wishlisted ? scheme.error : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: SukoonSpacing.md),
              if (product.brand != null)
                Text(
                  product.brand!,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              Text(
                product.name,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: SukoonSpacing.xs),
              GestureDetector(
                onTap: widget.onReviewsTap,
                child: Row(
                  children: <Widget>[
                    SukoonLifeStarRating(rating: product.rating),
                    const SizedBox(width: SukoonSpacing.xs),
                    Flexible(
                      child: Text(
                        '${SukoonLifeFormat.digits(product.rating.toStringAsFixed(1))} (${SukoonLifeFormat.compactCount(product.reviewCount)} تقييم)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (product.soldCount > 0) ...<Widget>[
                      const SizedBox(width: SukoonSpacing.sm),
                      const SukoonSeedDot(size: 6),
                      const SizedBox(width: SukoonSpacing.xs),
                      Flexible(
                        child: Text(
                          'بيع ${SukoonLifeFormat.compactCount(product.soldCount)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: SukoonSpacing.sm),
              SukoonLifePrice(
                amount: _line.unitPrice,
                originalAmount: product.originalPrice,
                currency: product.currency,
                large: true,
              ),
              if (product.stockLeft != null &&
                  product.stockLeft! <= 10) ...<Widget>[
                const SizedBox(height: SukoonSpacing.xs),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.local_fire_department_rounded,
                      size: 16,
                      color: scheme.error,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'باقي ${SukoonLifeFormat.digits(product.stockLeft)} قطع بس',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.error,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
              if (widget.flashSaleEndsAt != null) ...<Widget>[
                const SizedBox(height: SukoonSpacing.md),
                SukoonCommerceFlashSaleTimer(endsAt: widget.flashSaleEndsAt!),
              ],
              if (product.colors.isNotEmpty) ...<Widget>[
                const SizedBox(height: SukoonSpacing.lg),
                SukoonCommerceColorPicker(
                  colors: product.colors,
                  selected: _color,
                  onChanged: (SukoonCommerceVariant c) =>
                      setState(() => _color = c),
                ),
              ],
              if (product.sizes.isNotEmpty) ...<Widget>[
                const SizedBox(height: SukoonSpacing.lg),
                SukoonCommerceSizePicker(
                  sizes: product.sizes,
                  selected: _size,
                  onChanged: (SukoonCommerceVariant s) => setState(() {
                    _size = s;
                    _showVariantHint = false;
                  }),
                ),
                if (_showVariantHint) ...<Widget>[
                  const SizedBox(height: SukoonSpacing.xs),
                  Text(
                    'اختار المقاس الأول عشان نكمّل',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
              const SizedBox(height: SukoonSpacing.lg),
              Row(
                children: <Widget>[
                  Text(
                    'الكمية',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  SukoonLifeQtyStepper(
                    quantity: _quantity,
                    onChanged: (int q) => setState(() => _quantity = q),
                  ),
                ],
              ),
              if (product.description != null) ...<Widget>[
                const SizedBox(height: SukoonSpacing.lg),
                const SukoonLifeSectionTitle(title: 'عن المنتج'),
                const SizedBox(height: SukoonSpacing.xs),
                Text(
                  product.description!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.6,
                  ),
                ),
              ],
              const SizedBox(height: SukoonSpacing.md),
              Wrap(
                spacing: SukoonSpacing.xs,
                runSpacing: SukoonSpacing.xs,
                children: <Widget>[
                  if (product.freeShipping)
                    const SukoonLifeChip(
                      label: 'شحن مجاني',
                      icon: Icons.local_shipping_rounded,
                    ),
                  const SukoonLifeChip(
                    label: 'إرجاع خلال ١٤ يوم',
                    icon: Icons.assignment_return_rounded,
                  ),
                  const SukoonLifeChip(
                    label: 'دفع آمن',
                    icon: Icons.lock_rounded,
                  ),
                ],
              ),
              if (widget.offers != null &&
                  widget.offers!.isNotEmpty) ...<Widget>[
                const SizedBox(height: SukoonSpacing.lg),
                SukoonCommercePriceComparison(
                  offers: widget.offers!,
                  currency: product.currency,
                  onSelectOffer: widget.onSelectOffer,
                ),
              ],
              if (widget.footer != null) ...<Widget>[
                const SizedBox(height: SukoonSpacing.lg),
                widget.footer!,
              ],
            ],
          ),
        ),
        SukoonCommerceStickyBuyBar(
          totalPrice: _line.total,
          quantity: _quantity,
          currency: product.currency,
          onAddToCart: () => _submit(widget.onAddToCart),
          onBuyNow: widget.onBuyNow == null
              ? null
              : () => _submit(widget.onBuyNow),
        ),
      ],
    );
  }
}

/// Compact product card for grids / wishlist / related rails.
/// بطاقة منتج مختصرة للشبكات والمفضلة.
class SukoonCommerceProductCard extends StatelessWidget {
  const SukoonCommerceProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onAddToCart,
    this.onToggleWishlist,
    this.wishlisted = false,
  });

  final SukoonCommerceProduct product;
  final VoidCallback? onTap;
  final VoidCallback? onAddToCart;
  final ValueChanged<bool>? onToggleWishlist;
  final bool wishlisted;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return SukoonLifeCard(
      padding: const EdgeInsetsDirectional.all(SukoonSpacing.sm),
      onTap: onTap,
      semanticLabel: product.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Stack(
            children: <Widget>[
              AspectRatio(
                aspectRatio: 1.3,
                child: SukoonLifeThumb(
                  image: product.images.isNotEmpty
                      ? product.images.first
                      : null,
                  icon: product.galleryIcon,
                  seed: product.gallerySeeds.isEmpty
                      ? 0
                      : product.gallerySeeds.first,
                ),
              ),
              if (onToggleWishlist != null)
                PositionedDirectional(
                  top: 6,
                  end: 6,
                  child: Semantics(
                    button: true,
                    label: wishlisted
                        ? 'إزالة ${product.name} من المفضلة'
                        : 'إضافة ${product.name} إلى المفضلة',
                    child: GestureDetector(
                      onTap: () => onToggleWishlist!(!wishlisted),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: scheme.surface.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          wishlisted
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 18,
                          color: wishlisted ? scheme.error : scheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              if (product.discountPercent != null)
                PositionedDirectional(
                  bottom: 6,
                  start: 6,
                  child: Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: ShapeDecoration(
                      color: scheme.error,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      '-${SukoonLifeFormat.digits(product.discountPercent)}٪',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onError,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          Text(
            product.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Row(
            children: <Widget>[
              Icon(Icons.star_rounded, size: 14, color: scheme.tertiary),
              const SizedBox(width: 3),
              Text(
                '${SukoonLifeFormat.digits(product.rating.toStringAsFixed(1))} (${SukoonLifeFormat.compactCount(product.reviewCount)})',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.xs),
          Row(
            children: <Widget>[
              Expanded(
                child: SukoonLifePrice(
                  amount: product.price,
                  originalAmount: product.originalPrice,
                  currency: product.currency,
                ),
              ),
              if (onAddToCart != null)
                Semantics(
                  button: true,
                  label: 'أضف ${product.name} إلى السلة',
                  child: GestureDetector(
                    onTap: onAddToCart,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add_shopping_cart_rounded,
                        size: 19,
                        color: scheme.onPrimary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
