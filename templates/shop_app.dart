// Sukoon UI v6.2 — Shop starter app (single file).
// v14 Glass Island: default identity is calm frosted matte glass over a
// sage/ivory wash + black island + glass dock (docs/IDENTITY_V3.md).
// Prefer SukoonGlassSurface/Button/Toggle/Slider/Input/Chip/Dock and
// SukoonIslandV4 (compact/expanded/split); presets: ivory/sage/
// onyx-olive/midnight glass. No glow, no aurora, no neon.
//
// Copy this file to `lib/main.dart` of a Flutter app that depends on
// sukoon_ui (see AI_AGENT_GUIDE.md §2), then `flutter run`.
// Shows: smart search, filter/sort bar, product cards, cart sheet,
// checkout summary, slide-to-confirm order placement, empty/error states,
// wizard, emoji rating — the v6.2 pack in a real flow.
//
// One import only; never add package:flutter/material.dart beside it.
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const ShopStarterApp());

class _Product {
  const _Product(this.id, this.title, this.price, this.category, this.icon);

  final String id;
  final String title;
  final double price;
  final String category;
  final IconData icon;
}

const List<_Product> _catalog = <_Product>[
  _Product('p1', 'قهوة سكون المختصة', 240, 'قهوة', Icons.coffee_rounded),
  _Product('p2', 'شمعة البذرة الذهبية', 180, 'منزل', Icons.local_fire_department_rounded),
  _Product('p3', 'حقيبة البتلة الجلدية', 1450, 'إكسسوارات', Icons.shopping_bag_rounded),
  _Product('p4', 'شاي الأعشاب الهادئ', 95, 'قهوة', Icons.emoji_food_beverage_rounded),
  _Product('p5', 'مصباح الحجر الحي', 620, 'منزل', Icons.lightbulb_rounded),
  _Product('p6', 'ساعة السكون الرملية', 890, 'إكسسوارات', Icons.hourglass_bottom_rounded),
];

class ShopStarterApp extends StatefulWidget {
  const ShopStarterApp({super.key});

  @override
  State<ShopStarterApp> createState() => _ShopStarterAppState();
}

class _ShopStarterAppState extends State<ShopStarterApp> {
  String _query = '';
  Set<String> _filters = <String>{};
  String? _sortId = 'new';
  final Map<String, int> _cart = <String, int>{}; // product id -> qty

  List<_Product> get _visible {
    List<_Product> items = _catalog.where((_Product p) {
      final bool matchesQuery =
          _query.isEmpty || p.title.contains(_query.trim());
      final bool matchesFilter =
          _filters.isEmpty || _filters.contains(p.category);
      return matchesQuery && matchesFilter;
    }).toList();
    if (_sortId == 'cheap') {
      items.sort((_Product a, _Product b) => a.price.compareTo(b.price));
    } else if (_sortId == 'expensive') {
      items.sort((_Product a, _Product b) => b.price.compareTo(a.price));
    }
    return items;
  }

  double get _total => _cart.entries.fold<double>(0, (double sum, e) {
    final _Product p = _catalog.firstWhere((_Product x) => x.id == e.key);
    return sum + p.price * e.value;
  });

  int get _cartCount => _cart.values.fold<int>(0, (int a, int b) => a + b);

  String _money(double v) => '${v.toStringAsFixed(0)} ج.م';

  void _addToCart(_Product p) {
    setState(() => _cart[p.id] = (_cart[p.id] ?? 0) + 1);
    SukoonIsland.success(context, 'أُضيف «${p.title}» إلى السلة');
  }

  Future<void> _openCart() async {
    final List<SukoonCartItem> items = _cart.entries.map((e) {
      final _Product p = _catalog.firstWhere((_Product x) => x.id == e.key);
      return SukoonCartItem(
        id: p.id,
        title: p.title,
        priceLabel: _money(p.price),
        quantity: e.value,
        icon: p.icon,
      );
    }).toList();
    await showSukoonCartSheet(
      context,
      items: items,
      totalValue: _money(_total + 40),
      subtotalValue: _money(_total),
      deliveryValue: _money(40),
      onQuantityChanged: (SukoonCartItem item, int qty) =>
          setState(() => _cart[item.id] = qty),
      onRemove: (SukoonCartItem item) =>
          setState(() => _cart.remove(item.id)),
      onCheckout: () {
        Navigator.of(context).pop();
        _checkout();
      },
    );
  }

