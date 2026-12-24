// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v6.2 feature pack: illustrated states, smart search, filter +
// sort, a stepper wizard, face rating, progress steps, presence avatar,
// animated check, copy button, detent sheets, seed/petal confetti and
// seed-bloom pull-to-refresh. Every piece is theme-token driven, Arabic
// RTL first, and honours reduced-motion and semantics. Where an effect
// already existed (confetti, pull-refresh) this pack extends it rather
// than duplicating it.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../bottom_sheet.dart';
import '../../colors.dart';
import '../../filled_button.dart';
import '../../icon_button.dart';
import '../../icons.dart';
import '../../input_border.dart';
import '../../input_decorator.dart';
import '../../ink_well.dart';
import '../../popup_menu.dart';
import '../../scaffold.dart';
import '../../text_button.dart';
import '../../text_field.dart';
import '../app/sukoon_app.dart';
import '../feedback/sukoon_effects.dart';
import '../feedback/sukoon_feedback.dart';
import '../feedback/sukoon_haptics.dart';
import '../island/sukoon_island.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

String _arDigits(int v) => v.toString().replaceAllMapped(
  RegExp('[0-9]'),
  (Match m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)],
);

// ---------------------------------------------------------------------------
// Illustrated states
// ---------------------------------------------------------------------------

/// Which illustrated state [SukoonStates] shows.
enum SukoonStateKind { empty, error, offline, noResults }

/// Illustrated empty / error / offline state with painted seed art —
/// petals around a golden seed, no image assets needed.
///
/// ```dart
/// SukoonStates.offline(onAction: retry)
/// SukoonStates.empty(title: 'لا عناصر', actionLabel: 'أضف أول عنصر', onAction: add)
/// ```
class SukoonStates extends StatelessWidget {
  const SukoonStates({
    super.key,
    this.kind = SukoonStateKind.empty,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  const SukoonStates.empty({
    super.key,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  }) : kind = SukoonStateKind.empty;

  const SukoonStates.error({
    super.key,
    this.title,
    this.message,
    this.actionLabel = 'حاول مرة أخرى',
    this.onAction,
    this.compact = false,
  }) : kind = SukoonStateKind.error;

  const SukoonStates.offline({
    super.key,
    this.title,
    this.message,
    this.actionLabel = 'إعادة المحاولة',
    this.onAction,
    this.compact = false,
  }) : kind = SukoonStateKind.offline;

  const SukoonStates.noResults({
    super.key,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  }) : kind = SukoonStateKind.noResults;

  final SukoonStateKind kind;

  /// Headline; sensible Arabic defaults per [kind].
  final String? title;

  /// Supporting line; sensible Arabic defaults per [kind].
  final String? message;

  final String? actionLabel;
  final VoidCallback? onAction;

  /// Smaller art + tighter spacing for inline use.
  final bool compact;

  ({IconData icon, String title, String message}) get _defaults =>
      switch (kind) {
        SukoonStateKind.empty => (
          icon: Icons.inbox_outlined,
          title: 'لا شيء هنا بعد',
          message: 'حين تضيف أول عنصر سيظهر هنا بهدوء.',
        ),
        SukoonStateKind.error => (
          icon: Icons.error_outline_rounded,
          title: 'حدث خطأ ما',
          message: 'لم نتمكن من إكمال الطلب. جرّب مرة أخرى.',
        ),
        SukoonStateKind.offline => (
          icon: Icons.wifi_off_rounded,
          title: 'لا يوجد اتصال',
          message: 'تحقق من الشبكة وسنعيد المحاولة تلقائيًا.',
        ),
        SukoonStateKind.noResults => (
          icon: Icons.search_off_rounded,
          title: 'لا نتائج مطابقة',
          message: 'جرّب كلمات أخرى أو وسّع نطاق البحث.',
        ),
      };

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final d = _defaults;
    final Color accent = kind == SukoonStateKind.error
        ? scheme.error
        : scheme.primary;
    final double art = compact ? 104 : 148;
    return Semantics(
      container: true,
      label: '${title ?? d.title}. ${message ?? d.message}',
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(
            compact ? SukoonSpacing.md : SukoonSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                width: art,
                height: art,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _StateArtPainter(
                          color: accent,
                          seed: scheme.tertiary,
                          offline: kind == SukoonStateKind.offline,
                        ),
                      ),
                    ),
                    Container(
                      width: art * 0.44,
                      height: art * 0.44,
                      decoration: ShapeDecoration(
                        color: scheme.surfaceContainerLowest,
                        shape: const SukoonPetalBorder(
                          radius: 26,
                          seedRadius: 10,
                        ),
                      ),
                      child: Icon(d.icon, size: art * 0.24, color: accent),
                    ),
                  ],
                ),
              ),
              SizedBox(height: compact ? SukoonSpacing.sm : SukoonSpacing.md),
              Text(
                title ?? d.title,
                style: context.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: SukoonSpacing.xxs),
              Text(
                message ?? d.message,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
                textAlign: TextAlign.center,
              ),
              if (actionLabel != null && onAction != null) ...<Widget>[
                const SizedBox(height: SukoonSpacing.md),
                FilledButton.icon(
                  onPressed: onAction,
                  icon: Icon(
                    kind == SukoonStateKind.empty
                        ? Icons.add_rounded
                        : Icons.refresh_rounded,
                    size: 19,
                  ),
                  label: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StateArtPainter extends CustomPainter {
  const _StateArtPainter({
    required this.color,
    required this.seed,
    required this.offline,
  });

  final Color color;
  final Color seed;
  final bool offline;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = Offset(size.width / 2, size.height / 2);
    final double r = size.width / 2;
    // Soft halo rings.
    for (int i = 0; i < 3; i++) {
      canvas.drawCircle(
        c,
        r * (0.62 + i * 0.17),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = color.withValues(alpha: 0.16 - i * 0.04),
      );
    }
    // Petals.
    final Paint petal = Paint()..color = color.withValues(alpha: 0.20);
    for (int i = 0; i < 6; i++) {
      final double a = i * math.pi / 3 - math.pi / 2;
      final Offset p = c + Offset(math.cos(a), math.sin(a)) * r * 0.58;
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(a + math.pi / 2);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * 0.34, height: r * 0.62),
        petal,
      );
      canvas.restore();
    }
    // Sprout stem + golden seed at the base.
    final Paint stem = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.55);
    final Path path = Path()
      ..moveTo(c.dx, c.dy + r * 0.86)
      ..quadraticBezierTo(
        c.dx + r * 0.10,
        c.dy + r * 0.58,
        c.dx,
        c.dy + r * 0.40,
      );
    canvas.drawPath(path, stem);
    canvas.drawCircle(
      Offset(c.dx, c.dy + r * 0.88),
      r * 0.075,
      Paint()..color = seed,
    );
    if (offline) {
      final Paint slash = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: 0.7);
      canvas.drawLine(
        Offset(c.dx - r * 0.62, c.dy + r * 0.62),
        Offset(c.dx + r * 0.62, c.dy - r * 0.62),
        slash,
      );
    }
  }

  @override
  bool shouldRepaint(_StateArtPainter old) =>
      old.color != color || old.seed != seed || old.offline != offline;
}

