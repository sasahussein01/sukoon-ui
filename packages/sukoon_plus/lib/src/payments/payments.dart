// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// المدفوعات داخل التطبيق — جسر in_app_purchase محمي، آلة حالة شراء
// نقية قابلة للاختبار، ومتجر تجريبي كامل بدون حساب متجر.
// In-app payments — a guarded in_app_purchase bridge, a pure testable
// purchase state machine, and a complete mock store that needs no
// store account. Real purchases must still be verified server-side
// before granting entitlements (see README).

import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import '../common/guarded.dart';

/// نوع المنتج.
enum SukoonProductKind { consumable, nonConsumable, subscription }

/// منتج قابل للشراء كما تعرضه الواجهة (من المتجر أو من التجريبي).
class SukoonProduct {
  const SukoonProduct({
    required this.id,
    required this.titleAr,
    required this.descriptionAr,
    required this.priceLabel,
    this.rawPrice = 0,
    this.currencyCode = 'EGP',
    this.kind = SukoonProductKind.nonConsumable,
    this.badgeAr,
    this.featuresAr = const <String>[],
  });

  final String id;
  final String titleAr;
  final String descriptionAr;

  /// سعر منسّق من المتجر كما هو (لا تعيد تنسيقه بنفسك).
  final String priceLabel;
  final double rawPrice;
  final String currencyCode;
  final SukoonProductKind kind;
  final String? badgeAr;
  final List<String> featuresAr;
}

/// حالة عملية الشراء.
enum SukoonPurchasePhase {
  idle,
  loadingProducts,
  ready,
  purchasing,
  pending,
  purchased,
  restored,
  cancelled,
  error,
  unavailable,
}

/// حالة الشراء الكاملة + آلة انتقالات نقية.
/// Full purchase state with a pure transition function.
class SukoonPurchaseState {
  const SukoonPurchaseState({
    this.phase = SukoonPurchasePhase.idle,
    this.products = const <SukoonProduct>[],
    this.activeProductId,
    this.messageAr,
    this.ownedIds = const <String>{},
  });

  final SukoonPurchasePhase phase;
  final List<SukoonProduct> products;
  final String? activeProductId;
  final String? messageAr;
  final Set<String> ownedIds;

  bool get isBusy =>
      phase == SukoonPurchasePhase.loadingProducts ||
      phase == SukoonPurchasePhase.purchasing ||
      phase == SukoonPurchasePhase.pending;

  bool owns(String productId) => ownedIds.contains(productId);

  SukoonPurchaseState copyWith({
    SukoonPurchasePhase? phase,
    List<SukoonProduct>? products,
    String? activeProductId,
    String? messageAr,
    Set<String>? ownedIds,
  }) => SukoonPurchaseState(
    phase: phase ?? this.phase,
    products: products ?? this.products,
    activeProductId: activeProductId ?? this.activeProductId,
    messageAr: messageAr ?? this.messageAr,
    ownedIds: ownedIds ?? this.ownedIds,
  );
}

/// أحداث آلة حالة الشراء.
sealed class SukoonPurchaseEvent {
  const SukoonPurchaseEvent();
}

class SukoonProductsLoading extends SukoonPurchaseEvent {
  const SukoonProductsLoading();
}

class SukoonProductsLoaded extends SukoonPurchaseEvent {
  const SukoonProductsLoaded(this.products);
  final List<SukoonProduct> products;
}

class SukoonStoreUnavailable extends SukoonPurchaseEvent {
  const SukoonStoreUnavailable([this.messageAr = 'المتجر غير متاح الآن']);
  final String messageAr;
}

class SukoonPurchaseStarted extends SukoonPurchaseEvent {
  const SukoonPurchaseStarted(this.productId);
  final String productId;
}

class SukoonPurchasePending extends SukoonPurchaseEvent {
  const SukoonPurchasePending(this.productId);
  final String productId;
}

class SukoonPurchaseSucceeded extends SukoonPurchaseEvent {
  const SukoonPurchaseSucceeded(this.productId, {this.restored = false});
  final String productId;
  final bool restored;
}

class SukoonPurchaseCancelled extends SukoonPurchaseEvent {
  const SukoonPurchaseCancelled([this.messageAr = 'أُلغيت عملية الشراء']);
  final String messageAr;
}

class SukoonPurchaseFailed extends SukoonPurchaseEvent {
  const SukoonPurchaseFailed([this.messageAr = 'تعذّر إتمام الشراء']);
  final String messageAr;
}

