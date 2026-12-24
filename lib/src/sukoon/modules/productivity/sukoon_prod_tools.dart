// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 productivity module (tools): notes editor with a formatting
// toolbar that drives a live preview, pomodoro v2 session statistics
// with a focus score, and a pro file browser with grid/list toggle and
// a storage bar. Arabic RTL first, theme-token driven, reduced-motion
// aware.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../color_scheme.dart';
import '../../../colors.dart';
import '../../../divider.dart';
import '../../../icons.dart';
import '../../../input_border.dart';
import '../../../input_decorator.dart';
import '../../../text_field.dart';
import '../../app/sukoon_app.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';
import '../sukoon_module_kit.dart';

/// أنماط تنسيق الملاحظة — note formatting toggles.
enum SukoonProdNoteFormat {
  bold('عريض', Icons.format_bold_rounded),
  italic('مائل', Icons.format_italic_rounded),
  underline('تسطير', Icons.format_underlined_rounded),
  bulletList('قائمة نقطية', Icons.format_list_bulleted_rounded),
  checklist('قائمة مهام', Icons.checklist_rounded),
  heading('عنوان', Icons.title_rounded),
  quote('اقتباس', Icons.format_quote_rounded),
  highlight('تمييز', Icons.highlight_rounded);

  const SukoonProdNoteFormat(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// محرر الملاحظات — notes editor: title + body fields, a formatting
/// toolbar (bold / italic / underline / lists / checklist / heading /
/// quote / highlight) whose toggles restyle the live preview below,
/// word count and a saved indicator.
class SukoonProdNotesEditor extends StatefulWidget {
  const SukoonProdNotesEditor({
    super.key,
    this.initialTitle = '',
    this.initialBody = '',
    this.onChanged,
    this.onSave,
  });

  final String initialTitle;
  final String initialBody;

  /// (title, body, activeFormats) on every edit or toggle.
  final void Function(
    String title,
    String body,
    Set<SukoonProdNoteFormat> formats,
  )?
  onChanged;
  final VoidCallback? onSave;

  @override
  State<SukoonProdNotesEditor> createState() => _SukoonProdNotesEditorState();
}

class _SukoonProdNotesEditorState extends State<SukoonProdNotesEditor> {
  late final TextEditingController _title;
  late final TextEditingController _body;
  final Set<SukoonProdNoteFormat> _formats = <SukoonProdNoteFormat>{};
  final Set<int> _checkedLines = <int>{};
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.initialTitle);
    _body = TextEditingController(text: widget.initialBody);
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  int get _wordCount {
    final String text = _body.text.trim();
    if (text.isEmpty) {
      return 0;
    }
    return text.split(RegExp(r'\s+')).length;
  }

  List<String> get _lines => _body.text.split('\n');

  void _emit() {
    widget.onChanged?.call(
      _title.text,
      _body.text,
      Set<SukoonProdNoteFormat>.unmodifiable(_formats),
    );
  }

  void _toggle(SukoonProdNoteFormat format) {
    setState(() {
      if (_formats.contains(format)) {
        _formats.remove(format);
      } else {
        // Bullet list and checklist are mutually exclusive.
        if (format == SukoonProdNoteFormat.bulletList) {
          _formats.remove(SukoonProdNoteFormat.checklist);
        }
        if (format == SukoonProdNoteFormat.checklist) {
          _formats.remove(SukoonProdNoteFormat.bulletList);
        }
        _formats.add(format);
      }
      _dirty = true;
    });
    _emit();
  }

  TextStyle _previewStyle(BuildContext context) {
    final ColorScheme scheme = context.colors;
    TextStyle style =
        context.textTheme.bodyLarge?.copyWith(height: 1.65) ??
        const TextStyle(height: 1.65);
    if (_formats.contains(SukoonProdNoteFormat.heading)) {
      style =
          context.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.5,
          ) ??
          style;
    }
    if (_formats.contains(SukoonProdNoteFormat.bold)) {
      style = style.copyWith(fontWeight: FontWeight.w800);
    }
    if (_formats.contains(SukoonProdNoteFormat.italic)) {
      style = style.copyWith(fontStyle: FontStyle.italic);
    }
    if (_formats.contains(SukoonProdNoteFormat.underline)) {
      style = style.copyWith(decoration: TextDecoration.underline);
    }
    if (_formats.contains(SukoonProdNoteFormat.highlight)) {
      style = style.copyWith(
        backgroundColor: scheme.tertiaryContainer.withValues(alpha: 0.8),
      );
    }
    if (_formats.contains(SukoonProdNoteFormat.quote)) {
      style = style.copyWith(color: scheme.onSurfaceVariant);
    }
    return style;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return SukoonModuleCard(
      padding: EdgeInsetsDirectional.zero,
      semanticLabel: 'محرر ملاحظات، ${sukoonArInt(_wordCount)} كلمة',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              SukoonSpacing.md,
              SukoonSpacing.md,
              SukoonSpacing.md,
              0,
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.edit_note_rounded, size: 22, color: scheme.primary),
                const SizedBox(width: SukoonSpacing.xs),
                Expanded(
                  child: TextField(
                    controller: _title,
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'عنوان الملاحظة',
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsetsDirectional.zero,
                    ),
                    onChanged: (_) {
                      setState(() => _dirty = true);
                      _emit();
                    },
                  ),
                ),
                _SaveState(dirty: _dirty),
              ],
            ),
          ),
          const SizedBox(height: SukoonSpacing.xs),
          // Formatting toolbar.
          Container(
            margin: const EdgeInsetsDirectional.symmetric(
              horizontal: SukoonSpacing.md,
            ),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 6,
              vertical: 5,
            ),
            decoration: ShapeDecoration(
              color: scheme.surfaceContainerLow,
              shape: SukoonPetalBorder(
                radius: 16,
                seedRadius: 6,
                side: BorderSide(color: scheme.outlineVariant),
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  for (final SukoonProdNoteFormat format
                      in SukoonProdNoteFormat.values) ...<Widget>[
                    _FormatButton(
                      format: format,
                      active: _formats.contains(format),
                      onTap: () => _toggle(format),
                    ),
                    const SizedBox(width: 3),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              SukoonSpacing.md,
              SukoonSpacing.xs,
              SukoonSpacing.md,
              0,
            ),
            child: TextField(
              controller: _body,
              maxLines: 5,
              minLines: 3,
              style: context.textTheme.bodyLarge?.copyWith(height: 1.6),
              decoration: const InputDecoration(
                hintText: 'اكتب ملاحظتك هنا، سطر لكل فكرة…',
                border: InputBorder.none,
              ),
              onChanged: (_) {
                setState(() => _dirty = true);
                _emit();
              },
            ),
          ),
          Divider(color: scheme.outlineVariant.withValues(alpha: 0.7)),
          // Live preview.
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              SukoonSpacing.md,
              SukoonSpacing.sm,
              SukoonSpacing.md,
              SukoonSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.visibility_outlined,
                      size: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'معاينة مباشرة',
                      style: context.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${sukoonArInt(_wordCount)} كلمة · '
                      '${sukoonArInt(_body.text.length)} حرفًا',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: SukoonSpacing.xs),
                _NotePreview(
                  lines: _lines,
                  formats: _formats,
                  style: _previewStyle(context),
                  checkedLines: _checkedLines,
                  onToggleLine: (int i) {
                    setState(() {
                      if (_checkedLines.contains(i)) {
                        _checkedLines.remove(i);
                      } else {
                        _checkedLines.add(i);
                      }
                    });
                  },
                ),
                if (widget.onSave != null) ...<Widget>[
                  const SizedBox(height: SukoonSpacing.md),
                  SukoonModuleAction(
                    label: _dirty ? 'حفظ الملاحظة' : 'محفوظة',
                    icon: _dirty ? Icons.save_outlined : Icons.check_rounded,
                    onTap: _dirty
                        ? () {
                            setState(() => _dirty = false);
                            widget.onSave?.call();
                          }
                        : null,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SaveState extends StatelessWidget {
  const _SaveState({required this.dirty});

  final bool dirty;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color color = dirty ? scheme.tertiary : scheme.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          dirty ? 'تعديلات غير محفوظة' : 'محفوظة',
          style: context.textTheme.labelMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _FormatButton extends StatelessWidget {
  const _FormatButton({
    required this.format,
    required this.active,
    required this.onTap,
  });

  final SukoonProdNoteFormat format;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Semantics(
      button: true,
      selected: active,
      label: 'تنسيق ${format.label}${active ? '، مفعّل' : ''}',
      child: SukoonPressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: sukoonModuleMotion(context, SukoonMotion.quick),
          width: 40,
          height: 40,
          decoration: ShapeDecoration(
            color: active ? scheme.primary : Colors.transparent,
            shape: const SukoonPetalBorder(radius: 13, seedRadius: 5),
          ),
          child: Icon(
            format.icon,
            size: 20,
            color: active ? scheme.onPrimary : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _NotePreview extends StatelessWidget {
  const _NotePreview({
    required this.lines,
    required this.formats,
    required this.style,
    required this.checkedLines,
    required this.onToggleLine,
  });

  final List<String> lines;
  final Set<SukoonProdNoteFormat> formats;
  final TextStyle style;
  final Set<int> checkedLines;
  final ValueChanged<int> onToggleLine;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final List<String> visible = lines
        .where((String l) => l.trim().isNotEmpty)
        .toList();
    if (visible.isEmpty) {
      return Text(
        'ستظهر معاينة ملاحظتك هنا أثناء الكتابة',
        style: context.textTheme.bodyMedium?.copyWith(
          color: scheme.outline,
          fontStyle: FontStyle.italic,
        ),
      );
    }
    final bool quote = formats.contains(SukoonProdNoteFormat.quote);
    final Widget body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = 0; i < visible.length; i++)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 5),
            child: _previewLine(context, visible[i], i),
          ),
      ],
    );
    if (!quote) {
      return body;
    }
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        SukoonSpacing.sm,
        SukoonSpacing.xs,
        SukoonSpacing.xs,
        SukoonSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: BorderDirectional(
          start: BorderSide(color: scheme.tertiary, width: 3.5),
        ),
      ),
      child: body,
    );
  }

  Widget _previewLine(BuildContext context, String line, int index) {
    final ColorScheme scheme = context.colors;
    if (formats.contains(SukoonProdNoteFormat.checklist)) {
      final bool checked = checkedLines.contains(index);
      return Semantics(
        button: true,
        checked: checked,
        label: '$line${checked ? '، منجزة' : ''}',
        child: SukoonPressable(
          onTap: () => onToggleLine(index),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 22,
                height: 22,
                margin: const EdgeInsetsDirectional.only(top: 2),
                decoration: ShapeDecoration(
                  color: checked
                      ? scheme.primary
                      : scheme.surfaceContainerLowest,
                  shape: SukoonPetalBorder(
                    radius: 8,
                    seedRadius: 3,
                    side: BorderSide(
                      color: checked ? scheme.primary : scheme.outline,
                      width: 1.5,
                    ),
                  ),
                ),
                child: checked
                    ? Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: scheme.onPrimary,
                      )
                    : null,
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Expanded(
                child: Text(
                  line,
                  style: style.copyWith(
                    decoration: checked ? TextDecoration.lineThrough : null,
                    color: checked ? scheme.onSurfaceVariant : style.color,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (formats.contains(SukoonProdNoteFormat.bulletList)) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 9),
            child: SukoonSeedDot(size: 6, color: scheme.tertiary),
          ),
          const SizedBox(width: SukoonSpacing.xs),
          Expanded(child: Text(line, style: style)),
        ],
      );
    }
    return Text(line, style: style);
  }
}

