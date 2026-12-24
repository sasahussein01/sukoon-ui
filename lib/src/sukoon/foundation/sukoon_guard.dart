// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// حارس سكون — أدوات تخطيط «ضد أخطاء المبتدئين»: صفحة بهوامش مضبوطة،
// أقسام بإيقاع ثابت، مسافات من التوكنز، وتنبيهات تصميم في وضع التطوير.
// Sukoon Guard — beginner-proof layout helpers and design guardrails.

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../../icons.dart';
import '../../theme.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

/// يضع [SizedBox] بارتفاع [gap] بين كل عنصرين — لا قبل الأول ولا بعد
/// الأخير. هذا هو «إيقاع المسافات» الواحد الذي تستخدمه كل أدوات الحارس.
List<Widget> _spacedChildren(List<Widget> children, double gap) {
  if (children.length < 2 || gap == 0) {
    return children;
  }
  final List<Widget> spaced = <Widget>[];
  for (int i = 0; i < children.length; i++) {
    if (i > 0) {
      spaced.add(SizedBox(height: gap));
    }
    spaced.add(children[i]);
  }
  return spaced;
}

/// عمود بمسافات مضبوطة من توكنز سكون — بديل آمن عن تكرار `SizedBox`
/// يدويًا بين كل عنصرين (وهو أول ما يفسد إيقاع الشاشة عند المبتدئين).
///
/// ```dart
/// SukoonStack(
///   gap: SukoonSpacing.md, // الافتراضي 16 — جرّب sm/md/lg/xl فقط
///   children: [
///     Text('العنوان'),
///     Text('الوصف'),
///     FilledButton(onPressed: () {}, child: Text('ابدأ')),
///   ],
/// )
/// ```
///
/// المسافة تُزرع **بين** العناصر فقط، فلا حاجة لمسافة قبل أول عنصر أو
/// بعد آخر عنصر. العناصر تتمدد لعرض العمود افتراضيًا
/// ([CrossAxisAlignment.stretch]) حتى تصطف البطاقات والأزرار على حافة
/// واحدة؛ غيّر [crossAxisAlignment] فقط إن كنت تعرف لماذا.
class SukoonStack extends StatelessWidget {
  const SukoonStack({
    super.key,
    required this.children,
    this.gap = SukoonSpacing.md,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.mainAxisSize = MainAxisSize.min,
  }) : assert(gap >= 0, 'gap لا يمكن أن يكون سالبًا');

  /// العناصر من الأعلى إلى الأسفل.
  final List<Widget> children;

  /// المسافة العمودية بين كل عنصرين. الافتراضي [SukoonSpacing.md] ‏(16).
  ///
  /// نصيحة سكون: اختر من التوكنز فقط — `xs` ‏(8) للعناصر المتلاصقة،
  /// `md` ‏(16) للبطاقات، `xl` ‏(24) أو `xxl` ‏(32) بين الأقسام الكبيرة.
  /// الأرقام العشوائية مثل 13 أو 27 هي ما يجعل الشاشة تبدو «مش مظبوطة».
  final double gap;

  /// محاذاة العناصر أفقيًا. الافتراضي التمدد لعرض العمود كاملًا.
  final CrossAxisAlignment crossAxisAlignment;

  /// توزيع العناصر عموديًا داخل العمود.
  final MainAxisAlignment mainAxisAlignment;

  /// هل يأخذ العمود أقل ارتفاع ممكن أم كل الارتفاع المتاح؟
  final MainAxisSize mainAxisSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: mainAxisAlignment,
      mainAxisSize: mainAxisSize,
      crossAxisAlignment: crossAxisAlignment,
      children: _spacedChildren(children, gap),
    );
  }
}

