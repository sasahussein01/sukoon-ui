// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file. Sukoon UI is a modified fork of the Flutter
// Material UI library (material_ui 1.14.0); see UPSTREAM.md.

/// Sukoon Identity V2 signature controls.
///
/// Every control here is built from the same three marks (petal asymmetry,
/// Living Stone, functional seed) so a beginner who drops them in gets a
/// screen that cannot be mistaken for Material/iOS. None of them is a
/// themed Material widget: shapes, tracks, thumbs and press feedback are
/// custom-painted. See docs/IDENTITY_V2.md.
library;

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../input_border.dart';
import '../../input_decorator.dart';
import '../../material.dart';
import '../../text_field.dart';
import '../../theme.dart';

import 'sukoon_identity.dart';

bool _dark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
Color _ink(BuildContext c) =>
    _dark(c) ? SukoonIdentityColors.inkOnOnyx : SukoonIdentityColors.inkOnIvory;
Color _muted(BuildContext c) => _dark(c)
    ? SukoonIdentityColors.mutedOnOnyx
    : SukoonIdentityColors.mutedOnIvory;

/// Signature button. Petal silhouette, seed core at the leading edge,
/// press = bloom ripple expanding *from the seed point* + clay dent
/// (scale toward the seed corner) + specular sweep across the stone.
/// Material ripples from the touch point; Sukoon always blooms from seed.
class SukoonSigButton extends StatefulWidget {
  const SukoonSigButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.filled = true,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final SukoonSigIconKind? icon;

  /// Filled = jewel-teal stone; otherwise ivory/onyx stone with aurora edge.
  final bool filled;
  final bool expand;

  @override
  State<SukoonSigButton> createState() => _SukoonSigButtonState();
}

