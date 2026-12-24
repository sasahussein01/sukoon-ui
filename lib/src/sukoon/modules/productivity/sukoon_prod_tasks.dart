// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 productivity module (tasks): a task manager with project
// chips, priorities, swipe-to-complete and due labels, plus a month
// calendar with event dots and a day agenda. Arabic RTL first,
// theme-token driven, reduced-motion aware.

import 'package:flutter/widgets.dart';

import '../../../color_scheme.dart';
import '../../../colors.dart';
import '../../../divider.dart';
import '../../../icons.dart';
import '../../app/sukoon_app.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';
import '../sukoon_module_kit.dart';

/// أولوية المهمة — task priority with Arabic label.
enum SukoonProdPriority {
  low('منخفضة', Icons.arrow_downward_rounded),
  normal('عادية', Icons.remove_rounded),
  high('عالية', Icons.arrow_upward_rounded),
  urgent('عاجلة', Icons.priority_high_rounded);

  const SukoonProdPriority(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// مهمة — one task in the manager.
class SukoonProdTask {
  const SukoonProdTask({
    required this.id,
    required this.title,
    this.project = 'عام',
    this.priority = SukoonProdPriority.normal,
    this.dueLabel,
    this.overdue = false,
    this.done = false,
    this.note,
    this.subtasksDone = 0,
    this.subtasksTotal = 0,
  });

  final String id;
  final String title;
  final String project;
  final SukoonProdPriority priority;

  /// Human due label, e.g. «اليوم ٥ مساءً» or «غدًا».
  final String? dueLabel;
  final bool overdue;
  final bool done;
  final String? note;
  final int subtasksDone;
  final int subtasksTotal;

  bool get hasSubtasks => subtasksTotal > 0;
  double get subtaskFraction =>
      subtasksTotal <= 0 ? 0 : subtasksDone / subtasksTotal;

  SukoonProdTask copyWith({bool? done}) => SukoonProdTask(
    id: id,
    title: title,
    project: project,
    priority: priority,
    dueLabel: dueLabel,
    overdue: overdue,
    done: done ?? this.done,
    note: note,
    subtasksDone: subtasksDone,
    subtasksTotal: subtasksTotal,
  );
}

/// مدير المهام — task manager: project filter chips with counts,
/// priority badges, tap the seed check or swipe to complete, due
/// labels with overdue state, and a calm progress header.
class SukoonProdTaskManager extends StatefulWidget {
  const SukoonProdTaskManager({
    super.key,
    required this.tasks,
    this.title = 'مهام اليوم',
    this.onTaskToggled,
    this.onTaskTap,
    this.onAddTask,
    this.showCompleted = true,
  });

  final List<SukoonProdTask> tasks;
  final String title;
  final void Function(SukoonProdTask task, bool done)? onTaskToggled;
  final ValueChanged<SukoonProdTask>? onTaskTap;
  final VoidCallback? onAddTask;
  final bool showCompleted;

  @override
  State<SukoonProdTaskManager> createState() => _SukoonProdTaskManagerState();
}

class _SukoonProdTaskManagerState extends State<SukoonProdTaskManager> {
  late List<SukoonProdTask> _tasks;
  String _project = 'الكل';

  @override
  void initState() {
    super.initState();
    _tasks = List<SukoonProdTask>.of(widget.tasks);
  }

  @override
  void didUpdateWidget(SukoonProdTaskManager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tasks != widget.tasks) {
      _tasks = List<SukoonProdTask>.of(widget.tasks);
    }
  }

  List<String> get _projects {
    final List<String> seen = <String>['الكل'];
    for (final SukoonProdTask task in _tasks) {
      if (!seen.contains(task.project)) {
        seen.add(task.project);
      }
    }
    return seen;
  }

  List<SukoonProdTask> get _visible {
    final List<SukoonProdTask> filtered = _tasks
        .where(
          (SukoonProdTask t) =>
              (_project == 'الكل' || t.project == _project) &&
              (widget.showCompleted || !t.done),
        )
        .toList();
    // Open tasks first, urgent first within them; done sink calmly.
    filtered.sort((SukoonProdTask a, SukoonProdTask b) {
      if (a.done != b.done) {
        return a.done ? 1 : -1;
      }
      return b.priority.index.compareTo(a.priority.index);
    });
    return filtered;
  }

  int get _doneCount => _tasks.where((SukoonProdTask t) => t.done).length;
  double get _fraction => _tasks.isEmpty ? 0 : _doneCount / _tasks.length;

  void _toggle(SukoonProdTask task, bool done) {
    setState(() {
      final int i = _tasks.indexWhere((SukoonProdTask t) => t.id == task.id);
      if (i >= 0) {
        _tasks[i] = _tasks[i].copyWith(done: done);
      }
    });
    widget.onTaskToggled?.call(task.copyWith(done: done), done);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final List<SukoonProdTask> visible = _visible;
    return SukoonModuleCard(
      seedDot: true,
      semanticLabel:
          '${widget.title}: أنجزت ${sukoonArInt(_doneCount)} من '
          '${sukoonArInt(_tasks.length)} مهام',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonModuleHeader(
            icon: Icons.checklist_rounded,
            title: widget.title,
            subtitle: _tasks.isEmpty
                ? 'يومك خالٍ، استمتع بالهدوء'
                : _doneCount == _tasks.length
                ? 'كل المهام اكتملت، يوم منجز'
                : 'تبقّى ${sukoonArInt(_tasks.length - _doneCount)} مهام',
            trailing: widget.onAddTask == null
                ? null
                : Semantics(
                    button: true,
                    label: 'إضافة مهمة',
                    child: SukoonPressable(
                      onTap: widget.onAddTask,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: ShapeDecoration(
                          color: scheme.primary,
                          shape: const SukoonPetalBorder(
                            radius: 14,
                            seedRadius: 6,
                          ),
                        ),
                        child: Icon(
                          Icons.add_rounded,
                          size: 20,
                          color: scheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: SukoonModuleBar(
                  value: _fraction,
                  semanticLabel: 'إنجاز مهام اليوم',
                ),
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Text(
                sukoonArPercent(_fraction),
                style: context.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                for (final String project in _projects) ...<Widget>[
                  SukoonModuleChip(
                    label: project,
                    selected: _project == project,
                    count: project == 'الكل'
                        ? _tasks.where((t) => !t.done).length
                        : _tasks
                              .where((t) => t.project == project && !t.done)
                              .length,
                    onTap: () => setState(() => _project = project),
                  ),
                  const SizedBox(width: SukoonSpacing.xs),
                ],
              ],
            ),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          if (visible.isEmpty)
            SukoonModuleEmpty(
              message: _project == 'الكل'
                  ? 'لا مهام هنا، بذرة يوم هادئ'
                  : 'لا مهام في مشروع «$_project» حاليًا',
              icon: Icons.checklist_rounded,
            )
          else
            for (int i = 0; i < visible.length; i++) ...<Widget>[
              _TaskRow(
                key: ValueKey<String>(visible[i].id),
                task: visible[i],
                onToggle: (bool done) => _toggle(visible[i], done),
                onTap: widget.onTaskTap == null
                    ? null
                    : () => widget.onTaskTap!(visible[i]),
              ),
              if (i != visible.length - 1)
                Divider(
                  height: 1,
                  color: scheme.outlineVariant.withValues(alpha: 0.55),
                ),
            ],
        ],
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    super.key,
    required this.task,
    required this.onToggle,
    this.onTap,
  });

  final SukoonProdTask task;
  final ValueChanged<bool> onToggle;
  final VoidCallback? onTap;

  Color _priorityColor(ColorScheme scheme) => switch (task.priority) {
    SukoonProdPriority.low => scheme.onSurfaceVariant,
    SukoonProdPriority.normal => scheme.secondary,
    SukoonProdPriority.high => scheme.tertiary,
    SukoonProdPriority.urgent => scheme.error,
  };

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color priorityColor = _priorityColor(scheme);
    final Widget content = Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            button: true,
            checked: task.done,
            label: task.done
                ? 'إلغاء إنجاز ${task.title}'
                : 'إنجاز ${task.title}',
            child: SukoonPressable(
              onTap: () => onToggle(!task.done),
              child: AnimatedContainer(
                duration: sukoonModuleMotion(context, SukoonMotion.quick),
                width: 27,
                height: 27,
                decoration: ShapeDecoration(
                  color: task.done
                      ? scheme.primary
                      : scheme.surfaceContainerLowest,
                  shape: SukoonPetalBorder(
                    radius: 10,
                    seedRadius: 4,
                    side: BorderSide(
                      color: task.done ? scheme.primary : scheme.outline,
                      width: 1.6,
                    ),
                  ),
                ),
                child: task.done
                    ? Icon(
                        Icons.check_rounded,
                        size: 17,
                        color: scheme.onPrimary,
                      )
                    : Center(
                        child: SukoonSeedDot(
                          size: 5,
                          color: scheme.tertiary.withValues(alpha: 0.65),
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(width: SukoonSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  task.title,
                  style: context.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                    decoration: task.done ? TextDecoration.lineThrough : null,
                    color: task.done ? scheme.onSurfaceVariant : null,
                  ),
                ),
                if (task.note != null)
                  Text(
                    task.note!,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: <Widget>[
                    _TaskTag(
                      icon: Icons.folder_outlined,
                      label: task.project,
                      color: scheme.secondary,
                    ),
                    if (task.priority != SukoonProdPriority.normal)
                      _TaskTag(
                        icon: task.priority.icon,
                        label: 'أولوية ${task.priority.label}',
                        color: priorityColor,
                      ),
                    if (task.dueLabel != null)
                      _TaskTag(
                        icon: task.overdue && !task.done
                            ? Icons.alarm_rounded
                            : Icons.schedule_rounded,
                        label: task.dueLabel!,
                        color: task.overdue && !task.done
                            ? scheme.error
                            : scheme.onSurfaceVariant,
                      ),
                    if (task.hasSubtasks)
                      _TaskTag(
                        icon: Icons.account_tree_outlined,
                        label:
                            '${sukoonArInt(task.subtasksDone)}/'
                            '${sukoonArInt(task.subtasksTotal)} فرعية',
                        color: scheme.primary,
                      ),
                  ],
                ),
                if (task.hasSubtasks && !task.done) ...<Widget>[
                  const SizedBox(height: 6),
                  SukoonModuleBar(
                    value: task.subtaskFraction,
                    height: 6,
                    semanticLabel: 'المهام الفرعية لـ ${task.title}',
                  ),
                ],
              ],
            ),
          ),
          if (task.priority == SukoonProdPriority.urgent && !task.done)
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsetsDirectional.only(top: 7),
              decoration: BoxDecoration(
                color: scheme.error,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
    final Widget labelled = Semantics(
      container: true,
      explicitChildNodes: true,
      label:
          'مهمة ${task.title}، مشروع ${task.project}، '
          'أولوية ${task.priority.label}'
          '${task.dueLabel != null ? '، ${task.dueLabel}' : ''}'
          '${task.done ? '، منجزة' : ''}',
      child: content,
    );
    final Widget tappable = onTap == null
        ? labelled
        : SukoonPressable(onTap: onTap, child: labelled);
    // Swipe to complete / reopen; the row stays (no dismissal) so the
    // list never jumps — it simply flips state with a seed bloom.
    return Dismissible(
      key: ValueKey<String>('dismiss-${task.id}'),
      direction: DismissDirection.horizontal,
      confirmDismiss: (DismissDirection direction) async {
        onToggle(!task.done);
        return false;
      },
      background: _SwipeBackground(
        done: task.done,
        alignment: AlignmentDirectional.centerStart,
      ),
      secondaryBackground: _SwipeBackground(
        done: task.done,
        alignment: AlignmentDirectional.centerEnd,
      ),
      child: tappable,
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.done, required this.alignment});

  final bool done;
  final AlignmentDirectional alignment;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Container(
      alignment: alignment,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: SukoonSpacing.md,
      ),
      decoration: ShapeDecoration(
        color: (done ? scheme.secondary : scheme.primary).withValues(
          alpha: 0.14,
        ),
        shape: const SukoonPetalBorder(radius: 16, seedRadius: 6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            done ? Icons.undo_rounded : Icons.check_circle_rounded,
            size: 22,
            color: done ? scheme.secondary : scheme.primary,
          ),
          const SizedBox(width: 6),
          Text(
            done ? 'إعادة فتح' : 'إنجاز',
            style: context.textTheme.labelLarge?.copyWith(
              color: done ? scheme.secondary : scheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskTag extends StatelessWidget {
  const _TaskTag({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 7,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(SukoonRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// حدث في الأجندة — one agenda event.
class SukoonProdEvent {
  const SukoonProdEvent({
    required this.id,
    required this.title,
    required this.day,
    this.timeLabel,
    this.endLabel,
    this.location,
    this.category,
    this.allDay = false,
  });

  final String id;
  final String title;

  /// Day of month (1..31) inside the displayed month.
  final int day;
  final String? timeLabel;
  final String? endLabel;
  final String? location;
  final String? category;
  final bool allDay;
}

/// تقويم الشهر والأجندة — month calendar with event dots, month
/// navigation, and the selected day's agenda underneath.
class SukoonProdCalendarAgenda extends StatefulWidget {
  const SukoonProdCalendarAgenda({
    super.key,
    required this.year,
    required this.month,
    this.events = const <SukoonProdEvent>[],
    this.initialDay,
    this.todayDay,
    this.onDaySelected,
    this.onEventTap,
    this.onMonthChanged,
    this.onAddEvent,
  });

  final int year;

  /// 1..12.
  final int month;
  final List<SukoonProdEvent> events;
  final int? initialDay;

  /// Day number to mark as today (when showing the current month).
  final int? todayDay;
  final ValueChanged<int>? onDaySelected;
  final ValueChanged<SukoonProdEvent>? onEventTap;

  /// (year, month) after navigation.
  final void Function(int year, int month)? onMonthChanged;
  final VoidCallback? onAddEvent;

  static const List<String> monthNames = <String>[
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  /// Saturday-first weekday headers (Arabic week).
  static const List<String> weekdayNames = <String>[
    'السبت',
    'الأحد',
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
  ];

  @override
  State<SukoonProdCalendarAgenda> createState() =>
      _SukoonProdCalendarAgendaState();
}

class _SukoonProdCalendarAgendaState extends State<SukoonProdCalendarAgenda> {
  late int _year;
  late int _month;
  late int _selectedDay;

  @override
  void initState() {
    super.initState();
    _year = widget.year;
    _month = widget.month.clamp(1, 12);
    _selectedDay = widget.initialDay ?? widget.todayDay ?? 1;
  }

  int get _daysInMonth => DateTime(_year, _month + 1, 0).day;

  /// Column of day 1 in a Saturday-first grid (Sat=0 … Fri=6).
  int get _firstColumn {
    final int weekday = DateTime(_year, _month, 1).weekday; // Mon=1..Sun=7
    return (weekday + 1) % 7;
  }

  List<SukoonProdEvent> _eventsOn(int day) =>
      widget.events.where((SukoonProdEvent e) => e.day == day).toList();

  void _shiftMonth(int delta) {
    setState(() {
      _month += delta;
      if (_month > 12) {
        _month = 1;
        _year++;
      } else if (_month < 1) {
        _month = 12;
        _year--;
      }
      _selectedDay = _selectedDay.clamp(1, _daysInMonth);
    });
    widget.onMonthChanged?.call(_year, _month);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final List<Color> palette = sukoonModulePalette(scheme);
    final List<SukoonProdEvent> dayEvents = _eventsOn(_selectedDay);
    final bool isCurrentMonth = _year == widget.year && _month == widget.month;
    return SukoonModuleCard(
      seedDot: true,
      semanticLabel:
          'تقويم ${SukoonProdCalendarAgenda.monthNames[_month - 1]} '
          '${sukoonArInt(_year)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _NavButton(
                icon: Icons.chevron_right_rounded,
                label: 'الشهر السابق',
                onTap: () => _shiftMonth(-1),
              ),
              Expanded(
                child: Column(
                  children: <Widget>[
                    Text(
                      '${SukoonProdCalendarAgenda.monthNames[_month - 1]} '
                      '${sukoonArInt(_year)}',
                      textAlign: TextAlign.center,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${sukoonArInt(widget.events.length)} حدثًا هذا الشهر',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              _NavButton(
                icon: Icons.chevron_left_rounded,
                label: 'الشهر التالي',
                onTap: () => _shiftMonth(1),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          Row(
            children: <Widget>[
              for (final String name in SukoonProdCalendarAgenda.weekdayNames)
                Expanded(
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: name == 'الجمعة'
                          ? scheme.tertiary
                          : scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          _MonthGrid(
            daysInMonth: _daysInMonth,
            firstColumn: _firstColumn,
            selectedDay: _selectedDay,
            todayDay: isCurrentMonth ? widget.todayDay : null,
            eventCount: (int day) => _eventsOn(day).length,
            palette: palette,
            onDayTap: (int day) {
              setState(() => _selectedDay = day);
              widget.onDaySelected?.call(day);
            },
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'أجندة ${sukoonArInt(_selectedDay)} '
                  '${SukoonProdCalendarAgenda.monthNames[_month - 1]}',
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (widget.onAddEvent != null)
                SukoonModuleChip(
                  label: 'حدث جديد',
                  icon: Icons.add_rounded,
                  selected: false,
                  onTap: widget.onAddEvent!,
                ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.xs),
          if (dayEvents.isEmpty)
            const SukoonModuleEmpty(
              message: 'لا أحداث في هذا اليوم، وقت هادئ لك',
              icon: Icons.event_available_outlined,
            )
          else
            for (int i = 0; i < dayEvents.length; i++) ...<Widget>[
              _EventRow(
                event: dayEvents[i],
                color: palette[i % palette.length],
                onTap: widget.onEventTap == null
                    ? null
                    : () => widget.onEventTap!(dayEvents[i]),
              ),
              if (i != dayEvents.length - 1)
                const SizedBox(height: SukoonSpacing.xs),
            ],
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Semantics(
      button: true,
      label: label,
      child: SukoonPressable(
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: ShapeDecoration(
            color: scheme.surfaceContainerLow,
            shape: SukoonPetalBorder(
              radius: 14,
              seedRadius: 6,
              side: BorderSide(color: scheme.outlineVariant),
            ),
          ),
          child: Icon(icon, size: 20, color: scheme.onSurfaceVariant),
        ),
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.daysInMonth,
    required this.firstColumn,
    required this.selectedDay,
    required this.todayDay,
    required this.eventCount,
    required this.palette,
    required this.onDayTap,
  });

  final int daysInMonth;
  final int firstColumn;
  final int selectedDay;
  final int? todayDay;
  final int Function(int day) eventCount;
  final List<Color> palette;
  final ValueChanged<int> onDayTap;

  @override
  Widget build(BuildContext context) {
    final int cells = ((firstColumn + daysInMonth) / 7).ceil() * 7;
    return Column(
      children: <Widget>[
        for (int row = 0; row < cells ~/ 7; row++) ...<Widget>[
          Row(
            children: <Widget>[
              for (int col = 0; col < 7; col++)
                Expanded(
                  child: _DayCell(
                    day: row * 7 + col - firstColumn + 1,
                    daysInMonth: daysInMonth,
                    selected: row * 7 + col - firstColumn + 1 == selectedDay,
                    isToday: row * 7 + col - firstColumn + 1 == todayDay,
                    events: _countFor(row * 7 + col - firstColumn + 1),
                    palette: palette,
                    onTap: onDayTap,
                  ),
                ),
            ],
          ),
          if (row != cells ~/ 7 - 1) const SizedBox(height: 4),
        ],
      ],
    );
  }

  int _countFor(int day) =>
      (day < 1 || day > daysInMonth) ? 0 : eventCount(day);
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.daysInMonth,
    required this.selected,
    required this.isToday,
    required this.events,
    required this.palette,
    required this.onTap,
  });

  final int day;
  final int daysInMonth;
  final bool selected;
  final bool isToday;
  final int events;
  final List<Color> palette;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    if (day < 1 || day > daysInMonth) {
      return const SizedBox(height: 46);
    }
    final ColorScheme scheme = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label:
          'يوم ${sukoonArInt(day)}'
          '${isToday ? '، اليوم' : ''}'
          '${events > 0 ? '، ${sukoonArInt(events)} أحداث' : ''}',
      child: SukoonPressable(
        onTap: () => onTap(day),
        child: AnimatedContainer(
          duration: sukoonModuleMotion(context, SukoonMotion.quick),
          height: 46,
          margin: const EdgeInsetsDirectional.symmetric(horizontal: 2),
          decoration: ShapeDecoration(
            color: selected
                ? scheme.primary
                : isToday
                ? scheme.tertiaryContainer.withValues(alpha: 0.65)
                : Colors.transparent,
            shape: SukoonPetalBorder(
              radius: 15,
              seedRadius: 6,
              side: BorderSide(
                color: isToday && !selected
                    ? scheme.tertiary
                    : Colors.transparent,
                width: 1.4,
              ),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                sukoonArInt(day),
                style: context.textTheme.bodyMedium?.copyWith(
                  fontWeight: selected || isToday
                      ? FontWeight.w800
                      : FontWeight.w500,
                  color: selected ? scheme.onPrimary : null,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 6,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    for (int i = 0; i < events.clamp(0, 3); i++) ...<Widget>[
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: selected
                              ? scheme.tertiaryContainer
                              : palette[i % palette.length],
                          shape: BoxShape.circle,
                        ),
                      ),
                      if (i != events.clamp(0, 3) - 1) const SizedBox(width: 3),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.event, required this.color, this.onTap});

  final SukoonProdEvent event;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Widget row = Container(
      padding: const EdgeInsetsDirectional.all(SukoonSpacing.sm),
      decoration: ShapeDecoration(
        color: scheme.surfaceContainerLow,
        shape: const SukoonPetalBorder(radius: 16, seedRadius: 6),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 4.5,
            height: 44,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: SukoonSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  event.title,
                  style: context.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Wrap(
                  spacing: SukoonSpacing.sm,
                  children: <Widget>[
                    if (event.allDay)
                      _EventMeta(
                        icon: Icons.wb_sunny_outlined,
                        label: 'طوال اليوم',
                        scheme: scheme,
                      )
                    else if (event.timeLabel != null)
                      _EventMeta(
                        icon: Icons.schedule_rounded,
                        label: event.endLabel == null
                            ? event.timeLabel!
                            : '${event.timeLabel} – ${event.endLabel}',
                        scheme: scheme,
                      ),
                    if (event.location != null)
                      _EventMeta(
                        icon: Icons.place_outlined,
                        label: event.location!,
                        scheme: scheme,
                      ),
                    if (event.category != null)
                      _EventMeta(
                        icon: Icons.label_outline_rounded,
                        label: event.category!,
                        scheme: scheme,
                      ),
                  ],
                ),
              ],
            ),
          ),
          SukoonSeedDot(size: 6, color: color),
        ],
      ),
    );
    final Widget labelled = Semantics(
      container: true,
      label:
          'حدث ${event.title}'
          '${event.timeLabel != null ? '، ${event.timeLabel}' : ''}'
          '${event.location != null ? '، في ${event.location}' : ''}',
      button: onTap != null,
      child: row,
    );
    return onTap == null
        ? labelled
        : SukoonPressable(onTap: onTap, child: labelled);
  }
}

class _EventMeta extends StatelessWidget {
  const _EventMeta({
    required this.icon,
    required this.label,
    required this.scheme,
  });

  final IconData icon;
  final String label;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 14, color: scheme.onSurfaceVariant),
        const SizedBox(width: 3),
        Text(
          label,
          style: context.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