// ---------------------------------------------------------------------------
// Smart search
// ---------------------------------------------------------------------------

/// Search field with a recent + suggestions dropdown: typing filters
/// [suggestions], an empty focused field offers [recent] searches,
/// clear button, submit remembers the query in recents.
///
/// ```dart
/// SukoonSmartSearch(
///   suggestions: allNames,
///   recent: const ['محفظة', 'تقارير'],
///   onSubmitted: runSearch,
/// )
/// ```
class SukoonSmartSearch extends StatefulWidget {
  const SukoonSmartSearch({
    super.key,
    this.controller,
    this.hint = 'ابحث…',
    this.suggestions = const <String>[],
    this.recent = const <String>[],
    this.onChanged,
    this.onSubmitted,
    this.onSelected,
    this.autofocus = false,
    this.maxSuggestions = 6,
    this.recentLabel = 'عمليات بحث سابقة',
    this.suggestionsLabel = 'اقتراحات',
  });

  final TextEditingController? controller;
  final String hint;
  final List<String> suggestions;
  final List<String> recent;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// A suggestion/recent row was picked (defaults to [onSubmitted]).
  final ValueChanged<String>? onSelected;
  final bool autofocus;
  final int maxSuggestions;
  final String recentLabel;
  final String suggestionsLabel;

  /// Pure filter used by the dropdown (and directly testable).
  static List<String> filterSuggestions(
    String query,
    List<String> all, {
    int max = 6,
  }) {
    final String q = query.trim().toLowerCase();
    if (q.isEmpty) return const <String>[];
    final List<String> starts = <String>[];
    final List<String> contains = <String>[];
    for (final String s in all) {
      final String lower = s.toLowerCase();
      if (lower == q) continue;
      if (lower.startsWith(q)) {
        starts.add(s);
      } else if (lower.contains(q)) {
        contains.add(s);
      }
    }
    return <String>[...starts, ...contains].take(max).toList();
  }

  @override
  State<SukoonSmartSearch> createState() => _SukoonSmartSearchState();
}

