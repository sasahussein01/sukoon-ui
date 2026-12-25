// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// خطوط زمنية للحركة — timeline helpers on `simple_animations`
// (MovieTween scenes), plus the signature Seed Bloom movie built from
// SukoonMotion tokens: anticipation → bloom → settle.

import 'package:simple_animations/simple_animations.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

/// خصائص فيلم «تفتّح البذرة» — properties animated by
/// [SukoonSeedBloomMovie].
enum SukoonBloomProp { opacity, scale, rise, seedGlow }

/// فيلم تفتّح البذرة — the signature Sukoon entrance as a reusable
/// [MovieTween]: the element contracts toward its seed point
/// (anticipation), unfolds like a petal (bloom) while a golden glow
/// peaks, then settles elastically in shape only.
///
/// ```dart
/// SukoonTimeline(
///   tween: SukoonSeedBloomMovie.build(),
///   builder: (context, movie, child) => Opacity(
///     opacity: movie.opacity,
///     child: Transform.scale(scale: movie.scale, child: child),
///   ),
///   child: const MyCard(),
/// )
/// ```
abstract final class SukoonSeedBloomMovie {
  /// المدة الكلية للفيلم.
  static const Duration totalDuration = Duration(
    milliseconds: 140 + 320 + 460, // anticipation + bloom + settle
  );

  /// يبني الفيلم؛ [rise] مقدار الصعود، و[fromScale] الحجم الابتدائي.
  static MovieTween build({double rise = 16, double fromScale = 0.94}) {
    const Duration anticipation = SukoonMotion.anticipation;
    const Duration bloomEnd = Duration(milliseconds: 140 + 320);
    return MovieTween(curve: SukoonMotion.travelCurve)
      // Anticipation: contract slightly toward the seed point.
      ..scene(begin: Duration.zero, duration: anticipation)
          .tween(SukoonBloomProp.scale,
              Tween<double>(begin: fromScale, end: fromScale - 0.02),
              curve: Curves.easeOut)
      ..scene(begin: Duration.zero, duration: bloomEnd)
          .tween(SukoonBloomProp.opacity, Tween<double>(begin: 0, end: 1),
              curve: Curves.easeOut)
      ..scene(begin: Duration.zero, duration: bloomEnd)
          .tween(SukoonBloomProp.rise, Tween<double>(begin: rise, end: 0))
      // Bloom + settle: unfold with the signature overshoot curve.
      ..scene(begin: anticipation, end: totalDuration)
          .tween(
            SukoonBloomProp.scale,
            Tween<double>(begin: fromScale - 0.02, end: 1),
            curve: SukoonMotion.bloomCurve,
          )
      // Golden seed glow peaks mid-bloom then fades.
      ..scene(begin: anticipation, duration: SukoonMotion.bloom)
          .tween(SukoonBloomProp.seedGlow, Tween<double>(begin: 0, end: 1),
              curve: Curves.easeOut)
      ..scene(begin: bloomEnd, duration: SukoonMotion.settle)
          .tween(SukoonBloomProp.seedGlow, Tween<double>(begin: 1, end: 0),
              curve: Curves.easeIn);
  }
}

/// قراءة مريحة لخصائص فيلم التفتّح.
extension SukoonBloomMovieX on Movie {
  /// الشفافية 0..1.
  double get opacity => get<double>(SukoonBloomProp.opacity);

  /// الحجم النسبي.
  double get scale => get<double>(SukoonBloomProp.scale);

  /// الإزاحة الرأسية المتبقية بالبكسل.
  double get rise => get<double>(SukoonBloomProp.rise);

  /// توهّج البذرة الذهبية 0..1.
  double get seedGlow => get<double>(SukoonBloomProp.seedGlow);
}

/// خط زمني يُشغَّل مرة واحدة — plays a [MovieTween] (or any
/// [Animatable]) once on mount, Sukoon-timed by default.
class SukoonTimeline<T> extends StatelessWidget {
  const SukoonTimeline({
    super.key,
    required this.tween,
    required this.builder,
    this.duration,
    this.delay = Duration.zero,
    this.curve = Curves.linear,
    this.child,
    this.onCompleted,
  });

  /// الخط الزمني (غالباً [MovieTween]).
  final Animatable<T> tween;

  /// يبني الويدجت من القيمة الحالية.
  final Widget Function(BuildContext context, T value, Widget? child) builder;

