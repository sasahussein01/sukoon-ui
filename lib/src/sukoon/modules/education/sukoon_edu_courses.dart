// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 education module (courses): course cards with progress,
// rating and lesson counts, a lesson-player chrome with chapters and
// playback speed, a painted certificate card, and a study-streak heat
// strip. Arabic RTL first, theme-token driven, reduced-motion aware.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../color_scheme.dart';
import '../../../colors.dart';
import '../../../divider.dart';
import '../../../icons.dart';
import '../../app/sukoon_app.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';
import '../sukoon_module_kit.dart';

/// مستوى الدورة — course difficulty level.
enum SukoonEduLevel {
  beginner('مبتدئ'),
  intermediate('متوسط'),
  advanced('متقدم'),
  allLevels('كل المستويات');

  const SukoonEduLevel(this.label);

  final String label;
}

/// دورة تعليمية — one course in the catalogue / my learning.
class SukoonEduCourse {
  const SukoonEduCourse({
    required this.id,
    required this.title,
    required this.instructor,
    required this.lessonsCount,
    this.completedLessons = 0,
    this.rating = 0,
    this.reviewsCount = 0,
    this.durationLabel,
    this.level = SukoonEduLevel.allLevels,
    this.category,
    this.priceLabel,
    this.icon = Icons.school_outlined,
    this.isNew = false,
  });

  final String id;
  final String title;
  final String instructor;
  final int lessonsCount;
  final int completedLessons;

  /// 0..5.
  final double rating;
  final int reviewsCount;
  final String? durationLabel;
  final SukoonEduLevel level;
  final String? category;

  /// e.g. «مجاني» or a formatted price; null hides the price row.
  final String? priceLabel;
  final IconData icon;
  final bool isNew;

  double get progress =>
      lessonsCount <= 0 ? 0 : (completedLessons / lessonsCount).clamp(0.0, 1.0);

  bool get started => completedLessons > 0;
  bool get finished => lessonsCount > 0 && completedLessons >= lessonsCount;
  int get remainingLessons => math.max(0, lessonsCount - completedLessons);
}

/// نجوم التقييم — five-star rating row (full / half / empty, RTL safe).
class SukoonEduStars extends StatelessWidget {
  const SukoonEduStars({super.key, required this.rating, this.size = 16});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Semantics(
      container: true,
      label: 'التقييم ${sukoonArNum(rating, decimals: 1)} من ٥',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 1; i <= 5; i++)
            Icon(
              rating >= i - 0.25
                  ? Icons.star_rounded
                  : rating >= i - 0.75
                  ? Icons.star_half_rounded
                  : Icons.star_border_rounded,
              size: size,
              color: scheme.tertiary,
            ),
        ],
      ),
    );
  }
}

/// بطاقة دورة — course card: petal cover art with seed motif, category
/// and level chips, rating, lessons/duration meta, progress or price,
/// and a continue/start action.
class SukoonEduCourseCard extends StatelessWidget {
  const SukoonEduCourseCard({
    super.key,
    required this.course,
    this.onTap,
    this.onAction,
    this.compact = false,
  });

  final SukoonEduCourse course;
  final VoidCallback? onTap;

  /// Continue / enrol action; label derives from progress.
  final VoidCallback? onAction;

  /// Horizontal compact layout for lists.
  final bool compact;

