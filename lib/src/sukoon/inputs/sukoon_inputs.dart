// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../input_decorator.dart';
import '../../input_border.dart';
import '../../colors.dart';
import '../../choice_chip.dart';
import '../../icon_button.dart';
import '../../icons.dart';
import '../../segmented_button.dart';
import '../../text_field.dart';
import '../app/sukoon_app.dart';
import '../foundation/sukoon_presets.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

/// One-time-code input with petal cells, auto-advance and paste support.
///
/// ```dart
/// SukoonOtpInput(length: 4, onCompleted: (code) => verify(code))
/// ```
class SukoonOtpInput extends StatefulWidget {
  const SukoonOtpInput({
    super.key,
    this.length = 4,
    this.onChanged,
    this.onCompleted,
    this.autofocus = false,
  });

  /// Number of digits.
  final int length;

  /// Called with the current value on every change.
  final ValueChanged<String>? onChanged;

  /// Called when all cells are filled.
  final ValueChanged<String>? onCompleted;

  /// Focus the first cell on build.
  final bool autofocus;

  @override
  State<SukoonOtpInput> createState() => _SukoonOtpInputState();
}

class _SukoonOtpInputState extends State<SukoonOtpInput> {
  late final List<TextEditingController> _controllers =
      List<TextEditingController>.generate(
        widget.length,
        (_) => TextEditingController(),
      );
  late final List<FocusNode> _nodes = List<FocusNode>.generate(
    widget.length,
    (_) => FocusNode(),
  );

  @override
  void dispose() {
    for (final TextEditingController c in _controllers) {
      c.dispose();
    }
    for (final FocusNode n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  String get _value => _controllers.map((c) => c.text).join();

  void _handle(int index, String raw) {
    final String digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 1) {
      // Paste: distribute across cells.
      for (int i = 0; i < widget.length; i++) {
        _controllers[i].text = i < digits.length ? digits[i] : '';
      }
      final int next = digits.length.clamp(0, widget.length - 1);
      _nodes[next].requestFocus();
    } else {
      _controllers[index].text = digits;
      if (digits.isNotEmpty && index < widget.length - 1) {
        _nodes[index + 1].requestFocus();
      }
      if (digits.isEmpty && index > 0) {
        _nodes[index - 1].requestFocus();
      }
    }
    widget.onChanged?.call(_value);
    if (_value.length == widget.length) {
      HapticFeedback.mediumImpact();
      widget.onCompleted?.call(_value);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          for (int i = 0; i < widget.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: SukoonSpacing.sm),
            SizedBox(
              width: 58,
              height: 66,
              child: TextField(
                controller: _controllers[i],
                focusNode: _nodes[i],
                autofocus: widget.autofocus && i == 0,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: context.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: _controllers[i].text.isEmpty
                      ? scheme.surfaceContainer
                      : scheme.primaryContainer.withValues(alpha: 0.55),
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(
                    borderRadius: SukoonRadius.petalSmallFixed,
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: SukoonRadius.petalSmallFixed,
                    borderSide: BorderSide(color: scheme.primary, width: 2),
                  ),
                ),
                onChanged: (String v) => _handle(i, v),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Star rating with golden-seed stars and a bloom pop on selection.
class SukoonRatingStars extends StatelessWidget {
  const SukoonRatingStars({
    super.key,
    required this.value,
    this.onChanged,
    this.count = 5,
    this.size = 32,
  });

  /// Current rating (0..[count]).
  final double value;

  /// Called with the tapped rating. Null makes it read-only.
  final ValueChanged<double>? onChanged;

  /// Number of stars.
  final int count;

  /// Star size.
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 1; i <= count; i++)
          SukoonPressable(
            onTap: onChanged == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    onChanged!(i.toDouble());
                  },
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: AnimatedScale(
                scale: value >= i ? 1.12 : 1.0,
                duration: SukoonMotion.bloom,
                curve: SukoonMotion.bloomCurve,
                child: Icon(
                  value >= i ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: size,
                  color: scheme.tertiary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Quantity stepper with petal buttons.
class SukoonStepper extends StatelessWidget {
  const SukoonStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 999,
    this.step = 1,
  });

  /// Current value.
  final int value;

  /// Called with the new value.
  final ValueChanged<int> onChanged;

  /// Minimum value.
  final int min;

  /// Maximum value.
  final int max;

  /// Increment per tap.
  final int step;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    Widget button(IconData icon, int delta, bool enabled) {
      return SukoonPressable(
        onTap: enabled
            ? () {
                HapticFeedback.selectionClick();
                onChanged((value + delta).clamp(min, max));
              }
            : null,
        child: Container(
          width: 42,
          height: 42,
          decoration: ShapeDecoration(
            color: enabled ? scheme.primaryContainer : scheme.surfaceContainer,
            shape: const SukoonPetalBorder(radius: 16, seedRadius: 7),
          ),
          child: Icon(
            icon,
            size: 20,
            color: enabled
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant.withValues(alpha: 0.5),
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        button(Icons.remove_rounded, -step, value > min),
        SizedBox(
          width: 52,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        button(Icons.add_rounded, step, value < max),
      ],
    );
  }
}

/// Calm pill search field with a clear button.
class SukoonSearchField extends StatefulWidget {
  const SukoonSearchField({
    super.key,
    this.hint = 'ابحث…',
    this.onChanged,
    this.onSubmitted,
    this.controller,
  });

  /// Placeholder text.
  final String hint;

  /// Called on every keystroke.
  final ValueChanged<String>? onChanged;

  /// Called on submit.
  final ValueChanged<String>? onSubmitted;

  /// Optional external controller.
  final TextEditingController? controller;

  @override
  State<SukoonSearchField> createState() => _SukoonSearchFieldState();
}

class _SukoonSearchFieldState extends State<SukoonSearchField> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: (String v) {
        setState(() {});
        widget.onChanged?.call(v);
      },
      onSubmitted: widget.onSubmitted,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close_rounded, size: 20),
                onPressed: () {
                  _controller.clear();
                  setState(() {});
                  widget.onChanged?.call('');
                },
              ),
      ),
    );
  }
}

/// Polished segmented control (daily / weekly / monthly style choices).
class SukoonSegmentedControl<T> extends StatelessWidget {
  const SukoonSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  /// Segment values with labels.
  final List<({T value, String label, IconData? icon})> segments;

