// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// قشرة سكون التكيفية (v11) — مكتبة أولًا: واجهة واحدة تعمل على الساعة
// والهاتف والقابل للطي والتابلت وسطح المكتب والتلفاز والويب، بهوية
// سكون: زوايا بتلة 28/28/28/10، نقطة بذرة ذهبية، أخضر مريمي وذهبي،
// وحركة Seed Bloom. عربي RTL أولًا، مع احترام تقليل الحركة.
// Sukoon Adaptive Shell (v11) — library-first responsive navigation:
// one API for watch / phone / foldable / tablet / desktop / TV / web.
// Phone gets the floating pill nav, foldable+tablet a navigation rail,
// desktop an expanded sidebar, TV a top bar of large focusable tiles
// with a visible gold focus ring (D-pad friendly), and watch a compact
// vertical list with big tap targets. Includes a two-pane helper, a
// device-frame chrome for demos/previews, a TV focus-ring wrapper, and
// one-liner luxury shells (dashboard + settings) built on top.

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../../icons.dart';
import '../../theme.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

// ---------------------------------------------------------------------------
// Form factor + breakpoints (pure logic, unit-testable)
// ---------------------------------------------------------------------------

/// شكل الجهاز الذي تُعرض عليه الواجهة.
/// The device form factor the UI is running on.
enum SukoonFormFactor {
  /// ساعة ذكية — قائمة عمودية مدمجة بأهداف لمس كبيرة.
  watch,

  /// هاتف — شريط تنقّل حبّة عائم أسفل الشاشة.
  phone,

  /// قابل للطي مفتوح / تابلت صغير — سكة تنقّل (rail).
  foldable,

  /// تابلت — سكة تنقّل + لوحتان (قائمة + تفاصيل).
  tablet,

  /// سطح مكتب / ويب واسع — شريط جانبي موسّع.
  desktop,

  /// تلفاز — شريط علوي ببلاطات كبيرة قابلة للتركيز بالريموت.
  tv,
}

/// تسميات وأيقونات لكل شكل جهاز.
/// Labels, icons and layout traits per [SukoonFormFactor].
extension SukoonFormFactorX on SukoonFormFactor {
  /// الاسم بالعربية.
  String get arabicLabel => switch (this) {
    SukoonFormFactor.watch => 'ساعة',
    SukoonFormFactor.phone => 'هاتف',
    SukoonFormFactor.foldable => 'قابل للطي',
    SukoonFormFactor.tablet => 'تابلت',
    SukoonFormFactor.desktop => 'سطح مكتب',
    SukoonFormFactor.tv => 'تلفاز',
  };

  /// English name.
  String get englishLabel => switch (this) {
    SukoonFormFactor.watch => 'Watch',
    SukoonFormFactor.phone => 'Phone',
    SukoonFormFactor.foldable => 'Foldable',
    SukoonFormFactor.tablet => 'Tablet',
    SukoonFormFactor.desktop => 'Desktop',
    SukoonFormFactor.tv => 'TV',
  };

  /// أيقونة ممثّلة للجهاز.
  IconData get icon => switch (this) {
    SukoonFormFactor.watch => Icons.watch_rounded,
    SukoonFormFactor.phone => Icons.phone_iphone_rounded,
    SukoonFormFactor.foldable => Icons.devices_fold_rounded,
    SukoonFormFactor.tablet => Icons.tablet_mac_rounded,
    SukoonFormFactor.desktop => Icons.desktop_windows_rounded,
    SukoonFormFactor.tv => Icons.tv_rounded,
  };

  /// هل يستخدم هذا الشكل سكة تنقّل جانبية ضيقة؟
  bool get usesRail =>
      this == SukoonFormFactor.foldable || this == SukoonFormFactor.tablet;

  /// هل يتسع هذا الشكل للوحتين جنبًا إلى جنب؟
  bool get supportsTwoPane =>
      this == SukoonFormFactor.tablet ||
      this == SukoonFormFactor.desktop ||
      this == SukoonFormFactor.tv;

  /// هل يعتمد على التركيز بالريموت (D-pad) بدل اللمس؟
  bool get isRemoteFirst => this == SukoonFormFactor.tv;

  /// الحجم المنطقي المرجعي لهذا الجهاز (لإطار المعاينة).
  /// Reference logical size, used by [SukoonDeviceFrame].
  Size get referenceSize => switch (this) {
    SukoonFormFactor.watch => const Size(198, 242),
    SukoonFormFactor.phone => const Size(390, 844),
    SukoonFormFactor.foldable => const Size(673, 841),
    SukoonFormFactor.tablet => const Size(820, 1180),
    SukoonFormFactor.desktop => const Size(1280, 800),
    SukoonFormFactor.tv => const Size(1280, 720),
  };
}

/// نقاط التحوّل التكيفية (بكسل منطقي) لأشكال الأجهزة الستة.
///
/// ملحوظة: الاسم العام `SukoonBreakpoints` موجود أصلًا في
/// `sukoon_tokens.dart` (compact/medium/expanded) ومُصدَّر من المكتبة،
/// لذا تعيش حدود أشكال الأجهزة هنا باسم [SukoonAdaptiveBreakpoints]
/// حتى لا يتصادم الاسمان عند التصدير.
/// Adaptive breakpoints (logical pixels) for the six form factors.
/// The plain name `SukoonBreakpoints` already exists in
/// `sukoon_tokens.dart` and is exported, so the form-factor limits
/// live here as [SukoonAdaptiveBreakpoints] to avoid an export clash.
abstract final class SukoonAdaptiveBreakpoints {
  /// أقصى عرض/ارتفاع للساعة.
  static const double watchMaxWidth = 280;
  static const double watchMaxHeight = 360;