/// قسم جاهز الإيقاع: نقطة بذرة ذهبية + عنوان (+ وصف اختياري) + زر إجراء
/// اختياري في الطرف، ثم المحتوى بمسافة ثابتة تحت العنوان.
///
/// ```dart
/// SukoonSection(
///   title: 'أصولي',
///   subtitle: 'آخر تحديث الآن',
///   actionLabel: 'عرض الكل',
///   onAction: () {},
///   child: SukoonStack(children: [/* بطاقات الأصول */]),
/// )
/// ```
///
/// لماذا؟ لأن كل شاشات الشركات الكبيرة مبنية من «أقسام» بنفس الإيقاع:
/// عنوان واضح، إجراء واحد في الطرف، ومحتوى تحته. [SukoonSection] يفرض
/// هذا الإيقاع فلا تنحرف العناوين ولا تتفاوت المسافات من شاشة لأخرى.
/// إن احتجت إجراءً مخصصًا بالكامل مرّره في [action] بدل
/// [actionLabel]/[onAction] (لا تجمع بينهما).
class SukoonSection extends StatelessWidget {
  const SukoonSection({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.action,
    this.actionLabel,
    this.onAction,
    this.spacing = SukoonSpacing.sm,
  }) : assert(
         action == null || actionLabel == null,
         'استخدم action أو actionLabel/onAction — لا تجمع بينهما',
       ),
       assert(
         (actionLabel == null) == (onAction == null),
         'actionLabel و onAction يأتيان معًا دائمًا',
       ),
       assert(spacing >= 0, 'spacing لا يمكن أن يكون سالبًا');

  /// عنوان القسم — قصير وواضح، مثل «أصولي» أو «إعدادات الحساب».
  final String title;

  /// محتوى القسم (بطاقة، قائمة، أو [SukoonStack]).
  final Widget child;

  /// سطر وصفي صغير تحت العنوان — اختياري، وسطر واحد يكفي.
  final String? subtitle;

  /// إجراء مخصص في طرف سطر العنوان (أيقونة، مبدّل…).
  final Widget? action;

  /// نص زر الإجراء الجاهز، مثل «عرض الكل». يتطلب [onAction].
  final String? actionLabel;

  /// ماذا يحدث عند ضغط زر الإجراء الجاهز. يتطلب [actionLabel].
  final VoidCallback? onAction;

  /// المسافة بين سطر العنوان والمحتوى. الافتراضي [SukoonSpacing.sm] ‏(12)
  /// — قريبة بما يكفي ليرتبط المحتوى بعنوانه بصريًا. لا تغيّرها إلا لسبب.
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Widget? trailing =
        action ??
        (actionLabel == null
            ? null
            : Semantics(
                button: true,
                label: actionLabel,
                child: SukoonPressable(
                  onTap: onAction,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(SukoonRadius.pill),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SukoonSpacing.sm + 2,
                        vertical: SukoonSpacing.xs,
                      ),
                      child: Text(
                        actionLabel!,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                ),
              ));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // نقطة البذرة توقّع سكون البصري — محاذاة مع سطر العنوان الأول.
            const Padding(
              padding: EdgeInsetsDirectional.only(
                top: 9,
                end: SukoonSpacing.xs,
              ),
              child: SukoonSeedDot(size: 8),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  if (subtitle != null) ...<Widget>[
                    const SizedBox(height: SukoonSpacing.xxs),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...<Widget>[
              const SizedBox(width: SukoonSpacing.sm),
              trailing,
            ],
          ],
        ),
        SizedBox(height: spacing),
        child,
      ],
    );
  }
}

