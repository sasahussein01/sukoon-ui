// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 food — restaurant cards, menu with category rail, dish
// customizer sheet (extras, spice level, quantity, live total),
// painted delivery-tracking route with courier marker and ETA steps,
// rating summary and a floating cart bar. Arabic RTL first.
// وحدة الأكل: مطاعم وقوائم وتخصيص أطباق وتتبّع توصيل مرسوم.

import 'package:flutter/widgets.dart';

import '../../../bottom_sheet.dart';
import '../../../filled_button.dart';
import '../../../icons.dart';
import '../../../theme.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';
import '../sukoon_life_common.dart';
import '../../../color_scheme.dart';

/// A restaurant. مطعم.
@immutable
class SukoonFoodRestaurant {
  const SukoonFoodRestaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    this.rating = 0,
    this.reviewCount = 0,
    this.deliveryMinutes = 30,
    this.deliveryFee = 0,
    this.minOrder = 0,
    this.distanceKm,
    this.image,
    this.imageSeed = 0,
    this.offer,
    this.isOpen = true,
    this.currency = 'ج.م',
  });

  final String id;
  final String name;
  final String cuisine;
  final double rating;
  final int reviewCount;
  final int deliveryMinutes;
  final double deliveryFee;
  final double minOrder;
  final double? distanceKm;
  final ImageProvider? image;
  final int imageSeed;

  /// e.g. «خصم ٢٥٪». عرض ترويجي.
  final String? offer;
  final bool isOpen;
  final String currency;
}

/// A dish extra (checkbox option). إضافة اختيارية للطبق.
@immutable
class SukoonFoodExtra {
  const SukoonFoodExtra({
    required this.id,
    required this.label,
    this.price = 0,
    this.selectedByDefault = false,
  });

  final String id;
  final String label;
  final double price;
  final bool selectedByDefault;
}

/// Spice level. مستوى الحار.
enum SukoonFoodSpice {
  none('بدون حار', 0),
  mild('خفيف', 1),
  medium('متوسط', 2),
  hot('حار', 3),
  extraHot('نار', 4);

  const SukoonFoodSpice(this.label, this.flames);

  final String label;
  final int flames;
}

/// A menu dish. طبق في القائمة.
@immutable
class SukoonFoodDish {
  const SukoonFoodDish({
    required this.id,
    required this.name,
    required this.price,
    this.description,
    this.category = 'الأطباق الرئيسية',
    this.image,
    this.imageSeed = 0,
    this.rating = 0,
    this.calories,
    this.isPopular = false,
    this.isVegetarian = false,
    this.spice = SukoonFoodSpice.none,
    this.extras = const <SukoonFoodExtra>[],
    this.currency = 'ج.م',
  });

  final String id;
  final String name;
  final double price;
  final String? description;
  final String category;
  final ImageProvider? image;
  final int imageSeed;
  final double rating;
  final int? calories;
  final bool isPopular;
  final bool isVegetarian;
  final SukoonFoodSpice spice;
  final List<SukoonFoodExtra> extras;
  final String currency;
}

/// A configured dish ready for the food cart. طبق مهيّأ للسلة.
@immutable
class SukoonFoodCartLine {
  const SukoonFoodCartLine({
    required this.dish,
    this.extras = const <SukoonFoodExtra>[],
    this.spice = SukoonFoodSpice.none,
    this.quantity = 1,
    this.note,
  });

  final SukoonFoodDish dish;
  final List<SukoonFoodExtra> extras;
  final SukoonFoodSpice spice;
  final int quantity;
  final String? note;

  double get unitPrice =>
      dish.price +
      extras.fold<double>(0, (double a, SukoonFoodExtra e) => a + e.price);

  double get total => unitPrice * quantity;

  String get summary => <String>[
    if (spice != SukoonFoodSpice.none) spice.label,
    for (final SukoonFoodExtra e in extras) e.label,
    if (note != null && note!.isNotEmpty) note!,
  ].join(' • ');
}

/// Restaurant card with cover, rating, ETA and offer badge.
/// بطاقة مطعم مع غلاف وتقييم ووقت توصيل.
class SukoonFoodRestaurantCard extends StatelessWidget {
  const SukoonFoodRestaurantCard({
    super.key,
    required this.restaurant,
    this.onTap,
    this.compact = false,
  });

  final SukoonFoodRestaurant restaurant;
  final VoidCallback? onTap;