/// جلسة تركيز — one completed pomodoro session.
class SukoonProdFocusSession {
  const SukoonProdFocusSession({
    required this.dayLabel,
    required this.minutes,
    this.completed = true,
    this.taskLabel,
  });

  final String dayLabel;
  final int minutes;
  final bool completed;
  final String? taskLabel;
}

/// إحصائيات البومودورو — pomodoro v2 stats: sessions bar chart per
/// day, focus score ring, totals, streak and best-day facts.
class SukoonProdPomodoroStats extends StatelessWidget {
  const SukoonProdPomodoroStats({
    super.key,
    required this.sessions,
    this.dailyGoalSessions = 6,
    this.title = 'إحصائيات التركيز',
    this.onStartSession,
  });

  /// Sessions grouped by day label, oldest first.
  final List<SukoonProdFocusSession> sessions;
  final int dailyGoalSessions;
  final String title;
  final VoidCallback? onStartSession;

  List<String> get _days {
    final List<String> seen = <String>[];
    for (final SukoonProdFocusSession s in sessions) {
      if (!seen.contains(s.dayLabel)) {
        seen.add(s.dayLabel);
      }
    }
    return seen;
  }

  int _sessionsOn(String day) => sessions
      .where((SukoonProdFocusSession s) => s.dayLabel == day && s.completed)
      .length;