/// غلاف صفحة «ضد الأخطاء» — بلا `Scaffold`: هوامش جانبية ثابتة 20،
/// عرض محتوى أقصى 640 في المنتصف (فلا تتمدد الشاشة بشكل قبيح على
/// التابلت/الديسكتوب)، منطقة آمنة [SafeArea]، وخلفية من الثيم.
///
/// ```dart
/// SukoonPage(
///   children: [
///     Text('أهلًا بك', style: Theme.of(context).textTheme.headlineMedium),
///     SukoonSection(title: 'أصولي', child: /* ... */),
///     SukoonSection(title: 'المعاملات', child: /* ... */),
///   ],
/// )
/// ```
///
/// افتراضيًا المحتوى قائمة قابلة للتمرير ([ListView]) بمسافة
/// [SukoonSpacing.xxl] ‏(32) بين الأقسام. لشاشة ثابتة قصيرة (تسجيل
/// دخول مثلًا) مرّر `scrollable: false` فيُبنى [Column] بدلًا من ذلك —
/// لكن تأكد أن المحتوى يناسب الشاشة، وإلا سيفيض (overflow).
///
/// ضع [SukoonPage] داخل جسم `Scaffold` أو كشاشة كاملة؛ الخلفية تمتد
/// خلف المنطقة الآمنة بينما يبقى المحتوى داخلها.
class SukoonPage extends StatelessWidget {
  const SukoonPage({
    super.key,
    required this.children,
    this.scrollable = true,
    this.gap = SukoonSpacing.xxl,
    this.maxContentWidth = defaultMaxContentWidth,
    this.backgroundColor,
    this.topPadding = SukoonSpacing.xl,
    this.bottomPadding = SukoonSpacing.xxl,
    this.safeArea = true,
    this.controller,
    this.physics,
  }) : assert(gap >= 0, 'gap لا يمكن أن يكون سالبًا'),
       assert(maxContentWidth > 0, 'maxContentWidth يجب أن يكون موجبًا'),
       assert(topPadding >= 0, 'topPadding لا يمكن أن يكون سالبًا'),
       assert(bottomPadding >= 0, 'bottomPadding لا يمكن أن يكون سالبًا');

  /// أقصى عرض للمحتوى — فوقه يبقى المحتوى في المنتصف بهوامش مريحة.
  static const double defaultMaxContentWidth = 640;

  /// الهامش الجانبي المفروض على كل صفحة سكون: [SukoonSpacing.page] ‏(20).
  static const double pageMargin = SukoonSpacing.page;

  /// أقسام الصفحة من الأعلى إلى الأسفل — عادة [SukoonSection]ات.
  final List<Widget> children;

  /// `true` (الافتراضي): [ListView] قابلة للتمرير.
  /// `false`: [Column] ثابتة لشاشة قصيرة لا تحتاج تمريرًا.
  final bool scrollable;

  /// المسافة بين أقسام الصفحة. الافتراضي [SukoonSpacing.xxl] ‏(32).
  final double gap;

  /// أقصى عرض للمحتوى. الافتراضي 640 — لا ترفعه إلا لشاشات عريضة فعلًا.
  final double maxContentWidth;

  /// لون خلفية الصفحة. الافتراضي من الثيم (`scaffoldBackgroundColor`).
  /// لا تمرّر لونًا عشوائيًا هنا؛ غيّر الـ preset بدلًا من ذلك.
  final Color? backgroundColor;

  /// حشوة علوية قبل أول قسم. الافتراضي [SukoonSpacing.xl] ‏(24).
  final double topPadding;

  /// حشوة سفلية بعد آخر قسم (فوق المنطقة الآمنة).
  /// الافتراضي [SukoonSpacing.xxl] ‏(32) — ارفعها إن كان أسفل الشاشة
  /// شريط تنقّل عائم حتى لا يغطي آخر محتوى.
  final double bottomPadding;

  /// احترام المنطقة الآمنة (النوتش وشريط الإيماءات). اتركها `true`.
  final bool safeArea;

  /// متحكم تمرير اختياري — لوضع [scrollable] فقط.
  final ScrollController? controller;

  /// فيزياء تمرير اختيارية — لوضع [scrollable] فقط.
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final EdgeInsets padding = EdgeInsets.fromLTRB(
      pageMargin,
      topPadding,
      pageMargin,
      bottomPadding,
    );
    final Widget content = scrollable
        ? ListView(
            controller: controller,
            physics: physics,
            padding: padding,
            children: _spacedChildren(children, gap),
          )
        : Padding(
            padding: padding,
            child: SukoonStack(
              gap: gap,
              mainAxisSize: MainAxisSize.min,
              children: children,
            ),
          );
    final Widget centered = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxContentWidth),
        child: content,
      ),
    );
    return ColoredBox(
      color: backgroundColor ?? theme.scaffoldBackgroundColor,
      child: safeArea ? SafeArea(child: centered) : centered,
    );
  }
}

