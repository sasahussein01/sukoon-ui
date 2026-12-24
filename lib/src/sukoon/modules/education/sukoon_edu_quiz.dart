// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 education module (quiz): a complete MCQ quiz engine —
// progress, optional countdown timer, instant or end feedback, results
// screen with score ring and answer review — plus 3D-ish flip
// flashcards with know / still-learning grading. Arabic RTL first,
// theme-token driven, reduced-motion aware.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../color_scheme.dart';
import '../../../divider.dart';
import '../../../icons.dart';
import '../../app/sukoon_app.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';
import '../sukoon_module_kit.dart';

/// سؤال اختيار من متعدد — one multiple-choice question.
class SukoonEduQuestion {
  const SukoonEduQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    this.explanation,
    this.points = 1,
  }) : assert(correctIndex >= 0);

  final String prompt;
  final List<String> options;
  final int correctIndex;

  /// Shown after answering (instant mode) and in the review.
  final String? explanation;
  final int points;
}

/// نتيجة اختبار — the finished quiz result handed to the host.
class SukoonEduQuizResult {
  const SukoonEduQuizResult({
    required this.answers,
    required this.correctCount,
    required this.totalCount,
    required this.earnedPoints,
    required this.totalPoints,
    required this.elapsed,
  });

  /// Chosen option index per question (-1 = skipped / timed out).
  final List<int> answers;
  final int correctCount;
  final int totalCount;
  final int earnedPoints;
  final int totalPoints;
  final Duration elapsed;

  double get fraction => totalPoints <= 0 ? 0 : earnedPoints / totalPoints;

  bool get passed => fraction >= 0.6;
}

/// محرك الاختبارات — quiz engine: one question at a time, progress bar
/// and dots, optional countdown, instant-feedback or exam mode, then a
/// results screen with score ring and full answer review.
///
/// ```dart
/// SukoonEduQuiz(
///   title: 'اختبار الجغرافيا',
///   questions: [...],
///   timeLimit: Duration(minutes: 5),
///   onFinished: (result) => save(result),
/// )
/// ```
class SukoonEduQuiz extends StatefulWidget {
  const SukoonEduQuiz({
    super.key,
    required this.questions,
    this.title = 'اختبار قصير',
    this.subtitle,
    this.timeLimit,
    this.instantFeedback = true,
    this.allowSkip = false,
    this.onFinished,
    this.onRestart,
  });

  final List<SukoonEduQuestion> questions;
  final String title;
  final String? subtitle;

  /// Optional countdown for the whole quiz; auto-finishes at zero.
  final Duration? timeLimit;

  /// True: reveal correctness immediately. False: exam mode.
  final bool instantFeedback;
  final bool allowSkip;
  final ValueChanged<SukoonEduQuizResult>? onFinished;
  final VoidCallback? onRestart;

  @override
  State<SukoonEduQuiz> createState() => _SukoonEduQuizState();
}

enum _QuizPhase { answering, revealed, finished }

class _SukoonEduQuizState extends State<SukoonEduQuiz> {
  int _index = 0;
  int? _selected;
  _QuizPhase _phase = _QuizPhase.answering;
  final List<int> _answers = <int>[];
  Timer? _timer;
  Duration _remaining = Duration.zero;
  final Stopwatch _stopwatch = Stopwatch();

  SukoonEduQuestion get _question => widget.questions[_index];
  bool get _isLast => _index >= widget.questions.length - 1;
  int get _correctSoFar {
    int count = 0;
    for (int i = 0; i < _answers.length; i++) {
      if (_answers[i] == widget.questions[i].correctIndex) {
        count++;
      }
    }
    return count;
  }