/// مخفّض آلة الحالة: نقي، حتمي، ويرفض الانتقالات غير المنطقية
/// (مثل نجاح شراء لم يبدأ) بإبقاء الحالة كما هي.
/// The state-machine reducer: pure, deterministic, and it ignores
/// illogical transitions (e.g. success for a purchase never started).
SukoonPurchaseState sukoonPurchaseReduce(
  SukoonPurchaseState state,
  SukoonPurchaseEvent event,
) => switch (event) {
  SukoonProductsLoading() => state.copyWith(
    phase: SukoonPurchasePhase.loadingProducts,
  ),
  SukoonProductsLoaded(:final List<SukoonProduct> products) => state.copyWith(
    phase: SukoonPurchasePhase.ready,
    products: products,
  ),
  SukoonStoreUnavailable(:final String messageAr) => state.copyWith(
    phase: SukoonPurchasePhase.unavailable,
    messageAr: messageAr,
  ),
  SukoonPurchaseStarted(:final String productId) =>
    state.phase == SukoonPurchasePhase.ready ||
            state.phase == SukoonPurchasePhase.purchased ||
            state.phase == SukoonPurchasePhase.error ||
            state.phase == SukoonPurchasePhase.cancelled
        ? state.copyWith(
            phase: SukoonPurchasePhase.purchasing,
            activeProductId: productId,
          )
        : state,
  SukoonPurchasePending(:final String productId) =>
    state.activeProductId == productId
        ? state.copyWith(phase: SukoonPurchasePhase.pending)
        : state,
  SukoonPurchaseSucceeded(:final String productId, :final bool restored) =>
    (state.activeProductId == productId || restored)
        ? state.copyWith(
            phase: restored
                ? SukoonPurchasePhase.restored
                : SukoonPurchasePhase.purchased,
            ownedIds: <String>{...state.ownedIds, productId},
            messageAr: restored ? 'تمت استعادة مشترياتك' : 'تم الشراء بنجاح',
          )
        : state,
  SukoonPurchaseCancelled(:final String messageAr) => state.copyWith(
    phase: SukoonPurchasePhase.cancelled,
    messageAr: messageAr,
  ),
  SukoonPurchaseFailed(:final String messageAr) => state.copyWith(
    phase: SukoonPurchasePhase.error,
    messageAr: messageAr,
  ),
};

/// منتجات تجريبية عربية جاهزة للعرض والاختبار.
/// Ready Arabic demo products.
abstract final class SukoonMockProducts {
  static const List<SukoonProduct> all = <SukoonProduct>[
    SukoonProduct(
      id: 'sukoon_plus_monthly',
      titleAr: 'سكون بلس — شهري',
      descriptionAr: 'كل المزايا، إلغاء في أي وقت',
      priceLabel: '٤٩ ج.م / شهر',
      rawPrice: 49,
      kind: SukoonProductKind.subscription,
      featuresAr: <String>['مزامنة سحابية', 'ثيمات إضافية', 'دعم أولوية'],
    ),
    SukoonProduct(
      id: 'sukoon_plus_yearly',
      titleAr: 'سكون بلس — سنوي',
      descriptionAr: 'الأفضل قيمة: شهران هدية',
      priceLabel: '٣٩٩ ج.م / سنة',
      rawPrice: 399,
      kind: SukoonProductKind.subscription,
      badgeAr: 'الأكثر اختيارًا',
      featuresAr: <String>['كل مزايا الشهري', 'وصول مبكر للمزايا'],
    ),
    SukoonProduct(
      id: 'sukoon_plus_lifetime',
      titleAr: 'سكون بلس — مدى الحياة',
      descriptionAr: 'دفعة واحدة وينتهي الأمر',
      priceLabel: '١٤٩٩ ج.م',
      rawPrice: 1499,
      featuresAr: <String>['كل المزايا للأبد'],
    ),
  ];
}

/// إعدادات جسر المدفوعات.
class SukoonPaymentsConfig {
  const SukoonPaymentsConfig({
    this.mode = SukoonPlusMode.mock,
    this.productIds = const <String>{},
    this.mockProducts = SukoonMockProducts.all,
    this.mockDelay = const Duration(milliseconds: 600),
    this.verifyPurchase,
  });

  final SukoonPlusMode mode;

  /// معرّفات المنتجات كما هي في Play Console / App Store Connect.
  final Set<String> productIds;
  final List<SukoonProduct> mockProducts;
  final Duration mockDelay;

