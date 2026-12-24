// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// فخامة سكون الهادئة — إعدادات جاهزة «مستحيلة الإفساد»: ثيمان فاخران
// (فحمي الوكيل / فاتح هادئ)، حارس تصميم V2 يفحص التباين وإيقاع المسافات
// والأيقونات والتسلسل النصي، وصفحة بهوامش مفروضة.
// Sukoon Luxury (v9): foolproof luxury presets, Guard V2 design checks
// with a debug overlay, and anti-ugly spacing helpers. Builds on
// [SukoonGuard] (v1) instead of duplicating it: contrast math is reused,
// checks and presentation are new.

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../../icons.dart';
import '../../text_theme.dart';
import '../../theme.dart';
import '../sukoon_shapes.dart';
import '../sukoon_theme.dart';
import '../sukoon_tokens.dart';
import 'sukoon_guard.dart';

// ---------------------------------------------------------------------------
// Tokens + presets
// ---------------------------------------------------------------------------

/// ألوان إعداد فاخر واحد — كل ما تحتاجه الشاشة، لا أكثر.
/// The complete color token set behind a luxury preset. Pass your own to
/// [SukoonLuxury.fromTokens] and the rest of the system (shapes, type,
/// motion) stays Sukoon; only the material changes.
class SukoonLuxuryTokens {
  const SukoonLuxuryTokens({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceLow,
    required this.surfaceHigh,
    required this.ink,
    required this.muted,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.seed,
    required this.onSeed,
    required this.seedContainer,
    required this.outline,
    required this.outlineVariant,
    required this.error,
    required this.onError,
  });

  final Brightness brightness;

  /// Page background — the quietest color on screen.
  final Color background;

  /// Card / sheet surface, one tonal step above [background].
  final Color surface;

  /// Recessed surface (wells, tracks, grouped rows).
  final Color surfaceLow;

  /// Raised surface (menus, floating pills, dialogs).
  final Color surfaceHigh;

  /// Primary text ink.
  final Color ink;

  /// Secondary text. Still ≥ 4.5:1 on [background] in both presets —
  /// "muted" must never mean "unreadable".
  final Color muted;

  /// Sage-teal primary action color.
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;

  /// The golden seed accent. Use sparingly: one seed per view is luxury,
  /// ten seeds is confetti.
  final Color seed;
  final Color onSeed;
  final Color seedContainer;

  /// Hairline borders. Luxury separates with hairlines, not shadows.
  final Color outline;
  final Color outlineVariant;

  final Color error;
  final Color onError;

  /// فحمي الوكيل: charcoal stone with a sage breath and a gold seed —
  /// built for agent/AI surfaces, lock-screen cards and night use.
  static const SukoonLuxuryTokens agentDark = SukoonLuxuryTokens(
    brightness: Brightness.dark,
    background: Color(0xFF101412),
    surface: Color(0xFF191F1C),
    surfaceLow: Color(0xFF141916),
    surfaceHigh: Color(0xFF232B27),
    ink: Color(0xFFF2F0E8),
    muted: Color(0xFFA9B5AC),
    primary: Color(0xFF8FD8C0),
    onPrimary: Color(0xFF0A2B21),
    primaryContainer: Color(0xFF1E4A3C),
    onPrimaryContainer: Color(0xFFC9EBDD),
    seed: Color(0xFFE4B96E),
    onSeed: Color(0xFF3A2A0E),
    seedContainer: Color(0xFF4A3A1C),
    outline: Color(0xFF333E38),
    outlineVariant: Color(0xFF262F2A),
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
  );

  /// الفاتح الهادئ: warm ivory, deep sage-teal, restrained gold —
  /// the calm daylight flagship.
  static const SukoonLuxuryTokens calmLight = SukoonLuxuryTokens(
    brightness: Brightness.light,
    background: Color(0xFFF7F3EA),
    surface: Color(0xFFFFFDF7),
    surfaceLow: Color(0xFFFBF7EE),
    surfaceHigh: Color(0xFFEEE7D6),
    ink: Color(0xFF1B2420),
    muted: Color(0xFF55645B),
    primary: Color(0xFF0B6552),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD9EADF),
    onPrimaryContainer: Color(0xFF0F3A2F),
    seed: Color(0xFF9A6B1A),
    onSeed: Color(0xFFFFFFFF),
    seedContainer: Color(0xFFF6E7C8),
    outline: Color(0xFFD5CCB6),
    outlineVariant: Color(0xFFE6DEC9),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
  );
}