/// حارس التصميم: شارة عائمة صغيرة أسفل بداية الشاشة (bottom-start)
/// تظهر **في وضع التطوير فقط** عندما يخالف الثيم قواعد سكون:
///
/// - تباين `onSurface` على `surface` أقل من 4.5:1 (نص صعب القراءة).
/// - تباين `onPrimary` على `primary` أقل من 4.5:1 (نص زر صعب القراءة).
/// - حجم خط نظام الجهاز أكبر من ‎×1.3‎ (اختبر أن شاشتك لا تفيض).
///
/// اضغط الشارة لتوسيع قائمة التنبيهات بالعربية، واضغط ثانية للإغلاق.
/// عند غياب التنبيهات أو إيقاف الحارس يُعرض [child] كما هو تمامًا —
/// بلا أي طبقة إضافية.
///
/// ```dart
/// SukoonApp(
///   home: SukoonGuard(child: HomeScreen()),
/// )
/// ```
///
/// [enabled] افتراضيًا [kDebugMode]، فيختفي الحارس تلقائيًا من نسخة
/// الإصدار. الدالتان [contrastRatio] و[checkTheme] نقيّتان وقابلتان
/// للاختبار في unit tests دون أي ويدجت.
class SukoonGuard extends StatefulWidget {
  const SukoonGuard({
    super.key,
    required this.child,
    this.enabled = kDebugMode,
  });

  /// الشاشة أو التطبيق المحمي — يُعرض كما هو عند سلامة التصميم.
  final Widget child;

  /// تفعيل الفحص والشارة. الافتراضي [kDebugMode] (تطوير فقط).
  final bool enabled;

  /// الحد الأدنى لتباين النص العادي حسب WCAG AA.
  static const double minimumContrast = 4.5;

  /// فوق هذا المضاعف لحجم خط النظام ينبّه الحارس لاختبار الفيض.
  static const double maxTextScale = 1.3;

  /// نسبة تباين WCAG بين لون أمامي [foreground] وخلفية [background]:
  /// من 1:1 (نفس اللون) إلى 21:1 (أسود على أبيض).
  ///
  /// الألوان شبه الشفافة تُدمج أولًا فوق ما تحتها (الأمامي فوق
  /// الخلفية، والخلفية فوق أبيض) حتى تعكس النسبة ما يراه المستخدم فعلًا.
  static double contrastRatio(Color foreground, Color background) {
    final Color bg = background.a >= 1
        ? background
        : _compositeOver(background, Colors.white);
    final Color fg = foreground.a >= 1
        ? foreground
        : _compositeOver(foreground, bg);
    final double fgLuminance = fg.computeLuminance();
    final double bgLuminance = bg.computeLuminance();
    final double lighter = math.max(fgLuminance, bgLuminance);
    final double darker = math.min(fgLuminance, bgLuminance);
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// يفحص [ColorScheme] ويعيد تنبيهات عربية جاهزة للعرض — قائمة فارغة
  /// تعني أن زوجي الألوان الأساسيين يجتازان تباين WCAG AA ‏(4.5:1).
  ///
  /// ```dart
  /// final warnings = SukoonGuard.checkTheme(Theme.of(context).colorScheme);
  /// assert(warnings.isEmpty, warnings.join('\n'));
  /// ```
  static List<String> checkTheme(ColorScheme scheme) {
    final List<String> warnings = <String>[];
    final double surfaceRatio = contrastRatio(scheme.onSurface, scheme.surface);
    if (surfaceRatio < minimumContrast) {
      warnings.add(
        'تباين النص الأساسي ضعيف: onSurface على surface نسبته '
        '${surfaceRatio.toStringAsFixed(2)}:1 والمطلوب '
        '$minimumContrast:1 على الأقل — غمّق لون النص أو فتّح الخلفية.',
      );
    }
    final double primaryRatio = contrastRatio(scheme.onPrimary, scheme.primary);
    if (primaryRatio < minimumContrast) {
      warnings.add(
        'تباين نص الزر الأساسي ضعيف: onPrimary على primary نسبته '
        '${primaryRatio.toStringAsFixed(2)}:1 والمطلوب '
        '$minimumContrast:1 على الأقل — اجعل نص الزر أفتح أو لون '
        'الزر أغمق.',
      );
    }
    return warnings;
  }

  /// تنبيه حجم خط النظام: قائمة فارغة ما دام [scale] عند ‎×1.3‎ أو أقل.
  static List<String> checkTextScale(double scale) {
    if (scale <= maxTextScale) {
      return const <String>[];
    }
    return <String>[
      'حجم خط النظام كبير (×${scale.toStringAsFixed(2)}) — جرّب هذه '
          'الشاشة بهذا الحجم وتأكد أن النصوص لا تفيض ولا تُقصّ. لا '
          'تُلغِ تكبير الخط؛ صمّم ليتّسع له.',
    ];
  }

  static Color _compositeOver(Color foreground, Color background) {
    final double alpha = foreground.a.clamp(0.0, 1.0);
    return Color.from(
      alpha: 1,
      red: foreground.r * alpha + background.r * (1 - alpha),
      green: foreground.g * alpha + background.g * (1 - alpha),
      blue: foreground.b * alpha + background.b * (1 - alpha),
    );
  }

  @override
  State<SukoonGuard> createState() => _SukoonGuardState();
}

class _SukoonGuardState extends State<SukoonGuard> {
  bool _expanded = false;