  void _checkout() {
    showSukoonDetentSheet<void>(
      context,
      title: 'إتمام الطلب',
      builder: (BuildContext context, ScrollController scroll) {
        return ListView(
          controller: scroll,
          padding: const EdgeInsets.all(SukoonSpacing.page),
          children: <Widget>[
            SukoonCheckoutSummary(
              subtotalValue: _money(_total),
              deliveryValue: _money(40),
              totalValue: _money(_total + 40),
            ),
            const SizedBox(height: SukoonSpacing.lg),
            SukoonSlideToConfirm(
              label: 'اسحب لتأكيد الطلب',
              confirmedLabel: 'تم استلام طلبك',
              style: SukoonSlideToConfirmStyle.glass,
              onConfirmed: () {
                setState(_cart.clear);
                SukoonConfettiShapes.celebration(context);
                SukoonNotify.show(
                  context,
                  SukoonNotification(
                    id: 'order-${DateTime.now().millisecondsSinceEpoch}',
                    title: 'طلبك في الطريق',
                    body: 'سيصلك خلال يومين.',
                    icon: Icons.local_shipping_rounded,
                    category: 'الطلبات',
                    progress: 0.25,
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<_Product> items = _visible;
    return SukoonApp(
      title: 'متجر سكون',
      preset: SukoonPreset.sukoon,
      locale: const Locale('ar'),
      island: true,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('متجر سكون'),
          actions: <Widget>[
            IconButton(
              tooltip: 'السلة',
              onPressed: _cart.isEmpty ? null : _openCart,
              icon: Badge(
                isLabelVisible: _cartCount > 0,
                label: Text('$_cartCount'),
                child: const Icon(Icons.shopping_cart_rounded),
              ),
            ),
          ],
        ),
        body: SukoonPullToRefresh(
          onRefresh: () async =>
              Future<void>.delayed(const Duration(milliseconds: 700)),
          child: ListView(
            padding: const EdgeInsets.all(SukoonSpacing.page),
            children: <Widget>[
              SukoonSmartSearch(
                hint: 'ابحث عن منتج…',
                suggestions: _catalog.map((_Product p) => p.title).toList(),
                recent: const <String>['قهوة', 'شمعة'],
                onChanged: (String q) => setState(() => _query = q),
                onSelected: (String q) => setState(() => _query = q),
              ),
              const SizedBox(height: SukoonSpacing.md),
              SukoonFilterSortBar(
                filters: const <String>['قهوة', 'منزل', 'إكسسوارات'],
                selectedFilters: _filters,
                onFiltersChanged: (Set<String> f) =>
                    setState(() => _filters = f),
                sortOptions: const <SukoonSortOption>[
                  SukoonSortOption(id: 'new', label: 'الأحدث'),
                  SukoonSortOption(id: 'cheap', label: 'الأرخص'),
                  SukoonSortOption(id: 'expensive', label: 'الأغلى'),
                ],
                selectedSortId: _sortId,
                onSortChanged: (String? id) => setState(() => _sortId = id),
              ),
              const SizedBox(height: SukoonSpacing.lg),
              if (items.isEmpty)
                SukoonStates.noResults(
                  title: 'لا نتائج مطابقة',
                  message: 'جرّب كلمة أخرى أو امسح الفلاتر.',
                  actionLabel: 'مسح الفلاتر',
                  onAction: () => setState(() {
                    _filters = <String>{};
                    _query = '';
                  }),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: SukoonSpacing.md,
                        crossAxisSpacing: SukoonSpacing.md,
                        childAspectRatio: 0.78,
                      ),
                  itemCount: items.length,
                  itemBuilder: (BuildContext context, int i) {
                    final _Product p = items[i];
                    return SukoonBloomIn(
                      index: i,
                      child: SukoonProductCard(
                        title: p.title,
                        priceLabel: _money(p.price),
                        icon: p.icon,
                        rating: 4.8,
                        badgeLabel: p.category,
                        onAdd: () => _addToCart(p),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
