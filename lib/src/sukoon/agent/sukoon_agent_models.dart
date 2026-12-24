// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Agent Kit Pro (v9): data models and shared primitives for
// building AI-agent chat apps that look calm, luxurious and foolproof
// out of the box — petal corners, the golden seed dot, sage-teal/gold,
// Seed Bloom motion, Arabic RTL first-class. Inspired by the calm
// confidence of global-company agent tools; designed originally for
// Sukoon, with no third-party names, logos or layouts.

import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../icons.dart';
import '../../theme.dart';
import '../sukoon_tokens.dart';

/// Who authored an agent-thread message.
enum SukoonAgentRole {
  /// The human asking.
  user,

  /// The agent answering (text, reasoning, tool calls…).
  assistant,

  /// A quiet system note (context compacted, model switched…).
  system,
}

/// Lifecycle of one tool call.
enum SukoonToolStatus {
  /// Still executing — spinner + shimmer title.
  running,

  /// Finished successfully — sage check.
  done,

  /// Failed — deep-red error mark.
  error,
}

/// What kind of work a tool call represents. Drives the row icon and the
/// default bilingual verb label.
enum SukoonToolKind {
  read(Icons.visibility_rounded, 'قرأ', 'Read'),
  edit(Icons.edit_rounded, 'عدّل', 'Edited'),
  write(Icons.description_rounded, 'كتب', 'Wrote'),
  run(Icons.terminal_rounded, 'نفّذ', 'Ran'),
  search(Icons.search_rounded, 'بحث', 'Searched'),
  web(Icons.language_rounded, 'تصفّح', 'Browsed'),
  plan(Icons.account_tree_rounded, 'خطّط', 'Planned'),
  generic(Icons.build_rounded, 'استخدم أداة', 'Used tool');

  const SukoonToolKind(this.icon, this.arabicLabel, this.englishLabel);

  /// Row icon for this kind.
  final IconData icon;

  /// Default Arabic verb, e.g. «عدّل».
  final String arabicLabel;

  /// Default English verb, e.g. "Edited".
  final String englishLabel;
}

/// Lifecycle of one step in an agent plan / summary timeline.
enum SukoonStepStatus {
  /// Not reached yet — hollow dot.
  pending,

  /// Happening now — pulsing seed dot.
  active,

  /// Finished — filled sage dot with check.
  done,

  /// Failed — deep-red dot.
  error,
}

/// What an artifact card represents.
enum SukoonArtifactKind {
  document(Icons.description_rounded, 'مستند', 'Document'),
  code(Icons.code_rounded, 'كود', 'Code'),
  image(Icons.image_rounded, 'صورة', 'Image'),
  chart(Icons.bar_chart_rounded, 'رسم بياني', 'Chart'),
  app(Icons.widgets_rounded, 'تطبيق', 'App'),
  data(Icons.table_chart_rounded, 'بيانات', 'Data');

  const SukoonArtifactKind(this.icon, this.arabicLabel, this.englishLabel);

  /// Tile icon for this kind.
  final IconData icon;

  /// Arabic type label.
  final String arabicLabel;

  /// English type label.
  final String englishLabel;
}

/// What to do with a message sent while the agent is still working.
enum SukoonQueueAction {
  /// Stop the current run, then send.
  stop,

  /// Wait in line; send automatically when the run finishes.
  queue,

  /// Inject now as guidance without stopping the run.
  steer,
}

/// State shown by [SukoonReviewBadge]-style review pills.
enum SukoonReviewState {
  /// Waiting for a human to look.
  pending,

  /// Approved / merged.
  approved,

  /// Reviewer asked for changes.
  changesRequested,
}

/// Whether a diff line / pill is an addition, a removal or context.
enum SukoonDiffKind {
  /// Added line — green.
  added,

  /// Removed line — red.
  removed,

  /// Unchanged context line.
  context,
}

/// One file touched by the agent, with its diff size.
@immutable
class SukoonFileChange {
  const SukoonFileChange({
    required this.path,
    this.added = 0,
    this.removed = 0,
    this.language,
  });

  /// Repo-relative path, rendered in mono, LTR, truncated.
  final String path;

  /// Lines added.
  final int added;

  /// Lines removed.
  final int removed;

  /// Language tag for the chip, e.g. `Dart`. Derived from [path] when null.
  final String? language;

  /// File name only (last path segment).
  String get fileName => path.split('/').last;