  /// تحقّق خادمي اختياري قبل منح الميزة؛ بدونه تُمنح مباشرة (تجريبي).
  /// Optional server verification before granting; without it the
  /// entitlement is granted immediately (demo-grade only).
  final Future<bool> Function(String productId, String? purchaseId)?
  verifyPurchase;
}

/// جسر المدفوعات: تجريبي افتراضيًا، وحقيقي عبر in_app_purchase عند
/// تفعيله — وكل خطوة محمية فلا ينهار التطبيق بدون متجر.
/// Payments bridge: mock by default, real via in_app_purchase when
/// enabled, every step guarded so a missing store never crashes.
class SukoonPayments extends ChangeNotifier {
  SukoonPayments({this.config = const SukoonPaymentsConfig()});

  final SukoonPaymentsConfig config;
  SukoonPurchaseState _state = const SukoonPurchaseState();
  StreamSubscription<List<PurchaseDetails>>? _sub;
  final Map<String, ProductDetails> _storeProducts = <String, ProductDetails>{};

  SukoonPurchaseState get state => _state;

  void _dispatch(SukoonPurchaseEvent event) {
    _state = sukoonPurchaseReduce(_state, event);
    notifyListeners();
  }

  /// تحميل المنتجات (تجريبي أو من المتجر).
  Future<void> loadProducts() async {
    _dispatch(const SukoonProductsLoading());
    if (config.mode == SukoonPlusMode.mock) {
      if (config.mockDelay > Duration.zero) {
        await Future<void>.delayed(config.mockDelay ~/ 2);
      }
      _dispatch(SukoonProductsLoaded(config.mockProducts));
      return;
    }
    try {
      final InAppPurchase iap = InAppPurchase.instance;
      _sub ??= iap.purchaseStream.listen(
        _onPurchaseUpdates,
        onError: (Object _) =>
            _dispatch(const SukoonPurchaseFailed('انقطع الاتصال بالمتجر')),
      );
      if (!await iap.isAvailable()) {
        _dispatch(const SukoonStoreUnavailable());
        return;
      }
      final ProductDetailsResponse response = await iap.queryProductDetails(
        config.productIds,
      );
      if (response.error != null || response.productDetails.isEmpty) {
        _dispatch(
          const SukoonStoreUnavailable(
            'لم نجد منتجات بهذه المعرّفات في المتجر',
          ),
        );
        return;
      }
      _storeProducts
        ..clear()
        ..addEntries(
          response.productDetails.map(
            (ProductDetails p) => MapEntry<String, ProductDetails>(p.id, p),
          ),
        );
      _dispatch(
        SukoonProductsLoaded(
          response.productDetails
              .map(
                (ProductDetails p) => SukoonProduct(
                  id: p.id,
                  titleAr: p.title,
                  descriptionAr: p.description,
                  priceLabel: p.price,
                  rawPrice: p.rawPrice,
                  currencyCode: p.currencyCode,
                ),
              )
              .toList(),
        ),
      );
    } catch (_) {
      _dispatch(const SukoonStoreUnavailable());
    }
  }

  /// بدء شراء منتج.
  Future<void> buy(SukoonProduct product) async {
    _dispatch(SukoonPurchaseStarted(product.id));
    if (_state.phase != SukoonPurchasePhase.purchasing) return;
    if (config.mode == SukoonPlusMode.mock) {
      _dispatch(SukoonPurchasePending(product.id));
      if (config.mockDelay > Duration.zero) {
        await Future<void>.delayed(config.mockDelay);
      }
      final bool ok =
          await config.verifyPurchase?.call(product.id, 'mock-purchase') ??
          true;
      _dispatch(
        ok
            ? SukoonPurchaseSucceeded(product.id)
            : const SukoonPurchaseFailed('فشل التحقق من الشراء'),
      );
      return;
    }
    try {
      final ProductDetails? details = _storeProducts[product.id];
      if (details == null) {
        _dispatch(const SukoonPurchaseFailed('المنتج غير محمّل من المتجر'));
        return;
      }
      final PurchaseParam param = PurchaseParam(productDetails: details);
      final bool started = product.kind == SukoonProductKind.consumable
          ? await InAppPurchase.instance.buyConsumable(purchaseParam: param)
          : await InAppPurchase.instance.buyNonConsumable(purchaseParam: param);
      if (!started) {
        _dispatch(const SukoonPurchaseFailed());
      }
      // النتيجة الحقيقية تصل عبر purchaseStream.
    } catch (_) {
      _dispatch(const SukoonPurchaseFailed());
    }
  }