  @override
  void initState() {
    super.initState();
    _stopwatch.start();
    if (widget.timeLimit != null) {
      _remaining = widget.timeLimit!;
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) {
          return;
        }
        setState(() {
          _remaining -= const Duration(seconds: 1);
          if (_remaining <= Duration.zero) {
            _remaining = Duration.zero;
            _finish(timedOut: true);
          }
        });
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  void _choose(int option) {
    if (_phase != _QuizPhase.answering) {
      return;
    }
    setState(() {
      _selected = option;
      if (widget.instantFeedback) {
        _phase = _QuizPhase.revealed;
      }
    });
  }

  void _next() {
    if (_phase == _QuizPhase.finished) {
      return;
    }
    _answers.add(_selected ?? -1);
    if (_isLast) {
      _finish();
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _phase = _QuizPhase.answering;
    });
  }

  void _finish({bool timedOut = false}) {
    if (_phase == _QuizPhase.finished) {
      return;
    }
    _timer?.cancel();
    _stopwatch.stop();
    if (timedOut) {
      // Record the current selection, pad the rest as skipped.
      if (_answers.length == _index) {
        _answers.add(_selected ?? -1);
      }
      while (_answers.length < widget.questions.length) {
        _answers.add(-1);
      }
    }
    setState(() => _phase = _QuizPhase.finished);
    widget.onFinished?.call(_buildResult());
  }

  SukoonEduQuizResult _buildResult() {
    int correct = 0;
    int earned = 0;
    int total = 0;
    for (int i = 0; i < widget.questions.length; i++) {
      total += widget.questions[i].points;
      if (i < _answers.length &&
          _answers[i] == widget.questions[i].correctIndex) {
        correct++;
        earned += widget.questions[i].points;
      }
    }
    return SukoonEduQuizResult(
      answers: List<int>.unmodifiable(_answers),
      correctCount: correct,
      totalCount: widget.questions.length,
      earnedPoints: earned,
      totalPoints: total,
      elapsed: _stopwatch.elapsed,
    );
  }

