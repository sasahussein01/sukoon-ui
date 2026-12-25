// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// table_calendar in Sukoon identity: Arabic locale, Friday/Saturday
// weekend (Arab default), golden seed-dot event markers, petal
// selection. Call SukoonCalendar.ensureLocale() once (intl date
// formatting data) — or pass locale: 'en_US' to skip it.

import 'package:flutter/material.dart' as fm;
import 'package:intl/date_symbol_data_local.dart';
import 'package:sukoon_ui/sukoon_ui.dart';
import 'package:table_calendar/table_calendar.dart';

/// مفتاح يوم — normalize a DateTime to a date-only key (pure, tested).
DateTime sukoonDayKey(DateTime day) => DateTime(day.year, day.month, day.day);

/// هل نفس اليوم؟ — same calendar day check (pure, tested).
bool sukoonIsSameDay(DateTime? a, DateTime? b) =>
    a != null && b != null && sukoonDayKey(a) == sukoonDayKey(b);

/// عدد علامات البذرة ليوم — seed markers shown for [count] events,
/// capped at 3 so busy days stay calm (pure, tested).
int sukoonCalendarMarkerCount(int count) => count.clamp(0, 3);

/// تقويم سكون — Arabic-first calendar with seed markers.
///
/// ```dart
/// await SukoonCalendar.ensureLocale();
/// SukoonCalendar(
///   events: {DateTime(2026, 12, 25): ['اجتماع', 'تسليم']},
///   onDaySelected: (day, events) => ...,
/// )
/// ```
class SukoonCalendar extends StatefulWidget {
  const SukoonCalendar({
    super.key,
    this.events = const <DateTime, List<String>>{},
    this.selectedDay,
    this.focusedDay,
    this.firstDay,
    this.lastDay,
    this.onDaySelected,
    this.locale = 'ar_EG',
    this.weekendDays = const <int>[DateTime.friday, DateTime.saturday],
    this.showFormatButton = false,
    this.startingDayOfWeek = StartingDayOfWeek.saturday,
  });

  /// Day → event labels (keys normalized internally; time ignored).
  final Map<DateTime, List<String>> events;
  final DateTime? selectedDay;
  final DateTime? focusedDay;
  final DateTime? firstDay;
  final DateTime? lastDay;

  /// Called with the day and its event labels.
  final void Function(DateTime day, List<String> events)? onDaySelected;
  final String locale;

  /// Arab weekend by default (Fri/Sat); pass [DateTime.saturday,
  /// DateTime.sunday] for a Western weekend.
  final List<int> weekendDays;
  final bool showFormatButton;
  final StartingDayOfWeek startingDayOfWeek;

  /// Load intl date-formatting data for [locale] (idempotent, guarded).
  static Future<void> ensureLocale([String locale = 'ar_EG']) async {
    try {
      await initializeDateFormatting(locale);
    } catch (_) {
      // Guarded: calendar still renders with default formatting.
    }
  }

  @override
  State<SukoonCalendar> createState() => _SukoonCalendarState();
}

class _SukoonCalendarState extends State<SukoonCalendar> {
  late DateTime _focused;
  DateTime? _selected;
  late Map<DateTime, List<String>> _events;

  @override
  void initState() {
    super.initState();
    _focused = widget.focusedDay ?? widget.selectedDay ?? DateTime.now();
    _selected = widget.selectedDay;
    _normalizeEvents();
  }

  @override
  void didUpdateWidget(SukoonCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.events != widget.events) _normalizeEvents();
    if (widget.selectedDay != null) _selected = widget.selectedDay;
  }

  void _normalizeEvents() {
    _events = <DateTime, List<String>>{};
    widget.events.forEach((DateTime day, List<String> labels) {
      _events.putIfAbsent(sukoonDayKey(day), () => <String>[]).addAll(labels);
    });
  }

  List<String> _eventsFor(DateTime day) =>
      _events[sukoonDayKey(day)] ?? const <String>[];

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final DateTime now = DateTime.now();
    return fm.Material(
      type: fm.MaterialType.transparency,
      child: TableCalendar<String>(
        locale: widget.locale,
        firstDay: widget.firstDay ?? DateTime(now.year - 2),
        lastDay: widget.lastDay ?? DateTime(now.year + 2, 12, 31),
        focusedDay: _focused,
        currentDay: now,
        weekendDays: widget.weekendDays,
        startingDayOfWeek: widget.startingDayOfWeek,
        eventLoader: _eventsFor,
        selectedDayPredicate: (DateTime day) => sukoonIsSameDay(_selected, day),
        onDaySelected: (DateTime selected, DateTime focused) {
          setState(() {
            _selected = selected;
            _focused = focused;
          });
          widget.onDaySelected?.call(selected, _eventsFor(selected));
        },
        onPageChanged: (DateTime focused) => _focused = focused,
        headerStyle: HeaderStyle(
          formatButtonVisible: widget.showFormatButton,
          titleCentered: true,
          titleTextStyle: context.textTheme.titleMedium ?? const TextStyle(),
          leftChevronIcon: Icon(
            Icons.chevron_left_rounded,
            color: colors.onSurfaceVariant,
          ),
          rightChevronIcon: Icon(
            Icons.chevron_right_rounded,
            color: colors.onSurfaceVariant,
          ),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: TextStyle(color: colors.onSurfaceVariant),
          weekendStyle: TextStyle(color: colors.primary),
        ),
        calendarStyle: CalendarStyle(
          outsideDaysVisible: false,
          weekendTextStyle: TextStyle(color: colors.primary),
          todayDecoration: BoxDecoration(
            color: colors.primaryContainer,
            shape: BoxShape.circle,
          ),
          todayTextStyle: TextStyle(
            color: colors.onPrimaryContainer,
            fontWeight: FontWeight.w700,
          ),
          selectedDecoration: BoxDecoration(
            color: colors.primary,
            borderRadius: BorderRadius.circular(SukoonRadius.sm),
          ),
          selectedTextStyle: TextStyle(
            color: colors.onPrimary,
            fontWeight: FontWeight.w700,
          ),
          markerDecoration: const BoxDecoration(shape: BoxShape.circle),
        ),
        calendarBuilders: CalendarBuilders<String>(
          markerBuilder:
              (BuildContext context, DateTime day, List<String> events) {
                final int count = sukoonCalendarMarkerCount(events.length);
                if (count == 0) return null;
                return PositionedDirectional(
                  bottom: 4,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      for (int i = 0; i < count; i++) ...<Widget>[
                        if (i > 0) const SizedBox(width: 3),
                        const SukoonSeedDot(size: 5),
                      ],
                    ],
                  ),
                );
              },
        ),
      ),
    );
  }
}
