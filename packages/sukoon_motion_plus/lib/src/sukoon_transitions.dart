// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// انتقالات Material Motion بهوية سكون — wrappers around the official
// `animations` package, timed with SukoonMotion tokens and filled with
// the active Sukoon surface color so pages never flash white.

import 'package:animations/animations.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

/// نوع الانتقال بين الصفحات — the Material motion pattern to use.
///
/// * [sharedAxisHorizontal] — تنقّل جانبي (تبويبات متجاورة)، ينعكس مع RTL.
/// * [sharedAxisVertical] — تنقّل رأسي (خطوات متتابعة).
/// * [sharedAxisScaled] — تعمّق/تراجع (قائمة ← تفاصيل).
/// * [fadeThrough] — تبديل وجهات لا علاقة مكانية بينها.
/// * [fadeScale] — ظهور عنصر صغير (حوار/قائمة منبثقة).
enum SukoonTransitionKind {
  sharedAxisHorizontal,
  sharedAxisVertical,
  sharedAxisScaled,
  fadeThrough,
  fadeScale,
}

/// مدة الانتقال الافتراضية لكل نوع، من رموز حركة سكون.
extension SukoonTransitionKindX on SukoonTransitionKind {
  /// Default duration from [SukoonMotion] tokens.
  Duration get defaultDuration => switch (this) {
        SukoonTransitionKind.fadeScale => SukoonMotion.quick,
        SukoonTransitionKind.fadeThrough => SukoonMotion.bloom,
        _ => SukoonMotion.travel,
      };

  /// يبني الانتقال نفسه — used by [SukoonPageRoute] and
  /// [SukoonTransitionSwitcher]; exposed for custom routes.
  Widget build(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child, {
    bool reverse = false,
  }) {
    final Color fill = context.colors.surface;
    return switch (this) {
      SukoonTransitionKind.sharedAxisHorizontal => SharedAxisTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          transitionType: SharedAxisTransitionType.horizontal,
          fillColor: fill,
          child: child,
        ),
      SukoonTransitionKind.sharedAxisVertical => SharedAxisTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          transitionType: SharedAxisTransitionType.vertical,
          fillColor: fill,
          child: child,
        ),
      SukoonTransitionKind.sharedAxisScaled => SharedAxisTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          transitionType: SharedAxisTransitionType.scaled,
          fillColor: fill,
          child: child,
        ),
      SukoonTransitionKind.fadeThrough => FadeThroughTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          fillColor: fill,
          child: child,
        ),
      SukoonTransitionKind.fadeScale => FadeScaleTransition(
          animation: animation,
          child: child,
        ),
    };
  }
}

/// مسار صفحة بحركة سكون — a [PageRoute] using a Material motion pattern
/// with Sukoon timing. Push it directly or via [SukoonNavigatorX].
///
/// ```dart
/// Navigator.of(context).push(SukoonPageRoute<void>(
///   kind: SukoonTransitionKind.sharedAxisScaled,
///   builder: (_) => const DetailsPage(),
/// ));
/// ```
class SukoonPageRoute<T> extends PageRouteBuilder<T> {
  SukoonPageRoute({
    required WidgetBuilder builder,
    this.kind = SukoonTransitionKind.sharedAxisHorizontal,
    Duration? duration,
    super.settings,
    super.fullscreenDialog,
  }) : super(
          pageBuilder: (BuildContext context, _, _) => builder(context),
          transitionDuration: duration ?? kind.defaultDuration,
          reverseTransitionDuration: duration ?? kind.defaultDuration,
          transitionsBuilder: (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondary,
            Widget child,
          ) =>
              kind.build(context, animation, secondary, child),
        );

  /// نمط الحركة المستخدم.
  final SukoonTransitionKind kind;
}

/// مبدّل محتوى بحركة سكون — swaps [child] (give each child a distinct
/// [Key]) with a Material motion pattern; ideal for bottom-navigation
/// destinations and tab bodies. Set [reverse] when moving backwards so
/// shared-axis direction reads correctly.
class SukoonTransitionSwitcher extends StatelessWidget {
  const SukoonTransitionSwitcher({
    super.key,
    required this.child,
    this.kind = SukoonTransitionKind.fadeThrough,
    this.duration,
    this.reverse = false,
  });

  /// المحتوى الحالي — must carry a [Key] that changes per destination.
  final Widget child;

