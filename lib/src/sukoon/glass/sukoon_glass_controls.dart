// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Glass Island (v14) controls: button, droplet toggle, leaf slider,
/// glass input, chip and dock. Calm sage/olive/gold on frosted glass,
/// iPhone spacing, Arabic RTL first, no glow anywhere.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../theme.dart';
import 'sukoon_glass_surface.dart';
import 'sukoon_glass_tokens.dart';

bool _dark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

Duration _motion(BuildContext context, int ms) =>
    (MediaQuery.maybeOf(context)?.disableAnimations ?? false)
    ? Duration.zero
    : Duration(milliseconds: ms);

/// Glass button. [primary] is a matte sage fill with the gold seed;
/// otherwise frosted glass. Pressing settles it down a touch — no glow.
class SukoonGlassButton extends StatefulWidget {
  const SukoonGlassButton({
    super.key,
    required this.label,
    this.onPressed,

    /// Legacy alias for [onPressed] (pre-v14 API).
    this.onTap,
    this.icon,
    this.primary = false,
    this.height = 56,
    this.tokens,
  });

  final String label;
  final VoidCallback? onPressed;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool primary;
  final double height;
  final SukoonGlassTokens? tokens;

  @override
  State<SukoonGlassButton> createState() => _SukoonGlassButtonState();
}

class _SukoonGlassButtonState extends State<SukoonGlassButton> {
  bool _down = false;

  VoidCallback? get _handler => widget.onPressed ?? widget.onTap;

  @override
  Widget build(BuildContext context) {
    final bool dark = _dark(context);
    final bool enabled = _handler != null;
    final Color fg = widget.primary
        ? Colors.white
        : sukoonGlassInk(dark).withValues(alpha: enabled ? 1 : 0.4);
    final Widget content = SizedBox(
      height: widget.height,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (widget.primary && widget.icon == null) ...<Widget>[
            const SukoonGlassSeed(size: 7),
            const SizedBox(width: 9),
          ],
          if (widget.icon != null) ...<Widget>[
            Icon(widget.icon, size: 20, color: fg),
            const SizedBox(width: 9),
          ],
          Flexible(
            child: Text(
              widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                height: 1.3,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
    final Widget body = widget.primary
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: SukoonGlassColors.sage.withValues(
                alpha: enabled ? 1 : 0.45,
              ),
              borderRadius: sukoonGlassPetalRadius(
                20,
                Directionality.of(context),
              ),
            ),
            child: content,
          )
        : SukoonGlassSurface(
            tokens: widget.tokens,
            radius: 20,
            petal: true,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: content,
          );
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: GestureDetector(
        onTap: _handler,
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTapCancel: enabled ? () => setState(() => _down = false) : null,
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: _down ? 0.975 : 1,
          duration: _motion(context, 140),
          curve: Curves.easeOutCubic,
          child: body,
        ),
      ),
    );
  }
}

/// Droplet toggle: a sage track, a white droplet thumb carrying the seed.
/// In RTL "on" settles to the start side, mirroring reading direction.
class SukoonGlassToggle extends StatelessWidget {
  const SukoonGlassToggle({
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
    final bool dark = _dark(context);
    final bool enabled = onChanged != null;
    final Widget track = AnimatedContainer(
      duration: _motion(context, 260),
      curve: Curves.easeOutCubic,
      width: 56,
      height: 33,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: value
            ? SukoonGlassColors.sage.withValues(alpha: enabled ? 1 : 0.5)
            : sukoonGlassInk(dark).withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(99),
      ),
      child: AnimatedAlign(
        duration: _motion(context, 260),
        curve: Curves.easeOutCubic,
        alignment: value
            ? AlignmentDirectional.centerStart
            : AlignmentDirectional.centerEnd,
        child: Container(
          width: 27,
          height: 27,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: sukoonGlassPetalRadius(
              14,
              Directionality.of(context),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF1E241E).withValues(alpha: 0.14),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: SukoonGlassSeed(
              size: 7,
              color: value
                  ? SukoonGlassColors.gold
                  : SukoonGlassColors.sage.withValues(alpha: 0.55),
            ),
          ),
        ),
      ),
    );
    final Widget row = label == null
        ? track
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Flexible(
                child: Text(
                  label!,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                    color: sukoonGlassInk(dark),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              track,
            ],
          );
    return Semantics(
      toggled: value,
      enabled: enabled,
      label: label ?? 'مفتاح',
      child: GestureDetector(
        onTap: enabled ? () => onChanged!(!value) : null,
        behavior: HitTestBehavior.opaque,
        child: row,
      ),
    );
  }
}

