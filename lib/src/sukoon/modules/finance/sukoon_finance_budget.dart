// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 finance module (budget): category budget planner with
// overspend states, an expense donut with legend, and savings-goal
// cards with add-funds. Arabic RTL first, theme-token driven,
// reduced-motion aware.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../color_scheme.dart';
import '../../../colors.dart';
import '../../../divider.dart';
import '../../../icons.dart';
import '../../app/sukoon_app.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';
import '../sukoon_module_kit.dart';

/// فئة ميزانية — one budget category: limit vs spent.
class SukoonFinanceBudgetCategory {
  const SukoonFinanceBudgetCategory({
    required this.id,
    required this.label,
    required this.limit,
    required this.spent,
    this.icon = Icons.category_outlined,
  });

  final String id;
  final String label;
  final double limit;
  final double spent;
  final IconData icon;

  double get fraction => limit <= 0 ? 0 : spent / limit;
  double get remaining => limit - spent;
  bool get overspent => spent > limit;
  bool get nearLimit => !overspent && fraction >= 0.85;
}

/// مخطط الميزانية — budget planner: monthly summary ring, then a row
/// per category with progress, remaining/overspent copy and state
/// colour. Tapping a category reports it to the host.
class SukoonFinanceBudgetPlanner extends StatelessWidget {
  const SukoonFinanceBudgetPlanner({
    super.key,
    required this.categories,
    this.title = 'ميزانية الشهر',
    this.currency = 'ج.م',
    this.onCategoryTap,
    this.onAddCategory,
  });

  final List<SukoonFinanceBudgetCategory> categories;
  final String title;
  final String currency;
  final ValueChanged<SukoonFinanceBudgetCategory>? onCategoryTap;
  final VoidCallback? onAddCategory;

  double get totalLimit => categories.fold(
    0,
    (double a, SukoonFinanceBudgetCategory c) => a + c.limit,
  );

  double get totalSpent => categories.fold(
    0,
    (double a, SukoonFinanceBudgetCategory c) => a + c.spent,
  );

  double get totalFraction =>
      totalLimit <= 0 ? 0 : (totalSpent / totalLimit).clamp(0.0, 1.0);