  /// Display language: explicit [language] or derived from the extension.
  String get displayLanguage => language ?? sukoonLanguageForPath(path);

  SukoonFileChange copyWith({
    String? path,
    int? added,
    int? removed,
    String? language,
  }) {
    return SukoonFileChange(
      path: path ?? this.path,
      added: added ?? this.added,
      removed: removed ?? this.removed,
      language: language ?? this.language,
    );
  }
}

/// One tool invocation inside an assistant turn: read a file, edit code,
/// run a command… Rendered by the tool-call row widget.
@immutable
class SukoonToolCall {
  const SukoonToolCall({
    this.id,
    this.kind = SukoonToolKind.generic,
    required this.title,
    this.path,
    this.detail,
    this.output,
    this.added = 0,
    this.removed = 0,
    this.status = SukoonToolStatus.done,
    this.duration,
  });

  /// Stable id from your backend, if any.
  final String? id;

  /// Kind of work — drives icon and default verb.
  final SukoonToolKind kind;

  /// Human title, e.g. «عدّل شاشة الدفع» / "Edited checkout screen".
  final String title;

  /// Mono path / command target, truncated in the row.
  final String? path;

  /// Short secondary line shown when the row is expanded.
  final String? detail;

  /// Raw tool output shown in a mono inset when expanded.
  final String? output;

  /// Diff lines added (edit/write calls). `0` hides the pill.
  final int added;

  /// Diff lines removed. `0` hides the pill.
  final int removed;

  /// Running / done / error.
  final SukoonToolStatus status;

  /// How long the call took, shown quietly when done.
  final Duration? duration;

  SukoonToolCall copyWith({
    String? id,
    SukoonToolKind? kind,
    String? title,
    String? path,
    String? detail,
    String? output,
    int? added,
    int? removed,
    SukoonToolStatus? status,
    Duration? duration,
  }) {
    return SukoonToolCall(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      path: path ?? this.path,
      detail: detail ?? this.detail,
      output: output ?? this.output,
      added: added ?? this.added,
      removed: removed ?? this.removed,
      status: status ?? this.status,
      duration: duration ?? this.duration,
    );
  }
}

/// One step of the agent's plan, shown in the summary timeline.
@immutable
class SukoonAgentStep {
  const SukoonAgentStep({
    required this.title,
    this.subtitle,
    this.status = SukoonStepStatus.pending,
  });

  /// Step title, e.g. «قراءة المشروع».
  final String title;

  /// Optional quiet detail line.
  final String? subtitle;

  /// Pending / active (pulsing) / done / error.
  final SukoonStepStatus status;

  SukoonAgentStep copyWith({
    String? title,
    String? subtitle,
    SukoonStepStatus? status,
  }) {
    return SukoonAgentStep(
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      status: status ?? this.status,
    );
  }
}

/// A generated artifact (document, code file, chart…) the agent produced.
@immutable
class SukoonArtifact {
  const SukoonArtifact({
    required this.title,
    this.kind = SukoonArtifactKind.document,
    this.subtitle,
  });

  /// Artifact title.
  final String title;

  /// Type — drives the icon tile and type chip.
  final SukoonArtifactKind kind;

  /// Optional quiet detail, e.g. «٣ صفحات · جاهز للتنزيل».
  final String? subtitle;
}

/// One line of a diff.
@immutable
class SukoonDiffLine {
  const SukoonDiffLine(this.text, {this.kind = SukoonDiffKind.context});

  /// Line content without the leading `+`/`-`.
  final String text;

  /// Added / removed / context.
  final SukoonDiffKind kind;
}

/// One message in the agent thread. Assistant messages can carry
/// reasoning, tool calls, file changes, a code block, an artifact and
/// an error — the thread widget composes them in calm order.
@immutable
class SukoonAgentMessage {
  const SukoonAgentMessage({
    this.id,
    required this.role,
    this.text = '',
    this.reasoning,
    this.reasoningDuration,
    this.isThinking = false,
    this.isStreaming = false,
    this.toolCalls = const <SukoonToolCall>[],
    this.fileChanges = const <SukoonFileChange>[],
    this.code,
    this.codeLanguage,
    this.codeFileName,
    this.artifact,
    this.errorMessage,
    this.contextChips = const <String>[],
    this.createdAt,
  });