/// Leaf slider: calm sage fill, white leaf thumb with a seed vein.
/// Dragging respects RTL (value grows from the start side).
class SukoonGlassSlider extends StatelessWidget {
  const SukoonGlassSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.label,
    this.divisions,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final String? label;
  final int? divisions;

  double get _fraction =>
      max == min ? 0 : ((value - min) / (max - min)).clamp(0.0, 1.0);

  void _setFromPosition(BuildContext context, Offset local, double width) {
    if (onChanged == null || width <= 0) return;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    double f = (local.dx / width).clamp(0.0, 1.0);
    if (rtl) f = 1 - f;
    double v = min + f * (max - min);
    if (divisions != null && divisions! > 0) {
      final double step = (max - min) / divisions!;
      v = min + ((v - min) / step).round() * step;
    }
    onChanged!(v.clamp(min, max));
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = _dark(context);
    final bool enabled = onChanged != null;
    final double f = _fraction;
    final Widget slider = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        return Semantics(
          slider: true,
          enabled: enabled,
          label: label ?? 'منزلق',
          value: '${(f * 100).round()}٪',
          increasedValue: '${((f + 0.05).clamp(0.0, 1.0) * 100).round()}٪',
          decreasedValue: '${((f - 0.05).clamp(0.0, 1.0) * 100).round()}٪',
          onIncrease: enabled
              ? () => onChanged!((value + (max - min) * 0.05).clamp(min, max))
              : null,
          onDecrease: enabled
              ? () => onChanged!((value - (max - min) * 0.05).clamp(min, max))
              : null,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (TapDownDetails d) =>
                _setFromPosition(context, d.localPosition, width),
            onHorizontalDragUpdate: (DragUpdateDetails d) =>
                _setFromPosition(context, d.localPosition, width),
            child: SizedBox(
              height: 36,
              child: Stack(
                alignment: AlignmentDirectional.centerStart,
                children: <Widget>[
                  Container(
                    height: 7,
                    decoration: BoxDecoration(
                      color: sukoonGlassInk(dark).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: f == 0 ? 0.001 : f,
                    child: Container(
                      height: 7,
                      decoration: BoxDecoration(
                        color: SukoonGlassColors.sage.withValues(
                          alpha: enabled ? 1 : 0.45,
                        ),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional((f * 2 - 1), 0),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: sukoonGlassPetalRadius(
                          15,
                          Directionality.of(context),
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: const Color(0xFF1E241E)
                                .withValues(alpha: 0.16),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Center(child: SukoonGlassSeed(size: 8)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (label == null) return slider;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label!,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            height: 1.4,
            color: sukoonGlassMutedInk(dark),
          ),
        ),
        const SizedBox(height: 6),
        slider,
      ],
    );
  }
}

/// Frosted glass text input with an optional label above and leading icon.
class SukoonGlassInput extends StatefulWidget {
  const SukoonGlassInput({
    super.key,
    this.controller,
    this.hint,
    this.label,
    this.icon,
    this.onChanged,
    this.onSubmitted,
    this.obscureText = false,
    this.keyboardType,
    this.tokens,
  });

  final TextEditingController? controller;
  final String? hint;
  final String? label;
  final IconData? icon;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool obscureText;
  final TextInputType? keyboardType;
  final SukoonGlassTokens? tokens;

  @override
  State<SukoonGlassInput> createState() => _SukoonGlassInputState();
}

class _SukoonGlassInputState extends State<SukoonGlassInput> {
  TextEditingController? _own;
  final FocusNode _focus = FocusNode();
  bool _focused = false;

  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (mounted) setState(() => _focused = _focus.hasFocus);
    });
    _controller.addListener(_onText);
  }

  @override
  void didUpdateWidget(SukoonGlassInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _own)?.removeListener(_onText);
      _controller.addListener(_onText);
    }
  }

  void _onText() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onText);
    _own?.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = _dark(context);
    final Color ink = sukoonGlassInk(dark);
    final TextStyle style = TextStyle(
      fontSize: 15.5,
      height: 1.45,
      color: ink,
      fontFamily: 'packages/sukoon_ui/SukoonArabic',
      fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonSans'],
    );
    final Widget field = SukoonGlassSurface(
      tokens: widget.tokens,
      radius: 20,
      petal: true,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: <Widget>[
          if (widget.icon != null) ...<Widget>[
            Icon(
              widget.icon,
              size: 20,
              color: ink.withValues(alpha: _focused ? 0.85 : 0.5),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Stack(
              alignment: AlignmentDirectional.centerStart,
              children: <Widget>[
                if (_controller.text.isEmpty && widget.hint != null)
                  IgnorePointer(
                    child: Text(
                      widget.hint!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style.copyWith(color: ink.withValues(alpha: 0.48)),
                    ),
                  ),
                Semantics(
                  textField: true,
                  label: widget.label ?? widget.hint ?? 'حقل إدخال',
                  child: EditableText(
                    controller: _controller,
                    focusNode: _focus,
                    style: style,
                    cursorColor: SukoonGlassColors.sage,
                    backgroundCursorColor: ink.withValues(alpha: 0.3),
                    obscureText: widget.obscureText,
                    keyboardType: widget.keyboardType,
                    textInputAction: TextInputAction.done,
                    onChanged: widget.onChanged,
                    onSubmitted: widget.onSubmitted,
                    selectionColor: SukoonGlassColors.sage.withValues(
                      alpha: 0.25,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_focused) ...<Widget>[
            const SizedBox(width: 10),
            const SukoonGlassSeed(size: 7),
          ],
        ],
      ),
    );
    // Fixed comfortable height around the editable line.
    final Widget sized = SizedBox(height: 54, child: field);
    if (widget.label == null) return sized;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
          child: Text(
            widget.label!,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              height: 1.4,
              color: sukoonGlassMutedInk(dark),
            ),
          ),
        ),
        sized,
      ],
    );
  }
}