  /// المدة؛ الافتراضي مدة الفيلم نفسه إن كان [MovieTween].
  final Duration? duration;

  /// تأخير البدء.
  final Duration delay;

  /// منحنى عام (المشاهد تستطيع تجاوزه).
  final Curve curve;

  /// طفل ثابت يُمرَّر للباني.
  final Widget? child;

  /// يُستدعى عند اكتمال التشغيل.
  final VoidCallback? onCompleted;

  @override
  Widget build(BuildContext context) {
    final Duration effective = duration ??
        (tween is MovieTween
            ? (tween as MovieTween).duration
            : SukoonMotion.settle);
    return PlayAnimationBuilder<T>(
      tween: tween,
      duration: effective,
      delay: delay,
      curve: curve,
      onCompleted: onCompleted,
      builder: builder,
      child: child,
    );
  }
}

/// حركة متكررة هادئة — loops an [Animatable] forever (breathing seed,
/// shimmer). Prefer [SukoonMirror] for back-and-forth motion so loops
/// never jump.
class SukoonLoop<T> extends StatelessWidget {
  const SukoonLoop({
    super.key,
    required this.tween,
    required this.builder,
    this.duration = const Duration(seconds: 2),
    this.curve = Curves.easeInOut,
    this.child,
  });

  /// الحركة المتكررة.
  final Animatable<T> tween;

  /// يبني الويدجت من القيمة الحالية.
  final Widget Function(BuildContext context, T value, Widget? child) builder;

  /// مدة الدورة الواحدة.
  final Duration duration;

  /// منحنى الدورة.
  final Curve curve;

  /// طفل ثابت يُمرَّر للباني.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return LoopAnimationBuilder<T>(
      tween: tween,
      duration: duration,
      curve: curve,
      builder: builder,
      child: child,
    );
  }
}

/// حركة ذهاب وإياب — mirrors an [Animatable] back and forth smoothly;
/// the calm choice for pulsing seeds and floating petals.
class SukoonMirror<T> extends StatelessWidget {
  const SukoonMirror({
    super.key,
    required this.tween,
    required this.builder,
    this.duration = const Duration(seconds: 2),
    this.curve = Curves.easeInOut,
    this.child,
  });

  /// الحركة المتأرجحة.
  final Animatable<T> tween;

  /// يبني الويدجت من القيمة الحالية.
  final Widget Function(BuildContext context, T value, Widget? child) builder;

  /// مدة الاتجاه الواحد.
  final Duration duration;

  /// منحنى التأرجح.
  final Curve curve;

  /// طفل ثابت يُمرَّر للباني.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return MirrorAnimationBuilder<T>(
      tween: tween,
      duration: duration,
      curve: curve,
      builder: builder,
      child: child,
    );
  }
}

/// عنصر يتفتّح عند ظهوره — drop-in Seed Bloom entrance for any child,
/// with the golden seed glow painted behind it while it blooms.
class SukoonSeedBloom extends StatelessWidget {
  const SukoonSeedBloom({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.rise = 16,
    this.glow = true,
    this.onCompleted,
  });

  /// العنصر المتفتّح.
  final Widget child;

  /// تأخير البدء (للتدرّج اليدوي).
  final Duration delay;

  /// مقدار الصعود بالبكسل.
  final double rise;

  /// إظهار توهّج البذرة الذهبية أثناء التفتّح.
  final bool glow;

  /// يُستدعى عند اكتمال التفتّح.
  final VoidCallback? onCompleted;

  @override
  Widget build(BuildContext context) {
    final Color seed = context.colors.tertiary;
    return SukoonTimeline<Movie>(
      tween: SukoonSeedBloomMovie.build(rise: rise),
      delay: delay,
      onCompleted: onCompleted,
      child: child,
      builder: (BuildContext context, Movie movie, Widget? child) {
        return Opacity(
          opacity: movie.opacity.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, movie.rise),
            child: Transform.scale(
              scale: movie.scale,
              child: glow && movie.seedGlow > 0.01
                  ? DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(SukoonRadius.lg),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: seed.withValues(
                                alpha: 0.35 * movie.seedGlow),
                            blurRadius: 28 * movie.seedGlow,
                            spreadRadius: 2 * movie.seedGlow,
                          ),
                        ],
                      ),
                      child: child,
                    )
                  : child,
            ),
          ),
        );
      },
    );
  }
}