/// إعدادات الفخامة الجاهزة — سطر واحد وتصميمك مضبوط.
///
/// ```dart
/// MaterialApp(
///   theme: SukoonLuxury.calmLight(),
///   darkTheme: SukoonLuxury.agentDark(),
/// )
/// ```
///
/// Both presets keep the full Sukoon component styling (petal shapes,
/// Seed Bloom, Arabic type) and only re-material the colors, so every
/// component stays coordinated. Both pass [SukoonGuardV2.checkTheme]
/// with zero issues — that is the point of "foolproof".
abstract final class SukoonLuxury {
  /// فحمي الوكيل — charcoal agent-dark luxury theme.
  static ThemeData agentDark() => fromTokens(SukoonLuxuryTokens.agentDark);

  /// الفاتح الهادئ — calm ivory luxury theme.
  static ThemeData calmLight() => fromTokens(SukoonLuxuryTokens.calmLight);

  /// The [ColorScheme] for [tokens], if you need raw colors.
  static ColorScheme colorScheme(SukoonLuxuryTokens tokens) {
    final bool dark = tokens.brightness == Brightness.dark;
    return ColorScheme(
      brightness: tokens.brightness,
      primary: tokens.primary,
      onPrimary: tokens.onPrimary,
      primaryContainer: tokens.primaryContainer,
      onPrimaryContainer: tokens.onPrimaryContainer,
      secondary: tokens.muted,
      onSecondary: dark ? const Color(0xFF1C2A23) : Colors.white,
      secondaryContainer: tokens.surfaceHigh,
      onSecondaryContainer: tokens.ink,
      tertiary: tokens.seed,
      onTertiary: tokens.onSeed,
      tertiaryContainer: tokens.seedContainer,
      onTertiaryContainer: dark
          ? const Color(0xFFF6E7C8)
          : const Color(0xFF3A2A0E),
      error: tokens.error,
      onError: tokens.onError,
      errorContainer: dark ? const Color(0xFF8C1D18) : const Color(0xFFF9DEDC),
      onErrorContainer: dark
          ? const Color(0xFFF9DEDC)
          : const Color(0xFF410E0B),
      surface: tokens.surface,
      onSurface: tokens.ink,
      surfaceDim: tokens.background,
      surfaceBright: tokens.surface,
      surfaceContainerLowest: tokens.background,
      surfaceContainerLow: tokens.surfaceLow,
      surfaceContainer: tokens.surface,
      surfaceContainerHigh: tokens.surfaceHigh,
      surfaceContainerHighest: tokens.surfaceHigh,
      onSurfaceVariant: tokens.muted,
      outline: tokens.outline,
      outlineVariant: tokens.outlineVariant,
      shadow: const Color(0xFF000000),
      scrim: const Color(0xFF000000),
      inverseSurface: dark ? tokens.ink : const Color(0xFF232B27),
      onInverseSurface: dark ? tokens.background : tokens.ink,
      inversePrimary: dark ? const Color(0xFF0B6552) : const Color(0xFF8FD8C0),
      surfaceTint: Colors.transparent,
    );
  }

  /// Builds a full Sukoon [ThemeData] re-materialed with [tokens].
  static ThemeData fromTokens(SukoonLuxuryTokens tokens) {
    final bool dark = tokens.brightness == Brightness.dark;
    final ThemeData base = dark ? SukoonTheme.dark() : SukoonTheme.light();
    final ColorScheme scheme = colorScheme(tokens);
    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: tokens.background,
      canvasColor: tokens.background,
      dividerColor: tokens.outlineVariant,
      textTheme: base.textTheme
          .apply(bodyColor: tokens.ink, displayColor: tokens.ink)
          .copyWith(
            bodySmall: base.textTheme.bodySmall?.copyWith(color: tokens.muted),
            labelSmall: base.textTheme.labelSmall?.copyWith(
              color: tokens.muted,
            ),
          ),
    );
  }
}

