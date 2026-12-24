// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 motion library: a catalog of 30+ named effects behind one
// SukoonAnimate wrapper (delay / duration / curve / repeat), plus a
// playground grid that replays every effect on tap. Reduced-motion
// renders the child settled, with no animation.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../../colors.dart';
import '../../../icons.dart';
import '../../../ink_well.dart';
import '../../../material.dart';
import '../../app/sukoon_app.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';

/// تأثيرات سكون المسماة — the named Sukoon effect catalog (32 effects).
enum SukoonEffect {
  fade('تلاشي'),
  slideUp('انزلاق لأعلى'),
  slideDown('انزلاق لأسفل'),
  slideStart('انزلاق من البداية'),
  slideEnd('انزلاق من النهاية'),
  scaleIn('تكبير'),
  zoom('زوم'),
  rotateIn('دوران'),
  flipX('قلب أفقي'),
  flipY('قلب عمودي'),
  bounce('ارتداد'),
  elastic('مرن'),
  shake('اهتزاز'),
  pulse('نبض'),
  heartbeat('نبض قلب'),
  shimmer('لمعان'),
  typewriter('آلة كاتبة'),
  counter('عدّاد'),
  morphRadius('تحوّل الزوايا'),
  blurIn('ضبابية'),
  swing('تأرجح'),
  tada('احتفال'),
  jello('جيلي'),
  rubberBand('شريط مطاطي'),
  flash('وميض'),
  glow('توهّج'),
  floatY('طفو'),
  spin('دوران كامل'),
  unfold('انبساط'),
  seedBloom('تفتّح البذرة'),
  petalDrop('سقوط بتلة'),
  wave('موجة');

  const SukoonEffect(this.arabicLabel);

  /// الاسم بالعربية — Arabic display name.
  final String arabicLabel;

  /// هل التأثير حلقي بطبيعته — naturally looping effects.
  bool get loops => switch (this) {
    SukoonEffect.pulse ||
    SukoonEffect.heartbeat ||
    SukoonEffect.shimmer ||
    SukoonEffect.glow ||
    SukoonEffect.floatY ||
    SukoonEffect.spin ||
    SukoonEffect.wave => true,
    _ => false,
  };
}

/// غلاف تأثير واحد لأي عنصر — apply any [SukoonEffect] to a child.
///
/// ```dart
/// SukoonAnimate(effect: SukoonEffect.seedBloom, child: Card(...))
/// SukoonAnimate(effect: SukoonEffect.pulse, repeat: true, child: dot)
/// ```
///
/// Entrance effects play once after [delay]; [repeat] loops them (with
/// [reverse] ping-pong). [trigger] — bump the value to replay on demand.
/// Text effects ([SukoonEffect.typewriter] / [SukoonEffect.counter]) read
/// [text] / [counterTo] and ignore [child] when provided.
class SukoonAnimate extends StatefulWidget {
  const SukoonAnimate({
    super.key,
    required this.effect,
    this.child,
    this.text,
    this.counterTo,
    this.delay = Duration.zero,
    this.duration,
    this.curve,
    this.repeat = false,
    this.reverse = false,
    this.trigger = 0,
    this.intensity = 1.0,
    this.style,
    this.onCompleted,
  });

  final SukoonEffect effect;
  final Widget? child;

  /// نص الآلة الكاتبة — text for the typewriter effect.
  final String? text;

  /// هدف العدّاد — counter target value.
  final num? counterTo;

  /// تأخير البدء — start delay.
  final Duration delay;

  /// المدة — duration (sensible per-effect default when null).
  final Duration? duration;

  /// منحنى الحركة — curve (per-effect default when null).
  final Curve? curve;

  /// تكرار حلقي — loop forever.
  final bool repeat;

  /// ذهاب وإياب — ping-pong when repeating.
  final bool reverse;

  /// زد لإعادة التشغيل — bump to replay.
  final int trigger;

  /// شدة التأثير — effect intensity multiplier.
  final double intensity;

  /// نمط نص الآلة الكاتبة/العدّاد — text style for text effects.
  final TextStyle? style;

  /// اكتمل التشغيل — one play finished.
  final VoidCallback? onCompleted;

  @override
  State<SukoonAnimate> createState() => _SukoonAnimateState();
}

