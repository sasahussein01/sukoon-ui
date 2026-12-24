// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 commerce — cart, coupon, checkout, order tracking,
// wishlist and reviews. Swipe-to-remove lines, quantity steppers,
// free-shipping progress, validated coupon states, a calm 3-step
// checkout (address → payment → review), a seed-dot tracking timeline,
// wishlist grid and rating distribution bars. Arabic RTL first.
// السلة والكوبون وإتمام الشراء وتتبّع الطلب والمفضلة والتقييمات.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../divider.dart';
import '../../../filled_button.dart';
import '../../../icons.dart';
import '../../../input_decorator.dart';
import '../../../text_button.dart';
import '../../../text_field.dart';
import '../../../theme.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';
import '../sukoon_life_common.dart';
import '../../../color_scheme.dart';
import '../../../input_border.dart';
import 'sukoon_commerce_models.dart';
import 'sukoon_commerce_product.dart';

/// Totals breakdown shared by cart + checkout. ملخص الحساب.
@immutable
class SukoonCommerceTotals {
  const SukoonCommerceTotals({
    required this.subtotal,
    required this.shipping,
    required this.discount,
    required this.itemCount,
  });

  final double subtotal;
  final double shipping;
  final double discount;
  final int itemCount;

  double get total => (subtotal + shipping - discount).clamp(0, 1e12);

  /// Computes totals; shipping is free at/above [freeShippingThreshold].
  /// يحسب الإجماليات مع شحن مجاني فوق حد معيّن.
  factory SukoonCommerceTotals.compute(
    List<SukoonCommerceCartLine> lines, {
    double shippingFee = 60,
    double freeShippingThreshold = 500,
    SukoonCommerceCouponResult coupon = const SukoonCommerceCouponResult.idle(),
  }) {
    final double subtotal = lines.fold<double>(
      0,
      (double a, SukoonCommerceCartLine l) => a + l.total,
    );
    final int count = lines.fold<int>(
      0,
      (int a, SukoonCommerceCartLine l) => a + l.quantity,
    );
    final bool allFree =
        lines.isNotEmpty &&
        lines.every((SukoonCommerceCartLine l) => l.product.freeShipping);
    final double shipping =
        lines.isEmpty || allFree || subtotal >= freeShippingThreshold
        ? 0
        : shippingFee;
    return SukoonCommerceTotals(
      subtotal: subtotal,
      shipping: shipping,
      discount: coupon.discountFor(subtotal),
      itemCount: count,
    );
  }
}

/// Free-shipping progress nudge. مؤشر التقدّم نحو الشحن المجاني.
class SukoonCommerceFreeShippingProgress extends StatelessWidget {
  const SukoonCommerceFreeShippingProgress({
    super.key,
    required this.subtotal,
    required this.threshold,
    this.currency = 'ج.م',
  });

  final double subtotal;
  final double threshold;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool unlocked = subtotal >= threshold;
    final double remaining = threshold - subtotal;
    return Container(
      padding: const EdgeInsetsDirectional.all(SukoonSpacing.md),
      decoration: ShapeDecoration(
        color: unlocked ? scheme.primaryContainer : scheme.surfaceContainerLow,
        shape: const SukoonPetalBorder(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                unlocked
                    ? Icons.celebration_rounded
                    : Icons.local_shipping_rounded,
                size: 20,
                color: unlocked ? scheme.onPrimaryContainer : scheme.primary,
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Expanded(
                child: Text(
                  unlocked
                      ? 'مبروك! الشحن مجاني على طلبك'
                      : 'زوّد ${SukoonLifeFormat.money(remaining, currency: currency)} والشحن يبقى مجاني',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: unlocked
                        ? scheme.onPrimaryContainer
                        : scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          SukoonLifeProgressBar(
            value: threshold <= 0 ? 1 : subtotal / threshold,
            semanticLabel: 'التقدّم نحو الشحن المجاني',
          ),
        ],
      ),
    );
  }
}

/// Coupon entry with idle/checking/valid/invalid/below-minimum states.
/// حقل كوبون خصم بحالات تحقق كاملة.
class SukoonCommerceCouponField extends StatefulWidget {
  const SukoonCommerceCouponField({
    super.key,
    required this.onResult,
    this.validator,
    this.subtotal = 0,
    this.currency = 'ج.م',
    this.hint = 'جرّب SUKOON10',
  });

  /// Called with every validation result. تُستدعى مع كل نتيجة تحقق.
  final ValueChanged<SukoonCommerceCouponResult> onResult;

  /// Custom validator; defaults to the simulated coupon book.
  /// محقّق مخصص، والافتراضي كوبونات تجريبية.
  final SukoonCommerceCouponResult Function(String code, double subtotal)?
  validator;
  final double subtotal;
  final String currency;
  final String? hint;