  int _minutesOn(String day) => sessions
      .where((SukoonProdFocusSession s) => s.dayLabel == day)
      .fold(0, (int a, SukoonProdFocusSession s) => a + s.minutes);

  int get totalSessions =>
      sessions.where((SukoonProdFocusSession s) => s.completed).length;

  int get totalMinutes =>
      sessions.fold(0, (int a, SukoonProdFocusSession s) => a + s.minutes);

  double get completionRate => sessions.isEmpty
      ? 0
      : sessions.where((SukoonProdFocusSession s) => s.completed).length /
            sessions.length;

  /// Focus score 0..100: completion (50) + goal attainment (50).
  double get focusScore {
    if (_days.isEmpty) {
      return 0;
    }
    final double goalShare =
        _days
            .map(
              (String d) =>
                  (_sessionsOn(d) / dailyGoalSessions).clamp(0.0, 1.0),
            )
            .reduce((double a, double b) => a + b) /
        _days.length;
    return (completionRate * 50 + goalShare * 50).clamp(0, 100);
  }

  int get streakDays {
    int count = 0;
    for (int i = _days.length - 1; i >= 0; i--) {
      if (_sessionsOn(_days[i]) > 0) {
        count++;
      } else if (i == _days.length - 1) {
        continue;
      } else {
        break;
      }
    }
    return count;
  }