class _SukoonAnimateState extends State<SukoonAnimate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  Timer? _delayTimer;

  Duration get _duration =>
      widget.duration ??
      switch (widget.effect) {
        SukoonEffect.shake || SukoonEffect.flash => SukoonMotion.settle,
        SukoonEffect.typewriter ||
        SukoonEffect.counter => const Duration(milliseconds: 1400),
        SukoonEffect.pulse ||
        SukoonEffect.heartbeat ||
        SukoonEffect.floatY ||
        SukoonEffect.glow ||
        SukoonEffect.shimmer ||
        SukoonEffect.wave => const Duration(milliseconds: 1600),
        SukoonEffect.spin => const Duration(milliseconds: 2400),
        _ => SukoonMotion.settle,
      };

  Curve get _curve =>
      widget.curve ??
      switch (widget.effect) {
        SukoonEffect.bounce => Curves.bounceOut,
        SukoonEffect.elastic => Curves.elasticOut,
        SukoonEffect.seedBloom ||
        SukoonEffect.scaleIn => SukoonMotion.bloomCurve,
        _ => SukoonMotion.travelCurve,
      };

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: _duration);
    _c.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) widget.onCompleted?.call();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _schedule();
    });
  }

  void _schedule() {
    _delayTimer?.cancel();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
      return;
    }
    _delayTimer = Timer(widget.delay, () {
      if (!mounted) return;
      if (widget.repeat) {
        _c.repeat(reverse: widget.reverse);
      } else {
        _c.forward(from: 0);
      }
    });
  }

  @override
  void didUpdateWidget(SukoonAnimate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger ||
        widget.effect != oldWidget.effect) {
      _c.duration = _duration;
      _c.value = 0;
      _schedule();
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: _c,
      builder: (BuildContext context, _) {
        final double raw = reduce ? 1.0 : _c.value;
        final double t = _curve.transform(raw.clamp(0.0, 1.0));
        return _apply(context, raw, t);
      },
    );
  }

  Widget _content(BuildContext context, double raw) {
    if (widget.effect == SukoonEffect.typewriter && widget.text != null) {
      final int chars = (widget.text!.length * raw).ceil();
      final String shown = widget.text!.substring(
        0,
        chars.clamp(0, widget.text!.length),
      );
      return Text(
        '$shown${raw < 1 ? '▌' : ''}',
        style: widget.style ?? context.textTheme.bodyLarge,
      );
    }
    if (widget.effect == SukoonEffect.counter && widget.counterTo != null) {
      final num value = widget.counterTo! * raw;
      final String s = widget.counterTo is int
          ? value.round().toString()
          : value.toStringAsFixed(1);
      return Text(
        s.replaceAllMapped(
          RegExp('[0-9]'),
          (Match m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)],
        ),
        style: widget.style ?? context.textTheme.headlineMedium,
      );
    }
    return widget.child ?? const SizedBox.shrink();
  }

  Widget _apply(BuildContext context, double raw, double t) {
    final double k = widget.intensity;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double dir = rtl ? -1 : 1;
    Widget child = _content(context, raw);
    // Looping effects read raw phase; entrances read eased t.
    switch (widget.effect) {
      case SukoonEffect.fade:
        child = Opacity(opacity: t.clamp(0.0, 1.0), child: child);
      case SukoonEffect.slideUp:
        child = _slide(child, Offset(0, 0.35 * k * (1 - t)), t);
      case SukoonEffect.slideDown:
        child = _slide(child, Offset(0, -0.35 * k * (1 - t)), t);
      case SukoonEffect.slideStart:
        child = _slide(child, Offset(-0.4 * k * dir * (1 - t), 0), t);
      case SukoonEffect.slideEnd:
        child = _slide(child, Offset(0.4 * k * dir * (1 - t), 0), t);
      case SukoonEffect.scaleIn:
        child = Transform.scale(
          scale: (0.7 + 0.3 * t) * (t == 1 ? 1 : 1),
          child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
        );
      case SukoonEffect.zoom:
        child = Transform.scale(
          scale: 0.3 + 0.7 * t,
          child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
        );
      case SukoonEffect.rotateIn:
        child = Transform.rotate(
          angle: (1 - t) * -0.5 * k,
          child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
        );
      case SukoonEffect.flipX:
        child = Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX((1 - t) * math.pi / 2 * k),
          child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
        );
      case SukoonEffect.flipY:
        child = Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY((1 - t) * math.pi / 2 * k),
          child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
        );
      case SukoonEffect.bounce:
        child = Transform.translate(
          offset: Offset(0, -60 * k * (1 - Curves.bounceOut.transform(raw))),
          child: Opacity(opacity: (raw * 3).clamp(0.0, 1.0), child: child),
        );
      case SukoonEffect.elastic:
        child = Transform.scale(
          scale: 0.5 + 0.5 * Curves.elasticOut.transform(raw),
          child: child,
        );
      case SukoonEffect.shake:
        final double dx = math.sin(raw * math.pi * 6) * 10 * k * (1 - raw);
        child = Transform.translate(offset: Offset(dx, 0), child: child);
      case SukoonEffect.pulse:
        final double s = 1 + math.sin(raw * math.pi * 2) * 0.06 * k;
        child = Transform.scale(scale: s, child: child);
      case SukoonEffect.heartbeat:
        final double beat = _heartbeat(raw);
        child = Transform.scale(scale: 1 + beat * 0.14 * k, child: child);
      case SukoonEffect.shimmer:
        child = _ShimmerWrap(progress: raw, child: child);
      case SukoonEffect.typewriter || SukoonEffect.counter:
        break; // content already animated
      case SukoonEffect.morphRadius:
        child = ClipRRect(
          borderRadius: BorderRadiusDirectional.only(
            topStart: Radius.circular(8 + 28 * t),
            topEnd: Radius.circular(8 + 28 * t),
            bottomEnd: Radius.circular(8 + 28 * t),
            bottomStart: Radius.circular(36 - 26 * t),
          ),
          child: Transform.scale(scale: 0.92 + 0.08 * t, child: child),
        );
      case SukoonEffect.blurIn:
        child = ImageFiltered(
          imageFilter: ui.ImageFilter.blur(
            sigmaX: (1 - t) * 12 * k,
            sigmaY: (1 - t) * 12 * k,
          ),
          child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
        );
      case SukoonEffect.swing:
        final double angle = math.sin(raw * math.pi * 3) * 0.22 * k * (1 - raw);
        child = Transform.rotate(
          angle: angle,
          alignment: Alignment.topCenter,
          child: child,
        );
      case SukoonEffect.tada:
        final double s = 1 + math.sin(raw * math.pi * 4) * 0.1 * k * (1 - raw);
        final double r = math.sin(raw * math.pi * 6) * 0.06 * k * (1 - raw);
        child = Transform.rotate(
          angle: r,
          child: Transform.scale(scale: s, child: child),
        );
      case SukoonEffect.jello:
        final double skew = math.sin(raw * math.pi * 5) * 0.18 * k * (1 - raw);
        child = Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(0, 1, skew)
            ..setEntry(1, 0, -skew * 0.6),
          child: child,
        );
      case SukoonEffect.rubberBand:
        final double s = math.sin(raw * math.pi * 3) * 0.22 * k * (1 - raw);
        child = Transform.scale(
          scaleX: 1 + s,
          scaleY: 1 - s * 0.7,
          child: child,
        );
      case SukoonEffect.flash:
        final double opacity = raw < 0.5
            ? 1 - raw * 1.6
            : 0.2 + (raw - 0.5) * 1.6;
        child = Opacity(opacity: opacity.clamp(0.0, 1.0), child: child);
      case SukoonEffect.glow:
        final double g = 0.5 + 0.5 * math.sin(raw * math.pi * 2);
        child = DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(SukoonRadius.md),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: context.colors.secondary.withValues(
                  alpha: 0.25 + g * 0.4 * k,
                ),
                blurRadius: 12 + g * 22 * k,
                spreadRadius: g * 3,
              ),
            ],
          ),
          child: child,
        );
      case SukoonEffect.floatY:
        final double dy = math.sin(raw * math.pi * 2) * 8 * k;
        child = Transform.translate(offset: Offset(0, dy), child: child);
      case SukoonEffect.spin:
        child = Transform.rotate(angle: raw * math.pi * 2 * k, child: child);
      case SukoonEffect.unfold:
        child = Transform(
          alignment: Alignment.topCenter,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX((1 - t) * -math.pi / 2),
          child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
        );
      case SukoonEffect.seedBloom:
        // Seed dot grows, then petals (the child) bloom with overshoot.
        final double bloom = Curves.easeOutBack.transform(
          ((raw - 0.25) / 0.75).clamp(0.0, 1.0),
        );
        child = Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Transform.scale(
              scale: bloom.clamp(0.0, 1.2),
              child: Opacity(
                opacity: ((raw - 0.2) / 0.5).clamp(0.0, 1.0),
                child: child,
              ),
            ),
            if (raw < 0.45)
              Transform.scale(
                scale: 0.4 + raw * 2.2,
                child: Opacity(
                  opacity: (1 - raw / 0.45).clamp(0.0, 1.0),
                  child: const SukoonSeedDot(size: 18),
                ),
              ),
          ],
        );
      case SukoonEffect.petalDrop:
        final double fall = Curves.bounceOut.transform(raw);
        child = Transform.translate(
          offset: Offset(
            math.sin(raw * math.pi * 2) * 14 * k * (1 - raw),
            -70 * k * (1 - fall),
          ),
          child: Transform.rotate(
            angle: (1 - raw) * 0.6 * k,
            child: Opacity(opacity: (raw * 2.5).clamp(0.0, 1.0), child: child),
          ),
        );
      case SukoonEffect.wave:
        final double dy = math.sin(raw * math.pi * 2) * 5 * k;
        final double r = math.sin(raw * math.pi * 2 + 0.6) * 0.03 * k;
        child = Transform.translate(
          offset: Offset(0, dy),
          child: Transform.rotate(angle: r, child: child),
        );
    }
    return child;
  }

  Widget _slide(Widget child, Offset fraction, double t) {
    return FractionalTranslation(
      translation: fraction,
      child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
    );
  }

  double _heartbeat(double raw) {
    // Lub-dub: two quick beats then rest.
    double beat(double center, double width) {
      final double d = (raw - center).abs();
      return d < width ? 1 - d / width : 0;
    }

    return math.max(beat(0.14, 0.12), beat(0.38, 0.1) * 0.7);
  }
}