  /// Currently selected value.
  final T selected;

  /// Called with the new selection.
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<T>(
      showSelectedIcon: false,
      segments: <ButtonSegment<T>>[
        for (final segment in segments)
          ButtonSegment<T>(
            value: segment.value,
            label: Text(segment.label),
            icon: segment.icon == null ? null : Icon(segment.icon, size: 18),
          ),
      ],
      selected: <T>{selected},
      onSelectionChanged: (Set<T> s) {
        HapticFeedback.selectionClick();
        onChanged(s.first);
      },
    );
  }
}

/// A wrap of selectable chips (single or multi select).
class SukoonChipGroup extends StatelessWidget {
  const SukoonChipGroup({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.multiSelect = false,
  });

  /// Chip labels.
  final List<String> labels;

  /// Selected indexes.
  final Set<int> selected;

  /// Called with the new selection set.
  final ValueChanged<Set<int>> onChanged;

  /// Allow multiple selection.
  final bool multiSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: SukoonSpacing.xs,
      runSpacing: SukoonSpacing.xs,
      children: <Widget>[
        for (int i = 0; i < labels.length; i++)
          ChoiceChip(
            label: Text(labels[i]),
            selected: selected.contains(i),
            onSelected: (bool on) {
              HapticFeedback.selectionClick();
              final Set<int> next = multiSelect
                  ? (Set<int>.of(selected)..toggle(i, on))
                  : <int>{i};
              onChanged(next);
            },
          ),
      ],
    );
  }
}

extension _ToggleSet on Set<int> {
  void toggle(int value, bool on) => on ? add(value) : remove(value);
}

/// Color swatch picker — pair with `SukoonTheme.fromSeed`.
class SukoonColorSwatches extends StatelessWidget {
  const SukoonColorSwatches({
    super.key,
    required this.colors,
    required this.selected,
    required this.onChanged,
    this.size = 44,
  });

  /// Available colors.
  final List<Color> colors;

  /// Currently selected color.
  final Color selected;

  /// Called with the tapped color.
  final ValueChanged<Color> onChanged;