class _SukoonSigButtonState extends State<SukoonSigButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bloom = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 560),
  );
  bool _down = false;

  @override
  void dispose() {
    _bloom.dispose();
    super.dispose();
  }

  void _press() {
    if (widget.onPressed == null) return;
    HapticFeedback.lightImpact();
    _bloom.forward(from: 0);
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final dark = _dark(context);
    final dir = Directionality.of(context);
    final enabled = widget.onPressed != null;
    final fg = widget.filled
        ? Colors.white
        : (dark ? SukoonIdentityColors.mint : SukoonIdentityColors.tealDeep);
    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Seed core: the bloom origin, always at the leading edge.
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: (widget.filled ? Colors.white : SukoonIdentityColors.gold)
                .withValues(alpha: widget.filled ? 0.18 : 0.22),
            border: Border.all(
              color: SukoonIdentityColors.gold.withValues(alpha: 0.85),
              width: 1.3,
            ),
          ),
          child: const Center(child: SukoonSigSeed(size: 13)),
        ),
        const SizedBox(width: 11),
        if (widget.icon != null) ...[
          SukoonSigIcon(widget.icon!, size: 20, color: fg),
          const SizedBox(width: 7),
        ],
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: fg,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.1,
            ),
          ),
        ),
      ],
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapUp: enabled
            ? (_) {
                setState(() => _down = false);
                _press();
              }
            : null,
        onTapCancel: () => setState(() => _down = false),
        child: AnimatedScale(
          scale: _down ? 0.965 : 1,
          alignment: dir == TextDirection.rtl
              ? Alignment.bottomRight
              : Alignment.bottomLeft,
          duration: const Duration(milliseconds: 160),
          curve: const Cubic(0.34, 1.4, 0.64, 1),
          child: Opacity(
            opacity: enabled ? 1 : 0.45,
            child: CustomPaint(
              foregroundPainter: _BloomPainter(_bloom, dir),
              child: SukoonSigStone(
                dark: dark,
                scale: 0.72,
                gradient: widget.filled
                    ? const LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [
                          Color(0xFF0E8A6D),
                          SukoonIdentityColors.teal,
                          SukoonIdentityColors.tealDeep,
                        ],
                      )
                    : null,
                padding: const EdgeInsetsDirectional.fromSTEB(14, 13, 22, 13),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bloom ripple + specular sweep, both originating at the seed core.
class _BloomPainter extends CustomPainter {
  _BloomPainter(this.anim, this.dir) : super(repaint: anim);
  final Animation<double> anim;
  final TextDirection dir;

  @override
  void paint(Canvas canvas, Size size) {
    final t = anim.value;
    if (t == 0 || t == 1) return;
    final rect = Offset.zero & size;
    final path = SukoonPetal.path(rect, dir, scale: 0.72);
    canvas.save();
    canvas.clipPath(path);
    final rtl = dir == TextDirection.rtl;
    final seed = Offset(rtl ? size.width - 29 : 29, size.height / 2);
    final maxR = size.width * 1.25;
    // Quiet expanding ring from the seed (v14: no glow bloom).
    canvas.drawCircle(
      seed,
      maxR * Curves.easeOutCubic.transform(t),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 + 26 * t
        ..color = SukoonIdentityColors.mint.withValues(alpha: 0.10 * (1 - t)),
    );
    canvas.drawCircle(
      seed,
      maxR * 0.55 * Curves.easeOutCubic.transform(t),
      Paint()
        ..color = SukoonIdentityColors.gold.withValues(alpha: 0.06 * (1 - t)),
    );
    // Specular sweep following the bloom front.
    final sweepX = (rtl ? 1 - t : t) * (size.width + 90) - 45;
    final sweep = Rect.fromLTWH(sweepX - 34, 0, 68, size.height);
    canvas.drawRect(
      sweep,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            Colors.white.withValues(alpha: 0.10 * (1 - t)),
            Colors.transparent,
          ],
        ).createShader(sweep),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BloomPainter old) => old.dir != dir;
}

/// Droplet toggle. The track is a petal droplet (pointed seed end), the
/// thumb carries the seed and *stretches* while travelling — a morph, not
/// a slide. On = calm sage→gold track; off = stone.
class SukoonSigToggle extends StatelessWidget {
  const SukoonSigToggle({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final dark = _dark(context);
    final toggle = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onChanged == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              onChanged!(!value);
            },
      child: SizedBox(
        width: 68,
        height: 40,
        child: CustomPaint(
          painter: _TogglePainter(value, dark, Directionality.of(context)),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 420),
            curve: const Cubic(0.22, 1.35, 0.36, 1),
            alignment: value
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: value ? 1 : 0),
              duration: const Duration(milliseconds: 420),
              builder: (context, t, _) {
                // Stretch peaks mid-travel: width 30 → 40 → 30.
                final stretch = 1 + 0.34 * math.sin(t * math.pi);
                return Container(
                  width: 30 * stretch,
                  height: 30,
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [Colors.white, Color(0xFFF1E8CF)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: SukoonIdentityColors.tealDeep.withValues(
                          alpha: 0.35,
                        ),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Center(child: SukoonSigSeed(size: 15)),
                );
              },
            ),
          ),
        ),
      ),
    );
    if (label == null) return toggle;
    // Whole row (track + label) is the tap target.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onChanged == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              onChanged!(!value);
            },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          toggle,
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              label!,
              style: TextStyle(
                color: _ink(context),
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TogglePainter extends CustomPainter {
  _TogglePainter(this.value, this.dark, this.dir);
  final bool value;
  final bool dark;
  final TextDirection dir;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Droplet: big round end, small seed corner — petal at control scale.
    final path = SukoonPetal.path(rect, dir, scale: 0.62);
    canvas.drawPath(
      path.shift(const Offset(0, 4)),
      Paint()
        ..color = SukoonIdentityColors.tealDeep.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader =
            (value
                    ? SukoonIdentityColors.auroraGradient()
                    : LinearGradient(
                        colors: [
                          dark
                              ? SukoonIdentityColors.onyxStoneHigh
                              : SukoonIdentityColors.ivoryStoneLow,
                          dark
                              ? SukoonIdentityColors.onyxStone
                              : const Color(0xFFE2D7B8),
                        ],
                      ))
                .createShader(rect),
    );
    canvas.save();
    canvas.clipPath(path);
    SukoonSigGrainPainter.paintGrain(
      canvas,
      rect,
      density: 0.3,
      light: value || dark,
      seedValue: 5,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TogglePainter old) =>
      old.value != value || old.dark != dark || old.dir != dir;
}

/// Sculpted slider: the track is a gentle wave (a stem), the filled part
/// is a calm sage trail, and the thumb is a seed in a quiet
/// ring with a leaf. No straight Material line, no plain circle thumb.
class SukoonSigSlider extends StatelessWidget {
  const SukoonSigSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.valueLabel,
  });

  /// 0..1
  final double value;
  final ValueChanged<double>? onChanged;
  final String? label;
  final String? valueLabel;

  void _update(BuildContext context, Offset local, double width) {
    if (onChanged == null) return;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    var t = (local.dx / width).clamp(0.0, 1.0);
    if (rtl) t = 1 - t;
    onChanged!(t);
  }

  @override
  Widget build(BuildContext context) {
    final dark = _dark(context);
    final slider = LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => _update(context, d.localPosition, w),
          onHorizontalDragUpdate: (d) => _update(context, d.localPosition, w),
          child: SizedBox(
            height: 48,
            width: w,
            child: CustomPaint(
              painter: _SliderPainter(
                value.clamp(0, 1),
                dark,
                Directionality.of(context),
              ),
            ),
          ),
        );
      },
    );
    if (label == null) return slider;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label!,
                style: TextStyle(
                  color: _ink(context),
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (valueLabel != null)
              Text(
                valueLabel!,
                style: const TextStyle(
                  color: SukoonIdentityColors.goldDeep,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
          ],
        ),
        slider,
      ],
    );
  }
}