  /// استعادة المشتريات السابقة (غير القابلة للاستهلاك والاشتراكات).
  Future<void> restore() async {
    if (config.mode == SukoonPlusMode.mock) {
      for (final SukoonProduct p in config.mockProducts) {
        if (_state.owns(p.id)) {
          _dispatch(SukoonPurchaseSucceeded(p.id, restored: true));
        }
      }
      if (_state.phase != SukoonPurchasePhase.restored) {
        _dispatch(const SukoonPurchaseFailed('لا مشتريات سابقة لاستعادتها'));
      }
      return;
    }
    try {
      await InAppPurchase.instance.restorePurchases();
    } catch (_) {
      _dispatch(const SukoonPurchaseFailed('تعذّرت الاستعادة الآن'));
    }
  }

  Future<void> _onPurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final PurchaseDetails purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          _dispatch(SukoonPurchasePending(purchase.productID));
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          final bool ok =
              await config.verifyPurchase?.call(
                purchase.productID,
                purchase.purchaseID,
              ) ??
              true;
          _dispatch(
            ok
                ? SukoonPurchaseSucceeded(
                    purchase.productID,
                    restored: purchase.status == PurchaseStatus.restored,
                  )
                : const SukoonPurchaseFailed('فشل التحقق من الشراء'),
          );
        case PurchaseStatus.canceled:
          _dispatch(const SukoonPurchaseCancelled());
        case PurchaseStatus.error:
          _dispatch(const SukoonPurchaseFailed());
      }
      if (purchase.pendingCompletePurchase) {
        try {
          await InAppPurchase.instance.completePurchase(purchase);
        } catch (_) {
          // سيعيد المتجر تسليمها؛ لا ننهار هنا.
        }
      }
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

/// بطاقة منتج/سعر عربية مع زر شراء وحالة ملكية.
/// Arabic product/price card with buy button and owned state.
class SukoonProductCard extends StatelessWidget {
  const SukoonProductCard({
    super.key,
    required this.product,
    this.owned = false,
    this.busy = false,
    this.onBuy,
  });

  final SukoonProduct product;
  final bool owned;
  final bool busy;
  final VoidCallback? onBuy;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: SukoonRadius.petalLarge,
          border: Border.all(
            color: product.badgeAr != null
                ? scheme.primary
                : scheme.outlineVariant,
            width: product.badgeAr != null ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    product.titleAr,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (product.badgeAr != null)
                  Chip(
                    label: Text(product.badgeAr!),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              product.descriptionAr,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (product.featuresAr.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              for (final String feature in product.featuresAr)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(feature, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Text(
                  product.priceLabel,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.primary,
                  ),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: owned || busy ? null : onBuy,
                  child: Text(
                    owned
                        ? 'مفعّل لديك'
                        : busy
                        ? 'جارٍ الشراء…'
                        : 'اشترك الآن',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// جدار دفع كامل: منتجات + شراء + استعادة + رسائل حالة بالعربية.
/// A complete paywall: products, buy, restore, Arabic status messages.
class SukoonPaywall extends StatefulWidget {
  const SukoonPaywall({super.key, this.payments, this.titleAr = 'سكون بلس'});

  final SukoonPayments? payments;
  final String titleAr;

  @override
  State<SukoonPaywall> createState() => _SukoonPaywallState();
}

class _SukoonPaywallState extends State<SukoonPaywall> {
  late final SukoonPayments _payments = widget.payments ?? SukoonPayments();

  @override
  void initState() {
    super.initState();
    _payments.addListener(_onChange);
    _payments.loadProducts();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _payments.removeListener(_onChange);
    if (widget.payments == null) _payments.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SukoonPurchaseState state = _payments.state;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            widget.titleAr,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          if (state.phase == SukoonPurchasePhase.loadingProducts)
            const Center(child: CircularProgressIndicator())
          else if (state.phase == SukoonPurchasePhase.unavailable)
            Text(state.messageAr ?? 'المتجر غير متاح الآن')
          else
            for (final SukoonProduct product in state.products) ...<Widget>[
              SukoonProductCard(
                product: product,
                owned: state.owns(product.id),
                busy: state.isBusy && state.activeProductId == product.id,
                onBuy: () => _payments.buy(product),
              ),
              const SizedBox(height: 10),
            ],
          if (state.messageAr != null &&
              state.phase != SukoonPurchasePhase.unavailable)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(state.messageAr!),
            ),
          TextButton(
            onPressed: state.isBusy ? null : _payments.restore,
            child: const Text('استعادة المشتريات السابقة'),
          ),
        ],
      ),
    );
  }
}
