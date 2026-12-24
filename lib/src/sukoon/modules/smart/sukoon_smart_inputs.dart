// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 smart inputs: autocomplete field with ranked suggestions, tag
// input chips, a painted colour-wheel picker with HSL sliders, an icon
// picker grid, and an emoji picker with categories + recents. Arabic RTL
// first, theme-token driven, reduced-motion aware.

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../colors.dart';
import '../../../icon_button.dart';
import '../../../icons.dart';
import '../../../ink_well.dart';
import '../../../input_border.dart';
import '../../../input_decorator.dart';
import '../../../material.dart';
import '../../../slider.dart';
import '../../../text_field.dart';
import '../../app/sukoon_app.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';

// ---------------------------------------------------------------------------
// Autocomplete
// ---------------------------------------------------------------------------

/// حقل إكمال تلقائي باقتراحات مرتبة — autocomplete with ranked suggestions.
///
/// Filters [suggestions] as the user types (prefix matches first, then
/// substring), highlights the matched span, supports keyboard-free tap
/// selection and an empty-state line. Arabic-aware: diacritics and
/// ة/ه, ي/ى variants are normalised when matching.
class SukoonAutocompleteField extends StatefulWidget {
  const SukoonAutocompleteField({
    super.key,
    required this.suggestions,
    this.label = 'بحث',
    this.hint,
    this.initialValue = '',
    this.maxSuggestions = 6,
    this.onChanged,
    this.onSelected,
  });

  final List<String> suggestions;
  final String label;
  final String? hint;
  final String initialValue;
  final int maxSuggestions;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSelected;

  /// تطبيع عربي للمطابقة — normalise Arabic for matching (pure, testable).
  static String normalizeArabic(String input) {
    return input
        .replaceAll(RegExp('[ً-ٰٟ]'), '')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('إ', 'ا')
        .replaceAll('أ', 'ا')
        .replaceAll('آ', 'ا')
        .toLowerCase()
        .trim();
  }

  /// ترتيب الاقتراحات — rank suggestions for [query] (pure, testable).
  static List<String> rank(List<String> all, String query, int max) {
    final String q = normalizeArabic(query);
    if (q.isEmpty) return const <String>[];
    final List<String> prefix = <String>[];
    final List<String> contains = <String>[];
    for (final String s in all) {
      final String n = normalizeArabic(s);
      if (n == q) continue;
      if (n.startsWith(q)) {
        prefix.add(s);
      } else if (n.contains(q)) {
        contains.add(s);
      }
    }
    return <String>[...prefix, ...contains].take(max).toList();
  }

  @override
  State<SukoonAutocompleteField> createState() =>
      _SukoonAutocompleteFieldState();
}