  String get _totalLabel {
    final int h = totalMinutes ~/ 60;
    final int m = totalMinutes % 60;
    return h == 0
        ? '${sukoonArInt(m)} دقيقة'
        : '${sukoonArInt(h)} س ${sukoonArInt(m)} د';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final List<String> days = _days;
    final int maxSessions = days.fold(
      dailyGoalSessions,
      (int a, String d) => math.max(a, _sessionsOn(d)),
    );
    return SukoonModuleCard(
      seedDot: true,
      semanticLabel:
          '$title: نقاط التركيز ${sukoonArInt(focusScore.round())} من ١٠٠، '
          '${sukoonArInt(totalSessions)} جلسة، $_totalLabel تركيز',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonModuleHeader(
            icon: Icons.timer_outlined,
            title: title,
            subtitle: 'سلسلة ${sukoonArInt(streakDays)} أيام من التركيز',
            iconColor: scheme.tertiary,
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SukoonModuleRing(
                value: focusScore / 100,
                size: 112,
                strokeWidth: 11,
                color: scheme.tertiary,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      sukoonArInt(focusScore.round()),
                      style: context.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                    Text(
                      'نقاط التركيز',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: SukoonSpacing.md),
              Expanded(
                child: Column(
                  children: <Widget>[
                    SukoonModuleInfoRow(
                      icon: Icons.play_circle_outline_rounded,
                      label: 'جلسات مكتملة',
                      value: sukoonArInt(totalSessions),
                      bold: true,
                    ),
                    SukoonModuleInfoRow(
                      icon: Icons.hourglass_bottom_rounded,
                      label: 'وقت التركيز',
                      value: _totalLabel,
                      bold: true,
                    ),
                    SukoonModuleInfoRow(
                      icon: Icons.verified_outlined,
                      label: 'نسبة الإكمال',
                      value: sukoonArPercent(completionRate),
                    ),
                    SukoonModuleInfoRow(
                      icon: Icons.local_fire_department_outlined,
                      label: 'أيام متتالية',
                      value: '${sukoonArInt(streakDays)} أيام',
                      valueColor: scheme.tertiary,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.md),
          if (days.isEmpty)
            const SukoonModuleEmpty(
              message: 'لا جلسات تركيز بعد، أول بومودورو ينتظرك',
              icon: Icons.timer_outlined,
            )
          else ...<Widget>[
            Text(
              'جلسات كل يوم (الهدف ${sukoonArInt(dailyGoalSessions)})',
              style: context.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: SukoonSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (final String day in days)
                  Expanded(
                    child: _DaySessionsBar(
                      dayLabel: day,
                      count: _sessionsOn(day),
                      minutes: _minutesOn(day),
                      maxCount: maxSessions,
                      goal: dailyGoalSessions,
                    ),
                  ),
              ],
            ),
          ],
          if (onStartSession != null) ...<Widget>[
            const SizedBox(height: SukoonSpacing.md),
            SukoonModuleAction(
              label: 'ابدأ جلسة تركيز',
              icon: Icons.play_arrow_rounded,
              onTap: onStartSession,
            ),
          ],
        ],
      ),
    );
  }
}

class _DaySessionsBar extends StatelessWidget {
  const _DaySessionsBar({
    required this.dayLabel,
    required this.count,
    required this.minutes,
    required this.maxCount,
    required this.goal,
  });

  final String dayLabel;
  final int count;
  final int minutes;
  final int maxCount;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool goalMet = count >= goal;
    return Semantics(
      container: true,
      label:
          '$dayLabel: ${sukoonArInt(count)} جلسات، '
          '${sukoonArInt(minutes)} دقيقة تركيز',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            sukoonArInt(count),
            style: context.textTheme.labelLarge?.copyWith(
              color: goalMet ? scheme.tertiary : scheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 74,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: 0,
                  end: maxCount == 0 ? 0 : (count / maxCount).clamp(0.05, 1.0),
                ),
                duration: sukoonModuleMotion(context),
                curve: SukoonMotion.travelCurve,
                builder: (BuildContext context, double t, Widget? _) {
                  return Container(
                    width: 22,
                    height: 74 * t,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: goalMet
                            ? <Color>[scheme.tertiary, scheme.primary]
                            : <Color>[
                                scheme.primary.withValues(alpha: 0.65),
                                scheme.primary,
                              ],
                      ),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(9),
                        bottom: Radius.circular(3),
                      ),
                    ),
                    child: goalMet
                        ? const Align(
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: EdgeInsetsDirectional.only(top: 4),
                              child: SukoonSeedDot(size: 5),
                            ),
                          )
                        : null,
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            dayLabel,
            style: context.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// نوع الملف — file kind with icon.
enum SukoonProdFileKind {
  folder('مجلد', Icons.folder_outlined),
  document('مستند', Icons.description_outlined),
  image('صورة', Icons.image_outlined),
  video('فيديو', Icons.movie_outlined),
  audio('صوت', Icons.audiotrack_rounded),
  archive('أرشيف', Icons.folder_zip_outlined),
  code('كود', Icons.code_rounded),
  other('ملف', Icons.insert_drive_file_outlined);

  const SukoonProdFileKind(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// ملف أو مجلد — one entry in the file browser.
class SukoonProdFile {
  const SukoonProdFile({
    required this.id,
    required this.name,
    required this.kind,
    this.sizeBytes = 0,
    this.modifiedLabel,
    this.itemsCount,
    this.starred = false,
  });

  final String id;
  final String name;
  final SukoonProdFileKind kind;
  final int sizeBytes;
  final String? modifiedLabel;

  /// For folders: how many items inside.
  final int? itemsCount;
  final bool starred;

  bool get isFolder => kind == SukoonProdFileKind.folder;

  /// Human size in Arabic units.
  String get sizeLabel {
    if (isFolder) {
      return itemsCount == null ? 'مجلد' : '${sukoonArInt(itemsCount!)} عنصرًا';
    }
    const List<String> units = <String>['بايت', 'ك.ب', 'م.ب', 'ج.ب'];
    double value = sizeBytes.toDouble();
    int unit = 0;
    while (value >= 1024 && unit < units.length - 1) {
      value /= 1024;
      unit++;
    }
    return '${sukoonArNum(value, decimals: unit == 0 ? 0 : 1)} ${units[unit]}';
  }
}

/// متصفح الملفات الاحترافي — file browser pro: storage bar, kind
/// filter chips, grid/list toggle, folders first, starred marks.
class SukoonProdFileBrowser extends StatefulWidget {
  const SukoonProdFileBrowser({
    super.key,
    required this.files,
    this.title = 'ملفاتي',
    this.usedBytes,
    this.totalBytes,
    this.initialGrid = true,
    this.onFileTap,
    this.onAddFile,
  });

  final List<SukoonProdFile> files;
  final String title;

  /// Storage usage for the bar (both required to show it).
  final int? usedBytes;
  final int? totalBytes;
  final bool initialGrid;
  final ValueChanged<SukoonProdFile>? onFileTap;
  final VoidCallback? onAddFile;

  @override
  State<SukoonProdFileBrowser> createState() => _SukoonProdFileBrowserState();
}

class _SukoonProdFileBrowserState extends State<SukoonProdFileBrowser> {
  late bool _grid;
  SukoonProdFileKind? _filter;

  @override
  void initState() {
    super.initState();
    _grid = widget.initialGrid;
  }

  List<SukoonProdFile> get _visible {
    final List<SukoonProdFile> filtered = widget.files
        .where((SukoonProdFile f) => _filter == null || f.kind == _filter)
        .toList();
    filtered.sort((SukoonProdFile a, SukoonProdFile b) {
      if (a.isFolder != b.isFolder) {
        return a.isFolder ? -1 : 1;
      }
      if (a.starred != b.starred) {
        return a.starred ? -1 : 1;
      }
      return a.name.compareTo(b.name);
    });
    return filtered;
  }

  double? get _storageFraction {
    if (widget.usedBytes == null ||
        widget.totalBytes == null ||
        widget.totalBytes! <= 0) {
      return null;
    }
    return (widget.usedBytes! / widget.totalBytes!).clamp(0.0, 1.0);
  }

  String _bytesLabel(int bytes) => SukoonProdFile(
    id: '_',
    name: '_',
    kind: SukoonProdFileKind.other,
    sizeBytes: bytes,
  ).sizeLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final List<Color> palette = sukoonModulePalette(scheme);
    final List<SukoonProdFile> visible = _visible;
    final double? storage = _storageFraction;
    return SukoonModuleCard(
      semanticLabel:
          '${widget.title}: ${sukoonArInt(widget.files.length)} عنصرًا',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonModuleHeader(
            icon: Icons.folder_open_outlined,
            title: widget.title,
            subtitle:
                '${sukoonArInt(widget.files.where((f) => f.isFolder).length)} مجلدات · '
                '${sukoonArInt(widget.files.where((f) => !f.isFolder).length)} ملفًا',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _ViewToggle(
                  grid: _grid,
                  onChanged: (bool v) => setState(() => _grid = v),
                ),
                if (widget.onAddFile != null) ...<Widget>[
                  const SizedBox(width: SukoonSpacing.xs),
                  Semantics(
                    button: true,
                    label: 'رفع ملف جديد',
                    child: SukoonPressable(
                      onTap: widget.onAddFile,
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
                          Icons.upload_rounded,
                          size: 19,
                          color: scheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (storage != null) ...<Widget>[
            const SizedBox(height: SukoonSpacing.md),
            Container(
              padding: const EdgeInsetsDirectional.all(SukoonSpacing.sm),
              decoration: ShapeDecoration(
                color: scheme.surfaceContainerLow,
                shape: const SukoonPetalBorder(radius: 16, seedRadius: 6),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.cloud_outlined,
                        size: 18,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'مساحة التخزين',
                          style: context.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${_bytesLabel(widget.usedBytes!)} من '
                        '${_bytesLabel(widget.totalBytes!)}',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: SukoonSpacing.xs),
                  SukoonModuleBar(
                    value: storage,
                    height: 10,
                    color: storage > 0.9 ? scheme.error : scheme.primary,
                    semanticLabel: 'استهلاك مساحة التخزين',
                  ),
                  const SizedBox(height: 5),
                  Text(
                    storage > 0.9
                        ? 'المساحة شبه ممتلئة، احذف ما لا تحتاجه'
                        : 'متبقي ${_bytesLabel(widget.totalBytes! - widget.usedBytes!)} '
                              '(${sukoonArPercent(1 - storage)} حرة)',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: storage > 0.9
                          ? scheme.error
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: SukoonSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                SukoonModuleChip(
                  label: 'الكل',
                  selected: _filter == null,
                  count: widget.files.length,
                  onTap: () => setState(() => _filter = null),
                ),
                const SizedBox(width: SukoonSpacing.xs),
                for (final SukoonProdFileKind kind in SukoonProdFileKind.values)
                  if (widget.files.any((f) => f.kind == kind)) ...<Widget>[
                    SukoonModuleChip(
                      label: kind.label,
                      icon: kind.icon,
                      selected: _filter == kind,
                      count: widget.files.where((f) => f.kind == kind).length,
                      onTap: () => setState(
                        () => _filter = _filter == kind ? null : kind,
                      ),
                    ),
                    const SizedBox(width: SukoonSpacing.xs),
                  ],
              ],
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          if (visible.isEmpty)
            const SukoonModuleEmpty(
              message: 'لا عناصر هنا، ارفع أول ملف وابدأ التنظيم',
              icon: Icons.folder_open_outlined,
            )
          else if (_grid)
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final int columns = constraints.maxWidth > 520 ? 4 : 3;
                final double tileWidth =
                    (constraints.maxWidth - SukoonSpacing.sm * (columns - 1)) /
                    columns;
                return Wrap(
                  spacing: SukoonSpacing.sm,
                  runSpacing: SukoonSpacing.sm,
                  children: <Widget>[
                    for (int i = 0; i < visible.length; i++)
                      SizedBox(
                        width: tileWidth,
                        child: _FileTile(
                          file: visible[i],
                          color:
                              palette[visible[i].kind.index % palette.length],
                          onTap: widget.onFileTap == null
                              ? null
                              : () => widget.onFileTap!(visible[i]),
                        ),
                      ),
                  ],
                );
              },
            )
          else
            for (int i = 0; i < visible.length; i++) ...<Widget>[
              _FileRow(
                file: visible[i],
                color: palette[visible[i].kind.index % palette.length],
                onTap: widget.onFileTap == null
                    ? null
                    : () => widget.onFileTap!(visible[i]),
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

class _ViewToggle extends StatelessWidget {
  const _ViewToggle({required this.grid, required this.onChanged});

  final bool grid;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    Widget button(bool isGrid, IconData icon, String label) {
      final bool active = grid == isGrid;
      return Semantics(
        button: true,
        selected: active,
        label: label,
        child: SukoonPressable(
          onTap: () => onChanged(isGrid),
          child: AnimatedContainer(
            duration: sukoonModuleMotion(context, SukoonMotion.quick),
            width: 38,
            height: 38,
            decoration: ShapeDecoration(
              color: active ? scheme.primary : Colors.transparent,
              shape: const SukoonPetalBorder(radius: 13, seedRadius: 5),
            ),
            child: Icon(
              icon,
              size: 19,
              color: active ? scheme.onPrimary : scheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsetsDirectional.all(3),
      decoration: ShapeDecoration(
        color: scheme.surfaceContainerLow,
        shape: SukoonPetalBorder(
          radius: 16,
          seedRadius: 7,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          button(true, Icons.grid_view_rounded, 'عرض شبكي'),
          button(false, Icons.view_list_rounded, 'عرض قائمة'),
        ],
      ),
    );
  }
}

class _FileTile extends StatelessWidget {
  const _FileTile({required this.file, required this.color, this.onTap});

  final SukoonProdFile file;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Widget tile = Container(
      padding: const EdgeInsetsDirectional.all(SukoonSpacing.sm),
      decoration: ShapeDecoration(
        color: scheme.surfaceContainerLow,
        shape: SukoonPetalBorder(
          radius: SukoonRadius.md,
          seedRadius: 8,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: ShapeDecoration(
                  color: color.withValues(alpha: 0.14),
                  shape: const SukoonPetalBorder(radius: 15, seedRadius: 6),
                ),
                child: Icon(
                  file.isFolder ? Icons.folder_rounded : file.kind.icon,
                  size: 22,
                  color: color,
                ),
              ),
              const Spacer(),
              if (file.starred)
                Icon(Icons.star_rounded, size: 17, color: scheme.tertiary),
            ],
          ),
          const SizedBox(height: SukoonSpacing.xs),
          Text(
            file.name,
            style: context.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            file.sizeLabel,
            style: context.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (file.modifiedLabel != null)
            Text(
              file.modifiedLabel!,
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
    final Widget labelled = Semantics(
      container: true,
      label:
          '${file.kind.label} ${file.name}، ${file.sizeLabel}'
          '${file.starred ? '، مميز بنجمة' : ''}',
      button: onTap != null,
      child: tile,
    );
    return onTap == null
        ? labelled
        : SukoonPressable(onTap: onTap, child: labelled);
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({required this.file, required this.color, this.onTap});

  final SukoonProdFile file;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Widget row = Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 9),
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: ShapeDecoration(
              color: color.withValues(alpha: 0.14),
              shape: const SukoonPetalBorder(radius: 15, seedRadius: 6),
            ),
            child: Icon(
              file.isFolder ? Icons.folder_rounded : file.kind.icon,
              size: 22,
              color: color,
            ),
          ),
          const SizedBox(width: SukoonSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  file.name,
                  style: context.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  <String>[
                    file.sizeLabel,
                    if (file.modifiedLabel != null) file.modifiedLabel!,
                  ].join(' · '),
                  style: context.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (file.starred) ...<Widget>[
            Icon(Icons.star_rounded, size: 18, color: scheme.tertiary),
            const SizedBox(width: SukoonSpacing.xs),
          ],
          Icon(Icons.chevron_left_rounded, size: 20, color: scheme.outline),
        ],
      ),
    );
    final Widget labelled = Semantics(
      container: true,
      label: '${file.kind.label} ${file.name}، ${file.sizeLabel}',
      button: onTap != null,
      child: row,
    );
    return onTap == null
        ? labelled
        : SukoonPressable(onTap: onTap, child: labelled);
  }
}