  @override
  State<SukoonCommerceCouponField> createState() =>
      _SukoonCommerceCouponFieldState();
}

class _SukoonCommerceCouponFieldState extends State<SukoonCommerceCouponField> {
  final TextEditingController _controller = TextEditingController();
  SukoonCommerceCouponResult _result = const SukoonCommerceCouponResult.idle();
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _apply() {
    final String code = _controller.text.trim();
    if (code.isEmpty) {
      return;
    }
    setState(
      () => _result = SukoonCommerceCouponResult(
        status: SukoonCommerceCouponStatus.checking,
        code: code.toUpperCase(),
      ),
    );
    _timer?.cancel();
    // Simulated network check; swap [validator] for a real backend.
    _timer = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) {
        return;
      }
      final SukoonCommerceCouponResult result =
          (widget.validator ?? SukoonCommerceSamples.validateCoupon)(
            code,
            widget.subtotal,
          );
      setState(() => _result = result);
      widget.onResult(result);
    });
  }

  void _clear() {
    _controller.clear();
    setState(() => _result = const SukoonCommerceCouponResult.idle());
    widget.onResult(_result);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool checking = _result.status == SukoonCommerceCouponStatus.checking;
    final bool valid = _result.isValid;
    final bool error =
        _result.status == SukoonCommerceCouponStatus.invalid ||
        _result.status == SukoonCommerceCouponStatus.belowMinimum;
    final Color borderColor = valid
        ? scheme.primary
        : error
        ? scheme.error
        : scheme.outlineVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: TextField(
                controller: _controller,
                enabled: !valid && !checking,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9_-]')),
                ],
                decoration: InputDecoration(
                  hintText: widget.hint,
                  labelText: 'كوبون الخصم',
                  prefixIcon: Icon(
                    valid
                        ? Icons.check_circle_rounded
                        : Icons.local_offer_rounded,
                    color: valid ? scheme.primary : null,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: SukoonRadius.petalSmallFixed,
                    borderSide: BorderSide(color: borderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: SukoonRadius.petalSmallFixed,
                    borderSide: BorderSide(color: borderColor),
                  ),
                ),
                onSubmitted: (_) => _apply(),
              ),
            ),
            const SizedBox(width: SukoonSpacing.xs),
            if (valid)
              TextButton(onPressed: _clear, child: const Text('إلغاء'))
            else
              FilledButton.tonal(
                onPressed: checking ? null : _apply,
                child: Text(checking ? 'جارٍ التحقق…' : 'تطبيق'),
              ),
          ],
        ),
        if (_result.message != null) ...<Widget>[
          const SizedBox(height: SukoonSpacing.xs),
          Row(
            children: <Widget>[
              Icon(
                valid ? Icons.check_circle_rounded : Icons.info_rounded,
                size: 16,
                color: valid ? scheme.primary : scheme.error,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  _result.message!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: valid ? scheme.primary : scheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// One cart line row (thumb, variants, stepper, line total).
/// صف سطر واحد في السلة.
class SukoonCommerceCartLineTile extends StatelessWidget {
  const SukoonCommerceCartLineTile({
    super.key,
    required this.line,
    required this.onQuantityChanged,
    this.onRemove,
    this.onTap,
  });

  final SukoonCommerceCartLine line;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback? onRemove;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonCommerceProduct product = line.product;
    return SukoonLifeCard(
      padding: const EdgeInsetsDirectional.all(SukoonSpacing.sm),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonLifeThumb(
            width: 76,
            height: 76,
            image: product.images.isNotEmpty ? product.images.first : null,
            icon: product.galleryIcon,
            seed: product.gallerySeeds.isEmpty ? 0 : product.gallerySeeds.first,
            semanticLabel: product.name,
          ),
          const SizedBox(width: SukoonSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (onRemove != null)
                      Semantics(
                        button: true,
                        label: 'حذف ${product.name} من السلة',
                        child: GestureDetector(
                          onTap: onRemove,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.all(4),
                            child: Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: scheme.error,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                if (line.variantSummary.isNotEmpty)
                  Text(
                    line.variantSummary,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(height: SukoonSpacing.xs),
                Row(
                  children: <Widget>[
                    SukoonLifeQtyStepper(
                      quantity: line.quantity,
                      compact: true,
                      semanticLabel: 'كمية ${product.name}',
                      onChanged: onQuantityChanged,
                    ),
                    const Spacer(),
                    Text(
                      SukoonLifeFormat.money(
                        line.total,
                        currency: product.currency,
                      ),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                if (line.quantity > 1)
                  Text(
                    '${SukoonLifeFormat.money(line.unitPrice, currency: product.currency)} للقطعة',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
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

/// Full cart: swipe-to-remove lines, free-shipping progress, coupon,
/// totals and checkout CTA. Works as a page or inside a drawer/sheet.
/// سلة تسوق كاملة: اسحب للحذف، كوبون، إجماليات وزر إتمام الشراء.
class SukoonCommerceCartView extends StatefulWidget {
  const SukoonCommerceCartView({
    super.key,
    required this.lines,
    required this.onLinesChanged,
    this.onCheckout,
    this.currency = 'ج.م',
    this.shippingFee = 60,
    this.freeShippingThreshold = 500,
    this.showCoupon = true,
    this.compact = false,
  });

  final List<SukoonCommerceCartLine> lines;
  final ValueChanged<List<SukoonCommerceCartLine>> onLinesChanged;
  final ValueChanged<SukoonCommerceTotals>? onCheckout;
  final String currency;
  final double shippingFee;
  final double freeShippingThreshold;
  final bool showCoupon;

  /// Drawer mode: tighter padding, no big title. وضع الدرج المختصر.
  final bool compact;

  @override
  State<SukoonCommerceCartView> createState() => _SukoonCommerceCartViewState();
}

class _SukoonCommerceCartViewState extends State<SukoonCommerceCartView> {
  SukoonCommerceCouponResult _coupon = const SukoonCommerceCouponResult.idle();

  SukoonCommerceTotals get _totals => SukoonCommerceTotals.compute(
    widget.lines,
    shippingFee: widget.shippingFee,
    freeShippingThreshold: widget.freeShippingThreshold,
    coupon: _coupon,
  );

  void _updateLine(SukoonCommerceCartLine line, int quantity) {
    widget.onLinesChanged(<SukoonCommerceCartLine>[
      for (final SukoonCommerceCartLine l in widget.lines)
        if (l.lineId == line.lineId) l.copyWith(quantity: quantity) else l,
    ]);
  }

  void _removeLine(SukoonCommerceCartLine line) {
    widget.onLinesChanged(<SukoonCommerceCartLine>[
      for (final SukoonCommerceCartLine l in widget.lines)
        if (l.lineId != line.lineId) l,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonCommerceTotals totals = _totals;
    if (widget.lines.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(SukoonSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.shopping_bag_outlined,
                size: 64,
                color: scheme.onSurfaceVariant.withValues(alpha: 0.5),
              ),
              const SizedBox(height: SukoonSpacing.md),
              Text(
                'سلتك فاضية لسه',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: SukoonSpacing.xxs),
              Text(
                'اكتشف منتجات هادية وابدأ التسوق',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: SukoonSpacing.md),
              const SukoonSeedDot(size: 10),
            ],
          ),
        ),
      );
    }
    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: EdgeInsetsDirectional.all(
              widget.compact ? SukoonSpacing.sm : SukoonSpacing.md,
            ),
            children: <Widget>[
              if (!widget.compact) ...<Widget>[
                SukoonLifeSectionTitle(
                  title: 'سلة التسوق',
                  subtitle:
                      '${SukoonLifeFormat.digits(totals.itemCount)} منتج في سلتك',
                ),
                const SizedBox(height: SukoonSpacing.md),
              ],
              SukoonCommerceFreeShippingProgress(
                subtotal: totals.subtotal,
                threshold: widget.freeShippingThreshold,
                currency: widget.currency,
              ),
              const SizedBox(height: SukoonSpacing.md),
              for (final SukoonCommerceCartLine line
                  in widget.lines) ...<Widget>[
                Dismissible(
                  key: ValueKey<String>(line.lineId),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => _removeLine(line),
                  background: Container(
                    alignment: AlignmentDirectional.centerEnd,
                    padding: const EdgeInsetsDirectional.only(
                      end: SukoonSpacing.lg,
                    ),
                    decoration: ShapeDecoration(
                      color: scheme.errorContainer,
                      shape: const SukoonPetalBorder(),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.delete_rounded,
                          color: scheme.onErrorContainer,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'حذف',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onErrorContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  child: SukoonCommerceCartLineTile(
                    line: line,
                    onQuantityChanged: (int q) => _updateLine(line, q),
                    onRemove: () => _removeLine(line),
                  ),
                ),
                const SizedBox(height: SukoonSpacing.sm),
              ],
              if (widget.showCoupon) ...<Widget>[
                const SizedBox(height: SukoonSpacing.xs),
                SukoonCommerceCouponField(
                  subtotal: totals.subtotal,
                  currency: widget.currency,
                  onResult: (SukoonCommerceCouponResult r) =>
                      setState(() => _coupon = r),
                ),
              ],
            ],
          ),
        ),
        _TotalsBar(
          totals: totals,
          currency: widget.currency,
          ctaLabel: 'إتمام الشراء',
          onCta: widget.onCheckout == null
              ? null
              : () => widget.onCheckout!(_totals),
        ),
      ],
    );
  }
}

/// Shared totals + CTA footer. شريط الإجماليات وزر الإجراء.
class _TotalsBar extends StatelessWidget {
  const _TotalsBar({
    required this.totals,
    required this.currency,
    required this.ctaLabel,
    this.onCta,
  });

  final SukoonCommerceTotals totals;
  final String currency;
  final String ctaLabel;
  final VoidCallback? onCta;

  Widget _row(
    BuildContext context,
    String label,
    String value, {
    bool bold = false,
    Color? valueColor,
  }) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 2),
      child: Row(
        children: <Widget>[
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: bold ? scheme.onSurface : scheme.onSurfaceVariant,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: valueColor ?? scheme.onSurface,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        SukoonSpacing.md,
        SukoonSpacing.sm,
        SukoonSpacing.md,
        SukoonSpacing.md + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _row(
            context,
            'المجموع الفرعي',
            SukoonLifeFormat.money(totals.subtotal, currency: currency),
          ),
          _row(
            context,
            'الشحن',
            totals.shipping == 0
                ? 'مجاني'
                : SukoonLifeFormat.money(totals.shipping, currency: currency),
            valueColor: totals.shipping == 0 ? scheme.primary : null,
          ),
          if (totals.discount > 0)
            _row(
              context,
              'خصم الكوبون',
              '-${SukoonLifeFormat.money(totals.discount, currency: currency)}',
              valueColor: scheme.primary,
            ),
          Divider(height: SukoonSpacing.md, color: scheme.outlineVariant),
          _row(
            context,
            'الإجمالي',
            SukoonLifeFormat.money(totals.total, currency: currency),
            bold: true,
          ),
          const SizedBox(height: SukoonSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: onCta, child: Text(ctaLabel)),
          ),
        ],
      ),
    );
  }
}

/// Checkout step. خطوة إتمام الشراء.
enum SukoonCommerceCheckoutStep {
  address('العنوان', Icons.location_on_rounded),
  payment('الدفع', Icons.payments_rounded),
  review('المراجعة', Icons.fact_check_rounded);

  const SukoonCommerceCheckoutStep(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Calm 3-step checkout: address → payment → review, with a seed-dot
/// progress rail and an order summary on the final step.
/// إتمام شراء هادئ من ثلاث خطوات: عنوان، دفع، مراجعة.
class SukoonCommerceCheckout extends StatefulWidget {
  const SukoonCommerceCheckout({
    super.key,
    required this.lines,
    this.addresses = SukoonCommerceSamples.addresses,
    this.payments = SukoonCommerceSamples.payments,
    this.onPlaceOrder,
    this.onAddAddress,
    this.currency = 'ج.م',
    this.shippingFee = 60,
    this.freeShippingThreshold = 500,
    this.coupon = const SukoonCommerceCouponResult.idle(),
  });

  final List<SukoonCommerceCartLine> lines;
  final List<SukoonCommerceAddress> addresses;
  final List<SukoonCommercePaymentMethod> payments;

  /// Receives (address, payment, totals). يستقبل العنوان والدفع والإجمالي.
  final void Function(
    SukoonCommerceAddress address,
    SukoonCommercePaymentMethod payment,
    SukoonCommerceTotals totals,
  )?
  onPlaceOrder;
  final VoidCallback? onAddAddress;
  final String currency;
  final double shippingFee;
  final double freeShippingThreshold;
  final SukoonCommerceCouponResult coupon;

  @override
  State<SukoonCommerceCheckout> createState() => _SukoonCommerceCheckoutState();
}

class _SukoonCommerceCheckoutState extends State<SukoonCommerceCheckout> {
  SukoonCommerceCheckoutStep _step = SukoonCommerceCheckoutStep.address;
  SukoonCommerceAddress? _address;
  SukoonCommercePaymentMethod? _payment;
  bool _placing = false;

  @override
  void initState() {
    super.initState();
    for (final SukoonCommerceAddress a in widget.addresses) {
      if (a.isDefault) {
        _address = a;
        break;
      }
    }
    _address ??= widget.addresses.isEmpty ? null : widget.addresses.first;
    _payment = widget.payments.isEmpty ? null : widget.payments.first;
  }

  SukoonCommerceTotals get _totals => SukoonCommerceTotals.compute(
    widget.lines,
    shippingFee: widget.shippingFee,
    freeShippingThreshold: widget.freeShippingThreshold,
    coupon: widget.coupon,
  );

  bool get _canContinue => switch (_step) {
    SukoonCommerceCheckoutStep.address => _address != null,
    SukoonCommerceCheckoutStep.payment => _payment != null,
    SukoonCommerceCheckoutStep.review => !_placing,
  };

  void _next() {
    switch (_step) {
      case SukoonCommerceCheckoutStep.address:
        setState(() => _step = SukoonCommerceCheckoutStep.payment);
      case SukoonCommerceCheckoutStep.payment:
        setState(() => _step = SukoonCommerceCheckoutStep.review);
      case SukoonCommerceCheckoutStep.review:
        if (_address == null || _payment == null) {
          return;
        }
        setState(() => _placing = true);
        widget.onPlaceOrder?.call(_address!, _payment!, _totals);
    }
  }

  void _back() {
    switch (_step) {
      case SukoonCommerceCheckoutStep.address:
        break;
      case SukoonCommerceCheckoutStep.payment:
        setState(() => _step = SukoonCommerceCheckoutStep.address);
      case SukoonCommerceCheckoutStep.review:
        setState(() => _step = SukoonCommerceCheckoutStep.payment);
    }
  }

  IconData _paymentIcon(SukoonCommercePaymentKind kind) => switch (kind) {
    SukoonCommercePaymentKind.card => Icons.credit_card_rounded,
    SukoonCommercePaymentKind.wallet => Icons.account_balance_wallet_rounded,
    SukoonCommercePaymentKind.cashOnDelivery => Icons.payments_rounded,
    SukoonCommercePaymentKind.installments => Icons.calendar_month_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.all(SukoonSpacing.md),
          child: _CheckoutRail(
            current: _step,
            onTapStep: (step) {
              if (step.index < _step.index) {
                setState(() => _step = step);
              }
            },
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: reduced ? Duration.zero : SukoonMotion.bloom,
            switchInCurve: SukoonMotion.travelCurve,
            transitionBuilder: (Widget child, Animation<double> anim) {
              return FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.04, 0),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              );
            },
            child: ListView(
              key: ValueKey<SukoonCommerceCheckoutStep>(_step),
              padding: const EdgeInsetsDirectional.fromSTEB(
                SukoonSpacing.md,
                0,
                SukoonSpacing.md,
                SukoonSpacing.lg,
              ),
              children: switch (_step) {
                SukoonCommerceCheckoutStep.address => _addressStep(context),
                SukoonCommerceCheckoutStep.payment => _paymentStep(context),
                SukoonCommerceCheckoutStep.review => _reviewStep(context),
              },
            ),
          ),
        ),
        Container(
          padding: EdgeInsetsDirectional.fromSTEB(
            SukoonSpacing.md,
            SukoonSpacing.sm,
            SukoonSpacing.md,
            SukoonSpacing.md + MediaQuery.paddingOf(context).bottom,
          ),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Row(
            children: <Widget>[
              if (_step != SukoonCommerceCheckoutStep.address) ...<Widget>[
                TextButton(onPressed: _back, child: const Text('رجوع')),
                const SizedBox(width: SukoonSpacing.xs),
              ],
              Expanded(
                child: FilledButton.icon(
                  onPressed: _canContinue ? _next : null,
                  icon: Icon(
                    _step == SukoonCommerceCheckoutStep.review
                        ? Icons.lock_rounded
                        : Icons.arrow_forward_rounded,
                  ),
                  label: Text(switch (_step) {
                    SukoonCommerceCheckoutStep.address => 'متابعة للدفع',
                    SukoonCommerceCheckoutStep.payment => 'مراجعة الطلب',
                    SukoonCommerceCheckoutStep.review =>
                      _placing
                          ? 'جارٍ تأكيد الطلب…'
                          : 'تأكيد الطلب • ${SukoonLifeFormat.money(_totals.total, currency: widget.currency)}',
                  }),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _addressStep(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return <Widget>[
      const SukoonLifeSectionTitle(
        title: 'عنوان التوصيل',
        subtitle: 'هنوصّل طلبك لفين؟',
      ),
      const SizedBox(height: SukoonSpacing.md),
      for (final SukoonCommerceAddress address in widget.addresses) ...<Widget>[
        _SelectableTile(
          selected: address.id == _address?.id,
          icon: address.label == 'البيت'
              ? Icons.home_rounded
              : Icons.business_rounded,
          title: address.label,
          subtitle: address.summary,
          detail: address.phone,
          badge: address.isDefault ? 'الافتراضي' : null,
          onTap: () => setState(() => _address = address),
        ),
        const SizedBox(height: SukoonSpacing.sm),
      ],
      if (widget.onAddAddress != null)
        TextButton.icon(
          onPressed: widget.onAddAddress,
          icon: const Icon(Icons.add_location_alt_rounded),
          label: const Text('إضافة عنوان جديد'),
        ),
      const SizedBox(height: SukoonSpacing.sm),
      Row(
        children: <Widget>[
          Icon(Icons.local_shipping_rounded, size: 18, color: scheme.primary),
          const SizedBox(width: SukoonSpacing.xs),
          Expanded(
            child: Text(
              _totals.shipping == 0
                  ? 'التوصيل مجاني — يصلك غدًا بإذن الله'
                  : 'التوصيل ${SukoonLifeFormat.money(_totals.shipping, currency: widget.currency)} — يصلك خلال يومين',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _paymentStep(BuildContext context) {
    return <Widget>[
      const SukoonLifeSectionTitle(
        title: 'وسيلة الدفع',
        subtitle: 'كل عمليات الدفع مشفّرة وآمنة',
      ),
      const SizedBox(height: SukoonSpacing.md),
      for (final SukoonCommercePaymentMethod method
          in widget.payments) ...<Widget>[
        _SelectableTile(
          selected: method.id == _payment?.id,
          icon: _paymentIcon(method.kind),
          title: method.label,
          subtitle: method.detail ?? '',
          badge: method.badge,
          onTap: () => setState(() => _payment = method),
        ),
        const SizedBox(height: SukoonSpacing.sm),
      ],
    ];
  }

  List<Widget> _reviewStep(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonCommerceTotals totals = _totals;
    return <Widget>[
      const SukoonLifeSectionTitle(title: 'مراجعة الطلب'),
      const SizedBox(height: SukoonSpacing.md),
      for (final SukoonCommerceCartLine line in widget.lines) ...<Widget>[
        Row(
          children: <Widget>[
            SukoonLifeThumb(
              width: 52,
              height: 52,
              image: line.product.images.isNotEmpty
                  ? line.product.images.first
                  : null,
              icon: line.product.galleryIcon,
              seed: line.product.gallerySeeds.isEmpty
                  ? 0
                  : line.product.gallerySeeds.first,
            ),
            const SizedBox(width: SukoonSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    line.product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    <String>[
                      if (line.variantSummary.isNotEmpty) line.variantSummary,
                      'الكمية ${SukoonLifeFormat.digits(line.quantity)}',
                    ].join(' • '),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              SukoonLifeFormat.money(line.total, currency: widget.currency),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: SukoonSpacing.sm),
      ],
      Divider(color: scheme.outlineVariant),
      const SizedBox(height: SukoonSpacing.sm),
      if (_address != null)
        _ReviewLine(
          icon: Icons.location_on_rounded,
          title: 'التوصيل إلى ${_address!.label}',
          subtitle: _address!.summary,
          onEdit: () =>
              setState(() => _step = SukoonCommerceCheckoutStep.address),
        ),
      const SizedBox(height: SukoonSpacing.sm),
      if (_payment != null)
        _ReviewLine(
          icon: _paymentIcon(_payment!.kind),
          title: _payment!.label,
          subtitle: _payment!.detail ?? '',
          onEdit: () =>
              setState(() => _step = SukoonCommerceCheckoutStep.payment),
        ),
      const SizedBox(height: SukoonSpacing.md),
      SukoonLifeCard(
        child: Column(
          children: <Widget>[
            _summaryRow(context, 'المجموع الفرعي', totals.subtotal),
            _summaryRow(
              context,
              'الشحن',
              totals.shipping,
              freeLabel: totals.shipping == 0,
            ),
            if (totals.discount > 0)
              _summaryRow(context, 'خصم الكوبون', -totals.discount),
            Divider(height: SukoonSpacing.md, color: scheme.outlineVariant),
            _summaryRow(context, 'الإجمالي', totals.total, bold: true),
          ],
        ),
      ),
    ];
  }

  Widget _summaryRow(
    BuildContext context,
    String label,
    double amount, {
    bool bold = false,
    bool freeLabel = false,
  }) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 2),
      child: Row(
        children: <Widget>[
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: bold ? scheme.onSurface : scheme.onSurfaceVariant,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            freeLabel
                ? 'مجاني'
                : SukoonLifeFormat.money(amount, currency: widget.currency),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: amount < 0 || freeLabel
                  ? scheme.primary
                  : scheme.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckoutRail extends StatelessWidget {
  const _CheckoutRail({required this.current, required this.onTapStep});

  final SukoonCommerceCheckoutStep current;
  final ValueChanged<SukoonCommerceCheckoutStep> onTapStep;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return Row(
      children: <Widget>[
        for (
          int i = 0;
          i < SukoonCommerceCheckoutStep.values.length;
          i++
        ) ...<Widget>[
          if (i > 0)
            Expanded(
              child: AnimatedContainer(
                duration: reduced ? Duration.zero : SukoonMotion.bloom,
                height: 3,
                margin: const EdgeInsetsDirectional.symmetric(horizontal: 6),
                decoration: ShapeDecoration(
                  color: i <= current.index
                      ? scheme.primary
                      : scheme.surfaceContainerHighest,
                  shape: const StadiumBorder(),
                ),
              ),
            ),
          Semantics(
            button: i < current.index,
            selected: i == current.index,
            label: 'خطوة ${SukoonCommerceCheckoutStep.values[i].label}',
            child: GestureDetector(
              onTap: () => onTapStep(SukoonCommerceCheckoutStep.values[i]),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  AnimatedContainer(
                    duration: reduced ? Duration.zero : SukoonMotion.quick,
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: i < current.index
                          ? scheme.primary
                          : i == current.index
                          ? scheme.primaryContainer
                          : scheme.surfaceContainerLow,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: i == current.index
                            ? scheme.primary
                            : scheme.outlineVariant,
                        width: i == current.index ? 2 : 1,
                      ),
                    ),
                    child: Icon(
                      i < current.index
                          ? Icons.check_rounded
                          : SukoonCommerceCheckoutStep.values[i].icon,
                      size: 20,
                      color: i < current.index
                          ? scheme.onPrimary
                          : i == current.index
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    SukoonCommerceCheckoutStep.values[i].label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: i == current.index
                          ? scheme.onSurface
                          : scheme.onSurfaceVariant,
                      fontWeight: i == current.index
                          ? FontWeight.w800
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SelectableTile extends StatelessWidget {
  const _SelectableTile({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.detail,
    this.badge,
  });

  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final String? detail;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      selected: selected,
      label: '$title، $subtitle',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: reduced ? Duration.zero : SukoonMotion.quick,
          curve: SukoonMotion.travelCurve,
          padding: const EdgeInsetsDirectional.all(SukoonSpacing.md),
          decoration: ShapeDecoration(
            color: selected
                ? scheme.primaryContainer.withValues(alpha: 0.6)
                : scheme.surfaceContainerLowest,
            shape: SukoonPetalBorder(
              side: BorderSide(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: selected ? 1.6 : 1,
              ),
            ),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: selected
                      ? scheme.primary
                      : scheme.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 21,
                  color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            title,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (badge != null) ...<Widget>[
                          const SizedBox(width: 6),
                          SukoonLifeChip(label: badge!),
                        ],
                      ],
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    if (detail != null)
                      Text(
                        detail!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: reduced ? Duration.zero : SukoonMotion.quick,
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? scheme.primary : null,
                  border: Border.all(
                    color: selected ? scheme.primary : scheme.outline,
                    width: 1.6,
                  ),
                ),
                child: selected
                    ? Icon(
                        Icons.check_rounded,
                        size: 15,
                        color: scheme.onPrimary,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewLine extends StatelessWidget {
  const _ReviewLine({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onEdit,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Row(
      children: <Widget>[
        Icon(icon, size: 20, color: scheme.primary),
        const SizedBox(width: SukoonSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle.isNotEmpty)
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        TextButton(onPressed: onEdit, child: const Text('تعديل')),
      ],
    );
  }
}

/// Order-tracking timeline with a pulsing seed at the current stage.
/// خط تتبّع الطلب مع بذرة نابضة عند المرحلة الحالية.
class SukoonCommerceOrderTracking extends StatelessWidget {
  const SukoonCommerceOrderTracking({
    super.key,
    required this.steps,
    required this.currentStage,
    this.orderId,
    this.etaLabel,
  });

  final List<SukoonCommerceOrderStep> steps;
  final SukoonCommerceOrderStage currentStage;
  final String? orderId;
  final String? etaLabel;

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
              Expanded(
                child: SukoonLifeSectionTitle(
                  title: 'تتبّع الطلب',
                  subtitle: orderId == null ? null : 'طلب رقم $orderId',
                ),
              ),
              if (etaLabel != null)
                SukoonLifeChip(
                  label: etaLabel!,
                  icon: Icons.schedule_rounded,
                  selected: true,
                ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.md),
          for (int i = 0; i < steps.length; i++)
            _TrackingRow(
              step: steps[i],
              state: steps[i].stage.index < currentStage.index
                  ? _TrackingState.done
                  : steps[i].stage.index == currentStage.index
                  ? _TrackingState.current
                  : _TrackingState.upcoming,
              isLast: i == steps.length - 1,
            ),
          if (currentStage == SukoonCommerceOrderStage.delivered) ...<Widget>[
            const SizedBox(height: SukoonSpacing.sm),
            Row(
              children: <Widget>[
                Icon(
                  Icons.celebration_rounded,
                  size: 18,
                  color: scheme.primary,
                ),
                const SizedBox(width: SukoonSpacing.xs),
                Text(
                  'طلبك وصل بالسلامة — بالهنا والشفا',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

enum _TrackingState { done, current, upcoming }

class _TrackingRow extends StatelessWidget {
  const _TrackingRow({
    required this.step,
    required this.state,
    required this.isLast,
  });

  final SukoonCommerceOrderStep step;
  final _TrackingState state;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color dotColor = switch (state) {
      _TrackingState.done => scheme.primary,
      _TrackingState.current => scheme.tertiary,
      _TrackingState.upcoming => scheme.surfaceContainerHighest,
    };
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Column(
            children: <Widget>[
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                  border: state == _TrackingState.current
                      ? Border.all(color: scheme.tertiaryContainer, width: 4)
                      : null,
                ),
                child: Icon(
                  switch (state) {
                    _TrackingState.done => Icons.check_rounded,
                    _TrackingState.current => Icons.local_shipping_rounded,
                    _TrackingState.upcoming => Icons.circle_outlined,
                  },
                  size: 16,
                  color: state == _TrackingState.upcoming
                      ? scheme.onSurfaceVariant
                      : scheme.onPrimary,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2.5,
                    margin: const EdgeInsetsDirectional.symmetric(vertical: 3),
                    decoration: ShapeDecoration(
                      color: state == _TrackingState.done
                          ? scheme.primary
                          : scheme.surfaceContainerHighest,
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
                top: 3,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          step.stage.label,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: state == _TrackingState.upcoming
                                ? scheme.onSurfaceVariant
                                : scheme.onSurface,
                            fontWeight: state == _TrackingState.current
                                ? FontWeight.w800
                                : FontWeight.w700,
                          ),
                        ),
                      ),
                      if (step.timeLabel != null)
                        Text(
                          step.timeLabel!,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                  Text(
                    <String>[
                      step.stage.detail,
                      if (step.location != null) step.location!,
                    ].join(' • '),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Wishlist grid with move-to-cart. شبكة المفضلة.
class SukoonCommerceWishlistGrid extends StatelessWidget {
  const SukoonCommerceWishlistGrid({
    super.key,
    required this.products,
    this.onTapProduct,
    this.onMoveToCart,
    this.onRemove,
    this.crossAxisCount = 2,
  });

  final List<SukoonCommerceProduct> products;
  final ValueChanged<SukoonCommerceProduct>? onTapProduct;
  final ValueChanged<SukoonCommerceProduct>? onMoveToCart;
  final ValueChanged<SukoonCommerceProduct>? onRemove;
  final int crossAxisCount;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    if (products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(SukoonSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.favorite_border_rounded,
                size: 56,
                color: scheme.onSurfaceVariant.withValues(alpha: 0.5),
              ),
              const SizedBox(height: SukoonSpacing.md),
              Text(
                'مفضلتك فاضية',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'اضغط القلب على أي منتج يعجبك وهيظهر هنا',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: SukoonSpacing.sm,
        crossAxisSpacing: SukoonSpacing.sm,
        childAspectRatio: 0.58,
      ),
      itemCount: products.length,
      itemBuilder: (BuildContext context, int i) {
        final SukoonCommerceProduct product = products[i];
        return SukoonCommerceProductCard(
          product: product,
          wishlisted: true,
          onTap: onTapProduct == null ? null : () => onTapProduct!(product),
          onAddToCart: onMoveToCart == null
              ? null
              : () => onMoveToCart!(product),
          onToggleWishlist: onRemove == null ? null : (_) => onRemove!(product),
        );
      },
    );
  }
}

/// Rating distribution bars (5★ → 1★). أشرطة توزيع التقييمات.
class SukoonCommerceRatingDistribution extends StatelessWidget {
  const SukoonCommerceRatingDistribution({
    super.key,
    required this.average,
    required this.totalCount,
    required this.distribution,
    this.onTapStar,
  });

  final double average;
  final int totalCount;

  /// Fractions for 5,4,3,2,1 stars. نسب النجوم من خمسة إلى واحدة.
  final List<double> distribution;
  final ValueChanged<int>? onTapStar;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              SukoonLifeFormat.digits(average.toStringAsFixed(1)),
              style: theme.textTheme.displaySmall?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
            SukoonLifeStarRating(rating: average, size: 15),
            const SizedBox(height: 3),
            Text(
              '${SukoonLifeFormat.compactCount(totalCount)} تقييم',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(width: SukoonSpacing.lg),
        Expanded(
          child: Column(
            children: <Widget>[
              for (int i = 0; i < 5; i++) ...<Widget>[
                Semantics(
                  button: onTapStar != null,
                  label:
                      '${SukoonLifeFormat.digits(5 - i)} نجوم: ${SukoonLifeFormat.digits(((i < distribution.length ? distribution[i] : 0) * 100).round())}٪',
                  child: GestureDetector(
                    onTap: onTapStar == null ? null : () => onTapStar!(5 - i),
                    child: Row(
                      children: <Widget>[
                        Text(
                          SukoonLifeFormat.digits(5 - i),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Icon(
                          Icons.star_rounded,
                          size: 13,
                          color: scheme.tertiary,
                        ),
                        const SizedBox(width: SukoonSpacing.xs),
                        Expanded(
                          child: SukoonLifeProgressBar(
                            value: i < distribution.length
                                ? distribution[i]
                                : 0,
                            height: 7,
                            color: scheme.tertiary,
                          ),
                        ),
                        const SizedBox(width: SukoonSpacing.xs),
                        SizedBox(
                          width: 40,
                          child: Text(
                            '${SukoonLifeFormat.digits(((i < distribution.length ? distribution[i] : 0) * 100).round())}٪',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (i < 4) const SizedBox(height: 6),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Reviews section: distribution summary + review cards with photo
/// thumbs and helpful votes. قسم التقييمات مع صور وتصويت مفيد.
class SukoonCommerceReviews extends StatefulWidget {
  const SukoonCommerceReviews({
    super.key,
    required this.reviews,
    this.average = 4.7,
    this.totalCount,
    this.distribution = SukoonCommerceSamples.ratingDistribution,
    this.onWriteReview,
    this.onPhotoTap,
  });

  final List<SukoonCommerceReview> reviews;
  final double average;
  final int? totalCount;
  final List<double> distribution;
  final VoidCallback? onWriteReview;
  final void Function(SukoonCommerceReview review, int photoIndex)? onPhotoTap;

  @override
  State<SukoonCommerceReviews> createState() => _SukoonCommerceReviewsState();
}

class _SukoonCommerceReviewsState extends State<SukoonCommerceReviews> {
  final Set<String> _helpfulVoted = <String>{};
  int? _starFilter;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<SukoonCommerceReview> visible = _starFilter == null
        ? widget.reviews
        : widget.reviews
              .where((SukoonCommerceReview r) => r.rating == _starFilter)
              .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SukoonLifeSectionTitle(
          title: 'آراء العملاء',
          actionLabel: widget.onWriteReview == null ? null : 'اكتب تقييمك',
          onAction: widget.onWriteReview,
        ),
        const SizedBox(height: SukoonSpacing.md),
        SukoonLifeCard(
          child: SukoonCommerceRatingDistribution(
            average: widget.average,
            totalCount: widget.totalCount ?? widget.reviews.length,
            distribution: widget.distribution,
            onTapStar: (int stars) => setState(
              () => _starFilter = _starFilter == stars ? null : stars,
            ),
          ),
        ),
        if (_starFilter != null) ...<Widget>[
          const SizedBox(height: SukoonSpacing.sm),
          Row(
            children: <Widget>[
              SukoonLifeChip(
                label:
                    'تقييمات ${SukoonLifeFormat.digits(_starFilter)} نجوم فقط',
                icon: Icons.filter_alt_rounded,
                selected: true,
                onTap: () => setState(() => _starFilter = null),
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Text(
                'اضغط للإلغاء',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: SukoonSpacing.md),
        if (visible.isEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              vertical: SukoonSpacing.lg,
            ),
            child: Text(
              'لا توجد تقييمات بهذا العدد من النجوم بعد',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        for (final SukoonCommerceReview review in visible) ...<Widget>[
          _ReviewCard(
            review: review,
            helpfulVoted: _helpfulVoted.contains(review.id),
            onHelpful: () => setState(() {
              if (_helpfulVoted.contains(review.id)) {
                _helpfulVoted.remove(review.id);
              } else {
                _helpfulVoted.add(review.id);
              }
            }),
            onPhotoTap: widget.onPhotoTap == null
                ? null
                : (int i) => widget.onPhotoTap!(review, i),
          ),
          const SizedBox(height: SukoonSpacing.sm),
        ],
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.review,
    required this.helpfulVoted,
    required this.onHelpful,
    this.onPhotoTap,
  });

  final SukoonCommerceReview review;
  final bool helpfulVoted;
  final VoidCallback onHelpful;
  final ValueChanged<int>? onPhotoTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int photoCount = review.photos.isNotEmpty
        ? review.photos.length
        : review.photoSeeds.length;
    return SukoonLifeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              SukoonLifeAvatar(name: review.author, size: 40),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            review.author,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (review.verifiedPurchase) ...<Widget>[
                          const SizedBox(width: 5),
                          Icon(
                            Icons.verified_rounded,
                            size: 15,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'شراء موثّق',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      <String?>[
                        review.dateLabel,
                        review.variantLabel,
                      ].whereType<String>().join(' • '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              SukoonLifeStarRating(rating: review.rating.toDouble(), size: 15),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          Text(
            review.text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurface,
              height: 1.55,
            ),
          ),
          if (photoCount > 0) ...<Widget>[
            const SizedBox(height: SukoonSpacing.sm),
            SizedBox(
              height: 72,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: photoCount,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: SukoonSpacing.xs),
                itemBuilder: (BuildContext context, int i) {
                  return GestureDetector(
                    onTap: onPhotoTap == null ? null : () => onPhotoTap!(i),
                    child: SukoonLifeThumb(
                      width: 72,
                      height: 72,
                      image: review.photos.isNotEmpty ? review.photos[i] : null,
                      icon: Icons.photo_camera_rounded,
                      seed: review.photoSeeds.isEmpty
                          ? i
                          : review.photoSeeds[i % review.photoSeeds.length],
                      semanticLabel:
                          'صورة من تقييم ${review.author} ${SukoonLifeFormat.digits(i + 1)}',
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: SukoonSpacing.sm),
          Semantics(
            button: true,
            selected: helpfulVoted,
            label: 'هل كان تقييم ${review.author} مفيدًا؟',
            child: GestureDetector(
              onTap: onHelpful,
              child: Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: SukoonSpacing.sm,
                  vertical: 6,
                ),
                decoration: ShapeDecoration(
                  color: helpfulVoted
                      ? scheme.primaryContainer
                      : scheme.surfaceContainerLow,
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: helpfulVoted
                          ? scheme.primary
                          : scheme.outlineVariant,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      helpfulVoted
                          ? Icons.thumb_up_rounded
                          : Icons.thumb_up_outlined,
                      size: 15,
                      color: helpfulVoted
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'مفيد (${SukoonLifeFormat.digits(review.helpfulCount + (helpfulVoted ? 1 : 0))})',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: helpfulVoted
                            ? scheme.onPrimaryContainer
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
    );
  }
}