class _SliderPainter extends CustomPainter {
  _SliderPainter(this.value, this.dark, this.dir);
  final double value;
  final bool dark;
  final TextDirection dir;

  Path _wave(Size size, double from, double to) {
    final rtl = dir == TextDirection.rtl;
    final path = Path();
    const steps = 48;
    for (var i = 0; i <= steps; i++) {
      final t = from + (to - from) * i / steps;
      final x = rtl ? size.width * (1 - t) : size.width * t;
      final y = size.height / 2 + math.sin(t * math.pi * 3) * 4.5;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Stem track.
    canvas.drawPath(
      _wave(size, 0, 1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = dark
            ? SukoonIdentityColors.onyxStoneHigh
            : SukoonIdentityColors.ivoryStoneLow,
    );
    // Calm trail fill up to the seed.
    final trailRect = Offset.zero & size;
    canvas.drawPath(
      _wave(size, 0, value),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..shader = SukoonIdentityColors.auroraGradient(
          begin: dir == TextDirection.rtl
              ? Alignment.centerRight
              : Alignment.centerLeft,
        ).createShader(trailRect),
    );
    // Seed thumb with ring + leaf.
    final rtl = dir == TextDirection.rtl;
    final cx = rtl ? size.width * (1 - value) : size.width * value;
    final cy = size.height / 2 + math.sin(value * math.pi * 3) * 4.5;
    final center = Offset(cx.clamp(16, size.width - 16), cy);
    canvas.drawCircle(
      center + const Offset(0, 4),
      15,
      Paint()
        ..color = SukoonIdentityColors.tealDeep.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawCircle(
      center,
      15,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Colors.white, Color(0xFFF1E8CF)],
        ).createShader(Rect.fromCircle(center: center, radius: 15)),
    );
    canvas.drawCircle(
      center,
      15,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..shader = SukoonIdentityColors.auroraGradient().createShader(
          Rect.fromCircle(center: center, radius: 17),
        ),
    );
    // Leaf sprouting from the seed.
    final leaf = Path()
      ..moveTo(center.dx, center.dy - 12)
      ..quadraticBezierTo(
        center.dx + 11,
        center.dy - 22,
        center.dx + 13,
        center.dy - 10,
      )
      ..quadraticBezierTo(
        center.dx + 5,
        center.dy - 8,
        center.dx,
        center.dy - 12,
      )
      ..close();
    canvas.drawPath(leaf, Paint()..color = SukoonIdentityColors.teal);
    final seedRect = Rect.fromCenter(center: center, width: 15, height: 15);
    canvas.drawPath(
      SukoonSigSeed.path(seedRect, dir),
      Paint()..color = SukoonIdentityColors.gold,
    );
    canvas.drawCircle(
      center + const Offset(0, 2),
      2.4,
      Paint()..color = SukoonIdentityColors.mint,
    );
  }

  @override
  bool shouldRepaint(_SliderPainter old) =>
      old.value != value || old.dark != dark || old.dir != dir;
}

/// Petal chip with a seed dot. Selected = calm fill + seed ring;
/// unselected = stone. Never a grey pill.
class SukoonSigChip extends StatelessWidget {
  const SukoonSigChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final SukoonSigIconKind? icon;