  /// نمط الحركة.
  final SukoonTransitionKind kind;

  /// المدة؛ الافتراضي من [SukoonMotion].
  final Duration? duration;

  /// اتجاه عكسي عند الرجوع لتبويب سابق.
  final bool reverse;

  @override
  Widget build(BuildContext context) {
    return PageTransitionSwitcher(
      duration: duration ?? kind.defaultDuration,
      reverse: reverse,
      transitionBuilder: (
        Widget child,
        Animation<double> animation,
        Animation<double> secondary,
      ) =>
          kind.build(context, animation, secondary, child, reverse: reverse),
      child: child,
    );
  }
}

/// تحوّل الحاوية بهوية سكون — container transform (card → page) with the
/// petal shape, calm Sukoon surfaces and Seed Bloom settle timing.
///
/// ```dart
/// SukoonContainerTransform<void>(
///   closedBuilder: (context, open) => ListTile(
///     title: const Text('محفظتي'),
///     onTap: open,
///   ),
///   openBuilder: (context, close) => const WalletPage(),
/// )
/// ```
class SukoonContainerTransform<T> extends StatelessWidget {
  const SukoonContainerTransform({
    super.key,
    required this.closedBuilder,
    required this.openBuilder,
    this.onClosed,
    this.duration,
    this.fadeThrough = false,
    this.closedColor,
    this.openColor,
    this.tappable = true,
    this.useRootNavigator = false,
  });

  /// يبني البطاقة المغلقة؛ استدعِ `open` لفتحها.
  final CloseContainerBuilder closedBuilder;

  /// يبني الصفحة المفتوحة؛ استدعِ `close` للإغلاق مع نتيجة اختيارية.
  final OpenContainerBuilder<T> openBuilder;

  /// يُستدعى بعد الإغلاق بالنتيجة.
  final ClosedCallback<T?>? onClosed;

  /// المدة؛ الافتراضي [SukoonMotion.settle].
  final Duration? duration;

  /// استخدام fade-through بدل fade العادي أثناء التحوّل.
  final bool fadeThrough;

  /// لون البطاقة المغلقة؛ الافتراضي سطح سكون المنخفض.
  final Color? closedColor;

  /// لون الصفحة المفتوحة؛ الافتراضي سطح سكون.
  final Color? openColor;

  /// هل البطاقة قابلة للنقر لفتحها تلقائياً.
  final bool tappable;

  /// فتح الصفحة على الملاح الجذري.
  final bool useRootNavigator;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return OpenContainer<T>(
      // animations paints its own (flutter) Material; Sukoon widgets
      // (ListTile, ink) look up the Sukoon Material ancestor, so provide
      // a transparent one inside both builders.
      closedBuilder: (BuildContext context, VoidCallback open) => Material(
        type: MaterialType.transparency,
        child: closedBuilder(context, open),
      ),
      openBuilder: (BuildContext context, CloseContainerActionCallback<T?> close) =>
          Material(
        type: MaterialType.transparency,
        child: openBuilder(context, close),
      ),
      onClosed: onClosed,
      tappable: tappable,
      useRootNavigator: useRootNavigator,
      transitionDuration: duration ?? SukoonMotion.settle,
      transitionType: fadeThrough
          ? ContainerTransitionType.fadeThrough
          : ContainerTransitionType.fade,
      closedColor: closedColor ?? colors.surfaceContainerLow,
      openColor: openColor ?? colors.surface,
      middleColor: colors.surfaceContainer,
      closedElevation: SukoonElevation.card,
      openElevation: SukoonElevation.flat,
      closedShape: const SukoonPetalBorder(radius: SukoonRadius.lg),
      openShape: const RoundedRectangleBorder(),
    );
  }
}

/// تنقّل سريع بحركة سكون من أي سياق.
extension SukoonNavigatorX on BuildContext {
  /// يدفع صفحة جديدة بنمط حركة سكون.
  Future<T?> pushSukoon<T>(
    Widget page, {
    SukoonTransitionKind kind = SukoonTransitionKind.sharedAxisHorizontal,
    Duration? duration,
  }) {
    return Navigator.of(this).push<T>(
      SukoonPageRoute<T>(
        kind: kind,
        duration: duration,
        builder: (_) => page,
      ),
    );
  }
}