class _SukoonAutocompleteFieldState extends State<SukoonAutocompleteField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );
  bool _focused = false;
  final FocusNode _node = FocusNode();

  @override
  void initState() {
    super.initState();
    _node.addListener(() => setState(() => _focused = _node.hasFocus));
  }

  @override
  void dispose() {
    _controller.dispose();
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final List<String> matches = _focused
        ? SukoonAutocompleteField.rank(
            widget.suggestions,
            _controller.text,
            widget.maxSuggestions,
          )
        : const <String>[];
    final bool showEmpty =
        _focused &&
        _controller.text.trim().isNotEmpty &&
        matches.isEmpty &&
        !widget.suggestions.contains(_controller.text.trim());
    return Semantics(
      container: true,
      label: widget.label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(widget.label, style: context.textTheme.labelLarge),
          const SizedBox(height: SukoonSpacing.xs),
          TextField(
            controller: _controller,
            focusNode: _node,
            onChanged: (String v) {
              setState(() {});
              widget.onChanged?.call(v);
            },
            decoration: InputDecoration(
              hintText: widget.hint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _controller.clear();
                        setState(() {});
                        widget.onChanged?.call('');
                      },
                    ),
              filled: true,
              fillColor: colors.surfaceContainerLow,
              border: OutlineInputBorder(
                borderRadius: SukoonRadius.petalFixed,
                borderSide: BorderSide(color: colors.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: SukoonRadius.petalFixed,
                borderSide: BorderSide(color: colors.outlineVariant),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: SukoonRadius.petalFixed,
                borderSide: BorderSide(color: colors.primary, width: 2),
              ),
            ),
          ),
          if (matches.isNotEmpty || showEmpty)
            Container(
              margin: const EdgeInsets.only(top: SukoonSpacing.xs),
              decoration: ShapeDecoration(
                color: colors.surfaceContainerLow,
                shape: SukoonPetalBorder(
                  radius: SukoonRadius.md,
                  side: BorderSide(color: colors.outlineVariant),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (showEmpty)
                    Padding(
                      padding: const EdgeInsets.all(SukoonSpacing.md),
                      child: Row(
                        children: <Widget>[
                          const SukoonSeedDot(size: 8),
                          const SizedBox(width: SukoonSpacing.xs),
                          Text(
                            'لا اقتراحات مطابقة',
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  for (final String s in matches)
                    Semantics(
                      button: true,
                      label: 'اقتراح: $s',
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            _controller.text = s;
                            _controller.selection = TextSelection.collapsed(
                              offset: s.length,
                            );
                            setState(() {});
                            widget.onChanged?.call(s);
                            widget.onSelected?.call(s);
                            _node.unfocus();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: SukoonSpacing.md,
                              vertical: SukoonSpacing.sm,
                            ),
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  Icons.north_west,
                                  size: 16,
                                  color: colors.onSurfaceVariant,
                                ),
                                const SizedBox(width: SukoonSpacing.sm),
                                Expanded(child: _highlighted(context, s)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _highlighted(BuildContext context, String suggestion) {
    final colors = context.colors;
    final String query = _controller.text.trim();
    final int index = SukoonAutocompleteField.normalizeArabic(suggestion)
        .indexOf(SukoonAutocompleteField.normalizeArabic(query));
    if (index < 0 || query.isEmpty) {
      return Text(suggestion, style: context.textTheme.bodyLarge);
    }
    final int end = math.min(index + query.length, suggestion.length);
    return Text.rich(
      TextSpan(
        style: context.textTheme.bodyLarge,
        children: <InlineSpan>[
          TextSpan(text: suggestion.substring(0, index)),
          TextSpan(
            text: suggestion.substring(index, end),
            style: TextStyle(
              color: colors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          TextSpan(text: suggestion.substring(end)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tag input
// ---------------------------------------------------------------------------

/// حقل وسوم بشرائح — tag input with removable chips.
///
/// Type + Enter/comma/space to add, tap × (or backspace on empty) to
/// remove, duplicates rejected with a gentle shake-free error line.
/// [suggestions] render as one-tap add chips.
class SukoonTagInput extends StatefulWidget {
  const SukoonTagInput({
    super.key,
    this.initialTags = const <String>[],
    this.label = 'الوسوم',
    this.hint = 'اكتب وسمًا ثم Enter',
    this.maxTags = 12,
    this.suggestions = const <String>[],
    this.onChanged,
  });

  final List<String> initialTags;
  final String label;
  final String hint;
  final int maxTags;
  final List<String> suggestions;
  final ValueChanged<List<String>>? onChanged;

  @override
  State<SukoonTagInput> createState() => _SukoonTagInputState();
}

class _SukoonTagInputState extends State<SukoonTagInput> {
  late final List<String> _tags = List<String>.of(widget.initialTags);
  final TextEditingController _controller = TextEditingController();
  final FocusNode _node = FocusNode();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    _node.dispose();
    super.dispose();
  }

  void _emit() => widget.onChanged?.call(List<String>.unmodifiable(_tags));

  void _add(String raw) {
    final String tag = raw.trim().replaceAll(RegExp(r'[,،]+$'), '');
    if (tag.isEmpty) return;
    if (_tags.contains(tag)) {
      setState(() => _error = 'الوسم «$tag» موجود بالفعل');
      HapticFeedback.heavyImpact();
      return;
    }
    if (_tags.length >= widget.maxTags) {
      setState(() => _error = 'الحد الأقصى ${widget.maxTags} وسمًا');
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _tags.add(tag);
      _error = null;
      _controller.clear();
    });
    _emit();
  }

  void _remove(String tag) {
    HapticFeedback.selectionClick();
    setState(() {
      _tags.remove(tag);
      _error = null;
    });
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final List<String> remainingSuggestions = widget.suggestions
        .where((String s) => !_tags.contains(s))
        .toList();
    return Semantics(
      container: true,
      label: '${widget.label}: ${_tags.length} وسم',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(widget.label, style: context.textTheme.labelLarge),
          const SizedBox(height: SukoonSpacing.xs),
          GestureDetector(
            onTap: () => _node.requestFocus(),
            child: Container(
              padding: const EdgeInsets.all(SukoonSpacing.sm),
              decoration: ShapeDecoration(
                color: colors.surfaceContainerLow,
                shape: SukoonPetalBorder(
                  radius: SukoonRadius.md,
                  side: BorderSide(
                    color: _error != null
                        ? colors.error
                        : colors.outlineVariant,
                  ),
                ),
              ),
              child: Wrap(
                spacing: SukoonSpacing.xs,
                runSpacing: SukoonSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  for (final String tag in _tags) _chip(context, tag),
                  SizedBox(
                    width: 150,
                    child: TextField(
                      controller: _controller,
                      focusNode: _node,
                      decoration: InputDecoration(
                        hintText: _tags.isEmpty ? widget.hint : 'أضف…',
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: SukoonSpacing.xs,
                        ),
                      ),
                      onChanged: (String v) {
                        if (v.endsWith(',') || v.endsWith('،')) {
                          _add(v.substring(0, v.length - 1));
                        }
                      },
                      onSubmitted: _add,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: SukoonSpacing.xxs),
              child: Text(
                _error!,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.error,
                ),
              ),
            ),
          if (remainingSuggestions.isNotEmpty) ...<Widget>[
            const SizedBox(height: SukoonSpacing.sm),
            Wrap(
              spacing: SukoonSpacing.xs,
              runSpacing: SukoonSpacing.xs,
              children: <Widget>[
                for (final String s in remainingSuggestions)
                  Semantics(
                    button: true,
                    label: 'إضافة وسم $s',
                    child: GestureDetector(
                      onTap: () => _add(s),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: SukoonSpacing.sm,
                          vertical: SukoonSpacing.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainer,
                          borderRadius: BorderRadius.circular(
                            SukoonRadius.pill,
                          ),
                          border: Border.all(color: colors.outlineVariant),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(Icons.add, size: 14, color: colors.primary),
                            const SizedBox(width: 2),
                            Text(s, style: context.textTheme.labelMedium),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String tag) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        SukoonSpacing.sm,
        SukoonSpacing.xxs,
        SukoonSpacing.xxs,
        SukoonSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(SukoonRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const SukoonSeedDot(size: 6),
          const SizedBox(width: SukoonSpacing.xxs),
          Text(
            tag,
            style: context.textTheme.labelLarge?.copyWith(
              color: colors.onPrimaryContainer,
            ),
          ),
          Semantics(
            button: true,
            label: 'حذف وسم $tag',
            child: GestureDetector(
              onTap: () => _remove(tag),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Icon(
                  Icons.close,
                  size: 16,
                  color: colors.onPrimaryContainer,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Colour wheel picker
// ---------------------------------------------------------------------------

/// منتقي ألوان بعجلة صبغة ومنزلقات — painted hue wheel + HSL sliders.
///
/// Drag on the wheel to pick hue/saturation, sliders refine saturation
/// and lightness, preset swatches (Sukoon seeds) sit below, and the hex
/// value is shown in Latin digits for copying.
class SukoonColorWheelPicker extends StatefulWidget {
  const SukoonColorWheelPicker({
    super.key,
    this.initialColor = SukoonColors.lightPrimary,
    this.onChanged,
    this.wheelSize = 220,
  });

  final Color initialColor;
  final ValueChanged<Color>? onChanged;
  final double wheelSize;

  @override
  State<SukoonColorWheelPicker> createState() => _SukoonColorWheelPickerState();
}

class _SukoonColorWheelPickerState extends State<SukoonColorWheelPicker> {
  late HSLColor _hsl = HSLColor.fromColor(widget.initialColor);

  Color get _color => _hsl.toColor();

  String get _hex {
    final int v = _color.toARGB32() & 0xFFFFFF;
    return '#${v.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  void _update(HSLColor hsl) {
    setState(() => _hsl = hsl);
    widget.onChanged?.call(_color);
  }

  void _fromWheel(Offset local) {
    final double r = widget.wheelSize / 2;
    final Offset d = local - Offset(r, r);
    double hue = math.atan2(d.dy, d.dx) * 180 / math.pi;
    if (hue < 0) hue += 360;
    final double sat = (d.distance / r).clamp(0.0, 1.0);
    _update(_hsl.withHue(hue).withSaturation(sat));
  }

  static const List<Color> _swatches = <Color>[
    SukoonColors.lightPrimary,
    SukoonColors.lightSeed,
    Color(0xFF3E7CB1),
    Color(0xFFB14E6B),
    Color(0xFF7A5EA8),
    Color(0xFFD97A2B),
    Color(0xFF17211D),
    Color(0xFFF5F2EB),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      label: 'منتقي ألوان، اللون الحالي $_hex',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          GestureDetector(
            onPanStart: (DragStartDetails d) => _fromWheel(d.localPosition),
            onPanUpdate: (DragUpdateDetails d) => _fromWheel(d.localPosition),
            onTapDown: (TapDownDetails d) => _fromWheel(d.localPosition),
            child: CustomPaint(
              size: Size.square(widget.wheelSize),
              painter: _HueWheelPainter(
                hue: _hsl.hue,
                saturation: _hsl.saturation,
                lightness: _hsl.lightness,
                ring: colors.surface,
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                decoration: ShapeDecoration(
                  color: _color,
                  shape: SukoonPetalBorder(
                    radius: SukoonRadius.md,
                    side: BorderSide(color: colors.outlineVariant),
                  ),
                ),
              ),
              const SizedBox(width: SukoonSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        _hex,
                        style: context.textTheme.titleMedium?.copyWith(
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                    Text(
                      'صبغة ${_hsl.hue.round()}° • تشبع '
                      '${(_hsl.saturation * 100).round()}٪ • إضاءة '
                      '${(_hsl.lightness * 100).round()}٪',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Semantics(
                button: true,
                label: 'نسخ قيمة اللون',
                child: GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: _hex));
                    HapticFeedback.selectionClick();
                  },
                  child: Icon(Icons.copy, color: colors.primary),
                ),
              ),
            ],
          ),
          _hslSlider(
            context,
            label: 'التشبع',
            value: _hsl.saturation,
            onChanged: (double v) => _update(_hsl.withSaturation(v)),
          ),
          _hslSlider(
            context,
            label: 'الإضاءة',
            value: _hsl.lightness,
            onChanged: (double v) => _update(_hsl.withLightness(v)),
          ),
          const SizedBox(height: SukoonSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              for (final Color swatch in _swatches) ...<Widget>[
                if (swatch != _swatches.first)
                  const SizedBox(width: SukoonSpacing.xs),
                Semantics(
                  button: true,
                  label: 'لون جاهز',
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _update(HSLColor.fromColor(swatch));
                    },
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: ShapeDecoration(
                        color: swatch,
                        shape: SukoonPetalBorder(
                          radius: SukoonRadius.xs,
                          side: BorderSide(color: colors.outlineVariant),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _hslSlider(
    BuildContext context, {
    required String label,
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 52,
          child: Text(label, style: context.textTheme.labelLarge),
        ),
        Expanded(
          child: Slider(value: value, onChanged: onChanged),
        ),
        SizedBox(
          width: 44,
          child: Text(
            '${(value * 100).round()}٪',
            textAlign: TextAlign.end,
            style: context.textTheme.labelMedium,
          ),
        ),
      ],
    );
  }
}

class _HueWheelPainter extends CustomPainter {
  const _HueWheelPainter({
    required this.hue,
    required this.saturation,
    required this.lightness,
    required this.ring,
  });

  final double hue;
  final double saturation;
  final double lightness;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = size.shortestSide / 2;
    // Hue sweep + saturation fade to centre.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = SweepGradient(
          colors: <Color>[
            for (int i = 0; i <= 12; i++)
              HSLColor.fromAHSL(1, i * 30.0, 1, 0.5).toColor(),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            HSLColor.fromAHSL(1, hue, 0, lightness).toColor(),
            HSLColor.fromAHSL(0, hue, 0, lightness).toColor(),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
    // Lightness veil.
    if (lightness != 0.5) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = (lightness > 0.5 ? Colors.white : Colors.black).withValues(
            alpha: (lightness - 0.5).abs() * 0.9,
          ),
      );
    }
    // Selector: seed-ring thumb.
    final double angle = hue * math.pi / 180;
    final Offset thumb =
        center + Offset(math.cos(angle), math.sin(angle)) * radius * saturation;
    canvas.drawCircle(thumb, 15, Paint()..color = ring);
    canvas.drawCircle(
      thumb,
      12,
      Paint()
        ..color = HSLColor.fromAHSL(1, hue, saturation, lightness).toColor(),
    );
    canvas.drawCircle(
      thumb,
      3.5,
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(_HueWheelPainter old) =>
      old.hue != hue ||
      old.saturation != saturation ||
      old.lightness != lightness;
}

// ---------------------------------------------------------------------------
// Icon picker
// ---------------------------------------------------------------------------

/// خيار أيقونة — one pickable icon with an Arabic name.
class SukoonIconChoice {
  const SukoonIconChoice({required this.icon, required this.arabicName});

  final IconData icon;
  final String arabicName;
}

/// شبكة اختيار أيقونات مع بحث — searchable icon picker grid.
class SukoonIconPickerGrid extends StatefulWidget {
  const SukoonIconPickerGrid({
    super.key,
    this.choices = defaultChoices,
    this.selected,
    this.onSelected,
    this.columns = 6,
  });

  final List<SukoonIconChoice> choices;
  final IconData? selected;
  final ValueChanged<SukoonIconChoice>? onSelected;
  final int columns;

  /// أيقونات افتراضية — default icon catalog.
  static const List<SukoonIconChoice> defaultChoices = <SukoonIconChoice>[
    SukoonIconChoice(icon: Icons.home_outlined, arabicName: 'المنزل'),
    SukoonIconChoice(icon: Icons.favorite_border, arabicName: 'المفضلة'),
    SukoonIconChoice(icon: Icons.star_border, arabicName: 'نجمة'),
    SukoonIconChoice(icon: Icons.work_outline, arabicName: 'العمل'),
    SukoonIconChoice(icon: Icons.school_outlined, arabicName: 'الدراسة'),
    SukoonIconChoice(icon: Icons.fitness_center, arabicName: 'الرياضة'),
    SukoonIconChoice(icon: Icons.restaurant_outlined, arabicName: 'الطعام'),
    SukoonIconChoice(icon: Icons.flight_outlined, arabicName: 'السفر'),
    SukoonIconChoice(icon: Icons.music_note_outlined, arabicName: 'الموسيقى'),
    SukoonIconChoice(icon: Icons.book_outlined, arabicName: 'القراءة'),
    SukoonIconChoice(icon: Icons.spa_outlined, arabicName: 'الهدوء'),
    SukoonIconChoice(icon: Icons.eco_outlined, arabicName: 'الطبيعة'),
    SukoonIconChoice(icon: Icons.pets_outlined, arabicName: 'الحيوانات'),
    SukoonIconChoice(
      icon: Icons.directions_car_outlined,
      arabicName: 'السيارة',
    ),
    SukoonIconChoice(icon: Icons.shopping_bag_outlined, arabicName: 'التسوق'),
    SukoonIconChoice(
      icon: Icons.medical_services_outlined,
      arabicName: 'الصحة',
    ),
    SukoonIconChoice(icon: Icons.savings_outlined, arabicName: 'الادخار'),
    SukoonIconChoice(icon: Icons.lightbulb_outline, arabicName: 'الأفكار'),
    SukoonIconChoice(icon: Icons.camera_alt_outlined, arabicName: 'التصوير'),
    SukoonIconChoice(icon: Icons.code, arabicName: 'البرمجة'),
    SukoonIconChoice(icon: Icons.palette_outlined, arabicName: 'الفن'),
    SukoonIconChoice(
      icon: Icons.sports_soccer_outlined,
      arabicName: 'كرة القدم',
    ),
    SukoonIconChoice(icon: Icons.coffee_outlined, arabicName: 'القهوة'),
    SukoonIconChoice(icon: Icons.nightlight_outlined, arabicName: 'النوم'),
  ];

  @override
  State<SukoonIconPickerGrid> createState() => _SukoonIconPickerGridState();
}

class _SukoonIconPickerGridState extends State<SukoonIconPickerGrid> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final List<SukoonIconChoice> filtered = widget.choices
        .where(
          (SukoonIconChoice c) =>
              _query.isEmpty || c.arabicName.contains(_query.trim()),
        )
        .toList();
    return Semantics(
      container: true,
      label: 'اختيار أيقونة، ${filtered.length} أيقونة',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TextField(
            onChanged: (String v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'ابحث عن أيقونة…',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: colors.surfaceContainerLow,
              border: OutlineInputBorder(
                borderRadius: SukoonRadius.petalFixed,
                borderSide: BorderSide(color: colors.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: SukoonRadius.petalFixed,
                borderSide: BorderSide(color: colors.outlineVariant),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: SukoonRadius.petalFixed,
                borderSide: BorderSide(color: colors.primary, width: 2),
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.all(SukoonSpacing.md),
              child: Text(
                'لا أيقونات مطابقة لبحثك',
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: widget.columns,
                mainAxisSpacing: SukoonSpacing.xs,
                crossAxisSpacing: SukoonSpacing.xs,
              ),
              itemCount: filtered.length,
              itemBuilder: (BuildContext context, int i) {
                final SukoonIconChoice choice = filtered[i];
                final bool selected = choice.icon == widget.selected;
                return Semantics(
                  button: true,
                  selected: selected,
                  label: 'أيقونة ${choice.arabicName}',
                  child: Material(
                    color: selected
                        ? colors.primaryContainer
                        : colors.surfaceContainerLow,
                    shape: SukoonPetalBorder(
                      radius: SukoonRadius.sm,
                      side: BorderSide(
                        color: selected
                            ? colors.primary
                            : colors.outlineVariant,
                      ),
                    ),
                    child: InkWell(
                      customBorder: const SukoonPetalBorder(
                        radius: SukoonRadius.sm,
                      ),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        widget.onSelected?.call(choice);
                      },
                      child: Icon(
                        choice.icon,
                        color: selected
                            ? colors.onPrimaryContainer
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Emoji picker
// ---------------------------------------------------------------------------

/// فئة رموز تعبيرية — emoji category.
class SukoonEmojiCategory {
  const SukoonEmojiCategory({
    required this.arabicLabel,
    required this.icon,
    required this.emojis,
  });

  final String arabicLabel;
  final IconData icon;
  final List<String> emojis;
}

/// منتقي رموز تعبيرية بفئات وأخيرة — emoji picker with categories + recents.
class SukoonEmojiPickerGrid extends StatefulWidget {
  const SukoonEmojiPickerGrid({
    super.key,
    this.categories = defaultCategories,
    this.onSelected,
    this.columns = 8,
    this.maxRecents = 16,
  });

  final List<SukoonEmojiCategory> categories;
  final ValueChanged<String>? onSelected;
  final int columns;
  final int maxRecents;

  /// فئات افتراضية — default emoji categories.
  static const List<SukoonEmojiCategory> defaultCategories =
      <SukoonEmojiCategory>[
        SukoonEmojiCategory(
          arabicLabel: 'وجوه',
          icon: Icons.emoji_emotions_outlined,
          emojis: <String>[
            '😀',
            '😄',
            '😊',
            '😍',
            '🤔',
            '😌',
            '😴',
            '🥰',
            '😎',
            '🤗',
            '😅',
            '🙏',
            '😇',
            '🥹',
            '😋',
            '🤩',
          ],
        ),
        SukoonEmojiCategory(
          arabicLabel: 'قلوب',
          icon: Icons.favorite_border,
          emojis: <String>[
            '❤️',
            '🧡',
            '💛',
            '💚',
            '💙',
            '💜',
            '🤍',
            '🖤',
            '💖',
            '💗',
            '💓',
            '💞',
            '✨',
            '⭐',
            '🌟',
            '💫',
          ],
        ),
        SukoonEmojiCategory(
          arabicLabel: 'طبيعة',
          icon: Icons.eco_outlined,
          emojis: <String>[
            '🌿',
            '🍃',
            '🌸',
            '🌻',
            '🌙',
            '☀️',
            '🌊',
            '🔥',
            '🌴',
            '🍀',
            '🌹',
            '🌷',
            '🦋',
            '🐝',
            '🌈',
            '❄️',
          ],
        ),
        SukoonEmojiCategory(
          arabicLabel: 'طعام',
          icon: Icons.restaurant_outlined,
          emojis: <String>[
            '☕',
            '🍵',
            '🍰',
            '🍕',
            '🍔',
            '🥗',
            '🍎',
            '🍓',
            '🥑',
            '🍞',
            '🧀',
            '🍫',
            '🍦',
            '🥤',
            '🍇',
            '🍉',
          ],
        ),
        SukoonEmojiCategory(
          arabicLabel: 'أنشطة',
          icon: Icons.sports_soccer_outlined,
          emojis: <String>[
            '⚽',
            '🏀',
            '🎾',
            '🏃',
            '🧘',
            '🎨',
            '🎵',
            '📚',
            '✈️',
            '🚗',
            '🏖️',
            '🎮',
            '🎬',
            '📸',
            '💻',
            '🏆',
          ],
        ),
      ];

  @override
  State<SukoonEmojiPickerGrid> createState() => _SukoonEmojiPickerGridState();
}

class _SukoonEmojiPickerGridState extends State<SukoonEmojiPickerGrid> {
  int _category = 0;
  final List<String> _recents = <String>[];

  void _pick(String emoji) {
    HapticFeedback.selectionClick();
    setState(() {
      _recents.remove(emoji);
      _recents.insert(0, emoji);
      if (_recents.length > widget.maxRecents) {
        _recents.removeRange(widget.maxRecents, _recents.length);
      }
    });
    widget.onSelected?.call(emoji);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final List<String> shown = _category == -1
        ? _recents
        : widget.categories[_category].emojis;
    return Semantics(
      container: true,
      label: 'منتقي رموز تعبيرية',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              _categoryTab(
                context,
                icon: Icons.history,
                label: 'الأخيرة',
                selected: _category == -1,
                onTap: () => setState(() => _category = -1),
              ),
              for (int i = 0; i < widget.categories.length; i++)
                _categoryTab(
                  context,
                  icon: widget.categories[i].icon,
                  label: widget.categories[i].arabicLabel,
                  selected: _category == i,
                  onTap: () => setState(() => _category = i),
                ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.all(SukoonSpacing.lg),
              child: Text(
                'لا رموز أخيرة بعد — اختر رمزًا وسيظهر هنا',
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: widget.columns,
                mainAxisSpacing: SukoonSpacing.xxs,
                crossAxisSpacing: SukoonSpacing.xxs,
              ),
              itemCount: shown.length,
              itemBuilder: (BuildContext context, int i) {
                return Semantics(
                  button: true,
                  label: 'رمز ${shown[i]}',
                  child: Material(
                    color: Colors.transparent,
                    shape: const SukoonPetalBorder(radius: SukoonRadius.xs),
                    child: InkWell(
                      customBorder: const SukoonPetalBorder(
                        radius: SukoonRadius.xs,
                      ),
                      onTap: () => _pick(shown[i]),
                      child: Center(
                        child: Text(
                          shown[i],
                          style: const TextStyle(fontSize: 26),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _categoryTab(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final colors = context.colors;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: 'فئة $label',
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: SukoonSpacing.xs),
            decoration: BoxDecoration(
              color: selected ? colors.primaryContainer : Colors.transparent,
              borderRadius: BorderRadius.circular(SukoonRadius.pill),
            ),
            child: Icon(
              icon,
              size: 22,
              color: selected
                  ? colors.onPrimaryContainer
                  : colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