/// Glass chip. Selected is a matte ink pill with the gold seed;
/// unselected is frost.
class SukoonGlassChip extends StatelessWidget {
  const SukoonGlassChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
    this.tokens,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final SukoonGlassTokens? tokens;

  @override
  Widget build(BuildContext context) {
    final bool dark = _dark(context);
    final Color fg = selected
        ? SukoonGlassColors.inkDark
        : sukoonGlassInk(dark);
    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (selected) ...<Widget>[
          const SukoonGlassSeed(size: 6),
          const SizedBox(width: 7),
        ] else if (icon != null) ...<Widget>[
          Icon(icon, size: 16, color: fg.withValues(alpha: 0.75)),
          const SizedBox(width: 7),
        ],
        Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            height: 1.35,
            color: fg,
          ),
        ),
      ],
    );
    final Widget body = selected
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              color: dark ? SukoonGlassColors.sage : SukoonGlassColors.ink,
              borderRadius: sukoonGlassPetalRadius(
                16,
                Directionality.of(context),
              ),
            ),
            child: content,
          )
        : SukoonGlassSurface(
            tokens: tokens,
            radius: 16,
            petal: true,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            child: content,
          );
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: body,
      ),
    );
  }
}

/// One destination in a [SukoonGlassDock].
@immutable
class SukoonGlassDockItem {
  const SukoonGlassDockItem({
    required this.icon,
    this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData? activeIcon;
  final String label;
}

/// Floating frosted dock (concept D): glass bar, petal pill on the active
/// destination, Arabic labels, seed dot under the active icon.
class SukoonGlassDock extends StatelessWidget {
  const SukoonGlassDock({
    super.key,
    required this.items,
    this.selectedIndex = 0,
    required this.onSelected,
    this.tokens,
  });

  final List<SukoonGlassDockItem> items;
  final int selectedIndex;
  final ValueChanged<int>? onSelected;
  final SukoonGlassTokens? tokens;

  @override
  Widget build(BuildContext context) {
    final bool dark = _dark(context);
    return Semantics(
      label: 'شريط التنقل',
      child: SukoonGlassSurface(
        tokens: tokens,
        radius: 34,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          children: <Widget>[
            for (int i = 0; i < items.length; i++)
              Expanded(child: _item(context, i, dark)),
          ],
        ),
      ),
    );
  }

  Widget _item(BuildContext context, int i, bool dark) {
    final SukoonGlassDockItem item = items[i];
    final bool active = i == selectedIndex;
    final Color ink = sukoonGlassInk(dark);
    return Semantics(
      button: true,
      selected: active,
      label: item.label,
      child: GestureDetector(
        onTap: onSelected == null ? null : () => onSelected!(i),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AnimatedContainer(
              duration: _motion(context, 260),
              curve: Curves.easeOutCubic,
              width: 52,
              height: 36,
              decoration: BoxDecoration(
                color: active
                    ? (dark ? SukoonGlassColors.gold : SukoonGlassColors.sage)
                    : const Color(0x00000000),
                borderRadius: sukoonGlassPetalRadius(
                  16,
                  Directionality.of(context),
                ),
              ),
              child: Icon(
                active ? (item.activeIcon ?? item.icon) : item.icon,
                size: 21,
                color: active
                    ? (dark ? const Color(0xFF241D0E) : Colors.white)
                    : ink.withValues(alpha: 0.62),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                height: 1.3,
                color: ink.withValues(alpha: active ? 1 : 0.62),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
