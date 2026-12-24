// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 smart lists: date-time range picker sheet, multi-select list,
// tree view, breadcrumbs, pagination bar, and an avatar stack with
// presence (Pro variant extending the existing SukoonAvatarStack idea
// with status rings + overflow sheet). Arabic RTL first.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../colors.dart';
import '../../../icons.dart';
import '../../../ink_well.dart';
import '../../../material.dart';
import '../../app/sukoon_app.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';
import '../a11y_i18n/sukoon_a11y_i18n.dart' show SukoonDigits, SukoonFormatters;

// ---------------------------------------------------------------------------
// Date-time range picker sheet
// ---------------------------------------------------------------------------

/// نطاق تاريخ ووقت — a date-time range value.
class SukoonDateTimeRange {
  const SukoonDateTimeRange({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  /// المدة — range duration.
  Duration get duration => end.difference(start);

  @override
  bool operator ==(Object other) =>
      other is SukoonDateTimeRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

/// ورقة اختيار نطاق تاريخ ووقت — date-time range picker sheet.
///
/// Month calendar (Arabic month names, Saturday-first weeks), tap start
/// then end, quick-preset chips (today / week / month), and start/end
/// time steppers. Confirms via [onConfirm] with a [SukoonDateTimeRange].
class SukoonDateTimeRangeSheet extends StatefulWidget {
  const SukoonDateTimeRangeSheet({
    super.key,
    this.initialRange,
    this.firstDate,
    this.lastDate,
    this.onConfirm,
    this.onCancel,
  });

  final SukoonDateTimeRange? initialRange;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final ValueChanged<SukoonDateTimeRange>? onConfirm;
  final VoidCallback? onCancel;

  /// عرض الورقة — show as a bottom sheet dialog.
  static Future<SukoonDateTimeRange?> show(
    BuildContext context, {
    SukoonDateTimeRange? initialRange,
  }) {
    return showGeneralDialog<SukoonDateTimeRange>(
      context: context,
      barrierLabel: 'إغلاق',
      barrierColor: Colors.black.withValues(alpha: 0.45),
      pageBuilder: (BuildContext context, _, _) => Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: context.colors.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SukoonDateTimeRangeSheet(
            initialRange: initialRange,
            onConfirm: (SukoonDateTimeRange r) => Navigator.of(context).pop(r),
            onCancel: () => Navigator.of(context).pop(),
          ),
        ),
      ),
    );
  }

  @override
  State<SukoonDateTimeRangeSheet> createState() =>
      _SukoonDateTimeRangeSheetState();
}

class _SukoonDateTimeRangeSheetState extends State<SukoonDateTimeRangeSheet> {
  late DateTime _month;
  DateTime? _startDay;
  DateTime? _endDay;
  int _startHour = 9;
  int _endHour = 17;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    final SukoonDateTimeRange? initial = widget.initialRange;
    _month = DateTime(
      (initial?.start ?? now).year,
      (initial?.start ?? now).month,
    );
    if (initial != null) {
      _startDay = DateTime(
        initial.start.year,
        initial.start.month,
        initial.start.day,
      );
      _endDay = DateTime(initial.end.year, initial.end.month, initial.end.day);
      _startHour = initial.start.hour;
      _endHour = initial.end.hour;
    }
  }

