// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 finance module (tools): loan calculator with real
// amortisation math, a stock watchlist with sparklines, and an invoice
// card with items, totals and a status stamp. Arabic RTL first,
// theme-token driven, reduced-motion aware.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../color_scheme.dart';
import '../../../divider.dart';
import '../../../icons.dart';
import '../../app/sukoon_app.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';
import '../sukoon_module_kit.dart';

/// حسابات القروض — pure loan math, exposed for reuse and tests.
abstract final class SukoonFinanceLoan {
  /// Monthly payment for [principal] at [annualRatePercent] over
  /// [years]: M = P·r(1+r)ⁿ / ((1+r)ⁿ − 1), r = monthly rate.
  static double monthlyPayment({
    required double principal,
    required double annualRatePercent,
    required double years,
  }) {
    final int months = (years * 12).round();
    if (principal <= 0 || months <= 0) {
      return 0;
    }
    final double r = annualRatePercent / 100 / 12;
    if (r == 0) {
      return principal / months;
    }
    final double factor = math.pow(1 + r, months).toDouble();
    return principal * r * factor / (factor - 1);
  }

  /// Total interest paid over the life of the loan.
  static double totalInterest({
    required double principal,
    required double annualRatePercent,
    required double years,
  }) {
    final int months = (years * 12).round();
    final double monthly = monthlyPayment(
      principal: principal,
      annualRatePercent: annualRatePercent,
      years: years,
    );
    return math.max(0, monthly * months - principal);
  }

  /// Remaining balance after [paidMonths] payments.
  static double balanceAfter({
    required double principal,
    required double annualRatePercent,
    required double years,
    required int paidMonths,
  }) {
    final double r = annualRatePercent / 100 / 12;
    final double monthly = monthlyPayment(
      principal: principal,
      annualRatePercent: annualRatePercent,
      years: years,
    );
    if (r == 0) {
      return math.max(0, principal - monthly * paidMonths);
    }
    final double factor = math.pow(1 + r, paidMonths).toDouble();
    return math.max(0, principal * factor - monthly * (factor - 1) / r);
  }
}

/// حاسبة القروض — loan calculator: amount / rate / years sliders,
/// monthly payment hero, principal-vs-interest split bar and totals.
class SukoonFinanceLoanCalculator extends StatefulWidget {
  const SukoonFinanceLoanCalculator({
    super.key,
    this.initialAmount = 200000,
    this.initialRatePercent = 12,
    this.initialYears = 5,
    this.currency = 'ج.م',
    this.title = 'حاسبة القرض',
    this.onChanged,
  });

  final double initialAmount;
  final double initialRatePercent;
  final double initialYears;
  final String currency;
  final String title;

  /// (amount, ratePercent, years, monthlyPayment).
  final void Function(
    double amount,
    double ratePercent,
    double years,
    double monthly,
  )?
  onChanged;

  @override
  State<SukoonFinanceLoanCalculator> createState() =>
      _SukoonFinanceLoanCalculatorState();
}