class _ShimmerWrap extends StatelessWidget {
  const _ShimmerWrap({required this.progress, required this.child});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (Rect bounds) {
        final double x = -1 + progress * 3;
        return LinearGradient(
          begin: Alignment(x - 0.6, 0),
          end: Alignment(x + 0.6, 0),
          colors: <Color>[
            colors.surface.withValues(alpha: 0),
            Colors.white.withValues(alpha: 0.45),
            colors.surface.withValues(alpha: 0),
          ],
        ).createShader(bounds);
      },
      child: child,
    );
  }
}

/// دخول متدرّج لقائمة — staggered entrance for a list of children.
class SukoonStaggerIn extends StatelessWidget {
  const SukoonStaggerIn({
    super.key,
    required this.children,
    this.effect = SukoonEffect.slideUp,
    this.step = const Duration(milliseconds: 70),
    this.spacing = SukoonSpacing.sm,
  });

  final List<Widget> children;
  final SukoonEffect effect;

  /// تأخير بين العناصر — delay between items.
  final Duration step;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < children.length; i++) ...<Widget>[
          if (i > 0) SizedBox(height: spacing),
          SukoonAnimate(effect: effect, delay: step * i, child: children[i]),
        ],
      ],
    );
  }
}

/// ساحة تجربة التأثيرات — playground grid; tap a tile to replay its effect.
class SukoonEffectPlayground extends StatefulWidget {
  const SukoonEffectPlayground({super.key, this.onEffectTap});