// ---------------------------------------------------------------------------
// Rhythm helpers
// ---------------------------------------------------------------------------

/// إيقاع المسافات الفاخر — أربعة أرقام فقط، وكلها من شبكة الـ4.
///
/// Luxury spacing is restraint: pick from these four values and the
/// screen cannot look "off". Anything else is caught by
/// [SukoonGuardV2.checkSpacing].
abstract final class SukoonRhythm {
  /// Between tightly-related lines (title → subtitle).
  static const double tight = 8;

  /// Between items in a group (rows, chips, small cards).
  static const double item = 12;

  /// Between blocks inside a section.
  static const double block = 20;

  /// Between sections — the big breath.
  static const double section = 32;

  /// Page side margin on phones.
  static const double margin = 20;

  /// Page side margin on wide screens.
  static const double marginWide = 28;

  /// Widest a luxury content column ever gets.
  static const double maxContentWidth = 680;
}

/// فاصل فاخر: خط شعري تتوسطه نقطة البذرة الذهبية.
/// A hairline divider with the golden seed at its center — use between
/// sections instead of a heavy rule or a random gap.
class SukoonLuxuryDivider extends StatelessWidget {
  const SukoonLuxuryDivider({super.key, this.seedSize = 7});

  final double seedSize;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    Widget line() =>
        Expanded(child: Container(height: 1, color: scheme.outlineVariant));
    return Semantics(
      excludeSemantics: true,
      child: Row(
        children: <Widget>[
          line(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: SukoonRhythm.item),
            child: SukoonSeedDot(size: seedSize, color: scheme.tertiary),
          ),
          line(),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Luxury page
// ---------------------------------------------------------------------------

/// صفحة فاخرة بهوامش مفروضة — لا تستطيع أن تجعلها قبيحة.
///
/// Enforces the rules beginners break: fixed side margins (20, or 28 on
/// wide screens), a centered max-width column (680), section rhythm of
/// 32 between children, safe-area respect, and an optional built-in
/// luxury header (gold seed eyebrow → title → subtitle) so headings are
/// identical on every screen.
///
/// ```dart
/// SukoonLuxuryPage(
///   eyebrow: 'محفظتي',
///   title: 'مساء الهدوء',
///   subtitle: 'كل شيء تحت السيطرة',
///   children: [ SukoonSection(...), SukoonSection(...) ],
/// )
/// ```
class SukoonLuxuryPage extends StatelessWidget {
  const SukoonLuxuryPage({
    super.key,
    required this.children,
    this.eyebrow,
    this.title,
    this.subtitle,
    this.headerAction,
    this.scrollable = true,
    this.bottomPadding = SukoonRhythm.section,
    this.backgroundColor,
    this.controller,
    this.physics,
  }) : assert(bottomPadding >= 0, 'bottomPadding لا يمكن أن يكون سالبًا');

  /// Sections, top to bottom. Rhythm between them is enforced.
  final List<Widget> children;

  /// Small gold eyebrow above the title (e.g. a category or greeting).
  final String? eyebrow;

  /// Page title in the luxury header.
  final String? title;

  /// One calm line under the title.
  final String? subtitle;

  /// Optional trailing header action (avatar, icon button…).
  final Widget? headerAction;

  /// Scrollable list (default) or fixed column for short screens.
  final bool scrollable;

  /// Bottom padding — raise it when a floating pill nav overlays.
  final double bottomPadding;

  /// Defaults to the theme scaffold background. Change the preset,
  /// not this, unless you truly mean it.
  final Color? backgroundColor;

  final ScrollController? controller;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ColoredBox(
      color: backgroundColor ?? theme.scaffoldBackgroundColor,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double margin = constraints.maxWidth > 600
                ? SukoonRhythm.marginWide
                : SukoonRhythm.margin;
            final List<Widget> content = <Widget>[
              if (title != null || eyebrow != null) _header(theme),
              ...children,
            ];
            final EdgeInsets padding = EdgeInsets.fromLTRB(
              margin,
              SukoonRhythm.block,
              margin,
              bottomPadding,
            );
            final Widget body = scrollable
                ? ListView(
                    controller: controller,
                    physics: physics,
                    padding: padding,
                    children: _rhythm(content),
                  )
                : Padding(
                    padding: padding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: _rhythm(content),
                    ),
                  );
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: SukoonRhythm.maxContentWidth,
                ),
                child: body,
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _rhythm(List<Widget> items) {
    if (items.length < 2) return items;
    final List<Widget> out = <Widget>[];
    for (int i = 0; i < items.length; i++) {
      if (i > 0) out.add(const SizedBox(height: SukoonRhythm.section));
      out.add(items[i]);
    }
    return out;
  }

  Widget _header(ThemeData theme) {
    final ColorScheme scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (eyebrow != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SukoonSeedDot(size: 8, color: scheme.tertiary),
                    const SizedBox(width: SukoonRhythm.tight),
                    Flexible(
                      child: Text(
                        eyebrow!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.tertiary,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
              if (title != null) ...<Widget>[
                if (eyebrow != null) const SizedBox(height: SukoonRhythm.tight),
                Text(
                  title!,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
              ],
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: SukoonRhythm.tight),
                Text(
                  subtitle!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (headerAction != null) ...<Widget>[
          const SizedBox(width: SukoonRhythm.item),
          headerAction!,
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Guard V2
// ---------------------------------------------------------------------------

/// خطورة ملاحظة الحارس.
enum SukoonGuardSeverity {
  /// يكسر القراءة أو القاعدة — أصلحه قبل الإصدار.
  error,

  /// يضعف الفخامة — أصلحه إن استطعت.
  warning,

  /// ملاحظة للعلم.
  info,
}

/// ملاحظة تصميم واحدة من [SukoonGuardV2]: رمز ثابت للاختبارات،
/// ورسالة عربية، واقتراح إصلاح.
class SukoonGuardIssue {
  const SukoonGuardIssue({
    required this.code,
    required this.message,
    required this.severity,
    this.fix,
  });

  /// Stable machine code, e.g. `contrast.surface`, `spacing.rhythm`.
  final String code;

  /// Arabic, human explanation.
  final String message;

  final SukoonGuardSeverity severity;

  /// Arabic one-line fix, when there is an obvious one.
  final String? fix;

  @override
  String toString() => '[$code] $message${fix == null ? '' : ' ← $fix'}';
}

/// حارس سكون V2 — فحوصات تصميم نقية قابلة للاختبار.
///
/// Extends [SukoonGuard] (v1: two contrast pairs + text scale) with:
/// full contrast pairs, spacing-rhythm multiples, icon-size consistency
/// and text-hierarchy scale. Every check is pure and returns
/// [SukoonGuardIssue]s — assert on them in tests, or show them with
/// [SukoonGuardV2Overlay] in debug.
///
/// ```dart
/// final issues = SukoonGuardV2.checkAll(Theme.of(context),
///     spacings: [8, 13, 16], iconSizes: [20, 24]);
/// assert(issues.where((i) => i.severity == SukoonGuardSeverity.error).isEmpty);
/// ```
abstract final class SukoonGuardV2 {
  /// WCAG AA minimum for normal text.
  static const double minimumContrast = SukoonGuard.minimumContrast;

  /// WCAG minimum for large text / graphics (seed, icons).
  static const double minimumGraphicContrast = 3.0;

  /// The spacing grid: every gap should be a multiple of this.
  static const double spacingBase = 4;

  /// Icon sizes Sukoon considers coordinated.
  static final Set<double> approvedIconSizes = <double>{
    16,
    18,
    20,
    22,
    24,
    28,
    32,
  };

  /// كل الفحوصات دفعة واحدة.
  static List<SukoonGuardIssue> checkAll(
    ThemeData theme, {
    Iterable<double> spacings = const <double>[],
    Iterable<double> iconSizes = const <double>[],
  }) {
    return <SukoonGuardIssue>[
      ...checkTheme(theme),
      ...checkSpacing(spacings),
      ...checkIconSizes(iconSizes),
      ...checkTypeScale(theme.textTheme),
    ];
  }

  /// تباين أزواج الألوان الأساسية في الثيم.
  static List<SukoonGuardIssue> checkTheme(ThemeData theme) {
    final ColorScheme s = theme.colorScheme;
    final List<SukoonGuardIssue> issues = <SukoonGuardIssue>[];

    void pair(
      String code,
      String arabicName,
      Color fg,
      Color bg,
      double minimum,
      SukoonGuardSeverity severity,
    ) {
      final double ratio = SukoonGuard.contrastRatio(fg, bg);
      if (ratio < minimum) {
        issues.add(
          SukoonGuardIssue(
            code: code,
            severity: severity,
            message:
                'تباين $arabicName ضعيف: ${ratio.toStringAsFixed(2)}:1 '
                'والمطلوب $minimum:1 على الأقل.',
            fix: 'غمّق لون النص أو فتّح الخلفية حتى يجتاز الحد.',
          ),
        );
      }
    }

    pair(
      'contrast.surface',
      'النص الأساسي على السطح',
      s.onSurface,
      s.surface,
      minimumContrast,
      SukoonGuardSeverity.error,
    );
    pair(
      'contrast.primary',
      'نص الزر الأساسي',
      s.onPrimary,
      s.primary,
      minimumContrast,
      SukoonGuardSeverity.error,
    );
    pair(
      'contrast.variant',
      'النص الثانوي على السطح',
      s.onSurfaceVariant,
      s.surface,
      minimumContrast,
      SukoonGuardSeverity.warning,
    );
    pair(
      'contrast.primaryContainer',
      'النص على حاوية الأساسي',
      s.onPrimaryContainer,
      s.primaryContainer,
      minimumContrast,
      SukoonGuardSeverity.warning,
    );
    pair(
      'contrast.seed',
      'بذرة الذهب على السطح',
      s.tertiary,
      s.surface,
      minimumGraphicContrast,
      SukoonGuardSeverity.warning,
    );
    pair(
      'contrast.error',
      'نص الخطأ على لونه',
      s.onError,
      s.error,
      minimumContrast,
      SukoonGuardSeverity.warning,
    );
    return issues;
  }

  /// إيقاع المسافات: كل مسافة مضاعف لشبكة الـ4، ولا مسافات عملاقة
  /// عشوائية. مرّر المسافات التي استخدمتها فعلًا في الشاشة.
  static List<SukoonGuardIssue> checkSpacing(Iterable<double> spacings) {
    final List<SukoonGuardIssue> issues = <SukoonGuardIssue>[];
    for (final double value in spacings) {
      if (value < 0) {
        issues.add(
          SukoonGuardIssue(
            code: 'spacing.negative',
            severity: SukoonGuardSeverity.error,
            message: 'مسافة سالبة ($value) — هذا خطأ برمجي لا قرار تصميم.',
            fix: 'استخدم قيمة موجبة من SukoonRhythm.',
          ),
        );
        continue;
      }
      final double remainder = value % spacingBase;
      if (remainder > 0.01 && (spacingBase - remainder) > 0.01) {
        final double nearest =
            (value / spacingBase).roundToDouble() * spacingBase;
        issues.add(
          SukoonGuardIssue(
            code: 'spacing.rhythm',
            severity: SukoonGuardSeverity.warning,
            message:
                'مسافة $value خارج شبكة الـ4 — الأرقام العشوائية هي أول '
                'ما يجعل الشاشة تبدو «مش مظبوطة».',
            fix: 'قرّبها إلى $nearest أو اختر من SukoonRhythm.',
          ),
        );
      }
      if (value > 64) {
        issues.add(
          SukoonGuardIssue(
            code: 'spacing.oversized',
            severity: SukoonGuardSeverity.info,
            message:
                'مسافة كبيرة ($value) — تأكد أنها فراغ مقصود لا فجوة '
                'نسيتها.',
          ),
        );
      }
    }
    return issues;
  }

  /// اتساق أحجام الأيقونات: من المجموعة المعتمدة، وبتنوّع محدود.
  static List<SukoonGuardIssue> checkIconSizes(Iterable<double> sizes) {
    final List<SukoonGuardIssue> issues = <SukoonGuardIssue>[];
    final Set<double> distinct = sizes.toSet();
    for (final double size in distinct) {
      if (size < 16) {
        issues.add(
          SukoonGuardIssue(
            code: 'icon.tooSmall',
            severity: SukoonGuardSeverity.warning,
            message: 'أيقونة بحجم $size صغيرة جدًا للمس والرؤية المريحة.',
            fix: 'استخدم 18 أو 20 على الأقل للأيقونات التفاعلية.',
          ),
        );
      } else if (!approvedIconSizes.contains(size)) {
        issues.add(
          SukoonGuardIssue(
            code: 'icon.offScale',
            severity: SukoonGuardSeverity.warning,
            message: 'حجم أيقونة $size خارج سلم سكون المعتمد.',
            fix: 'اختر من: ${approvedIconSizes.join('، ')}.',
          ),
        );
      }
    }
    if (distinct.length > 3) {
      issues.add(
        SukoonGuardIssue(
          code: 'icon.inconsistent',
          severity: SukoonGuardSeverity.warning,
          message:
              'تستخدم ${distinct.length} أحجام أيقونات مختلفة في شاشة '
              'واحدة — العين تراها فوضى حتى لو لم تعرف السبب.',
          fix: 'وحّدها في حجمين أو ثلاثة على الأكثر.',
        ),
      );
    }
    return issues;
  }

  /// تسلسل النص: العناوين أكبر من الجسم فعلًا، والجسم مقروء،
  /// وارتفاع السطر مريح للعربية.
  static List<SukoonGuardIssue> checkTypeScale(TextTheme text) {
    final List<SukoonGuardIssue> issues = <SukoonGuardIssue>[];
    double? size(TextStyle? style) => style?.fontSize;

    final double? body = size(text.bodyMedium);
    final double? title = size(text.titleLarge);
    final double? headline = size(text.headlineMedium);
    final double? display = size(text.displaySmall);

    if (body != null && body < 12) {
      issues.add(
        SukoonGuardIssue(
          code: 'type.bodyTooSmall',
          severity: SukoonGuardSeverity.error,
          message: 'نص الجسم بحجم $body — أصغر من حد القراءة المريحة.',
          fix: 'اجعل bodyMedium عند 14 على الأقل.',
        ),
      );
    }
    void order(String code, String name, double? bigger, double? smaller) {
      if (bigger != null && smaller != null && bigger <= smaller) {
        issues.add(
          SukoonGuardIssue(
            code: code,
            severity: SukoonGuardSeverity.error,
            message:
                'تسلسل نصي مكسور: $name ($bigger) ليس أكبر مما تحته '
                '($smaller) — القارئ لن يعرف أين يبدأ.',
            fix: 'كبّر المستوى الأعلى أو صغّر الأدنى حتى يتضح التسلسل.',
          ),
        );
      }
    }

    order('type.order.display', 'العنوان العريض', display, headline);
    order('type.order.headline', 'العنوان الرئيسي', headline, title);
    order('type.order.title', 'عنوان القسم', title, body);

    if (title != null && body != null && body > 0 && title / body < 1.15) {
      issues.add(
        const SukoonGuardIssue(
          code: 'type.flatHierarchy',
          severity: SukoonGuardSeverity.warning,
          message:
              'التسلسل النصي مسطّح: عنوان القسم بالكاد أكبر من الجسم، '
              'فالشاشة كلها تصرخ بنفس الصوت.',
          fix: 'اجعل العنوان أكبر من الجسم بنسبة 1.2 على الأقل.',
        ),
      );
    }
    final double? bodyHeight = text.bodyMedium?.height;
    if (bodyHeight != null && bodyHeight < 1.35) {
      issues.add(
        SukoonGuardIssue(
          code: 'type.lineHeight',
          severity: SukoonGuardSeverity.warning,
          message:
              'ارتفاع سطر الجسم $bodyHeight ضيّق على العربية — الحروف '
              'تحتاج هواء فوقها وتحتها.',
          fix: 'ارفعه إلى 1.5 تقريبًا لنصوص الجسم.',
        ),
      );
    }
    return issues;
  }
}

/// طبقة حارس V2 في وضع التطوير: شارة ذهبية أسفل الشاشة تعدّ
/// الملاحظات، وتتوسع لقائمة عربية بالإصلاحات. عند سلامة التصميم
/// يُعرض [child] كما هو بلا أي طبقة.
///
/// ```dart
/// SukoonGuardV2Overlay(
///   spacings: const [8, 16, 32],
///   iconSizes: const [20, 24],
///   child: HomeScreen(),
/// )
/// ```
class SukoonGuardV2Overlay extends StatefulWidget {
  const SukoonGuardV2Overlay({
    super.key,
    required this.child,
    this.enabled = kDebugMode,
    this.spacings = const <double>[],
    this.iconSizes = const <double>[],
  });

  final Widget child;

  /// Defaults to [kDebugMode] — never reaches end users.
  final bool enabled;

  /// Spacings used on this screen, checked for rhythm.
  final List<double> spacings;

  /// Icon sizes used on this screen, checked for consistency.
  final List<double> iconSizes;

  @override
  State<SukoonGuardV2Overlay> createState() => _SukoonGuardV2OverlayState();
}

class _SukoonGuardV2OverlayState extends State<SukoonGuardV2Overlay> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    final ThemeData theme = Theme.of(context);
    final List<SukoonGuardIssue> issues = SukoonGuardV2.checkAll(
      theme,
      spacings: widget.spacings,
      iconSizes: widget.iconSizes,
    );
    if (issues.isEmpty) return widget.child;

    final ColorScheme scheme = theme.colorScheme;
    final int errors = issues
        .where((SukoonGuardIssue i) => i.severity == SukoonGuardSeverity.error)
        .length;
    final Color accent = errors > 0 ? scheme.error : scheme.tertiary;

    return Stack(
      children: <Widget>[
        widget.child,
        PositionedDirectional(
          end: SukoonSpacing.md,
          bottom: SukoonSpacing.md,
          child: SafeArea(
            child: Semantics(
              button: true,
              label: 'حارس سكون V2: ${issues.length} ملاحظة تصميم',
              hint: _expanded ? 'اضغط للإغلاق' : 'اضغط لعرض الملاحظات',
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _expanded = !_expanded);
                },
                child: AnimatedSize(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : SukoonMotion.bloom,
                  curve: SukoonMotion.bloomCurve,
                  alignment: AlignmentDirectional.bottomEnd,
                  child: _expanded
                      ? _panel(theme, issues)
                      : _badge(theme, accent, issues.length, errors),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _badge(ThemeData theme, Color accent, int count, int errors) {
    final ColorScheme scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(SukoonRadius.pill),
        border: Border.all(color: accent.withValues(alpha: 0.55)),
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
              Icon(Icons.shield_outlined, size: 20, color: accent),
              const SizedBox(width: SukoonSpacing.xs),
              Text(
                errors > 0
                    ? 'حارس V2 · $count ملاحظة ($errors خطأ)'
                    : 'حارس V2 · $count ملاحظة',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _panel(ThemeData theme, List<SukoonGuardIssue> issues) {
    final ColorScheme scheme = theme.colorScheme;
    final double maxWidth = math.min(
      340,
      MediaQuery.sizeOf(context).width - SukoonSpacing.xl,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: 420),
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
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    SukoonSeedDot(size: 8, color: scheme.tertiary),
                    const SizedBox(width: SukoonSpacing.xs),
                    Expanded(
                      child: Text(
                        'حارس سكون V2 — ملاحظات التصميم',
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
                for (int i = 0; i < issues.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(height: SukoonSpacing.sm),
                  _issueRow(theme, issues[i]),
                ],
                const SizedBox(height: SukoonSpacing.sm),
                Text(
                  'اضغط للإغلاق — يظهر في وضع التطوير فقط.',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _issueRow(ThemeData theme, SukoonGuardIssue issue) {
    final ColorScheme scheme = theme.colorScheme;
    final (IconData icon, Color color) = switch (issue.severity) {
      SukoonGuardSeverity.error => (Icons.error_outline_rounded, scheme.error),
      SukoonGuardSeverity.warning => (
        Icons.warning_amber_rounded,
        scheme.tertiary,
      ),
      SukoonGuardSeverity.info => (
        Icons.info_outline_rounded,
        scheme.onSurfaceVariant,
      ),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.only(top: 2, end: 8),
          child: Icon(icon, size: 18, color: color),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                issue.message,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
              if (issue.fix != null)
                Text(
                  issue.fix!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
