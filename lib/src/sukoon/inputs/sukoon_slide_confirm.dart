// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Slide-to-Confirm: a real drag thumb that follows the finger
// 1:1, fills the track as it travels, springs back when released short
// of the threshold, and settles into a confirmed state (check + haptic)
// past it. Reading-direction aware: in RTL the thumb starts on the right
// and is dragged left; in LTR it starts on the left and is dragged
// right. The horizontal drag recognizer wins over vertical scrolling,
// so it is safe inside a list.

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../../icons.dart';
import '../app/sukoon_app.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

/// Track material for [SukoonSlideToConfirm].
enum SukoonSlideToConfirmStyle {
  /// Solid stone track with a primary progress fill (default).
  matte,

  /// Frosted translucent track (backdrop blur) for floating over
  /// colorful content. Deliberately not the liquid-glass shader: a
  /// drag thumb must never deform or leave its track.
  glass,
}

/// Controls a [SukoonSlideToConfirm] from outside: [reset] it back to
/// the start (e.g. after the confirmed action finishes or fails), or
/// [complete] it programmatically.
class SukoonSlideToConfirmController {
  _SukoonSlideToConfirmState? _state;

  /// Whether the attached widget is in its confirmed state.
  bool get isCompleted => _state?._completed ?? false;

  /// Current drag progress, 0 (start) to 1 (end).
  double get progress => _state?._progress ?? 0;

  /// Slide the thumb back to the start and re-arm confirmation.
  void reset() => _state?._reset();

  /// Slide the thumb to the end and confirm (fires `onConfirmed` once,
  /// exactly like a completed drag).
  void complete() => _state?._complete();
}

/// Slide-to-confirm in the Sukoon material: petal track, golden seed
/// waiting at the far end, a thumb that follows the finger pixel for
/// pixel.
///
/// ```dart
/// SukoonSlideToConfirm(
///   label: 'اسحب للشحن',
///   confirmedLabel: 'تم الشحن',
///   onConfirmed: () => charge(),
/// )
/// ```
///
/// Releasing below [threshold] (and without a fast fling toward the
/// end) springs the thumb home and does not confirm. Past the
/// threshold the thumb settles at the end, swaps its arrow for a
/// check, fires a haptic, and calls [onConfirmed] exactly once until
/// reset via [SukoonSlideToConfirmController.reset] (or a new [key]).
///
/// Accessibility: exposed as a button + slider; the increase action
/// steps the thumb forward (confirming at the end), decrease steps it
/// back, so it is fully operable without dragging. Honors
/// reduced-motion by settling instantly instead of springing.
class SukoonSlideToConfirm extends StatefulWidget {
  const SukoonSlideToConfirm({
    super.key,
    required this.onConfirmed,
    this.label = 'اسحب للتأكيد',
    this.confirmedLabel = 'تم التأكيد',
    this.controller,
    this.height = 64,
    this.thumbSize,
    this.style = SukoonSlideToConfirmStyle.matte,
    this.enabled = true,
    this.threshold = 0.85,
    this.icon,
    this.haptics = true,
    this.semanticLabel,
    this.onProgressChanged,
  });

  /// Called once when the slide completes (drag, fling, accessibility
  /// step, or controller). Null disables the widget.
  final VoidCallback? onConfirmed;

  /// Track label, fading out as the thumb travels.
  final String label;

  /// Label shown in the confirmed state.
  final String confirmedLabel;

  /// Optional external controller (reset / complete).
  final SukoonSlideToConfirmController? controller;

  /// Track height.
  final double height;

  /// Thumb diameter; defaults to `height - 12`.
  final double? thumbSize;

  /// Matte stone or frosted glass track.
  final SukoonSlideToConfirmStyle style;

  /// Whether dragging is allowed. The confirmed state is never dimmed.
  final bool enabled;

  /// Fraction of the travel (0..1) that commits on release.
  final double threshold;

  /// Thumb icon; defaults to an arrow pointing toward the end side
  /// (left in RTL, right in LTR).
  final IconData? icon;

  /// Haptic tick at the threshold and a firmer one on confirm.
  final bool haptics;

  /// Screen-reader label; defaults to [label].
  final String? semanticLabel;

  /// Called whenever progress changes (drag, spring, or step).
  final ValueChanged<double>? onProgressChanged;

  /// Key of the draggable thumb, for tests and finders.
  static const Key thumbKey = ValueKey<String>('sukoon-slide-confirm-thumb');

  @override
  State<SukoonSlideToConfirm> createState() => _SukoonSlideToConfirmState();
}