  /// Horizontal compact row instead of the cover card. صف مختصر أفقي.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonFoodRestaurant r = restaurant;
    Widget meta() {
      return Wrap(
        spacing: SukoonSpacing.sm,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.star_rounded, size: 15, color: scheme.tertiary),
              const SizedBox(width: 3),
              Text(
                '${SukoonLifeFormat.digits(r.rating.toStringAsFixed(1))} (${SukoonLifeFormat.compactCount(r.reviewCount)})',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.schedule_rounded,
                size: 15,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 3),
              Text(
                '${SukoonLifeFormat.digits(r.deliveryMinutes)}-${SukoonLifeFormat.digits(r.deliveryMinutes + 10)} دقيقة',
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
                Icons.delivery_dining_rounded,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 3),
              Text(
                r.deliveryFee == 0
                    ? 'توصيل مجاني'
                    : SukoonLifeFormat.money(
                        r.deliveryFee,
                        currency: r.currency,
                      ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: r.deliveryFee == 0
                      ? scheme.primary
                      : scheme.onSurfaceVariant,
                  fontWeight: r.deliveryFee == 0
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
            ],
          ),
          if (r.distanceKm != null)
            Text(
              '${SukoonLifeFormat.digits(r.distanceKm!.toStringAsFixed(1))} كم',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
        ],
      );
    }

    if (compact) {
      return SukoonLifeCard(
        padding: const EdgeInsetsDirectional.all(SukoonSpacing.sm),
        onTap: r.isOpen ? onTap : null,
        semanticLabel: r.name,
        child: Row(
          children: <Widget>[
            SukoonLifeThumb(
              width: 72,
              height: 72,
              image: r.image,
              icon: Icons.restaurant_rounded,
              seed: r.imageSeed,
            ),
            const SizedBox(width: SukoonSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    r.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    r.cuisine,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  meta(),
                ],
              ),
            ),
            if (!r.isOpen)
              const SukoonLifeChip(
                label: 'مغلق',
                icon: Icons.lock_clock_rounded,
              ),
          ],
        ),
      );
    }
    return SukoonLifeCard(
      padding: EdgeInsetsDirectional.zero,
      onTap: r.isOpen ? onTap : null,
      semanticLabel:
          '${r.name}، ${r.cuisine}${r.isOpen ? '' : '، مغلق حاليًا'}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Stack(
            children: <Widget>[
              AspectRatio(
                aspectRatio: 2.1,
                child: SukoonLifeThumb(
                  image: r.image,
                  icon: Icons.restaurant_rounded,
                  seed: r.imageSeed,
                  radius: SukoonRadius.lg,
                ),
              ),
              if (r.offer != null)
                PositionedDirectional(
                  bottom: SukoonSpacing.sm,
                  start: SukoonSpacing.sm,
                  child: Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: ShapeDecoration(
                      color: scheme.error,
                      shape: const StadiumBorder(),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.local_offer_rounded,
                          size: 13,
                          color: scheme.onError,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          r.offer!,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onError,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (!r.isOpen)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: scheme.scrim.withValues(alpha: 0.45),
                      borderRadius: SukoonRadius.petal,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'مغلق حاليًا — يفتح ١١ صباحًا',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.surface,
                        fontWeight: FontWeight.w800,
                      ),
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
                        r.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (r.minOrder > 0)
                      Text(
                        'حد أدنى ${SukoonLifeFormat.money(r.minOrder, currency: r.currency)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                Text(
                  r.cuisine,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: SukoonSpacing.xs),
                meta(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One dish row with add button / in-cart quantity. صف طبق واحد.
class SukoonFoodDishTile extends StatelessWidget {
  const SukoonFoodDishTile({
    super.key,
    required this.dish,
    this.quantityInCart = 0,
    this.onTap,
    this.onAdd,
    this.onRemove,
  });

  final SukoonFoodDish dish;
  final int quantityInCart;
  final VoidCallback? onTap;
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return SukoonLifeCard(
      padding: const EdgeInsetsDirectional.all(SukoonSpacing.sm),
      onTap: onTap,
      semanticLabel: dish.name,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        dish.name,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (dish.isVegetarian) ...<Widget>[
                      const SizedBox(width: 5),
                      Icon(Icons.eco_rounded, size: 16, color: scheme.primary),
                    ],
                    if (dish.spice.flames > 0) ...<Widget>[
                      const SizedBox(width: 3),
                      for (int i = 0; i < dish.spice.flames; i++)
                        Icon(
                          Icons.local_fire_department_rounded,
                          size: 13,
                          color: scheme.error,
                        ),
                    ],
                  ],
                ),
                if (dish.isPopular)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(top: 3),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.trending_up_rounded,
                          size: 14,
                          color: scheme.tertiary,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'الأكثر طلبًا',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.tertiary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (dish.description != null) ...<Widget>[
                  const SizedBox(height: 3),
                  Text(
                    dish.description!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ],
                const SizedBox(height: SukoonSpacing.xs),
                Row(
                  children: <Widget>[
                    SukoonLifePrice(
                      amount: dish.price,
                      currency: dish.currency,
                    ),
                    if (dish.calories != null) ...<Widget>[
                      const SizedBox(width: SukoonSpacing.sm),
                      Text(
                        '${SukoonLifeFormat.digits(dish.calories)} سعرة',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (dish.rating > 0) ...<Widget>[
                      const SizedBox(width: SukoonSpacing.sm),
                      Icon(
                        Icons.star_rounded,
                        size: 13,
                        color: scheme.tertiary,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        SukoonLifeFormat.digits(dish.rating.toStringAsFixed(1)),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: SukoonSpacing.sm),
          Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              SukoonLifeThumb(
                width: 92,
                height: 92,
                image: dish.image,
                icon: Icons.lunch_dining_rounded,
                seed: dish.imageSeed,
                semanticLabel: dish.name,
              ),
              PositionedDirectional(
                bottom: -12,
                start: -12,
                end: -12,
                child: Center(
                  child: quantityInCart == 0
                      ? Semantics(
                          button: true,
                          label: 'إضافة ${dish.name}',
                          child: GestureDetector(
                            onTap: onAdd ?? onTap,
                            child: Container(
                              padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: SukoonSpacing.sm,
                                vertical: 6,
                              ),
                              decoration: ShapeDecoration(
                                color: scheme.primary,
                                shape: const StadiumBorder(),
                                shadows: <BoxShadow>[
                                  BoxShadow(
                                    color: scheme.shadow.withValues(
                                      alpha: 0.18,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    Icons.add_rounded,
                                    size: 16,
                                    color: scheme.onPrimary,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    'أضف',
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: scheme.onPrimary,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : SukoonLifeQtyStepper(
                          quantity: quantityInCart,
                          compact: true,
                          min: 0,
                          semanticLabel: 'كمية ${dish.name}',
                          onChanged: (int q) {
                            if (q > quantityInCart) {
                              onAdd?.call();
                            } else {
                              onRemove?.call();
                            }
                          },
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

/// Menu view: sticky category rail + grouped dish list. قائمة المطعم.
class SukoonFoodMenuView extends StatefulWidget {
  const SukoonFoodMenuView({
    super.key,
    required this.dishes,
    this.quantities = const <String, int>{},
    this.onDishTap,
    this.onAddDish,
    this.onRemoveDish,
  });

  final List<SukoonFoodDish> dishes;

  /// dishId → quantity in cart. كمية كل طبق في السلة.
  final Map<String, int> quantities;
  final ValueChanged<SukoonFoodDish>? onDishTap;
  final ValueChanged<SukoonFoodDish>? onAddDish;
  final ValueChanged<SukoonFoodDish>? onRemoveDish;

  @override
  State<SukoonFoodMenuView> createState() => _SukoonFoodMenuViewState();
}

class _SukoonFoodMenuViewState extends State<SukoonFoodMenuView> {
  String? _selectedCategory;

  List<String> get _categories {
    final List<String> seen = <String>[];
    for (final SukoonFoodDish dish in widget.dishes) {
      if (!seen.contains(dish.category)) {
        seen.add(dish.category);
      }
    }
    return seen;
  }

  @override
  Widget build(BuildContext context) {
    final List<String> categories = _categories;
    final String active =
        _selectedCategory ?? (categories.isEmpty ? '' : categories.first);
    final List<SukoonFoodDish> visible = widget.dishes
        .where((SukoonFoodDish d) => d.category == active)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: SukoonSpacing.md,
            ),
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: SukoonSpacing.xs),
            itemBuilder: (BuildContext context, int i) {
              final String category = categories[i];
              return Center(
                child: SukoonLifeChip(
                  label: category,
                  selected: category == active,
                  onTap: () => setState(() => _selectedCategory = category),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: SukoonSpacing.sm),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: SukoonSpacing.md,
          ),
          child: SukoonLifeSectionTitle(
            title: active,
            subtitle: '${SukoonLifeFormat.digits(visible.length)} طبق',
          ),
        ),
        const SizedBox(height: SukoonSpacing.sm),
        for (final SukoonFoodDish dish in visible)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              SukoonSpacing.md,
              0,
              SukoonSpacing.md,
              SukoonSpacing.md,
            ),
            child: SukoonFoodDishTile(
              dish: dish,
              quantityInCart: widget.quantities[dish.id] ?? 0,
              onTap: widget.onDishTap == null
                  ? null
                  : () => widget.onDishTap!(dish),
              onAdd: widget.onAddDish == null
                  ? null
                  : () => widget.onAddDish!(dish),
              onRemove: widget.onRemoveDish == null
                  ? null
                  : () => widget.onRemoveDish!(dish),
            ),
          ),
      ],
    );
  }
}

/// Dish customizer sheet: extras checkboxes, spice level, quantity and
/// a live total on the add button. ورقة تخصيص الطبق.
class SukoonFoodDishCustomizer extends StatefulWidget {
  const SukoonFoodDishCustomizer({
    super.key,
    required this.dish,
    required this.onAdd,
  });

  final SukoonFoodDish dish;
  final ValueChanged<SukoonFoodCartLine> onAdd;

  /// Shows the customizer as a modal sheet. يعرض المخصّص كورقة سفلية.
  static Future<SukoonFoodCartLine?> show(
    BuildContext context,
    SukoonFoodDish dish,
  ) {
    return showModalBottomSheet<SukoonFoodCartLine>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: SukoonFoodDishCustomizer(
            dish: dish,
            onAdd: (SukoonFoodCartLine line) =>
                Navigator.of(sheetContext).pop(line),
          ),
        );
      },
    );
  }

  @override
  State<SukoonFoodDishCustomizer> createState() =>
      _SukoonFoodDishCustomizerState();
}

class _SukoonFoodDishCustomizerState extends State<SukoonFoodDishCustomizer> {
  late final Set<String> _selectedExtras;
  late SukoonFoodSpice _spice;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _selectedExtras = <String>{
      for (final SukoonFoodExtra e in widget.dish.extras)
        if (e.selectedByDefault) e.id,
    };
    _spice = widget.dish.spice;
  }

  SukoonFoodCartLine get _line => SukoonFoodCartLine(
    dish: widget.dish,
    extras: <SukoonFoodExtra>[
      for (final SukoonFoodExtra e in widget.dish.extras)
        if (_selectedExtras.contains(e.id)) e,
    ],
    spice: _spice,
    quantity: _quantity,
  );

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonFoodDish dish = widget.dish;
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        SukoonSpacing.lg,
        SukoonSpacing.sm,
        SukoonSpacing.lg,
        SukoonSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Center(
            child: Container(
              width: 42,
              height: 5,
              decoration: ShapeDecoration(
                color: scheme.surfaceContainerHighest,
                shape: const StadiumBorder(),
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SukoonLifeThumb(
                width: 84,
                height: 84,
                image: dish.image,
                icon: Icons.lunch_dining_rounded,
                seed: dish.imageSeed,
              ),
              const SizedBox(width: SukoonSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      dish.name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (dish.description != null)
                      Text(
                        dish.description!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                    const SizedBox(height: 4),
                    SukoonLifePrice(
                      amount: dish.price,
                      currency: dish.currency,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (dish.extras.isNotEmpty) ...<Widget>[
            const SizedBox(height: SukoonSpacing.lg),
            const SukoonLifeSectionTitle(
              title: 'إضافات',
              subtitle: 'اختار اللي يعجبك',
            ),
            const SizedBox(height: SukoonSpacing.sm),
            for (final SukoonFoodExtra extra in dish.extras) ...<Widget>[
              Semantics(
                button: true,
                selected: _selectedExtras.contains(extra.id),
                label:
                    '${extra.label}${extra.price > 0 ? '، بزيادة ${SukoonLifeFormat.money(extra.price, currency: dish.currency)}' : '، مجانًا'}',
                child: GestureDetector(
                  onTap: () => setState(() {
                    if (_selectedExtras.contains(extra.id)) {
                      _selectedExtras.remove(extra.id);
                    } else {
                      _selectedExtras.add(extra.id);
                    }
                  }),
                  child: AnimatedContainer(
                    duration: reduced ? Duration.zero : SukoonMotion.quick,
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: SukoonSpacing.md,
                      vertical: SukoonSpacing.sm,
                    ),
                    decoration: ShapeDecoration(
                      color: _selectedExtras.contains(extra.id)
                          ? scheme.primaryContainer.withValues(alpha: 0.6)
                          : scheme.surfaceContainerLow,
                      shape: SukoonPetalBorder(
                        radius: SukoonRadius.md,
                        seedRadius: 8,
                        side: BorderSide(
                          color: _selectedExtras.contains(extra.id)
                              ? scheme.primary
                              : scheme.outlineVariant,
                        ),
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        AnimatedContainer(
                          duration: reduced
                              ? Duration.zero
                              : SukoonMotion.quick,
                          width: 24,
                          height: 24,
                          decoration: ShapeDecoration(
                            color: _selectedExtras.contains(extra.id)
                                ? scheme.primary
                                : scheme.surfaceContainerLowest,
                            shape: SukoonPetalBorder(
                              radius: 8,
                              seedRadius: 4,
                              side: BorderSide(
                                color: _selectedExtras.contains(extra.id)
                                    ? scheme.primary
                                    : scheme.outline,
                              ),
                            ),
                          ),
                          child: _selectedExtras.contains(extra.id)
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: scheme.onPrimary,
                                )
                              : null,
                        ),
                        const SizedBox(width: SukoonSpacing.sm),
                        Expanded(
                          child: Text(
                            extra.label,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          extra.price == 0
                              ? 'مجانًا'
                              : '+${SukoonLifeFormat.money(extra.price, currency: dish.currency)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: extra.price == 0
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: SukoonSpacing.xs),
            ],
          ],
          const SizedBox(height: SukoonSpacing.lg),
          const SukoonLifeSectionTitle(title: 'مستوى الحار'),
          const SizedBox(height: SukoonSpacing.sm),
          Wrap(
            spacing: SukoonSpacing.xs,
            runSpacing: SukoonSpacing.xs,
            children: <Widget>[
              for (final SukoonFoodSpice spice in SukoonFoodSpice.values)
                Semantics(
                  button: true,
                  selected: spice == _spice,
                  label: 'حار: ${spice.label}',
                  child: GestureDetector(
                    onTap: () => setState(() => _spice = spice),
                    child: AnimatedContainer(
                      duration: reduced ? Duration.zero : SukoonMotion.quick,
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: SukoonSpacing.sm,
                        vertical: SukoonSpacing.xs,
                      ),
                      decoration: ShapeDecoration(
                        color: spice == _spice
                            ? scheme.errorContainer
                            : scheme.surfaceContainerLow,
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: spice == _spice
                                ? scheme.error
                                : scheme.outlineVariant,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (spice.flames > 0) ...<Widget>[
                            for (int i = 0; i < spice.flames; i++)
                              Icon(
                                Icons.local_fire_department_rounded,
                                size: 13,
                                color: scheme.error,
                              ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            spice.label,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: spice == _spice
                                  ? scheme.onErrorContainer
                                  : scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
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
                semanticLabel: 'كمية ${dish.name}',
                onChanged: (int q) => setState(() => _quantity = q),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => widget.onAdd(_line),
              icon: const Icon(Icons.shopping_bag_rounded),
              label: Text(
                'أضف إلى السلة • ${SukoonLifeFormat.money(_line.total, currency: dish.currency)}',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Floating cart bar that blooms in when the cart has items.
/// شريط سلة عائم يظهر عند وجود أطباق.
class SukoonFoodFloatingCartBar extends StatelessWidget {
  const SukoonFoodFloatingCartBar({
    super.key,
    required this.itemCount,
    required this.total,
    required this.onTap,
    this.currency = 'ج.م',
    this.restaurantName,
  });

  final int itemCount;
  final double total;
  final VoidCallback? onTap;
  final String currency;
  final String? restaurantName;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return AnimatedSlide(
      offset: itemCount > 0 ? Offset.zero : const Offset(0, 1.6),
      duration: reduced ? Duration.zero : SukoonMotion.bloom,
      curve: SukoonMotion.bloomCurve,
      child: AnimatedOpacity(
        opacity: itemCount > 0 ? 1 : 0,
        duration: reduced ? Duration.zero : SukoonMotion.quick,
        child: Semantics(
          button: true,
          label:
              'عرض السلة، ${SukoonLifeFormat.digits(itemCount)} طبق، ${SukoonLifeFormat.money(total, currency: currency)}',
          child: GestureDetector(
            onTap: itemCount > 0 ? onTap : null,
            child: Container(
              margin: const EdgeInsetsDirectional.all(SukoonSpacing.md),
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: SukoonSpacing.lg,
                vertical: SukoonSpacing.md,
              ),
              decoration: ShapeDecoration(
                color: scheme.primary,
                shape: const SukoonPetalBorder(),
                shadows: <BoxShadow>[
                  BoxShadow(
                    color: scheme.shadow.withValues(alpha: 0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: <Widget>[
                  Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      Icon(
                        Icons.shopping_bag_rounded,
                        color: scheme.onPrimary,
                        size: 26,
                      ),
                      PositionedDirectional(
                        top: -7,
                        end: -9,
                        child: Container(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.tertiary,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            SukoonLifeFormat.digits(itemCount),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onTertiary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: SukoonSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          'عرض السلة',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: scheme.onPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (restaurantName != null)
                          Text(
                            restaurantName!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onPrimary.withValues(alpha: 0.85),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    SukoonLifeFormat.money(total, currency: currency),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: scheme.onPrimary,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Restaurant rating summary with aspect bars. ملخص تقييم المطعم.
class SukoonFoodRatingSummary extends StatelessWidget {
  const SukoonFoodRatingSummary({
    super.key,
    required this.rating,
    required this.reviewCount,
    this.aspects = const <String, double>{
      'جودة الأكل': 4.8,
      'سرعة التوصيل': 4.5,
      'التغليف': 4.7,
      'القيمة مقابل السعر': 4.4,
    },
  });

  final double rating;
  final int reviewCount;

  /// Aspect label → score (0..5). جوانب التقييم ودرجاتها.
  final Map<String, double> aspects;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return SukoonLifeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                SukoonLifeFormat.digits(rating.toStringAsFixed(1)),
                style: theme.textTheme.displaySmall?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SukoonLifeStarRating(rating: rating),
                    Text(
                      '${SukoonLifeFormat.compactCount(reviewCount)} تقييم من عملاء حقيقيين',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.md),
          for (final MapEntry<String, double> aspect
              in aspects.entries) ...<Widget>[
            Row(
              children: <Widget>[
                SizedBox(
                  width: 128,
                  child: Text(
                    aspect.key,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: SukoonLifeProgressBar(
                    value: aspect.value / 5,
                    height: 7,
                    color: scheme.tertiary,
                    semanticLabel: aspect.key,
                  ),
                ),
                const SizedBox(width: SukoonSpacing.sm),
                Text(
                  SukoonLifeFormat.digits(aspect.value.toStringAsFixed(1)),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: SukoonSpacing.xs),
          ],
        ],
      ),
    );
  }
}

/// Delivery stage. مرحلة التوصيل.
enum SukoonFoodDeliveryStage {
  confirmed('تم تأكيد الطلب', Icons.receipt_long_rounded),
  preparing('المطبخ بيجهّز طلبك', Icons.soup_kitchen_rounded),
  onTheWay('المندوب في الطريق', Icons.delivery_dining_rounded),
  arriving('المندوب وصل تقريبًا', Icons.location_on_rounded),
  delivered('تم التوصيل، بالهنا', Icons.celebration_rounded);

  const SukoonFoodDeliveryStage(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Courier info. بيانات مندوب التوصيل.
@immutable
class SukoonFoodCourier {
  const SukoonFoodCourier({
    required this.name,
    this.rating = 4.9,
    this.vehicle,
    this.tripsCount = 0,
  });

  final String name;
  final double rating;
  final String? vehicle;
  final int tripsCount;
}

/// Painted map-like route: streets grid, dashed path, restaurant pin,
/// home pin and a courier marker at [progress] along the route.
/// مسار مرسوم يشبه الخريطة مع علامة المندوب.
class SukoonFoodRoutePainter extends CustomPainter {
  const SukoonFoodRoutePainter({
    required this.progress,
    required this.routeColor,
    required this.streetColor,
    required this.pinColor,
    required this.courierColor,
    this.rtl = true,
  });

  /// 0..1 along the route. التقدّم على المسار.
  final double progress;
  final Color routeColor;
  final Color streetColor;
  final Color pinColor;
  final Color courierColor;
  final bool rtl;

  /// Route waypoints as fractions of size (start = restaurant).
  static const List<Offset> _waypoints = <Offset>[
    Offset(0.12, 0.78),
    Offset(0.12, 0.45),
    Offset(0.38, 0.45),
    Offset(0.38, 0.68),
    Offset(0.66, 0.68),
    Offset(0.66, 0.30),
    Offset(0.88, 0.30),
  ];

  List<Offset> _points(Size size) {
    return <Offset>[
      for (final Offset w in _waypoints)
        Offset((rtl ? 1 - w.dx : w.dx) * size.width, w.dy * size.height),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Street grid.
    final Paint street = Paint()
      ..color = streetColor
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    for (int i = 1; i < 5; i++) {
      final double x = size.width * i / 5;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), street);
    }
    for (int i = 1; i < 4; i++) {
      final double y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), street);
    }
    // Park blobs.
    final Paint park = Paint()..color = streetColor.withValues(alpha: 0.55);
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.78),
      size.shortestSide * 0.16,
      park,
    );
    canvas.drawCircle(
      Offset(size.width * 0.2, size.height * 0.16),
      size.shortestSide * 0.12,
      park,
    );

    final List<Offset> points = _points(size);
    // Full route (faint) + travelled route (solid).
    final Path route = Path()..moveTo(points.first.dx, points.first.dy);
    for (final Offset p in points.skip(1)) {
      route.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      route,
      Paint()
        ..color = routeColor.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final double totalLength = _pathLength(points);
    final double travelled = totalLength * progress.clamp(0, 1);
    final Path done = _subPath(points, travelled);
    canvas.drawPath(
      done,
      Paint()
        ..color = routeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Restaurant pin (start) + home pin (end).
    _pin(canvas, points.first, pinColor, filled: false);
    _pin(canvas, points.last, pinColor, filled: true);

    // Courier marker with halo.
    final Offset courier = _pointAt(points, travelled);
    canvas.drawCircle(
      courier,
      17,
      Paint()..color = courierColor.withValues(alpha: 0.25),
    );
    canvas.drawCircle(courier, 11, Paint()..color = courierColor);
    canvas.drawCircle(
      courier,
      4.5,
      Paint()..color = streetColor.withValues(alpha: 0.95),
    );
  }

  void _pin(Canvas canvas, Offset at, Color color, {required bool filled}) {
    canvas.drawCircle(at, 13, Paint()..color = color.withValues(alpha: 0.2));
    canvas.drawCircle(
      at,
      8,
      Paint()
        ..color = color
        ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    if (filled) {
      canvas.drawCircle(
        at,
        3,
        Paint()..color = streetColor.withValues(alpha: 0.95),
      );
    }
  }

  double _pathLength(List<Offset> points) {
    double length = 0;
    for (int i = 1; i < points.length; i++) {
      length += (points[i] - points[i - 1]).distance;
    }
    return length;
  }

  Offset _pointAt(List<Offset> points, double distance) {
    double remaining = distance;
    for (int i = 1; i < points.length; i++) {
      final double segment = (points[i] - points[i - 1]).distance;
      if (remaining <= segment) {
        final double t = segment == 0 ? 0 : remaining / segment;
        return Offset.lerp(points[i - 1], points[i], t)!;
      }
      remaining -= segment;
    }
    return points.last;
  }

  Path _subPath(List<Offset> points, double distance) {
    final Path path = Path()..moveTo(points.first.dx, points.first.dy);
    double remaining = distance;
    for (int i = 1; i < points.length; i++) {
      final double segment = (points[i] - points[i - 1]).distance;
      if (remaining >= segment) {
        path.lineTo(points[i].dx, points[i].dy);
        remaining -= segment;
      } else {
        final Offset end = _pointAt(points, distance);
        path.lineTo(end.dx, end.dy);
        break;
      }
    }
    return path;
  }

  @override
  bool shouldRepaint(SukoonFoodRoutePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.routeColor != routeColor ||
      oldDelegate.rtl != rtl;
}

/// Delivery tracking: painted route, ETA, stage steps, courier card
/// with call/chat actions. تتبّع التوصيل مع خريطة مرسومة وخطوات.
class SukoonFoodDeliveryTracking extends StatelessWidget {
  const SukoonFoodDeliveryTracking({
    super.key,
    required this.stage,
    required this.progress,
    this.etaMinutes,
    this.courier,
    this.restaurantName,
    this.onCallCourier,
    this.onChatCourier,
    this.orderId,
  });

  final SukoonFoodDeliveryStage stage;

  /// 0..1 courier progress along the route. تقدّم المندوب.
  final double progress;
  final int? etaMinutes;
  final SukoonFoodCourier? courier;
  final String? restaurantName;
  final VoidCallback? onCallCourier;
  final VoidCallback? onChatCourier;
  final String? orderId;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          decoration: ShapeDecoration(
            color: scheme.surfaceContainerLow,
            shape: SukoonPetalBorder(
              side: BorderSide(color: scheme.outlineVariant),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: <Widget>[
              AspectRatio(
                aspectRatio: 1.55,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: progress.clamp(0, 1)),
                  duration: reduced ? Duration.zero : SukoonMotion.settle,
                  curve: SukoonMotion.travelCurve,
                  builder: (BuildContext context, double value, Widget? _) {
                    return CustomPaint(
                      painter: SukoonFoodRoutePainter(
                        progress: value,
                        routeColor: scheme.primary,
                        streetColor: scheme.surfaceContainerHighest,
                        pinColor: scheme.tertiary,
                        courierColor: scheme.primary,
                        rtl: rtl,
                      ),
                    );
                  },
                ),
              ),
              PositionedDirectional(
                top: SukoonSpacing.sm,
                start: SukoonSpacing.sm,
                child: Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: SukoonSpacing.sm,
                    vertical: 6,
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
                      Icon(stage.icon, size: 16, color: scheme.primary),
                      const SizedBox(width: 5),
                      Text(
                        stage.label,
                        style: theme.textTheme.labelLarge?.copyWith(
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
        ),
        const SizedBox(height: SukoonSpacing.md),
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    etaMinutes == null
                        ? stage.label
                        : 'يصل خلال ${SukoonLifeFormat.digits(etaMinutes)} دقيقة',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    <String?>[
                      restaurantName,
                      if (orderId != null) 'طلب $orderId',
                    ].whereType<String>().join(' • '),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SukoonSeedDot(size: 11),
          ],
        ),
        const SizedBox(height: SukoonSpacing.md),
        Row(
          children: <Widget>[
            for (
              int i = 0;
              i < SukoonFoodDeliveryStage.values.length;
              i++
            ) ...<Widget>[
              if (i > 0)
                Expanded(
                  child: Container(
                    height: 3,
                    margin: const EdgeInsetsDirectional.symmetric(
                      horizontal: 4,
                    ),
                    decoration: ShapeDecoration(
                      color: i <= stage.index
                          ? scheme.primary
                          : scheme.surfaceContainerHighest,
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
              Semantics(
                label: SukoonFoodDeliveryStage.values[i].label,
                selected: i == stage.index,
                child: Container(
                  width: i == stage.index ? 40 : 32,
                  height: i == stage.index ? 40 : 32,
                  decoration: BoxDecoration(
                    color: i < stage.index
                        ? scheme.primary
                        : i == stage.index
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerLow,
                    shape: BoxShape.circle,
                    border: i == stage.index
                        ? Border.all(color: scheme.primary, width: 2)
                        : null,
                  ),
                  child: Icon(
                    i < stage.index
                        ? Icons.check_rounded
                        : SukoonFoodDeliveryStage.values[i].icon,
                    size: i == stage.index ? 20 : 16,
                    color: i < stage.index
                        ? scheme.onPrimary
                        : i == stage.index
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ],
        ),
        if (courier != null) ...<Widget>[
          const SizedBox(height: SukoonSpacing.md),
          SukoonLifeCard(
            child: Row(
              children: <Widget>[
                SukoonLifeAvatar(name: courier!.name, size: 50),
                const SizedBox(width: SukoonSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        courier!.name,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        <String>[
                          '⭐ ${SukoonLifeFormat.digits(courier!.rating.toStringAsFixed(1))}',
                          if (courier!.vehicle != null) courier!.vehicle!,
                          if (courier!.tripsCount > 0)
                            '${SukoonLifeFormat.compactCount(courier!.tripsCount)} توصيلة',
                        ].join(' • '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onChatCourier != null)
                  Semantics(
                    button: true,
                    label: 'محادثة ${courier!.name}',
                    child: GestureDetector(
                      onTap: onChatCourier,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHigh,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 20,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                if (onCallCourier != null) ...<Widget>[
                  const SizedBox(width: SukoonSpacing.xs),
                  Semantics(
                    button: true,
                    label: 'اتصال بـ ${courier!.name}',
                    child: GestureDetector(
                      onTap: onCallCourier,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.call_rounded,
                          size: 20,
                          color: scheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Simulated food content. محتوى أكل تجريبي.
abstract final class SukoonFoodSamples {
  static const List<SukoonFoodRestaurant> restaurants = <SukoonFoodRestaurant>[
    SukoonFoodRestaurant(
      id: 'bayt-sukoon',
      name: 'بيت سكون',
      cuisine: 'مصري • مشويات • فطار',
      rating: 4.8,
      reviewCount: 3240,
      deliveryMinutes: 25,
      deliveryFee: 0,
      minOrder: 120,
      distanceKm: 1.8,
      imageSeed: 0,
      offer: 'خصم ٢٥٪ حتى ١٠٠ ج.م',
    ),
    SukoonFoodRestaurant(
      id: 'petal-burger',
      name: 'بتلة برجر',
      cuisine: 'برجر • بطاطس • ميلك شيك',
      rating: 4.6,
      reviewCount: 1890,
      deliveryMinutes: 35,
      deliveryFee: 25,
      minOrder: 80,
      distanceKm: 3.2,
      imageSeed: 1,
    ),
    SukoonFoodRestaurant(
      id: 'seed-sushi',
      name: 'بذرة سوشي',
      cuisine: 'ياباني • سوشي • رامن',
      rating: 4.9,
      reviewCount: 960,
      deliveryMinutes: 45,
      deliveryFee: 40,
      minOrder: 250,
      distanceKm: 5.6,
      imageSeed: 2,
      offer: 'توصيل مجاني فوق ٤٠٠',
    ),
    SukoonFoodRestaurant(
      id: 'calm-cafe',
      name: 'كافيه هادئ',
      cuisine: 'قهوة • حلويات • فطار خفيف',
      rating: 4.7,
      reviewCount: 640,
      deliveryMinutes: 20,
      deliveryFee: 15,
      distanceKm: 0.9,
      imageSeed: 3,
      isOpen: false,
    ),
  ];

  static const List<SukoonFoodExtra> burgerExtras = <SukoonFoodExtra>[
    SukoonFoodExtra(id: 'cheese', label: 'جبنة إضافية', price: 25),
    SukoonFoodExtra(id: 'patty', label: 'قطعة لحم إضافية', price: 65),
    SukoonFoodExtra(id: 'egg', label: 'بيض مقلي', price: 20),
    SukoonFoodExtra(
      id: 'sauce',
      label: 'صوص سكون الخاص',
      price: 15,
      selectedByDefault: true,
    ),
    SukoonFoodExtra(id: 'pickles', label: 'مخلل إضافي'),
  ];

  static const List<SukoonFoodDish> menu = <SukoonFoodDish>[
    SukoonFoodDish(
      id: 'petal-burger-dish',
      name: 'برجر البتلة الدبل',
      description:
          'قطعتين لحم بلدي، جبنة شيدر، خس، طماطم وصوص سكون في عيش بريوش.',
      price: 185,
      category: 'البرجر',
      imageSeed: 1,
      rating: 4.8,
      calories: 820,
      isPopular: true,
      spice: SukoonFoodSpice.mild,
      extras: burgerExtras,
    ),
    SukoonFoodDish(
      id: 'seed-chicken',
      name: 'ساندويتش فراخ البذرة',
      description: 'فراخ مقرمشة متبلة، كول سلو وصوص عسل وخردل.',
      price: 145,
      category: 'البرجر',
      imageSeed: 2,
      rating: 4.6,
      calories: 640,
      extras: burgerExtras,
    ),
    SukoonFoodDish(
      id: 'garden-salad',
      name: 'سلطة حديقة سكون',
      description: 'خضار موسمية، أفوكادو، بذور محمصة ودريسنج ليمون ونعناع.',
      price: 95,
      category: 'سلطات',
      imageSeed: 0,
      rating: 4.7,
      calories: 320,
      isVegetarian: true,
    ),
    SukoonFoodDish(
      id: 'fries',
      name: 'بطاطس البتلة المتبلة',
      description: 'بطاطس ذهبية ببهارات سكون وصوص جبنة.',
      price: 65,
      category: 'أطباق جانبية',
      imageSeed: 3,
      rating: 4.5,
      calories: 450,
      isVegetarian: true,
      spice: SukoonFoodSpice.medium,
    ),
    SukoonFoodDish(
      id: 'kunafa',
      name: 'كنافة البذرة الذهبية',
      description: 'كنافة نابلسية بجبنة عكاوي وفستق حلبي، تتقدم سخنة.',
      price: 110,
      category: 'حلويات',
      imageSeed: 1,
      rating: 4.9,
      calories: 540,
      isPopular: true,
    ),
    SukoonFoodDish(
      id: 'mint-lemonade',
      name: 'ليمونادة نعناع هادية',
      description: 'ليمون طازج ونعناع بلدي، سكر خفيف.',
      price: 45,
      category: 'مشروبات',
      imageSeed: 2,
      rating: 4.6,
      calories: 120,
      isVegetarian: true,
    ),
  ];

  static const SukoonFoodCourier courier = SukoonFoodCourier(
    name: 'أحمد الشاذلي',
    rating: 4.95,
    vehicle: 'موتوسيكل • أ ب ج ١٢٣',
    tripsCount: 2840,
  );
}