  /// Convenience constructor for a user turn.
  const SukoonAgentMessage.user(
    String text, {
    String? id,
    List<String> contextChips = const <String>[],
    DateTime? createdAt,
  }) : this(
         id: id,
         role: SukoonAgentRole.user,
         text: text,
         contextChips: contextChips,
         createdAt: createdAt,
       );

  /// Convenience constructor for an assistant turn.
  const SukoonAgentMessage.assistant(
    String text, {
    String? id,
    String? reasoning,
    Duration? reasoningDuration,
    bool isThinking = false,
    bool isStreaming = false,
    List<SukoonToolCall> toolCalls = const <SukoonToolCall>[],
    List<SukoonFileChange> fileChanges = const <SukoonFileChange>[],
    String? code,
    String? codeLanguage,
    String? codeFileName,
    SukoonArtifact? artifact,
    String? errorMessage,
    DateTime? createdAt,
  }) : this(
         id: id,
         role: SukoonAgentRole.assistant,
         text: text,
         reasoning: reasoning,
         reasoningDuration: reasoningDuration,
         isThinking: isThinking,
         isStreaming: isStreaming,
         toolCalls: toolCalls,
         fileChanges: fileChanges,
         code: code,
         codeLanguage: codeLanguage,
         codeFileName: codeFileName,
         artifact: artifact,
         errorMessage: errorMessage,
         createdAt: createdAt,
       );

  /// Stable id from your backend, if any.
  final String? id;

  /// User / assistant / system.
  final SukoonAgentRole role;

  /// Message body. Arabic, English or mixed — bidi is handled for you.
  final String text;

  /// Collapsible reasoning trace, if the model exposes one.
  final String? reasoning;

  /// How long reasoning took; shown as «فكّر لمدة ١٢ ثانية».
  final Duration? reasoningDuration;

  /// Reasoning is still streaming — shimmer «يفكّر…» header.
  final bool isThinking;

  /// Body text is still streaming — blinking seed caret at the end.
  final bool isStreaming;

  /// Tool calls made during this turn, in order.
  final List<SukoonToolCall> toolCalls;

  /// Files changed during this turn.
  final List<SukoonFileChange> fileChanges;

  /// Optional code block rendered under the text.
  final String? code;

  /// Language for [code] highlighting: dart, python, typescript, javascript…
  final String? codeLanguage;

  /// Optional file name shown in the code header.
  final String? codeFileName;

  /// Optional generated artifact card.
  final SukoonArtifact? artifact;

  /// When set, a deep-red error card with a retry button is shown.
  final String? errorMessage;

  /// `@file` context chips attached to a user message.
  final List<String> contextChips;

  /// When the message was created.
  final DateTime? createdAt;

