// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Glass v15 — completeness components.
///
/// The pieces v14 was missing, all built on [SukoonGlassRefraction] so
/// they inherit edge refraction, contrast tokens, blur budget and
/// accessibility resolution: search field, segmented control, progress
/// (linear + ring), avatar, list tile, badge, divider, FAB, bottom-sheet
/// content, alert-dialog content, date chip and stepper.
///
/// Arabic RTL first, calm sage/olive/gold, petal corner + gold seed,
/// no glow anywhere.
library;

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../icons.dart';
import '../../theme.dart';
import 'sukoon_glass_refraction.dart';
import 'sukoon_glass_tokens.dart';

bool _dark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

Duration _motion(BuildContext context, int ms) =>
    (MediaQuery.maybeOf(context)?.disableAnimations ?? false)
    ? Duration.zero
    : Duration(milliseconds: ms);

Color _ink(BuildContext context) => sukoonGlassStrongInk(_dark(context));
Color _muted(BuildContext context) => sukoonGlassStrongMutedInk(_dark(context));

// ---------------------------------------------------------------------------
// Search field
// ---------------------------------------------------------------------------

/// Glass search field with a clear button that appears once text exists.
class SukoonGlassSearchField extends StatefulWidget {
  const SukoonGlassSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.hint = 'ابحث…',
    this.onChanged,
    this.onSubmitted,
    this.tokens,
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final SukoonGlassTokens? tokens;
  final bool autofocus;

  @override
  State<SukoonGlassSearchField> createState() => _SukoonGlassSearchFieldState();
}

