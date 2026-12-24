// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Inputs v4: month calendar with range selection, a circular
// time dial, a sculpted dual-thumb range slider, a before/after
// divider, a seed-palette generator and a fullscreen gallery viewer.
// Arabic-first and RTL-safe throughout; no new dependencies.

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../../date.dart';
import '../../filled_button.dart';
import '../../icon_button.dart';
import '../../icons.dart';
import '../../material.dart';
import '../../text_button.dart';
import '../../time.dart';
import '../app/sukoon_app.dart';
import '../feedback/sukoon_feedback.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String _arabicDigits(int value) {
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
  return value
      .toString()
      .split('')
      .map((String c) => digits[int.tryParse(c) ?? 0])
      .join();
}

// ---------------------------------------------------------------------------
// Month calendar
// ---------------------------------------------------------------------------

/// Selection mode for [SukoonMonthCalendar].
enum SukoonCalendarMode { single, range }

/// Full month calendar in the Sukoon identity: petal selected day,
/// golden seed dot on today, range band between two picked days, and
/// a directional slide when paging months. Arabic month/weekday names
/// by default (week starts Saturday, as in Egypt); everything mirrors
/// in RTL and month arrows point the reading way.
///
/// ```dart
/// SukoonMonthCalendar(
///   mode: SukoonCalendarMode.range,
///   onRangeSelected: (range) => print(range),
/// )
/// ```
///
/// Or as a sheet: [showSukoonDateSheet] / [showSukoonDateRangeSheet].
class SukoonMonthCalendar extends StatefulWidget {
  const SukoonMonthCalendar({
    super.key,
    this.mode = SukoonCalendarMode.single,
    this.initialMonth,
    this.selectedDate,
    this.rangeStart,
    this.rangeEnd,
    this.onDateSelected,
    this.onRangeSelected,
    this.arabicNames = true,
    this.arabicNumerals = false,
    this.firstDayOfWeek = DateTime.saturday,
    this.minDate,
    this.maxDate,
  });

  /// Single day or a start–end range.
  final SukoonCalendarMode mode;

  /// Month shown first (defaults to the selected day / today).
  final DateTime? initialMonth;

  /// Initially selected day (single mode).
  final DateTime? selectedDate;

  /// Initially selected range start (range mode).
  final DateTime? rangeStart;

  /// Initially selected range end (range mode).
  final DateTime? rangeEnd;

  /// Called with the picked day (single mode).
  final ValueChanged<DateTime>? onDateSelected;

  /// Called when a full range is picked (range mode). Fires once both
  /// ends are chosen; tapping a third day restarts the range.
  final ValueChanged<DateTimeRange>? onRangeSelected;

  /// Arabic month and weekday names; false uses English.
  final bool arabicNames;

  /// Arabic-Indic digits (١٢٣) for day numbers and the year.
  final bool arabicNumerals;

  /// First column weekday, [DateTime.monday]..[DateTime.sunday].
  /// Defaults to Saturday.
  final int firstDayOfWeek;

  /// Earliest selectable day (inclusive).
  final DateTime? minDate;

  /// Latest selectable day (inclusive).
  final DateTime? maxDate;

  @override
  State<SukoonMonthCalendar> createState() => _SukoonMonthCalendarState();
}

