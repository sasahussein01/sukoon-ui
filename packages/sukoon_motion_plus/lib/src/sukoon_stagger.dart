// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// قوائم متدرجة الظهور — staggered list/grid entrance on top of
// `auto_animated` (flutter_staggered_animations cannot resolve on
// Dart 3: its SDK constraint is <3.0.0), wearing the Seed Bloom
// entrance: fade + gentle rise + petal scale, RTL aware.

import 'package:auto_animated/auto_animated.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

/// إعدادات التدرّج — timing for staggered entrances, in Sukoon tokens.
class SukoonStaggerConfig {
  const SukoonStaggerConfig({
    this.delay = Duration.zero,
    this.interval = const Duration(milliseconds: 70),
    this.duration = SukoonMotion.settle,
    this.visibleFraction = 0.05,
    this.reAnimateOnVisibility = false,
  });

  /// تأخير قبل أول عنصر.
  final Duration delay;

  /// الفاصل بين ظهور عنصر والذي يليه.
  final Duration interval;

  /// مدة حركة كل عنصر.
  final Duration duration;

  /// نسبة ظهور العنصر لبدء حركته (0..1).
  final double visibleFraction;

  /// إعادة الحركة كلما عاد العنصر للظهور.
  final bool reAnimateOnVisibility;

  /// الإعداد الهادئ الافتراضي.
  static const SukoonStaggerConfig calm = SukoonStaggerConfig();

  /// إعداد أسرع للقوائم الطويلة.
  static const SukoonStaggerConfig swift = SukoonStaggerConfig(
    interval: Duration(milliseconds: 40),
    duration: SukoonMotion.bloom,
  );

  /// يحوّل الإعداد لخيارات auto_animated.
  LiveOptions toLiveOptions() => LiveOptions(
        delay: delay,
        showItemInterval: interval,
        showItemDuration: duration,
        visibleFraction: visibleFraction,
        reAnimateOnVisibility: reAnimateOnVisibility,
      );
}

/// دخول «تفتّح البذرة» لعنصر واحد — applies the Seed Bloom entrance to
/// [child] from an [animation] supplied by a staggered list/grid (or any
/// [AnimationController]): opacity blooms in, the element rises a few
/// pixels and scales from its seed point. In RTL the horizontal drift
/// mirrors automatically.
class SukoonBloomEntrance extends StatelessWidget {
  const SukoonBloomEntrance({
    super.key,
    required this.animation,
    required this.child,
    this.rise = 18,
    this.drift = 10,
    this.fromScale = 0.96,
  });

  /// تقدّم الحركة 0..1.
  final Animation<double> animation;

  /// العنصر الظاهر.
  final Widget child;

  /// مقدار الصعود بالبكسل.
  final double rise;

  /// انحراف أفقي خفيف (ينعكس في RTL).
  final double drift;

  /// الحجم الابتدائي نسبةً للحجم النهائي.
  final double fromScale;

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (BuildContext context, Widget? child) {
        final double t = SukoonMotion.bloomCurve
            .transform(animation.value.clamp(0.0, 1.0));
        final double fade =
            Curves.easeOut.transform(animation.value.clamp(0.0, 1.0));
        return Opacity(
          opacity: fade,
          child: Transform.translate(
            offset: Offset((rtl ? drift : -drift) * (1 - t), rise * (1 - t)),
            child: Transform.scale(
              scale: fromScale + (1 - fromScale) * t,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// قائمة سكون متدرجة — a [ListView] whose items bloom in one after
/// another as they scroll into view.
class SukoonStaggeredList extends StatelessWidget {
  const SukoonStaggeredList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.config = SukoonStaggerConfig.calm,
    this.separatorBuilder,
    this.padding,
    this.controller,
    this.physics,
    this.shrinkWrap = false,
    this.scrollDirection = Axis.vertical,
    this.reverse = false,
  });

  /// عدد العناصر.
  final int itemCount;

  /// يبني العنصر عند الفهرس (بدون حركة — تُضاف تلقائياً).
  final IndexedWidgetBuilder itemBuilder;

  /// إعدادات التدرّج.
  final SukoonStaggerConfig config;

  /// فاصل اختياري بين العناصر.
  final IndexedWidgetBuilder? separatorBuilder;

  /// حشوة القائمة.
  final EdgeInsetsGeometry? padding;

  /// متحكم التمرير.
  final ScrollController? controller;

  /// فيزياء التمرير.
  final ScrollPhysics? physics;

  /// تقليص الحجم للمحتوى.
  final bool shrinkWrap;

  /// اتجاه التمرير.
  final Axis scrollDirection;

  /// عكس الاتجاه.
  final bool reverse;

  @override
  Widget build(BuildContext context) {
    return LiveList.options(
      options: config.toLiveOptions(),
      itemCount: itemCount,
      padding: padding,
      controller: controller,
      physics: physics,
      shrinkWrap: shrinkWrap,
      scrollDirection: scrollDirection,
      reverse: reverse,
      separatorBuilder: separatorBuilder,
      itemBuilder: (BuildContext context, int index, Animation<double> a) =>
          SukoonBloomEntrance(
        animation: a,
        child: itemBuilder(context, index),
      ),
    );
  }
}

/// شبكة سكون متدرجة — a [GridView] whose cells bloom in staggered.
class SukoonStaggeredGrid extends StatelessWidget {
  const SukoonStaggeredGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.gridDelegate,
    this.config = SukoonStaggerConfig.calm,
    this.padding,
    this.controller,
    this.physics,
    this.shrinkWrap = false,
  });

  /// عدد الخلايا.
  final int itemCount;

  /// يبني الخلية عند الفهرس (بدون حركة — تُضاف تلقائياً).
  final IndexedWidgetBuilder itemBuilder;

  /// مخطط الشبكة (أعمدة/مسافات).
  final SliverGridDelegate gridDelegate;

  /// إعدادات التدرّج.
  final SukoonStaggerConfig config;

  /// حشوة الشبكة.
  final EdgeInsetsGeometry? padding;

  /// متحكم التمرير.
  final ScrollController? controller;

  /// فيزياء التمرير.
  final ScrollPhysics? physics;

  /// تقليص الحجم للمحتوى.
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return LiveGrid.options(
      options: config.toLiveOptions(),
      itemCount: itemCount,
      gridDelegate: gridDelegate,
      padding: padding,
      controller: controller,
      physics: physics,
      shrinkWrap: shrinkWrap,
      itemBuilder: (BuildContext context, int index, Animation<double> a) =>
          SukoonBloomEntrance(
        animation: a,
        child: itemBuilder(context, index),
      ),
    );
  }
}