class _SukoonSmartSearchState extends State<SukoonSmartSearch> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();
  final FocusNode _focus = FocusNode();
  late List<String> _recent = List<String>.of(widget.recent);
  String _query = '';
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _query = _controller.text;
    _focus.addListener(() {
      if (mounted) setState(() => _open = _focus.hasFocus);
    });
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _remember(String value) {
    final String v = value.trim();
    if (v.isEmpty) return;
    _recent = <String>[
      v,
      ..._recent.where((String e) => e != v),
    ].take(6).toList();
  }

  void _pick(String value) {
    _controller.text = value;
    _controller.selection = TextSelection.collapsed(offset: value.length);
    setState(() {
      _query = value;
      _remember(value);
      _open = false;
    });
    _focus.unfocus();
    (widget.onSelected ?? widget.onSubmitted)?.call(value);
  }

  void _submit(String value) {
    setState(() {
      _remember(value);
      _open = false;
    });
    widget.onSubmitted?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final bool showRecent = _query.trim().isEmpty;
    final List<String> rows = showRecent
        ? _recent.take(widget.maxSuggestions).toList()
        : SukoonSmartSearch.filterSuggestions(
            _query,
            widget.suggestions,
            max: widget.maxSuggestions,
          );
    final bool showDropdown = _open && rows.isNotEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TextField(
          controller: _controller,
          focusNode: _focus,
          autofocus: widget.autofocus,
          textInputAction: TextInputAction.search,
          onChanged: (String v) {
            setState(() {
              _query = v;
              _open = true;
            });
            widget.onChanged?.call(v);
          },
          onSubmitted: _submit,
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'مسح البحث',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _controller.clear();
                      setState(() => _query = '');
                      widget.onChanged?.call('');
                      _focus.requestFocus();
                    },
                  ),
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
              borderSide: BorderSide(color: scheme.primary, width: 1.6),
            ),
          ),
        ),
        AnimatedSize(
          duration: context.reduceMotion ? Duration.zero : SukoonMotion.bloom,
          curve: SukoonMotion.travelCurve,
          alignment: AlignmentDirectional.topStart,
          child: !showDropdown
              ? const SizedBox(width: double.infinity)
              : Container(
                  margin: const EdgeInsets.only(top: SukoonSpacing.xs),
                  decoration: ShapeDecoration(
                    color: scheme.surfaceContainerLowest,
                    shape: SukoonPetalBorder(
                      radius: SukoonRadius.md,
                      seedRadius: 9,
                      side: BorderSide(color: scheme.outlineVariant),
                    ),
                    shadows: <BoxShadow>[
                      BoxShadow(
                        color: scheme.shadow.withValues(alpha: 0.10),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          SukoonSpacing.md,
                          SukoonSpacing.sm,
                          SukoonSpacing.md,
                          SukoonSpacing.xxs,
                        ),
                        child: Text(
                          showRecent
                              ? widget.recentLabel
                              : widget.suggestionsLabel,
                          style: context.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      for (final String row in rows)
                        Semantics(
                          button: true,
                          label: row,
                          child: InkWell(
                            onTap: () => _pick(row),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: SukoonSpacing.md,
                                vertical: SukoonSpacing.sm,
                              ),
                              child: Row(
                                children: <Widget>[
                                  Icon(
                                    showRecent
                                        ? Icons.history_rounded
                                        : Icons.search_rounded,
                                    size: 19,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: SukoonSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      row,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.textTheme.bodyMedium,
                                    ),
                                  ),
                                  Icon(
                                    Icons.north_west_rounded,
                                    size: 16,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: SukoonSpacing.xs),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Filter + sort bar
// ---------------------------------------------------------------------------

/// One sort choice for [SukoonFilterSortBar].
class SukoonSortOption {
  const SukoonSortOption({required this.id, required this.label, this.icon});

  final String id;
  final String label;
  final IconData? icon;
}

/// Multi-select filter chips (petal pills) + a sort menu, one row,
/// horizontally scrollable so it never overflows a phone.
class SukoonFilterSortBar extends StatelessWidget {
  const SukoonFilterSortBar({
    super.key,
    required this.filters,
    required this.selectedFilters,
    required this.onFiltersChanged,
    this.sortOptions = const <SukoonSortOption>[],
    this.selectedSortId,
    this.onSortChanged,
    this.sortLabel = 'ترتيب',
  });

  final List<String> filters;

  /// Currently active filter labels.
  final Set<String> selectedFilters;
  final ValueChanged<Set<String>> onFiltersChanged;

  final List<SukoonSortOption> sortOptions;
  final String? selectedSortId;
  final ValueChanged<String>? onSortChanged;
  final String sortLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    SukoonSortOption? currentSort;
    for (final SukoonSortOption o in sortOptions) {
      if (o.id == selectedSortId) currentSort = o;
    }
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        children: <Widget>[
          if (sortOptions.isNotEmpty)
            PopupMenuButton<String>(
              tooltip: sortLabel,
              initialValue: selectedSortId,
              onSelected: (String id) {
                unawaited(SukoonHaptics.tick());
                onSortChanged?.call(id);
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                for (final SukoonSortOption o in sortOptions)
                  PopupMenuItem<String>(
                    value: o.id,
                    child: Row(
                      children: <Widget>[
                        Icon(
                          o.id == selectedSortId
                              ? Icons.check_rounded
                              : (o.icon ?? Icons.sort_rounded),
                          size: 19,
                          color: o.id == selectedSortId
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: SukoonSpacing.xs),
                        Text(o.label),
                      ],
                    ),
                  ),
              ],
              child: _Pill(
                icon: Icons.sort_rounded,
                label: currentSort?.label ?? sortLabel,
                selected: currentSort != null,
                trailing: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                ),
              ),
            ),
          for (final String filter in filters) ...<Widget>[
            const SizedBox(width: SukoonSpacing.xs),
            Semantics(
              button: true,
              selected: selectedFilters.contains(filter),
              label: 'عامل تصفية: $filter',
              child: SukoonPressable(
                onTap: () {
                  final Set<String> next = Set<String>.of(selectedFilters);
                  if (!next.remove(filter)) next.add(filter);
                  onFiltersChanged(next);
                },
                child: _Pill(
                  icon: selectedFilters.contains(filter)
                      ? Icons.check_rounded
                      : null,
                  label: filter,
                  selected: selectedFilters.contains(filter),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    this.icon,
    this.trailing,
  });

  final String label;
  final bool selected;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return AnimatedContainer(
      duration: context.reduceMotion ? Duration.zero : SukoonMotion.quick,
      curve: SukoonMotion.travelCurve,
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: SukoonSpacing.sm),
      decoration: ShapeDecoration(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
        shape: SukoonPetalBorder(
          radius: 999,
          seedRadius: 999,
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 1.4 : 1,
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(
              icon,
              size: 17,
              color: selected
                  ? scheme.onPrimaryContainer
                  : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: context.textTheme.labelLarge?.copyWith(
              color: selected
                  ? scheme.onPrimaryContainer
                  : scheme.onSurfaceVariant,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Progress steps + wizard
// ---------------------------------------------------------------------------

/// Seed-track progress steps: completed steps bloom into a check, the
/// current step is an expanded petal pill with its label.
class SukoonProgressSteps extends StatelessWidget {
  const SukoonProgressSteps({
    super.key,
    required this.labels,
    required this.currentIndex,
    this.onStepTap,
  });

  final List<String> labels;

  /// 0-based active step.
  final int currentIndex;

  /// Optional jump-to-step (only completed steps are tappable).
  final ValueChanged<int>? onStepTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Semantics(
      container: true,
      label:
          'الخطوة ${_arDigits(currentIndex + 1)} من ${_arDigits(labels.length)}: '
          '${labels.isEmpty ? '' : labels[currentIndex.clamp(0, labels.length - 1)]}',
      child: Row(
        children: <Widget>[
          for (int i = 0; i < labels.length; i++) ...<Widget>[
            if (i > 0)
              Expanded(
                child: Container(
                  height: 3,
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: i <= currentIndex
                        ? scheme.primary
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            _StepDot(
              index: i,
              label: labels[i],
              state: i < currentIndex
                  ? _StepState.done
                  : i == currentIndex
                  ? _StepState.current
                  : _StepState.upcoming,
              onTap: onStepTap != null && i < currentIndex
                  ? () => onStepTap!(i)
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}

enum _StepState { done, current, upcoming }

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.index,
    required this.label,
    required this.state,
    this.onTap,
  });

  final int index;
  final String label;
  final _StepState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final bool current = state == _StepState.current;
    final bool done = state == _StepState.done;
    // Travel curve, not bloom: padding must never overshoot negative.
    final Widget dot = AnimatedSize(
      duration: context.reduceMotion ? Duration.zero : SukoonMotion.settle,
      curve: SukoonMotion.travelCurve,
      alignment: AlignmentDirectional.centerStart,
      child: AnimatedContainer(
        duration: context.reduceMotion ? Duration.zero : SukoonMotion.settle,
        curve: SukoonMotion.travelCurve,
        height: 34,
        padding: EdgeInsets.symmetric(horizontal: current ? 12 : 0),
        decoration: ShapeDecoration(
          color: done || current
              ? scheme.primary
              : scheme.surfaceContainerHighest,
          shape: const SukoonPetalBorder(radius: 999, seedRadius: 999),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 34),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (done)
                Icon(Icons.check_rounded, size: 17, color: scheme.onPrimary)
              else
                Text(
                  _arDigits(index + 1),
                  style: TextStyle(
                    color: current ? scheme.onPrimary : scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              if (current) ...<Widget>[
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 130),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    if (onTap == null) return dot;
    return Semantics(
      button: true,
      label: 'الرجوع إلى خطوة $label',
      child: GestureDetector(onTap: onTap, child: dot),
    );
  }
}

/// One wizard step: heading + content.
class SukoonWizardStep {
  const SukoonWizardStep({
    required this.title,
    required this.content,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget content;
}

/// Stepper wizard with seed progress, next/back, per-step validation
/// and a finish action. Content slides in the reading direction
/// (RTL-aware); reduced-motion swaps instantly.
///
/// ```dart
/// SukoonWizard(
///   steps: [...],
///   validateStep: (i) => formValid[i],
///   onFinish: save,
/// )
/// ```
class SukoonWizard extends StatefulWidget {
  const SukoonWizard({
    super.key,
    required this.steps,
    this.onFinish,
    this.onStepChanged,
    this.validateStep,
    this.initialStep = 0,
    this.nextLabel = 'التالي',
    this.backLabel = 'رجوع',
    this.finishLabel = 'إنهاء',
    this.invalidMessage = 'أكمل هذه الخطوة أولًا للمتابعة.',
  });

  final List<SukoonWizardStep> steps;
  final VoidCallback? onFinish;
  final ValueChanged<int>? onStepChanged;

  /// Return false (sync or async) to hold the user on step `i`.
  final FutureOr<bool> Function(int step)? validateStep;

  final int initialStep;
  final String nextLabel;
  final String backLabel;
  final String finishLabel;
  final String invalidMessage;

  @override
  State<SukoonWizard> createState() => _SukoonWizardState();
}

class _SukoonWizardState extends State<SukoonWizard> {
  late int _step = widget.initialStep.clamp(0, widget.steps.length - 1);
  bool _forward = true;
  bool _showInvalid = false;
  bool _validating = false;

  Future<void> _next() async {
    if (_validating) return;
    final bool last = _step == widget.steps.length - 1;
    if (widget.validateStep != null) {
      setState(() => _validating = true);
      final bool ok = await widget.validateStep!(_step);
      if (!mounted) return;
      setState(() => _validating = false);
      if (!ok) {
        unawaited(SukoonHaptics.warning());
        setState(() => _showInvalid = true);
        return;
      }
    }
    setState(() => _showInvalid = false);
    if (last) {
      unawaited(SukoonHaptics.success());
      widget.onFinish?.call();
      return;
    }
    unawaited(SukoonHaptics.tick());
    setState(() {
      _forward = true;
      _step++;
    });
    widget.onStepChanged?.call(_step);
  }

  void _back() {
    if (_step == 0) return;
    setState(() {
      _forward = false;
      _showInvalid = false;
      _step--;
    });
    widget.onStepChanged?.call(_step);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final SukoonWizardStep step = widget.steps[_step];
    final bool last = _step == widget.steps.length - 1;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    // Forward = content enters from the reading-end side.
    final double enterX = (_forward ? 1 : -1) * (rtl ? -0.14 : 0.14);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SukoonProgressSteps(
          labels: <String>[
            for (final SukoonWizardStep s in widget.steps) s.title,
          ],
          currentIndex: _step,
          onStepTap: (int i) {
            setState(() {
              _forward = false;
              _showInvalid = false;
              _step = i;
            });
            widget.onStepChanged?.call(i);
          },
        ),
        const SizedBox(height: SukoonSpacing.lg),
        Semantics(
          liveRegion: true,
          label:
              'الخطوة ${_arDigits(_step + 1)} من '
              '${_arDigits(widget.steps.length)}: ${step.title}',
          child: Row(
            children: <Widget>[
              if (step.icon != null) ...<Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: ShapeDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.75),
                    shape: const SukoonPetalBorder(radius: 17, seedRadius: 8),
                  ),
                  child: Icon(
                    step.icon,
                    color: scheme.onPrimaryContainer,
                    size: 22,
                  ),
                ),
                const SizedBox(width: SukoonSpacing.sm),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(step.title, style: context.textTheme.titleLarge),
                    if (step.subtitle != null)
                      Text(
                        step.subtitle!,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: SukoonSpacing.md),
        AnimatedSwitcher(
          duration: context.reduceMotion ? Duration.zero : SukoonMotion.settle,
          switchInCurve: SukoonMotion.travelCurve,
          switchOutCurve: SukoonMotion.travelCurve,
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: Offset(enterX, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: KeyedSubtree(key: ValueKey<int>(_step), child: step.content),
        ),
        if (_showInvalid) ...<Widget>[
          const SizedBox(height: SukoonSpacing.sm),
          Row(
            children: <Widget>[
              Icon(Icons.error_outline_rounded, size: 18, color: scheme.error),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  widget.invalidMessage,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: scheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: SukoonSpacing.lg),
        Row(
          children: <Widget>[
            if (_step > 0)
              TextButton.icon(
                onPressed: _back,
                icon: Icon(
                  rtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
                  size: 19,
                ),
                label: Text(widget.backLabel),
              ),
            const Spacer(),
            FilledButton.icon(
              onPressed: _validating ? null : _next,
              icon: Icon(
                last
                    ? Icons.check_rounded
                    : rtl
                    ? Icons.arrow_back_rounded
                    : Icons.arrow_forward_rounded,
                size: 19,
              ),
              label: Text(last ? widget.finishLabel : widget.nextLabel),
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Face rating
// ---------------------------------------------------------------------------

/// Five-face rating (icon faces, no emoji — goldens stay clean) with
/// Arabic labels and a Seed Bloom selection pop.
class SukoonEmojiRating extends StatelessWidget {
  const SukoonEmojiRating({
    super.key,
    required this.value,
    required this.onChanged,
    this.labels = defaultLabels,
    this.size = 52,
  });

  /// Selected value 1..5, or null for none.
  final int? value;
  final ValueChanged<int> onChanged;
  final List<String> labels;
  final double size;

  static const List<String> defaultLabels = <String>[
    'سيئ جدًا',
    'سيئ',
    'مقبول',
    'جيد',
    'ممتاز',
  ];

  static const List<IconData> _faces = <IconData>[
    Icons.sentiment_very_dissatisfied_rounded,
    Icons.sentiment_dissatisfied_rounded,
    Icons.sentiment_neutral_rounded,
    Icons.sentiment_satisfied_rounded,
    Icons.sentiment_very_satisfied_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final List<Color> tones = <Color>[
      scheme.error,
      scheme.tertiary,
      scheme.onSurfaceVariant,
      scheme.secondary,
      scheme.primary,
    ];
    return Semantics(
      container: true,
      label: 'التقييم',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          for (int i = 0; i < 5; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: value == i + 1,
                label: '${labels[i]}، ${_arDigits(i + 1)} من ${_arDigits(5)}',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    unawaited(SukoonHaptics.tick());
                    onChanged(i + 1);
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      AnimatedScale(
                        scale: value == i + 1 ? 1.14 : 1,
                        duration: context.reduceMotion
                            ? Duration.zero
                            : SukoonMotion.settle,
                        curve: SukoonMotion.bloomCurve,
                        child: AnimatedContainer(
                          duration: context.reduceMotion
                              ? Duration.zero
                              : SukoonMotion.quick,
                          width: size,
                          height: size,
                          decoration: ShapeDecoration(
                            color: value == i + 1
                                ? tones[i].withValues(alpha: 0.16)
                                : scheme.surfaceContainerLow,
                            shape: SukoonPetalBorder(
                              radius: 20,
                              seedRadius: 9,
                              side: BorderSide(
                                color: value == i + 1
                                    ? tones[i]
                                    : scheme.outlineVariant,
                                width: value == i + 1 ? 1.6 : 1,
                              ),
                            ),
                          ),
                          child: Icon(
                            _faces[i],
                            size: size * 0.52,
                            color: value == i + 1
                                ? tones[i]
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        labels[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: value == i + 1
                              ? tones[i]
                              : scheme.onSurfaceVariant,
                          fontWeight: value == i + 1
                              ? FontWeight.w800
                              : FontWeight.w500,
                        ),
                      ),
                    ],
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
// Presence avatar
// ---------------------------------------------------------------------------

/// Presence state for [SukoonPresenceAvatar].
enum SukoonPresence { online, away, busy, offline }

/// Petal avatar with a presence dot; online pulses softly (static
/// under reduced-motion). Initials fallback when no [image].
class SukoonPresenceAvatar extends StatefulWidget {
  const SukoonPresenceAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = 52,
    this.presence = SukoonPresence.online,
    this.showPulse = true,
  });

  final String name;
  final ImageProvider? image;
  final double size;
  final SukoonPresence presence;
  final bool showPulse;

  String get _initials {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'س';
    if (parts.length == 1) return parts.first.characters.first;
    return '${parts.first.characters.first}${parts[1].characters.first}';
  }

  @override
  State<SukoonPresenceAvatar> createState() => _SukoonPresenceAvatarState();
}

class _SukoonPresenceAvatarState extends State<SukoonPresenceAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool shouldPulse =
        widget.showPulse &&
        widget.presence == SukoonPresence.online &&
        !context.reduceMotion;
    if (shouldPulse && !_pulse.isAnimating) {
      _pulse.repeat();
    } else if (!shouldPulse && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final (Color dot, String label) = switch (widget.presence) {
      SukoonPresence.online => (scheme.primary, 'متصل الآن'),
      SukoonPresence.away => (scheme.tertiary, 'بعيد مؤقتًا'),
      SukoonPresence.busy => (scheme.error, 'مشغول'),
      SukoonPresence.offline => (scheme.outline, 'غير متصل'),
    };
    final double dotSize = math.max(11, widget.size * 0.26);
    return Semantics(
      container: true,
      label: '${widget.name}، $label',
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Container(
              width: widget.size,
              height: widget.size,
              decoration: ShapeDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.8),
                shape: SukoonPetalBorder(
                  radius: widget.size * 0.36,
                  seedRadius: widget.size * 0.16,
                ),
                image: widget.image == null
                    ? null
                    : DecorationImage(image: widget.image!, fit: BoxFit.cover),
              ),
              alignment: Alignment.center,
              child: widget.image == null
                  ? Text(
                      widget._initials,
                      style: TextStyle(
                        color: scheme.onPrimaryContainer,
                        fontSize: widget.size * 0.34,
                        fontWeight: FontWeight.w800,
                        fontFamily: SukoonType.arabicFamily,
                        fontFamilyFallback: const <String>[
                          SukoonType.latinFamily,
                        ],
                      ),
                    )
                  : null,
            ),
            PositionedDirectional(
              end: -1,
              bottom: -1,
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (BuildContext context, Widget? _) {
                  final double t = _pulse.value;
                  return Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      if (widget.showPulse &&
                          widget.presence == SukoonPresence.online &&
                          !context.reduceMotion)
                        Container(
                          width: dotSize * (1 + t * 1.1),
                          height: dotSize * (1 + t * 1.1),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: dot.withValues(alpha: 0.30 * (1 - t)),
                          ),
                        ),
                      Container(
                        width: dotSize,
                        height: dotSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: dot,
                          border: Border.all(color: scheme.surface, width: 2.4),
                        ),
                      ),
                    ],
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

// ---------------------------------------------------------------------------
// Animated check
// ---------------------------------------------------------------------------

/// Draw-on success check inside a petal ring; the stroke blooms in
/// with a golden seed head. Instant under reduced-motion.
class SukoonAnimatedCheck extends StatefulWidget {
  const SukoonAnimatedCheck({
    super.key,
    this.size = 76,
    this.color,
    this.animate = true,
    this.duration = const Duration(milliseconds: 720),
    this.semanticLabel = 'تم بنجاح',
  });

  final double size;
  final Color? color;

  /// Flip false→true to replay.
  final bool animate;
  final Duration duration;
  final String semanticLabel;

  @override
  State<SukoonAnimatedCheck> createState() => _SukoonAnimatedCheckState();
}

class _SukoonAnimatedCheckState extends State<SukoonAnimatedCheck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion || !widget.animate) {
      _controller.value = widget.animate ? 1 : 0;
    } else if (_controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(SukoonAnimatedCheck old) {
    super.didUpdateWidget(old);
    if (widget.animate && !old.animate) {
      if (context.reduceMotion) {
        _controller.value = 1;
      } else {
        _controller.forward(from: 0);
      }
    } else if (!widget.animate && old.animate) {
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final Color color = widget.color ?? scheme.primary;
    return Semantics(
      container: true,
      label: widget.semanticLabel,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? _) {
          final double t = CurvedAnimation(
            parent: _controller,
            curve: SukoonMotion.travelCurve,
          ).value;
          return CustomPaint(
            size: Size.square(widget.size),
            painter: _CheckPainter(
              t: t,
              color: color,
              seed: scheme.tertiary,
              track: scheme.surfaceContainerHighest,
            ),
          );
        },
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  const _CheckPainter({
    required this.t,
    required this.color,
    required this.seed,
    required this.track,
  });

  final double t;
  final Color color;
  final Color seed;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = Offset(size.width / 2, size.height / 2);
    final double r = size.width / 2 - 4;
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawCircle(c, r, stroke..color = track);
    // Ring draws first (0..0.55), check follows (0.45..1).
    final double ringT = (t / 0.55).clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      math.pi * 2 * ringT,
      false,
      stroke..color = color,
    );
    final double checkT = ((t - 0.45) / 0.55).clamp(0.0, 1.0);
    if (checkT > 0) {
      final Path check = Path()
        ..moveTo(c.dx - r * 0.42, c.dy + r * 0.02)
        ..lineTo(c.dx - r * 0.12, c.dy + r * 0.34)
        ..lineTo(c.dx + r * 0.46, c.dy - r * 0.34);
      for (final metric in check.computeMetrics()) {
        canvas.drawPath(
          metric.extractPath(0, metric.length * checkT),
          stroke..color = color,
        );
        if (checkT < 1) {
          final tangent = metric.getTangentForOffset(metric.length * checkT);
          if (tangent != null) {
            canvas.drawCircle(
              tangent.position,
              size.width * 0.045,
              Paint()..color = seed,
            );
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.t != t || old.color != color;
}

// ---------------------------------------------------------------------------
// Copy button
// ---------------------------------------------------------------------------

/// Copy-to-clipboard button with built-in feedback: icon morphs to a
/// check, haptic tick, and (unless [onCopied] handles it) an Island /
/// toast confirmation.
class SukoonCopyButton extends StatefulWidget {
  const SukoonCopyButton({
    super.key,
    required this.text,
    this.label = 'نسخ',
    this.copiedLabel = 'تم النسخ',
    this.onCopied,
    this.showFeedback = true,
    this.iconOnly = false,
  });

  /// The text placed on the clipboard.
  final String text;
  final String label;
  final String copiedLabel;

  /// Custom feedback hook; when set it replaces the built-in
  /// island/toast (the icon morph still runs).
  final VoidCallback? onCopied;

  final bool showFeedback;
  final bool iconOnly;

  @override
  State<SukoonCopyButton> createState() => _SukoonCopyButtonState();
}

class _SukoonCopyButtonState extends State<SukoonCopyButton> {
  bool _copied = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    unawaited(SukoonHaptics.tick());
    if (!mounted) return;
    setState(() => _copied = true);
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _copied = false);
    });
    if (widget.onCopied != null) {
      widget.onCopied!.call();
    } else if (widget.showFeedback) {
      final bool hasHost =
          context.findAncestorWidgetOfExactType<SukoonIslandHost>() != null;
      if (hasHost) {
        SukoonIsland.success(context, widget.copiedLabel);
      } else if (ScaffoldMessenger.maybeOf(context) != null) {
        SukoonToast.success(context, widget.copiedLabel);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Icon icon = Icon(
      _copied ? Icons.check_rounded : Icons.content_copy_rounded,
      size: 18,
    );
    if (widget.iconOnly) {
      return IconButton(
        tooltip: _copied ? widget.copiedLabel : widget.label,
        onPressed: _copy,
        icon: icon,
      );
    }
    return FilledButton.tonalIcon(
      onPressed: _copy,
      icon: icon,
      label: Text(_copied ? widget.copiedLabel : widget.label),
    );
  }
}

// ---------------------------------------------------------------------------
// Detent sheet
// ---------------------------------------------------------------------------

/// Half / full detent bottom sheet with a petal drag handle, built on
/// [DraggableScrollableSheet] with snap points.
///
/// ```dart
/// showSukoonDetentSheet(context, builder: (context, scroll) =>
///   ListView(controller: scroll, children: [...]));
/// ```
abstract final class SukoonSheetDetents {
  /// Default snap points: half, then near-full.
  static const List<double> halfFull = <double>[0.5, 0.92];

  static Future<T?> show<T>(
    BuildContext context, {
    required Widget Function(BuildContext context, ScrollController scroll)
    builder,
    List<double> detents = halfFull,
    double? initialDetent,
    String? title,
  }) {
    final List<double> sizes =
        detents.map((double d) => d.clamp(0.2, 0.98)).toList()..sort();
    final double initial = (initialDetent ?? sizes.first).clamp(
      sizes.first,
      sizes.last,
    );
    unawaited(SukoonHaptics.tick());
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        final scheme = context.colors;
        return DraggableScrollableSheet(
          expand: false,
          snap: true,
          snapSizes: sizes,
          initialChildSize: initial,
          minChildSize: sizes.first,
          maxChildSize: sizes.last,
          builder: (BuildContext context, ScrollController scroll) {
            return Container(
              decoration: ShapeDecoration(
                color: scheme.surfaceContainerLowest,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(SukoonRadius.xl),
                  ),
                ),
              ),
              child: Column(
                children: <Widget>[
                  const SizedBox(height: SukoonSpacing.sm),
                  Semantics(
                    label: 'مقبض السحب، اسحب لتغيير حجم الورقة',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          width: 44,
                          height: 5,
                          decoration: BoxDecoration(
                            color: scheme.outlineVariant,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        const SizedBox(width: 7),
                        const SukoonSeedDot(size: 6),
                      ],
                    ),
                  ),
                  if (title != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        SukoonSpacing.page,
                        SukoonSpacing.md,
                        SukoonSpacing.page,
                        0,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(title, style: context.textTheme.titleLarge),
                      ),
                    ),
                  Expanded(child: builder(context, scroll)),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// Convenience alias for [SukoonSheetDetents.show].
Future<T?> showSukoonDetentSheet<T>(
  BuildContext context, {
  required Widget Function(BuildContext context, ScrollController scroll)
  builder,
  List<double> detents = SukoonSheetDetents.halfFull,
  double? initialDetent,
  String? title,
}) {
  return SukoonSheetDetents.show<T>(
    context,
    builder: builder,
    detents: detents,
    initialDetent: initialDetent,
    title: title,
  );
}

// ---------------------------------------------------------------------------
// Confetti (extends the existing seed-particle burst)
// ---------------------------------------------------------------------------

/// Seed/petal confetti. Delegates to the existing [SukoonConfetti]
/// burst (golden seeds + petal shards, reduced-motion aware) instead
/// of duplicating a particle system, and adds a celebration variant
/// with the success haptic.
abstract final class SukoonConfettiShapes {
  /// Fire a burst from [origin] (screen centre-ish by default).
  static void burst(BuildContext context, {Offset? origin, int count = 90}) {
    SukoonConfetti.burst(context, origin: origin, count: count);
  }

  /// Burst + success haptic — for completions and milestones.
  static void celebration(BuildContext context, {Offset? origin}) {
    unawaited(SukoonHaptics.success());
    SukoonConfetti.burst(context, origin: origin, count: 130);
  }
}

// ---------------------------------------------------------------------------
// Pull to refresh (seed bloom)
// ---------------------------------------------------------------------------

/// Pull-to-refresh with a sprouting-seed bloom indicator. Unlike the
/// plain [SukoonPullRefresh] (Material spinner), this tracks the
/// overscroll itself so the seed grows with the pull, then blooms
/// while [onRefresh] runs. Works with clamping and bouncing physics.
class SukoonPullToRefresh extends StatefulWidget {
  const SukoonPullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.threshold = 72,
    this.pullLabel = 'اسحب للتحديث',
    this.releaseLabel = 'اترك للتحديث',
    this.refreshingLabel = 'جارٍ التحديث…',
  });

  final Future<void> Function() onRefresh;

  /// Scrollable child.
  final Widget child;

  /// Overscroll distance (logical px) that arms the refresh.
  final double threshold;
  final String pullLabel;
  final String releaseLabel;
  final String refreshingLabel;

  @override
  State<SukoonPullToRefresh> createState() => _SukoonPullToRefreshState();
}

class _SukoonPullToRefreshState extends State<SukoonPullToRefresh> {
  double _pull = 0;
  bool _refreshing = false;
  bool _armed = false;

  bool _onNotification(ScrollNotification n) {
    if (_refreshing) return false;
    double overscroll = 0;
    if (n is OverscrollNotification && n.overscroll < 0) {
      overscroll = -n.overscroll;
    } else if (n.metrics.pixels < n.metrics.minScrollExtent) {
      overscroll = n.metrics.minScrollExtent - n.metrics.pixels;
    }
    if (n is ScrollUpdateNotification || n is OverscrollNotification) {
      final bool armed = overscroll >= widget.threshold;
      if (armed && !_armed) unawaited(SukoonHaptics.tick());
      if (overscroll != _pull || armed != _armed) {
        setState(() {
          _pull = overscroll;
          _armed = armed;
        });
      }
    }
    if (n is ScrollEndNotification) {
      if (_armed) {
        _startRefresh();
      } else if (_pull != 0) {
        setState(() => _pull = 0);
      }
    }
    return false;
  }

  Future<void> _startRefresh() async {
    setState(() {
      _refreshing = true;
      _armed = false;
      _pull = widget.threshold;
    });
    unawaited(SukoonHaptics.seedBloom());
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) {
        setState(() {
          _refreshing = false;
          _pull = 0;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final double progress = (_pull / widget.threshold).clamp(0.0, 1.0);
    final bool visible = _pull > 6 || _refreshing;
    return Stack(
      children: <Widget>[
        NotificationListener<ScrollNotification>(
          onNotification: _onNotification,
          child: widget.child,
        ),
        Positioned(
          top: SukoonSpacing.sm,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: visible ? 1 : 0,
              duration: context.reduceMotion
                  ? Duration.zero
                  : SukoonMotion.quick,
              child: Center(
                child: Semantics(
                  liveRegion: _refreshing,
                  label: _refreshing ? widget.refreshingLabel : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SukoonSpacing.sm,
                      vertical: 6,
                    ),
                    decoration: ShapeDecoration(
                      color: scheme.surfaceContainerLowest,
                      shape: SukoonPetalBorder(
                        radius: 999,
                        seedRadius: 999,
                        side: BorderSide(color: scheme.outlineVariant),
                      ),
                      shadows: <BoxShadow>[
                        BoxShadow(
                          color: scheme.shadow.withValues(alpha: 0.10),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Transform.scale(
                          scale: 0.55 + 0.45 * progress,
                          child: SukoonSeedLoader(
                            size: 26,
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(width: SukoonSpacing.xs),
                        Text(
                          _refreshing
                              ? widget.refreshingLabel
                              : _armed
                              ? widget.releaseLabel
                              : widget.pullLabel,
                          style: context.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