class _SukoonFinanceLoanCalculatorState
    extends State<SukoonFinanceLoanCalculator> {
  late double _amount;
  late double _rate;
  late double _years;

  @override
  void initState() {
    super.initState();
    _amount = widget.initialAmount.clamp(10000, 2000000);
    _rate = widget.initialRatePercent.clamp(0, 35);
    _years = widget.initialYears.clamp(1, 30);
  }

  double get _monthly => SukoonFinanceLoan.monthlyPayment(
    principal: _amount,
    annualRatePercent: _rate,
    years: _years,
  );

  double get _interest => SukoonFinanceLoan.totalInterest(
    principal: _amount,
    annualRatePercent: _rate,
    years: _years,
  );

  void _emit() => widget.onChanged?.call(_amount, _rate, _years, _monthly);

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final double total = _amount + _interest;
    final double principalShare = total <= 0 ? 1 : _amount / total;
    return SukoonModuleCard(
      seedDot: true,
      semanticLabel:
          '${widget.title}: قسط شهري '
          '${sukoonArMoney(_monthly, currency: widget.currency)} '
          'لمدة ${sukoonArNum(_years)} سنوات',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonModuleHeader(
            icon: Icons.calculate_outlined,
            title: widget.title,
            subtitle: 'حرّك المنزلقات وشاهد القسط يتغير بهدوء',
          ),
          const SizedBox(height: SukoonSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsetsDirectional.all(SukoonSpacing.md),
            decoration: ShapeDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: <Color>[
                  scheme.primaryContainer,
                  Color.lerp(
                    scheme.primaryContainer,
                    scheme.tertiaryContainer,
                    0.55,
                  )!,
                ],
              ),
              shape: const SukoonPetalBorder(
                radius: SukoonRadius.lg,
                seedRadius: SukoonRadius.xs,
              ),
            ),
            child: Column(
              children: <Widget>[
                Text(
                  'القسط الشهري',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sukoonArMoney(_monthly, currency: widget.currency),
                  style: context.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onPrimaryContainer,
                    height: 1.1,
                  ),
                ),
                Text(
                  'على ${sukoonArInt((_years * 12).round())} قسطًا',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          SukoonModuleSliderRow(
            icon: Icons.payments_outlined,
            label: 'مبلغ القرض',
            valueLabel: sukoonArMoney(_amount, currency: widget.currency),
            value: _amount,
            min: 10000,
            max: 2000000,
            divisions: 199,
            onChanged: (double v) {
              setState(() => _amount = (v / 10000).round() * 10000);
              _emit();
            },
          ),
          SukoonModuleSliderRow(
            icon: Icons.percent_rounded,
            label: 'الفائدة السنوية',
            valueLabel: '٪${sukoonArNum(_rate, decimals: 1)}',
            value: _rate,
            min: 0,
            max: 35,
            divisions: 70,
            color: scheme.tertiary,
            onChanged: (double v) {
              setState(() => _rate = v);
              _emit();
            },
          ),
          SukoonModuleSliderRow(
            icon: Icons.calendar_month_outlined,
            label: 'مدة السداد',
            valueLabel: _years == 1
                ? 'سنة واحدة'
                : _years == 2
                ? 'سنتان'
                : '${sukoonArInt(_years.round())} سنوات',
            value: _years,
            min: 1,
            max: 30,
            divisions: 29,
            color: scheme.secondary,
            onChanged: (double v) {
              setState(() => _years = v.roundToDouble());
              _emit();
            },
          ),
          const SizedBox(height: SukoonSpacing.xs),
          // Principal vs interest split.
          Semantics(
            container: true,
            label:
                'أصل القرض ${sukoonArPercent(principalShare)} والفوائد '
                '${sukoonArPercent(1 - principalShare)} من الإجمالي',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: SizedBox(
                height: 14,
                child: Row(
                  children: <Widget>[
                    Expanded(
                      flex: (principalShare * 1000).round().clamp(1, 999),
                      child: ColoredBox(color: scheme.primary),
                    ),
                    Expanded(
                      flex: ((1 - principalShare) * 1000).round().clamp(1, 999),
                      child: ColoredBox(color: scheme.tertiary),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              _SplitLegend(
                color: scheme.primary,
                label: 'أصل القرض',
                value: sukoonArMoney(_amount, currency: widget.currency),
              ),
              const Spacer(),
              _SplitLegend(
                color: scheme.tertiary,
                label: 'إجمالي الفوائد',
                value: sukoonArMoney(_interest, currency: widget.currency),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.xs),
          SukoonModuleInfoRow(
            icon: Icons.receipt_long_outlined,
            label: 'إجمالي ما ستدفعه',
            value: sukoonArMoney(total, currency: widget.currency),
            bold: true,
          ),
        ],
      ),
    );
  }
}

class _SplitLegend extends StatelessWidget {
  const _SplitLegend({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3.5),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          '$label: ',
          style: context.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: context.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

/// سهم في قائمة المتابعة — one watchlist stock.
class SukoonFinanceStock {
  const SukoonFinanceStock({
    required this.symbol,
    required this.name,
    required this.price,
    required this.changePercent,
    this.history = const <double>[],
    this.currency = 'ج.م',
  });

  final String symbol;
  final String name;
  final double price;

  /// Day change in percent, signed.
  final double changePercent;
  final List<double> history;
  final String currency;

  bool get up => changePercent >= 0;

  /// Absolute day change derived from price and percent.
  double get changeAmount {
    final double previous = price / (1 + changePercent / 100);
    return price - previous;
  }
}

/// قائمة متابعة الأسهم — stock watchlist rows with sparkline, price
/// and signed change; a market summary header on top.
class SukoonFinanceWatchlist extends StatelessWidget {
  const SukoonFinanceWatchlist({
    super.key,
    required this.stocks,
    this.title = 'قائمة المتابعة',
    this.onStockTap,
    this.onAddStock,
  });

  final List<SukoonFinanceStock> stocks;
  final String title;
  final ValueChanged<SukoonFinanceStock>? onStockTap;
  final VoidCallback? onAddStock;

  int get _gainers => stocks.where((SukoonFinanceStock s) => s.up).length;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return SukoonModuleCard(
      semanticLabel:
          '$title: ${sukoonArInt(stocks.length)} أسهم، '
          '${sukoonArInt(_gainers)} منها صاعدة اليوم',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonModuleHeader(
            icon: Icons.show_chart_rounded,
            title: title,
            subtitle: stocks.isEmpty
                ? 'تابع أسهمك المفضلة هنا'
                : '${sukoonArInt(_gainers)} صاعدة · '
                      '${sukoonArInt(stocks.length - _gainers)} هابطة اليوم',
            trailing: onAddStock == null
                ? null
                : SukoonModuleChip(
                    label: 'إضافة سهم',
                    icon: Icons.add_rounded,
                    selected: false,
                    onTap: onAddStock!,
                  ),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          if (stocks.isEmpty)
            const SukoonModuleEmpty(
              message: 'قائمتك فارغة، أضف سهمًا لمتابعته بهدوء',
              icon: Icons.show_chart_rounded,
            )
          else
            for (int i = 0; i < stocks.length; i++) ...<Widget>[
              _StockRow(
                stock: stocks[i],
                onTap: onStockTap == null ? null : () => onStockTap!(stocks[i]),
              ),
              if (i != stocks.length - 1)
                Divider(
                  height: 1,
                  color: scheme.outlineVariant.withValues(alpha: 0.55),
                ),
            ],
        ],
      ),
    );
  }
}

class _StockRow extends StatelessWidget {
  const _StockRow({required this.stock, this.onTap});

  final SukoonFinanceStock stock;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color trend = stock.up ? scheme.primary : scheme.error;
    final String sign = stock.up ? '+' : '−';
    final Widget row = Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 10),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: ShapeDecoration(
              color: trend.withValues(alpha: 0.11),
              shape: const SukoonPetalBorder(radius: 15, seedRadius: 6),
            ),
            child: Center(
              child: Text(
                stock.symbol.length > 4
                    ? stock.symbol.substring(0, 4)
                    : stock.symbol,
                style: context.textTheme.labelMedium?.copyWith(
                  color: trend,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: SukoonSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  stock.name,
                  style: context.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  stock.symbol,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (stock.history.length >= 2) ...<Widget>[
            SukoonModuleSparkline(
              points: stock.history,
              width: 72,
              height: 30,
              color: trend,
              semanticLabel: 'حركة سهم ${stock.name}',
            ),
            const SizedBox(width: SukoonSpacing.sm),
          ],
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                sukoonArMoney(
                  stock.price,
                  currency: stock.currency,
                  decimals: 2,
                ),
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 7,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: trend.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(SukoonRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      stock.up
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      size: 12,
                      color: trend,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '$sign${sukoonArNum(stock.changePercent.abs(), decimals: 2)}٪',
                      style: context.textTheme.labelMedium?.copyWith(
                        color: trend,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
    final Widget labelled = Semantics(
      container: true,
      label:
          'سهم ${stock.name}: السعر '
          '${sukoonArMoney(stock.price, currency: stock.currency, decimals: 2)}، '
          '${stock.up ? 'صاعد' : 'هابط'} بنسبة '
          '${sukoonArNum(stock.changePercent.abs(), decimals: 2)}٪',
      button: onTap != null,
      child: row,
    );
    return onTap == null
        ? labelled
        : SukoonPressable(onTap: onTap, child: labelled);
  }
}

/// حالة الفاتورة — invoice status with Arabic label.
enum SukoonFinanceInvoiceStatus {
  paid('مدفوعة', Icons.verified_outlined),
  pending('بانتظار الدفع', Icons.schedule_rounded),
  overdue('متأخرة', Icons.warning_amber_rounded),
  draft('مسودة', Icons.edit_note_rounded);

  const SukoonFinanceInvoiceStatus(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// بند في فاتورة — one invoice line item.
class SukoonFinanceInvoiceItem {
  const SukoonFinanceInvoiceItem({
    required this.label,
    required this.quantity,
    required this.unitPrice,
    this.note,
  });

  final String label;
  final double quantity;
  final double unitPrice;
  final String? note;

  double get total => quantity * unitPrice;
}

/// بطاقة فاتورة — invoice card: parties, items table, subtotal / tax /
/// discount / total, a rotated status stamp, and pay/share actions.
class SukoonFinanceInvoiceCard extends StatelessWidget {
  const SukoonFinanceInvoiceCard({
    super.key,
    required this.invoiceNumber,
    required this.items,
    this.fromLabel,
    this.toLabel,
    this.issuedLabel,
    this.dueLabel,
    this.taxPercent = 0,
    this.discount = 0,
    this.currency = 'ج.م',
    this.status = SukoonFinanceInvoiceStatus.pending,
    this.onPay,
    this.onShare,
  });

  final String invoiceNumber;
  final List<SukoonFinanceInvoiceItem> items;
  final String? fromLabel;
  final String? toLabel;
  final String? issuedLabel;
  final String? dueLabel;
  final double taxPercent;
  final double discount;
  final String currency;
  final SukoonFinanceInvoiceStatus status;
  final VoidCallback? onPay;
  final VoidCallback? onShare;

  double get subtotal =>
      items.fold(0, (double a, SukoonFinanceInvoiceItem i) => a + i.total);

  double get taxAmount => subtotal * taxPercent / 100;

  double get total => math.max(0, subtotal + taxAmount - discount);

  Color _statusColor(ColorScheme scheme) => switch (status) {
    SukoonFinanceInvoiceStatus.paid => scheme.primary,
    SukoonFinanceInvoiceStatus.pending => scheme.tertiary,
    SukoonFinanceInvoiceStatus.overdue => scheme.error,
    SukoonFinanceInvoiceStatus.draft => scheme.onSurfaceVariant,
  };

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color statusColor = _statusColor(scheme);
    return SukoonModuleCard(
      padding: EdgeInsetsDirectional.zero,
      semanticLabel:
          'فاتورة رقم $invoiceNumber، ${status.label}، الإجمالي '
          '${sukoonArMoney(total, currency: currency)}',
      child: Stack(
        children: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.all(SukoonSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: ShapeDecoration(
                        color: scheme.primary.withValues(alpha: 0.12),
                        shape: const SukoonPetalBorder(
                          radius: 15,
                          seedRadius: 6,
                        ),
                      ),
                      child: Icon(
                        Icons.receipt_long_outlined,
                        size: 22,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: SukoonSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'فاتورة $invoiceNumber',
                            style: context.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            <String>[
                              if (issuedLabel != null) 'صدرت $issuedLabel',
                              if (dueLabel != null) 'تستحق $dueLabel',
                            ].join(' · '),
                            style: context.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SukoonSeedDot(size: 7),
                  ],
                ),
                if (fromLabel != null || toLabel != null) ...<Widget>[
                  const SizedBox(height: SukoonSpacing.sm),
                  Row(
                    children: <Widget>[
                      if (fromLabel != null)
                        Expanded(
                          child: _PartyBlock(label: 'من', value: fromLabel!),
                        ),
                      if (toLabel != null)
                        Expanded(
                          child: _PartyBlock(label: 'إلى', value: toLabel!),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: SukoonSpacing.md),
                // Items header.
                Row(
                  children: <Widget>[
                    Expanded(
                      flex: 5,
                      child: Text(
                        'البند',
                        style: _headerStyle(context, scheme),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'الكمية',
                        textAlign: TextAlign.center,
                        style: _headerStyle(context, scheme),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        'الإجمالي',
                        textAlign: TextAlign.end,
                        style: _headerStyle(context, scheme),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Divider(color: scheme.outlineVariant),
                for (final SukoonFinanceInvoiceItem item in items) ...<Widget>[
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(vertical: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                item.label,
                                style: context.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${sukoonArMoney(item.unitPrice, currency: currency)} للوحدة'
                                '${item.note != null ? ' · ${item.note}' : ''}',
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            sukoonArNum(
                              item.quantity,
                              decimals: item.quantity % 1 == 0 ? 0 : 1,
                            ),
                            textAlign: TextAlign.center,
                            style: context.textTheme.bodyMedium,
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            sukoonArMoney(item.total, currency: currency),
                            textAlign: TextAlign.end,
                            style: context.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(
                    height: 1,
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ],
                const SizedBox(height: SukoonSpacing.sm),
                SukoonModuleInfoRow(
                  label: 'المجموع الفرعي',
                  value: sukoonArMoney(subtotal, currency: currency),
                ),
                if (taxPercent > 0)
                  SukoonModuleInfoRow(
                    label:
                        'ضريبة القيمة المضافة '
                        '(٪${sukoonArNum(taxPercent, decimals: taxPercent % 1 == 0 ? 0 : 1)})',
                    value: sukoonArMoney(taxAmount, currency: currency),
                  ),
                if (discount > 0)
                  SukoonModuleInfoRow(
                    label: 'خصم',
                    value: '−${sukoonArMoney(discount, currency: currency)}',
                    valueColor: scheme.primary,
                  ),
                Divider(color: scheme.outlineVariant),
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(vertical: 6),
                  child: Row(
                    children: <Widget>[
                      Text(
                        'الإجمالي المستحق',
                        style: context.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        sukoonArMoney(total, currency: currency),
                        style: context.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onPay != null || onShare != null) ...<Widget>[
                  const SizedBox(height: SukoonSpacing.sm),
                  Row(
                    children: <Widget>[
                      if (onPay != null &&
                          status != SukoonFinanceInvoiceStatus.paid)
                        Expanded(
                          child: SukoonModuleAction(
                            label: 'ادفع الآن',
                            icon: Icons.payments_outlined,
                            onTap: onPay,
                          ),
                        ),
                      if (onPay != null &&
                          status != SukoonFinanceInvoiceStatus.paid &&
                          onShare != null)
                        const SizedBox(width: SukoonSpacing.sm),
                      if (onShare != null)
                        Expanded(
                          child: SukoonModuleAction(
                            label: 'مشاركة الفاتورة',
                            icon: Icons.share_outlined,
                            filled: false,
                            onTap: onShare,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          // Rotated status stamp.
          PositionedDirectional(
            top: 74,
            end: SukoonSpacing.md,
            child: Transform.rotate(
              angle: -0.20,
              child: Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: SukoonSpacing.sm,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.08),
                  border: Border.all(color: statusColor, width: 1.8),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(status.icon, size: 15, color: statusColor),
                    const SizedBox(width: 4),
                    Text(
                      status.label,
                      style: context.textTheme.labelLarge?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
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

  TextStyle? _headerStyle(BuildContext context, ColorScheme scheme) => context
      .textTheme
      .labelMedium
      ?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w800);
}

class _PartyBlock extends StatelessWidget {
  const _PartyBlock({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Container(
      margin: const EdgeInsetsDirectional.only(end: SukoonSpacing.xs),
      padding: const EdgeInsetsDirectional.all(SukoonSpacing.sm),
      decoration: ShapeDecoration(
        color: scheme.surfaceContainerLow,
        shape: const SukoonPetalBorder(radius: 14, seedRadius: 6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: context.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