  /// Swatch size.
  final double size;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: SukoonSpacing.sm,
      runSpacing: SukoonSpacing.sm,
      children: <Widget>[
        for (final Color color in colors)
          SukoonPressable(
            onTap: () {
              HapticFeedback.selectionClick();
              onChanged(color);
            },
            child: AnimatedContainer(
              duration: SukoonMotion.bloom,
              curve: SukoonMotion.bloomCurve,
              width: size,
              height: size,
              decoration: ShapeDecoration(
                color: color,
                shape: SukoonPetalBorder(
                  radius: size * 0.42,
                  seedRadius: size * 0.18,
                  side: BorderSide(
                    color: color == selected
                        ? context.colors.onSurface
                        : Colors.transparent,
                    width: 2.5,
                  ),
                ),
              ),
              child: color == selected
                  ? const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 20,
                    )
                  : null,
            ),
          ),
      ],
    );
  }
}

/// Live theme-preset picker: six identities, one tap each.
class SukoonPresetPicker extends StatelessWidget {
  const SukoonPresetPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.arabic = true,
  });

  /// Currently active preset.
  final SukoonPreset selected;

  /// Called with the tapped preset.
  final ValueChanged<SukoonPreset> onChanged;

  /// Show Arabic preset names.
  final bool arabic;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Wrap(
      spacing: SukoonSpacing.sm,
      runSpacing: SukoonSpacing.sm,
      children: <Widget>[
        for (final SukoonPreset preset in SukoonPreset.values)
          SukoonPressable(
            onTap: () {
              HapticFeedback.mediumImpact();
              onChanged(preset);
            },
            child: AnimatedContainer(
              duration: SukoonMotion.bloom,
              curve: SukoonMotion.bloomCurve,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: ShapeDecoration(
                color: preset == selected
                    ? scheme.primaryContainer
                    : scheme.surfaceBright,
                shape: SukoonPetalBorder(
                  radius: 20,
                  seedRadius: 9,
                  side: BorderSide(
                    color: preset == selected
                        ? scheme.primary
                        : scheme.outlineVariant,
                    width: preset == selected ? 1.8 : 1,
                  ),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: <Color>[preset.seed, preset.accent],
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: SukoonSpacing.xs),
                  Text(
                    arabic ? preset.arabicLabel : preset.label,
                    style: context.textTheme.labelLarge?.copyWith(
                      color: preset == selected
                          ? scheme.onPrimaryContainer
                          : scheme.onSurface,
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

/// Horizontal week strip date picker with a seed-dot today marker.
class SukoonWeekCalendarStrip extends StatelessWidget {
  const SukoonWeekCalendarStrip({
    super.key,
    required this.selected,
    required this.onChanged,
    this.days = 7,
    this.startFrom,
    this.weekdayLabels = const <String>[
      'الأحد',
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
    ],
  });

  /// Selected date.
  final DateTime selected;

  /// Called with the tapped date.
  final ValueChanged<DateTime> onChanged;

  /// How many days to show.
  final int days;

  /// First day shown (defaults to today).
  final DateTime? startFrom;

  /// Weekday names, Sunday-first.
  final List<String> weekdayLabels;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final DateTime start = startFrom ?? DateTime.now();
    final DateTime today = DateTime.now();
    bool sameDay(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;
    return SizedBox(
      height: 86,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: days,
        separatorBuilder: (_, __) => const SizedBox(width: SukoonSpacing.xs),
        itemBuilder: (BuildContext context, int i) {
          final DateTime date = DateTime(
            start.year,
            start.month,
            start.day + i,
          );
          final bool isSelected = sameDay(date, selected);
          final bool isToday = sameDay(date, today);
          return SukoonPressable(
            onTap: () {
              HapticFeedback.selectionClick();
              onChanged(date);
            },
            child: AnimatedContainer(
              duration: SukoonMotion.bloom,
              curve: SukoonMotion.bloomCurve,
              width: 62,
              decoration: ShapeDecoration(
                color: isSelected ? scheme.primary : scheme.surfaceBright,
                shape: SukoonPetalBorder(
                  radius: 22,
                  seedRadius: 10,
                  side: BorderSide(
                    color: isSelected
                        ? Colors.transparent
                        : scheme.outlineVariant,
                  ),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    weekdayLabels[date.weekday % 7],
                    style: context.textTheme.labelSmall?.copyWith(
                      color: isSelected
                          ? scheme.onPrimary.withValues(alpha: 0.85)
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${date.day}',
                    style: context.textTheme.titleLarge?.copyWith(
                      color: isSelected ? scheme.onPrimary : scheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SukoonSeedDot(
                    size: 6,
                    color: isToday
                        ? (isSelected ? scheme.tertiary : scheme.tertiary)
                        : Colors.transparent,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