  int get overspentCount =>
      categories.where((SukoonFinanceBudgetCategory c) => c.overspent).length;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final List<Color> palette = sukoonModulePalette(scheme);
    final double remaining = totalLimit - totalSpent;
    return SukoonModuleCard(
      seedDot: true,
      semanticLabel:
          '$title: أنفقت ${sukoonArMoney(totalSpent, currency: currency)} '
          'من ${sukoonArMoney(totalLimit, currency: currency)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonModuleHeader(
            icon: Icons.account_balance_wallet_outlined,
            title: title,
            subtitle: overspentCount > 0
                ? 'تجاوزت الحد في ${sukoonArInt(overspentCount)} '
                      '${overspentCount == 1 ? 'فئة' : 'فئات'}، انتبه بهدوء'
                : 'كل الفئات داخل حدودها، أحسنت',
            trailing: onAddCategory == null
                ? null
                : Semantics(
                    button: true,
                    label: 'إضافة فئة ميزانية',
                    child: SukoonPressable(
                      onTap: onAddCategory,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: ShapeDecoration(
                          color: scheme.primary.withValues(alpha: 0.12),
                          shape: const SukoonPetalBorder(
                            radius: 14,
                            seedRadius: 6,
                          ),
                        ),
                        child: Icon(
                          Icons.add_rounded,
                          size: 20,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            children: <Widget>[
              SukoonModuleRing(
                value: totalFraction,
                size: 104,
                strokeWidth: 11,
                color: remaining < 0 ? scheme.error : scheme.primary,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      sukoonArPercent(totalFraction),
                      style: context.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                    Text(
                      'من الميزانية',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: SukoonSpacing.md),
              Expanded(
                child: Column(
                  children: <Widget>[
                    SukoonModuleInfoRow(
                      icon: Icons.south_west_rounded,
                      label: 'أنفقت حتى الآن',
                      value: sukoonArMoney(totalSpent, currency: currency),
                      bold: true,
                    ),
                    SukoonModuleInfoRow(
                      icon: Icons.flag_outlined,
                      label: 'إجمالي الحدود',
                      value: sukoonArMoney(totalLimit, currency: currency),
                    ),
                    SukoonModuleInfoRow(
                      icon: remaining < 0
                          ? Icons.warning_amber_rounded
                          : Icons.savings_outlined,
                      label: remaining < 0 ? 'تجاوزت بمقدار' : 'المتبقي لك',
                      value: sukoonArMoney(remaining.abs(), currency: currency),
                      valueColor: remaining < 0 ? scheme.error : scheme.primary,
                      bold: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.md),
          if (categories.isEmpty)
            const SukoonModuleEmpty(
              message: 'لا فئات ميزانية بعد، أضف أول فئة وابدأ بهدوء',
              icon: Icons.account_balance_wallet_outlined,
            )
          else
            for (int i = 0; i < categories.length; i++) ...<Widget>[
              _BudgetRow(
                category: categories[i],
                color: palette[i % palette.length],
                currency: currency,
                onTap: onCategoryTap == null
                    ? null
                    : () => onCategoryTap!(categories[i]),
              ),
              if (i != categories.length - 1)
                const SizedBox(height: SukoonSpacing.sm),
            ],
        ],
      ),
    );
  }
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({
    required this.category,
    required this.color,
    required this.currency,
    this.onTap,
  });

  final SukoonFinanceBudgetCategory category;
  final Color color;
  final String currency;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color stateColor = category.overspent
        ? scheme.error
        : category.nearLimit
        ? scheme.tertiary
        : color;
    final String stateLabel = category.overspent
        ? 'تجاوزت بـ ${sukoonArMoney(-category.remaining, currency: currency)}'
        : category.nearLimit
        ? 'اقتربت من الحد، تبقّى ${sukoonArMoney(category.remaining, currency: currency)}'
        : 'تبقّى ${sukoonArMoney(category.remaining, currency: currency)}';
    final Widget row = Container(
      padding: const EdgeInsetsDirectional.all(SukoonSpacing.sm),
      decoration: ShapeDecoration(
        color: category.overspent
            ? scheme.errorContainer.withValues(alpha: 0.45)
            : scheme.surfaceContainerLow,
        shape: SukoonPetalBorder(
          radius: SukoonRadius.md,
          seedRadius: 8,
          side: BorderSide(
            color: category.overspent
                ? scheme.error.withValues(alpha: 0.5)
                : scheme.outlineVariant,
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
                decoration: ShapeDecoration(
                  color: stateColor.withValues(alpha: 0.14),
                  shape: const SukoonPetalBorder(radius: 14, seedRadius: 6),
                ),
                child: Icon(category.icon, size: 20, color: stateColor),
              ),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      category.label,
                      style: context.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      stateLabel,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: category.overspent || category.nearLimit
                            ? stateColor
                            : scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    sukoonArMoney(category.spent, currency: currency),
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: category.overspent ? scheme.error : null,
                    ),
                  ),
                  Text(
                    'من ${sukoonArMoney(category.limit, currency: currency)}',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.xs),
          Stack(
            children: <Widget>[
              SukoonModuleBar(
                value: category.fraction.clamp(0.0, 1.0),
                height: 8,
                color: stateColor,
                semanticLabel: 'إنفاق ${category.label}',
              ),
              if (category.overspent)
                PositionedDirectional(
                  end: 0,
                  top: -3,
                  child: Icon(
                    Icons.warning_amber_rounded,
                    size: 15,
                    color: scheme.error,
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
          '${category.label}: أنفقت '
          '${sukoonArMoney(category.spent, currency: currency)} من '
          '${sukoonArMoney(category.limit, currency: currency)}، '
          '$stateLabel',
      button: onTap != null,
      child: row,
    );
    return onTap == null
        ? labelled
        : SukoonPressable(onTap: onTap, child: labelled);
  }
}

/// شريحة مصروفات — one slice of the expense donut.
class SukoonFinanceExpenseSlice {
  const SukoonFinanceExpenseSlice({
    required this.label,
    required this.amount,
    this.icon = Icons.category_outlined,
  });

  final String label;
  final double amount;
  final IconData icon;
}

/// دونات المصروفات — expense donut with animated arcs, centre total,
/// and a legend with shares; tapping a legend row highlights the slice.
class SukoonFinanceExpenseDonut extends StatefulWidget {
  const SukoonFinanceExpenseDonut({
    super.key,
    required this.slices,
    this.title = 'أين ذهبت أموالك؟',
    this.currency = 'ج.م',
    this.onSliceTap,
  });

  final List<SukoonFinanceExpenseSlice> slices;
  final String title;
  final String currency;
  final ValueChanged<SukoonFinanceExpenseSlice>? onSliceTap;

  @override
  State<SukoonFinanceExpenseDonut> createState() =>
      _SukoonFinanceExpenseDonutState();
}

class _SukoonFinanceExpenseDonutState extends State<SukoonFinanceExpenseDonut> {
  int _highlight = -1;

  double get _total => widget.slices.fold(
    0,
    (double a, SukoonFinanceExpenseSlice s) => a + s.amount,
  );

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final List<Color> palette = sukoonModulePalette(scheme);
    final SukoonFinanceExpenseSlice? highlighted =
        _highlight >= 0 && _highlight < widget.slices.length
        ? widget.slices[_highlight]
        : null;
    return SukoonModuleCard(
      semanticLabel:
          '${widget.title} الإجمالي '
          '${sukoonArMoney(_total, currency: widget.currency)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonModuleHeader(
            icon: Icons.pie_chart_outline_rounded,
            title: widget.title,
            subtitle: 'توزيع مصروفاتك على الفئات',
          ),
          const SizedBox(height: SukoonSpacing.md),
          if (widget.slices.isEmpty || _total <= 0)
            const SukoonModuleEmpty(
              message: 'لا مصروفات مسجلة بعد في هذه الفترة',
              icon: Icons.pie_chart_outline_rounded,
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: sukoonModuleMotion(context, SukoonMotion.settle),
                  curve: SukoonMotion.travelCurve,
                  builder: (BuildContext context, double t, Widget? _) {
                    return SizedBox(
                      width: 148,
                      height: 148,
                      child: Stack(
                        alignment: Alignment.center,
                        children: <Widget>[
                          CustomPaint(
                            size: const Size.square(148),
                            painter: _DonutPainter(
                              fractions: widget.slices
                                  .map(
                                    (SukoonFinanceExpenseSlice s) =>
                                        s.amount / _total,
                                  )
                                  .toList(),
                              colors: <Color>[
                                for (int i = 0; i < widget.slices.length; i++)
                                  palette[i % palette.length],
                              ],
                              progress: t,
                              highlight: _highlight,
                              track: scheme.surfaceContainerHighest,
                              seed: scheme.tertiary,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                highlighted?.label ?? 'الإجمالي',
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                sukoonArMoney(
                                  highlighted?.amount ?? _total,
                                  currency: widget.currency,
                                ),
                                style: context.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (highlighted != null)
                                Text(
                                  sukoonArPercent(highlighted.amount / _total),
                                  style: context.textTheme.labelMedium
                                      ?.copyWith(
                                        color: scheme.primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(width: SukoonSpacing.md),
                Expanded(
                  child: Column(
                    children: <Widget>[
                      for (
                        int i = 0;
                        i < widget.slices.length;
                        i++
                      ) ...<Widget>[
                        _LegendRow(
                          slice: widget.slices[i],
                          share: widget.slices[i].amount / _total,
                          color: palette[i % palette.length],
                          currency: widget.currency,
                          highlighted: i == _highlight,
                          onTap: () {
                            setState(
                              () => _highlight = _highlight == i ? -1 : i,
                            );
                            widget.onSliceTap?.call(widget.slices[i]);
                          },
                        ),
                        if (i != widget.slices.length - 1)
                          Divider(
                            height: 1,
                            color: scheme.outlineVariant.withValues(
                              alpha: 0.55,
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.fractions,
    required this.colors,
    required this.progress,
    required this.highlight,
    required this.track,
    required this.seed,
  });

  final List<double> fractions;
  final List<Color> colors;
  final double progress;
  final int highlight;
  final Color track;
  final Color seed;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    const double stroke = 21;
    final double radius = (size.shortestSide - stroke - 8) / 2;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track.withValues(alpha: 0.6),
    );
    double start = -math.pi / 2;
    const double gap = 0.035;
    for (int i = 0; i < fractions.length; i++) {
      final double sweep = fractions[i] * math.pi * 2 * progress;
      final bool dimmed = highlight >= 0 && highlight != i;
      if (sweep > gap) {
        canvas.drawArc(
          rect,
          start + gap / 2,
          sweep - gap,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = highlight == i ? stroke + 6 : stroke
            ..strokeCap = StrokeCap.butt
            ..color = colors[i].withValues(alpha: dimmed ? 0.28 : 1),
        );
      }
      start += fractions[i] * math.pi * 2 * progress;
    }
    canvas.drawCircle(center, 4, Paint()..color = seed);
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.fractions != fractions ||
      old.progress != progress ||
      old.highlight != highlight;
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.slice,
    required this.share,
    required this.color,
    required this.currency,
    required this.highlighted,
    required this.onTap,
  });

  final SukoonFinanceExpenseSlice slice;
  final double share;
  final Color color;
  final String currency;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Semantics(
      button: true,
      selected: highlighted,
      label:
          '${slice.label}: ${sukoonArMoney(slice.amount, currency: currency)}، '
          '${sukoonArPercent(share)} من المصروفات',
      child: SukoonPressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: SukoonSpacing.xs,
            vertical: 8,
          ),
          decoration: ShapeDecoration(
            color: highlighted
                ? color.withValues(alpha: 0.11)
                : Colors.transparent,
            shape: const SukoonPetalBorder(radius: 13, seedRadius: 5),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(4),
                    bottomRight: Radius.circular(4),
                    bottomLeft: Radius.circular(1.5),
                  ),
                ),
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Expanded(
                child: Text(
                  slice.label,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: highlighted ? FontWeight.w800 : FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                sukoonArPercent(share),
                style: context.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Text(
                sukoonArMoney(slice.amount, currency: currency),
                style: context.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// هدف ادخار — one savings goal.
class SukoonFinanceSavingsGoal {
  const SukoonFinanceSavingsGoal({
    required this.id,
    required this.label,
    required this.target,
    required this.saved,
    this.icon = Icons.savings_outlined,
    this.deadlineLabel,
  });

  final String id;
  final String label;
  final double target;
  final double saved;
  final IconData icon;
  final String? deadlineLabel;

  double get fraction => target <= 0 ? 0 : (saved / target).clamp(0.0, 1.0);
  double get remaining => math.max(0, target - saved);
  bool get reached => saved >= target && target > 0;

  SukoonFinanceSavingsGoal copyWith({double? saved}) =>
      SukoonFinanceSavingsGoal(
        id: id,
        label: label,
        target: target,
        saved: saved ?? this.saved,
        icon: icon,
        deadlineLabel: deadlineLabel,
      );
}

/// بطاقة هدف ادخار — savings goal card with ring, amounts, quick
/// add-funds chips and a custom amount stepper.
class SukoonFinanceSavingsGoalCard extends StatefulWidget {
  const SukoonFinanceSavingsGoalCard({
    super.key,
    required this.goal,
    this.currency = 'ج.م',
    this.quickAmounts = const <double>[100, 500, 1000],
    this.onAddFunds,
    this.onTap,
  });

  final SukoonFinanceSavingsGoal goal;
  final String currency;
  final List<double> quickAmounts;

  /// Called with the new saved total after adding funds.
  final ValueChanged<double>? onAddFunds;
  final VoidCallback? onTap;

  @override
  State<SukoonFinanceSavingsGoalCard> createState() =>
      _SukoonFinanceSavingsGoalCardState();
}

class _SukoonFinanceSavingsGoalCardState
    extends State<SukoonFinanceSavingsGoalCard> {
  late double _saved;

  @override
  void initState() {
    super.initState();
    _saved = widget.goal.saved;
  }

  @override
  void didUpdateWidget(SukoonFinanceSavingsGoalCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.goal.saved != widget.goal.saved) {
      _saved = widget.goal.saved;
    }
  }

  SukoonFinanceSavingsGoal get _goal => widget.goal.copyWith(saved: _saved);

  void _add(double amount) {
    setState(() {
      _saved = math.min(_saved + amount, widget.goal.target);
    });
    widget.onAddFunds?.call(_saved);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final SukoonFinanceSavingsGoal goal = _goal;
    return SukoonModuleCard(
      onTap: widget.onTap,
      semanticLabel:
          'هدف ادخار ${goal.label}: ادخرت '
          '${sukoonArMoney(goal.saved, currency: widget.currency)} من '
          '${sukoonArMoney(goal.target, currency: widget.currency)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              SukoonModuleRing(
                value: goal.fraction,
                size: 76,
                strokeWidth: 9,
                color: goal.reached ? scheme.tertiary : scheme.primary,
                child: Icon(
                  goal.reached ? Icons.emoji_events_outlined : goal.icon,
                  size: 24,
                  color: goal.reached ? scheme.tertiary : scheme.primary,
                ),
              ),
              const SizedBox(width: SukoonSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      goal.label,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      goal.reached
                          ? 'وصلت إلى هدفك، استمتع بهدوء'
                          : 'تبقّى ${sukoonArMoney(goal.remaining, currency: widget.currency)}'
                                '${goal.deadlineLabel != null ? ' · حتى ${goal.deadlineLabel}' : ''}',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: goal.reached
                            ? scheme.tertiary
                            : scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: <Widget>[
                        Text(
                          sukoonArMoney(goal.saved, currency: widget.currency),
                          style: context.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                        ),
                        Text(
                          ' / ${sukoonArMoney(goal.target, currency: widget.currency)}',
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          sukoonArPercent(goal.fraction),
                          style: context.textTheme.titleSmall?.copyWith(
                            color: scheme.tertiary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          SukoonModuleBar(
            value: goal.fraction,
            semanticLabel: 'تقدّم هدف ${goal.label}',
          ),
          if (!goal.reached) ...<Widget>[
            const SizedBox(height: SukoonSpacing.sm),
            Row(
              children: <Widget>[
                Icon(
                  Icons.add_circle_outline_rounded,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 5),
                Text(
                  'أضف مبلغًا',
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                for (final double amount in widget.quickAmounts) ...<Widget>[
                  _QuickAmountChip(
                    label:
                        '+${sukoonArMoney(amount, currency: widget.currency)}',
                    onTap: () => _add(amount),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickAmountChip extends StatelessWidget {
  const _QuickAmountChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Semantics(
      button: true,
      label: 'إضافة $label إلى الهدف',
      child: SukoonPressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: SukoonSpacing.sm,
            vertical: 7,
          ),
          decoration: ShapeDecoration(
            color: scheme.primary.withValues(alpha: 0.11),
            shape: SukoonPetalBorder(
              radius: SukoonRadius.pill,
              seedRadius: SukoonRadius.pill,
              side: BorderSide(color: scheme.primary.withValues(alpha: 0.35)),
            ),
          ),
          child: Text(
            label,
            style: context.textTheme.labelLarge?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

/// قائمة أهداف الادخار — savings goals list with an overall summary.
class SukoonFinanceSavingsGoals extends StatelessWidget {
  const SukoonFinanceSavingsGoals({
    super.key,
    required this.goals,
    this.title = 'أهداف الادخار',
    this.currency = 'ج.م',
    this.onAddFunds,
    this.onGoalTap,
    this.onAddGoal,
  });

  final List<SukoonFinanceSavingsGoal> goals;
  final String title;
  final String currency;

  /// (goal, newSavedTotal).
  final void Function(SukoonFinanceSavingsGoal goal, double newSaved)?
  onAddFunds;
  final ValueChanged<SukoonFinanceSavingsGoal>? onGoalTap;
  final VoidCallback? onAddGoal;

  double get _totalSaved =>
      goals.fold(0, (double a, SukoonFinanceSavingsGoal g) => a + g.saved);

  double get _totalTarget =>
      goals.fold(0, (double a, SukoonFinanceSavingsGoal g) => a + g.target);

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'ادخرت ${sukoonArMoney(_totalSaved, currency: currency)} '
                    'من ${sukoonArMoney(_totalTarget, currency: currency)} '
                    'في ${sukoonArInt(goals.length)} أهداف',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (onAddGoal != null)
              SukoonModuleChip(
                label: 'هدف جديد',
                icon: Icons.add_rounded,
                selected: false,
                onTap: onAddGoal!,
              ),
          ],
        ),
        const SizedBox(height: SukoonSpacing.sm),
        if (goals.isEmpty)
          const SukoonModuleCard(
            child: SukoonModuleEmpty(
              message: 'لا أهداف ادخار بعد، حلمك الأول ينتظر بذرة صغيرة',
              icon: Icons.savings_outlined,
            ),
          )
        else
          for (int i = 0; i < goals.length; i++) ...<Widget>[
            SukoonFinanceSavingsGoalCard(
              goal: goals[i],
              currency: currency,
              onAddFunds: onAddFunds == null
                  ? null
                  : (double v) => onAddFunds!(goals[i], v),
              onTap: onGoalTap == null ? null : () => onGoalTap!(goals[i]),
            ),
            if (i != goals.length - 1) const SizedBox(height: SukoonSpacing.sm),
          ],
      ],
    );
  }
}