  /// أقل من هذا العرض = هاتف (يطابق SukoonBreakpoints.compact).
  static const double phoneMaxWidth = SukoonBreakpoints.compact; // 600

  /// أقل من هذا العرض (وفوق الهاتف) = قابل للطي مفتوح.
  static const double foldableMaxWidth = 720;

  /// أقل من هذا العرض (وفوق القابل للطي) = تابلت.
  static const double tabletMaxWidth = 1200;

  /// التلفاز: عرض كبير جدًا بنسبة عرض/ارتفاع قريبة من 16:9.
  static const double tvMinWidth = 1800;
  static const double tvMinHeight = 900;
  static const double tvMinAspect = 1.6;
  static const double tvMaxAspect = 1.95;
}

/// يحدّد شكل الجهاز من حجم الشاشة — منطق نقي قابل للاختبار.
///
/// مرّر [tvHint] عندما تعرف المنصة أنها تلفاز (مثلًا من
/// `defaultTargetPlatform` أو واجهة النظام)؛ بدونها يُستنتج التلفاز
/// من حجم كبير جدًا بنسبة 16:9 تقريبًا، حتى لا تُصنَّف الشاشات
/// فائقة الاتساع (ultrawide) تلفازًا بالخطأ.
/// Pure form-factor detection from a size. Pass [tvHint] when the
/// platform is known to be a TV; otherwise TV is inferred only from a
/// very large ~16:9 surface, so ultrawide desktops stay desktop.
SukoonFormFactor formFactorForSize(Size size, {bool tvHint = false}) {
  if (tvHint) {
    return SukoonFormFactor.tv;
  }
  final double width = size.width;
  final double height = size.height;
  if (width >= SukoonAdaptiveBreakpoints.tvMinWidth &&
      height >= SukoonAdaptiveBreakpoints.tvMinHeight) {
    final double aspect = height == 0 ? 0 : width / height;
    if (aspect >= SukoonAdaptiveBreakpoints.tvMinAspect &&
        aspect <= SukoonAdaptiveBreakpoints.tvMaxAspect) {
      return SukoonFormFactor.tv;
    }
  }
  if (width <= SukoonAdaptiveBreakpoints.watchMaxWidth &&
      height <= SukoonAdaptiveBreakpoints.watchMaxHeight) {
    return SukoonFormFactor.watch;
  }
  if (width < SukoonAdaptiveBreakpoints.phoneMaxWidth) {
    return SukoonFormFactor.phone;
  }
  if (width < SukoonAdaptiveBreakpoints.foldableMaxWidth) {
    return SukoonFormFactor.foldable;
  }
  if (width < SukoonAdaptiveBreakpoints.tabletMaxWidth) {
    return SukoonFormFactor.tablet;
  }
  return SukoonFormFactor.desktop;
}

/// شكل الجهاز الحالي من [MediaQuery] — اختصار مريح.
/// The current form factor from [MediaQuery].
SukoonFormFactor sukoonFormFactorOf(
  BuildContext context, {
  bool tvHint = false,
}) => formFactorForSize(MediaQuery.sizeOf(context), tvHint: tvHint);

// ---------------------------------------------------------------------------
// Destination model
// ---------------------------------------------------------------------------

/// وجهة تنقّل واحدة في القشرة التكيفية (تضيف شارة وتلميحًا فوق
/// `SukoonDestination` الأقدم في app، لذا اسم مستقل بلا تصادم تصدير).
/// One navigation destination in [SukoonAdaptiveShell]; adds badge /
/// tooltip over the older app-level `SukoonDestination`, hence the
/// distinct name (no export clash).
class SukoonShellDestination {
  const SukoonShellDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.labelEn,
    this.badgeCount = 0,
    this.tooltip,
  });

  final IconData icon;
  final IconData? selectedIcon;

  /// التسمية العربية (تظهر في الشريط الجانبي والتلفاز والساعة،
  /// وداخل الحبّة المحددة على الهاتف).
  final String label;

  /// Optional English label (semantics / wide layouts).
  final String? labelEn;

  /// عدد شارة الإشعارات؛ صفر يخفيها.
  final int badgeCount;

  /// تلميح اختياري (دلالات قارئ الشاشة).
  final String? tooltip;

  IconData iconFor(bool selected) => selected ? (selectedIcon ?? icon) : icon;
}

// ---------------------------------------------------------------------------
// Focus ring (TV / remote)
// ---------------------------------------------------------------------------