class _SukoonGlassSearchFieldState extends State<SukoonGlassSearchField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  bool _focused = false;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onText);
    _focus.addListener(_onFocus);
  }

  void _onText() {
    if (mounted) setState(() {});
  }

  void _onFocus() {
    if (mounted) setState(() => _focused = _focus.hasFocus);
  }

  @override
  void dispose() {
    _controller.removeListener(_onText);
    _focus.removeListener(_onFocus);
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = _dark(context);
    final bool hasText = _controller.text.isNotEmpty;
    return Semantics(
      container: true,
      textField: true,
      label: widget.hint,
      child: SukoonGlassRefraction(
        tokens: widget.tokens,
        radius: 99,
        padding: const EdgeInsetsDirectional.fromSTEB(18, 4, 8, 4),
        child: Row(
          children: <Widget>[
            Icon(
              Icons.search_rounded,
              size: 21,
              color: _focused
                  ? (dark ? SukoonGlassColors.sageSoft : SukoonGlassColors.sage)
                  : _muted(context),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Stack(
                alignment: AlignmentDirectional.centerStart,
                children: <Widget>[
                  if (!hasText)
                    IgnorePointer(
                      child: Text(
                        widget.hint,
                        style: TextStyle(
                          fontSize: 15.5,
                          color: _muted(context),
                        ),
                      ),
                    ),
                  EditableText(
                    controller: _controller,
                    focusNode: _focus,
                    autofocus: widget.autofocus,
                    style: TextStyle(
                      fontSize: 15.5,
                      height: 1.4,
                      color: _ink(context),
                    ),
                    cursorColor: dark
                        ? SukoonGlassColors.sageSoft
                        : SukoonGlassColors.sage,
                    backgroundCursorColor: Colors.transparent,
                    selectionColor: SukoonGlassColors.sage.withValues(
                      alpha: 0.3,
                    ),
                    textInputAction: TextInputAction.search,
                    onChanged: widget.onChanged,
                    onSubmitted: widget.onSubmitted,
                  ),
                ],
              ),
            ),
            if (hasText)
              Semantics(
                container: true,
                button: true,
                label: 'مسح البحث',
                child: GestureDetector(
                  onTap: () {
                    _controller.clear();
                    widget.onChanged?.call('');
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: _ink(context).withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 17,
                      color: _muted(context),
                    ),
                  ),
                ),
              )
            else
              const Padding(
                padding: EdgeInsetsDirectional.only(end: 8),
                child: SukoonGlassSeed(size: 7),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Segmented control
// ---------------------------------------------------------------------------

/// One segment of a [SukoonGlassSegmented].
@immutable
class SukoonGlassSegment<T> {
  const SukoonGlassSegment({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final IconData? icon;
}

/// Glass segmented control with a sliding sage thumb (RTL-aware).
class SukoonGlassSegmented<T> extends StatelessWidget {
  const SukoonGlassSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.tokens,
  });

  final List<SukoonGlassSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;
  final SukoonGlassTokens? tokens;

  @override
  Widget build(BuildContext context) {
    final bool dark = _dark(context);
    final int index = math.max(
      0,
      segments.indexWhere((SukoonGlassSegment<T> s) => s.value == selected),
    );
    return SukoonGlassRefraction(
      tokens: tokens,
      radius: 99,
      padding: const EdgeInsets.all(4),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double segW = constraints.maxWidth / segments.length;
          return SizedBox(
            height: 42,
            child: Stack(
              children: <Widget>[
                AnimatedPositionedDirectional(
                  duration: _motion(context, 320),
                  curve: Curves.easeOutCubic,
                  start: segW * index,
                  top: 0,
                  bottom: 0,
                  width: segW,
                  child: Container(
                    decoration: BoxDecoration(
                      color: dark
                          ? SukoonGlassColors.sageSoft.withValues(alpha: 0.9)
                          : SukoonGlassColors.sage,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                Row(
                  children: <Widget>[
                    for (final SukoonGlassSegment<T> s in segments)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: s.value == selected,
                          label: s.label,
                          child: GestureDetector(
                            onTap: () => onChanged(s.value),
                            behavior: HitTestBehavior.opaque,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                if (s.icon != null) ...<Widget>[
                                  Icon(
                                    s.icon,
                                    size: 17,
                                    color: s.value == selected
                                        ? (dark
                                              ? SukoonGlassContrast.inkStrong
                                              : Colors.white)
                                        : _muted(context),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Flexible(
                                  child: Text(
                                    s.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: s.value == selected
                                          ? (dark
                                                ? SukoonGlassContrast.inkStrong
                                                : Colors.white)
                                          : _muted(context),
                                    ),
                                  ),
                                ),
                              ],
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
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Progress (linear + ring)
// ---------------------------------------------------------------------------

/// Glass progress: linear bar by default, ring via [SukoonGlassProgress.ring].
/// A null [value] is indeterminate (calm travelling seed segment / arc).
class SukoonGlassProgress extends StatelessWidget {
  const SukoonGlassProgress({
    super.key,
    this.value,
    this.height = 8,
    this.color,
    this.label,
  }) : ring = false,
       size = 56;

  const SukoonGlassProgress.ring({
    super.key,
    this.value,
    this.size = 56,
    this.color,
    this.label,
  }) : ring = true,
       height = 8;

  /// 0–1, or null for indeterminate.
  final double? value;
  final bool ring;
  final double height;
  final double size;
  final Color? color;

  /// Centre label for the ring / semantics label for the bar.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final bool dark = _dark(context);
    final Color c =
        color ?? (dark ? SukoonGlassColors.sageSoft : SukoonGlassColors.sage);
    final String pct = value == null
        ? 'جارٍ التحميل'
        : '${(value!.clamp(0.0, 1.0) * 100).round()}٪';
    if (ring) {
      return Semantics(
        label: label ?? pct,
        value: pct,
        child: SizedBox(
          width: size,
          height: size,
          child: _ProgressRing(
            value: value,
            color: c,
            dark: dark,
            label: label,
          ),
        ),
      );
    }
    return Semantics(
      label: label ?? pct,
      value: pct,
      child: _ProgressBar(value: value, color: c, dark: dark, height: height),
    );
  }
}

class _ProgressBar extends StatefulWidget {
  const _ProgressBar({
    required this.value,
    required this.color,
    required this.dark,
    required this.height,
  });

  final double? value;
  final Color color;
  final bool dark;
  final double height;

  @override
  State<_ProgressBar> createState() => _ProgressBarState();
}

class _ProgressBarState extends State<_ProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_ProgressBar old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final bool reduced =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (widget.value == null && !reduced) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: Container(
                color: _ink(context)
                    .withValues(alpha: widget.dark ? 0.18 : 0.10),
              ),
            ),
            if (widget.value != null)
              Positioned.fill(
                child: AnimatedFractionallySizedBox(
                  duration: _motion(context, 420),
                  curve: Curves.easeOutCubic,
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: widget.value!.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: widget.color,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              )
            else
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (BuildContext context, Widget? child) {
                    final double t = Curves.easeInOut.transform(_c.value);
                    return FractionallySizedBox(
                      alignment: AlignmentDirectional(-1 + 2 * t, 0),
                      widthFactor: 0.32,
                      child: Container(
                        decoration: BoxDecoration(
                          color: widget.color,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProgressRing extends StatefulWidget {
  const _ProgressRing({
    required this.value,
    required this.color,
    required this.dark,
    this.label,
  });

  final double? value;
  final Color color;
  final bool dark;
  final String? label;

  @override
  State<_ProgressRing> createState() => _ProgressRingState();
}

class _ProgressRingState extends State<_ProgressRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduced =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (widget.value == null && !reduced) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (BuildContext context, Widget? child) => CustomPaint(
        painter: _RingPainter(
          value: widget.value,
          turns: _c.value,
          color: widget.color,
          track: _ink(context).withValues(alpha: widget.dark ? 0.18 : 0.10),
        ),
        child: Center(
          child: widget.label != null
              ? Text(
                  widget.label!,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _ink(context),
                  ),
                )
              : const SukoonGlassSeed(size: 7),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.value,
    required this.turns,
    required this.color,
    required this.track,
  });

  final double? value;
  final double turns;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = (Offset.zero & size).deflate(4);
    final Paint trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = track;
    final Paint arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);
    if (value != null) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * value!.clamp(0.0, 1.0),
        false,
        arcPaint,
      );
    } else {
      canvas.drawArc(rect, turns * math.pi * 2, math.pi * 0.8, false, arcPaint);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.turns != turns || old.color != color;
}

// ---------------------------------------------------------------------------
// Avatar
// ---------------------------------------------------------------------------

/// Petal-cornered glass avatar: image, initials or icon, optional
/// presence dot and gold seed.
class SukoonGlassAvatar extends StatelessWidget {
  const SukoonGlassAvatar({
    super.key,
    this.label,
    this.icon,
    this.image,
    this.size = 48,
    this.presence,
    this.seedDot = false,
    this.onTap,
  });

  /// Initials / short label.
  final String? label;
  final IconData? icon;
  final ImageProvider<Object>? image;
  final double size;

  /// Presence dot colour (null = no dot).
  final Color? presence;
  final bool seedDot;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool dark = _dark(context);
    final BorderRadius br = sukoonGlassPetalRadius(
      size * 0.36,
      Directionality.of(context),
    );
    Widget avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: br,
        color: dark
            ? SukoonGlassColors.sage.withValues(alpha: 0.85)
            : SukoonGlassColors.sage,
        image: image == null
            ? null
            : DecorationImage(image: image!, fit: BoxFit.cover),
        border: Border.all(
          color: Colors.white.withValues(alpha: dark ? 0.28 : 0.7),
          width: 0.9,
        ),
      ),
      alignment: Alignment.center,
      child: image != null
          ? null
          : label != null
          ? Text(
              label!,
              style: TextStyle(
                fontSize: size * 0.36,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            )
          : Icon(
              icon ?? Icons.person_rounded,
              size: size * 0.52,
              color: Colors.white,
            ),
    );
    if (presence != null || seedDot) {
      avatar = Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          avatar,
          PositionedDirectional(
            bottom: -1,
            end: -1,
            child: presence != null
                ? Container(
                    width: size * 0.26,
                    height: size * 0.26,
                    decoration: BoxDecoration(
                      color: presence,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: dark
                            ? SukoonGlassContrast.layer(true, 1)
                            : Colors.white,
                        width: 2,
                      ),
                    ),
                  )
                : const SukoonGlassSeed(size: 8),
          ),
        ],
      );
    }
    if (onTap == null) return Semantics(label: label, child: avatar);
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: avatar,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// List tile
// ---------------------------------------------------------------------------

/// Glass list row: leading, title/subtitle, trailing, chevron (RTL-aware).
class SukoonGlassListTile extends StatelessWidget {
  const SukoonGlassListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.icon,
    this.trailing,
    this.trailingText,
    this.onTap,
    this.showChevron = true,
    this.tokens,
    this.depthLevel = 1,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final IconData? icon;
  final Widget? trailing;
  final String? trailingText;
  final VoidCallback? onTap;
  final bool showChevron;
  final SukoonGlassTokens? tokens;
  final int depthLevel;

  @override
  Widget build(BuildContext context) {
    final bool dark = _dark(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return SukoonGlassRefraction(
      tokens: tokens,
      radius: 22,
      petal: true,
      depthLevel: depthLevel,
      onTap: onTap,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 13, 14, 13),
      child: Row(
        children: <Widget>[
          if (leading != null) ...<Widget>[
            leading!,
            const SizedBox(width: 13),
          ] else if (icon != null) ...<Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: dark
                    ? SukoonGlassColors.sageSoft.withValues(alpha: 0.22)
                    : SukoonGlassColors.sage.withValues(alpha: 0.14),
                borderRadius: sukoonGlassPetalRadius(
                  14,
                  Directionality.of(context),
                ),
              ),
              child: Icon(
                icon,
                size: 20,
                color: dark
                    ? SukoonGlassColors.sageSoft
                    : SukoonGlassColors.sage,
              ),
            ),
            const SizedBox(width: 13),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                    color: _ink(context),
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: _muted(context),
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: 10),
            trailing!,
          ] else if (trailingText != null) ...<Widget>[
            const SizedBox(width: 10),
            Text(
              trailingText!,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: _muted(context),
              ),
            ),
          ],
          if (showChevron && onTap != null) ...<Widget>[
            const SizedBox(width: 6),
            Icon(
              rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
              size: 20,
              color: _muted(context),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Badge
// ---------------------------------------------------------------------------

/// Small matte badge. With [child] it overlays the top-end corner;
/// [count] renders «99+» style overflow; neither = a seed dot.
class SukoonGlassBadge extends StatelessWidget {
  const SukoonGlassBadge({
    super.key,
    this.child,
    this.label,
    this.count,
    this.color,
  });

  final Widget? child;
  final String? label;
  final int? count;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final String? text =
        label ?? (count == null ? null : (count! > 99 ? '99+' : '$count'));
    final Widget badge = text == null
        ? const SukoonGlassSeed(size: 9)
        : Container(
            constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: color ?? SukoonGlassColors.sage,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.65),
                width: 0.8,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                height: 1.2,
                color: Colors.white,
              ),
            ),
          );
    if (child == null) {
      return Semantics(label: text, child: badge);
    }
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        child!,
        PositionedDirectional(top: -7, end: -7, child: badge),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Divider
// ---------------------------------------------------------------------------

/// Hairline glass divider, optionally with a centred label and seed.
class SukoonGlassDivider extends StatelessWidget {
  const SukoonGlassDivider({super.key, this.label, this.indent = 0});

  final String? label;
  final double indent;

  @override
  Widget build(BuildContext context) {
    final Color line = _ink(context)
        .withValues(alpha: _dark(context) ? 0.2 : 0.14);
    Widget rule() => Expanded(child: Container(height: 0.8, color: line));
    if (label == null) {
      return Padding(
        padding: EdgeInsetsDirectional.only(start: indent),
        child: Container(height: 0.8, color: line),
      );
    }
    return Row(
      children: <Widget>[
        rule(),
        const SizedBox(width: 10),
        const SukoonGlassSeed(size: 6),
        const SizedBox(width: 8),
        Text(
          label!,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: _muted(context),
          ),
        ),
        const SizedBox(width: 10),
        rule(),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// FAB
// ---------------------------------------------------------------------------

/// Glass floating action button; [label] makes it extended.
class SukoonGlassFab extends StatelessWidget {
  const SukoonGlassFab({
    super.key,
    required this.icon,
    this.label,
    this.onPressed,
    this.primary = true,
    this.semanticLabel,
  });

  final IconData icon;
  final String? label;
  final VoidCallback? onPressed;

  /// Matte sage fill (true) or frosted glass (false).
  final bool primary;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final bool dark = _dark(context);
    final Color fg = primary
        ? Colors.white
        : (dark ? SukoonGlassColors.sageSoft : SukoonGlassColors.sage);
    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 23, color: fg),
        if (label != null) ...<Widget>[
          const SizedBox(width: 9),
          Text(
            label!,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
          const SizedBox(width: 9),
          const SukoonGlassSeed(size: 7),
        ],
      ],
    );
    final Widget fab = primary
        ? Container(
            height: 58,
            padding: EdgeInsets.symmetric(horizontal: label == null ? 17 : 20),
            decoration: BoxDecoration(
              color: SukoonGlassColors.sage,
              borderRadius: sukoonGlassPetalRadius(
                20,
                Directionality.of(context),
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.35),
                width: 0.9,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: const Color(0xFF1E241E).withValues(alpha: 0.2),
                  blurRadius: 18,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: content,
          )
        : SukoonGlassRefraction(
            radius: 20,
            petal: true,
            padding: EdgeInsets.symmetric(
              horizontal: label == null ? 17 : 20,
              vertical: 17,
            ),
            child: content,
          );
    return Semantics(
      button: true,
      label: semanticLabel ?? label,
      child: GestureDetector(
        onTap: onPressed,
        behavior: HitTestBehavior.opaque,
        child: Opacity(opacity: onPressed == null ? 0.45 : 1, child: fab),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom-sheet & alert-dialog content
// ---------------------------------------------------------------------------

/// Glass bottom-sheet *content*: drag handle, title, body, actions.
/// Present with [SukoonGlassBottomSheetContent.show] or embed directly.
class SukoonGlassBottomSheetContent extends StatelessWidget {
  const SukoonGlassBottomSheetContent({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.actions = const <Widget>[],
    this.tokens,
    this.showHandle = true,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final List<Widget> actions;
  final SukoonGlassTokens? tokens;
  final bool showHandle;

  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    String? title,
    String? subtitle,
    List<Widget> actions = const <Widget>[],
    SukoonGlassTokens? tokens,
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'إغلاق',
      barrierColor: const Color(0xFF101208).withValues(alpha: 0.32),
      transitionDuration: _motion(context, 340),
      pageBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondary,
          ) => Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: SukoonGlassBottomSheetContent(
                title: title,
                subtitle: subtitle,
                actions: actions,
                tokens: tokens,
                child: child,
              ),
            ),
          ),
      transitionBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondary,
            Widget child,
          ) => SlideTransition(
            position:
                Tween<Offset>(
                  begin: const Offset(0, 0.12),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: FadeTransition(opacity: animation, child: child),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: title ?? 'ورقة زجاجية',
      child: SukoonGlassRefraction(
        tokens: tokens,
        radius: 32,
        petal: true,
        depthLevel: 2,
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (showHandle)
              Center(
                child: Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: _ink(context).withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            if (title != null) ...<Widget>[
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      title!,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                        color: _ink(context),
                      ),
                    ),
                  ),
                  const SukoonGlassSeed(size: 8),
                ],
              ),
            ],
            if (subtitle != null) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: _muted(context),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Flexible(child: child),
            if (actions.isNotEmpty) ...<Widget>[
              const SizedBox(height: 20),
              Row(
                children: <Widget>[
                  for (int i = 0; i < actions.length; i++) ...<Widget>[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(child: actions[i]),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Glass alert-dialog *content*: icon tile, title, message and built-in
/// confirm/cancel actions (or custom [actions]). Present with
/// [SukoonGlassAlertDialogContent.show]; resolves true/false/null.
class SukoonGlassAlertDialogContent extends StatelessWidget {
  const SukoonGlassAlertDialogContent({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.confirmLabel = 'تأكيد',
    this.cancelLabel = 'إلغاء',
    this.onConfirm,
    this.onCancel,
    this.destructive = false,
    this.actions,
    this.tokens,
  });

  final String title;
  final String? message;
  final IconData? icon;
  final String confirmLabel;
  final String cancelLabel;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  /// Confirm button becomes calm clay instead of sage.
  final bool destructive;
  final List<Widget>? actions;
  final SukoonGlassTokens? tokens;

  static Future<bool?> show(
    BuildContext context, {
    required String title,
    String? message,
    IconData? icon,
    String confirmLabel = 'تأكيد',
    String cancelLabel = 'إلغاء',
    bool destructive = false,
  }) {
    return showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'إغلاق',
      barrierColor: const Color(0xFF101208).withValues(alpha: 0.32),
      transitionDuration: _motion(context, 280),
      pageBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondary,
          ) => Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: SukoonGlassAlertDialogContent(
                title: title,
                message: message,
                icon: icon,
                confirmLabel: confirmLabel,
                cancelLabel: cancelLabel,
                destructive: destructive,
                onConfirm: () => Navigator.of(context).pop(true),
                onCancel: () => Navigator.of(context).pop(false),
              ),
            ),
          ),
      transitionBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondary,
            Widget child,
          ) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
              child: child,
            ),
          ),
    );
  }

  Widget _actionButton(
    BuildContext context, {
    required String label,
    required bool primary,
    VoidCallback? onPressed,
  }) {
    final bool dark = _dark(context);
    final Color fill = destructive
        ? const Color(0xFF9A4A3C)
        : SukoonGlassColors.sage;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onPressed,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: primary
                ? fill
                : _ink(context).withValues(alpha: dark ? 0.14 : 0.07),
            borderRadius: sukoonGlassPetalRadius(
              16,
              Directionality.of(context),
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: primary ? 0.3 : 0.5),
              width: 0.8,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: primary ? Colors.white : _ink(context),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = _dark(context);
    return Semantics(
      label: title,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SukoonGlassRefraction(
          tokens: tokens,
          radius: 30,
          petal: true,
          seedDot: true,
          depthLevel: 2,
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: destructive
                          ? const Color(0xFF9A4A3C).withValues(alpha: 0.16)
                          : (dark
                                ? SukoonGlassColors.sageSoft.withValues(
                                    alpha: 0.22,
                                  )
                                : SukoonGlassColors.sage.withValues(
                                    alpha: 0.14,
                                  )),
                      borderRadius: sukoonGlassPetalRadius(
                        16,
                        Directionality.of(context),
                      ),
                    ),
                    child: Icon(
                      icon,
                      size: 23,
                      color: destructive
                          ? const Color(0xFFB06A58)
                          : (dark
                                ? SukoonGlassColors.sageSoft
                                : SukoonGlassColors.sage),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                title,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                  color: _ink(context),
                ),
              ),
              if (message != null) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  message!,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.55,
                    color: _muted(context),
                  ),
                ),
              ],
              const SizedBox(height: 22),
              if (actions != null)
                Row(
                  children: <Widget>[
                    for (int i = 0; i < actions!.length; i++) ...<Widget>[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(child: actions![i]),
                    ],
                  ],
                )
              else
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _actionButton(
                        context,
                        label: cancelLabel,
                        primary: false,
                        onPressed: onCancel,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _actionButton(
                        context,
                        label: confirmLabel,
                        primary: true,
                        onPressed: onConfirm,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Date chip
// ---------------------------------------------------------------------------

/// Glass date chip: weekday over day number, sage when selected.
class SukoonGlassDateChip extends StatelessWidget {
  const SukoonGlassDateChip({
    super.key,
    required this.weekday,
    required this.day,
    this.selected = false,
    this.isToday = false,
    this.onTap,
  });

  /// Builds from a [DateTime] with Arabic weekday names.
  factory SukoonGlassDateChip.fromDate(
    DateTime date, {
    Key? key,
    bool selected = false,
    bool isToday = false,
    VoidCallback? onTap,
  }) {
    const List<String> weekdays = <String>[
      'الإثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ];
    return SukoonGlassDateChip(
      key: key,
      weekday: weekdays[date.weekday - 1],
      day: '${date.day}',
      selected: selected,
      isToday: isToday,
      onTap: onTap,
    );
  }

  final String weekday;
  final String day;
  final bool selected;
  final bool isToday;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool dark = _dark(context);
    final Widget chip = selected
        ? Container(
            width: 58,
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: SukoonGlassColors.sage,
              borderRadius: sukoonGlassPetalRadius(
                19,
                Directionality.of(context),
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.35),
                width: 0.9,
              ),
            ),
            child: _labels(Colors.white, Colors.white.withValues(alpha: 0.8)),
          )
        : SukoonGlassRefraction(
            radius: 19,
            petal: true,
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: SizedBox(
              width: 58,
              child: _labels(_ink(context), _muted(context)),
            ),
          );
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: '$weekday $day',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            chip,
            if (isToday && !selected)
              PositionedDirectional(
                top: -3,
                end: -3,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: dark
                        ? SukoonGlassColors.goldSoft
                        : SukoonGlassColors.gold,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.6),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _labels(Color dayColor, Color weekdayColor) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          weekday,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: weekdayColor,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          day,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            height: 1.1,
            color: dayColor,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Stepper
// ---------------------------------------------------------------------------

/// Glass stepper: − value + with calm bounds handling.
class SukoonGlassStepper extends StatelessWidget {
  const SukoonGlassStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 99,
    this.step = 1,
    this.format,
    this.tokens,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final int step;
  final String Function(int value)? format;
  final SukoonGlassTokens? tokens;

  Widget _button(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool enabled,
    required VoidCallback onPressed,
  }) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: enabled ? onPressed : null,
        behavior: HitTestBehavior.opaque,
        child: Opacity(
          opacity: enabled ? 1 : 0.35,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _dark(context)
                  ? SukoonGlassColors.sageSoft.withValues(alpha: 0.2)
                  : SukoonGlassColors.sage.withValues(alpha: 0.13),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 20,
              color: _dark(context)
                  ? SukoonGlassColors.sageSoft
                  : SukoonGlassColors.sage,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SukoonGlassRefraction(
      tokens: tokens,
      radius: 99,
      padding: const EdgeInsets.all(5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _button(
            context,
            icon: Icons.remove_rounded,
            label: 'إنقاص',
            enabled: value > min,
            onPressed: () => onChanged(math.max(min, value - step)),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 52),
            child: Text(
              format?.call(value) ?? '$value',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _ink(context),
              ),
            ),
          ),
          _button(
            context,
            icon: Icons.add_rounded,
            label: 'زيادة',
            enabled: value < max,
            onPressed: () => onChanged(math.min(max, value + step)),
          ),
        ],
      ),
    );
  }
}

// Short aliases matching the v15 completeness list.
typedef GlassSearchField = SukoonGlassSearchField;
typedef GlassSegmented<T> = SukoonGlassSegmented<T>;
typedef GlassProgress = SukoonGlassProgress;
typedef GlassAvatar = SukoonGlassAvatar;
typedef GlassListTile = SukoonGlassListTile;
typedef GlassBadge = SukoonGlassBadge;
typedef GlassDivider = SukoonGlassDivider;
typedef GlassFab = SukoonGlassFab;
typedef GlassBottomSheetContent = SukoonGlassBottomSheetContent;
typedef GlassAlertDialogContent = SukoonGlassAlertDialogContent;
typedef GlassDateChip = SukoonGlassDateChip;
typedef GlassStepper = SukoonGlassStepper;