  void _restart() {
    setState(() {
      _index = 0;
      _selected = null;
      _answers.clear();
      _phase = _QuizPhase.answering;
      _remaining = widget.timeLimit ?? Duration.zero;
    });
    _stopwatch
      ..reset()
      ..start();
    if (widget.timeLimit != null) {
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) {
          return;
        }
        setState(() {
          _remaining -= const Duration(seconds: 1);
          if (_remaining <= Duration.zero) {
            _remaining = Duration.zero;
            _finish(timedOut: true);
          }
        });
      });
    }
    widget.onRestart?.call();
  }

  String get _timerLabel {
    final int m = _remaining.inMinutes;
    final int s = _remaining.inSeconds % 60;
    return '${sukoonArInt(m)}:${sukoonArInt(s).padLeft(2, '٠')}';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty) {
      return const SukoonModuleCard(
        child: SukoonModuleEmpty(
          message: 'لا أسئلة في هذا الاختبار بعد',
          icon: Icons.quiz_outlined,
        ),
      );
    }
    if (_phase == _QuizPhase.finished) {
      return _QuizResults(
        title: widget.title,
        questions: widget.questions,
        result: _buildResult(),
        onRestart: _restart,
      );
    }
    final ColorScheme scheme = context.colors;
    final bool revealed = _phase == _QuizPhase.revealed;
    final bool canProceed = _selected != null || widget.allowSkip || revealed;
    return SukoonModuleCard(
      seedDot: true,
      semanticLabel:
          '${widget.title}: السؤال ${sukoonArInt(_index + 1)} من '
          '${sukoonArInt(widget.questions.length)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonModuleHeader(
            icon: Icons.quiz_outlined,
            title: widget.title,
            subtitle:
                widget.subtitle ??
                'السؤال ${sukoonArInt(_index + 1)} من '
                    '${sukoonArInt(widget.questions.length)}',
            trailing: widget.timeLimit == null
                ? _ScorePill(correct: _correctSoFar)
                : _TimerPill(
                    label: _timerLabel,
                    urgent: _remaining.inSeconds <= 30,
                  ),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          SukoonModuleBar(
            value: (_index + (revealed ? 1 : 0)) / widget.questions.length,
            semanticLabel: 'تقدّم الاختبار',
          ),
          const SizedBox(height: SukoonSpacing.xs),
          _ProgressDots(
            total: widget.questions.length,
            current: _index,
            answers: _answers,
            questions: widget.questions,
            instantFeedback: widget.instantFeedback,
          ),
          const SizedBox(height: SukoonSpacing.md),
          AnimatedSwitcher(
            duration: sukoonModuleMotion(context),
            switchInCurve: SukoonMotion.bloomCurve,
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.04),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: Column(
              key: ValueKey<int>(_index),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  _question.prompt,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: SukoonSpacing.md),
                for (int i = 0; i < _question.options.length; i++) ...<Widget>[
                  _OptionTile(
                    label: _question.options[i],
                    letter: 'أبجد هـوزح'[i.clamp(0, 7)],
                    state: _optionState(i, revealed),
                    onTap: revealed ? null : () => _choose(i),
                  ),
                  if (i != _question.options.length - 1)
                    const SizedBox(height: SukoonSpacing.xs),
                ],
                if (revealed) ...<Widget>[
                  const SizedBox(height: SukoonSpacing.sm),
                  _FeedbackBanner(
                    correct: _selected == _question.correctIndex,
                    explanation: _question.explanation,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            children: <Widget>[
              if (widget.allowSkip && !revealed && _selected == null)
                Expanded(
                  child: SukoonModuleAction(
                    label: 'تخطي السؤال',
                    icon: Icons.skip_next_rounded,
                    filled: false,
                    onTap: _next,
                  ),
                )
              else
                Expanded(
                  child: SukoonModuleAction(
                    label: _isLast
                        ? 'إنهاء وعرض النتيجة'
                        : revealed
                        ? 'السؤال التالي'
                        : 'تأكيد الإجابة',
                    icon: _isLast
                        ? Icons.emoji_events_outlined
                        : Icons.arrow_back_rounded,
                    onTap: canProceed
                        ? () {
                            if (!widget.instantFeedback || revealed) {
                              _next();
                            } else {
                              setState(() => _phase = _QuizPhase.revealed);
                            }
                          }
                        : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.xs),
          Center(
            child: Text(
              'أجبت صح عن ${sukoonArInt(_correctSoFar)} حتى الآن',
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  _OptionState _optionState(int i, bool revealed) {
    if (!revealed) {
      return _selected == i ? _OptionState.selected : _OptionState.idle;
    }
    if (i == _question.correctIndex) {
      return _OptionState.correct;
    }
    if (i == _selected) {
      return _OptionState.wrong;
    }
    return _OptionState.dimmed;
  }
}

enum _OptionState { idle, selected, correct, wrong, dimmed }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.letter,
    required this.state,
    this.onTap,
  });

  final String label;
  final String letter;
  final _OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final (Color bg, Color border, Color fg, IconData? icon) = switch (state) {
      _OptionState.idle => (
        scheme.surfaceContainerLow,
        scheme.outlineVariant,
        scheme.onSurface,
        null,
      ),
      _OptionState.selected => (
        scheme.primary.withValues(alpha: 0.12),
        scheme.primary,
        scheme.onSurface,
        Icons.radio_button_checked_rounded,
      ),
      _OptionState.correct => (
        scheme.primaryContainer,
        scheme.primary,
        scheme.onPrimaryContainer,
        Icons.check_circle_rounded,
      ),
      _OptionState.wrong => (
        scheme.errorContainer,
        scheme.error,
        scheme.onErrorContainer,
        Icons.cancel_rounded,
      ),
      _OptionState.dimmed => (
        scheme.surfaceContainerLow.withValues(alpha: 0.55),
        scheme.outlineVariant.withValues(alpha: 0.6),
        scheme.onSurfaceVariant,
        null,
      ),
    };
    final Widget tile = AnimatedContainer(
      duration: sukoonModuleMotion(context, SukoonMotion.quick),
      curve: SukoonMotion.travelCurve,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: SukoonSpacing.sm,
        vertical: SukoonSpacing.sm,
      ),
      decoration: ShapeDecoration(
        color: bg,
        shape: SukoonPetalBorder(
          radius: SukoonRadius.md,
          seedRadius: 8,
          side: BorderSide(
            color: border,
            width: state == _OptionState.idle ? 1 : 1.7,
          ),
        ),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: border.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                letter,
                style: context.textTheme.labelLarge?.copyWith(
                  color: border,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: SukoonSpacing.sm),
          Expanded(
            child: Text(
              label,
              style: context.textTheme.bodyLarge?.copyWith(
                color: fg,
                fontWeight: state == _OptionState.idle
                    ? FontWeight.w500
                    : FontWeight.w700,
                height: 1.4,
              ),
            ),
          ),
          if (icon != null) Icon(icon, size: 22, color: border),
          if (state == _OptionState.correct) ...<Widget>[
            const SizedBox(width: 6),
            const SukoonSeedDot(size: 7),
          ],
        ],
      ),
    );
    final Widget labelled = Semantics(
      button: onTap != null,
      selected: state == _OptionState.selected,
      label:
          'الخيار $letter: $label'
          '${state == _OptionState.correct ? '، إجابة صحيحة' : ''}'
          '${state == _OptionState.wrong ? '، إجابة خاطئة' : ''}',
      child: tile,
    );
    return onTap == null
        ? labelled
        : SukoonPressable(onTap: onTap, child: labelled);
  }
}

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({required this.correct, this.explanation});

  final bool correct;
  final String? explanation;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color accent = correct ? scheme.primary : scheme.error;
    return Container(
      padding: const EdgeInsetsDirectional.all(SukoonSpacing.sm),
      decoration: ShapeDecoration(
        color: accent.withValues(alpha: 0.10),
        shape: const SukoonPetalBorder(radius: 16, seedRadius: 6),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            correct
                ? Icons.celebration_outlined
                : Icons.lightbulb_outline_rounded,
            size: 21,
            color: accent,
          ),
          const SizedBox(width: SukoonSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  correct ? 'إجابة صحيحة، أحسنت' : 'ليست الإجابة الصحيحة',
                  style: context.textTheme.titleSmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (explanation != null)
                  Text(
                    explanation!,
                    style: context.textTheme.bodySmall?.copyWith(
                      height: 1.5,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressDots extends StatelessWidget {
  const _ProgressDots({
    required this.total,
    required this.current,
    required this.answers,
    required this.questions,
    required this.instantFeedback,
  });

  final int total;
  final int current;
  final List<int> answers;
  final List<SukoonEduQuestion> questions;
  final bool instantFeedback;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (int i = 0; i < total; i++) ...<Widget>[
          AnimatedContainer(
            duration: sukoonModuleMotion(context, SukoonMotion.quick),
            width: i == current ? 22 : 9,
            height: 9,
            decoration: BoxDecoration(
              color: i < answers.length
                  ? instantFeedback && answers[i] != questions[i].correctIndex
                        ? scheme.error
                        : scheme.primary
                  : i == current
                  ? scheme.tertiary
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(SukoonRadius.pill),
            ),
          ),
          if (i != total - 1) const SizedBox(width: 5),
        ],
      ],
    );
  }
}

class _ScorePill extends StatelessWidget {
  const _ScorePill({required this.correct});

  final int correct;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: SukoonSpacing.sm,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(SukoonRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.star_rounded, size: 15, color: scheme.tertiary),
          const SizedBox(width: 4),
          Text(
            sukoonArInt(correct),
            style: context.textTheme.labelLarge?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimerPill extends StatelessWidget {
  const _TimerPill({required this.label, required this.urgent});

  final String label;
  final bool urgent;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color accent = urgent ? scheme.error : scheme.primary;
    return Semantics(
      container: true,
      label: 'الوقت المتبقي $label',
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: SukoonSpacing.sm,
          vertical: 5,
        ),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(SukoonRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.timer_outlined, size: 15, color: accent),
            const SizedBox(width: 4),
            Text(
              label,
              style: context.textTheme.labelLarge?.copyWith(
                color: accent,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// شاشة النتائج — results: score ring, verdict, stats, answer review.
class _QuizResults extends StatelessWidget {
  const _QuizResults({
    required this.title,
    required this.questions,
    required this.result,
    required this.onRestart,
  });

  final String title;
  final List<SukoonEduQuestion> questions;
  final SukoonEduQuizResult result;
  final VoidCallback onRestart;

  String get _verdict => switch (result.fraction) {
    >= 0.9 => 'رائع، إتقان شبه كامل',
    >= 0.75 => 'أحسنت، فهم قوي',
    >= 0.6 => 'ناجح، واصل التحسن',
    >= 0.4 => 'قريب، مراجعة سريعة وتتقدم',
    _ => 'بداية، كل خبير بدأ من هنا',
  };

  String get _elapsedLabel {
    final int m = result.elapsed.inMinutes;
    final int s = result.elapsed.inSeconds % 60;
    return m == 0
        ? '${sukoonArInt(s)} ثانية'
        : '${sukoonArInt(m)} د ${sukoonArInt(s)} ث';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return SukoonModuleCard(
      seedDot: true,
      semanticLabel:
          'نتيجة $title: ${sukoonArPercent(result.fraction)}، $_verdict',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonModuleHeader(
            icon: Icons.emoji_events_outlined,
            title: 'نتيجة $title',
            subtitle: _verdict,
            iconColor: scheme.tertiary,
          ),
          const SizedBox(height: SukoonSpacing.md),
          Center(
            child: SukoonModuleRing(
              value: result.fraction,
              size: 152,
              strokeWidth: 13,
              color: result.passed ? scheme.primary : scheme.tertiary,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    sukoonArPercent(result.fraction),
                    style: context.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                  Text(
                    '${sukoonArInt(result.correctCount)} من '
                    '${sukoonArInt(result.totalCount)} صحيحة',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: SukoonModuleStat(
                  icon: Icons.check_circle_outline_rounded,
                  value: sukoonArInt(result.correctCount),
                  label: 'إجابات صحيحة',
                ),
              ),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: SukoonModuleStat(
                  icon: Icons.cancel_outlined,
                  value: sukoonArInt(result.totalCount - result.correctCount),
                  label: 'تحتاج مراجعة',
                  color: scheme.error,
                ),
              ),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: SukoonModuleStat(
                  icon: Icons.timer_outlined,
                  value: _elapsedLabel,
                  label: 'الوقت المستغرق',
                  color: scheme.tertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.md),
          Text(
            'مراجعة الإجابات',
            style: context.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: SukoonSpacing.xs),
          for (int i = 0; i < questions.length; i++) ...<Widget>[
            _ReviewRow(
              question: questions[i],
              chosen: i < result.answers.length ? result.answers[i] : -1,
              index: i,
            ),
            if (i != questions.length - 1)
              Divider(
                height: 1,
                color: scheme.outlineVariant.withValues(alpha: 0.6),
              ),
          ],
          const SizedBox(height: SukoonSpacing.md),
          SukoonModuleAction(
            label: 'إعادة الاختبار',
            icon: Icons.replay_rounded,
            onTap: onRestart,
          ),
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.question,
    required this.chosen,
    required this.index,
  });

  final SukoonEduQuestion question;
  final int chosen;
  final int index;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool correct = chosen == question.correctIndex;
    final Color accent = correct ? scheme.primary : scheme.error;
    return Semantics(
      container: true,
      label:
          'السؤال ${sukoonArInt(index + 1)}: ${question.prompt}، '
          '${correct ? 'أجبت صح' : 'الإجابة الصحيحة: ${question.options[question.correctIndex]}'}',
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.13),
                shape: BoxShape.circle,
              ),
              child: Icon(
                correct ? Icons.check_rounded : Icons.close_rounded,
                size: 18,
                color: accent,
              ),
            ),
            const SizedBox(width: SukoonSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    question.prompt,
                    style: context.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (correct)
                    Text(
                      'إجابتك: ${question.options[chosen]}',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: scheme.primary,
                      ),
                    )
                  else ...<Widget>[
                    Text(
                      chosen < 0
                          ? 'لم تُجب عن هذا السؤال'
                          : 'إجابتك: ${question.options[chosen]}',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: scheme.error,
                      ),
                    ),
                    Text(
                      'الصحيحة: ${question.options[question.correctIndex]}',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  if (question.explanation != null)
                    Text(
                      question.explanation!,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.45,
                      ),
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

/// بطاقة تعليمية — one flashcard (front question, back answer).
class SukoonEduFlashcardData {
  const SukoonEduFlashcardData({
    required this.front,
    required this.back,
    this.hint,
    this.tag,
  });

  final String front;
  final String back;
  final String? hint;
  final String? tag;
}

/// بطاقات تعليمية قابلة للقلب — flashcard deck with 3D-ish flip,
/// progress, and know / still-learning grading that advances the deck
/// and reports a session summary at the end.
class SukoonEduFlashcards extends StatefulWidget {
  const SukoonEduFlashcards({
    super.key,
    required this.cards,
    this.title = 'بطاقات المراجعة',
    this.onGraded,
    this.onFinished,
  });

  final List<SukoonEduFlashcardData> cards;
  final String title;

  /// (card, knewIt) for every grade.
  final void Function(SukoonEduFlashcardData card, bool knewIt)? onGraded;

  /// (knownCount, totalCount) when the deck ends.
  final void Function(int known, int total)? onFinished;

  @override
  State<SukoonEduFlashcards> createState() => _SukoonEduFlashcardsState();
}

class _SukoonEduFlashcardsState extends State<SukoonEduFlashcards>
    with SingleTickerProviderStateMixin {
  int _index = 0;
  bool _flipped = false;
  int _known = 0;
  bool _finished = false;
  late final AnimationController _flip;

  @override
  void initState() {
    super.initState();
    _flip = AnimationController(vsync: this, duration: SukoonMotion.settle);
  }

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  SukoonEduFlashcardData get _card => widget.cards[_index];

  void _toggleFlip() {
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    setState(() => _flipped = !_flipped);
    if (reduce) {
      _flip.value = _flipped ? 1 : 0;
    } else if (_flipped) {
      _flip.forward();
    } else {
      _flip.reverse();
    }
  }

  void _grade(bool knewIt) {
    widget.onGraded?.call(_card, knewIt);
    if (knewIt) {
      _known++;
    }
    if (_index >= widget.cards.length - 1) {
      setState(() => _finished = true);
      widget.onFinished?.call(_known, widget.cards.length);
      return;
    }
    setState(() {
      _index++;
      _flipped = false;
    });
    _flip.value = 0;
  }

  void _restart() {
    setState(() {
      _index = 0;
      _known = 0;
      _flipped = false;
      _finished = false;
    });
    _flip.value = 0;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    if (widget.cards.isEmpty) {
      return const SukoonModuleCard(
        child: SukoonModuleEmpty(
          message: 'لا بطاقات للمراجعة بعد',
          icon: Icons.style_outlined,
        ),
      );
    }
    if (_finished) {
      final double fraction = _known / widget.cards.length;
      return SukoonModuleCard(
        seedDot: true,
        semanticLabel:
            'انتهت المراجعة: عرفت ${sukoonArInt(_known)} من '
            '${sukoonArInt(widget.cards.length)} بطاقة',
        child: Column(
          children: <Widget>[
            SukoonModuleHeader(
              icon: Icons.style_outlined,
              title: widget.title,
              subtitle: 'اكتملت جولة المراجعة',
            ),
            const SizedBox(height: SukoonSpacing.md),
            SukoonModuleRing(
              value: fraction,
              size: 128,
              strokeWidth: 12,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    '${sukoonArInt(_known)}/${sukoonArInt(widget.cards.length)}',
                    style: context.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'بطاقة أتقنتها',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: SukoonSpacing.md),
            SukoonModuleAction(
              label: 'جولة مراجعة جديدة',
              icon: Icons.replay_rounded,
              onTap: _restart,
            ),
          ],
        ),
      );
    }
    return SukoonModuleCard(
      semanticLabel:
          '${widget.title}: البطاقة ${sukoonArInt(_index + 1)} من '
          '${sukoonArInt(widget.cards.length)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonModuleHeader(
            icon: Icons.style_outlined,
            title: widget.title,
            subtitle:
                'البطاقة ${sukoonArInt(_index + 1)} من '
                '${sukoonArInt(widget.cards.length)} · '
                'أتقنت ${sukoonArInt(_known)}',
          ),
          const SizedBox(height: SukoonSpacing.sm),
          SukoonModuleBar(
            value: _index / widget.cards.length,
            semanticLabel: 'تقدّم المراجعة',
          ),
          const SizedBox(height: SukoonSpacing.md),
          Semantics(
            button: true,
            label: _flipped
                ? 'الإجابة: ${_card.back}. اضغط للعودة للسؤال'
                : 'السؤال: ${_card.front}. اضغط لقلب البطاقة',
            child: SukoonPressable(
              onTap: _toggleFlip,
              child: AnimatedBuilder(
                animation: _flip,
                builder: (BuildContext context, Widget? _) {
                  final double t = Curves.easeInOut.transform(_flip.value);
                  final bool showBack = t > 0.5;
                  final double angle = t * math.pi;
                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.0012)
                      ..rotateY(angle),
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..rotateY(showBack ? math.pi : 0),
                      child: _CardFace(
                        card: _card,
                        back: showBack,
                        scheme: scheme,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          if (!_flipped)
            SukoonModuleAction(
              label: 'أظهر الإجابة',
              icon: Icons.flip_rounded,
              onTap: _toggleFlip,
            )
          else
            Row(
              children: <Widget>[
                Expanded(
                  child: SukoonModuleAction(
                    label: 'ما زلت أتعلمها',
                    icon: Icons.refresh_rounded,
                    filled: false,
                    onTap: () => _grade(false),
                  ),
                ),
                const SizedBox(width: SukoonSpacing.sm),
                Expanded(
                  child: SukoonModuleAction(
                    label: 'أعرفها جيدًا',
                    icon: Icons.check_rounded,
                    onTap: () => _grade(true),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _CardFace extends StatelessWidget {
  const _CardFace({
    required this.card,
    required this.back,
    required this.scheme,
  });

  final SukoonEduFlashcardData card;
  final bool back;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 196,
      width: double.infinity,
      padding: const EdgeInsetsDirectional.all(SukoonSpacing.lg),
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: back
              ? <Color>[scheme.primary, scheme.primaryContainer]
              : <Color>[
                  scheme.surfaceContainerLow,
                  scheme.tertiaryContainer.withValues(alpha: 0.55),
                ],
        ),
        shape: SukoonPetalBorder(
          radius: SukoonRadius.xl,
          seedRadius: SukoonRadius.sm,
          side: BorderSide(
            color: back ? scheme.primary : scheme.outlineVariant,
          ),
        ),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: SukoonSpacing.xs,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: (back ? scheme.onPrimary : scheme.primary).withValues(
                    alpha: 0.16,
                  ),
                  borderRadius: BorderRadius.circular(SukoonRadius.pill),
                ),
                child: Text(
                  back ? 'الإجابة' : (card.tag ?? 'السؤال'),
                  style: context.textTheme.labelMedium?.copyWith(
                    color: back ? scheme.onPrimary : scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Spacer(),
              Icon(
                Icons.flip_rounded,
                size: 18,
                color: (back ? scheme.onPrimary : scheme.primary).withValues(
                  alpha: 0.7,
                ),
              ),
            ],
          ),
          Expanded(
            child: Center(
              child: Text(
                back ? card.back : card.front,
                textAlign: TextAlign.center,
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.5,
                  color: back ? scheme.onPrimary : scheme.onSurface,
                ),
              ),
            ),
          ),
          if (!back && card.hint != null)
            Text(
              'تلميح: ${card.hint}',
              textAlign: TextAlign.center,
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            )
          else
            SukoonSeedDot(
              size: 7,
              color: back ? scheme.tertiaryContainer : scheme.tertiary,
            ),
        ],
      ),
    );
  }
}
