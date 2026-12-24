// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// نموّ سكون (v11) — أدوات منتج قابلة لإعادة الاستخدام: جولة تعريفية
// (coach marks)، أعلام ميزات واختبارات A/B، لوحة تحليلات (KPI وقمع
// واحتفاظ وأفواج)، بطاقة تقرير عطل، ورقة ملاحظات مع رسم على لقطة،
// «ما الجديد»، ومطالبة بالتقييم. هوية سكون: زوايا بتلة، بذرة ذهبية،
// أخضر مريمي وذهبي، Seed Bloom، عربي RTL أولًا.
// Sukoon Growth (v11) — reusable product kits: coach-mark tour,
// feature flags + A/B switcher, analytics dashboard (KPIs, funnel,
// retention curve, cohort heatmap), crash report card, feedback sheet
// with screenshot annotation, what's-new sheet, and a rating prompt
// with store/feedback branching. All data arrives via models and
// callbacks; nothing here talks to a backend.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../../divider.dart';
import '../../icons.dart';
import '../../input_border.dart';
import '../../input_decorator.dart';
import '../../progress_indicator.dart';
import '../../text_field.dart';
import '../../theme.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

// ---------------------------------------------------------------------------
// Shared private chrome
// ---------------------------------------------------------------------------

class _PetalCard extends StatelessWidget {
  const _PetalCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(SukoonSpacing.lg),
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? scheme.surfaceContainerLow,
        borderRadius: SukoonRadius.petal,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: child,
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.onTap,
    this.icon,
    this.gold = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool enabled = onTap != null;
    final Color bg = gold ? scheme.tertiary : scheme.primary;
    final Color fg = gold ? scheme.onTertiary : scheme.onPrimary;

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        onTap: enabled
            ? () {
                HapticFeedback.selectionClick();
                onTap!();
              }
            : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.45,
          child: Container(
            constraints: const BoxConstraints(minHeight: 50),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(SukoonRadius.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, size: 19, color: fg),
                  const SizedBox(width: 7),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GhostButton extends StatelessWidget {
  const _GhostButton({required this.label, required this.onTap, this.icon});

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
            border: Border.all(color: scheme.outline),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 18, color: scheme.onSurfaceVariant),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.subtitle, this.icon});

  final String title;
  final String? subtitle;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (icon != null) ...<Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: SukoonRadius.petalSmall,
            ),
            child: Icon(icon, size: 20, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(width: SukoonSpacing.sm),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  SukoonSeedDot(size: 7, color: scheme.tertiary),
                ],
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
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