  String get _actionLabel => course.finished
      ? 'مراجعة الدورة'
      : course.started
      ? 'أكمل من حيث توقفت'
      : 'ابدأ التعلم';

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return _CompactCourseCard(course: course, onTap: onTap);
    }
    final ColorScheme scheme = context.colors;
    return SukoonModuleCard(
      padding: EdgeInsetsDirectional.zero,
      onTap: onTap,
      semanticLabel:
          'دورة ${course.title}، مع ${course.instructor}، '
          '${sukoonArInt(course.lessonsCount)} درسًا، '
          'أنجزت ${sukoonArPercent(course.progress)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CourseCover(course: course),
          Padding(
            padding: const EdgeInsetsDirectional.all(SukoonSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    if (course.category != null)
                      _MetaChip(label: course.category!, filled: true),
                    const SizedBox(width: 6),
                    _MetaChip(label: course.level.label),
                    const Spacer(),
                    if (course.priceLabel != null)
                      Text(
                        course.priceLabel!,
                        style: context.textTheme.titleSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: SukoonSpacing.sm),
                Text(
                  course.title,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.35,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  'مع ${course.instructor}',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: SukoonSpacing.sm),
                Row(
                  children: <Widget>[
                    SukoonEduStars(rating: course.rating),
                    const SizedBox(width: 6),
                    Text(
                      sukoonArNum(course.rating, decimals: 1),
                      style: context.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (course.reviewsCount > 0)
                      Text(
                        ' (${sukoonArInt(course.reviewsCount)} تقييم)',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: SukoonSpacing.sm),
                Wrap(
                  spacing: SukoonSpacing.md,
                  runSpacing: 4,
                  children: <Widget>[
                    _MetaFact(
                      icon: Icons.play_lesson_outlined,
                      label: '${sukoonArInt(course.lessonsCount)} درسًا',
                    ),
                    if (course.durationLabel != null)
                      _MetaFact(
                        icon: Icons.schedule_rounded,
                        label: course.durationLabel!,
                      ),
                    if (course.started && !course.finished)
                      _MetaFact(
                        icon: Icons.flag_outlined,
                        label: 'تبقّى ${sukoonArInt(course.remainingLessons)}',
                      ),
                  ],
                ),
                if (course.started) ...<Widget>[
                  const SizedBox(height: SukoonSpacing.sm),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: SukoonModuleBar(
                          value: course.progress,
                          semanticLabel: 'تقدّم الدورة',
                        ),
                      ),
                      const SizedBox(width: SukoonSpacing.xs),
                      Text(
                        sukoonArPercent(course.progress),
                        style: context.textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
                if (onAction != null) ...<Widget>[
                  const SizedBox(height: SukoonSpacing.md),
                  SukoonModuleAction(
                    label: _actionLabel,
                    icon: course.finished
                        ? Icons.replay_rounded
                        : Icons.play_arrow_rounded,
                    onTap: onAction,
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

class _CourseCover extends StatelessWidget {
  const _CourseCover({required this.course});

  final SukoonEduCourse course;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return ClipRRect(
      borderRadius: const BorderRadiusDirectional.only(
        topStart: Radius.circular(SukoonRadius.lg),
        topEnd: Radius.circular(SukoonRadius.lg),
      ).resolve(Directionality.of(context)),
      child: SizedBox(
        height: 118,
        width: double.infinity,
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: <Color>[
                      scheme.primaryContainer,
                      Color.lerp(
                        scheme.primaryContainer,
                        scheme.tertiaryContainer,
                        0.65,
                      )!,
                    ],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: _PetalPatternPainter(
                  color: scheme.primary.withValues(alpha: 0.16),
                  seed: scheme.tertiary.withValues(alpha: 0.55),
                ),
              ),
            ),
            Center(
              child: Container(
                width: 58,
                height: 58,
                decoration: ShapeDecoration(
                  color: scheme.surfaceContainerLowest.withValues(alpha: 0.92),
                  shape: const SukoonPetalBorder(radius: 20, seedRadius: 8),
                ),
                child: Icon(course.icon, size: 30, color: scheme.primary),
              ),
            ),
            if (course.isNew)
              PositionedDirectional(
                top: SukoonSpacing.sm,
                start: SukoonSpacing.sm,
                child: Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: SukoonSpacing.xs,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.tertiary,
                    borderRadius: BorderRadius.circular(SukoonRadius.pill),
                  ),
                  child: Text(
                    'جديد',
                    style: context.textTheme.labelMedium?.copyWith(
                      color: scheme.onTertiary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            if (course.finished)
              PositionedDirectional(
                top: SukoonSpacing.sm,
                end: SukoonSpacing.sm,
                child: Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: SukoonSpacing.xs,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(SukoonRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: scheme.onPrimary,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'مكتملة',
                        style: context.textTheme.labelMedium?.copyWith(
                          color: scheme.onPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Scattered petal arcs + seed dots, the Sukoon cover pattern.
class _PetalPatternPainter extends CustomPainter {
  const _PetalPatternPainter({required this.color, required this.seed});

  final Color color;
  final Color seed;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint petal = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = color;
    const double step = 46;
    int row = 0;
    for (double y = -step; y < size.height + step; y += step, row++) {
      for (
        double x = (row.isEven ? -step / 2 : 0);
        x < size.width + step;
        x += step
      ) {
        canvas.drawArc(
          Rect.fromCircle(center: Offset(x, y), radius: 17),
          math.pi * 0.15,
          math.pi * 1.25,
          false,
          petal,
        );
        canvas.drawCircle(Offset(x + 17, y - 6), 2.2, Paint()..color = seed);
      }
    }
  }

  @override
  bool shouldRepaint(_PetalPatternPainter old) =>
      old.color != color || old.seed != seed;
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label, this.filled = false});

  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: SukoonSpacing.xs,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: filled
            ? scheme.primary.withValues(alpha: 0.13)
            : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(SukoonRadius.pill),
        border: Border.all(
          color: filled ? Colors.transparent : scheme.outlineVariant,
        ),
      ),
      child: Text(
        label,
        style: context.textTheme.labelMedium?.copyWith(
          color: filled ? scheme.primary : scheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MetaFact extends StatelessWidget {
  const _MetaFact({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 16, color: scheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          label,
          style: context.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _CompactCourseCard extends StatelessWidget {
  const _CompactCourseCard({required this.course, this.onTap});

  final SukoonEduCourse course;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return SukoonModuleCard(
      padding: const EdgeInsetsDirectional.all(SukoonSpacing.sm),
      onTap: onTap,
      semanticLabel:
          'دورة ${course.title}، أنجزت ${sukoonArPercent(course.progress)}',
      child: Row(
        children: <Widget>[
          Container(
            width: 62,
            height: 62,
            decoration: ShapeDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  scheme.primaryContainer,
                  scheme.tertiaryContainer,
                ],
              ),
              shape: const SukoonPetalBorder(radius: 19, seedRadius: 7),
            ),
            child: Icon(course.icon, size: 28, color: scheme.primary),
          ),
          const SizedBox(width: SukoonSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  course.title,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${course.instructor} · '
                  '${sukoonArInt(course.completedLessons)}/'
                  '${sukoonArInt(course.lessonsCount)} درسًا',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 7),
                SukoonModuleBar(
                  value: course.progress,
                  height: 7,
                  semanticLabel: 'تقدّم ${course.title}',
                ),
              ],
            ),
          ),
          const SizedBox(width: SukoonSpacing.sm),
          Column(
            children: <Widget>[
              Text(
                sukoonArPercent(course.progress),
                style: context.textTheme.titleSmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Icon(Icons.chevron_left_rounded, size: 20, color: scheme.outline),
            ],
          ),
        ],
      ),
    );
  }
}

/// فصل داخل درس — one chapter / segment of a lesson.
class SukoonEduChapter {
  const SukoonEduChapter({
    required this.title,
    required this.startLabel,
    this.durationLabel,
    this.completed = false,
    this.locked = false,
  });

  final String title;

  /// Timestamp label, e.g. «٠٤:٣٠».
  final String startLabel;
  final String? durationLabel;
  final bool completed;
  final bool locked;
}

/// مشغّل الدرس — lesson player UI chrome: painted video area with
/// play/pause, seek bar, speed selector, and a chapters list. Playback
/// itself is the host's job; this widget owns the calm Sukoon chrome
/// and reports every interaction.
class SukoonEduLessonPlayer extends StatefulWidget {
  const SukoonEduLessonPlayer({
    super.key,
    required this.title,
    this.subtitle,
    this.chapters = const <SukoonEduChapter>[],
    this.initialChapter = 0,
    this.progress = 0,
    this.elapsedLabel = '٠٠:٠٠',
    this.totalLabel = '٠٠:٠٠',
    this.speeds = const <double>[0.75, 1, 1.25, 1.5, 2],
    this.onPlayChanged,
    this.onSeek,
    this.onSpeedChanged,
    this.onChapterSelected,
    this.onFullscreen,
  });

  final String title;
  final String? subtitle;
  final List<SukoonEduChapter> chapters;
  final int initialChapter;

  /// Playback position 0..1 (host-driven).
  final double progress;
  final String elapsedLabel;
  final String totalLabel;
  final List<double> speeds;
  final ValueChanged<bool>? onPlayChanged;
  final ValueChanged<double>? onSeek;
  final ValueChanged<double>? onSpeedChanged;
  final ValueChanged<int>? onChapterSelected;
  final VoidCallback? onFullscreen;

  @override
  State<SukoonEduLessonPlayer> createState() => _SukoonEduLessonPlayerState();
}

class _SukoonEduLessonPlayerState extends State<SukoonEduLessonPlayer> {
  bool _playing = false;
  late int _chapter;
  late double _speed;
  double? _scrubbing;

  @override
  void initState() {
    super.initState();
    _chapter = widget.initialChapter;
    _speed = widget.speeds.contains(1) ? 1 : widget.speeds.first;
  }

  double get _shownProgress => _scrubbing ?? widget.progress;

  void _togglePlay() {
    setState(() => _playing = !_playing);
    widget.onPlayChanged?.call(_playing);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return SukoonModuleCard(
      padding: EdgeInsetsDirectional.zero,
      semanticLabel:
          'درس ${widget.title}، ${_playing ? 'قيد التشغيل' : 'متوقف'}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _VideoArea(
            playing: _playing,
            progress: _shownProgress,
            elapsedLabel: widget.elapsedLabel,
            totalLabel: widget.totalLabel,
            onTogglePlay: _togglePlay,
            onSeek: (double v) {
              setState(() => _scrubbing = v);
              widget.onSeek?.call(v);
            },
            onSeekEnd: () => setState(() => _scrubbing = null),
            onFullscreen: widget.onFullscreen,
          ),
          Padding(
            padding: const EdgeInsetsDirectional.all(SukoonSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            widget.title,
                            style: context.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              height: 1.35,
                            ),
                          ),
                          if (widget.subtitle != null)
                            Text(
                              widget.subtitle!,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SukoonSeedDot(size: 7),
                  ],
                ),
                const SizedBox(height: SukoonSpacing.sm),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.speed_rounded,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'سرعة التشغيل',
                      style: context.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    for (final double speed in widget.speeds) ...<Widget>[
                      _SpeedChip(
                        speed: speed,
                        selected: speed == _speed,
                        onTap: () {
                          setState(() => _speed = speed);
                          widget.onSpeedChanged?.call(speed);
                        },
                      ),
                      const SizedBox(width: 5),
                    ],
                  ],
                ),
                if (widget.chapters.isNotEmpty) ...<Widget>[
                  const SizedBox(height: SukoonSpacing.md),
                  Text(
                    'فصول الدرس',
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: SukoonSpacing.xs),
                  for (int i = 0; i < widget.chapters.length; i++) ...<Widget>[
                    _ChapterRow(
                      chapter: widget.chapters[i],
                      index: i,
                      active: i == _chapter,
                      playing: _playing && i == _chapter,
                      onTap: widget.chapters[i].locked
                          ? null
                          : () {
                              setState(() => _chapter = i);
                              widget.onChapterSelected?.call(i);
                            },
                    ),
                    if (i != widget.chapters.length - 1)
                      Divider(
                        height: 1,
                        color: scheme.outlineVariant.withValues(alpha: 0.6),
                      ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoArea extends StatelessWidget {
  const _VideoArea({
    required this.playing,
    required this.progress,
    required this.elapsedLabel,
    required this.totalLabel,
    required this.onTogglePlay,
    required this.onSeek,
    required this.onSeekEnd,
    this.onFullscreen,
  });

  final bool playing;
  final double progress;
  final String elapsedLabel;
  final String totalLabel;
  final VoidCallback onTogglePlay;
  final ValueChanged<double> onSeek;
  final VoidCallback onSeekEnd;
  final VoidCallback? onFullscreen;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return ClipRRect(
      borderRadius: const BorderRadiusDirectional.only(
        topStart: Radius.circular(SukoonRadius.lg),
        topEnd: Radius.circular(SukoonRadius.lg),
      ).resolve(Directionality.of(context)),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: <Color>[
                      scheme.primaryContainer,
                      Color.lerp(
                        scheme.primaryContainer,
                        scheme.secondaryContainer,
                        0.6,
                      )!,
                    ],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: _PetalPatternPainter(
                  color: scheme.primary.withValues(alpha: 0.14),
                  seed: scheme.tertiary.withValues(alpha: 0.5),
                ),
              ),
            ),
            Center(
              child: Semantics(
                button: true,
                label: playing ? 'إيقاف الدرس مؤقتًا' : 'تشغيل الدرس',
                child: SukoonPressable(
                  onTap: onTogglePlay,
                  child: AnimatedContainer(
                    duration: sukoonModuleMotion(context, SukoonMotion.quick),
                    width: playing ? 58 : 68,
                    height: playing ? 58 : 68,
                    decoration: ShapeDecoration(
                      color: scheme.primary.withValues(
                        alpha: playing ? 0.82 : 1,
                      ),
                      shape: const SukoonPetalBorder(
                        radius: 24,
                        seedRadius: 10,
                      ),
                      shadows: <BoxShadow>[
                        BoxShadow(
                          color: scheme.shadow.withValues(alpha: 0.22),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      size: 34,
                      color: scheme.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              start: SukoonSpacing.sm,
              end: SukoonSpacing.sm,
              bottom: SukoonSpacing.xs,
              child: Column(
                children: <Widget>[
                  Semantics(
                    label: 'موضع التشغيل',
                    value: sukoonArPercent(progress),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (TapDownDetails d) {
                        final RenderBox box =
                            context.findRenderObject()! as RenderBox;
                        final double fx = (d.localPosition.dx / box.size.width)
                            .clamp(0.0, 1.0);
                        onSeek(rtl ? 1 - fx : fx);
                        onSeekEnd();
                      },
                      onHorizontalDragUpdate: (DragUpdateDetails d) {
                        final RenderBox box =
                            context.findRenderObject()! as RenderBox;
                        final double fx = (d.localPosition.dx / box.size.width)
                            .clamp(0.0, 1.0);
                        onSeek(rtl ? 1 - fx : fx);
                      },
                      onHorizontalDragEnd: (_) => onSeekEnd(),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          vertical: 8,
                        ),
                        child: SukoonModuleBar(
                          value: progress,
                          height: 6,
                          color: scheme.tertiary,
                          trackColor: scheme.onPrimaryContainer.withValues(
                            alpha: 0.25,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: <Widget>[
                      Text(
                        '$elapsedLabel / $totalLabel',
                        style: context.textTheme.labelMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      if (onFullscreen != null)
                        Semantics(
                          button: true,
                          label: 'ملء الشاشة',
                          child: SukoonPressable(
                            onTap: onFullscreen,
                            child: Icon(
                              Icons.fullscreen_rounded,
                              size: 22,
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                    ],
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

class _SpeedChip extends StatelessWidget {
  const _SpeedChip({
    required this.speed,
    required this.selected,
    required this.onTap,
  });

  final double speed;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final String label = speed == speed.roundToDouble()
        ? '${sukoonArInt(speed.round())}×'
        : '${sukoonArNum(speed, decimals: 2).replaceAll(RegExp(r'٠+$'), '')}×';
    return Semantics(
      button: true,
      selected: selected,
      label: 'سرعة $label',
      child: SukoonPressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 9,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: selected ? scheme.primary : scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
            ),
          ),
          child: Text(
            label,
            style: context.textTheme.labelMedium?.copyWith(
              color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChapterRow extends StatelessWidget {
  const _ChapterRow({
    required this.chapter,
    required this.index,
    required this.active,
    required this.playing,
    this.onTap,
  });

  final SukoonEduChapter chapter;
  final int index;
  final bool active;
  final bool playing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Widget row = Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: SukoonSpacing.xs,
        vertical: 9,
      ),
      decoration: ShapeDecoration(
        color: active
            ? scheme.primary.withValues(alpha: 0.09)
            : Colors.transparent,
        shape: const SukoonPetalBorder(radius: 14, seedRadius: 6),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: chapter.completed
                  ? scheme.primaryContainer
                  : active
                  ? scheme.primary
                  : scheme.surfaceContainerLow,
              shape: BoxShape.circle,
            ),
            child: Icon(
              chapter.locked
                  ? Icons.lock_outline_rounded
                  : chapter.completed
                  ? Icons.check_rounded
                  : playing
                  ? Icons.equalizer_rounded
                  : Icons.play_arrow_rounded,
              size: 17,
              color: chapter.completed
                  ? scheme.onPrimaryContainer
                  : active
                  ? scheme.onPrimary
                  : scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: SukoonSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  chapter.title,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                    color: chapter.locked ? scheme.onSurfaceVariant : null,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (chapter.durationLabel != null)
                  Text(
                    chapter.durationLabel!,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            chapter.startLabel,
            style: context.textTheme.labelLarge?.copyWith(
              color: active ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
    final Widget labelled = Semantics(
      container: true,
      selected: active,
      label:
          'الفصل ${sukoonArInt(index + 1)}: ${chapter.title}، '
          'يبدأ عند ${chapter.startLabel}'
          '${chapter.locked ? '، مقفل' : ''}'
          '${chapter.completed ? '، مكتمل' : ''}',
      button: onTap != null,
      child: row,
    );
    return onTap == null
        ? labelled
        : SukoonPressable(onTap: onTap, child: labelled);
  }
}

/// بطاقة شهادة — certificate card with a painted double petal border,
/// golden seed seal, recipient, course and signature lines.
class SukoonEduCertificate extends StatelessWidget {
  const SukoonEduCertificate({
    super.key,
    required this.recipientName,
    required this.courseTitle,
    this.issuer = 'أكاديمية سكون',
    this.dateLabel,
    this.gradeLabel,
    this.certificateId,
    this.onShare,
    this.onDownload,
  });

  final String recipientName;
  final String courseTitle;
  final String issuer;
  final String? dateLabel;
  final String? gradeLabel;
  final String? certificateId;
  final VoidCallback? onShare;
  final VoidCallback? onDownload;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Semantics(
      container: true,
      label: 'شهادة إتمام دورة $courseTitle باسم $recipientName من $issuer',
      child: Container(
        decoration: ShapeDecoration(
          color: scheme.surfaceContainerLowest,
          shape: SukoonPetalBorder(
            side: BorderSide(color: scheme.tertiary, width: 1.6),
          ),
          shadows: <BoxShadow>[
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.07),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: CustomPaint(
                painter: _CertificateFramePainter(
                  color: scheme.tertiary.withValues(alpha: 0.65),
                  seed: scheme.tertiary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.all(SukoonSpacing.xl),
              child: Column(
                children: <Widget>[
                  _Seal(color: scheme.tertiary, core: scheme.primary),
                  const SizedBox(height: SukoonSpacing.sm),
                  Text(
                    'شهادة إتمام',
                    style: context.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'تشهد $issuer بأن',
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: SukoonSpacing.xs),
                  Text(
                    recipientName,
                    textAlign: TextAlign.center,
                    style: context.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.tertiary,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: SukoonSpacing.xs),
                  Text(
                    'قد أتمّ بنجاح دورة',
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    courseTitle,
                    textAlign: TextAlign.center,
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.35,
                    ),
                  ),
                  if (gradeLabel != null) ...<Widget>[
                    const SizedBox(height: SukoonSpacing.sm),
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: SukoonSpacing.sm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(SukoonRadius.pill),
                      ),
                      child: Text(
                        'التقدير: $gradeLabel',
                        style: context.textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: SukoonSpacing.lg),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _SignatureBlock(
                          label: 'تاريخ الإصدار',
                          value: dateLabel ?? '—',
                        ),
                      ),
                      const SukoonSeedDot(size: 7),
                      Expanded(
                        child: _SignatureBlock(
                          label: 'رقم الشهادة',
                          value: certificateId ?? '—',
                          alignEnd: true,
                        ),
                      ),
                    ],
                  ),
                  if (onShare != null || onDownload != null) ...<Widget>[
                    const SizedBox(height: SukoonSpacing.md),
                    Row(
                      children: <Widget>[
                        if (onDownload != null)
                          Expanded(
                            child: SukoonModuleAction(
                              label: 'تنزيل الشهادة',
                              icon: Icons.download_rounded,
                              onTap: onDownload,
                            ),
                          ),
                        if (onDownload != null && onShare != null)
                          const SizedBox(width: SukoonSpacing.sm),
                        if (onShare != null)
                          Expanded(
                            child: SukoonModuleAction(
                              label: 'مشاركة',
                              icon: Icons.share_outlined,
                              filled: false,
                              onTap: onShare,
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignatureBlock extends StatelessWidget {
  const _SignatureBlock({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          value,
          style: context.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Container(width: 84, height: 1.2, color: scheme.outlineVariant),
        const SizedBox(height: 3),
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

class _Seal extends StatelessWidget {
  const _Seal({required this.color, required this.core});

  final Color color;
  final Color core;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size.square(72),
      painter: _SealPainter(color: color, core: core),
    );
  }
}

class _SealPainter extends CustomPainter {
  const _SealPainter({required this.color, required this.core});

  final Color color;
  final Color core;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    // Ribbon tails.
    final Paint ribbon = Paint()..color = color.withValues(alpha: 0.75);
    for (final double dir in <double>[-1, 1]) {
      final Path tail = Path()
        ..moveTo(center.dx + dir * 8, center.dy + 14)
        ..lineTo(center.dx + dir * 20, size.height - 2)
        ..lineTo(center.dx + dir * 9, size.height - 8)
        ..lineTo(center.dx + dir * 2, size.height - 1)
        ..close();
      canvas.drawPath(tail, ribbon);
    }
    // Scalloped rosette.
    final Path rosette = Path();
    const int petals = 12;
    for (int i = 0; i <= petals * 2; i++) {
      final double angle = i / (petals * 2) * math.pi * 2;
      final double radius = i.isEven ? 26 : 21.5;
      final Offset p =
          center +
          Offset(math.cos(angle), math.sin(angle)) * radius -
          const Offset(0, 6);
      if (i == 0) {
        rosette.moveTo(p.dx, p.dy);
      } else {
        rosette.lineTo(p.dx, p.dy);
      }
    }
    rosette.close();
    canvas.drawPath(rosette, Paint()..color = color);
    canvas.drawCircle(center - const Offset(0, 6), 17, Paint()..color = core);
    // Seed sprout in the middle.
    final Offset c = center - const Offset(0, 6);
    canvas.drawCircle(c + const Offset(0, 5), 3.4, Paint()..color = color);
    final Paint leaf = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(
      Rect.fromCircle(center: c + const Offset(-4, -3), radius: 6),
      math.pi * 0.9,
      math.pi * 0.9,
      false,
      leaf,
    );
    canvas.drawArc(
      Rect.fromCircle(center: c + const Offset(4, -3), radius: 6),
      -math.pi * 0.8,
      math.pi * 0.9,
      false,
      leaf,
    );
  }

  @override
  bool shouldRepaint(_SealPainter old) =>
      old.color != color || old.core != core;
}

class _CertificateFramePainter extends CustomPainter {
  const _CertificateFramePainter({required this.color, required this.seed});

  final Color color;
  final Color seed;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect inner = (Offset.zero & size).deflate(10);
    final RRect rrect = RRect.fromRectAndCorners(
      inner,
      topLeft: const Radius.circular(22),
      topRight: const Radius.circular(22),
      bottomRight: const Radius.circular(22),
      bottomLeft: const Radius.circular(8),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = color,
    );
    // Seed dots in the corners.
    for (final Offset corner in <Offset>[
      inner.topLeft + const Offset(14, 14),
      inner.topRight + const Offset(-14, 14),
      inner.bottomRight + const Offset(-14, -14),
      inner.bottomLeft + const Offset(14, -14),
    ]) {
      canvas.drawCircle(corner, 3, Paint()..color = seed);
      canvas.drawCircle(
        corner,
        6.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = seed.withValues(alpha: 0.55),
      );
    }
  }

  @override
  bool shouldRepaint(_CertificateFramePainter old) =>
      old.color != color || old.seed != seed;
}

/// يوم مذاكرة — one day of study activity (minutes) for the streak.
class SukoonEduStudyDay {
  const SukoonEduStudyDay({required this.label, required this.minutes});

  final String label;
  final int minutes;
}

/// شريط سلسلة المذاكرة — study streak heat strip: GitHub-style cells
/// coloured by minutes, current streak flame, weekly total and goal.
class SukoonEduStreakStrip extends StatelessWidget {
  const SukoonEduStreakStrip({
    super.key,
    required this.days,
    this.dailyGoalMinutes = 30,
    this.title = 'سلسلة مذاكرتك',
    this.onDayTap,
  });

  /// Oldest first; the last entry is today.
  final List<SukoonEduStudyDay> days;
  final int dailyGoalMinutes;
  final String title;
  final ValueChanged<SukoonEduStudyDay>? onDayTap;

  /// Consecutive goal-met days ending today (today may still be open).
  int get streak {
    int count = 0;
    for (int i = days.length - 1; i >= 0; i--) {
      if (days[i].minutes >= dailyGoalMinutes) {
        count++;
      } else if (i == days.length - 1) {
        continue; // today is not over yet
      } else {
        break;
      }
    }
    return count;
  }

  int get totalMinutes =>
      days.fold(0, (int a, SukoonEduStudyDay d) => a + d.minutes);

  int get bestDayMinutes =>
      days.fold(0, (int a, SukoonEduStudyDay d) => math.max(a, d.minutes));

  Color _cellColor(ColorScheme scheme, int minutes) {
    if (minutes <= 0) {
      return scheme.surfaceContainerHighest.withValues(alpha: 0.7);
    }
    final double t = (minutes / dailyGoalMinutes).clamp(0.15, 1.0);
    return Color.lerp(
      scheme.primary.withValues(alpha: 0.25),
      scheme.primary,
      t,
    )!;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final int weeks = (days.length / 7).ceil().clamp(1, 12);
    return SukoonModuleCard(
      semanticLabel:
          '$title: سلسلة ${sukoonArInt(streak)} أيام، '
          'مجموع ${sukoonArInt(totalMinutes)} دقيقة',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonModuleHeader(
            icon: Icons.local_fire_department_outlined,
            title: title,
            subtitle: 'هدفك اليومي ${sukoonArInt(dailyGoalMinutes)} دقيقة',
            iconColor: scheme.tertiary,
            trailing: Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: SukoonSpacing.sm,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: scheme.tertiary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(SukoonRadius.pill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.local_fire_department_rounded,
                    size: 16,
                    color: scheme.tertiary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${sukoonArInt(streak)} أيام',
                    style: context.textTheme.labelLarge?.copyWith(
                      color: scheme.tertiary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          // Heat grid: columns are weeks, rows are weekdays.
          Semantics(
            container: true,
            label: 'خريطة نشاط المذاكرة لآخر ${sukoonArInt(days.length)} يومًا',
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                for (int w = 0; w < weeks; w++)
                  Column(
                    children: <Widget>[
                      for (int d = 0; d < 7; d++) ...<Widget>[
                        _HeatCell(
                          day: (w * 7 + d) < days.length
                              ? days[w * 7 + d]
                              : null,
                          color: (w * 7 + d) < days.length
                              ? _cellColor(scheme, days[w * 7 + d].minutes)
                              : Colors.transparent,
                          isToday: w * 7 + d == days.length - 1,
                          goalMet:
                              (w * 7 + d) < days.length &&
                              days[w * 7 + d].minutes >= dailyGoalMinutes,
                          onTap: onDayTap == null || (w * 7 + d) >= days.length
                              ? null
                              : () => onDayTap!(days[w * 7 + d]),
                        ),
                        if (d != 6) const SizedBox(height: 4),
                      ],
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          Row(
            children: <Widget>[
              Text(
                'أقل',
                style: context.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 5),
              for (final int sample in <int>[0, 10, 20, 30, 45]) ...<Widget>[
                Container(
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                    color: _cellColor(scheme, sample),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 3),
              ],
              Text(
                'أكثر',
                style: context.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Text(
                'المجموع ${sukoonArInt(totalMinutes)} دقيقة · '
                'الأفضل ${sukoonArInt(bestDayMinutes)}',
                style: context.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeatCell extends StatelessWidget {
  const _HeatCell({
    required this.day,
    required this.color,
    required this.isToday,
    required this.goalMet,
    this.onTap,
  });

  final SukoonEduStudyDay? day;
  final Color color;
  final bool isToday;
  final bool goalMet;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Widget cell = Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(6),
          topRight: Radius.circular(6),
          bottomRight: Radius.circular(6),
          bottomLeft: Radius.circular(2),
        ),
        border: isToday ? Border.all(color: scheme.tertiary, width: 1.8) : null,
      ),
      child: goalMet
          ? Center(
              child: Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.tertiaryContainer,
                  shape: BoxShape.circle,
                ),
              ),
            )
          : null,
    );
    if (day == null) {
      return cell;
    }
    final Widget labelled = Semantics(
      container: true,
      label:
          '${day!.label}: ${sukoonArInt(day!.minutes)} دقيقة مذاكرة'
          '${isToday ? '، اليوم' : ''}',
      button: onTap != null,
      child: cell,
    );
    return onTap == null
        ? labelled
        : SukoonPressable(onTap: onTap, child: labelled);
  }
}