/// حلقة تركيز ذهبية مرئية للتلفاز والريموت (D-pad) ولوحة المفاتيح.
///
/// يغلّف أي عنصر: عند التركيز تظهر حلقة ذهبية متوهجة ويكبر العنصر
/// قليلًا بحركة Seed Bloom (تُلغى مع تقليل الحركة). يدعم Enter/Select
/// عبر [Focus] + [ActivateIntent]، واللمس/النقر أيضًا.
/// A visible gold focus ring for TV/remote (D-pad) and keyboard.
/// Wraps any child; on focus it glows and blooms slightly (honoring
/// reduced motion). Activates via Enter/Select and via tap/click.
class SukoonFocusRing extends StatefulWidget {
  const SukoonFocusRing({
    super.key,
    required this.child,
    this.onPressed,
    this.onFocusChange,
    this.focusNode,
    this.autofocus = false,
    this.borderRadius,
    this.ringColor,
    this.focusedScale = 1.04,
    this.semanticLabel,
    this.selected = false,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final ValueChanged<bool>? onFocusChange;
  final FocusNode? focusNode;
  final bool autofocus;

  /// نصف قطر الحلقة؛ الافتراضي بتلة سكون.
  final BorderRadiusGeometry? borderRadius;

  /// لون الحلقة؛ الافتراضي ذهبي البذرة من السمة (tertiary).
  final Color? ringColor;

  /// مقدار التكبير عند التركيز.
  final double focusedScale;

  final String? semanticLabel;

  /// هل العنصر محدد حاليًا (لدلالات قارئ الشاشة).
  final bool selected;

  @override
  State<SukoonFocusRing> createState() => _SukoonFocusRingState();
}

class _SukoonFocusRingState extends State<SukoonFocusRing> {
  bool _focused = false;

  void _handleFocus(bool focused) {
    setState(() => _focused = focused);
    widget.onFocusChange?.call(focused);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color ring = widget.ringColor ?? scheme.tertiary;
    final BorderRadius radius = (widget.borderRadius ?? SukoonRadius.petal)
        .resolve(Directionality.of(context));

    return Semantics(
      button: widget.onPressed != null,
      selected: widget.selected,
      focused: _focused,
      label: widget.semanticLabel,
      child: Focus(
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        onFocusChange: _handleFocus,
        onKeyEvent: (FocusNode node, KeyEvent event) {
          if (event is KeyDownEvent &&
              (event.logicalKey == LogicalKeyboardKey.enter ||
                  event.logicalKey == LogicalKeyboardKey.select ||
                  event.logicalKey == LogicalKeyboardKey.space)) {
            widget.onPressed?.call();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedScale(
            scale: _focused && !reduceMotion ? widget.focusedScale : 1,
            duration: reduceMotion ? Duration.zero : SukoonMotion.bloom,
            curve: SukoonMotion.bloomCurve,
            child: AnimatedContainer(
              duration: reduceMotion ? Duration.zero : SukoonMotion.quick,
              curve: SukoonMotion.travelCurve,
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(
                  color: _focused ? ring : Colors.transparent,
                  width: 3,
                ),
                boxShadow: _focused
                    ? <BoxShadow>[
                        BoxShadow(
                          color: ring.withValues(alpha: 0.45),
                          blurRadius: 18,
                          spreadRadius: 1,
                        ),
                      ]
                    : const <BoxShadow>[],
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Adaptive shell
// ---------------------------------------------------------------------------

/// قشرة سكون التكيفية — تنقّل واحد لكل الأجهزة.
///
/// ```dart
/// SukoonAdaptiveShell(
///   destinations: const [
///     SukoonShellDestination(icon: Icons.home_rounded, label: 'الرئيسية'),
///     SukoonShellDestination(icon: Icons.wallet_rounded, label: 'المحفظة'),
///   ],
///   selectedIndex: index,
///   onDestinationSelected: (i) => setState(() => index = i),
///   bodies: pages, // أو body واحد
/// )
/// ```
///
/// الهاتف: حبّة عائمة سفلية. القابل للطي/التابلت: سكة جانبية.
/// سطح المكتب/الويب: شريط جانبي موسّع. التلفاز: شريط علوي ببلاطات
/// كبيرة وحلقة تركيز ذهبية. الساعة: قائمة عمودية بأهداف كبيرة.
/// Sukoon's adaptive shell — one navigation API for every device.
class SukoonAdaptiveShell extends StatelessWidget {
  const SukoonAdaptiveShell({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.body,
    this.bodies,
    this.title,
    this.header,
    this.footer,
    this.formFactorOverride,
    this.tvHint = false,
    this.backgroundColor,
  }) : assert(
         body != null || bodies != null,
         'مرّر body أو bodies — pass body or bodies',
       );

  final List<SukoonShellDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  /// محتوى واحد (أنت تبدّله حسب [selectedIndex]).
  final Widget? body;

  /// صفحات جاهزة — تُعرض بـ [IndexedStack] فتحتفظ بحالتها.
  final List<Widget>? bodies;

  /// عنوان يظهر في رأس الشريط الجانبي/السكة/شريط التلفاز.
  final String? title;

  /// عنصر رأس مخصص (شعار مثلًا) — يتقدّم على [title] في اللوحات الجانبية.
  final Widget? header;

  /// عنصر ذيل الشريط الجانبي/السكة (ملف مستخدم، إعدادات…).
  final Widget? footer;

  /// فرض شكل جهاز معيّن (للمعاينة داخل [SukoonDeviceFrame] مثلًا).
  final SukoonFormFactor? formFactorOverride;

  /// تلميح أن المنصة تلفاز.
  final bool tvHint;

  final Color? backgroundColor;

  Widget get _content {
    if (bodies != null) {
      return IndexedStack(
        index: selectedIndex.clamp(0, bodies!.length - 1),
        children: bodies!,
      );
    }
    return body!;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonFormFactor factor =
        formFactorOverride ??
        formFactorForSize(MediaQuery.sizeOf(context), tvHint: tvHint);

    final Widget layout = switch (factor) {
      SukoonFormFactor.watch => _WatchLayout(shell: this),
      SukoonFormFactor.phone => _PhoneLayout(shell: this),
      SukoonFormFactor.foldable ||
      SukoonFormFactor.tablet => _RailLayout(shell: this, factor: factor),
      SukoonFormFactor.desktop => _SidebarLayout(shell: this),
      SukoonFormFactor.tv => _TvLayout(shell: this),
    };

    return Semantics(
      container: true,
      label: 'قشرة سكون — ${factor.arabicLabel}',
      child: ColoredBox(
        color: backgroundColor ?? scheme.surface,
        child: layout,
      ),
    );
  }
}

// --- shared bits -----------------------------------------------------------

class _Badge extends StatelessWidget {
  const _Badge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) {
      return const SizedBox.shrink();
    }
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.tertiary,
        borderRadius: BorderRadius.circular(SukoonRadius.pill),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: TextStyle(
          color: scheme.onTertiary,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );
  }
}

class _ShellHeader extends StatelessWidget {
  const _ShellHeader({required this.shell, this.compact = false});

  final SukoonAdaptiveShell shell;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (shell.header != null) {
      return shell.header!;
    }
    final ThemeData theme = Theme.of(context);
    if (compact) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: SukoonSpacing.sm),
        child: SukoonSeedDot(size: 12),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SukoonSpacing.lg,
        SukoonSpacing.lg,
        SukoonSpacing.lg,
        SukoonSpacing.md,
      ),
      child: Row(
        children: <Widget>[
          const SukoonSeedDot(size: 12),
          const SizedBox(width: SukoonSpacing.sm),
          Expanded(
            child: Text(
              shell.title ?? 'سكون',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- phone: floating pill nav ----------------------------------------------

class _PhoneLayout extends StatelessWidget {
  const _PhoneLayout({required this.shell});

  final SukoonAdaptiveShell shell;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Column(
      key: const ValueKey<String>('sukoon-shell-phone'),
      children: <Widget>[
        Expanded(child: shell._content),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              SukoonSpacing.md,
              SukoonSpacing.xs,
              SukoonSpacing.md,
              SukoonSpacing.sm,
            ),
            child: Semantics(
              container: true,
              label: 'شريط التنقّل',
              child: Container(
                key: const ValueKey<String>('sukoon-shell-bottom-nav'),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(SukoonRadius.pill),
                  border: Border.all(color: scheme.outlineVariant),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: scheme.shadow.withValues(alpha: 0.14),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: <Widget>[
                    for (int i = 0; i < shell.destinations.length; i++)
                      Expanded(
                        // الحبّة المحددة أوسع لتتسع للتسمية المتفتحة.
                        flex: i == shell.selectedIndex ? 2 : 1,
                        child: _PillDestination(
                          destination: shell.destinations[i],
                          selected: i == shell.selectedIndex,
                          reduceMotion: reduceMotion,
                          onTap: () => shell.onDestinationSelected(i),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PillDestination extends StatelessWidget {
  const _PillDestination({
    required this.destination,
    required this.selected,
    required this.reduceMotion,
    required this.onTap,
  });

  final SukoonShellDestination destination;
  final bool selected;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color fg = selected ? scheme.onPrimary : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: destination.tooltip ?? destination.label,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: reduceMotion ? Duration.zero : SukoonMotion.bloom,
          curve: SukoonMotion.bloomCurve,
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? scheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Icon(destination.iconFor(selected), size: 23, color: fg),
                  if (destination.badgeCount > 0)
                    PositionedDirectional(
                      top: -7,
                      end: -12,
                      child: _Badge(count: destination.badgeCount),
                    ),
                ],
              ),
              // التسمية تتفتح داخل الحبّة المحددة فقط — توقيع سكون.
              Flexible(
                child: AnimatedSize(
                  duration: reduceMotion ? Duration.zero : SukoonMotion.bloom,
                  curve: SukoonMotion.bloomCurve,
                  child: selected
                      ? Padding(
                          padding: const EdgeInsetsDirectional.only(start: 7),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Flexible(
                                child: Text(
                                  destination.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: fg,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              SukoonSeedDot(size: 6, color: scheme.tertiary),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- watch: compact vertical list, big targets -----------------------------

class _WatchLayout extends StatelessWidget {
  const _WatchLayout({required this.shell});

  final SukoonAdaptiveShell shell;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Row(
      key: const ValueKey<String>('sukoon-shell-watch'),
      children: <Widget>[
        Container(
          key: const ValueKey<String>('sukoon-shell-watch-list'),
          width: 76,
          color: scheme.surfaceContainerLow,
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: SukoonSpacing.sm,
              ),
              children: <Widget>[
                const Center(child: SukoonSeedDot(size: 10)),
                const SizedBox(height: SukoonSpacing.sm),
                for (int i = 0; i < shell.destinations.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _WatchDestination(
                      destination: shell.destinations[i],
                      selected: i == shell.selectedIndex,
                      onTap: () => shell.onDestinationSelected(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Expanded(child: shell._content),
      ],
    );
  }
}

class _WatchDestination extends StatelessWidget {
  const _WatchDestination({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final SukoonShellDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color fg = selected ? scheme.onPrimary : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          // هدف لمس كبير يناسب شاشة الساعة.
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? scheme.primary : scheme.surfaceContainerHigh,
            borderRadius: SukoonRadius.petalSmall,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(destination.iconFor(selected), size: 24, color: fg),
              const SizedBox(height: 3),
              Text(
                destination.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- foldable / tablet: navigation rail ------------------------------------

class _RailLayout extends StatelessWidget {
  const _RailLayout({required this.shell, required this.factor});

  final SukoonAdaptiveShell shell;
  final SukoonFormFactor factor;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool tablet = factor == SukoonFormFactor.tablet;

    return Row(
      key: const ValueKey<String>('sukoon-shell-rail-layout'),
      children: <Widget>[
        Container(
          key: const ValueKey<String>('sukoon-shell-rail'),
          width: tablet ? 96 : 84,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: BorderDirectional(
              end: BorderSide(color: scheme.outlineVariant),
            ),
          ),
          child: SafeArea(
            child: Column(
              children: <Widget>[
                _ShellHeader(shell: shell, compact: true),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    children: <Widget>[
                      for (int i = 0; i < shell.destinations.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: _RailDestination(
                            destination: shell.destinations[i],
                            selected: i == shell.selectedIndex,
                            onTap: () => shell.onDestinationSelected(i),
                          ),
                        ),
                    ],
                  ),
                ),
                if (shell.footer != null)
                  Padding(
                    padding: const EdgeInsets.all(SukoonSpacing.sm),
                    child: shell.footer,
                  ),
              ],
            ),
          ),
        ),
        Expanded(child: shell._content),
      ],
    );
  }
}

class _RailDestination extends StatelessWidget {
  const _RailDestination({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final SukoonShellDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color fg = selected
        ? scheme.onPrimaryContainer
        : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: destination.tooltip ?? destination.label,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: reduceMotion ? Duration.zero : SukoonMotion.bloom,
          curve: SukoonMotion.bloomCurve,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? scheme.primaryContainer : Colors.transparent,
            borderRadius: SukoonRadius.petalSmall,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Icon(destination.iconFor(selected), size: 25, color: fg),
                  if (destination.badgeCount > 0)
                    PositionedDirectional(
                      top: -8,
                      end: -14,
                      child: _Badge(count: destination.badgeCount),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                destination.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: fg,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              // نقطة البذرة الذهبية تحت الوجهة المحددة.
              AnimatedOpacity(
                opacity: selected ? 1 : 0,
                duration: reduceMotion ? Duration.zero : SukoonMotion.quick,
                child: SukoonSeedDot(size: 6, color: scheme.tertiary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- desktop / web: expanded sidebar ---------------------------------------

class _SidebarLayout extends StatelessWidget {
  const _SidebarLayout({required this.shell});

  final SukoonAdaptiveShell shell;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Row(
      key: const ValueKey<String>('sukoon-shell-desktop'),
      children: <Widget>[
        Container(
          key: const ValueKey<String>('sukoon-shell-sidebar'),
          width: 272,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: BorderDirectional(
              end: BorderSide(color: scheme.outlineVariant),
            ),
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _ShellHeader(shell: shell),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SukoonSpacing.sm,
                    ),
                    children: <Widget>[
                      for (int i = 0; i < shell.destinations.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: _SidebarDestination(
                            destination: shell.destinations[i],
                            selected: i == shell.selectedIndex,
                            onTap: () => shell.onDestinationSelected(i),
                          ),
                        ),
                    ],
                  ),
                ),
                if (shell.footer != null)
                  Padding(
                    padding: const EdgeInsets.all(SukoonSpacing.md),
                    child: shell.footer,
                  ),
              ],
            ),
          ),
        ),
        Expanded(child: shell._content),
      ],
    );
  }
}

class _SidebarDestination extends StatelessWidget {
  const _SidebarDestination({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final SukoonShellDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color fg = selected
        ? scheme.onPrimaryContainer
        : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: destination.tooltip ?? destination.label,
      child: SukoonFocusRing(
        onPressed: onTap,
        selected: selected,
        semanticLabel: destination.label,
        borderRadius: SukoonRadius.petalSmall,
        focusedScale: 1.015,
        child: AnimatedContainer(
          duration: reduceMotion ? Duration.zero : SukoonMotion.bloom,
          curve: SukoonMotion.bloomCurve,
          padding: const EdgeInsets.symmetric(
            horizontal: SukoonSpacing.md,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            color: selected ? scheme.primaryContainer : Colors.transparent,
            borderRadius: SukoonRadius.petalSmall,
          ),
          child: Row(
            children: <Widget>[
              Icon(destination.iconFor(selected), size: 23, color: fg),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: fg,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
              if (destination.badgeCount > 0)
                _Badge(count: destination.badgeCount),
              if (selected) ...<Widget>[
                const SizedBox(width: SukoonSpacing.xs),
                SukoonSeedDot(size: 7, color: scheme.tertiary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// --- TV: top bar with large focusable tiles --------------------------------

class _TvLayout extends StatelessWidget {
  const _TvLayout({required this.shell});

  final SukoonAdaptiveShell shell;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Column(
      key: const ValueKey<String>('sukoon-shell-tv'),
      children: <Widget>[
        Container(
          key: const ValueKey<String>('sukoon-shell-tv-bar'),
          // هامش overscan آمن لشاشات التلفاز.
          padding: const EdgeInsets.fromLTRB(48, 32, 48, 20),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Row(
            children: <Widget>[
              const SukoonSeedDot(size: 14),
              const SizedBox(width: SukoonSpacing.sm),
              Text(
                shell.title ?? 'سكون',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(width: SukoonSpacing.xl),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: <Widget>[
                      for (int i = 0; i < shell.destinations.length; i++)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 14),
                          child: _TvDestination(
                            destination: shell.destinations[i],
                            selected: i == shell.selectedIndex,
                            autofocus: i == shell.selectedIndex,
                            onTap: () => shell.onDestinationSelected(i),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (shell.footer != null) shell.footer!,
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(48, 24, 48, 40),
            child: shell._content,
          ),
        ),
      ],
    );
  }
}

class _TvDestination extends StatelessWidget {
  const _TvDestination({
    required this.destination,
    required this.selected,
    required this.autofocus,
    required this.onTap,
  });

  final SukoonShellDestination destination;
  final bool selected;
  final bool autofocus;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color fg = selected ? scheme.onPrimary : scheme.onSurfaceVariant;

    return SukoonFocusRing(
      onPressed: onTap,
      autofocus: autofocus,
      selected: selected,
      semanticLabel: destination.tooltip ?? destination.label,
      focusedScale: 1.06,
      child: Container(
        constraints: const BoxConstraints(minWidth: 150, minHeight: 72),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : scheme.surfaceContainerHigh,
          borderRadius: SukoonRadius.petal,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(destination.iconFor(selected), size: 30, color: fg),
            const SizedBox(width: SukoonSpacing.sm),
            Text(
              destination.label,
              style: theme.textTheme.titleMedium?.copyWith(
                color: fg,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (destination.badgeCount > 0) ...<Widget>[
              const SizedBox(width: SukoonSpacing.xs),
              _Badge(count: destination.badgeCount),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Two-pane helper
// ---------------------------------------------------------------------------

/// لوحتان: قائمة + تفاصيل. على التابلت/سطح المكتب/التلفاز تظهران
/// جنبًا إلى جنب؛ على الهاتف والساعة والقابل للطي تنطويان إلى لوحة
/// واحدة يتحكم فيها [showSecondary] مع زر رجوع اختياري.
/// List + detail two-pane. Side-by-side on tablet/desktop/TV;
/// collapses to a single pane on phone/watch/foldable, driven by
/// [showSecondary] with an optional back affordance.
class SukoonTwoPane extends StatelessWidget {
  const SukoonTwoPane({
    super.key,
    required this.primary,
    required this.secondary,
    this.showSecondary = false,
    this.onBack,
    this.primaryFlex = 2,
    this.secondaryFlex = 3,
    this.formFactorOverride,
    this.tvHint = false,
    this.backLabel = 'رجوع',
  });

  /// لوحة القائمة (الأساسية).
  final Widget primary;

  /// لوحة التفاصيل.
  final Widget secondary;

  /// في الوضع المنطوي: هل نعرض التفاصيل بدل القائمة؟
  final bool showSecondary;

  /// يُستدعى من زر الرجوع في الوضع المنطوي.
  final VoidCallback? onBack;

  final int primaryFlex;
  final int secondaryFlex;
  final SukoonFormFactor? formFactorOverride;
  final bool tvHint;
  final String backLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final SukoonFormFactor factor =
        formFactorOverride ??
        formFactorForSize(MediaQuery.sizeOf(context), tvHint: tvHint);

    if (factor.supportsTwoPane) {
      return Row(
        key: const ValueKey<String>('sukoon-two-pane-wide'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(flex: primaryFlex, child: primary),
          _SukoonVerticalDivider(width: 1, color: scheme.outlineVariant),
          Expanded(flex: secondaryFlex, child: secondary),
        ],
      );
    }

    if (!showSecondary) {
      return KeyedSubtree(
        key: const ValueKey<String>('sukoon-two-pane-primary'),
        child: primary,
      );
    }

    final ThemeData theme = Theme.of(context);
    return Column(
      key: const ValueKey<String>('sukoon-two-pane-secondary'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (onBack != null)
          SafeArea(
            bottom: false,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Semantics(
                button: true,
                label: backLabel,
                child: GestureDetector(
                  onTap: onBack,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SukoonSpacing.md,
                      vertical: SukoonSpacing.sm,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.arrow_back_rounded,
                          size: 20,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          backLabel,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        Expanded(child: secondary),
      ],
    );
  }
}

/// فاصل عمودي بسيط (حتى لا نعتمد على مكوّنات Material الثقيلة هنا).
class _SukoonVerticalDivider extends StatelessWidget {
  const _SukoonVerticalDivider({this.width = 1, this.color});

  final double width;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      color: color ?? Theme.of(context).colorScheme.outlineVariant,
    );
  }
}

// ---------------------------------------------------------------------------
// Device frame (demo / preview chrome)
// ---------------------------------------------------------------------------

/// إطار جهاز للمعاينة: يعرض المحتوى داخل هيكل هاتف/تابلت/ساعة/تلفاز/
/// سطح مكتب/قابل للطي بحجم منطقي حقيقي، مصغّرًا ليناسب المساحة.
///
/// المحتوى يستلم [MediaQuery] بحجم الجهاز المرجعي، لذا تستجيب
/// [SukoonAdaptiveShell] داخله لشكل الجهاز المعروض لا لنافذة المضيف.
/// Renders [child] inside device chrome at its true logical size,
/// scaled to fit. The child receives a [MediaQuery] of the device's
/// reference size, so an inner [SukoonAdaptiveShell] reacts to the
/// framed device, not the host window. Ideal for demo switchers,
/// docs and design reviews.
class SukoonDeviceFrame extends StatelessWidget {
  const SukoonDeviceFrame({
    super.key,
    required this.formFactor,
    required this.child,
    this.label,
    this.showLabel = true,
    this.maxHeight,
  });

  final SukoonFormFactor formFactor;
  final Widget child;

  /// تسمية أسفل الإطار؛ الافتراضي اسم الجهاز + أبعاده.
  final String? label;
  final bool showLabel;

  /// أقصى ارتفاع للإطار قبل التصغير.
  final double? maxHeight;

  double get _bezel => switch (formFactor) {
    SukoonFormFactor.watch => 14,
    SukoonFormFactor.phone => 12,
    SukoonFormFactor.foldable => 10,
    SukoonFormFactor.tablet => 16,
    SukoonFormFactor.desktop => 14,
    SukoonFormFactor.tv => 16,
  };

  double get _cornerRadius => switch (formFactor) {
    SukoonFormFactor.watch => 52,
    SukoonFormFactor.phone => 48,
    SukoonFormFactor.foldable => 28,
    SukoonFormFactor.tablet => 32,
    SukoonFormFactor.desktop => 18,
    SukoonFormFactor.tv => 14,
  };

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Size logical = formFactor.referenceSize;
    final double bezel = _bezel;
    final Size outer = Size(
      logical.width + bezel * 2,
      logical.height + bezel * 2 + _extraChromeHeight,
    );

    final Widget framed = SizedBox(
      width: outer.width,
      height: outer.height,
      child: Column(
        children: <Widget>[
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF14181A),
                borderRadius: BorderRadius.circular(_cornerRadius),
                border: Border.all(
                  color: scheme.outline.withValues(alpha: 0.6),
                  width: 1.5,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: scheme.shadow.withValues(alpha: 0.28),
                    blurRadius: 36,
                    offset: const Offset(0, 18),
                  ),
                ],
              ),
              padding: EdgeInsets.all(bezel),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(
                  math.max(6, _cornerRadius - bezel),
                ),
                child: Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: MediaQuery(
                        data: MediaQuery.of(context).copyWith(size: logical),
                        child: SizedBox(
                          width: logical.width,
                          height: logical.height,
                          child: child,
                        ),
                      ),
                    ),
                    ..._chromeOverlays(scheme),
                  ],
                ),
              ),
            ),
          ),
          if (formFactor == SukoonFormFactor.tv) _tvStand(scheme),
          if (formFactor == SukoonFormFactor.desktop) _desktopStand(scheme),
        ],
      ),
    );

    return Semantics(
      container: true,
      label: 'إطار معاينة: ${formFactor.arabicLabel}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight ?? 720),
              child: FittedBox(fit: BoxFit.contain, child: framed),
            ),
          ),
          if (showLabel) ...<Widget>[
            const SizedBox(height: SukoonSpacing.sm),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(formFactor.icon, size: 17, color: scheme.primary),
                const SizedBox(width: 6),
                Text(
                  label ??
                      '${formFactor.arabicLabel} · '
                          '${logical.width.toInt()}×${logical.height.toInt()}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                SukoonSeedDot(size: 6, color: scheme.tertiary),
              ],
            ),
          ],
        ],
      ),
    );
  }

  double get _extraChromeHeight => switch (formFactor) {
    SukoonFormFactor.tv => 34,
    SukoonFormFactor.desktop => 22,
    _ => 0,
  };

  List<Widget> _chromeOverlays(ColorScheme scheme) {
    switch (formFactor) {
      case SukoonFormFactor.phone:
        // جزيرة ديناميكية / نتوء كاميرا.
        return <Widget>[
          Positioned(
            top: 10,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 112,
                height: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFF14181A),
                  borderRadius: BorderRadius.circular(SukoonRadius.pill),
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 10),
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: Color(0xFF2C3E46),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ];
      case SukoonFormFactor.foldable:
        // خط الطيّ في المنتصف.
        return <Widget>[
          Center(
            child: Container(
              width: 3,
              color: Colors.black.withValues(alpha: 0.10),
            ),
          ),
        ];
      case SukoonFormFactor.tablet:
      case SukoonFormFactor.desktop:
        return <Widget>[
          Positioned(
            top: 7,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF2C3E46),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ];
      case SukoonFormFactor.watch:
      case SukoonFormFactor.tv:
        return const <Widget>[];
    }
  }

  Widget _tvStand(ColorScheme scheme) {
    return Column(
      children: <Widget>[
        Container(width: 90, height: 20, color: const Color(0xFF14181A)),
        Container(
          width: 300,
          height: 12,
          decoration: BoxDecoration(
            color: const Color(0xFF14181A),
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
          ),
        ),
      ],
    );
  }

  Widget _desktopStand(ColorScheme scheme) {
    return Container(
      width: 340,
      height: 20,
      decoration: const BoxDecoration(
        color: Color(0xFF14181A),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(14)),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// One-liner luxury shells (built on SukoonAdaptiveShell)
// ---------------------------------------------------------------------------

/// قشرة لوحة تحكم فاخرة بسطر واحد — شريط علوي (عنوان + بحث + إجراءات)
/// فوق [SukoonAdaptiveShell]: شريط جانبي على سطح المكتب/الويب، سكة
/// على التابلت، حبّة سفلية على الهاتف. مكوّن مكتبة جاهز للمنتج،
/// ليس للعرض فقط.
/// One-liner luxury dashboard shell: top bar (title, search slot,
/// actions) over [SukoonAdaptiveShell] — sidebar on desktop/web,
/// rail on tablet, bottom pill on phone. A reusable product shell.
class SukoonDashboardShell extends StatelessWidget {
  const SukoonDashboardShell({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.content,
    this.title = 'لوحة التحكم',
    this.subtitle,
    this.search,
    this.topBarActions = const <Widget>[],
    this.sidebarHeader,
    this.sidebarFooter,
    this.formFactorOverride,
    this.tvHint = false,
  });

  final List<SukoonShellDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  /// محتوى الصفحة الحالية.
  final Widget content;

  final String title;
  final String? subtitle;

  /// خانة بحث اختيارية في الشريط العلوي (تنطوي على الهاتف الضيق).
  final Widget? search;

  /// إجراءات الشريط العلوي (إشعارات، ملف مستخدم…).
  final List<Widget> topBarActions;

  final Widget? sidebarHeader;
  final Widget? sidebarFooter;
  final SukoonFormFactor? formFactorOverride;
  final bool tvHint;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonFormFactor factor =
        formFactorOverride ??
        formFactorForSize(MediaQuery.sizeOf(context), tvHint: tvHint);
    final bool compactTopBar =
        factor == SukoonFormFactor.phone || factor == SukoonFormFactor.watch;

    return ColoredBox(
      color: scheme.surface,
      child: Column(
        key: const ValueKey<String>('sukoon-dashboard-shell'),
        children: <Widget>[
          Container(
            key: const ValueKey<String>('sukoon-dashboard-topbar'),
            padding: EdgeInsets.fromLTRB(
              compactTopBar ? SukoonSpacing.md : SukoonSpacing.xl,
              SukoonSpacing.md,
              compactTopBar ? SukoonSpacing.md : SukoonSpacing.xl,
              SukoonSpacing.md,
            ),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
            ),
            child: SafeArea(
              bottom: false,
              child: Row(
                children: <Widget>[
                  const SukoonSeedDot(size: 11),
                  const SizedBox(width: SukoonSpacing.sm),
                  Expanded(
                    flex: compactTopBar ? 1 : 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurface,
                          ),
                        ),
                        if (subtitle != null && !compactTopBar)
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (search != null && !compactTopBar) ...<Widget>[
                    Expanded(flex: 3, child: search!),
                    const SizedBox(width: SukoonSpacing.md),
                  ],
                  ...topBarActions,
                ],
              ),
            ),
          ),
          Expanded(
            child: SukoonAdaptiveShell(
              destinations: destinations,
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              title: title,
              header: sidebarHeader,
              footer: sidebarFooter,
              formFactorOverride: factor,
              body: content,
            ),
          ),
        ],
      ),
    );
  }
}

/// قشرة إعدادات بسطر واحد: أقسام على جانب وتفاصيل القسم على الجانب
/// الآخر عبر [SukoonTwoPane] — تنطوي على الهاتف إلى قائمة ثم تفاصيل
/// مع زر رجوع.
/// One-liner settings shell: section list + section detail via
/// [SukoonTwoPane]; collapses on phone to list → detail with back.
class SukoonSettingsShell extends StatelessWidget {
  const SukoonSettingsShell({
    super.key,
    required this.sections,
    required this.selectedIndex,
    required this.onSectionSelected,
    required this.detail,
    this.title = 'الإعدادات',
    this.showDetailOnPhone = false,
    this.onBack,
    this.formFactorOverride,
  });

  /// أقسام الإعدادات (تُعرض كوجهات).
  final List<SukoonShellDestination> sections;
  final int selectedIndex;
  final ValueChanged<int> onSectionSelected;

  /// محتوى القسم المحدد.
  final Widget detail;

  final String title;

  /// على الهاتف: عرض التفاصيل بدل القائمة.
  final bool showDetailOnPhone;
  final VoidCallback? onBack;
  final SukoonFormFactor? formFactorOverride;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    final Widget list = Container(
      key: const ValueKey<String>('sukoon-settings-sections'),
      color: scheme.surfaceContainerLow,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(SukoonSpacing.md),
          children: <Widget>[
            Row(
              children: <Widget>[
                const SukoonSeedDot(size: 11),
                const SizedBox(width: SukoonSpacing.sm),
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: SukoonSpacing.md),
            for (int i = 0; i < sections.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: _SidebarDestination(
                  destination: sections[i],
                  selected: i == selectedIndex,
                  onTap: () => onSectionSelected(i),
                ),
              ),
          ],
        ),
      ),
    );

    return ColoredBox(
      color: scheme.surface,
      child: SukoonTwoPane(
        primary: list,
        secondary: detail,
        showSecondary: showDetailOnPhone,
        onBack: onBack,
        primaryFlex: 2,
        secondaryFlex: 4,
        formFactorOverride: formFactorOverride,
      ),
    );
  }
}