  void _tapDay(DateTime day) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_startDay == null || (_startDay != null && _endDay != null)) {
        _startDay = day;
        _endDay = null;
      } else if (day.isBefore(_startDay!)) {
        _endDay = _startDay;
        _startDay = day;
      } else {
        _endDay = day;
      }
    });
  }

  void _preset(String kind) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    setState(() {
      switch (kind) {
        case 'today':
          _startDay = today;
          _endDay = today;
        case 'week':
          _startDay = today;
          _endDay = today.add(const Duration(days: 6));
        case 'month':
          _startDay = DateTime(now.year, now.month);
          _endDay = DateTime(now.year, now.month + 1, 0);
      }
      _month = DateTime(_startDay!.year, _startDay!.month);
    });
  }

  SukoonDateTimeRange? get _range {
    if (_startDay == null) return null;
    final DateTime endDay = _endDay ?? _startDay!;
    return SukoonDateTimeRange(
      start: DateTime(
        _startDay!.year,
        _startDay!.month,
        _startDay!.day,
        _startHour,
      ),
      end: DateTime(endDay.year, endDay.month, endDay.day, _endHour),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final SukoonDateTimeRange? range = _range;
    return Semantics(
      container: true,
      label: 'اختيار نطاق تاريخ ووقت',
      child: Padding(
        padding: const EdgeInsets.all(SukoonSpacing.page),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'نطاق التاريخ والوقت',
                    style: context.textTheme.titleLarge,
                  ),
                ),
                if (widget.onCancel != null)
                  Semantics(
                    button: true,
                    label: 'إغلاق',
                    child: GestureDetector(
                      onTap: widget.onCancel,
                      child: Icon(Icons.close, color: colors.onSurfaceVariant),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: SukoonSpacing.md),
            Wrap(
              spacing: SukoonSpacing.xs,
              children: <Widget>[
                _presetChip(context, 'اليوم', 'today'),
                _presetChip(context, 'هذا الأسبوع', 'week'),
                _presetChip(context, 'هذا الشهر', 'month'),
              ],
            ),
            const SizedBox(height: SukoonSpacing.md),
            Row(
              children: <Widget>[
                _monthNav(context, Icons.chevron_right, 'الشهر السابق', -1),
                Expanded(
                  child: Text(
                    '${SukoonFormatters.monthName(_month.month)} '
                    '${SukoonDigits.toArabic('${_month.year}')}',
                    textAlign: TextAlign.center,
                    style: context.textTheme.titleMedium,
                  ),
                ),
                _monthNav(context, Icons.chevron_left, 'الشهر التالي', 1),
              ],
            ),
            const SizedBox(height: SukoonSpacing.xs),
            _weekdayHeader(context),
            _calendarGrid(context),
            const SizedBox(height: SukoonSpacing.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: _timeStepper(
                    context,
                    label: 'وقت البدء',
                    hour: _startHour,
                    onChanged: (int h) => setState(() => _startHour = h),
                  ),
                ),
                const SizedBox(width: SukoonSpacing.sm),
                Expanded(
                  child: _timeStepper(
                    context,
                    label: 'وقت الانتهاء',
                    hour: _endHour,
                    onChanged: (int h) => setState(() => _endHour = h),
                  ),
                ),
              ],
            ),
            const SizedBox(height: SukoonSpacing.md),
            if (range != null)
              Container(
                padding: const EdgeInsets.all(SukoonSpacing.md),
                decoration: ShapeDecoration(
                  color: colors.primaryContainer.withValues(alpha: 0.6),
                  shape: const SukoonPetalBorder(radius: SukoonRadius.md),
                ),
                child: Row(
                  children: <Widget>[
                    const SukoonSeedDot(size: 9),
                    const SizedBox(width: SukoonSpacing.xs),
                    Expanded(
                      child: Text(
                        '${SukoonFormatters.date(range.start, withWeekday: false)} '
                        '${SukoonFormatters.time(range.start)} ← '
                        '${SukoonFormatters.date(range.end, withWeekday: false)} '
                        '${SukoonFormatters.time(range.end)}',
                        style: context.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: SukoonSpacing.md),
            Semantics(
              button: true,
              enabled: range != null,
              label: 'تأكيد النطاق',
              child: Material(
                color: range == null
                    ? colors.surfaceContainerHighest
                    : colors.primary,
                shape: const SukoonPetalBorder(radius: SukoonRadius.md),
                child: InkWell(
                  customBorder: const SukoonPetalBorder(
                    radius: SukoonRadius.md,
                  ),
                  onTap: range == null
                      ? null
                      : () => widget.onConfirm?.call(range),
                  child: SizedBox(
                    height: 54,
                    child: Center(
                      child: Text(
                        'تأكيد',
                        style: context.textTheme.titleMedium?.copyWith(
                          color: range == null
                              ? colors.onSurfaceVariant
                              : colors.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _presetChip(BuildContext context, String label, String kind) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: () => _preset(kind),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: SukoonSpacing.md,
            vertical: SukoonSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Text(label, style: context.textTheme.labelLarge),
        ),
      ),
    );
  }

  Widget _monthNav(
    BuildContext context,
    IconData icon,
    String label,
    int delta,
  ) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: () => setState(
          () => _month = DateTime(_month.year, _month.month + delta),
        ),
        child: Container(
          width: 40,
          height: 40,
          decoration: ShapeDecoration(
            color: context.colors.surfaceContainer,
            shape: const SukoonPetalBorder(radius: SukoonRadius.sm),
          ),
          child: Icon(icon, color: context.colors.onSurfaceVariant),
        ),
      ),
    );
  }

  Widget _weekdayHeader(BuildContext context) {
    // Saturday-first week.
    const List<String> names = <String>[
      'السبت',
      'الأحد',
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
    ];
    return Row(
      children: <Widget>[
        for (final String name in names)
          Expanded(
            child: Text(
              name,
              textAlign: TextAlign.center,
              style: context.textTheme.labelSmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }

  Widget _calendarGrid(BuildContext context) {
    final colors = context.colors;
    final DateTime first = DateTime(_month.year, _month.month);
    final int daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    // Saturday = weekday 6. Offset of the 1st in a Saturday-first grid.
    final int offset = (first.weekday + 1) % 7;
    final int cells = ((offset + daysInMonth + 6) ~/ 7) * 7;
    final DateTime today = DateTime.now();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
      ),
      itemCount: cells,
      itemBuilder: (BuildContext context, int i) {
        final int dayNum = i - offset + 1;
        if (dayNum < 1 || dayNum > daysInMonth) {
          return const SizedBox.shrink();
        }
        final DateTime day = DateTime(_month.year, _month.month, dayNum);
        final bool isStart = day == _startDay;
        final bool isEnd = day == _endDay;
        final bool inRange =
            _startDay != null &&
            _endDay != null &&
            day.isAfter(_startDay!) &&
            day.isBefore(_endDay!);
        final bool isToday =
            day.year == today.year &&
            day.month == today.month &&
            day.day == today.day;
        final bool disabled =
            (widget.firstDate != null && day.isBefore(widget.firstDate!)) ||
            (widget.lastDate != null && day.isAfter(widget.lastDate!));
        return Semantics(
          button: true,
          selected: isStart || isEnd,
          label: SukoonFormatters.date(day),
          child: GestureDetector(
            onTap: disabled ? null : () => _tapDay(day),
            child: Container(
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                color: isStart || isEnd
                    ? colors.primary
                    : inRange
                    ? colors.primaryContainer
                    : Colors.transparent,
                shape: SukoonPetalBorder(
                  radius: SukoonRadius.sm,
                  side: isToday && !isStart && !isEnd
                      ? BorderSide(color: colors.secondary, width: 1.6)
                      : BorderSide.none,
                ),
              ),
              child: Text(
                SukoonDigits.toArabic('$dayNum'),
                style: context.textTheme.bodyMedium?.copyWith(
                  color: disabled
                      ? colors.onSurfaceVariant.withValues(alpha: 0.4)
                      : isStart || isEnd
                      ? colors.onPrimary
                      : colors.onSurface,
                  fontWeight: isStart || isEnd
                      ? FontWeight.w700
                      : FontWeight.w400,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _timeStepper(
    BuildContext context, {
    required String label,
    required int hour,
    required ValueChanged<int> onChanged,
  }) {
    final colors = context.colors;
    final String shown = SukoonFormatters.time(DateTime(2026, 1, 1, hour));
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SukoonSpacing.sm,
        vertical: SukoonSpacing.xs,
      ),
      decoration: ShapeDecoration(
        color: colors.surfaceContainerLow,
        shape: SukoonPetalBorder(
          radius: SukoonRadius.md,
          side: BorderSide(color: colors.outlineVariant),
        ),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  label,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                Text(shown, style: context.textTheme.titleSmall),
              ],
            ),
          ),
          _stepButton(
            context,
            Icons.remove,
            'تقليل $label',
            () => onChanged((hour + 23) % 24),
          ),
          _stepButton(
            context,
            Icons.add,
            'زيادة $label',
            () => onChanged((hour + 1) % 24),
          ),
        ],
      ),
    );
  }

  Widget _stepButton(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          width: 32,
          height: 32,
          margin: const EdgeInsetsDirectional.only(start: SukoonSpacing.xxs),
          decoration: ShapeDecoration(
            color: context.colors.surfaceContainer,
            shape: const SukoonPetalBorder(radius: SukoonRadius.xs),
          ),
          child: Icon(icon, size: 18, color: context.colors.primary),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Multi-select list
// ---------------------------------------------------------------------------

/// خيار قابل للتحديد المتعدد — one multi-select option.
class SukoonMultiSelectOption<T> {
  const SukoonMultiSelectOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.icon,
    this.enabled = true,
  });

  final T value;
  final String label;
  final String? subtitle;
  final IconData? icon;
  final bool enabled;
}

/// قائمة تحديد متعدد — multi-select list with select-all + count header.
class SukoonMultiSelectList<T> extends StatefulWidget {
  const SukoonMultiSelectList({
    super.key,
    required this.options,
    this.initialSelected = const <Never>{},
    this.maxSelected,
    this.onChanged,
  });

  final List<SukoonMultiSelectOption<T>> options;
  final Set<T> initialSelected;

  /// حد أقصى للتحديد — selection cap.
  final int? maxSelected;
  final ValueChanged<Set<T>>? onChanged;

  @override
  State<SukoonMultiSelectList> createState() =>
      _SukoonMultiSelectListState<T>();
}

class _SukoonMultiSelectListState<T> extends State<SukoonMultiSelectList<T>> {
  late final Set<T> _selected = Set<T>.of(widget.initialSelected);

  void _toggle(SukoonMultiSelectOption<T> option) {
    if (!option.enabled) return;
    HapticFeedback.selectionClick();
    setState(() {
      if (_selected.contains(option.value)) {
        _selected.remove(option.value);
      } else if (widget.maxSelected == null ||
          _selected.length < widget.maxSelected!) {
        _selected.add(option.value);
      }
    });
    widget.onChanged?.call(Set<T>.unmodifiable(_selected));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final int enabledCount = widget.options
        .where((SukoonMultiSelectOption<T> o) => o.enabled)
        .length;
    final bool allSelected =
        _selected.length >= enabledCount &&
        enabledCount > 0 &&
        (widget.maxSelected == null || widget.maxSelected! >= enabledCount);
    return Semantics(
      container: true,
      label:
          'تحديد متعدد: ${_selected.length} محدد من ${widget.options.length}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                'حُدّد ${SukoonDigits.toArabic('${_selected.length}')} من '
                '${SukoonDigits.toArabic('${widget.options.length}')}',
                style: context.textTheme.labelLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Semantics(
                button: true,
                label: allSelected ? 'إلغاء تحديد الكل' : 'تحديد الكل',
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      if (allSelected) {
                        _selected.clear();
                      } else {
                        for (final SukoonMultiSelectOption<T> o
                            in widget.options) {
                          if (o.enabled &&
                              (widget.maxSelected == null ||
                                  _selected.length < widget.maxSelected!)) {
                            _selected.add(o.value);
                          }
                        }
                      }
                    });
                    widget.onChanged?.call(Set<T>.unmodifiable(_selected));
                  },
                  child: Text(
                    allSelected ? 'إلغاء الكل' : 'تحديد الكل',
                    style: context.textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          for (final SukoonMultiSelectOption<T> option
              in widget.options) ...<Widget>[
            _optionTile(context, option),
            const SizedBox(height: SukoonSpacing.xs),
          ],
        ],
      ),
    );
  }

  Widget _optionTile(BuildContext context, SukoonMultiSelectOption<T> option) {
    final colors = context.colors;
    final bool selected = _selected.contains(option.value);
    final bool capReached =
        !selected &&
        widget.maxSelected != null &&
        _selected.length >= widget.maxSelected!;
    return Semantics(
      button: true,
      selected: selected,
      enabled: option.enabled && !capReached,
      label: option.label,
      child: Material(
        color: selected
            ? colors.primaryContainer.withValues(alpha: 0.6)
            : colors.surfaceContainerLow,
        shape: SukoonPetalBorder(
          radius: SukoonRadius.md,
          side: BorderSide(
            color: selected ? colors.primary : colors.outlineVariant,
          ),
        ),
        child: InkWell(
          customBorder: const SukoonPetalBorder(radius: SukoonRadius.md),
          onTap: option.enabled && !capReached ? () => _toggle(option) : null,
          child: Opacity(
            opacity: option.enabled && !capReached ? 1 : 0.45,
            child: Padding(
              padding: const EdgeInsets.all(SukoonSpacing.md),
              child: Row(
                children: <Widget>[
                  AnimatedContainer(
                    duration: SukoonMotion.quick,
                    width: 26,
                    height: 26,
                    decoration: ShapeDecoration(
                      color: selected ? colors.primary : Colors.transparent,
                      shape: SukoonPetalBorder(
                        radius: 8,
                        side: BorderSide(
                          color: selected ? colors.primary : colors.outline,
                          width: 1.6,
                        ),
                      ),
                    ),
                    child: selected
                        ? Icon(Icons.check, size: 17, color: colors.onPrimary)
                        : null,
                  ),
                  if (option.icon != null) ...<Widget>[
                    const SizedBox(width: SukoonSpacing.sm),
                    Icon(option.icon, color: colors.onSurfaceVariant),
                  ],
                  const SizedBox(width: SukoonSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(option.label, style: context.textTheme.bodyLarge),
                        if (option.subtitle != null)
                          Text(
                            option.subtitle!,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (selected) const SukoonSeedDot(size: 8),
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
// Tree view
// ---------------------------------------------------------------------------

/// عقدة شجرة — one tree node.
class SukoonTreeNode<T> {
  const SukoonTreeNode({
    required this.id,
    required this.label,
    this.value,
    this.icon,
    this.children = const <SukoonTreeNode<dynamic>>[],
    this.initiallyExpanded = false,
  });

  final String id;
  final String label;
  final T? value;
  final IconData? icon;
  final List<SukoonTreeNode<dynamic>> children;
  final bool initiallyExpanded;

  /// هل ورقة — leaf node.
  bool get isLeaf => children.isEmpty;
}

/// عرض شجري قابل للطي — expandable tree view with indent guides.
class SukoonTreeView<T> extends StatefulWidget {
  const SukoonTreeView({
    super.key,
    required this.roots,
    this.onNodeTap,
    this.selectedId,
  });

  final List<SukoonTreeNode<T>> roots;
  final ValueChanged<SukoonTreeNode<dynamic>>? onNodeTap;
  final String? selectedId;

  @override
  State<SukoonTreeView> createState() => _SukoonTreeViewState<T>();
}

class _SukoonTreeViewState<T> extends State<SukoonTreeView<T>> {
  final Set<String> _expanded = <String>{};

  @override
  void initState() {
    super.initState();
    void seed(List<SukoonTreeNode<dynamic>> nodes) {
      for (final SukoonTreeNode<dynamic> n in nodes) {
        if (n.initiallyExpanded) _expanded.add(n.id);
        seed(n.children);
      }
    }

    seed(widget.roots);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'عرض شجري',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final SukoonTreeNode<T> root in widget.roots)
            _node(context, root, 0),
        ],
      ),
    );
  }

  Widget _node(BuildContext context, SukoonTreeNode<dynamic> node, int depth) {
    final colors = context.colors;
    final bool expanded = _expanded.contains(node.id);
    final bool selected = node.id == widget.selectedId;
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          button: true,
          selected: selected,
          label: node.isLeaf
              ? node.label
              : '${node.label}، ${expanded ? 'مفتوح' : 'مغلق'}، '
                    '${node.children.length} عنصر',
          child: Material(
            color: selected
                ? colors.primaryContainer.withValues(alpha: 0.6)
                : Colors.transparent,
            shape: const SukoonPetalBorder(radius: SukoonRadius.sm),
            child: InkWell(
              customBorder: const SukoonPetalBorder(radius: SukoonRadius.sm),
              onTap: () {
                HapticFeedback.selectionClick();
                if (!node.isLeaf) {
                  setState(() {
                    if (expanded) {
                      _expanded.remove(node.id);
                    } else {
                      _expanded.add(node.id);
                    }
                  });
                }
                widget.onNodeTap?.call(node);
              },
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  SukoonSpacing.sm + depth * SukoonSpacing.lg,
                  SukoonSpacing.xs,
                  SukoonSpacing.sm,
                  SukoonSpacing.xs,
                ),
                child: Row(
                  children: <Widget>[
                    if (node.isLeaf)
                      const SizedBox(width: 24, child: SukoonSeedDot(size: 6))
                    else
                      AnimatedRotation(
                        turns: expanded ? 0.25 : 0,
                        duration: reduce ? Duration.zero : SukoonMotion.quick,
                        child: Icon(
                          Icons.chevron_left,
                          size: 22,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    const SizedBox(width: SukoonSpacing.xs),
                    Icon(
                      node.icon ??
                          (node.isLeaf
                              ? Icons.description_outlined
                              : expanded
                              ? Icons.folder_open_outlined
                              : Icons.folder_outlined),
                      size: 20,
                      color: selected
                          ? colors.primary
                          : colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: SukoonSpacing.xs),
                    Expanded(
                      child: Text(
                        node.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodyLarge?.copyWith(
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                    if (!node.isLeaf)
                      Text(
                        SukoonDigits.toArabic('${node.children.length}'),
                        style: context.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedCrossFade(
          duration: reduce ? Duration.zero : SukoonMotion.travel,
          crossFadeState: expanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          firstChild: const SizedBox.shrink(),
          secondChild: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final SukoonTreeNode<dynamic> child in node.children)
                _node(context, child, depth + 1),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Breadcrumbs
// ---------------------------------------------------------------------------

/// عنصر مسار تنقّل — one breadcrumb item.
class SukoonBreadcrumbItem {
  const SukoonBreadcrumbItem({required this.label, this.icon});

  final String label;
  final IconData? icon;
}

/// مسار تنقّل — breadcrumbs with seed separators and overflow collapse.
class SukoonBreadcrumbs extends StatelessWidget {
  const SukoonBreadcrumbs({
    super.key,
    required this.items,
    this.onTap,
    this.maxVisible = 4,
  });

  final List<SukoonBreadcrumbItem> items;
  final ValueChanged<int>? onTap;

  /// أقصى عناصر ظاهرة قبل الطي — collapse middle beyond this.
  final int maxVisible;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bool collapsed = items.length > maxVisible;
    final List<int> visible = collapsed
        ? <int>[0, -1, items.length - 2, items.length - 1]
        : List<int>.generate(items.length, (int i) => i);
    return Semantics(
      container: true,
      label:
          'مسار التنقل: ${items.map((SukoonBreadcrumbItem i) => i.label).join(' ثم ')}',
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (int v = 0; v < visible.length; v++) ...<Widget>[
              if (v > 0) ...<Widget>[
                const SizedBox(width: SukoonSpacing.xs),
                Icon(
                  Icons.chevron_left,
                  size: 16,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: SukoonSpacing.xs),
              ],
              if (visible[v] == -1)
                Text(
                  '…',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                )
              else
                _crumb(context, visible[v]),
            ],
          ],
        ),
      ),
    );
  }

  Widget _crumb(BuildContext context, int index) {
    final colors = context.colors;
    final SukoonBreadcrumbItem item = items[index];
    final bool isLast = index == items.length - 1;
    return Semantics(
      button: !isLast,
      selected: isLast,
      label: item.label,
      child: GestureDetector(
        onTap: isLast ? null : () => onTap?.call(index),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: SukoonSpacing.sm,
            vertical: SukoonSpacing.xxs,
          ),
          decoration: BoxDecoration(
            color: isLast ? colors.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (item.icon != null) ...<Widget>[
                Icon(
                  item.icon,
                  size: 16,
                  color: isLast
                      ? colors.onPrimaryContainer
                      : colors.onSurfaceVariant,
                ),
                const SizedBox(width: SukoonSpacing.xxs),
              ],
              if (isLast) ...<Widget>[
                const SukoonSeedDot(size: 6),
                const SizedBox(width: SukoonSpacing.xxs),
              ],
              Text(
                item.label,
                style: context.textTheme.labelLarge?.copyWith(
                  color: isLast
                      ? colors.onPrimaryContainer
                      : colors.onSurfaceVariant,
                  fontWeight: isLast ? FontWeight.w700 : FontWeight.w400,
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
// Pagination
// ---------------------------------------------------------------------------

/// شريط ترقيم صفحات — pagination bar with ellipsis windowing.
class SukoonPaginationBar extends StatelessWidget {
  const SukoonPaginationBar({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
    this.siblingCount = 1,
  });

  /// الصفحة الحالية (تبدأ من ١) — current page, 1-based.
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;

  /// صفحات مجاورة ظاهرة — siblings shown around the current page.
  final int siblingCount;

  /// حساب نافذة الصفحات — page window with -1 for ellipsis (pure).
  static List<int> pageWindow(int current, int total, int siblings) {
    if (total <= 0) return const <int>[];
    final Set<int> pages = <int>{1, total};
    for (int p = current - siblings; p <= current + siblings; p++) {
      if (p >= 1 && p <= total) pages.add(p);
    }
    final List<int> sorted = pages.toList()..sort();
    final List<int> out = <int>[];
    for (int i = 0; i < sorted.length; i++) {
      if (i > 0 && sorted[i] - sorted[i - 1] > 1) out.add(-1);
      out.add(sorted[i]);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final List<int> window = pageWindow(currentPage, totalPages, siblingCount);
    return Semantics(
      container: true,
      label: 'ترقيم الصفحات: صفحة $currentPage من $totalPages',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          _navButton(
            context,
            icon: Icons.chevron_right,
            label: 'الصفحة السابقة',
            enabled: currentPage > 1,
            onTap: () => onPageChanged(currentPage - 1),
          ),
          for (final int page in window) ...<Widget>[
            const SizedBox(width: SukoonSpacing.xxs),
            if (page == -1)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SukoonSpacing.xxs,
                ),
                child: Text(
                  '…',
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              )
            else
              _pageButton(context, page),
          ],
          const SizedBox(width: SukoonSpacing.xxs),
          _navButton(
            context,
            icon: Icons.chevron_left,
            label: 'الصفحة التالية',
            enabled: currentPage < totalPages,
            onTap: () => onPageChanged(currentPage + 1),
          ),
        ],
      ),
    );
  }

  Widget _pageButton(BuildContext context, int page) {
    final colors = context.colors;
    final bool current = page == currentPage;
    return Semantics(
      button: true,
      selected: current,
      label: 'صفحة ${SukoonDigits.toArabic('$page')}',
      child: Material(
        color: current ? colors.primary : colors.surfaceContainerLow,
        shape: SukoonPetalBorder(
          radius: SukoonRadius.sm,
          side: BorderSide(
            color: current ? colors.primary : colors.outlineVariant,
          ),
        ),
        child: InkWell(
          customBorder: const SukoonPetalBorder(radius: SukoonRadius.sm),
          onTap: current
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onPageChanged(page);
                },
          child: SizedBox(
            width: 42,
            height: 42,
            child: Center(
              child: Text(
                SukoonDigits.toArabic('$page'),
                style: context.textTheme.labelLarge?.copyWith(
                  color: current ? colors.onPrimary : colors.onSurface,
                  fontWeight: current ? FontWeight.w800 : FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    final colors = context.colors;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Material(
        color: colors.surfaceContainerLow,
        shape: SukoonPetalBorder(
          radius: SukoonRadius.sm,
          side: BorderSide(color: colors.outlineVariant),
        ),
        child: InkWell(
          customBorder: const SukoonPetalBorder(radius: SukoonRadius.sm),
          onTap: enabled ? onTap : null,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(
              icon,
              color: enabled
                  ? colors.onSurface
                  : colors.onSurfaceVariant.withValues(alpha: 0.4),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Avatar stack pro + presence
// ---------------------------------------------------------------------------

/// حالة الحضور — presence status.
enum SukoonPresenceStatus {
  /// متصل — online.
  online('متصل', Color(0xFF2E9E5B)),

  /// مشغول — busy.
  busy('مشغول', Color(0xFFD64545)),

  /// بعيد — away.
  away('بعيد', Color(0xFFE0A32E)),

  /// غير متصل — offline.
  offline('غير متصل', Color(0xFF9AA5A0));

  const SukoonPresenceStatus(this.arabicLabel, this.color);

  final String arabicLabel;
  final Color color;
}

/// شخص في مكدّس الصور — one person in the avatar stack.
class SukoonStackPerson {
  const SukoonStackPerson({
    required this.name,
    this.image,
    this.presence = SukoonPresenceStatus.offline,
    this.colorSeed,
  });

  final String name;

  /// صورة اختيارية — optional avatar image widget.
  final Widget? image;
  final SukoonPresenceStatus presence;

  /// بذرة لون الأحرف — initials colour seed.
  final int? colorSeed;
}

/// مكدّس صور بحضور — avatar stack Pro with presence rings + overflow.
///
/// Extends the existing SukoonAvatarStack idea: each avatar carries a
/// presence dot, overflow collapses into a +N seed chip, and tapping
/// the stack (or the chip) opens a member list sheet via [onTap] /
/// built-in dialog when [onTap] is null.
class SukoonAvatarStackPro extends StatelessWidget {
  const SukoonAvatarStackPro({
    super.key,
    required this.people,
    this.maxVisible = 4,
    this.size = 44,
    this.onTap,
    this.showOnlineCount = false,
  });

  final List<SukoonStackPerson> people;
  final int maxVisible;
  final double size;
  final VoidCallback? onTap;
  final bool showOnlineCount;

  static const List<Color> _initialsPalette = <Color>[
    Color(0xFF0B6552),
    Color(0xFFB57E24),
    Color(0xFF3E7CB1),
    Color(0xFFB14E6B),
    Color(0xFF7A5EA8),
    Color(0xFF5B8C5A),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final int visible = people.length.clamp(0, maxVisible);
    final int overflow = people.length - visible;
    final int online = people
        .where(
          (SukoonStackPerson p) => p.presence == SukoonPresenceStatus.online,
        )
        .length;
    final double overlap = size * 0.32;
    final double width =
        size +
        (visible - 1).clamp(0, 99) * (size - overlap) +
        (overflow > 0 ? size - overlap : 0);
    return Semantics(
      button: true,
      label: '${people.length} شخص، $online متصل الآن',
      child: GestureDetector(
        onTap: onTap ?? () => _showMembers(context),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              width: width,
              height: size,
              child: Stack(
                children: <Widget>[
                  for (int i = 0; i < visible; i++)
                    PositionedDirectional(
                      start: i * (size - overlap),
                      child: _avatar(context, people[i]),
                    ),
                  if (overflow > 0)
                    PositionedDirectional(
                      start: visible * (size - overlap),
                      child: Container(
                        width: size,
                        height: size,
                        decoration: BoxDecoration(
                          color: colors.secondaryContainer,
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.surface, width: 2.5),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '+${SukoonDigits.toArabic('$overflow')}',
                          style: context.textTheme.labelLarge?.copyWith(
                            color: colors.onSecondaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (showOnlineCount) ...<Widget>[
              const SizedBox(width: SukoonSpacing.sm),
              Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: Color(0xFF2E9E5B),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: SukoonSpacing.xxs),
              Text(
                '${SukoonDigits.toArabic('$online')} متصل',
                style: context.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _avatar(BuildContext context, SukoonStackPerson person) {
    final colors = context.colors;
    final Color bg =
        _initialsPalette[(person.colorSeed ?? person.name.hashCode).abs() %
            _initialsPalette.length];
    final String initials = person.name.trim().isEmpty
        ? '؟'
        : person.name.trim().characters.first;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: <Widget>[
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: bg,
              shape: BoxShape.circle,
              border: Border.all(color: colors.surface, width: 2.5),
            ),
            clipBehavior: Clip.antiAlias,
            alignment: Alignment.center,
            child:
                person.image ??
                Text(
                  initials,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: size * 0.42,
                    fontWeight: FontWeight.w700,
                  ),
                ),
          ),
          PositionedDirectional(
            end: 1,
            bottom: 1,
            child: Container(
              width: size * 0.3,
              height: size * 0.3,
              decoration: BoxDecoration(
                color: person.presence.color,
                shape: BoxShape.circle,
                border: Border.all(color: colors.surface, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMembers(BuildContext context) {
    showGeneralDialog<void>(
      context: context,
      barrierLabel: 'إغلاق',
      barrierColor: Colors.black.withValues(alpha: 0.45),
      pageBuilder: (BuildContext context, _, _) => Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: context.colors.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(SukoonSpacing.page),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'الأعضاء (${SukoonDigits.toArabic('${people.length}')})',
                  style: context.textTheme.titleLarge,
                ),
                const SizedBox(height: SukoonSpacing.md),
                for (final SukoonStackPerson person in people)
                  Padding(
                    padding: const EdgeInsets.only(bottom: SukoonSpacing.sm),
                    child: Row(
                      children: <Widget>[
                        _avatar(context, person),
                        const SizedBox(width: SukoonSpacing.sm),
                        Expanded(
                          child: Text(
                            person.name,
                            style: context.textTheme.bodyLarge,
                          ),
                        ),
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: person.presence.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: SukoonSpacing.xxs),
                        Text(
                          person.presence.arabicLabel,
                          style: context.textTheme.labelMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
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