  SukoonAgentMessage copyWith({
    String? id,
    SukoonAgentRole? role,
    String? text,
    String? reasoning,
    Duration? reasoningDuration,
    bool? isThinking,
    bool? isStreaming,
    List<SukoonToolCall>? toolCalls,
    List<SukoonFileChange>? fileChanges,
    String? code,
    String? codeLanguage,
    String? codeFileName,
    SukoonArtifact? artifact,
    String? errorMessage,
    List<String>? contextChips,
    DateTime? createdAt,
  }) {
    return SukoonAgentMessage(
      id: id ?? this.id,
      role: role ?? this.role,
      text: text ?? this.text,
      reasoning: reasoning ?? this.reasoning,
      reasoningDuration: reasoningDuration ?? this.reasoningDuration,
      isThinking: isThinking ?? this.isThinking,
      isStreaming: isStreaming ?? this.isStreaming,
      toolCalls: toolCalls ?? this.toolCalls,
      fileChanges: fileChanges ?? this.fileChanges,
      code: code ?? this.code,
      codeLanguage: codeLanguage ?? this.codeLanguage,
      codeFileName: codeFileName ?? this.codeFileName,
      artifact: artifact ?? this.artifact,
      errorMessage: errorMessage ?? this.errorMessage,
      contextChips: contextChips ?? this.contextChips,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// One selectable model in the composer pill / model picker.
@immutable
class SukoonAgentModel {
  const SukoonAgentModel({
    required this.name,
    this.effort = '',
    this.description = '',
  });

  /// Display name, e.g. `Sukoon Pro` or «سكون برو».
  final String name;

  /// Effort / depth label, e.g. «عميق» or "High".
  final String effort;

  /// One quiet line in the picker.
  final String description;
}

/// One past conversation in the history drawer, grouped by [group]
/// («اليوم», «أمس», …).
@immutable
class SukoonAgentSession {
  const SukoonAgentSession({
    required this.title,
    this.group = 'اليوم',
    this.subtitle,
  });

  /// Conversation title.
  final String title;

  /// Group header this session sits under.
  final String group;

  /// Optional quiet detail (time, model…).
  final String? subtitle;
}

/// Semantic colors for the agent kit: diff green/red, deep error red and
/// the charcoal luxury surfaces. Everything else comes from the theme.
abstract final class SukoonAgentColors {
  /// Added-line green (light surfaces).
  static const Color addedLight = Color(0xFF1E7A46);

  /// Added-line green (dark surfaces).
  static const Color addedDark = Color(0xFF4ADE80);

  /// Removed-line red (light surfaces).
  static const Color removedLight = Color(0xFFC0392B);

  /// Removed-line red (dark surfaces).
  static const Color removedDark = Color(0xFFF87171);

  /// Deep red error-card surface (dark).
  static const Color errorSurfaceDark = Color(0xFF3A1512);

  /// Deep red error-card border (dark).
  static const Color errorBorderDark = Color(0xFF7A2E24);

  /// Charcoal luxury background for the agent app (dark default).
  static const Color charcoalBackground = Color(0xFF121417);

  /// Charcoal card / composer surface.
  static const Color charcoalSurface = Color(0xFF1B1E23);

  /// Charcoal raised surface (bubbles, sheets).
  static const Color charcoalRaised = Color(0xFF23272E);

  /// Code / terminal inset on charcoal.
  static const Color charcoalCode = Color(0xFF0D0F12);

  /// The right added-green for the current brightness.
  static Color added(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? addedDark : addedLight;

  /// The right removed-red for the current brightness.
  static Color removed(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? removedDark
      : removedLight;
}

/// Derives a display language from a file path extension.
String sukoonLanguageForPath(String path) {
  final String ext = path.contains('.')
      ? path.split('.').last.toLowerCase()
      : '';
  return switch (ext) {
    'dart' => 'Dart',
    'py' => 'Python',
    'ts' || 'tsx' => 'TypeScript',
    'js' || 'jsx' || 'mjs' => 'JavaScript',
    'kt' || 'kts' => 'Kotlin',
    'swift' => 'Swift',
    'java' => 'Java',
    'go' => 'Go',
    'rs' => 'Rust',
    'json' => 'JSON',
    'yaml' || 'yml' => 'YAML',
    'md' => 'Markdown',
    'html' => 'HTML',
    'css' => 'CSS',
    'sh' => 'Shell',
    _ => ext.isEmpty ? 'Text' : ext.toUpperCase(),
  };
}

/// True when the ambient locale is Arabic — agent labels follow it.
bool sukoonAgentIsArabic(BuildContext context) =>
    Localizations.maybeLocaleOf(context)?.languageCode == 'ar';

/// Picks the Arabic or English label for the ambient locale.
String sukoonAgentLabel(BuildContext context, String arabic, String english) =>
    sukoonAgentIsArabic(context) ? arabic : english;

/// Mono text style for paths, commands and code. Falls back gracefully
/// on every platform; Arabic inside mono still uses IBM Plex Sans Arabic.
TextStyle sukoonAgentMono(
  BuildContext context, {
  double fontSize = 12.5,
  FontWeight fontWeight = FontWeight.w400,
  Color? color,
  double height = 1.45,
}) {
  return TextStyle(
    fontFamily: SukoonType.latinFamily,
    fontFamilyFallback: const <String>[
      SukoonType.latinFamily,
      'Menlo',
      'Consolas',
      'Roboto Mono',
      SukoonType.arabicFamily,
    ],
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: height,
    color: color ?? Theme.of(context).colorScheme.onSurface,
  );
}

/// Hairline border color used across agent cards.
Color sukoonAgentHairline(BuildContext context) {
  final ColorScheme scheme = Theme.of(context).colorScheme;
  return scheme.outlineVariant.withValues(
    alpha: Theme.of(context).brightness == Brightness.dark ? 0.55 : 0.8,
  );
}

/// The `+128` / `-24` diff pill: mono, tinted, unmistakable at a glance.
class SukoonDiffPill extends StatelessWidget {
  const SukoonDiffPill({
    super.key,
    required this.value,
    required this.kind,
    this.fontSize = 11,
  });

  /// Line count (always shown positive; the sign comes from [kind]).
  final int value;

  /// [SukoonDiffKind.added] renders `+value` green,
  /// [SukoonDiffKind.removed] renders `-value` red.
  final SukoonDiffKind kind;

  /// Mono font size.
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final bool added = kind != SukoonDiffKind.removed;
    final Color color = added
        ? SukoonAgentColors.added(context)
        : SukoonAgentColors.removed(context);
    final String text = '${added ? '+' : '-'}${value.abs()}';
    return Semantics(
      label: sukoonAgentLabel(
        context,
        added ? 'أُضيف ${value.abs()} سطر' : 'حُذف ${value.abs()} سطر',
        added ? '${value.abs()} lines added' : '${value.abs()} lines removed',
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(SukoonRadius.pill),
          border: Border.all(color: color.withValues(alpha: 0.28), width: 0.7),
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            text,
            style: sukoonAgentMono(
              context,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: color,
              height: 1.1,
            ),
          ),
        ),
      ),
    );
  }
}

/// A `+added -removed` pair; hides zero sides, renders nothing when both
/// are zero. Used by tool rows and the files-changed bar.
class SukoonDiffPills extends StatelessWidget {
  const SukoonDiffPills({
    super.key,
    required this.added,
    required this.removed,
    this.fontSize = 11,
  });

  /// Lines added.
  final int added;

  /// Lines removed.
  final int removed;

  /// Mono font size.
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    if (added == 0 && removed == 0) {
      return const SizedBox.shrink();
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (added != 0)
          SukoonDiffPill(
            value: added,
            kind: SukoonDiffKind.added,
            fontSize: fontSize,
          ),
        if (added != 0 && removed != 0) const SizedBox(width: 5),
        if (removed != 0)
          SukoonDiffPill(
            value: removed,
            kind: SukoonDiffKind.removed,
            fontSize: fontSize,
          ),
      ],
    );
  }
}