  /// نُقر تأثير — effect tile tapped.
  final ValueChanged<SukoonEffect>? onEffectTap;

  @override
  State<SukoonEffectPlayground> createState() => _SukoonEffectPlaygroundState();
}

class _SukoonEffectPlaygroundState extends State<SukoonEffectPlayground> {
  final Map<SukoonEffect, int> _triggers = <SukoonEffect, int>{};

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      label: 'ساحة تأثيرات الحركة، ${SukoonEffect.values.length} تأثيرًا',
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: SukoonSpacing.sm,
          crossAxisSpacing: SukoonSpacing.sm,
          childAspectRatio: 0.92,
        ),
        itemCount: SukoonEffect.values.length,
        itemBuilder: (BuildContext context, int i) {
          final SukoonEffect effect = SukoonEffect.values[i];
          return Semantics(
            button: true,
            label: 'تأثير ${effect.arabicLabel}، انقر للإعادة',
            child: Material(
              color: colors.surfaceContainerLow,
              shape: SukoonPetalBorder(
                radius: SukoonRadius.md,
                side: BorderSide(color: colors.outlineVariant),
              ),
              child: InkWell(
                customBorder: const SukoonPetalBorder(radius: SukoonRadius.md),
                onTap: () {
                  setState(() {
                    _triggers[effect] = (_triggers[effect] ?? 0) + 1;
                  });
                  widget.onEffectTap?.call(effect);
                },
                child: Padding(
                  padding: const EdgeInsets.all(SukoonSpacing.xs),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      SizedBox(
                        height: 52,
                        child: Center(
                          child: SukoonAnimate(
                            effect: effect,
                            trigger: _triggers[effect] ?? 0,
                            repeat: effect.loops,
                            text: effect == SukoonEffect.typewriter
                                ? 'سكون'
                                : null,
                            counterTo: effect == SukoonEffect.counter
                                ? 100
                                : null,
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: ShapeDecoration(
                                color: colors.primaryContainer,
                                shape: const SukoonPetalBorder(
                                  radius: SukoonRadius.sm,
                                ),
                              ),
                              child: Icon(
                                Icons.spa_outlined,
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: SukoonSpacing.xs),
                      Text(
                        effect.arabicLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.labelMedium,
                      ),
                      Text(
                        effect.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