/// مفتاح تبديل بهوية سكون (بذرة ذهبية تنزلق داخل حبّة).
class _GrowthSwitch extends StatelessWidget {
  const _GrowthSwitch({
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      toggled: value,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onChanged == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onChanged!(!value);
              },
        child: AnimatedContainer(
          duration: reduceMotion ? Duration.zero : SukoonMotion.bloom,
          curve: SukoonMotion.bloomCurve,
          width: 56,
          height: 32,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? scheme.primary : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
            border: Border.all(color: value ? scheme.primary : scheme.outline),
          ),
          child: AnimatedAlign(
            duration: reduceMotion ? Duration.zero : SukoonMotion.bloom,
            curve: SukoonMotion.bloomCurve,
            alignment: value
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: value ? scheme.tertiary : scheme.onSurfaceVariant,
                shape: BoxShape.circle,
              ),
              child: value
                  ? Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: scheme.onTertiary,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: reduceMotion ? Duration.zero : SukoonMotion.quick,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? scheme.primary : scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (selected) ...<Widget>[
                SukoonSeedDot(size: 6, color: scheme.tertiary),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Coach tour (coach marks)
// ---------------------------------------------------------------------------

/// خطوة واحدة في الجولة التعريفية.
/// One step of [SukoonCoachTour]. Point it at a widget with
/// [targetKey], or give an explicit [targetRect] in overlay
/// coordinates; with neither, the spotlight rests at screen center.
class SukoonCoachStep {
  const SukoonCoachStep({
    required this.title,
    required this.body,
    this.targetKey,
    this.targetRect,
    this.icon,
  });

  final String title;
  final String body;
  final GlobalKey? targetKey;
  final Rect? targetRect;
  final IconData? icon;
}

/// جولة تعريفية: تعتيم + ثقب إضاءة حول العنصر المستهدف + بطاقة شرح
/// مع «التالي / تخطي / رجوع» ونقاط تقدّم بذرة ذهبية.
///
/// الاستخدام كمكوّن يغلّف الشاشة، أو كطبقة عائمة عبر
/// [SukoonCoachTour.show].
/// Coach-mark tour: dimmed overlay with a spotlight hole around the
/// target, a tooltip card, next/skip/back, and seed-dot progress.
/// Use as a wrapper widget or as an overlay via [SukoonCoachTour.show].
class SukoonCoachTour extends StatefulWidget {
  const SukoonCoachTour({
    super.key,
    required this.steps,
    required this.child,
    this.active = true,
    this.onFinish,
    this.onSkip,
    this.onStepChanged,
    this.nextLabel = 'التالي',
    this.skipLabel = 'تخطي الجولة',
    this.backLabel = 'رجوع',
    this.finishLabel = 'ابدأ الآن',
  });

  final List<SukoonCoachStep> steps;
  final Widget child;
  final bool active;

  /// يُستدعى عند إنهاء آخر خطوة.
  final VoidCallback? onFinish;

  /// يُستدعى عند التخطي.
  final VoidCallback? onSkip;

  final ValueChanged<int>? onStepChanged;
  final String nextLabel;
  final String skipLabel;
  final String backLabel;
  final String finishLabel;

  /// يعرض الجولة كطبقة فوق الشاشة الحالية ويعيد `true` عند الإنهاء
  /// و`false` عند التخطي.
  /// Shows the tour as an overlay; completes `true` on finish,
  /// `false` on skip.
  static Future<bool> show(
    BuildContext context, {
    required List<SukoonCoachStep> steps,
  }) {
    final Completer<bool> completer = Completer<bool>();
    late final OverlayEntry entry;
    void close(bool finished) {
      entry.remove();
      if (!completer.isCompleted) {
        completer.complete(finished);
      }
    }

    entry = OverlayEntry(
      builder: (BuildContext overlayContext) => SukoonCoachTour(
        steps: steps,
        onFinish: () => close(true),
        onSkip: () => close(false),
        child: const SizedBox.expand(),
      ),
    );
    Overlay.of(context).insert(entry);
    return completer.future;
  }

  @override
  State<SukoonCoachTour> createState() => _SukoonCoachTourState();
}

class _SukoonCoachTourState extends State<SukoonCoachTour> {
  int _index = 0;
  Rect? _resolvedRect;

  SukoonCoachStep get _step => widget.steps[_index];
  bool get _isLast => _index >= widget.steps.length - 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolveTarget());
  }

  @override
  void didUpdateWidget(SukoonCoachTour oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active && widget.active) {
      _index = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) => _resolveTarget());
    }
  }

  void _resolveTarget() {
    if (!mounted || widget.steps.isEmpty) {
      return;
    }
    Rect? rect = _step.targetRect;
    final GlobalKey? key = _step.targetKey;
    if (rect == null && key?.currentContext != null) {
      final RenderObject? render = key!.currentContext!.findRenderObject();
      final RenderObject? overlay = context.findRenderObject();
      if (render is RenderBox && overlay is RenderBox && render.hasSize) {
        final Offset topLeft = render.localToGlobal(
          Offset.zero,
          ancestor: overlay,
        );
        rect = topLeft & render.size;
      }
    }
    setState(() => _resolvedRect = rect);
  }

  void _goTo(int index) {
    setState(() {
      _index = index.clamp(0, widget.steps.length - 1);
      _resolvedRect = null;
    });
    widget.onStepChanged?.call(_index);
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolveTarget());
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active || widget.steps.isEmpty) {
      return widget.child;
    }
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Size screen = MediaQuery.sizeOf(context);

    final Rect hole =
        (_resolvedRect ??
                Rect.fromCenter(
                  center: Offset(screen.width / 2, screen.height * 0.38),
                  width: 180,
                  height: 120,
                ))
            .inflate(10);

    // بطاقة الشرح: أسفل الثقب إن اتسع المكان، وإلا أعلاه.
    const double cardWidth = 340;
    final double cardLeft = (hole.center.dx - cardWidth / 2).clamp(
      16.0,
      math.max(16.0, screen.width - cardWidth - 16),
    );
    final bool cardBelow = hole.bottom + 240 < screen.height;
    final double? cardTop = cardBelow ? hole.bottom + 18 : null;
    final double? cardBottom = cardBelow ? null : screen.height - hole.top + 18;

    return Stack(
      children: <Widget>[
        widget.child,
        Positioned.fill(
          child: Semantics(
            container: true,
            label:
                'جولة تعريفية، خطوة ${_index + 1} من ${widget.steps.length}: ${_step.title}',
            child: GestureDetector(
              // ابتلع اللمسات حتى لا تصل للشاشة أسفل الجولة.
              onTap: () {},
              child: CustomPaint(
                key: const ValueKey<String>('sukoon-coach-spotlight'),
                painter: _SpotlightPainter(
                  hole: hole,
                  dimColor: Colors.black.withValues(alpha: 0.62),
                  ringColor: scheme.tertiary,
                  textDirection: Directionality.of(context),
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
        Positioned(
          left: cardLeft,
          top: cardTop,
          bottom: cardBottom,
          width: math.min(cardWidth, screen.width - 32),
          child: AnimatedSwitcher(
            duration: reduceMotion ? Duration.zero : SukoonMotion.bloom,
            switchInCurve: SukoonMotion.bloomCurve,
            transitionBuilder: (Widget child, Animation<double> animation) =>
                FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(
                      begin: 0.94,
                      end: 1,
                    ).animate(animation),
                    child: child,
                  ),
                ),
            child: _PetalCard(
              key: ValueKey<int>(_index),
              color: scheme.surface,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      if (_step.icon != null) ...<Widget>[
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: SukoonRadius.petalSmall,
                          ),
                          child: Icon(
                            _step.icon,
                            size: 21,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: SukoonSpacing.sm),
                      ],
                      Expanded(
                        child: Text(
                          _step.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      Text(
                        '${_index + 1}/${widget.steps.length}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: SukoonSpacing.xs),
                  Text(
                    _step.body,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: SukoonSpacing.md),
                  Row(
                    children: <Widget>[
                      for (int i = 0; i < widget.steps.length; i++)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          child: AnimatedContainer(
                            duration: reduceMotion
                                ? Duration.zero
                                : SukoonMotion.bloom,
                            curve: SukoonMotion.bloomCurve,
                            width: i == _index ? 22 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _index
                                  ? scheme.tertiary
                                  : scheme.outlineVariant,
                              borderRadius: BorderRadius.circular(
                                SukoonRadius.pill,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: SukoonSpacing.md),
                  Wrap(
                    spacing: SukoonSpacing.xs,
                    runSpacing: SukoonSpacing.xs,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      _GhostButton(
                        label: widget.skipLabel,
                        onTap: widget.onSkip,
                      ),
                      if (_index > 0)
                        _GhostButton(
                          label: widget.backLabel,
                          onTap: () => _goTo(_index - 1),
                        ),
                      _PrimaryButton(
                        label: _isLast ? widget.finishLabel : widget.nextLabel,
                        icon: _isLast
                            ? Icons.celebration_rounded
                            : Icons.arrow_forward_rounded,
                        gold: _isLast,
                        onTap: () {
                          if (_isLast) {
                            widget.onFinish?.call();
                          } else {
                            _goTo(_index + 1);
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  const _SpotlightPainter({
    required this.hole,
    required this.dimColor,
    required this.ringColor,
    required this.textDirection,
  });

  final Rect hole;
  final Color dimColor;
  final Color ringColor;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect holeRRect = SukoonRadius.petal
        .resolve(textDirection)
        .toRRect(hole);
    final Path dim = Path()
      ..addRect(Offset.zero & size)
      ..addRRect(holeRRect)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(dim, Paint()..color = dimColor);
    canvas.drawRRect(
      holeRRect,
      Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    // نقطة بذرة ذهبية على حافة الثقب.
    canvas.drawCircle(
      Offset(holeRRect.right - 14, holeRRect.top + 2),
      5,
      Paint()..color = ringColor,
    );
  }

  @override
  bool shouldRepaint(_SpotlightPainter oldDelegate) =>
      oldDelegate.hole != hole ||
      oldDelegate.dimColor != dimColor ||
      oldDelegate.ringColor != ringColor;
}

// ---------------------------------------------------------------------------
// Feature flags + A/B testing
// ---------------------------------------------------------------------------

/// علم ميزة واحد.
/// One feature flag.
class SukoonFeatureFlag {
  const SukoonFeatureFlag({
    required this.id,
    required this.name,
    this.description,
    this.enabled = false,
    this.variant,
    this.variants = const <String>[],
    this.rolloutPercent = 100,
  });

  final String id;
  final String name;
  final String? description;
  final bool enabled;

  /// المتغير الحالي (مثل «أ» / «ب») إن وُجدت متغيرات.
  final String? variant;
  final List<String> variants;

  /// نسبة الإطلاق التدريجي 0–100.
  final int rolloutPercent;

  SukoonFeatureFlag copyWith({bool? enabled, String? variant}) {
    return SukoonFeatureFlag(
      id: id,
      name: name,
      description: description,
      enabled: enabled ?? this.enabled,
      variant: variant ?? this.variant,
      variants: variants,
      rolloutPercent: rolloutPercent,
    );
  }
}

/// لوحة أعلام الميزات: قائمة بمفاتيح تبديل وشرائح متغيرات وشريط
/// نسبة إطلاق، مع مرشحات (الكل/مفعّلة/معطّلة).
/// Feature-flags panel: toggles, variant chips, rollout bar, and
/// all/enabled/disabled filters. State lives with the caller via
/// [onFlagChanged] / [onVariantChanged]; the panel also reflects
/// taps optimistically when used uncontrolled through [flags] copies.
class SukoonFeatureFlagsPanel extends StatefulWidget {
  const SukoonFeatureFlagsPanel({
    super.key,
    required this.flags,
    this.onFlagChanged,
    this.onVariantChanged,
    this.title = 'أعلام الميزات',
    this.subtitle = 'تحكّم في إطلاق الميزات والمتغيرات دون تحديث التطبيق',
  });

  final List<SukoonFeatureFlag> flags;

  /// يُستدعى عند تبديل علم: (العلم، الحالة الجديدة).
  final void Function(SukoonFeatureFlag flag, bool enabled)? onFlagChanged;

  /// يُستدعى عند تغيير متغير: (العلم، المتغير الجديد).
  final void Function(SukoonFeatureFlag flag, String variant)? onVariantChanged;

  final String title;
  final String? subtitle;

  @override
  State<SukoonFeatureFlagsPanel> createState() =>
      _SukoonFeatureFlagsPanelState();
}

enum _FlagFilter { all, enabled, disabled }

class _SukoonFeatureFlagsPanelState extends State<SukoonFeatureFlagsPanel> {
  _FlagFilter _filter = _FlagFilter.all;
  late List<SukoonFeatureFlag> _flags = List<SukoonFeatureFlag>.of(
    widget.flags,
  );

  @override
  void didUpdateWidget(SukoonFeatureFlagsPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.flags, widget.flags)) {
      _flags = List<SukoonFeatureFlag>.of(widget.flags);
    }
  }

  List<SukoonFeatureFlag> get _visible => switch (_filter) {
    _FlagFilter.all => _flags,
    _FlagFilter.enabled =>
      _flags.where((SukoonFeatureFlag f) => f.enabled).toList(),
    _FlagFilter.disabled =>
      _flags.where((SukoonFeatureFlag f) => !f.enabled).toList(),
  };

  void _toggle(SukoonFeatureFlag flag, bool enabled) {
    setState(() {
      _flags = <SukoonFeatureFlag>[
        for (final SukoonFeatureFlag f in _flags)
          if (f.id == flag.id) f.copyWith(enabled: enabled) else f,
      ];
    });
    widget.onFlagChanged?.call(flag, enabled);
  }

  void _setVariant(SukoonFeatureFlag flag, String variant) {
    setState(() {
      _flags = <SukoonFeatureFlag>[
        for (final SukoonFeatureFlag f in _flags)
          if (f.id == flag.id) f.copyWith(variant: variant) else f,
      ];
    });
    widget.onVariantChanged?.call(flag, variant);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<SukoonFeatureFlag> visible = _visible;

    return _PetalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _SectionTitle(
            title: widget.title,
            subtitle: widget.subtitle,
            icon: Icons.flag_rounded,
          ),
          const SizedBox(height: SukoonSpacing.md),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              _Chip(
                label: 'الكل (${_flags.length})',
                selected: _filter == _FlagFilter.all,
                onTap: () => setState(() => _filter = _FlagFilter.all),
              ),
              _Chip(
                label:
                    'مفعّلة (${_flags.where((SukoonFeatureFlag f) => f.enabled).length})',
                selected: _filter == _FlagFilter.enabled,
                onTap: () => setState(() => _filter = _FlagFilter.enabled),
              ),
              _Chip(
                label:
                    'معطّلة (${_flags.where((SukoonFeatureFlag f) => !f.enabled).length})',
                selected: _filter == _FlagFilter.disabled,
                onTap: () => setState(() => _filter = _FlagFilter.disabled),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.md),
          if (visible.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: SukoonSpacing.lg),
              child: Center(
                child: Text(
                  'لا أعلام في هذا المرشح',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            for (int i = 0; i < visible.length; i++) ...<Widget>[
              if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
              _FlagRow(
                flag: visible[i],
                onToggle: (bool v) => _toggle(visible[i], v),
                onVariant: (String v) => _setVariant(visible[i], v),
              ),
            ],
        ],
      ),
    );
  }
}

class _FlagRow extends StatelessWidget {
  const _FlagRow({
    required this.flag,
    required this.onToggle,
    required this.onVariant,
  });

  final SukoonFeatureFlag flag;
  final ValueChanged<bool> onToggle;
  final ValueChanged<String> onVariant;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SukoonSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            flag.name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(
                              SukoonRadius.pill,
                            ),
                          ),
                          child: Text(
                            flag.id,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (flag.description != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        flag.description!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: SukoonSpacing.sm),
              _GrowthSwitch(
                value: flag.enabled,
                onChanged: onToggle,
                semanticLabel: 'تبديل ${flag.name}',
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.xs),
          Row(
            children: <Widget>[
              Text(
                'الإطلاق ${flag.rolloutPercent}%',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(SukoonRadius.pill),
                  child: LinearProgressIndicator(
                    value: flag.rolloutPercent.clamp(0, 100) / 100,
                    minHeight: 7,
                    backgroundColor: scheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      flag.enabled ? scheme.tertiary : scheme.outline,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (flag.variants.isNotEmpty) ...<Widget>[
            const SizedBox(height: SukoonSpacing.xs),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final String variant in flag.variants)
                  _Chip(
                    label: 'متغير $variant',
                    selected: flag.variant == variant,
                    onTap: () => onVariant(variant),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// متغير واحد في اختبار A/B.
/// One A/B test variant with its headline metrics.
class SukoonABVariant {
  const SukoonABVariant({
    required this.id,
    required this.label,
    required this.users,
    required this.conversionRate,
    this.description,
  });

  final String id;
  final String label;
  final int users;

  /// معدل التحويل 0–1.
  final double conversionRate;
  final String? description;
}

/// مبدّل اختبار A/B: تحكم مجزأ بين المتغيرات + أشرطة مقاييس مصغرة
/// تقارن التحويل، مع شارة «الأفضل» الذهبية لأعلى تحويل.
/// A/B test switcher: segmented variant control plus mini metric
/// bars comparing conversion, with a gold winner badge.
class SukoonABTestSwitcher extends StatelessWidget {
  const SukoonABTestSwitcher({
    super.key,
    required this.variants,
    required this.selectedId,
    required this.onChanged,
    this.title = 'اختبار A/B',
    this.metricLabel = 'معدل التحويل',
  });

  final List<SukoonABVariant> variants;
  final String selectedId;
  final ValueChanged<SukoonABVariant> onChanged;
  final String title;
  final String metricLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final double maxRate = variants.fold<double>(
      0,
      (double m, SukoonABVariant v) => math.max(m, v.conversionRate),
    );
    final SukoonABVariant? winner = variants.isEmpty
        ? null
        : variants.reduce(
            (SukoonABVariant a, SukoonABVariant b) =>
                a.conversionRate >= b.conversionRate ? a : b,
          );

    return _PetalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _SectionTitle(title: title, icon: Icons.science_rounded),
          const SizedBox(height: SukoonSpacing.md),
          // تحكم مجزأ بهوية سكون.
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(SukoonRadius.pill),
            ),
            child: Row(
              children: <Widget>[
                for (final SukoonABVariant variant in variants)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: variant.id == selectedId,
                      label: 'المتغير ${variant.label}',
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onChanged(variant);
                        },
                        child: AnimatedContainer(
                          duration: reduceMotion
                              ? Duration.zero
                              : SukoonMotion.bloom,
                          curve: SukoonMotion.bloomCurve,
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            color: variant.id == selectedId
                                ? scheme.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(
                              SukoonRadius.pill,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              if (variant.id == selectedId) ...<Widget>[
                                SukoonSeedDot(size: 6, color: scheme.tertiary),
                                const SizedBox(width: 6),
                              ],
                              Flexible(
                                child: Text(
                                  variant.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: variant.id == selectedId
                                        ? scheme.onPrimary
                                        : scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          for (final SukoonABVariant variant in variants) ...<Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    '${variant.label} · ${variant.users} مستخدم',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (winner != null &&
                    variant.id == winner.id &&
                    variants.length > 1)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(SukoonRadius.pill),
                    ),
                    child: Text(
                      'الأفضل حتى الآن',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onTertiaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                const SizedBox(width: 8),
                Text(
                  '${(variant.conversionRate * 100).toStringAsFixed(1)}%',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(SukoonRadius.pill),
              child: LinearProgressIndicator(
                value: maxRate <= 0
                    ? 0
                    : (variant.conversionRate / maxRate).clamp(0.0, 1.0),
                minHeight: 10,
                backgroundColor: scheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(
                  variant.id == selectedId ? scheme.primary : scheme.secondary,
                ),
              ),
            ),
            if (variant.description != null) ...<Widget>[
              const SizedBox(height: 3),
              Text(
                variant.description!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: SukoonSpacing.sm),
          ],
          Text(
            metricLabel,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Analytics dashboard
// ---------------------------------------------------------------------------

/// مؤشر أداء رئيسي واحد مع خط شرارة (sparkline).
/// One KPI with a delta and a sparkline series.
class SukoonKpi {
  const SukoonKpi({
    required this.label,
    required this.value,
    this.deltaPercent = 0,
    this.sparkline = const <double>[],
    this.icon,
  });

  final String label;

  /// القيمة المعروضة جاهزة التنسيق، مثل «١٢٫٤ ألف» أو «$48.2k».
  final String value;

  /// التغيّر بالنسبة المئوية عن الفترة السابقة (سالب = تراجع).
  final double deltaPercent;

  /// سلسلة قيم لخط الشرارة.
  final List<double> sparkline;
  final IconData? icon;
}

/// مرحلة واحدة في قمع التحويل.
/// One funnel stage.
class SukoonGrowthFunnelStage {
  const SukoonGrowthFunnelStage({required this.label, required this.users});

  final String label;
  final int users;
}

/// صف فوج (cohort) واحد: قيم احتفاظ 0–1 لكل فترة.
/// One cohort row: retention values (0–1) per period.
class SukoonCohortRow {
  const SukoonCohortRow({required this.label, required this.values});

  final String label;
  final List<double> values;
}

/// لوحة تحليلات سكون: بطاقات KPI مع خطوط شرارة، قمع تحويل، منحنى
/// احتفاظ، وخريطة حرارية للأفواج — كلها مرسومة بـ CustomPainter
/// بهوية سكون وتستجيب لعرض الحاوية (هاتف/تابلت/ويب).
/// Sukoon analytics dashboard: KPI cards with sparklines, a
/// conversion funnel, a retention curve, and a cohort heatmap —
/// all CustomPainter-drawn and container-responsive.
class SukoonAnalyticsDashboard extends StatelessWidget {
  const SukoonAnalyticsDashboard({
    super.key,
    required this.kpis,
    required this.funnel,
    required this.retention,
    required this.cohorts,
    this.title = 'تحليلات النمو',
    this.subtitle = 'آخر ٣٠ يومًا مقارنة بالفترة السابقة',
    this.retentionLabels = const <String>[],
    this.cohortPeriodLabels = const <String>[],
  });

  final List<SukoonKpi> kpis;
  final List<SukoonGrowthFunnelStage> funnel;

  /// منحنى الاحتفاظ: قيم 0–1 عبر الفترات.
  final List<double> retention;
  final List<SukoonCohortRow> cohorts;
  final String title;
  final String? subtitle;
  final List<String> retentionLabels;
  final List<String> cohortPeriodLabels;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'لوحة تحليلات: $title',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _SectionTitle(
            title: title,
            subtitle: subtitle,
            icon: Icons.trending_up_rounded,
          ),
          const SizedBox(height: SukoonSpacing.md),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final int columns = constraints.maxWidth >= 900
                  ? 4
                  : constraints.maxWidth >= 560
                  ? 3
                  : 2;
              final double gap = SukoonSpacing.sm;
              final double cardWidth =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: <Widget>[
                  for (final SukoonKpi kpi in kpis)
                    SizedBox(
                      width: cardWidth,
                      child: _KpiCard(kpi: kpi),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: SukoonSpacing.md),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final Widget funnelCard = _FunnelCard(stages: funnel);
              final Widget retentionCard = _RetentionCard(
                values: retention,
                labels: retentionLabels,
              );
              if (constraints.maxWidth >= 820) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: funnelCard),
                    const SizedBox(width: SukoonSpacing.md),
                    Expanded(child: retentionCard),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  funnelCard,
                  const SizedBox(height: SukoonSpacing.md),
                  retentionCard,
                ],
              );
            },
          ),
          const SizedBox(height: SukoonSpacing.md),
          _CohortHeatmap(rows: cohorts, periodLabels: cohortPeriodLabels),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({required this.kpi});

  final SukoonKpi kpi;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool positive = kpi.deltaPercent >= 0;
    final Color deltaColor = positive ? scheme.primary : scheme.error;

    return Semantics(
      container: true,
      label:
          '${kpi.label}: ${kpi.value}، تغيّر ${kpi.deltaPercent.toStringAsFixed(1)}%',
      child: _PetalCard(
        padding: const EdgeInsets.all(SukoonSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                if (kpi.icon != null) ...<Widget>[
                  Icon(kpi.icon, size: 17, color: scheme.primary),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    kpi.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SukoonSeedDot(size: 6, color: scheme.tertiary),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              kpi.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: <Widget>[
                Icon(
                  positive
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  size: 14,
                  color: deltaColor,
                ),
                const SizedBox(width: 2),
                Text(
                  '${kpi.deltaPercent.abs().toStringAsFixed(1)}%',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: deltaColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            if (kpi.sparkline.length > 1) ...<Widget>[
              const SizedBox(height: SukoonSpacing.xs),
              SizedBox(
                height: 36,
                child: CustomPaint(
                  painter: _SparklinePainter(
                    values: kpi.sparkline,
                    lineColor: scheme.primary,
                    fillColor: scheme.primary.withValues(alpha: 0.14),
                    dotColor: scheme.tertiary,
                    rtl: Directionality.of(context) == TextDirection.rtl,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({
    required this.values,
    required this.lineColor,
    required this.fillColor,
    required this.dotColor,
    required this.rtl,
  });

  final List<double> values;
  final Color lineColor;
  final Color fillColor;
  final Color dotColor;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) {
      return;
    }
    final double minV = values.reduce(math.min);
    final double maxV = values.reduce(math.max);
    final double span = math.max(0.0001, maxV - minV);
    Offset pointAt(int i) {
      final double t = i / (values.length - 1);
      final double x = rtl ? size.width * (1 - t) : size.width * t;
      final double y =
          size.height - 4 - ((values[i] - minV) / span) * (size.height - 8);
      return Offset(x, y);
    }

    final Path line = Path()..moveTo(pointAt(0).dx, pointAt(0).dy);
    for (int i = 1; i < values.length; i++) {
      final Offset p = pointAt(i);
      final Offset prev = pointAt(i - 1);
      final Offset mid = Offset((prev.dx + p.dx) / 2, (prev.dy + p.dy) / 2);
      line.quadraticBezierTo(prev.dx, prev.dy, mid.dx, mid.dy);
      if (i == values.length - 1) {
        line.lineTo(p.dx, p.dy);
      }
    }
    final Path fill = Path.from(line)
      ..lineTo(pointAt(values.length - 1).dx, size.height)
      ..lineTo(pointAt(0).dx, size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = fillColor);
    canvas.drawPath(
      line,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
    // بذرة ذهبية عند آخر نقطة.
    canvas.drawCircle(
      pointAt(values.length - 1),
      3.5,
      Paint()..color = dotColor,
    );
  }

  @override
  bool shouldRepaint(_SparklinePainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.rtl != rtl;
}

class _FunnelCard extends StatelessWidget {
  const _FunnelCard({required this.stages});

  final List<SukoonGrowthFunnelStage> stages;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int top = stages.isEmpty ? 1 : math.max(1, stages.first.users);

    return _PetalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const _SectionTitle(
            title: 'قمع التحويل',
            subtitle: 'من أول زيارة حتى الشراء',
            icon: Icons.filter_alt_rounded,
          ),
          const SizedBox(height: SukoonSpacing.md),
          for (int i = 0; i < stages.length; i++) ...<Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    stages[i].label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${stages[i].users}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: i == 0
                        ? scheme.tertiaryContainer
                        : scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(SukoonRadius.pill),
                  ),
                  child: Text(
                    '${(stages[i].users / top * 100).toStringAsFixed(0)}%',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: i == 0
                          ? scheme.onTertiaryContainer
                          : scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            SizedBox(
              height: 26,
              child: CustomPaint(
                painter: _FunnelBarPainter(
                  fraction: stages[i].users / top,
                  color: Color.lerp(
                    scheme.primary,
                    scheme.tertiary,
                    stages.length <= 1 ? 0 : i / (stages.length - 1),
                  )!,
                  trackColor: scheme.surfaceContainerHighest,
                  rtl: Directionality.of(context) == TextDirection.rtl,
                ),
                child: const SizedBox.expand(),
              ),
            ),
            if (i < stages.length - 1) ...<Widget>[
              const SizedBox(height: 4),
              Row(
                children: <Widget>[
                  Icon(
                    Icons.arrow_downward_rounded,
                    size: 13,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'تحويل ${(stages[i].users == 0 ? 0 : stages[i + 1].users / stages[i].users * 100).toStringAsFixed(0)}% للمرحلة التالية',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: SukoonSpacing.xs),
            ],
          ],
        ],
      ),
    );
  }
}

class _FunnelBarPainter extends CustomPainter {
  const _FunnelBarPainter({
    required this.fraction,
    required this.color,
    required this.trackColor,
    required this.rtl,
  });

  final double fraction;
  final Color color;
  final Color trackColor;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect track = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(9),
    );
    canvas.drawRRect(track, Paint()..color = trackColor);
    final double w = size.width * fraction.clamp(0.0, 1.0);
    if (w <= 0) {
      return;
    }
    // شريط بتلة: زاوية صغيرة عند طرف البداية.
    final Rect barRect = rtl
        ? Rect.fromLTWH(size.width - w, 0, w, size.height)
        : Rect.fromLTWH(0, 0, w, size.height);
    final BorderRadius radius = BorderRadiusDirectional.only(
      topStart: const Radius.circular(9),
      bottomStart: const Radius.circular(4),
      topEnd: const Radius.circular(9),
      bottomEnd: const Radius.circular(9),
    ).resolve(rtl ? TextDirection.rtl : TextDirection.ltr);
    canvas.drawRRect(radius.toRRect(barRect), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_FunnelBarPainter oldDelegate) =>
      oldDelegate.fraction != fraction || oldDelegate.color != color;
}

class _RetentionCard extends StatelessWidget {
  const _RetentionCard({required this.values, required this.labels});

  final List<double> values;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return _PetalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const _SectionTitle(
            title: 'منحنى الاحتفاظ',
            subtitle: 'نسبة عودة المستخدمين عبر الأسابيع',
            icon: Icons.groups_rounded,
          ),
          const SizedBox(height: SukoonSpacing.md),
          SizedBox(
            height: 170,
            child: CustomPaint(
              key: const ValueKey<String>('sukoon-retention-curve'),
              painter: _RetentionPainter(
                values: values,
                lineColor: scheme.primary,
                fillColor: scheme.primary.withValues(alpha: 0.13),
                gridColor: scheme.outlineVariant,
                dotColor: scheme.tertiary,
                rtl: Directionality.of(context) == TextDirection.rtl,
              ),
              child: const SizedBox.expand(),
            ),
          ),
          if (labels.isNotEmpty) ...<Widget>[
            const SizedBox(height: SukoonSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                for (final String label in labels)
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ],
          if (values.isNotEmpty) ...<Widget>[
            const SizedBox(height: SukoonSpacing.xs),
            Text(
              'احتفاظ الأسبوع الأخير ${(values.last * 100).toStringAsFixed(0)}%',
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RetentionPainter extends CustomPainter {
  const _RetentionPainter({
    required this.values,
    required this.lineColor,
    required this.fillColor,
    required this.gridColor,
    required this.dotColor,
    required this.rtl,
  });

  final List<double> values;
  final Color lineColor;
  final Color fillColor;
  final Color gridColor;
  final Color dotColor;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    // شبكة أفقية عند 25/50/75/100%.
    final Paint grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (int i = 0; i <= 4; i++) {
      final double y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    if (values.length < 2) {
      return;
    }
    Offset pointAt(int i) {
      final double t = i / (values.length - 1);
      final double x = rtl ? size.width * (1 - t) : size.width * t;
      final double y =
          size.height - values[i].clamp(0.0, 1.0) * (size.height - 10) - 5;
      return Offset(x, y);
    }

    final Path line = Path()..moveTo(pointAt(0).dx, pointAt(0).dy);
    for (int i = 1; i < values.length; i++) {
      final Offset p = pointAt(i);
      final Offset prev = pointAt(i - 1);
      final double midX = (prev.dx + p.dx) / 2;
      line.cubicTo(midX, prev.dy, midX, p.dy, p.dx, p.dy);
    }
    final Path fill = Path.from(line)
      ..lineTo(pointAt(values.length - 1).dx, size.height)
      ..lineTo(pointAt(0).dx, size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = fillColor);
    canvas.drawPath(
      line,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    for (int i = 0; i < values.length; i++) {
      canvas.drawCircle(pointAt(i), 4, Paint()..color = dotColor);
      canvas.drawCircle(pointAt(i), 1.8, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_RetentionPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.rtl != rtl;
}

class _CohortHeatmap extends StatelessWidget {
  const _CohortHeatmap({required this.rows, required this.periodLabels});

  final List<SukoonCohortRow> rows;
  final List<String> periodLabels;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int columns = rows.fold<int>(
      0,
      (int m, SukoonCohortRow r) => math.max(m, r.values.length),
    );

    return _PetalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const _SectionTitle(
            title: 'خريطة الأفواج الحرارية',
            subtitle: 'احتفاظ كل فوج تسجيل عبر الأسابيع',
            icon: Icons.grid_view_rounded,
          ),
          const SizedBox(height: SukoonSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (periodLabels.isNotEmpty)
                  Row(
                    children: <Widget>[
                      const SizedBox(width: 92),
                      for (int c = 0; c < columns; c++)
                        SizedBox(
                          width: 58,
                          child: Text(
                            c < periodLabels.length ? periodLabels[c] : '',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: 6),
                for (final SukoonCohortRow row in rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Row(
                      children: <Widget>[
                        SizedBox(
                          width: 92,
                          child: Text(
                            row.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        for (int c = 0; c < columns; c++)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 5),
                            child: _CohortCell(
                              value: c < row.values.length
                                  ? row.values[c]
                                  : null,
                            ),
                          ),
                      ],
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

class _CohortCell extends StatelessWidget {
  const _CohortCell({required this.value});

  final double? value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    if (value == null) {
      return Container(
        width: 53,
        height: 38,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text('—', style: TextStyle(color: scheme.onSurfaceVariant)),
        ),
      );
    }
    final double v = value!.clamp(0.0, 1.0);
    final Color bg = Color.lerp(
      scheme.surfaceContainerHighest,
      scheme.primary,
      0.15 + v * 0.85,
    )!;
    final Color fg = v > 0.45 ? scheme.onPrimary : scheme.onSurface;
    return Semantics(
      label: 'احتفاظ ${(v * 100).toStringAsFixed(0)}%',
      child: Container(
        width: 53,
        height: 38,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: v > 0.8
              ? Border.all(color: scheme.tertiary, width: 1.6)
              : null,
        ),
        child: Center(
          child: Text(
            '${(v * 100).toStringAsFixed(0)}%',
            style: theme.textTheme.labelMedium?.copyWith(
              color: fg,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Crash report card
// ---------------------------------------------------------------------------

/// بيانات تقرير عطل واحد.
/// One crash report.
class SukoonCrashReport {
  const SukoonCrashReport({
    required this.title,
    required this.message,
    required this.stackTrace,
    this.appVersion,
    this.device,
    this.timeLabel,
    this.fatal = false,
  });

  final String title;
  final String message;
  final String stackTrace;
  final String? appVersion;
  final String? device;
  final String? timeLabel;

  /// عطل قاتل (انهيار كامل) أم خطأ مُلتقط؟
  final bool fatal;
}

/// بطاقة تقرير عطل: ملخص الخطأ، مقتطف من تتبع المكدس قابل للتوسيع
/// والنسخ، وزر إرسال.
/// Crash report card: error summary, expandable/copyable stack
/// excerpt, and a send action.
class SukoonCrashReportCard extends StatefulWidget {
  const SukoonCrashReportCard({
    super.key,
    required this.report,
    this.onSend,
    this.onDismiss,
    this.sendLabel = 'إرسال التقرير',
    this.dismissLabel = 'تجاهل',
    this.previewLines = 4,
  });

  final SukoonCrashReport report;
  final ValueChanged<SukoonCrashReport>? onSend;
  final VoidCallback? onDismiss;
  final String sendLabel;
  final String dismissLabel;

  /// عدد أسطر المكدس المعروضة قبل التوسيع.
  final int previewLines;

  @override
  State<SukoonCrashReportCard> createState() => _SukoonCrashReportCardState();
}

class _SukoonCrashReportCardState extends State<SukoonCrashReportCard> {
  bool _expanded = false;
  bool _sent = false;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonCrashReport report = widget.report;
    final List<String> lines = report.stackTrace.trim().split('\n');
    final List<String> shown = _expanded
        ? lines
        : lines.take(widget.previewLines).toList();
    final bool hasMore = lines.length > widget.previewLines;

    return Semantics(
      container: true,
      label: 'تقرير عطل: ${report.title}',
      child: _PetalCard(
        color: scheme.errorContainer.withValues(alpha: 0.35),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: SukoonRadius.petalSmall,
                  ),
                  child: Icon(
                    Icons.bug_report_rounded,
                    size: 22,
                    color: scheme.onErrorContainer,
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
                              report.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                          if (report.fatal) ...<Widget>[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.error,
                                borderRadius: BorderRadius.circular(
                                  SukoonRadius.pill,
                                ),
                              ),
                              child: Text(
                                'انهيار',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onError,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        report.message,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 12,
                        children: <Widget>[
                          if (report.appVersion != null)
                            _MetaChip(
                              icon: Icons.info_outline_rounded,
                              label: 'الإصدار ${report.appVersion}',
                            ),
                          if (report.device != null)
                            _MetaChip(
                              icon: Icons.phone_iphone_rounded,
                              label: report.device!,
                            ),
                          if (report.timeLabel != null)
                            _MetaChip(
                              icon: Icons.schedule_rounded,
                              label: report.timeLabel!,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: SukoonSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(SukoonSpacing.sm),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
                borderRadius: SukoonRadius.petalSmall,
              ),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  shown.join('\n'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ),
            ),
            const SizedBox(height: SukoonSpacing.sm),
            Row(
              children: <Widget>[
                if (hasMore)
                  _GhostButton(
                    label: _expanded ? 'طيّ التتبع' : 'عرض التتبع كاملًا',
                    icon: _expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    onTap: () => setState(() => _expanded = !_expanded),
                  ),
                const SizedBox(width: SukoonSpacing.xs),
                _GhostButton(
                  label: 'نسخ',
                  icon: Icons.content_copy_rounded,
                  onTap: () {
                    Clipboard.setData(
                      ClipboardData(
                        text:
                            '${report.title}\n${report.message}\n${report.stackTrace}',
                      ),
                    );
                    HapticFeedback.selectionClick();
                  },
                ),
              ],
            ),
            const SizedBox(height: SukoonSpacing.md),
            Row(
              children: <Widget>[
                if (widget.onDismiss != null) ...<Widget>[
                  _GhostButton(
                    label: widget.dismissLabel,
                    onTap: widget.onDismiss,
                  ),
                  const SizedBox(width: SukoonSpacing.sm),
                ],
                Expanded(
                  child: _PrimaryButton(
                    label: _sent ? 'تم الإرسال، شكرًا لك' : widget.sendLabel,
                    icon: _sent ? Icons.check_rounded : Icons.send_rounded,
                    gold: _sent,
                    onTap: _sent
                        ? null
                        : () {
                            setState(() => _sent = true);
                            widget.onSend?.call(report);
                          },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 14, color: scheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Feedback sheet with screenshot annotation
// ---------------------------------------------------------------------------

/// نتيجة ورقة الملاحظات.
/// Result submitted from [SukoonFeedbackSheet].
class SukoonFeedbackResult {
  const SukoonFeedbackResult({
    required this.rating,
    required this.category,
    required this.message,
    required this.annotationStrokes,
  });

  /// تقييم الوجوه 1–5.
  final int rating;
  final String category;
  final String message;

  /// ضربات الرسم على اللقطة (نقاط بترتيب الرسم، لكل ضربة قائمة).
  final List<List<Offset>> annotationStrokes;
}

/// ورقة ملاحظات: وجوه تقييم، شرائح تصنيف، نص حر، ولوحة لقطة شاشة
/// يرسم عليها المستخدم دوائر ذهبية لتحديد موضع المشكلة (مع تراجع
/// ومسح). تُستخدم داخل BottomSheet أو كصفحة.
/// Feedback sheet: rating faces, category chips, free text, and a
/// screenshot canvas the user annotates with gold strokes (undo /
/// clear included). Host it in a bottom sheet or a page.
class SukoonFeedbackSheet extends StatefulWidget {
  const SukoonFeedbackSheet({
    super.key,
    this.onSubmit,
    this.onClose,
    this.title = 'شاركنا ملاحظاتك',
    this.subtitle = 'رأيك يصنع النسخة القادمة من سكون',
    this.categories = const <String>[
      'مشكلة',
      'اقتراح',
      'تصميم',
      'أداء',
      'أخرى',
    ],
    this.submitLabel = 'إرسال الملاحظات',
    this.showAnnotation = true,
  });

  final ValueChanged<SukoonFeedbackResult>? onSubmit;
  final VoidCallback? onClose;
  final String title;
  final String? subtitle;
  final List<String> categories;
  final String submitLabel;

  /// إظهار لوحة الرسم على اللقطة.
  final bool showAnnotation;

  @override
  State<SukoonFeedbackSheet> createState() => _SukoonFeedbackSheetState();
}

class _SukoonFeedbackSheetState extends State<SukoonFeedbackSheet> {
  int _rating = 0;
  String? _category;
  final TextEditingController _controller = TextEditingController();
  final List<List<Offset>> _strokes = <List<Offset>>[];
  bool _submitted = false;

  static const List<(IconData, String)> _faces = <(IconData, String)>[
    (Icons.sentiment_very_dissatisfied_rounded, 'سيئ جدًا'),
    (Icons.sentiment_dissatisfied_rounded, 'غير راضٍ'),
    (Icons.sentiment_neutral_rounded, 'عادي'),
    (Icons.sentiment_satisfied_rounded, 'راضٍ'),
    (Icons.sentiment_very_satisfied_rounded, 'ممتاز'),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _submitted = true);
    widget.onSubmit?.call(
      SukoonFeedbackResult(
        rating: _rating,
        category: _category ?? widget.categories.first,
        message: _controller.text.trim(),
        annotationStrokes: List<List<Offset>>.unmodifiable(_strokes),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    if (_submitted) {
      return _PetalCard(
        color: scheme.surface,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.celebration_rounded,
                size: 32,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: SukoonSpacing.md),
            Text(
              'وصلت ملاحظاتك، شكرًا لك',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'سنقرأها بعناية في دورة التطوير القادمة.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (widget.onClose != null) ...<Widget>[
              const SizedBox(height: SukoonSpacing.lg),
              _PrimaryButton(label: 'إغلاق', onTap: widget.onClose),
            ],
          ],
        ),
      );
    }

    return _PetalCard(
      color: scheme.surface,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: _SectionTitle(
                    title: widget.title,
                    subtitle: widget.subtitle,
                    icon: Icons.feedback_rounded,
                  ),
                ),
                if (widget.onClose != null)
                  Semantics(
                    button: true,
                    label: 'إغلاق',
                    child: GestureDetector(
                      onTap: widget.onClose,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHigh,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 19,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: SukoonSpacing.lg),
            Text(
              'كيف كانت تجربتك؟',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: SukoonSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                for (int i = 0; i < _faces.length; i++)
                  Semantics(
                    button: true,
                    selected: _rating == i + 1,
                    label: 'تقييم ${i + 1} من 5: ${_faces[i].$2}',
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _rating = i + 1);
                      },
                      child: AnimatedScale(
                        scale: _rating == i + 1 && !reduceMotion ? 1.18 : 1,
                        duration: reduceMotion
                            ? Duration.zero
                            : SukoonMotion.bloom,
                        curve: SukoonMotion.bloomCurve,
                        child: AnimatedContainer(
                          duration: reduceMotion
                              ? Duration.zero
                              : SukoonMotion.quick,
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: _rating == i + 1
                                ? scheme.tertiaryContainer
                                : scheme.surfaceContainerHigh,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _rating == i + 1
                                  ? scheme.tertiary
                                  : scheme.outlineVariant,
                              width: _rating == i + 1 ? 2 : 1,
                            ),
                          ),
                          child: Icon(
                            _faces[i].$1,
                            size: 29,
                            color: _rating == i + 1
                                ? scheme.onTertiaryContainer
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (_rating > 0) ...<Widget>[
              const SizedBox(height: 6),
              Center(
                child: Text(
                  _faces[_rating - 1].$2,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
            const SizedBox(height: SukoonSpacing.lg),
            Text(
              'نوع الملاحظة',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: SukoonSpacing.sm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final String category in widget.categories)
                  _Chip(
                    label: category,
                    selected:
                        (_category ?? widget.categories.first) == category,
                    onTap: () => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: SukoonSpacing.lg),
            TextField(
              controller: _controller,
              minLines: 3,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'اكتب ملاحظاتك هنا… ما الذي أعجبك؟ وما الذي نطوّره؟',
                filled: true,
                fillColor: scheme.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: SukoonRadius.petalSmallFixed,
                  borderSide: BorderSide(color: scheme.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: SukoonRadius.petalSmallFixed,
                  borderSide: BorderSide(color: scheme.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: SukoonRadius.petalSmallFixed,
                  borderSide: BorderSide(color: scheme.primary, width: 1.8),
                ),
              ),
            ),
            if (widget.showAnnotation) ...<Widget>[
              const SizedBox(height: SukoonSpacing.lg),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'حدّد موضع المشكلة على اللقطة',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  _GhostButton(
                    label: 'تراجع',
                    icon: Icons.undo_rounded,
                    onTap: _strokes.isEmpty
                        ? null
                        : () => setState(() => _strokes.removeLast()),
                  ),
                  const SizedBox(width: 6),
                  _GhostButton(
                    label: 'مسح',
                    icon: Icons.delete_outline_rounded,
                    onTap: _strokes.isEmpty
                        ? null
                        : () => setState(_strokes.clear),
                  ),
                ],
              ),
              const SizedBox(height: SukoonSpacing.sm),
              _AnnotationCanvas(
                strokes: _strokes,
                onStrokeStart: (Offset point) =>
                    setState(() => _strokes.add(<Offset>[point])),
                onStrokeUpdate: (Offset point) => setState(() {
                  if (_strokes.isNotEmpty) {
                    _strokes.last.add(point);
                  }
                }),
              ),
              const SizedBox(height: 6),
              Text(
                _strokes.isEmpty
                    ? 'ارسم دائرة ذهبية حول العنصر المقصود'
                    : 'تم تحديد ${_strokes.length} موضع',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: SukoonSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: _PrimaryButton(
                label: widget.submitLabel,
                icon: Icons.send_rounded,
                onTap: _rating == 0 ? null : _submit,
              ),
            ),
            if (_rating == 0) ...<Widget>[
              const SizedBox(height: 6),
              Center(
                child: Text(
                  'اختر وجهًا لتفعيل الإرسال',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AnnotationCanvas extends StatelessWidget {
  const _AnnotationCanvas({
    required this.strokes,
    required this.onStrokeStart,
    required this.onStrokeUpdate,
  });

  final List<List<Offset>> strokes;
  final ValueChanged<Offset> onStrokeStart;
  final ValueChanged<Offset> onStrokeUpdate;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'لوحة تحديد على لقطة الشاشة، ارسم لتحديد موضع المشكلة',
      child: ClipRRect(
        borderRadius: SukoonRadius.petalSmall.resolve(
          Directionality.of(context),
        ),
        child: GestureDetector(
          key: const ValueKey<String>('sukoon-annotation-canvas'),
          onPanStart: (DragStartDetails d) => onStrokeStart(d.localPosition),
          onPanUpdate: (DragUpdateDetails d) => onStrokeUpdate(d.localPosition),
          child: SizedBox(
            height: 210,
            width: double.infinity,
            child: CustomPaint(
              painter: _AnnotationPainter(
                strokes: strokes,
                scheme: scheme,
                rtl: Directionality.of(context) == TextDirection.rtl,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnnotationPainter extends CustomPainter {
  const _AnnotationPainter({
    required this.strokes,
    required this.scheme,
    required this.rtl,
  });

  final List<List<Offset>> strokes;
  final ColorScheme scheme;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    // لقطة إجرائية: هيكل شاشة تطبيق بهوية سكون.
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = scheme.surfaceContainerLow,
    );
    final Paint barPaint = Paint()..color = scheme.surfaceContainerHighest;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(18, 16, size.width * 0.42, 18),
        const Radius.circular(9),
      ),
      barPaint,
    );
    canvas.drawCircle(
      Offset(rtl ? 34 : size.width - 34, 25),
      13,
      Paint()..color = scheme.primaryContainer,
    );
    for (int row = 0; row < 3; row++) {
      final double y = 56 + row * 50.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(18, y, size.width - 36, 40),
          const Radius.circular(14),
        ),
        Paint()..color = scheme.surface,
      );
      canvas.drawCircle(
        Offset(rtl ? size.width - 42 : 42, y + 20),
        12,
        Paint()
          ..color = row == 0
              ? scheme.tertiaryContainer
              : scheme.primaryContainer,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            rtl ? size.width * 0.38 : 66,
            y + 10,
            size.width * 0.34,
            9,
          ),
          const Radius.circular(5),
        ),
        barPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            rtl ? size.width * 0.52 : 66,
            y + 24,
            size.width * 0.2,
            8,
          ),
          const Radius.circular(4),
        ),
        barPaint,
      );
    }
    // ضربات المستخدم الذهبية.
    final Paint strokePaint = Paint()
      ..color = scheme.tertiary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final List<Offset> stroke in strokes) {
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, 14, strokePaint);
        continue;
      }
      final Path path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final Offset point in stroke.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, strokePaint);
    }
  }

  @override
  bool shouldRepaint(_AnnotationPainter oldDelegate) =>
      oldDelegate.strokes != strokes || oldDelegate.scheme != scheme;
}

// ---------------------------------------------------------------------------
// What's new
// ---------------------------------------------------------------------------

/// إدخال واحد في «ما الجديد».
/// One what's-new / changelog entry.
class SukoonChangelogEntry {
  const SukoonChangelogEntry({
    required this.title,
    required this.body,
    this.icon,
    this.tag,
  });

  final String title;
  final String body;
  final IconData? icon;

  /// وسم مثل «جديد» / «تحسين» / «إصلاح».
  final String? tag;
}

/// ورقة «ما الجديد»: خط زمني بنقاط بذرة ذهبية لإدخالات الإصدار.
/// What's-new sheet: a seed-dot timeline of release entries.
class SukoonWhatsNewSheet extends StatelessWidget {
  const SukoonWhatsNewSheet({
    super.key,
    required this.version,
    required this.entries,
    this.onDone,
    this.title = 'ما الجديد',
    this.doneLabel = 'رائع، لنبدأ',
  });

  /// رقم الإصدار مثل «11.0.0».
  final String version;
  final List<SukoonChangelogEntry> entries;
  final VoidCallback? onDone;
  final String title;
  final String doneLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return _PetalCard(
      color: scheme.surface,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: scheme.tertiaryContainer,
                    borderRadius: SukoonRadius.petalSmall,
                  ),
                  child: Icon(
                    Icons.celebration_rounded,
                    size: 27,
                    color: scheme.onTertiaryContainer,
                  ),
                ),
                const SizedBox(width: SukoonSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.onSurface,
                        ),
                      ),
                      Text(
                        'الإصدار $version',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                SukoonSeedDot(size: 9, color: scheme.tertiary),
              ],
            ),
            const SizedBox(height: SukoonSpacing.lg),
            for (int i = 0; i < entries.length; i++)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Column(
                      children: <Widget>[
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            entries[i].icon ?? Icons.auto_awesome_rounded,
                            size: 20,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        if (i < entries.length - 1)
                          Expanded(
                            child: Container(
                              width: 2,
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              color: scheme.outlineVariant,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: SukoonSpacing.sm),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          bottom: i < entries.length - 1
                              ? SukoonSpacing.lg
                              : SukoonSpacing.sm,
                          top: 2,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Flexible(
                                  child: Text(
                                    entries[i].title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                ),
                                if (entries[i].tag != null) ...<Widget>[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: scheme.tertiaryContainer,
                                      borderRadius: BorderRadius.circular(
                                        SukoonRadius.pill,
                                      ),
                                    ),
                                    child: Text(
                                      entries[i].tag!,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: scheme.onTertiaryContainer,
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              entries[i].body,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                height: 1.55,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: SukoonSpacing.md),
            SizedBox(
              width: double.infinity,
              child: _PrimaryButton(
                label: doneLabel,
                icon: Icons.arrow_forward_rounded,
                gold: true,
                onTap: onDone ?? () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Rating prompt with branching
// ---------------------------------------------------------------------------

/// مطالبة بالتقييم مع تفرّع: نجوم عالية تقود لزر تقييم المتجر،
/// ونجوم منخفضة تقود لملاحظات خاصة مع أسباب سريعة اختيارية.
/// Rating prompt with branching: high stars lead to a store-rating
/// CTA; low stars lead to private feedback with quick-reason chips.
class SukoonRatingPrompt extends StatefulWidget {
  const SukoonRatingPrompt({
    super.key,
    this.onRatingChanged,
    this.onRateInStore,
    this.onFeedback,
    this.onLater,
    this.title = 'هل يعجبك سكون؟',
    this.subtitle = 'تقييمك يساعدنا نصل لمستخدمين أكثر',
    this.storeThreshold = 4,
    this.quickReasons = const <String>[
      'بطيء أحيانًا',
      'أحتاج ميزة',
      'صعب الاستخدام',
      'أخطاء متكررة',
    ],
  });

  final ValueChanged<int>? onRatingChanged;

  /// يُستدعى عند اختيار التقييم في المتجر (نجوم عالية).
  final ValueChanged<int>? onRateInStore;

  /// يُستدعى عند إرسال ملاحظات خاصة: (النجوم، السبب المختار أو null).
  final void Function(int rating, String? reason)? onFeedback;

  final VoidCallback? onLater;
  final String title;
  final String? subtitle;

  /// أقل عدد نجوم يقود للمتجر.
  final int storeThreshold;
  final List<String> quickReasons;

  @override
  State<SukoonRatingPrompt> createState() => _SukoonRatingPromptState();
}

class _SukoonRatingPromptState extends State<SukoonRatingPrompt> {
  int _rating = 0;
  String? _reason;
  bool _done = false;

  bool get _high => _rating >= widget.storeThreshold;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    if (_done) {
      return _PetalCard(
        color: scheme.surface,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.favorite_rounded, size: 40, color: scheme.tertiary),
            const SizedBox(height: SukoonSpacing.sm),
            Text(
              'شكرًا من القلب',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _high ? 'دعمك يعني لنا الكثير.' : 'ملاحظاتك وصلت، وسنعمل عليها.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return _PetalCard(
      color: scheme.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const SukoonSeedDot(size: 10),
          const SizedBox(height: SukoonSpacing.sm),
          Text(
            widget.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
          ),
          if (widget.subtitle != null) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              widget.subtitle!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: SukoonSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              for (int i = 1; i <= 5; i++)
                Semantics(
                  button: true,
                  selected: _rating == i,
                  label: 'تقييم $i من 5 نجوم',
                  child: GestureDetector(
                    key: ValueKey<String>('sukoon-rating-star-$i'),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _rating = i;
                        _reason = null;
                      });
                      widget.onRatingChanged?.call(i);
                    },
                    child: AnimatedScale(
                      scale: i <= _rating && !reduceMotion ? 1.16 : 1,
                      duration: reduceMotion
                          ? Duration.zero
                          : SukoonMotion.bloom,
                      curve: SukoonMotion.bloomCurve,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          i <= _rating
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: 44,
                          color: i <= _rating
                              ? scheme.tertiary
                              : scheme.outline,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          AnimatedSwitcher(
            duration: reduceMotion ? Duration.zero : SukoonMotion.bloom,
            switchInCurve: SukoonMotion.bloomCurve,
            child: _rating == 0
                ? const SizedBox(height: SukoonSpacing.md)
                : Padding(
                    key: ValueKey<bool>(_high),
                    padding: const EdgeInsets.only(top: SukoonSpacing.lg),
                    child: _high
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                'رائع! شارك تجربتك في المتجر',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: scheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: SukoonSpacing.sm),
                              _PrimaryButton(
                                label: 'قيّم في المتجر',
                                icon: Icons.storefront_rounded,
                                gold: true,
                                onTap: () {
                                  setState(() => _done = true);
                                  widget.onRateInStore?.call(_rating);
                                },
                              ),
                            ],
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                'نأسف لذلك — ما الذي لم يعجبك؟',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: scheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: SukoonSpacing.sm),
                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 8,
                                runSpacing: 8,
                                children: <Widget>[
                                  for (final String reason
                                      in widget.quickReasons)
                                    _Chip(
                                      label: reason,
                                      selected: _reason == reason,
                                      onTap: () =>
                                          setState(() => _reason = reason),
                                    ),
                                ],
                              ),
                              const SizedBox(height: SukoonSpacing.md),
                              _PrimaryButton(
                                label: 'إرسال ملاحظاتي',
                                icon: Icons.feedback_rounded,
                                onTap: () {
                                  setState(() => _done = true);
                                  widget.onFeedback?.call(_rating, _reason);
                                },
                              ),
                            ],
                          ),
                  ),
          ),
          if (widget.onLater != null) ...<Widget>[
            const SizedBox(height: SukoonSpacing.sm),
            _GhostButton(label: 'لاحقًا', onTap: widget.onLater),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sample data (simulated, for demos and quick starts)
// ---------------------------------------------------------------------------

/// بيانات تجريبية جاهزة لبدء سريع أو عرض توضيحي.
/// Ready-made simulated data for demos and quick starts.
abstract final class SukoonGrowthSamples {
  static const List<SukoonFeatureFlag> flags = <SukoonFeatureFlag>[
    SukoonFeatureFlag(
      id: 'wallet_v2',
      name: 'المحفظة الجديدة',
      description: 'تصميم المحفظة الفاخر مع البطاقات المتطبقة',
      enabled: true,
      variant: 'ب',
      variants: <String>['أ', 'ب'],
      rolloutPercent: 80,
    ),
    SukoonFeatureFlag(
      id: 'ai_assistant',
      name: 'مساعد الذكاء',
      description: 'محادثة ذكية داخل التطبيق',
      enabled: true,
      rolloutPercent: 35,
    ),
    SukoonFeatureFlag(
      id: 'dark_olive',
      name: 'سمة الزيتوني الداكن',
      description: 'لوحة ألوان مالية داكنة',
      rolloutPercent: 10,
    ),
  ];

  static const List<SukoonABVariant> abVariants = <SukoonABVariant>[
    SukoonABVariant(
      id: 'a',
      label: 'أ — الحالي',
      users: 12400,
      conversionRate: 0.184,
      description: 'زر الشراء أسفل الشاشة',
    ),
    SukoonABVariant(
      id: 'b',
      label: 'ب — الجديد',
      users: 12150,
      conversionRate: 0.231,
      description: 'زر شراء عائم مع بذرة ذهبية',
    ),
  ];

  static const List<SukoonKpi> kpis = <SukoonKpi>[
    SukoonKpi(
      label: 'المستخدمون النشطون',
      value: '48.2 ألف',
      deltaPercent: 12.4,
      sparkline: <double>[32, 35, 34, 39, 42, 41, 46, 48],
      icon: Icons.groups_rounded,
    ),
    SukoonKpi(
      label: 'الإيرادات',
      value: '126 ألف',
      deltaPercent: 8.1,
      sparkline: <double>[88, 92, 90, 101, 108, 115, 121, 126],
      icon: Icons.payments_rounded,
    ),
    SukoonKpi(
      label: 'معدل التحويل',
      value: '4.8%',
      deltaPercent: -0.6,
      sparkline: <double>[5.4, 5.2, 5.3, 5.0, 5.1, 4.9, 4.8, 4.8],
      icon: Icons.filter_alt_rounded,
    ),
    SukoonKpi(
      label: 'تقييم المتجر',
      value: '4.9',
      deltaPercent: 2.0,
      sparkline: <double>[4.6, 4.7, 4.7, 4.8, 4.8, 4.9, 4.9, 4.9],
      icon: Icons.star_rounded,
    ),
  ];

  static const List<SukoonGrowthFunnelStage> funnel = <SukoonGrowthFunnelStage>[
    SukoonGrowthFunnelStage(label: 'زيارة الصفحة', users: 48200),
    SukoonGrowthFunnelStage(label: 'إنشاء حساب', users: 21400),
    SukoonGrowthFunnelStage(label: 'إضافة للسلة', users: 9800),
    SukoonGrowthFunnelStage(label: 'إتمام الشراء', users: 4630),
  ];

  static const List<double> retention = <double>[
    1.0,
    0.62,
    0.48,
    0.41,
    0.37,
    0.34,
    0.32,
    0.31,
  ];

  static const List<SukoonCohortRow> cohorts = <SukoonCohortRow>[
    SukoonCohortRow(
      label: 'فوج يناير',
      values: <double>[1.0, 0.58, 0.44, 0.38, 0.35],
    ),
    SukoonCohortRow(
      label: 'فوج فبراير',
      values: <double>[1.0, 0.63, 0.49, 0.42],
    ),
    SukoonCohortRow(label: 'فوج مارس', values: <double>[1.0, 0.67, 0.53]),
    SukoonCohortRow(label: 'فوج أبريل', values: <double>[1.0, 0.71]),
  ];
}