/// Shimmering text for «يفكّر…» / "Thinking…" while the agent works.
/// Honors reduced-motion by rendering static muted text.
class SukoonAgentShimmerText extends StatefulWidget {
  const SukoonAgentShimmerText({super.key, required this.text, this.style});

  /// Text to shimmer.
  final String text;

  /// Base style; color is replaced by the shimmer gradient.
  final TextStyle? style;

  @override
  State<SukoonAgentShimmerText> createState() => _SukoonAgentShimmerTextState();
}

class _SukoonAgentShimmerTextState extends State<SukoonAgentShimmerText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextStyle base =
        widget.style ??
        TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: scheme.onSurfaceVariant,
        );
    if (MediaQuery.disableAnimationsOf(context)) {
      return Text(widget.text, style: base);
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double t = _controller.value;
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (Rect bounds) {
            return LinearGradient(
              begin: Alignment(-1.6 + 3.2 * t, 0),
              end: Alignment(-0.4 + 3.2 * t, 0),
              colors: <Color>[
                scheme.onSurfaceVariant.withValues(alpha: 0.45),
                scheme.onSurface,
                scheme.onSurfaceVariant.withValues(alpha: 0.45),
              ],
              stops: const <double>[0.35, 0.5, 0.65],
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: Text(widget.text, style: base.copyWith(color: scheme.onSurface)),
    );
  }
}

/// Pulsing golden seed dot — the agent's heartbeat while it works.
/// Honors reduced-motion.
class SukoonAgentPulseDot extends StatefulWidget {
  const SukoonAgentPulseDot({super.key, this.size = 9, this.color});

  /// Dot diameter at rest.
  final double size;

  /// Dot color; defaults to the golden seed.
  final Color? color;

  @override
  State<SukoonAgentPulseDot> createState() => _SukoonAgentPulseDotState();
}

class _SukoonAgentPulseDotState extends State<SukoonAgentPulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color color =
        widget.color ?? (dark ? SukoonColors.darkSeed : SukoonColors.lightSeed);
    final double box = widget.size * 2.4;
    return SizedBox(
      width: box,
      height: box,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) {
          final double t = Curves.easeInOut.transform(_controller.value);
          return Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Container(
                width: widget.size + (box - widget.size) * t,
                height: widget.size + (box - widget.size) * t,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.22 * (1 - t)),
                ),
              ),
              Container(
                width: widget.size * (0.9 + 0.18 * t),
                height: widget.size * (0.9 + 0.18 * t),
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              ),
            ],
          );
        },
      ),
    );
  }
}