  static String _countLabel(int count) {
    if (count == 1) {
      return 'تنبيه تصميم واحد';
    }
    if (count == 2) {
      return 'تنبيها تصميم';
    }
    return '$count تنبيهات تصميم';
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return widget.child;
    }
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double textScale =
        (MediaQuery.maybeTextScalerOf(context)?.scale(10) ?? 10) / 10;
    final List<String> warnings = <String>[
      ...SukoonGuard.checkTheme(scheme),
      ...SukoonGuard.checkTextScale(textScale),
    ];
    if (warnings.isEmpty) {
      return widget.child;
    }
    return Stack(
      children: <Widget>[
        widget.child,
        PositionedDirectional(
          start: SukoonSpacing.md,
          bottom: SukoonSpacing.md,
          child: SafeArea(
            child: Directionality(
              textDirection:
                  Directionality.maybeOf(context) ?? TextDirection.rtl,
              child: Semantics(
                button: true,
                label: 'حارس سكون: ${_countLabel(warnings.length)}',
                hint: _expanded ? 'اضغط للإغلاق' : 'اضغط لعرض التنبيهات',
                child: SukoonPressable(
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: AnimatedSize(
                    duration: SukoonMotion.bloom,
                    curve: SukoonMotion.bloomCurve,
                    alignment: AlignmentDirectional.bottomStart,
                    child: _expanded
                        ? _expandedPanel(theme, scheme, warnings)
                        : _collapsedBadge(theme, scheme, warnings.length),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _collapsedBadge(ThemeData theme, ColorScheme scheme, int count) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(SukoonRadius.pill),
        border: Border.all(color: scheme.error.withValues(alpha: 0.35)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: SukoonSpacing.touch),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SukoonSpacing.md,
            vertical: SukoonSpacing.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.shield_outlined,
                size: 20,
                color: scheme.onErrorContainer,
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Text(
                'حارس سكون · ${_countLabel(count)}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onErrorContainer,
                ),
              ),
              const SizedBox(width: SukoonSpacing.xxs),
              Icon(
                Icons.expand_less_rounded,
                size: 18,
                color: scheme.onErrorContainer,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _expandedPanel(
    ThemeData theme,
    ColorScheme scheme,
    List<String> warnings,
  ) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceBright,
          borderRadius: SukoonRadius.petal,
          border: Border.all(color: scheme.outlineVariant),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.2),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(SukoonSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    Icons.warning_amber_rounded,
                    size: 20,
                    color: scheme.error,
                  ),
                  const SizedBox(width: SukoonSpacing.xs),
                  Expanded(
                    child: Text(
                      'حارس سكون — ${_countLabel(warnings.length)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.expand_more_rounded,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: SukoonSpacing.sm),
              for (int i = 0; i < warnings.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(height: SukoonSpacing.xs),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: 6,
                        end: SukoonSpacing.xs,
                      ),
                      child: SukoonSeedDot(size: 7, color: scheme.error),
                    ),
                    Expanded(
                      child: Text(
                        warnings[i],
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: SukoonSpacing.sm),
              Text(
                'اضغط للإغلاق — يظهر في وضع التطوير فقط، ولا يصل للمستخدم.',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