  @override
  Widget build(BuildContext context) {
    final dark = _dark(context);
    final fg = selected
        ? Colors.white
        : (dark
              ? SukoonIdentityColors.inkOnOnyx
              : SukoonIdentityColors.tealDeep);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: const Cubic(0.22, 1.25, 0.36, 1),
        child: SukoonSigStone(
          dark: dark,
          scale: 0.52,
          gradient: selected
              ? const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    Color(0xFF0E8A6D),
                    SukoonIdentityColors.teal,
                    SukoonIdentityColors.tealDeep,
                  ],
                )
              : null,
          padding: const EdgeInsetsDirectional.fromSTEB(12, 9, 16, 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SukoonSigSeed(size: 11, ring: selected),
              const SizedBox(width: 8),
              if (icon != null) ...[
                SukoonSigIcon(icon!, size: 17, color: fg),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 14.5,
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

/// Seed-notch input: the label sits *in* the notch bite on the top edge
/// with its seed dot; focus shows the calm edge. Petal field, stone
/// fill, grain — no outlined rectangle, no floating Material label.
class SukoonSigInput extends StatefulWidget {
  const SukoonSigInput({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.icon,
    this.obscureText = false,
    this.onChanged,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final SukoonSigIconKind? icon;
  final bool obscureText;
  final ValueChanged<String>? onChanged;

  @override
  State<SukoonSigInput> createState() => _SukoonSigInputState();
}

class _SukoonSigInputState extends State<SukoonSigInput> {
  final FocusNode _focus = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() => _focused = _focus.hasFocus));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = _dark(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: SukoonSigStone(
            dark: dark,
            scale: 0.78,
            notch: 10,
            seedInNotch: false,
            auroraEdge: _focused,
            padding: const EdgeInsetsDirectional.fromSTEB(18, 13, 18, 11),
            child: Row(
              children: [
                if (widget.icon != null) ...[
                  SukoonSigIcon(
                    widget.icon!,
                    size: 21,
                    color: _focused
                        ? SukoonIdentityColors.goldDeep
                        : _muted(context),
                  ),
                  const SizedBox(width: 11),
                ],
                Expanded(
                  child: Material(
                    type: MaterialType.transparency,
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _focus,
                      obscureText: widget.obscureText,
                      onChanged: widget.onChanged,
                      style: TextStyle(
                        color: _ink(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        filled: false,
                        isDense: true,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        hintText: widget.hint,
                        hintStyle: TextStyle(
                          color: _muted(context),
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_focused) const SukoonSigSeed(size: 12, ring: true),
              ],
            ),
          ),
        ),
        // Label riding the notch, seed-first.
        PositionedDirectional(
          top: 0,
          start: 22,
          child: Container(
            padding: const EdgeInsetsDirectional.fromSTEB(8, 3, 12, 3),
            decoration: BoxDecoration(
              borderRadius: SukoonPetal.resolved(
                Directionality.of(context),
                0.4,
              ),
              gradient: const LinearGradient(
                colors: [
                  SukoonIdentityColors.teal,
                  SukoonIdentityColors.tealDeep,
                ],
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SukoonSigSeed(size: 9),
                const SizedBox(width: 6),
                Text(
                  widget.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Seed checkbox: petal box; checked = teal stone, gold seed + check
/// blooming in. Seed radio: teardrop outline, seed core when chosen.
class SukoonSigCheckbox extends StatelessWidget {
  const SukoonSigCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final dark = _dark(context);
    final box = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: SizedBox(
        width: 34,
        height: 34,
        child: CustomPaint(
          painter: _CheckboxPainter(value, dark, Directionality.of(context)),
        ),
      ),
    );
    if (label == null) return box;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        box,
        const SizedBox(width: 11),
        Flexible(
          child: Text(
            label!,
            style: TextStyle(
              color: _ink(context),
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _CheckboxPainter extends CustomPainter {
  _CheckboxPainter(this.value, this.dark, this.dir);
  final bool value;
  final bool dark;
  final TextDirection dir;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = SukoonPetal.path(rect, dir, scale: 0.42);
    if (value) {
      canvas.drawPath(
        path,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF0E8A6D), SukoonIdentityColors.tealDeep],
          ).createShader(rect),
      );
      final check = Path()
        ..moveTo(size.width * 0.26, size.height * 0.54)
        ..quadraticBezierTo(
          size.width * 0.42,
          size.height * 0.72,
          size.width * 0.47,
          size.height * 0.76,
        )
        ..quadraticBezierTo(
          size.width * 0.62,
          size.height * 0.42,
          size.width * 0.78,
          size.height * 0.26,
        );
      canvas.drawPath(
        check,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round
          ..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(size.width * 0.78, size.height * 0.26),
        3,
        Paint()..color = SukoonIdentityColors.gold,
      );
    } else {
      canvas.drawPath(
        path,
        Paint()
          ..color = dark
              ? SukoonIdentityColors.onyxStone
              : SukoonIdentityColors.ivoryStone,
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..shader = SukoonIdentityColors.auroraGradient().createShader(rect),
      );
      // Ghost seed: where the mark will bloom.
      final seedRect = Rect.fromCenter(
        center: rect.center,
        width: 12,
        height: 12,
      );
      canvas.drawPath(
        SukoonSigSeed.path(seedRect, dir),
        Paint()..color = SukoonIdentityColors.gold.withValues(alpha: 0.35),
      );
    }
  }

  @override
  bool shouldRepaint(_CheckboxPainter old) =>
      old.value != value || old.dark != dark;
}

class SukoonSigRadio<T> extends StatelessWidget {
  const SukoonSigRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.label,
  });

  final T value;
  final T groupValue;
  final ValueChanged<T>? onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    final radio = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onChanged == null ? null : () => onChanged!(value),
      child: SizedBox(
        width: 34,
        height: 34,
        child: CustomPaint(
          painter: _RadioPainter(selected, Directionality.of(context)),
        ),
      ),
    );
    if (label == null) return radio;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        radio,
        const SizedBox(width: 11),
        Flexible(
          child: Text(
            label!,
            style: TextStyle(
              color: _ink(context),
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _RadioPainter extends CustomPainter {
  _RadioPainter(this.selected, this.dir);
  final bool selected;
  final TextDirection dir;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(4);
    final path = SukoonSigSeed.path(rect, dir);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = selected ? 2.2 : 1.6
        ..shader = SukoonIdentityColors.auroraGradient().createShader(rect),
    );
    if (selected) {
      final core = Rect.fromCenter(
        center: Offset(rect.center.dx, rect.center.dy + 2),
        width: 13,
        height: 13,
      );
      canvas.drawPath(
        SukoonSigSeed.path(core, dir),
        Paint()..color = SukoonIdentityColors.gold,
      );
      canvas.drawCircle(
        Offset(rect.center.dx, rect.center.dy + 4),
        2.2,
        Paint()..color = SukoonIdentityColors.mint,
      );
    }
  }

  @override
  bool shouldRepaint(_RadioPainter old) => old.selected != selected;
}

/// Growing-stem progress: a wavy stem fills with sage, a leaf unfurls
/// at the head, and the seed rides the tip. Not a straight bar + dot.
class SukoonSigProgress extends StatelessWidget {
  const SukoonSigProgress({super.key, required this.value, this.label});
  final double value;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final bar = TweenAnimationBuilder<double>(
      tween: Tween(end: value.clamp(0, 1)),
      duration: const Duration(milliseconds: 700),
      curve: const Cubic(0.22, 1.1, 0.36, 1),
      builder: (context, t, _) => SizedBox(
        height: 40,
        child: CustomPaint(
          painter: _ProgressPainter(
            t,
            _dark(context),
            Directionality.of(context),
          ),
          size: Size.infinite,
        ),
      ),
    );
    if (label == null) return bar;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label!,
          style: TextStyle(
            color: _ink(context),
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        bar,
      ],
    );
  }
}

class _ProgressPainter extends CustomPainter {
  _ProgressPainter(this.value, this.dark, this.dir);
  final double value;
  final bool dark;
  final TextDirection dir;

  @override
  void paint(Canvas canvas, Size size) {
    final rtl = dir == TextDirection.rtl;
    Path stem(double to) {
      final path = Path();
      const steps = 56;
      for (var i = 0; i <= steps; i++) {
        final t = to * i / steps;
        final x = rtl ? size.width * (1 - t) : size.width * t;
        final y = size.height * 0.62 + math.sin(t * math.pi * 2.5) * 5;
        i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      return path;
    }

    canvas.drawPath(
      stem(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = dark
            ? SukoonIdentityColors.onyxStoneHigh
            : SukoonIdentityColors.ivoryStoneLow,
    );
    canvas.drawPath(
      stem(value),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..shader = SukoonIdentityColors.auroraGradient(
          begin: rtl ? Alignment.centerRight : Alignment.centerLeft,
        ).createShader(Offset.zero & size),
    );
    // Sprout leaves along the grown stem.
    for (final lt in <double>[0.22, 0.48, 0.74]) {
      if (lt > value) break;
      final x = rtl ? size.width * (1 - lt) : size.width * lt;
      final y = size.height * 0.62 + math.sin(lt * math.pi * 2.5) * 5;
      final leaf = Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(
          x + (rtl ? -11 : 11),
          y - 17,
          x + (rtl ? -16 : 16),
          y - 4,
        )
        ..quadraticBezierTo(x + (rtl ? -5 : 5), y - 1, x, y)
        ..close();
      canvas.drawPath(
        leaf,
        Paint()..color = SukoonIdentityColors.teal.withValues(alpha: 0.85),
      );
    }
    // Seed head.
    final hx = (rtl ? size.width * (1 - value) : size.width * value).clamp(
      14.0,
      size.width - 14,
    );
    final hy = size.height * 0.62 + math.sin(value * math.pi * 2.5) * 5;
    final head = Rect.fromCenter(center: Offset(hx, hy), width: 19, height: 19);
    canvas.drawCircle(
      Offset(hx, hy),
      14,
      Paint()..color = SukoonIdentityColors.gold.withValues(alpha: 0.22),
    );
    canvas.drawPath(
      SukoonSigSeed.path(head, dir),
      Paint()..color = SukoonIdentityColors.gold,
    );
    canvas.drawCircle(
      Offset(hx, hy + 2.5),
      3,
      Paint()..color = SukoonIdentityColors.mint,
    );
  }

  @override
  bool shouldRepaint(_ProgressPainter old) =>
      old.value != value || old.dark != dark;
}

/// Seed Bloom loader v2: five petals open around the seed core in a
/// breathing loop. The loading state itself is branded.
class SukoonSigLoader extends StatefulWidget {
  const SukoonSigLoader({super.key, this.size = 72, this.label});
  final double size;
  final String? label;

  @override
  State<SukoonSigLoader> createState() => _SukoonSigLoaderState();
}

class _SukoonSigLoaderState extends State<SukoonSigLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loader = AnimatedBuilder(
      animation: _c,
      builder: (context, _) => SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(
          painter: _LoaderPainter(
            Curves.easeInOut.transform(_c.value),
            _dark(context),
          ),
        ),
      ),
    );
    if (widget.label == null) return loader;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        loader,
        const SizedBox(height: 10),
        Text(
          widget.label!,
          style: TextStyle(
            color: _muted(context),
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _LoaderPainter extends CustomPainter {
  _LoaderPainter(this.t, this.dark);
  final double t;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxR = size.width / 2;
    for (var i = 0; i < 5; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / 5 + t * 0.35;
      final open = 0.35 + 0.65 * t;
      final tip =
          center +
          Offset(math.cos(angle), math.sin(angle)) * maxR * 0.80 * open;
      final side =
          Offset(-math.sin(angle), math.cos(angle)) * maxR * 0.46 * open;
      final petal = Path()
        ..moveTo(center.dx, center.dy)
        ..quadraticBezierTo(
          center.dx + side.dx,
          center.dy + side.dy,
          tip.dx,
          tip.dy,
        )
        ..quadraticBezierTo(
          center.dx - side.dx,
          center.dy - side.dy,
          center.dx,
          center.dy,
        )
        ..close();
      final color = Color.lerp(
        SukoonIdentityColors.teal,
        SukoonIdentityColors.mint,
        i / 4,
      )!;
      canvas.drawPath(
        petal,
        Paint()..color = color.withValues(alpha: 0.55 + 0.4 * t),
      );
      canvas.drawPath(
        petal,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = SukoonIdentityColors.gold.withValues(alpha: 0.55),
      );
    }
    final core = Rect.fromCenter(
      center: center,
      width: maxR * 0.52,
      height: maxR * 0.52,
    );
    canvas.drawPath(
      SukoonSigSeed.path(core, TextDirection.rtl),
      Paint()..color = SukoonIdentityColors.gold,
    );
    canvas.drawCircle(
      center + const Offset(0, 3),
      maxR * 0.09,
      Paint()..color = SukoonIdentityColors.mint,
    );
  }

  @override
  bool shouldRepaint(_LoaderPainter old) => old.t != t;
}