class _SukoonSlideToConfirmState extends State<SukoonSlideToConfirm>
    with SingleTickerProviderStateMixin {
  /// Unbounded so a [SpringSimulation] can drive progress directly,
  /// including a whisper of overshoot past home on spring-back.
  late final AnimationController _anim = AnimationController.unbounded(
    vsync: this,
  )..addListener(_onAnimTick);

  double _progress = 0;
  bool _completed = false;
  bool _notified = false;
  bool _dragging = false;
  bool _crossedThreshold = false;

  /// Pixel travel available to the thumb, refreshed on every layout.
  double _travel = 0;

  /// Invalidates a pending confirm notification when a newer gesture,
  /// reset, or completion supersedes the animation that scheduled it.
  int _generation = 0;

  bool get _enabled =>
      widget.enabled && widget.onConfirmed != null && !_completed;
  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);
  bool get _isRtl => Directionality.of(context) == TextDirection.rtl;

  /// Physical sign of logical progress: dragging toward the reading
  /// end increases progress (leftward in RTL, rightward in LTR).
  double get _sign => _isRtl ? -1 : 1;

  @override
  void initState() {
    super.initState();
    widget.controller?._state = this;
  }

  @override
  void didUpdateWidget(SukoonSlideToConfirm old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      if (old.controller?._state == this) old.controller?._state = null;
      widget.controller?._state = this;
    }
  }

  @override
  void dispose() {
    if (widget.controller?._state == this) widget.controller?._state = null;
    _anim.dispose();
    super.dispose();
  }

  void _setProgress(double value) {
    final double clamped = value.clamp(-0.03, 1.0);
    if ((clamped - _progress).abs() < 0.0001) return;
    setState(() => _progress = clamped);
    widget.onProgressChanged?.call(clamped.clamp(0.0, 1.0));
  }

  void _onAnimTick() => _setProgress(_anim.value);

  /// Spring progress to [target], carrying the release [velocity]
  /// (logical progress per second) so a fling feels continuous.
  Future<void> _springTo(double target, {double velocity = 0}) async {
    final int generation = ++_generation;
    if (_reduceMotion) {
      _anim.stop();
      _setProgress(target);
      return;
    }
    final SpringSimulation spring = SpringSimulation(
      const SpringDescription(mass: 1, stiffness: 230, damping: 23),
      _progress,
      target,
      velocity.clamp(-6, 6),
    );
    try {
      await _anim.animateWith(spring);
    } on TickerCanceled {
      return;
    }
    if (!mounted || generation != _generation) return;
    _setProgress(target);
  }

  void _complete({double velocity = 0}) {
    if (_completed) return;
    setState(() {
      _completed = true;
      _dragging = false;
    });
    if (widget.haptics) HapticFeedback.mediumImpact();
    _springTo(1, velocity: velocity).whenComplete(() {
      if (!mounted || !_completed || _notified) return;
      _notified = true;
      widget.onConfirmed?.call();
    });
  }

  void _reset() {
    _generation++;
    setState(() {
      _completed = false;
      _notified = false;
      _dragging = false;
      _crossedThreshold = false;
    });
    _springTo(0);
  }

  void _dragStart(DragStartDetails _) {
    if (!_enabled) return;
    _generation++;
    _anim.stop();
    _crossedThreshold = _progress >= widget.threshold;
    setState(() => _dragging = true);
  }

  void _dragUpdate(DragUpdateDetails details) {
    if (!_enabled || _travel <= 0) return;
    // 1:1 with the finger, relative to wherever the grab started, so
    // the thumb never jumps to the touch point.
    final double next = (_progress + _sign * details.delta.dx / _travel).clamp(
      0.0,
      1.0,
    );
    final bool crossed = next >= widget.threshold;
    if (crossed && !_crossedThreshold && widget.haptics) {
      HapticFeedback.selectionClick();
    }
    _crossedThreshold = crossed;
    _setProgress(next);
  }

  void _dragEnd(DragEndDetails details) {
    if (!_enabled) return;
    setState(() => _dragging = false);
    final double velocity = _travel <= 0
        ? 0
        : _sign * (details.primaryVelocity ?? 0) / _travel;
    final bool flung = velocity > 1.6 && _progress > 0.25;
    if (_progress >= widget.threshold || flung) {
      _complete(velocity: velocity);
    } else {
      _springTo(0, velocity: velocity);
    }
  }

  void _dragCancel() {
    if (!_enabled) return;
    setState(() => _dragging = false);
    _springTo(0);
  }

  /// Accessibility step: a quarter of the travel per action.
  void _step(double direction) {
    if (!_enabled) return;
    _anim.stop();
    final double next = (_progress + direction * 0.25).clamp(0.0, 1.0);
    if (next >= 1) {
      _setProgress(next);
      _complete();
    } else {
      _springTo(next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final double height = math.max(52, widget.height);
    final double thumb = widget.thumbSize ?? height - 12;
    const double pad = 6;
    final double radius = height / 2;
    final BorderRadiusDirectional trackRadius = BorderRadiusDirectional.only(
      topStart: Radius.circular(radius),
      topEnd: Radius.circular(radius),
      bottomEnd: Radius.circular(radius),
      bottomStart: Radius.circular(radius * 0.45), // petal seed corner
    );
    final bool glass = widget.style == SukoonSlideToConfirmStyle.glass;
    final double shown = _progress.clamp(0.0, 1.0);
    final String percent = '${(shown * 100).round()}٪';

    final Widget track = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        _travel = math.max(0, width - thumb - pad * 2);
        final double thumbStart = pad + _progress * _travel;
        final double fillWidth = (pad + thumb + shown * _travel).clamp(
          0.0,
          width,
        );
        return SizedBox(
          height: height,
          child: ClipRRect(
            borderRadius: trackRadius.resolve(Directionality.of(context)),
            child: Stack(
              children: <Widget>[
                if (glass)
                  Positioned.fill(
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                      child: const SizedBox.expand(),
                    ),
                  ),
                // Track bed.
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: glass
                          ? scheme.surface.withValues(alpha: 0.45)
                          : scheme.surfaceContainerHighest,
                    ),
                  ),
                ),
                // Progress fill, growing from the reading-start side.
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  width: fillWidth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.centerStart,
                        end: AlignmentDirectional.centerEnd,
                        colors: <Color>[scheme.primary, scheme.tertiary],
                      ),
                    ),
                  ),
                ),
                // Label, fading as the thumb covers the track.
                Positioned.fill(
                  child: Center(
                    child: AnimatedOpacity(
                      opacity: _completed
                          ? 1
                          : (1 - shown * 1.7).clamp(0.0, 1.0),
                      duration: SukoonMotion.quick,
                      child: Text(
                        _completed ? widget.confirmedLabel : widget.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.labelLarge?.copyWith(
                          color: _completed
                              ? scheme.onPrimary
                              : scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                // The seed waiting at the far end.
                PositionedDirectional(
                  end: 20,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Opacity(
                      opacity: _completed ? 0 : (1 - shown).clamp(0.0, 1.0),
                      child: const SukoonSeedDot(size: 8),
                    ),
                  ),
                ),
                // Thumb: follows the finger 1:1, transform-scale only.
                PositionedDirectional(
                  start: thumbStart,
                  top: (height - thumb) / 2,
                  child: Transform.scale(
                    scale: _dragging && !_reduceMotion ? 1.06 : 1,
                    alignment: Alignment.center,
                    child: Container(
                      key: SukoonSlideToConfirm.thumbKey,
                      width: thumb,
                      height: thumb,
                      decoration: ShapeDecoration(
                        color: scheme.primary,
                        shape: SukoonPetalBorder(
                          radius: thumb / 2,
                          seedRadius: thumb / 4,
                        ),
                        shadows: <BoxShadow>[
                          BoxShadow(
                            color: scheme.primary.withValues(alpha: 0.4),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: <Widget>[
                          // Directionality.ltr: arrow_back/forward auto-mirror
                          // in RTL, which would point the thumb backwards.
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Icon(
                              _completed
                                  ? Icons.check_rounded
                                  : widget.icon ??
                                        (_isRtl
                                            ? Icons.arrow_back_rounded
                                            : Icons.arrow_forward_rounded),
                              color: scheme.onPrimary,
                              size: thumb * 0.48,
                            ),
                          ),
                          PositionedDirectional(
                            end: 7,
                            bottom: 7,
                            child: SukoonSeedDot(
                              size: 6,
                              color: scheme.tertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Hairline rim above everything, never intercepting.
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: glass
                              ? Colors.white.withValues(alpha: 0.35)
                              : scheme.outlineVariant,
                        ),
                        borderRadius: trackRadius.resolve(
                          Directionality.of(context),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    return Semantics(
      button: true,
      slider: true,
      enabled: _enabled,
      label: widget.semanticLabel ?? widget.label,
      value: _completed ? widget.confirmedLabel : percent,
      increasedValue: '${((shown + 0.25).clamp(0.0, 1.0) * 100).round()}٪',
      decreasedValue: '${((shown - 0.25).clamp(0.0, 1.0) * 100).round()}٪',
      onIncrease: _enabled ? () => _step(1) : null,
      onDecrease: _enabled ? () => _step(-1) : null,
      onTap: _enabled ? () => _step(1) : null,
      child: ExcludeSemantics(
        child: Opacity(
          opacity: widget.enabled || _completed ? 1 : 0.45,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // Horizontal recognizer: wins over vertical scroll on a
            // sideways drag, yields to it on a vertical one.
            onHorizontalDragStart: _enabled ? _dragStart : null,
            onHorizontalDragUpdate: _enabled ? _dragUpdate : null,
            onHorizontalDragEnd: _enabled ? _dragEnd : null,
            onHorizontalDragCancel: _enabled ? _dragCancel : null,
            child: track,
          ),
        ),
      ),
    );
  }
}
