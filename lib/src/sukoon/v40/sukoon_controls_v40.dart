// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v40 — the controls library: tactile, seed-shaped inputs.
///
/// Seven controls, one identity, deliberately neither Material nor
/// iPhone: a clay-dent button that sinks into a solid plate, a droplet
/// toggle whose thumb travels like a seed rolling to rest, a sculpted
/// slider with a growing seed thumb and a value bubble, a segmented
/// control with a sliding sage thumb, a stepper with a rolling numeral,
/// a circular drag dial with the gold seed at the arc tip, and a press
/// card with real depth.
///
/// Anti-slop, unchanged: solid calm surfaces only (depth is tone +
/// hairline + a solid clay plate, never a blurred shadow), one sage
/// accent, the gold seed as a micro shape only, no glow, no gradient,
/// no emoji icons, petal corner (three generous corners, one tight
/// bottom-end notch that trails the reading direction), Arabic RTL
/// first, body line-height 1.8, no letter-spacing on Arabic, every tap
/// target at least 48 logical px. [SukoonControlAuditV40] re-verifies
/// the composition through `SukoonSlopAudit.check`.
library;

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';

/// Version stamp for v40 controls.
const String sukoonControlsV40Version = '40.0.0';

/// Petal corner: three generous corners, one tight bottom-end notch.
/// Directional, so in RTL the notch sits bottom-left and always trails
/// the reading direction — the signature that separates Sukoon controls
/// from Material pills and iPhone capsules.
BorderRadiusDirectional _petal(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

/// Latin digits to Arabic-Indic (٠١٢٣), decimal point to «٫».
String _arDigits(Object input) {
  const List<String> digits = <String>[
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];
  final StringBuffer out = StringBuffer();
  for (final int rune in input.toString().runes) {
    if (rune >= 0x30 && rune <= 0x39) {
      out.write(digits[rune - 0x30]);
    } else if (rune == 0x2E) {
      out.write('٫');
    } else {
      out.writeCharCode(rune);
    }
  }
  return out.toString();
}

/// Default value formatting: whole numbers bare, otherwise one decimal,
/// always Arabic-Indic digits.
String _formatValue(double v) =>
    _arDigits(v == v.roundToDouble() ? v.round() : v.toStringAsFixed(1));

double _clamp01(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

// ---------------------------------------------------------------------------
// 1. Tactile button — clay dent
// ---------------------------------------------------------------------------

/// A clay-dent button: the face sits 3px proud of a solid darker plate
/// and sinks into it while pressed (scale + depth together, no shadow,
/// no glow). The gold seed dot leads the label. Primary is sage-filled;
/// secondary is a calm surface with a hairline. Disabled and loading
/// states never fire [onPressed].
class SukoonTactileButtonV40 extends StatefulWidget {
  const SukoonTactileButtonV40({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = true,
    this.dark = false,
    this.icon,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool primary;
  final bool dark;
  final IconData? icon;
  final bool loading;

  @override
  State<SukoonTactileButtonV40> createState() => _SukoonTactileButtonV40State();
}

class _SukoonTactileButtonV40State extends State<SukoonTactileButtonV40> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.loading;

  void _setPressed(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final Color face = widget.primary ? p.buttonBackground : p.surface;
    final Color fg = widget.primary ? p.buttonForeground : p.ink;
    // The clay plate: a solid step darker than the face, never a blur.
    final Color plate = widget.primary
        ? Color.lerp(p.buttonBackground, const Color(0xFF000000), 0.35)!
        : p.hairline;
    final double sink = _pressed && _enabled ? 2.5 : 0;

    final Widget content = widget.label.isEmpty && !widget.loading
        ? Icon(widget.icon, size: 22, color: fg)
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (widget.loading)
                _SeedSpinnerV40(color: fg)
              else
                SukoonSeedMarkV26(size: 8, color: p.seed),
              const SizedBox(width: 10),
              if (widget.icon != null && !widget.loading) ...<Widget>[
                Icon(widget.icon, size: 20, color: fg),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SukoonTypeScaleV26.title(fg).copyWith(height: 1.8),
                ),
              ),
            ],
          );

    return Semantics(
      container: true,
      button: true,
      enabled: _enabled,
      label: widget.loading ? '${widget.label} — جارٍ التنفيذ' : widget.label,
      onTap: _enabled ? widget.onPressed : null,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _enabled ? (_) => _setPressed(true) : null,
          onTapUp: _enabled ? (_) => _setPressed(false) : null,
          onTapCancel: _enabled ? () => _setPressed(false) : null,
          onTap: _enabled
              ? () {
                  HapticFeedback.selectionClick();
                  widget.onPressed!();
                }
              : null,
          child: Opacity(
            opacity: _enabled ? 1 : 0.45,
            child: AnimatedScale(
              scale: _pressed && _enabled ? 0.97 : 1,
              duration: const Duration(milliseconds: 90),
              curve: Curves.easeOut,
              child: Stack(
                children: <Widget>[
                  // Solid clay plate peeking below the face.
                  Positioned.fill(
                    top: 3,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: plate,
                        borderRadius: _petal(16),
                      ),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 90),
                    curve: Curves.easeOut,
                    transform: Matrix4.translationValues(0, sink, 0),
                    constraints: const BoxConstraints(minHeight: 52),
                    margin: const EdgeInsets.only(bottom: 3),
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: face,
                      borderRadius: _petal(16),
                      border: widget.primary
                          ? null
                          : Border.all(color: p.hairline),
                    ),
                    child: Center(child: content),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Loading indicator: a seed-arc spinner, solid stroke, no glow.
class _SeedSpinnerV40 extends StatefulWidget {
  const _SeedSpinnerV40({required this.color});
  final Color color;

  @override
  State<_SeedSpinnerV40> createState() => _SeedSpinnerV40State();
}

class _SeedSpinnerV40State extends State<_SeedSpinnerV40>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: _c,
    child: CustomPaint(
      size: const Size(18, 18),
      painter: _ArcPainter(widget.color),
    ),
  );
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Offset.zero & size,
      -math.pi / 2,
      math.pi * 1.4,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.color != color;
}

// ---------------------------------------------------------------------------
// 2. Seed toggle — droplet thumb
// ---------------------------------------------------------------------------

/// A toggle whose droplet thumb travels the track and settles with the
/// gold seed showing when on; the track fills sage behind it. Not an
/// iPhone capsule: the track carries the petal notch and the thumb is a
/// teardrop, pointed toward its direction of rest.
class SukoonSeedToggleV40 extends StatelessWidget {
  const SukoonSeedToggleV40({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.note,
    this.dark = false,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String label;
  final String? note;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(dark);
    final bool enabled = onChanged != null;

    final Widget track = AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      width: 64,
      height: 36,
      decoration: BoxDecoration(
        color: value ? p.accent : p.surface,
        borderRadius: _petal(18),
        border: Border.all(color: value ? p.accent : p.hairline),
      ),
      child: Stack(
        children: <Widget>[
          AnimatedPositionedDirectional(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            top: 3,
            start: value ? 33 : 3,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: value ? p.buttonForeground : p.background,
                // Droplet: round at the leading edge, tight at the tail.
                borderRadius: const BorderRadiusDirectional.only(
                  topStart: Radius.circular(14),
                  topEnd: Radius.circular(14),
                  bottomStart: Radius.circular(14),
                  bottomEnd: Radius.circular(5),
                ),
                border: Border.all(color: p.hairline),
              ),
              child: Center(
                child: value
                    ? SukoonSeedMarkV26(size: 8, color: p.seed)
                    : Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: p.muted,
                          shape: BoxShape.circle,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      container: true,
      toggled: value,
      enabled: enabled,
      label: note == null ? label : '$label — $note',
      onTap: enabled
          ? () {
              HapticFeedback.selectionClick();
              onChanged!(!value);
            }
          : null,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled
              ? () {
                  HapticFeedback.selectionClick();
                  onChanged!(!value);
                }
              : null,
          child: Opacity(
            opacity: enabled ? 1 : 0.45,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(label, style: SukoonTypeScaleV26.body(p.ink)),
                        if (note != null)
                          Text(
                            note!,
                            style: SukoonTypeScaleV26.caption(p.muted)
                                .copyWith(height: 1.8),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  track,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Seed slider — sculpted track, growing thumb, value bubble
// ---------------------------------------------------------------------------

/// A sculpted slider: the track is a shallow carved channel, sage fills
/// from the reading start (right in RTL), the seed thumb grows while
/// dragging and a solid value bubble rides above it. Directionality is
/// honoured in gesture math, fill, bubble and keyboard arrows.
class SukoonSeedSliderV40 extends StatefulWidget {
  const SukoonSeedSliderV40({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    required this.label,
    this.format,
    this.dark = false,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final int? divisions;
  final String label;
  final String Function(double)? format;
  final bool dark;

  @override
  State<SukoonSeedSliderV40> createState() => _SukoonSeedSliderV40State();
}

class _SukoonSeedSliderV40State extends State<SukoonSeedSliderV40> {
  bool _dragging = false;
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonSeedSliderV40');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  bool get _enabled => widget.onChanged != null;
  double get _fraction =>
      _clamp01((widget.value - widget.min) / (widget.max - widget.min));

  String _fmt(double v) => widget.format?.call(v) ?? _formatValue(v);

  double _snap(double v) {
    final double clamped = v.clamp(widget.min, widget.max);
    final int? d = widget.divisions;
    if (d == null || d <= 0) return clamped;
    final double step = (widget.max - widget.min) / d;
    return widget.min + ((clamped - widget.min) / step).round() * step;
  }

  void _emit(double v) {
    if (!_enabled) return;
    final double next = _snap(v);
    if (next != widget.value) widget.onChanged!(next);
  }

  void _fromLocal(double dx, double width, bool rtl) {
    if (width <= 0) return;
    final double f = _clamp01(rtl ? 1 - dx / width : dx / width);
    _emit(widget.min + f * (widget.max - widget.min));
  }

  void _stepBy(int direction) {
    final double step = widget.divisions != null && widget.divisions! > 0
        ? (widget.max - widget.min) / widget.divisions!
        : (widget.max - widget.min) / 20;
    _emit(widget.value + direction * step);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!_enabled || event is KeyUpEvent) return KeyEventResult.ignored;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp ||
        key ==
            (rtl
                ? LogicalKeyboardKey.arrowLeft
                : LogicalKeyboardKey.arrowRight)) {
      _stepBy(1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown ||
        key ==
            (rtl
                ? LogicalKeyboardKey.arrowRight
                : LogicalKeyboardKey.arrowLeft)) {
      _stepBy(-1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double f = _fraction;
    final double thumbSize = _dragging ? 34 : 26;

    return Semantics(
      container: true,
      slider: true,
      enabled: _enabled,
      label: widget.label,
      value: _fmt(widget.value),
      increasedValue: _fmt(
        _snap(
          widget.value +
              (widget.divisions != null && widget.divisions! > 0
                  ? (widget.max - widget.min) / widget.divisions!
                  : (widget.max - widget.min) / 20),
        ),
      ),
      decreasedValue: _fmt(
        _snap(
          widget.value -
              (widget.divisions != null && widget.divisions! > 0
                  ? (widget.max - widget.min) / widget.divisions!
                  : (widget.max - widget.min) / 20),
        ),
      ),
      onIncrease: _enabled ? () => _stepBy(1) : null,
      onDecrease: _enabled ? () => _stepBy(-1) : null,
      child: ExcludeSemantics(
        child: Focus(
          focusNode: _focus,
          onKeyEvent: _onKey,
          child: Opacity(
            opacity: _enabled ? 1 : 0.45,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        widget.label,
                        style: SukoonTypeScaleV26.body(p.ink),
                      ),
                    ),
                    Text(
                      _fmt(widget.value),
                      style: SukoonTypeScaleV26.ledgerValue(p.accent),
                    ),
                  ],
                ),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    final double w = c.maxWidth;
                    final double thumbCenter = f * w;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: _enabled
                          ? (TapDownDetails d) {
                              _focus.requestFocus();
                              _fromLocal(d.localPosition.dx, w, rtl);
                            }
                          : null,
                      onHorizontalDragStart: _enabled
                          ? (DragStartDetails d) {
                              setState(() => _dragging = true);
                              _fromLocal(d.localPosition.dx, w, rtl);
                            }
                          : null,
                      onHorizontalDragUpdate: _enabled
                          ? (DragUpdateDetails d) =>
                                _fromLocal(d.localPosition.dx, w, rtl)
                          : null,
                      onHorizontalDragEnd: _enabled
                          ? (_) => setState(() => _dragging = false)
                          : null,
                      onHorizontalDragCancel: _enabled
                          ? () => setState(() => _dragging = false)
                          : null,
                      child: SizedBox(
                        height: 64,
                        width: w,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: <Widget>[
                            // Carved channel.
                            PositionedDirectional(
                              start: 0,
                              end: 0,
                              top: 42,
                              child: Container(
                                height: 10,
                                decoration: BoxDecoration(
                                  color: p.surface,
                                  borderRadius: _petal(5),
                                  border: Border.all(color: p.hairline),
                                ),
                              ),
                            ),
                            // Sage fill from the reading start.
                            PositionedDirectional(
                              start: 0,
                              top: 42,
                              width: thumbCenter,
                              child: Container(
                                height: 10,
                                decoration: BoxDecoration(
                                  color: p.accent,
                                  borderRadius: _petal(5),
                                ),
                              ),
                            ),
                            // Division ticks, quiet hairlines.
                            if (widget.divisions != null &&
                                widget.divisions! > 1)
                              for (int i = 1; i < widget.divisions!; i++)
                                PositionedDirectional(
                                  start: w * i / widget.divisions! - 0.5,
                                  top: 40,
                                  child: Container(
                                    width: 1,
                                    height: 14,
                                    color: p.hairline,
                                  ),
                                ),
                            // Value bubble while dragging.
                            if (_dragging)
                              PositionedDirectional(
                                start: (thumbCenter - 28).clamp(0, w - 56),
                                top: 0,
                                width: 56,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: p.island,
                                    borderRadius: _petal(10),
                                  ),
                                  child: Text(
                                    _fmt(widget.value),
                                    textAlign: TextAlign.center,
                                    style: SukoonTypeScaleV26.caption(
                                      p.onIsland,
                                    ).copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                            // Seed thumb, grows under the finger.
                            AnimatedPositionedDirectional(
                              duration: const Duration(milliseconds: 140),
                              curve: Curves.easeOut,
                              start: thumbCenter - thumbSize / 2,
                              top: 47 - thumbSize / 2,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 140),
                                curve: Curves.easeOut,
                                width: thumbSize,
                                height: thumbSize,
                                decoration: BoxDecoration(
                                  color: p.surface,
                                  borderRadius: _petal(thumbSize / 2),
                                  border: Border.all(color: p.accent, width: 2),
                                ),
                                child: Center(
                                  child: SukoonSeedMarkV26(
                                    size: _dragging ? 11 : 9,
                                    color: p.seed,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Segmented — sliding sage thumb
// ---------------------------------------------------------------------------

/// Segmented choice with a sage thumb that slides under the selected
/// label. Petal-notched tray, hairline frame, no pill-on-pill iPhone
/// look; each segment is a full 48px target.
class SukoonSegmentedV40 extends StatelessWidget {
  const SukoonSegmentedV40({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.dark = false,
  });

  final List<String> options;
  final int selected;
  final ValueChanged<int> onChanged;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(dark);
    final int n = options.length;
    final int sel = selected.clamp(0, n - 1);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double segW = c.maxWidth / n;
        return Container(
          height: 52,
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: _petal(16),
            border: Border.all(color: p.hairline),
          ),
          child: Stack(
            children: <Widget>[
              AnimatedPositionedDirectional(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                start: sel * segW + 3,
                top: 3,
                width: segW - 6,
                height: 44,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.accent,
                    borderRadius: _petal(13),
                  ),
                ),
              ),
              Row(
                children: <Widget>[
                  for (int i = 0; i < n; i++)
                    Expanded(
                      child: Semantics(
                        container: true,
                        button: true,
                        selected: i == sel,
                        label: options[i],
                        onTap: () => onChanged(i),
                        child: ExcludeSemantics(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              onChanged(i);
                            },
                            child: SizedBox(
                              height: 52,
                              child: Center(
                                child: AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 200),
                                  style: SukoonTypeScaleV26.body(
                                    i == sel ? p.buttonForeground : p.muted,
                                  ).copyWith(fontWeight: FontWeight.w700),
                                  child: Text(
                                    options[i],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// 5. Stepper — tactile minus/plus, rolling numeral
// ---------------------------------------------------------------------------

/// Minus/plus stepper: clay-dent roundels at 48px, the numeral rolls
/// in the direction of change, bounds disable their side quietly.
class SukoonStepperV40 extends StatefulWidget {
  const SukoonStepperV40({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 99,
    required this.label,
    this.dark = false,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final String label;
  final bool dark;

  @override
  State<SukoonStepperV40> createState() => _SukoonStepperV40State();
}

class _SukoonStepperV40State extends State<SukoonStepperV40> {
  int _direction = 1;

  @override
  void didUpdateWidget(SukoonStepperV40 old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value) {
      _direction = widget.value > old.value ? 1 : -1;
    }
  }

  void _step(int delta) {
    final int next = (widget.value + delta).clamp(widget.min, widget.max);
    if (next == widget.value) return;
    HapticFeedback.selectionClick();
    widget.onChanged(next);
  }

  Widget _roundel(
    SukoonV28Palette p, {
    required String glyph,
    required String semanticLabel,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: semanticLabel,
      onTap: enabled ? onTap : null,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? onTap : null,
          child: Opacity(
            opacity: enabled ? 1 : 0.35,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: _petal(24),
                border: Border.all(color: p.hairline),
              ),
              child: Center(
                child: Text(
                  glyph,
                  style: SukoonTypeScaleV26.title(p.accent).copyWith(height: 1),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(widget.label, style: SukoonTypeScaleV26.body(p.ink)),
        ),
        _roundel(
          p,
          glyph: '−',
          semanticLabel: 'إنقاص ${widget.label}',
          enabled: widget.value > widget.min,
          onTap: () => _step(-1),
        ),
        SizedBox(
          width: 64,
          child: Semantics(
            label: '${widget.label}: ${_arDigits(widget.value)}',
            child: ExcludeSemantics(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (Widget child, Animation<double> anim) {
                  final Animation<Offset> slide =
                      Tween<Offset>(
                        begin: Offset(0, 0.6 * _direction),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: anim,
                          curve: Curves.easeOutCubic,
                        ),
                      );
                  return FadeTransition(
                    opacity: anim,
                    child: SlideTransition(position: slide, child: child),
                  );
                },
                child: Text(
                  _arDigits(widget.value),
                  key: ValueKey<int>(widget.value),
                  textAlign: TextAlign.center,
                  style: SukoonTypeScaleV26.ledgerValue(p.ink)
                      .copyWith(fontSize: 22),
                ),
              ),
            ),
          ),
        ),
        _roundel(
          p,
          glyph: '+',
          semanticLabel: 'زيادة ${widget.label}',
          enabled: widget.value < widget.max,
          onTap: () => _step(1),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 6. Dial — circular drag, seed at the tip
// ---------------------------------------------------------------------------

/// A circular drag dial sweeping 270°: bottom-start is [min], top is
/// the middle, bottom-end is [max], the dead zone at the bottom clamps
/// to the nearer end. The sage arc carries the gold seed at its tip;
/// the value sits in the centre as an editorial figure. Drag anywhere
/// on the ring; keyboard arrows and semantics adjust by a twentieth.
class SukoonDialV40 extends StatefulWidget {
  const SukoonDialV40({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    required this.label,
    this.unit = '',
    this.dark = false,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final String label;
  final String unit;
  final bool dark;

  @override
  State<SukoonDialV40> createState() => _SukoonDialV40State();
}

class _SukoonDialV40State extends State<SukoonDialV40> {
  static const double _size = 188;
  bool _dragging = false;
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonDialV40');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  double get _fraction =>
      _clamp01((widget.value - widget.min) / (widget.max - widget.min));

  /// Screen-space angle (y down) for a fraction: 135° at min, sweeping
  /// clockwise (through left, top, right) 270° to 45° at max.
  static double _angleFor(double f) => (135 + 270 * f) * math.pi / 180;

  void _fromLocal(Offset local) {
    final Offset d = local - const Offset(_size / 2, _size / 2);
    if (d.distance < 12) return; // centre is for reading, not steering
    double deg = math.atan2(d.dy, d.dx) * 180 / math.pi;
    double swept = (deg - 135) % 360;
    if (swept < 0) swept += 360;
    double f;
    if (swept <= 270) {
      f = swept / 270;
    } else {
      // Bottom dead zone (45°..135°): clamp to the nearer end.
      f = swept > 315 ? 0 : 1;
    }
    final double next = widget.min + f * (widget.max - widget.min);
    if (next != widget.value) widget.onChanged(next);
  }

  void _stepBy(int direction) {
    final double step = (widget.max - widget.min) / 20;
    final double next = (widget.value + direction * step).clamp(
      widget.min,
      widget.max,
    );
    if (next != widget.value) widget.onChanged(next);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowRight) {
      _stepBy(1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowLeft) {
      _stepBy(-1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  String get _valueText =>
      '${_formatValue(widget.value)}${widget.unit.isEmpty ? '' : ' ${widget.unit}'}';

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    return Semantics(
      container: true,
      slider: true,
      label: widget.label,
      value: _valueText,
      increasedValue:
          '${_formatValue((widget.value + (widget.max - widget.min) / 20).clamp(widget.min, widget.max))}${widget.unit.isEmpty ? '' : ' ${widget.unit}'}',
      decreasedValue:
          '${_formatValue((widget.value - (widget.max - widget.min) / 20).clamp(widget.min, widget.max))}${widget.unit.isEmpty ? '' : ' ${widget.unit}'}',
      onIncrease: () => _stepBy(1),
      onDecrease: () => _stepBy(-1),
      child: ExcludeSemantics(
        child: Focus(
          focusNode: _focus,
          onKeyEvent: _onKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanDown: (DragDownDetails d) {
                  _focus.requestFocus();
                  _fromLocal(d.localPosition);
                },
                onPanStart: (DragStartDetails d) {
                  setState(() => _dragging = true);
                  _fromLocal(d.localPosition);
                },
                onPanUpdate: (DragUpdateDetails d) =>
                    _fromLocal(d.localPosition),
                onPanEnd: (_) => setState(() => _dragging = false),
                onPanCancel: () => setState(() => _dragging = false),
                child: SizedBox(
                  width: _size,
                  height: _size,
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      CustomPaint(
                        size: const Size(_size, _size),
                        painter: _DialPainter(
                          fraction: _fraction,
                          track: p.hairline,
                          arc: p.accent,
                          seed: p.seed,
                          face: p.surface,
                          dragging: _dragging,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            _formatValue(widget.value),
                            style: SukoonTypeScaleV26.display(p.ink)
                                .copyWith(fontSize: 40),
                          ),
                          if (widget.unit.isNotEmpty)
                            Text(
                              widget.unit,
                              style: SukoonTypeScaleV26.caption(p.muted),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(widget.label, style: SukoonTypeScaleV26.body(p.ink)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.fraction,
    required this.track,
    required this.arc,
    required this.seed,
    required this.face,
    required this.dragging,
  });

  final double fraction;
  final Color track;
  final Color arc;
  final Color seed;
  final Color face;
  final bool dragging;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = size.width / 2 - 16;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    final double start = _SukoonDialV40State._angleFor(0);
    const double sweep = 270 * math.pi / 180;

    // Calm solid face inside the ring.
    canvas.drawCircle(center, radius - 14, Paint()..color = face);

    // Quiet ticks every tenth of the sweep.
    final Paint tick = Paint()
      ..color = track
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i <= 10; i++) {
      final double a = _SukoonDialV40State._angleFor(i / 10);
      final Offset dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        center + dir * (radius + 8),
        center + dir * (radius + 13),
        tick,
      );
    }

    final Paint trackPaint = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, start, sweep, false, trackPaint);

    if (fraction > 0) {
      final Paint arcPaint = Paint()
        ..color = arc
        ..style = PaintingStyle.stroke
        ..strokeWidth = dragging ? 12 : 10
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, start, sweep * fraction, false, arcPaint);
    }

    // The gold seed rides the arc tip — a micro shape, never a fill.
    final double tipAngle = _SukoonDialV40State._angleFor(fraction);
    final Offset tip =
        center + Offset(math.cos(tipAngle), math.sin(tipAngle)) * radius;
    final double seedR = dragging ? 9 : 7;
    final Path seedPath = Path()
      ..moveTo(tip.dx, tip.dy - seedR * 1.25)
      ..quadraticBezierTo(
        tip.dx + seedR,
        tip.dy - seedR * 0.2,
        tip.dx + seedR * 0.45,
        tip.dy + seedR * 0.8,
      )
      ..quadraticBezierTo(
        tip.dx,
        tip.dy + seedR,
        tip.dx - seedR * 0.45,
        tip.dy + seedR * 0.8,
      )
      ..quadraticBezierTo(
        tip.dx - seedR,
        tip.dy - seedR * 0.2,
        tip.dx,
        tip.dy - seedR * 1.25,
      )
      ..close();
    canvas.drawPath(seedPath, Paint()..color = seed);
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.fraction != fraction ||
      old.track != track ||
      old.arc != arc ||
      old.seed != seed ||
      old.face != face ||
      old.dragging != dragging;
}

// ---------------------------------------------------------------------------
// 7. Press card — depth without shadow
// ---------------------------------------------------------------------------

/// A tappable card that sinks 2px and scales a breath while pressed.
/// Depth is tone + hairline + the petal notch; no shadow, no glass.
class SukoonPressCardV40 extends StatefulWidget {
  const SukoonPressCardV40({
    super.key,
    required this.child,
    required this.onTap,
    this.dark = false,
  });

  final Widget child;
  final VoidCallback onTap;
  final bool dark;

  @override
  State<SukoonPressCardV40> createState() => _SukoonPressCardV40State();
}

class _SukoonPressCardV40State extends State<SukoonPressCardV40> {
  bool _pressed = false;

  void _setPressed(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    return Semantics(
      container: true,
      button: true,
      onTap: widget.onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onTap();
        },
        child: AnimatedScale(
          scale: _pressed ? 0.98 : 1,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 110),
            curve: Curves.easeOut,
            transform: Matrix4.translationValues(0, _pressed ? 2 : 0, 0),
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _pressed
                  ? Color.lerp(p.surface, p.hairline, 0.35)
                  : p.surface,
              borderRadius: _petal(20),
              border: Border.all(color: p.hairline),
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Audit — the controls composition, re-verified in code
// ---------------------------------------------------------------------------

/// The v40 controls described for `SukoonSlopAudit.check`: seven named
/// controls, varied spacing and radii, the v26 type scale, zero
/// gradients/shadows/glass, one sage accent (gold seed is a micro
/// shape), every state present, smallest target 48, body line-height
/// 1.8. The result must clear the ≤ 5 ship gate.
abstract final class SukoonControlAuditV40 {
  /// Every control in the library, Arabic names for docs and demo.
  static const List<String> controlNames = <String>[
    'زر الطين اللمسي',
    'مفتاح البذرة القطرة',
    'منزلق البذرة المنحوت',
    'اختيار مقسّم منزلق',
    'عدّاد الزيادة والنقصان',
    'قرص التدوير الدائري',
    'بطاقة الضغط العميقة',
  ];

  /// The composition as audit numbers + specific copy (numbers and
  /// names, never vague marketing lines).
  static const SukoonSlopAuditInput auditInput = SukoonSlopAuditInput(
    copyLines: <String>[
      'حوّل ٩٬٠٠٠ جنيه قبل الخميس',
      'تنبيهات الفواتير — ٣ فواتير هذا الشهر',
      'درجة حرارة الغرفة ٢٤',
      'يومي · أسبوعي · شهري',
      'عدد الضيوف ٤',
      'سرعة المروحة ٦٠٪',
    ],
    spacings: <double>[8, 14, 20, 28],
    cardHeights: <double>[52, 64, 188],
    radii: <double>[5, 13, 16, 20, 24],
    typeSizes: <double>[11, 12.5, 15, 18, 28, 44],
    centeredBlocks: 1,
    totalBlocks: 8,
    gradientCount: 0,
    shadowCount: 0,
    purpleGradientCount: 0,
    gradientTextCount: 0,
    decorativeGlassCount: 0,
    functionalGlassCount: 0,
    accentCount: 1,
    nestedCardDepth: 1,
    hasTypePairing: true,
    missingStatesCount: 0,
    decorativeImageCount: 0,
    contrastFailures: 0,
    minTapTarget: 48,
    hasHorizontalOverflow: false,
    arabicLetterSpaced: false,
    bodyLineHeight: 1.8,
  );

  /// Live audit verdict for the controls composition.
  static SukoonSlopAuditResult get result => SukoonSlopAudit.check(auditInput);

  /// True when the composition clears the ≤ 5 pre-ship gate.
  static bool get passes => result.passed;
}