class _SukoonMonthCalendarState extends State<SukoonMonthCalendar> {
  static const List<String> _monthsAr = <String>[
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
  static const List<String> _monthsEn = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  // Indexed by DateTime.weekday - 1 (Mon..Sun).
  static const List<String> _weekdaysAr = <String>[
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];
  static const List<String> _weekdaysEn = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  late DateTime _month;
  DateTime? _selected;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;
  int _pageDirection = 1;

  @override
  void initState() {
    super.initState();
    final DateTime anchor =
        widget.initialMonth ??
        widget.selectedDate ??
        widget.rangeStart ??
        DateTime.now();
    _month = DateTime(anchor.year, anchor.month);
    _selected = widget.selectedDate == null
        ? null
        : _dayOnly(widget.selectedDate!);
    _rangeStart = widget.rangeStart == null
        ? null
        : _dayOnly(widget.rangeStart!);
    _rangeEnd = widget.rangeEnd == null ? null : _dayOnly(widget.rangeEnd!);
  }

  @override
  void didUpdateWidget(SukoonMonthCalendar old) {
    super.didUpdateWidget(old);
    if (widget.selectedDate != old.selectedDate &&
        widget.selectedDate != null) {
      _selected = _dayOnly(widget.selectedDate!);
    }
    if (widget.rangeStart != old.rangeStart) {
      _rangeStart = widget.rangeStart == null
          ? null
          : _dayOnly(widget.rangeStart!);
    }
    if (widget.rangeEnd != old.rangeEnd) {
      _rangeEnd = widget.rangeEnd == null ? null : _dayOnly(widget.rangeEnd!);
    }
  }

  void _page(int delta) {
    HapticFeedback.selectionClick();
    setState(() {
      _pageDirection = delta;
      _month = DateTime(_month.year, _month.month + delta);
    });
  }

  bool _enabled(DateTime day) {
    if (widget.minDate != null && day.isBefore(_dayOnly(widget.minDate!))) {
      return false;
    }
    if (widget.maxDate != null && day.isAfter(_dayOnly(widget.maxDate!))) {
      return false;
    }
    return true;
  }

  void _pick(DateTime day) {
    if (!_enabled(day)) return;
    HapticFeedback.selectionClick();
    if (widget.mode == SukoonCalendarMode.single) {
      setState(() => _selected = day);
      widget.onDateSelected?.call(day);
      return;
    }
    setState(() {
      if (_rangeStart == null || (_rangeStart != null && _rangeEnd != null)) {
        _rangeStart = day;
        _rangeEnd = null;
      } else if (day.isBefore(_rangeStart!)) {
        _rangeEnd = _rangeStart;
        _rangeStart = day;
      } else {
        _rangeEnd = day;
      }
    });
    if (_rangeStart != null && _rangeEnd != null) {
      widget.onRangeSelected?.call(
        DateTimeRange(start: _rangeStart!, end: _rangeEnd!),
      );
    }
  }

  String _num(int value) =>
      widget.arabicNumerals ? _arabicDigits(value) : '$value';

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool rtl = context.isRtl;
    final List<String> months = widget.arabicNames ? _monthsAr : _monthsEn;
    final List<String> weekdays = widget.arabicNames
        ? _weekdaysAr
        : _weekdaysEn;
    final String title = '${months[_month.month - 1]} ${_num(_month.year)}';

    // 42 cells: leading days from the previous month, this month,
    // then trailing days to complete six weeks.
    final DateTime first = DateTime(_month.year, _month.month, 1);
    final int lead =
        (first.weekday - widget.firstDayOfWeek) % DateTime.daysPerWeek;
    final DateTime gridStart = first.subtract(Duration(days: lead));
    final DateTime today = _dayOnly(DateTime.now());

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const SukoonSeedDot(size: 7),
                  const SizedBox(width: 9),
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: widget.arabicNames ? 'الشهر السابق' : 'Previous month',
              onPressed: () => _page(-1),
              icon: Icon(
                rtl ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
              ),
            ),
            IconButton(
              tooltip: widget.arabicNames ? 'الشهر التالي' : 'Next month',
              onPressed: () => _page(1),
              icon: Icon(
                rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: SukoonSpacing.sm),
        Row(
          children: <Widget>[
            for (int i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: Text(
                    weekdays[(widget.firstDayOfWeek - 1 + i) % 7],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: SukoonSpacing.xs),
        AnimatedSwitcher(
          duration: context.reduceMotion ? Duration.zero : SukoonMotion.travel,
          switchInCurve: SukoonMotion.travelCurve,
          switchOutCurve: SukoonMotion.travelCurve,
          transitionBuilder: (Widget child, Animation<double> anim) {
            final double sign = (rtl ? -1.0 : 1.0) * _pageDirection;
            return FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: Offset(0.06 * sign, 0),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            );
          },
          child: GridView.builder(
            key: ValueKey<DateTime>(_month),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 42,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: 46,
            ),
            itemBuilder: (BuildContext context, int i) {
              final DateTime day = gridStart.add(Duration(days: i));
              return _DayCell(
                day: day,
                label: _num(day.day),
                inMonth: day.month == _month.month,
                isToday: _sameDay(day, today),
                enabled: _enabled(day),
                selected:
                    widget.mode == SukoonCalendarMode.single &&
                    _selected != null &&
                    _sameDay(day, _selected!),
                isRangeStart:
                    _rangeStart != null && _sameDay(day, _rangeStart!),
                isRangeEnd: _rangeEnd != null && _sameDay(day, _rangeEnd!),
                inRange:
                    _rangeStart != null &&
                    _rangeEnd != null &&
                    !day.isBefore(_rangeStart!) &&
                    !day.isAfter(_rangeEnd!),
                rangeMode: widget.mode == SukoonCalendarMode.range,
                semanticLabel:
                    '${day.day} ${months[day.month - 1]} ${day.year}',
                onTap: () => _pick(day),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.label,
    required this.inMonth,
    required this.isToday,
    required this.enabled,
    required this.selected,
    required this.isRangeStart,
    required this.isRangeEnd,
    required this.inRange,
    required this.rangeMode,
    required this.semanticLabel,
    required this.onTap,
  });

  final DateTime day;
  final String label;
  final bool inMonth;
  final bool isToday;
  final bool enabled;
  final bool selected;
  final bool isRangeStart;
  final bool isRangeEnd;
  final bool inRange;
  final bool rangeMode;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool endpoint = rangeMode && (isRangeStart || isRangeEnd);
    final bool filled = selected || endpoint;
    final Color textColor = !enabled
        ? scheme.onSurface.withValues(alpha: 0.28)
        : filled
        ? scheme.onPrimary
        : !inMonth
        ? scheme.onSurfaceVariant.withValues(alpha: 0.55)
        : scheme.onSurface;
    return Semantics(
      button: enabled,
      selected: filled,
      label: isToday ? '$semanticLabel، اليوم' : semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            // Range band behind the endpoints.
            if (rangeMode && inRange && !endpoint)
              Positioned.fill(
                top: 5,
                bottom: 5,
                child: Container(color: scheme.primaryContainer),
              ),
            if (rangeMode && inRange && endpoint)
              PositionedDirectional(
                top: 5,
                bottom: 5,
                start: isRangeStart ? 22 : 0,
                end: isRangeEnd ? 22 : 0,
                child: Container(color: scheme.primaryContainer),
              ),
            AnimatedContainer(
              duration: context.reduceMotion
                  ? Duration.zero
                  : SukoonMotion.bloom,
              curve: SukoonMotion.bloomCurve,
              width: 42,
              height: 42,
              decoration: ShapeDecoration(
                color: filled ? scheme.primary : Colors.transparent,
                shape: SukoonPetalBorder(
                  radius: 16,
                  seedRadius: 7,
                  side: isToday && !filled
                      ? BorderSide(color: scheme.tertiary, width: 1.4)
                      : BorderSide.none,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    label,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: textColor,
                      fontWeight: filled || isToday
                          ? FontWeight.w800
                          : FontWeight.w500,
                    ),
                  ),
                  SizedBox(
                    height: 5,
                    child: isToday
                        ? SukoonSeedDot(
                            size: 4.5,
                            color: filled ? scheme.onPrimary : null,
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pick one date in a Sukoon bottom sheet. Returns null if dismissed.
Future<DateTime?> showSukoonDateSheet(
  BuildContext context, {
  DateTime? initialDate,
  DateTime? minDate,
  DateTime? maxDate,
  String title = 'اختر التاريخ',
  bool arabicNumerals = false,
}) {
  DateTime? picked = initialDate == null ? null : _dayOnly(initialDate);
  return SukoonSheets.show<DateTime>(
    context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (BuildContext context, StateSetter setSheetState) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: context.textTheme.titleLarge),
          const SizedBox(height: SukoonSpacing.md),
          SukoonMonthCalendar(
            selectedDate: picked,
            minDate: minDate,
            maxDate: maxDate,
            arabicNumerals: arabicNumerals,
            onDateSelected: (DateTime d) => setSheetState(() => picked = d),
          ),
          const SizedBox(height: SukoonSpacing.lg),
          Row(
            children: <Widget>[
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إلغاء'),
                ),
              ),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: picked == null
                      ? null
                      : () => Navigator.pop(context, picked),
                  child: const Text('تأكيد'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// Pick a date range in a Sukoon bottom sheet. Returns null if
/// dismissed or if only one end was chosen.
Future<DateTimeRange?> showSukoonDateRangeSheet(
  BuildContext context, {
  DateTimeRange? initialRange,
  DateTime? minDate,
  DateTime? maxDate,
  String title = 'اختر الفترة',
  bool arabicNumerals = false,
}) {
  DateTimeRange? picked = initialRange;
  return SukoonSheets.show<DateTimeRange>(
    context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (BuildContext context, StateSetter setSheetState) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: context.textTheme.titleLarge),
          const SizedBox(height: SukoonSpacing.md),
          SukoonMonthCalendar(
            mode: SukoonCalendarMode.range,
            rangeStart: picked?.start,
            rangeEnd: picked?.end,
            minDate: minDate,
            maxDate: maxDate,
            arabicNumerals: arabicNumerals,
            onRangeSelected: (DateTimeRange r) =>
                setSheetState(() => picked = r),
          ),
          const SizedBox(height: SukoonSpacing.lg),
          Row(
            children: <Widget>[
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إلغاء'),
                ),
              ),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: picked == null
                      ? null
                      : () => Navigator.pop(context, picked),
                  child: const Text('تأكيد'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Time dial
// ---------------------------------------------------------------------------

/// Which hand the [SukoonTimeDial] is setting.
enum SukoonTimeDialMode { hour, minute }

/// Circular time picker: drag (or tap) around the dial to set the
/// hour, it blooms into minute mode on release; toggle ص/م with the
/// pill under the dial. The hand ends in a golden seed thumb.
///
/// ```dart
/// SukoonTimeDial(
///   initialTime: TimeOfDay(hour: 9, minute: 30),
///   onChanged: (time) => print(time),
/// )
/// ```
///
/// Or as a sheet: [showSukoonTimeSheet].
class SukoonTimeDial extends StatefulWidget {
  const SukoonTimeDial({
    super.key,
    this.initialTime = const TimeOfDay(hour: 9, minute: 0),
    this.onChanged,
    this.minuteStep = 5,
    this.size = 272,
  });

  /// Starting time.
  final TimeOfDay initialTime;

  /// Called on every change with the full time.
  final ValueChanged<TimeOfDay>? onChanged;

  /// Minute snapping step (1, 5, 10…).
  final int minuteStep;

  /// Dial diameter.
  final double size;

  @override
  State<SukoonTimeDial> createState() => _SukoonTimeDialState();
}

class _SukoonTimeDialState extends State<SukoonTimeDial> {
  late int _hour12; // 1..12
  late int _minute; // 0..59
  late bool _isAm;
  SukoonTimeDialMode _mode = SukoonTimeDialMode.hour;

  @override
  void initState() {
    super.initState();
    _isAm = widget.initialTime.hour < 12;
    _hour12 = widget.initialTime.hour % 12 == 0
        ? 12
        : widget.initialTime.hour % 12;
    _minute = widget.initialTime.minute;
  }

  TimeOfDay get _time => TimeOfDay(
    hour: _isAm ? _hour12 % 12 : (_hour12 % 12) + 12,
    minute: _minute,
  );

  void _emit() => widget.onChanged?.call(_time);

  double get _fraction =>
      _mode == SukoonTimeDialMode.hour ? (_hour12 % 12) / 12 : _minute / 60;

  void _setFromLocal(Offset local) {
    final Offset center = Offset(widget.size / 2, widget.size / 2);
    final Offset delta = local - center;
    if (delta.distance < 18) return;
    double angle = math.atan2(delta.dy, delta.dx) + math.pi / 2;
    if (angle < 0) angle += math.pi * 2;
    final double fraction = angle / (math.pi * 2);
    if (_mode == SukoonTimeDialMode.hour) {
      int hour = (fraction * 12).round() % 12;
      if (hour == 0) hour = 12;
      if (hour != _hour12) {
        HapticFeedback.selectionClick();
        setState(() => _hour12 = hour);
        _emit();
      }
    } else {
      final int step = math.max(1, widget.minuteStep);
      int minute = ((fraction * 60) / step).round() * step % 60;
      if (minute != _minute) {
        HapticFeedback.selectionClick();
        setState(() => _minute = minute);
        _emit();
      }
    }
  }

  void _step(int delta) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_mode == SukoonTimeDialMode.hour) {
        _hour12 = ((_hour12 - 1 + delta) % 12) + 1;
      } else {
        _minute = (_minute + delta * math.max<int>(1, widget.minuteStep)) % 60;
      }
    });
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final String hh = _hour12.toString();
    final String mm = _minute.toString().padLeft(2, '0');
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // Digital readout; tap a part to switch the hand.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            _DialReadoutPart(
              text: hh,
              active: _mode == SukoonTimeDialMode.hour,
              semanticLabel: 'الساعة $hh',
              onTap: () => setState(() => _mode = SukoonTimeDialMode.hour),
            ),
            Text(
              ':',
              style: context.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.onSurfaceVariant,
              ),
            ),
            _DialReadoutPart(
              text: mm,
              active: _mode == SukoonTimeDialMode.minute,
              semanticLabel: 'الدقائق $mm',
              onTap: () => setState(() => _mode = SukoonTimeDialMode.minute),
            ),
            const SizedBox(width: SukoonSpacing.md),
            _AmPmToggle(
              isAm: _isAm,
              onChanged: (bool am) {
                HapticFeedback.selectionClick();
                setState(() => _isAm = am);
                _emit();
              },
            ),
          ],
        ),
        const SizedBox(height: SukoonSpacing.lg),
        Semantics(
          slider: true,
          label: _mode == SukoonTimeDialMode.hour
              ? 'قرص الساعة'
              : 'قرص الدقائق',
          value: '$hh:$mm ${_isAm ? 'ص' : 'م'}',
          increasedValue: _mode == SukoonTimeDialMode.hour
              ? '${_hour12 % 12 + 1}:$mm'
              : '$hh:${((_minute + math.max<int>(1, widget.minuteStep)) % 60).toString().padLeft(2, '0')}',
          decreasedValue: _mode == SukoonTimeDialMode.hour
              ? '${(_hour12 + 10) % 12 + 1}:$mm'
              : '$hh:${((_minute - math.max<int>(1, widget.minuteStep)) % 60).toString().padLeft(2, '0')}',
          onIncrease: () => _step(1),
          onDecrease: () => _step(-1),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanDown: (DragDownDetails d) => _setFromLocal(d.localPosition),
            onPanUpdate: (DragUpdateDetails d) =>
                _setFromLocal(d.localPosition),
            onPanEnd: (_) {
              // Bloom from hour into minute selection on release.
              if (_mode == SukoonTimeDialMode.hour) {
                setState(() => _mode = SukoonTimeDialMode.minute);
              }
            },
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: _fraction),
                duration: context.reduceMotion
                    ? Duration.zero
                    : SukoonMotion.quick,
                curve: SukoonMotion.travelCurve,
                builder: (BuildContext context, double fraction, _) =>
                    CustomPaint(
                      painter: _DialPainter(
                        fraction: fraction,
                        mode: _mode,
                        track: scheme.surfaceContainerHighest,
                        ring: scheme.primary,
                        seed: scheme.tertiary,
                        tick: scheme.onSurfaceVariant,
                        labelStyle: context.textTheme.labelLarge!.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                        activeLabelStyle: context.textTheme.labelLarge!
                            .copyWith(
                              color: scheme.onPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                        textDirection: Directionality.of(context),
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

class _DialReadoutPart extends StatelessWidget {
  const _DialReadoutPart({
    required this.text,
    required this.active,
    required this.semanticLabel,
    required this.onTap,
  });

  final String text;
  final bool active;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Semantics(
      button: true,
      selected: active,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: context.reduceMotion ? Duration.zero : SukoonMotion.bloom,
          curve: SukoonMotion.bloomCurve,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: ShapeDecoration(
            color: active
                ? scheme.primaryContainer
                : scheme.surfaceContainerLow,
            shape: const SukoonPetalBorder(radius: 20, seedRadius: 9),
          ),
          child: Text(
            text,
            style: context.textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: active ? scheme.onPrimaryContainer : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _AmPmToggle extends StatelessWidget {
  const _AmPmToggle({required this.isAm, required this.onChanged});

  final bool isAm;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    Widget segment(String label, bool am, String semantic) {
      final bool active = isAm == am;
      return Semantics(
        button: true,
        selected: active,
        label: semantic,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(am),
          child: AnimatedContainer(
            duration: context.reduceMotion ? Duration.zero : SukoonMotion.bloom,
            curve: SukoonMotion.bloomCurve,
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              color: active ? scheme.primary : Colors.transparent,
              shape: const SukoonPetalBorder(radius: 18, seedRadius: 8),
            ),
            child: Text(
              label,
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: active ? scheme.onPrimary : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: ShapeDecoration(
        color: scheme.surfaceContainerLow,
        shape: const SukoonPetalBorder(radius: 22, seedRadius: 10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          segment('ص', true, 'صباحًا'),
          segment('م', false, 'مساءً'),
        ],
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.fraction,
    required this.mode,
    required this.track,
    required this.ring,
    required this.seed,
    required this.tick,
    required this.labelStyle,
    required this.activeLabelStyle,
    required this.textDirection,
  });

  final double fraction;
  final SukoonTimeDialMode mode;
  final Color track;
  final Color ring;
  final Color seed;
  final Color tick;
  final TextStyle labelStyle;
  final TextStyle activeLabelStyle;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = size.shortestSide / 2 - 6;
    canvas.drawCircle(center, radius, Paint()..color = track);
    final int slots = mode == SukoonTimeDialMode.hour ? 12 : 12;
    final double handAngle = -math.pi / 2 + fraction * math.pi * 2;
    final Offset thumb = Offset(
      center.dx + (radius - 30) * math.cos(handAngle),
      center.dy + (radius - 30) * math.sin(handAngle),
    );
    // Hand.
    canvas.drawLine(
      center,
      thumb,
      Paint()
        ..color = ring
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(center, 6, Paint()..color = ring);
    // Labels around the dial (hours 12,1..11 or minutes 00,05..55).
    for (int i = 0; i < slots; i++) {
      final double angle = -math.pi / 2 + (i / slots) * math.pi * 2;
      final Offset pos = Offset(
        center.dx + (radius - 30) * math.cos(angle),
        center.dy + (radius - 30) * math.sin(angle),
      );
      final bool active = (fraction * slots).round() % slots == i;
      if (active) {
        canvas.drawCircle(pos, 23, Paint()..color = ring);
      } else {
        canvas.drawCircle(
          pos,
          2.2,
          Paint()..color = tick.withValues(alpha: 0.55),
        );
      }
      final String label = mode == SukoonTimeDialMode.hour
          ? '${i == 0 ? 12 : i}'
          : (i * 5).toString().padLeft(2, '0');
      final TextPainter painter = TextPainter(
        text: TextSpan(
          text: label,
          style: active ? activeLabelStyle : labelStyle,
        ),
        textDirection: textDirection,
      )..layout();
      painter.paint(
        canvas,
        pos - Offset(painter.width / 2, painter.height / 2),
      );
    }
    // Golden seed thumb on the hand tip.
    canvas.drawCircle(thumb, 7, Paint()..color = seed);
    canvas.drawCircle(
      thumb,
      7,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.fraction != fraction ||
      old.mode != mode ||
      old.ring != ring ||
      old.track != track;
}

/// Pick a time with the [SukoonTimeDial] in a bottom sheet.
Future<TimeOfDay?> showSukoonTimeSheet(
  BuildContext context, {
  TimeOfDay initialTime = const TimeOfDay(hour: 9, minute: 0),
  String title = 'اختر الوقت',
  int minuteStep = 5,
}) {
  TimeOfDay picked = initialTime;
  return SukoonSheets.show<TimeOfDay>(
    context,
    builder: (BuildContext context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: context.textTheme.titleLarge),
        const SizedBox(height: SukoonSpacing.lg),
        Center(
          child: SukoonTimeDial(
            initialTime: initialTime,
            minuteStep: minuteStep,
            onChanged: (TimeOfDay t) => picked = t,
          ),
        ),
        const SizedBox(height: SukoonSpacing.lg),
        Row(
          children: <Widget>[
            Expanded(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
            ),
            const SizedBox(width: SukoonSpacing.sm),
            Expanded(
              flex: 2,
              child: FilledButton(
                onPressed: () => Navigator.pop(context, picked),
                child: const Text('تأكيد'),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Range slider
// ---------------------------------------------------------------------------

/// Sculpted dual-thumb range slider: a thick stone track, a
/// sage-to-gold gradient between the thumbs, golden seed thumbs with
/// value pills floating above them. RTL-aware (minimum sits at the
/// reading start). Each thumb is a semantics slider (increase /
/// decrease actions).
///
/// ```dart
/// SukoonRangeSlider(
///   start: 200, end: 800, min: 0, max: 1000,
///   labelFormatter: (v) => '${v.round()} ر.س',
///   onChanged: (start, end) => setState(...),
/// )
/// ```
class SukoonRangeSlider extends StatefulWidget {
  const SukoonRangeSlider({
    super.key,
    required this.start,
    required this.end,
    this.min = 0,
    this.max = 100,
    this.divisions,
    this.minGap,
    this.onChanged,
    this.onChangeEnd,
    this.labelFormatter,
    this.showLabels = true,
    this.semanticLabel = 'نطاق القيم',
  });

  /// Current start (lower) value.
  final double start;

  /// Current end (upper) value.
  final double end;

  /// Minimum value.
  final double min;

  /// Maximum value.
  final double max;

  /// Snap steps across the range; null is continuous.
  final int? divisions;

  /// Minimum distance kept between the thumbs (defaults to one step
  /// or 0 when continuous).
  final double? minGap;

  /// Called while dragging with the new (start, end).
  final void Function(double start, double end)? onChanged;

  /// Called when a drag ends.
  final void Function(double start, double end)? onChangeEnd;

  /// Formats thumb labels; defaults to rounded integers.
  final String Function(double value)? labelFormatter;

  /// Show the value pills above the thumbs.
  final bool showLabels;

  /// Screen-reader label.
  final String semanticLabel;

  @override
  State<SukoonRangeSlider> createState() => _SukoonRangeSliderState();
}

class _SukoonRangeSliderState extends State<SukoonRangeSlider> {
  late double _start = widget.start;
  late double _end = widget.end;
  int? _activeThumb; // 0 = start, 1 = end

  @override
  void didUpdateWidget(SukoonRangeSlider old) {
    super.didUpdateWidget(old);
    if (_activeThumb == null) {
      _start = widget.start;
      _end = widget.end;
    }
  }

  double get _span => math.max(0.0001, widget.max - widget.min);
  double get _gap =>
      widget.minGap ??
      (widget.divisions == null ? 0 : _span / widget.divisions!);

  double _snap(double value) {
    double v = value.clamp(widget.min, widget.max);
    if (widget.divisions != null && widget.divisions! > 0) {
      final double step = _span / widget.divisions!;
      v = widget.min + ((v - widget.min) / step).round() * step;
    }
    return v.clamp(widget.min, widget.max);
  }

  void _setThumb(int thumb, double value) {
    final double v = _snap(value);
    setState(() {
      if (thumb == 0) {
        _start = math.min(v, _end - _gap);
      } else {
        _end = math.max(v, _start + _gap);
      }
    });
    widget.onChanged?.call(_start, _end);
  }

  double _fraction(double value) => ((value - widget.min) / _span).clamp(0, 1);

  String _label(double value) =>
      widget.labelFormatter?.call(value) ?? '${value.round()}';

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool rtl = context.isRtl;
    final bool enabled = widget.onChanged != null;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        const double thumb = 30;
        final double trackWidth = math.max(0, width - thumb);
        double xFor(double value) {
          final double f = _fraction(value);
          return thumb / 2 + trackWidth * (rtl ? 1 - f : f);
        }

        double valueForX(double x) {
          double f = ((x - thumb / 2) / trackWidth).clamp(0, 1);
          if (rtl) f = 1 - f;
          return widget.min + f * _span;
        }

        void handleDown(Offset local) {
          if (!enabled) return;
          final double startX = xFor(_start);
          final double endX = xFor(_end);
          _activeThumb = (local.dx - startX).abs() <= (local.dx - endX).abs()
              ? 0
              : 1;
          HapticFeedback.selectionClick();
          _setThumb(_activeThumb!, valueForX(local.dx));
        }

        final double startX = xFor(_start);
        final double endX = xFor(_end);
        final double left = math.min(startX, endX);
        final double right = math.max(startX, endX);
        final double height = widget.showLabels ? 76 : 48;

        Widget thumbWidget(int which, double x, double value) {
          final bool active = _activeThumb == which;
          return Positioned(
            left: x - thumb / 2,
            top: widget.showLabels ? 34 : 9,
            child: Semantics(
              slider: true,
              label: which == 0 ? 'الحد الأدنى' : 'الحد الأقصى',
              value: _label(value),
              increasedValue: _label(
                (value + _span / 20).clamp(widget.min, widget.max),
              ),
              decreasedValue: _label(
                (value - _span / 20).clamp(widget.min, widget.max),
              ),
              onIncrease: enabled
                  ? () => _setThumb(which, value + _span / 20)
                  : null,
              onDecrease: enabled
                  ? () => _setThumb(which, value - _span / 20)
                  : null,
              child: AnimatedScale(
                scale: active && !context.reduceMotion ? 1.18 : 1,
                duration: SukoonMotion.bloom,
                curve: SukoonMotion.bloomCurve,
                child: Container(
                  width: thumb,
                  height: thumb,
                  decoration: BoxDecoration(
                    color: scheme.tertiary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: scheme.tertiary.withValues(alpha: 0.45),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: scheme.onTertiary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        Widget labelPill(double x, double value) {
          return Positioned(
            left: (x - 30).clamp(0, math.max(0, width - 60)),
            top: 0,
            width: 60,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: ShapeDecoration(
                  color: scheme.primary,
                  shape: const SukoonPetalBorder(radius: 14, seedRadius: 6),
                ),
                child: Text(
                  _label(value),
                  maxLines: 1,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: scheme.onPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          );
        }

        return Semantics(
          label: widget.semanticLabel,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // Horizontal recognizer, not pan: a pan here stole the
            // arena from enclosing vertical scrollables, so a list
            // could not be scrolled starting on the slider.
            onHorizontalDragDown: enabled
                ? (DragDownDetails d) => handleDown(d.localPosition)
                : null,
            onHorizontalDragUpdate: enabled
                ? (DragUpdateDetails d) {
                    if (_activeThumb != null) {
                      _setThumb(_activeThumb!, valueForX(d.localPosition.dx));
                    }
                  }
                : null,
            onHorizontalDragEnd: enabled
                ? (_) {
                    setState(() => _activeThumb = null);
                    widget.onChangeEnd?.call(_start, _end);
                  }
                : null,
            onHorizontalDragCancel: enabled
                ? () => setState(() => _activeThumb = null)
                : null,
            child: SizedBox(
              height: height,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  // Track.
                  Positioned(
                    left: thumb / 2,
                    right: thumb / 2,
                    top: (widget.showLabels ? 34 : 9) + thumb / 2 - 6,
                    child: Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  // Active gradient span.
                  Positioned(
                    left: left,
                    width: math.max(0, right - left),
                    top: (widget.showLabels ? 34 : 9) + thumb / 2 - 6,
                    child: Container(
                      height: 12,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: rtl
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          end: rtl
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                          colors: <Color>[scheme.primary, scheme.tertiary],
                        ),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  if (widget.showLabels) ...<Widget>[
                    labelPill(startX, _start),
                    labelPill(endX, _end),
                  ],
                  thumbWidget(0, startX, _start),
                  thumbWidget(1, endX, _end),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Before / after
// ---------------------------------------------------------------------------

/// Before/after comparison: drag the golden divider to reveal the
/// [after] child under the [before] child. Children are arbitrary
/// widgets (images, cards, gradients) — nothing is fetched.
///
/// The before side is the reading-start side (right in RTL), labelled
/// قبل / بعد by default. The divider is a semantics slider.
class SukoonBeforeAfter extends StatefulWidget {
  const SukoonBeforeAfter({
    super.key,
    required this.before,
    required this.after,
    this.initialFraction = 0.5,
    this.aspectRatio = 4 / 3,
    this.beforeLabel = 'قبل',
    this.afterLabel = 'بعد',
    this.onChanged,
    this.radius = SukoonRadius.lg,
  });

  /// Start-side child (revealed as the divider moves toward the end).
  final Widget before;

  /// End-side child, shown underneath.
  final Widget after;

  /// Initial divider position, 0..1 from the start side.
  final double initialFraction;

  /// Width / height of the comparison area.
  final double aspectRatio;

  /// Chip label on the before side (null hides it).
  final String? beforeLabel;

  /// Chip label on the after side (null hides it).
  final String? afterLabel;

  /// Called with the divider fraction while dragging.
  final ValueChanged<double>? onChanged;

  /// Petal corner radius.
  final double radius;

  @override
  State<SukoonBeforeAfter> createState() => _SukoonBeforeAfterState();
}

class _SukoonBeforeAfterState extends State<SukoonBeforeAfter> {
  late double _fraction = widget.initialFraction.clamp(0, 1);

  void _set(double fraction) {
    final double f = fraction.clamp(0.02, 0.98);
    if (f == _fraction) return;
    setState(() => _fraction = f);
    widget.onChanged?.call(f);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool rtl = context.isRtl;
    return AspectRatio(
      aspectRatio: widget.aspectRatio,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final Size size = constraints.biggest;
          // Physical divider x: fraction measured from the start side.
          final double dividerX = rtl
              ? size.width * (1 - _fraction)
              : size.width * _fraction;
          void handle(Offset local) {
            final double physical = (local.dx / size.width).clamp(0, 1);
            _set(rtl ? 1 - physical : physical);
          }

          Widget chip(String label) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: ShapeDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              shape: const SukoonPetalBorder(radius: 14, seedRadius: 6),
            ),
            child: Text(
              label,
              style: context.textTheme.labelMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          );

          return Semantics(
            slider: true,
            label: 'مقارنة قبل وبعد',
            value: '${(_fraction * 100).round()}%',
            increasedValue:
                '${((_fraction + 0.05).clamp(0, 1) * 100).round()}%',
            decreasedValue:
                '${((_fraction - 0.05).clamp(0, 1) * 100).round()}%',
            onIncrease: () => _set(_fraction + 0.05),
            onDecrease: () => _set(_fraction - 0.05),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanDown: (DragDownDetails d) => handle(d.localPosition),
              onPanUpdate: (DragUpdateDetails d) => handle(d.localPosition),
              child: ClipPath(
                clipper: ShapeBorderClipper(
                  shape: SukoonPetalBorder(
                    radius: widget.radius,
                    seedRadius: SukoonRadius.xs,
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    widget.after,
                    ClipRect(
                      clipper: _StartClipper(fraction: _fraction, rtl: rtl),
                      child: widget.before,
                    ),
                    if (widget.beforeLabel != null)
                      PositionedDirectional(
                        top: 12,
                        start: 12,
                        child: chip(widget.beforeLabel!),
                      ),
                    if (widget.afterLabel != null)
                      PositionedDirectional(
                        top: 12,
                        end: 12,
                        child: chip(widget.afterLabel!),
                      ),
                    // Divider + seed handle.
                    Positioned(
                      left: dividerX - 1.5,
                      top: 0,
                      bottom: 0,
                      child: Container(width: 3, color: scheme.tertiary),
                    ),
                    Positioned(
                      left: dividerX - 21,
                      top: size.height / 2 - 21,
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: scheme.tertiary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.swap_horiz_rounded,
                          color: scheme.onTertiary,
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StartClipper extends CustomClipper<Rect> {
  const _StartClipper({required this.fraction, required this.rtl});

  final double fraction;
  final bool rtl;

  @override
  Rect getClip(Size size) {
    final double w = size.width * fraction;
    return rtl
        ? Rect.fromLTWH(size.width - w, 0, w, size.height)
        : Rect.fromLTWH(0, 0, w, size.height);
  }

  @override
  bool shouldReclip(_StartClipper old) =>
      old.fraction != fraction || old.rtl != rtl;
}

// ---------------------------------------------------------------------------
// Palette from seeds
// ---------------------------------------------------------------------------

/// Generates a harmonious palette from seed colors: for each seed a
/// tonal scale (same hue, stepped lightness/saturation) plus an
/// optional harmony row (analogous + complementary). Tap any swatch
/// to copy its hex value.
///
/// ```dart
/// SukoonPaletteFromSeeds(
///   seeds: [Color(0xFF0B6552), Color(0xFFB57E24)],
///   onCopy: (hex) => SukoonToast.success(context, 'نُسخ $hex'),
/// )
/// ```
class SukoonPaletteFromSeeds extends StatefulWidget {
  const SukoonPaletteFromSeeds({
    super.key,
    required this.seeds,
    this.steps = 6,
    this.showHarmony = true,
    this.onCopy,
  });

  /// Seed colors to expand.
  final List<Color> seeds;

  /// Tonal steps per seed (3..8).
  final int steps;

  /// Show the analogous/complementary harmony row per seed.
  final bool showHarmony;

  /// Called with the copied `#RRGGBB` hex after a swatch tap.
  final ValueChanged<String>? onCopy;

  /// Tonal scale for [seed]: light → deep, hue preserved.
  static List<Color> tonalScale(Color seed, {int steps = 6}) {
    final HSLColor hsl = HSLColor.fromColor(seed);
    final int n = steps.clamp(3, 8);
    return List<Color>.generate(n, (int i) {
      final double t = n == 1 ? 0 : i / (n - 1);
      final double lightness = 0.93 - 0.74 * t;
      final double saturation = (hsl.saturation * (1.05 - 0.35 * t)).clamp(
        0,
        1,
      );
      return hsl.withLightness(lightness).withSaturation(saturation).toColor();
    });
  }

  /// Harmony companions for [seed]: analogous (±32°) and the
  /// complementary hue, at the seed's own lightness.
  static List<Color> harmonious(Color seed) {
    final HSLColor hsl = HSLColor.fromColor(seed);
    Color shift(double degrees) =>
        hsl.withHue((hsl.hue + degrees) % 360).toColor();
    return <Color>[shift(-32), shift(32), shift(180)];
  }

  /// `#RRGGBB` uppercase hex for [color].
  static String hexOf(Color color) {
    final int argb = color.toARGB32();
    final String hex = (argb & 0xFFFFFF)
        .toRadixString(16)
        .padLeft(6, '0')
        .toUpperCase();
    return '#$hex';
  }

  @override
  State<SukoonPaletteFromSeeds> createState() => _SukoonPaletteFromSeedsState();
}

class _SukoonPaletteFromSeedsState extends State<SukoonPaletteFromSeeds> {
  String? _copiedHex;

  Future<void> _copy(Color color) async {
    final String hex = SukoonPaletteFromSeeds.hexOf(color);
    await Clipboard.setData(ClipboardData(text: hex));
    HapticFeedback.selectionClick();
    if (!mounted) return;
    setState(() => _copiedHex = hex);
    widget.onCopy?.call(hex);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (final Color seed in widget.seeds) ...<Widget>[
          _PaletteRow(
            title: 'بذرة ${SukoonPaletteFromSeeds.hexOf(seed)}',
            colors: SukoonPaletteFromSeeds.tonalScale(
              seed,
              steps: widget.steps,
            ),
            copiedHex: _copiedHex,
            onTap: _copy,
          ),
          if (widget.showHarmony) ...<Widget>[
            const SizedBox(height: SukoonSpacing.sm),
            _PaletteRow(
              title: 'تناغم',
              colors: SukoonPaletteFromSeeds.harmonious(seed),
              copiedHex: _copiedHex,
              onTap: _copy,
            ),
          ],
          const SizedBox(height: SukoonSpacing.lg),
        ],
      ],
    );
  }
}

class _PaletteRow extends StatelessWidget {
  const _PaletteRow({
    required this.title,
    required this.colors,
    required this.copiedHex,
    required this.onTap,
  });

  final String title;
  final List<Color> colors;
  final String? copiedHex;
  final ValueChanged<Color> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          title,
          style: context.textTheme.labelLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: SukoonSpacing.xs),
        Wrap(
          spacing: SukoonSpacing.xs,
          runSpacing: SukoonSpacing.xs,
          children: <Widget>[
            for (final Color color in colors)
              _Swatch(
                color: color,
                copied: copiedHex == SukoonPaletteFromSeeds.hexOf(color),
                onTap: () => onTap(color),
              ),
          ],
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.copied,
    required this.onTap,
  });

  final Color color;
  final bool copied;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String hex = SukoonPaletteFromSeeds.hexOf(color);
    final bool light = color.computeLuminance() > 0.45;
    final Color fg = light ? const Color(0xFF17211D) : Colors.white;
    return Semantics(
      button: true,
      label: 'نسخ اللون $hex',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 74,
          height: 84,
          padding: const EdgeInsets.all(8),
          decoration: ShapeDecoration(
            color: color,
            shape: SukoonPetalBorder(
              radius: 20,
              seedRadius: 8,
              side: BorderSide(
                color: context.colors.outlineVariant,
                width: 0.8,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (copied)
                Icon(Icons.check_rounded, size: 17, color: fg)
              else
                const SukoonSeedDot(size: 6),
              const Spacer(),
              Text(
                hex,
                style: context.textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w800,
                  fontSize: 10.5,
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
// Gallery viewer
// ---------------------------------------------------------------------------

/// Fullscreen gallery: swipe between [children] (images or any
/// widgets), pinch or double-tap to zoom via [InteractiveViewer],
/// seed-dot page indicator, counter, optional captions and a glass
/// close button. While zoomed, paging locks so panning wins.
///
/// Open it with [showSukoonGallery], or embed it directly.
class SukoonGalleryViewer extends StatefulWidget {
  const SukoonGalleryViewer({
    super.key,
    required this.children,
    this.initialIndex = 0,
    this.captions,
    this.onPageChanged,
    this.onClose,
  });

  /// Pages (typically [Image] widgets; nothing is fetched for you).
  final List<Widget> children;

  /// First page shown.
  final int initialIndex;

  /// Optional caption per page (same length as [children]).
  final List<String>? captions;

  /// Called when the settled page changes.
  final ValueChanged<int>? onPageChanged;

  /// Close handler; defaults to popping the route.
  final VoidCallback? onClose;

  @override
  State<SukoonGalleryViewer> createState() => _SukoonGalleryViewerState();
}

class _SukoonGalleryViewerState extends State<SukoonGalleryViewer> {
  late final PageController _pageController = PageController(
    initialPage: widget.initialIndex.clamp(
      0,
      math.max(0, widget.children.length - 1),
    ),
  );
  late final List<TransformationController> _zoomControllers =
      List<TransformationController>.generate(
        widget.children.length,
        (_) => TransformationController(),
      );
  late int _index = widget.initialIndex.clamp(
    0,
    math.max(0, widget.children.length - 1),
  );
  bool _zoomed = false;

  @override
  void dispose() {
    _pageController.dispose();
    for (final TransformationController c in _zoomControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _toggleZoom(int i, Offset focal) {
    final TransformationController controller = _zoomControllers[i];
    final double scale = controller.value.getMaxScaleOnAxis();
    setState(() {
      if (scale > 1.05) {
        controller.value = Matrix4.identity();
        _zoomed = false;
      } else {
        const double target = 2.4;
        controller.value = Matrix4.identity()
          ..translateByDouble(
            -focal.dx * (target - 1),
            -focal.dy * (target - 1),
            0,
            1,
          )
          ..scaleByDouble(target, target, target, 1);
        _zoomed = true;
      }
    });
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    final int count = widget.children.length;
    return Material(
      color: const Color(0xFF0C1712),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          PageView.builder(
            controller: _pageController,
            itemCount: count,
            physics: _zoomed
                ? const NeverScrollableScrollPhysics()
                : const PageScrollPhysics(),
            onPageChanged: (int i) {
              setState(() {
                _index = i;
                _zoomed = false;
              });
              widget.onPageChanged?.call(i);
            },
            itemBuilder: (BuildContext context, int i) {
              return Semantics(
                label: 'صورة ${i + 1} من $count',
                child: GestureDetector(
                  onDoubleTapDown: (TapDownDetails d) =>
                      _toggleZoom(i, d.localPosition),
                  child: InteractiveViewer(
                    transformationController: _zoomControllers[i],
                    minScale: 1,
                    maxScale: 4,
                    onInteractionUpdate: (_) {
                      final double scale = _zoomControllers[i].value
                          .getMaxScaleOnAxis();
                      final bool zoomed = scale > 1.05;
                      if (zoomed != _zoomed && i == _index) {
                        setState(() => _zoomed = zoomed);
                      }
                    },
                    child: Center(child: widget.children[i]),
                  ),
                ),
              );
            },
          ),
          // Top bar: close + counter.
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(SukoonSpacing.md),
              child: Row(
                children: <Widget>[
                  Semantics(
                    button: true,
                    label: 'إغلاق المعرض',
                    child: GestureDetector(
                      onTap:
                          widget.onClose ?? () => Navigator.maybePop(context),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.22),
                          ),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: ShapeDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      shape: const SukoonPetalBorder(radius: 16, seedRadius: 7),
                    ),
                    child: Text(
                      '${_index + 1} / $count',
                      style: context.textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Caption + seed dots.
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: SukoonSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (widget.captions != null &&
                        _index < widget.captions!.length)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: SukoonSpacing.xl,
                        ),
                        child: Text(
                          widget.captions![_index],
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.88),
                          ),
                        ),
                      ),
                    const SizedBox(height: SukoonSpacing.sm),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        for (int i = 0; i < count; i++)
                          AnimatedContainer(
                            duration: context.reduceMotion
                                ? Duration.zero
                                : SukoonMotion.bloom,
                            curve: SukoonMotion.bloomCurve,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == _index ? 22 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: i == _index
                                  ? SukoonColors.darkSeed
                                  : Colors.white.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                      ],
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

/// Open [SukoonGalleryViewer] fullscreen with a Seed Bloom fade/scale
/// (instant under reduced-motion).
Future<void> showSukoonGallery(
  BuildContext context, {
  required List<Widget> children,
  int initialIndex = 0,
  List<String>? captions,
  ValueChanged<int>? onPageChanged,
}) {
  return Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      fullscreenDialog: true,
      transitionDuration: SukoonMotion.settle,
      reverseTransitionDuration: SukoonMotion.travel,
      pageBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondary,
          ) => SukoonGalleryViewer(
            children: children,
            initialIndex: initialIndex,
            captions: captions,
            onPageChanged: onPageChanged,
          ),
      transitionsBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondary,
            Widget child,
          ) {
            if (MediaQuery.disableAnimationsOf(context)) return child;
            final Animation<double> curved = CurvedAnimation(
              parent: animation,
              curve: SukoonMotion.bloomCurve,
              reverseCurve: SukoonMotion.travelCurve,
            );
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
                child: child,
              ),
            );
          },
    ),
  );
}
