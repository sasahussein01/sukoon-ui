// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Agent Kit Pro (v9) thread widgets: user bubble, reasoning
// block, tool-call rows, executed/file cards, syntax-highlighted code,
// diff view, artifact card, summary timeline, files-changed bar, queue
// menu, fork divider, create-PR button, error card, review badge,
// still-working indicator and scroll-to-bottom FAB. Calm surfaces,
// hairline borders, mono paths, petal corners — luxury by restraint.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../bottom_sheet.dart';
import '../../color_scheme.dart';
import '../../colors.dart';
import '../../filled_button.dart';
import '../../icons.dart';
import '../../ink_well.dart';
import '../../material.dart';
import '../../outlined_button.dart';
import '../../progress_indicator.dart';
import '../../selectable_text.dart';
import '../../text_button.dart';
import '../../theme.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';
import 'sukoon_agent_models.dart';

/// Formats a duration as «١٢ ثانية»-style short text (Western digits,
/// matching Sukoon's numeral style) or "12s".
String _durationLabel(BuildContext context, Duration duration) {
  final int seconds = duration.inSeconds;
  if (seconds < 60) {
    return sukoonAgentLabel(context, '$seconds ثانية', '${seconds}s');
  }
  final int minutes = seconds ~/ 60;
  final int rest = seconds % 60;
  return sukoonAgentLabel(
    context,
    rest == 0 ? '$minutes دقيقة' : '$minutes دقيقة و$rest ثانية',
    rest == 0 ? '${minutes}m' : '${minutes}m ${rest}s',
  );
}

/// A calm card surface shared by agent widgets: petal corners, hairline
/// border, whisper tonal fill. [onTap] adds ink + button semantics.
class _AgentCard extends StatelessWidget {
  const _AgentCard({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
    this.color,
    this.borderColor,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final BorderRadius radius = SukoonRadius.petalSmall.resolve(
      Directionality.of(context),
    );
    Widget content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? scheme.surfaceContainerLow,
        borderRadius: radius,
        border: Border.all(
          color: borderColor ?? sukoonAgentHairline(context),
          width: 0.8,
        ),
      ),
      child: child,
    );
    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: content),
      );
      content = Semantics(button: true, label: semanticLabel, child: content);
    }
    return content;
  }
}

/// The user's message: a petal bubble anchored to the reading-end side,
/// with optional `@file` context chips above the text.
class SukoonAgentUserBubble extends StatelessWidget {
  const SukoonAgentUserBubble({
    super.key,
    required this.text,
    this.contextChips = const <String>[],
    this.maxWidthFactor = 0.84,
  });

  /// Message text (Arabic, English or mixed).
  final String text;

  /// `@file` chips attached to this message.
  final List<String> contextChips;

  /// Bubble max width as a fraction of the thread width.
  final double maxWidthFactor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool dark = theme.brightness == Brightness.dark;
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * maxWidthFactor,
        ),
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: dark
                ? SukoonAgentColors.charcoalRaised
                : scheme.primaryContainer.withValues(alpha: 0.55),
            borderRadius: const BorderRadiusDirectional.only(
              topStart: Radius.circular(SukoonRadius.lg),
              topEnd: Radius.circular(SukoonRadius.lg),
              bottomStart: Radius.circular(SukoonRadius.lg),
              bottomEnd: Radius.circular(SukoonRadius.xs),
            ),
            border: Border.all(color: sukoonAgentHairline(context), width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (contextChips.isNotEmpty) ...<Widget>[
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: <Widget>[
                    for (final String chip in contextChips)
                      SukoonAgentContextChip(label: chip),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              SelectableText(
                text,
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// An `@file` context chip: mono label, optional remove button.
class SukoonAgentContextChip extends StatelessWidget {
  const SukoonAgentContextChip({super.key, required this.label, this.onRemove});

  /// Chip label, usually a file path like `lib/main.dart`.
  final String label;

  /// When set, shows a small × that calls this.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        9,
        4,
        onRemove == null ? 9 : 4,
        4,
      ),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(SukoonRadius.pill),
        border: Border.all(
          color: scheme.primary.withValues(alpha: 0.30),
          width: 0.7,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.alternate_email_rounded, size: 12, color: scheme.primary),
          const SizedBox(width: 4),
          Flexible(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: sukoonAgentMono(
                  context,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: scheme.primary,
                  height: 1.1,
                ),
              ),
            ),
          ),
          if (onRemove != null)
            Semantics(
              button: true,
              label: sukoonAgentLabel(context, 'إزالة $label', 'Remove $label'),
              child: InkWell(
                onTap: onRemove,
                borderRadius: BorderRadius.circular(SukoonRadius.pill),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Icon(
                    Icons.close_rounded,
                    size: 13,
                    color: scheme.primary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Collapsible reasoning trace. While [thinking], the header shimmers
/// «يفكّر…»; when done it reads «فكّر لمدة ١٢ ثانية» / "Thought for 12s"
/// and auto-collapses. Tap to expand the trace.
class SukoonReasoningBlock extends StatefulWidget {
  const SukoonReasoningBlock({
    super.key,
    this.reasoning,
    this.duration,
    this.thinking = false,
    this.initiallyExpanded,
  });

  /// The reasoning trace text.
  final String? reasoning;

  /// How long reasoning took.
  final Duration? duration;

  /// Reasoning is still streaming.
  final bool thinking;

  /// Override the initial expansion (default: expanded while thinking,
  /// collapsed when done).
  final bool? initiallyExpanded;

  @override
  State<SukoonReasoningBlock> createState() => _SukoonReasoningBlockState();
}

class _SukoonReasoningBlockState extends State<SukoonReasoningBlock> {
  late bool _expanded = widget.initiallyExpanded ?? widget.thinking;

  @override
  void didUpdateWidget(SukoonReasoningBlock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.thinking && !widget.thinking) {
      _expanded = widget.initiallyExpanded ?? false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool hasBody =
        widget.reasoning != null && widget.reasoning!.isNotEmpty;
    final String doneLabel = widget.duration != null
        ? sukoonAgentLabel(
            context,
            'فكّر لمدة ${_durationLabel(context, widget.duration!)}',
            'Thought for ${_durationLabel(context, widget.duration!)}',
          )
        : sukoonAgentLabel(context, 'فكّر', 'Thought');
    final TextStyle headerStyle = TextStyle(
      fontSize: 13.5,
      fontWeight: FontWeight.w600,
      color: scheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          button: hasBody,
          expanded: hasBody ? _expanded : null,
          label: widget.thinking
              ? sukoonAgentLabel(context, 'يفكّر', 'Thinking')
              : doneLabel,
          child: InkWell(
            onTap: hasBody
                ? () => setState(() => _expanded = !_expanded)
                : null,
            borderRadius: BorderRadius.circular(SukoonRadius.sm),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (widget.thinking)
                    const SukoonAgentPulseDot(size: 7)
                  else
                    Icon(
                      Icons.psychology_rounded,
                      size: 17,
                      color: scheme.onSurfaceVariant,
                    ),
                  const SizedBox(width: 7),
                  Flexible(
                    child: widget.thinking
                        ? SukoonAgentShimmerText(
                            text: sukoonAgentLabel(
                              context,
                              'يفكّر…',
                              'Thinking…',
                            ),
                            style: headerStyle,
                          )
                        : Text(
                            doneLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: headerStyle,
                          ),
                  ),
                  if (hasBody) ...<Widget>[
                    const SizedBox(width: 4),
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: SukoonMotion.quick,
                      curve: SukoonMotion.travelCurve,
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        AnimatedCrossFade(
          duration: SukoonMotion.bloom,
          sizeCurve: SukoonMotion.travelCurve,
          crossFadeState: _expanded && hasBody
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          firstChild: const SizedBox(width: double.infinity),
          secondChild: Container(
            width: double.infinity,
            margin: const EdgeInsetsDirectional.only(start: 8, top: 2),
            padding: const EdgeInsetsDirectional.only(start: 14, top: 2),
            decoration: BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(
                  color: scheme.primary.withValues(alpha: 0.35),
                  width: 1.6,
                ),
              ),
            ),
            child: SelectableText(
              widget.reasoning ?? '',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.6,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Status glyph for a tool call: spinner while running, sage check when
/// done, deep-red error mark on failure.
class _ToolStatusIcon extends StatelessWidget {
  const _ToolStatusIcon({required this.status});

  final SukoonToolStatus status;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return switch (status) {
      SukoonToolStatus.running => SizedBox(
        width: 17,
        height: 17,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          color: scheme.primary,
        ),
      ),
      SukoonToolStatus.done => Icon(
        Icons.check_circle_rounded,
        size: 18,
        color: scheme.primary,
      ),
      SukoonToolStatus.error => Icon(
        Icons.error_rounded,
        size: 18,
        color: SukoonAgentColors.removed(context),
      ),
    };
  }
}

/// One tool-call row: kind icon tile, title, mono path (truncated),
/// `+added` / `-removed` diff pills, status glyph and an expand chevron
/// revealing detail + raw output in a mono inset.
class SukoonToolCallRow extends StatefulWidget {
  const SukoonToolCallRow({
    super.key,
    required this.call,
    this.initiallyExpanded = false,
    this.onTap,
  });

  /// The tool call to render.
  final SukoonToolCall call;

  /// Start with detail/output visible.
  final bool initiallyExpanded;

  /// Optional tap override; by default tapping toggles expansion when
  /// there is detail/output to show.
  final VoidCallback? onTap;

  @override
  State<SukoonToolCallRow> createState() => _SukoonToolCallRowState();
}

class _SukoonToolCallRowState extends State<SukoonToolCallRow> {
  late bool _expanded = widget.initiallyExpanded;

  bool get _expandable =>
      (widget.call.detail?.isNotEmpty ?? false) ||
      (widget.call.output?.isNotEmpty ?? false);

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonToolCall call = widget.call;
    final bool running = call.status == SukoonToolStatus.running;
    final BorderRadius radius = BorderRadius.circular(SukoonRadius.md);
    return Semantics(
      button: _expandable || widget.onTap != null,
      expanded: _expandable ? _expanded : null,
      label: '${call.title}${call.path != null ? ' ${call.path}' : ''}',
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap:
              widget.onTap ??
              (_expandable
                  ? () => setState(() => _expanded = !_expanded)
                  : null),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: scheme.primary.withValues(alpha: 0.18),
                          width: 0.7,
                        ),
                      ),
                      child: Icon(
                        call.kind.icon,
                        size: 16,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (running)
                            SukoonAgentShimmerText(
                              text: call.title,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: scheme.onSurface,
                              ),
                            )
                          else
                            Text(
                              call.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: scheme.onSurface,
                              ),
                            ),
                          if (call.path != null)
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                call.path!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.left,
                                style: sukoonAgentMono(
                                  context,
                                  fontSize: 11.5,
                                  color: scheme.onSurfaceVariant,
                                  height: 1.3,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SukoonDiffPills(added: call.added, removed: call.removed),
                    if (call.added != 0 || call.removed != 0)
                      const SizedBox(width: 8),
                    _ToolStatusIcon(status: call.status),
                    if (_expandable) ...<Widget>[
                      const SizedBox(width: 2),
                      AnimatedRotation(
                        turns: _expanded ? 0.5 : 0,
                        duration: SukoonMotion.quick,
                        curve: SukoonMotion.travelCurve,
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 19,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
                AnimatedCrossFade(
                  duration: SukoonMotion.bloom,
                  sizeCurve: SukoonMotion.travelCurve,
                  crossFadeState: _expanded && _expandable
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: const SizedBox(width: double.infinity),
                  secondChild: Container(
                    width: double.infinity,
                    margin: const EdgeInsetsDirectional.only(start: 40, top: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.brightness == Brightness.dark
                          ? SukoonAgentColors.charcoalCode
                          : scheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(SukoonRadius.sm),
                      border: Border.all(
                        color: sukoonAgentHairline(context),
                        width: 0.8,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (call.detail?.isNotEmpty ?? false)
                          Text(
                            call.detail!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.5,
                            ),
                          ),
                        if ((call.detail?.isNotEmpty ?? false) &&
                            (call.output?.isNotEmpty ?? false))
                          const SizedBox(height: 8),
                        if (call.output?.isNotEmpty ?? false)
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: SelectableText(
                              call.output!,
                              style: sukoonAgentMono(
                                context,
                                fontSize: 11.5,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                      ],
                    ),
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

/// A finished (or running) terminal command card: `$ command` in mono
/// with a check / spinner, expandable output.
class SukoonExecutedCard extends StatefulWidget {
  const SukoonExecutedCard({
    super.key,
    required this.command,
    this.output,
    this.status = SukoonToolStatus.done,
    this.initiallyExpanded = false,
  });

  /// The command line, without the leading `$`.
  final String command;

  /// Captured output, shown when expanded.
  final String? output;

  /// Running / done / error.
  final SukoonToolStatus status;

  /// Start with output visible.
  final bool initiallyExpanded;

  @override
  State<SukoonExecutedCard> createState() => _SukoonExecutedCardState();
}

class _SukoonExecutedCardState extends State<SukoonExecutedCard> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool dark = theme.brightness == Brightness.dark;
    final bool expandable = widget.output?.isNotEmpty ?? false;
    return _AgentCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      color: dark ? SukoonAgentColors.charcoalCode : scheme.surfaceContainer,
      onTap: expandable ? () => setState(() => _expanded = !_expanded) : null,
      semanticLabel: sukoonAgentLabel(
        context,
        'نُفّذ الأمر ${widget.command}',
        'Executed ${widget.command}',
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.terminal_rounded,
                size: 17,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '\$ ${widget.command}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.left,
                    style: sukoonAgentMono(
                      context,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _ToolStatusIcon(status: widget.status),
              if (expandable) ...<Widget>[
                const SizedBox(width: 2),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0,
                  duration: SukoonMotion.quick,
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 19,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
          AnimatedCrossFade(
            duration: SukoonMotion.bloom,
            sizeCurve: SukoonMotion.travelCurve,
            crossFadeState: _expanded && expandable
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: SelectableText(
                  widget.output ?? '',
                  style: sukoonAgentMono(
                    context,
                    fontSize: 11.5,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A file the agent wrote: language chip, mono filename, `+lines` pill
/// and a sage check. Tap to open (your callback).
class SukoonFileWrittenCard extends StatelessWidget {
  const SukoonFileWrittenCard({super.key, required this.file, this.onTap});

  /// The written file.
  final SukoonFileChange file;

  /// Open-file callback.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return _AgentCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      onTap: onTap,
      semanticLabel: sukoonAgentLabel(
        context,
        'كُتب ملف ${file.path}',
        'Wrote file ${file.path}',
      ),
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: scheme.secondaryContainer.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              file.displayLanguage.toUpperCase(),
              style: sukoonAgentMono(
                context,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: scheme.onSecondaryContainer,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    file.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.left,
                    style: sukoonAgentMono(
                      context,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                    ),
                  ),
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    file.path,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.left,
                    style: sukoonAgentMono(
                      context,
                      fontSize: 11,
                      color: scheme.onSurfaceVariant,
                      height: 1.25,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SukoonDiffPills(added: file.added, removed: file.removed),
          const SizedBox(width: 8),
          Icon(Icons.check_circle_rounded, size: 18, color: scheme.primary),
        ],
      ),
    );
  }
}

/// Syntax-highlighted code block: header with language / filename and a
/// copy button, optional line numbers, horizontal scroll for long lines.
/// The built-in tokenizer highlights keywords, strings, comments and
/// numbers for Dart, Python, TypeScript and JavaScript (and degrades
/// gracefully for anything else).
class SukoonCodeBlockPro extends StatefulWidget {
  const SukoonCodeBlockPro({
    super.key,
    required this.code,
    this.language,
    this.fileName,
    this.showLineNumbers = false,
    this.showCopyButton = true,
    this.maxHeight,
  });

  /// Source code.
  final String code;

  /// `dart`, `python`, `typescript`, `javascript`… (case-insensitive).
  final String? language;

  /// Optional file name shown in the header (mono).
  final String? fileName;

  /// Show a quiet line-number gutter.
  final bool showLineNumbers;

  /// Show the copy button in the header.
  final bool showCopyButton;

  /// Cap the body height (scrolls vertically beyond it).
  final double? maxHeight;

  @override
  State<SukoonCodeBlockPro> createState() => _SukoonCodeBlockProState();
}

class _SukoonCodeBlockProState extends State<SukoonCodeBlockPro> {
  bool _copied = false;
  Timer? _copiedTimer;

  @override
  void dispose() {
    _copiedTimer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) {
      return;
    }
    setState(() => _copied = true);
    _copiedTimer?.cancel();
    _copiedTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool dark = theme.brightness == Brightness.dark;
    final String headerLabel =
        widget.fileName ??
        (widget.language == null
            ? sukoonAgentLabel(context, 'كود', 'Code')
            : widget.language!.toUpperCase());
    final List<String> lines = widget.code.split('\n');
    Widget body = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (widget.showLineNumbers) ...<Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  for (int i = 0; i < lines.length; i++)
                    Text(
                      '${i + 1}',
                      style: sukoonAgentMono(
                        context,
                        fontSize: 12,
                        color: scheme.onSurfaceVariant.withValues(alpha: 0.55),
                        height: 1.55,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
            ],
            SelectableText.rich(
              TextSpan(
                children: _highlightCode(context, widget.code, widget.language),
              ),
              style: sukoonAgentMono(context, fontSize: 12.5, height: 1.55),
            ),
          ],
        ),
      ),
    );
    if (widget.maxHeight != null) {
      body = ConstrainedBox(
        constraints: BoxConstraints(maxHeight: widget.maxHeight!),
        child: SingleChildScrollView(child: body),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: dark
            ? SukoonAgentColors.charcoalCode
            : scheme.surfaceContainerLow,
        borderRadius: SukoonRadius.petalSmall,
        border: Border.all(color: sukoonAgentHairline(context), width: 0.8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 7, 6, 7),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: sukoonAgentHairline(context),
                  width: 0.8,
                ),
              ),
            ),
            child: Row(
              children: <Widget>[
                const SukoonSeedDot(size: 6),
                const SizedBox(width: 8),
                Expanded(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      headerLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.left,
                      style: sukoonAgentMono(
                        context,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurfaceVariant,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
                if (widget.showCopyButton)
                  Semantics(
                    button: true,
                    label: _copied
                        ? sukoonAgentLabel(context, 'تم النسخ', 'Copied')
                        : sukoonAgentLabel(context, 'نسخ الكود', 'Copy code'),
                    child: InkWell(
                      onTap: _copy,
                      borderRadius: BorderRadius.circular(SukoonRadius.sm),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              _copied
                                  ? Icons.check_rounded
                                  : Icons.content_copy_rounded,
                              size: 14,
                              color: _copied
                                  ? scheme.primary
                                  : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              _copied
                                  ? sukoonAgentLabel(
                                      context,
                                      'تم النسخ',
                                      'Copied',
                                    )
                                  : sukoonAgentLabel(context, 'نسخ', 'Copy'),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _copied
                                    ? scheme.primary
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          body,
        ],
      ),
    );
  }
}

const Map<String, Set<String>> _codeKeywords = <String, Set<String>>{
  'dart': <String>{
    'abstract',
    'as',
    'assert',
    'async',
    'await',
    'break',
    'case',
    'catch',
    'class',
    'const',
    'continue',
    'covariant',
    'default',
    'deferred',
    'do',
    'dynamic',
    'else',
    'enum',
    'export',
    'extends',
    'extension',
    'external',
    'factory',
    'false',
    'final',
    'finally',
    'for',
    'get',
    'hide',
    'if',
    'implements',
    'import',
    'in',
    'interface',
    'is',
    'late',
    'library',
    'mixin',
    'new',
    'null',
    'of',
    'on',
    'operator',
    'part',
    'required',
    'rethrow',
    'return',
    'sealed',
    'set',
    'show',
    'static',
    'super',
    'switch',
    'this',
    'throw',
    'true',
    'try',
    'type',
    'typedef',
    'var',
    'void',
    'when',
    'while',
    'with',
    'yield',
  },
  'python': <String>{
    'and',
    'as',
    'assert',
    'async',
    'await',
    'break',
    'class',
    'continue',
    'def',
    'del',
    'elif',
    'else',
    'except',
    'False',
    'finally',
    'for',
    'from',
    'global',
    'if',
    'import',
    'in',
    'is',
    'lambda',
    'None',
    'nonlocal',
    'not',
    'or',
    'pass',
    'raise',
    'return',
    'True',
    'try',
    'while',
    'with',
    'yield',
    'self',
    'print',
  },
  'typescript': <String>{
    'abstract',
    'any',
    'as',
    'async',
    'await',
    'boolean',
    'break',
    'case',
    'catch',
    'class',
    'const',
    'continue',
    'declare',
    'default',
    'delete',
    'do',
    'else',
    'enum',
    'export',
    'extends',
    'false',
    'finally',
    'for',
    'from',
    'function',
    'get',
    'if',
    'implements',
    'import',
    'in',
    'instanceof',
    'interface',
    'keyof',
    'let',
    'new',
    'null',
    'number',
    'of',
    'private',
    'protected',
    'public',
    'readonly',
    'return',
    'set',
    'static',
    'string',
    'super',
    'switch',
    'this',
    'throw',
    'true',
    'try',
    'type',
    'typeof',
    'undefined',
    'unknown',
    'var',
    'void',
    'while',
    'yield',
  },
  'javascript': <String>{
    'async',
    'await',
    'break',
    'case',
    'catch',
    'class',
    'const',
    'continue',
    'default',
    'delete',
    'do',
    'else',
    'export',
    'extends',
    'false',
    'finally',
    'for',
    'from',
    'function',
    'get',
    'if',
    'import',
    'in',
    'instanceof',
    'let',
    'new',
    'null',
    'of',
    'return',
    'set',
    'static',
    'super',
    'switch',
    'this',
    'throw',
    'true',
    'try',
    'typeof',
    'undefined',
    'var',
    'void',
    'while',
    'yield',
  },
};

/// Tiny single-pass tokenizer: comments, strings, numbers, keywords and
/// Capitalized types. Good enough to look premium; never throws.
List<TextSpan> _highlightCode(
  BuildContext context,
  String code,
  String? language,
) {
  final ThemeData theme = Theme.of(context);
  final ColorScheme scheme = theme.colorScheme;
  final bool dark = theme.brightness == Brightness.dark;
  final String lang = (language ?? '').toLowerCase();
  final Set<String> keywords =
      _codeKeywords[lang] ??
      _codeKeywords['dart']!.union(_codeKeywords['python']!);
  final bool hashComments = lang == 'python' || lang == 'shell' || lang == 'sh';

  final Color keywordColor = dark
      ? SukoonColors.darkPrimary
      : SukoonColors.lightPrimary;
  final Color stringColor = dark
      ? SukoonColors.darkSeed
      : SukoonColors.lightSeed;
  final Color commentColor = scheme.onSurfaceVariant.withValues(alpha: 0.75);
  final Color numberColor = dark
      ? const Color(0xFFF0A868)
      : const Color(0xFFB35C1E);
  final Color typeColor = dark
      ? const Color(0xFF9ECBFF)
      : const Color(0xFF1D5FA8);

  final List<TextSpan> spans = <TextSpan>[];
  void add(String text, Color? color, {bool italic = false}) {
    if (text.isEmpty) {
      return;
    }
    spans.add(
      TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontStyle: italic ? FontStyle.italic : null,
          fontWeight: color == keywordColor ? FontWeight.w600 : null,
        ),
      ),
    );
  }

  int i = 0;
  final int n = code.length;
  bool isIdentStart(int c) =>
      (c >= 65 && c <= 90) || (c >= 97 && c <= 122) || c == 95 || c == 36;
  bool isIdent(int c) => isIdentStart(c) || (c >= 48 && c <= 57);

  while (i < n) {
    final int c = code.codeUnitAt(i);
    final String ch = code[i];
    // Line comment.
    if ((ch == '/' && i + 1 < n && code[i + 1] == '/') ||
        (hashComments && ch == '#')) {
      int end = code.indexOf('\n', i);
      if (end == -1) {
        end = n;
      }
      add(code.substring(i, end), commentColor, italic: true);
      i = end;
      continue;
    }
    // Block comment.
    if (ch == '/' && i + 1 < n && code[i + 1] == '*') {
      int end = code.indexOf('*/', i + 2);
      end = end == -1 ? n : end + 2;
      add(code.substring(i, end), commentColor, italic: true);
      i = end;
      continue;
    }
    // String literal (single, double, backtick; triple for Python).
    if (ch == "'" || ch == '"' || ch == '`') {
      final bool triple =
          i + 2 < n && code[i + 1] == ch && code[i + 2] == ch && ch != '`';
      int j = i + (triple ? 3 : 1);
      while (j < n) {
        if (code[j] == r'\' && !triple) {
          j += 2;
          continue;
        }
        if (triple) {
          if (j + 2 < n &&
              code[j] == ch &&
              code[j + 1] == ch &&
              code[j + 2] == ch) {
            j += 3;
            break;
          }
        } else if (code[j] == ch) {
          j++;
          break;
        } else if (code[j] == '\n' && ch != '`') {
          break;
        }
        j++;
      }
      if (j > n) {
        j = n;
      }
      add(code.substring(i, j), stringColor);
      i = j;
      continue;
    }
    // Number.
    if (c >= 48 && c <= 57) {
      int j = i;
      while (j < n && (isIdent(code.codeUnitAt(j)) || code[j] == '.')) {
        j++;
      }
      add(code.substring(i, j), numberColor);
      i = j;
      continue;
    }
    // Identifier / keyword / type.
    if (isIdentStart(c)) {
      int j = i;
      while (j < n && isIdent(code.codeUnitAt(j))) {
        j++;
      }
      final String word = code.substring(i, j);
      if (keywords.contains(word)) {
        add(word, keywordColor);
      } else if (word[0].toUpperCase() == word[0] &&
          word[0].toLowerCase() != word[0]) {
        add(word, typeColor);
      } else {
        add(word, null);
      }
      i = j;
      continue;
    }
    // Punctuation / whitespace run.
    int j = i;
    while (j < n) {
      final int cc = code.codeUnitAt(j);
      if (isIdentStart(cc) || (cc >= 48 && cc <= 57)) {
        break;
      }
      if (code[j] == "'" || code[j] == '"' || code[j] == '`') {
        break;
      }
      if (code[j] == '/' &&
          j + 1 < n &&
          (code[j + 1] == '/' || code[j + 1] == '*')) {
        break;
      }
      if (hashComments && code[j] == '#') {
        break;
      }
      j++;
    }
    if (j == i) {
      j = i + 1;
    }
    add(code.substring(i, j), null);
    i = j;
  }
  return spans;
}

/// A unified-diff view: added lines on soft green, removed on soft red,
/// mono, with `+`/`-` gutters. Build from [SukoonDiffLine]s or parse a
/// patch string with [SukoonDiffView.fromPatch].
class SukoonDiffView extends StatelessWidget {
  const SukoonDiffView({super.key, required this.lines, this.fileName});

  /// Parses a unified-diff patch (`+`/`-`/` ` prefixed lines; `+++`,
  /// `---` and `@@` headers are skipped).
  factory SukoonDiffView.fromPatch(String patch, {Key? key, String? fileName}) {
    final List<SukoonDiffLine> parsed = <SukoonDiffLine>[];
    for (final String raw in patch.split('\n')) {
      if (raw.startsWith('+++') ||
          raw.startsWith('---') ||
          raw.startsWith('@@')) {
        continue;
      }
      if (raw.startsWith('+')) {
        parsed.add(
          SukoonDiffLine(raw.substring(1), kind: SukoonDiffKind.added),
        );
      } else if (raw.startsWith('-')) {
        parsed.add(
          SukoonDiffLine(raw.substring(1), kind: SukoonDiffKind.removed),
        );
      } else {
        parsed.add(
          SukoonDiffLine(raw.startsWith(' ') ? raw.substring(1) : raw),
        );
      }
    }
    return SukoonDiffView(key: key, lines: parsed, fileName: fileName);
  }

  /// Diff lines in order.
  final List<SukoonDiffLine> lines;

  /// Optional file name header (mono) with diff totals.
  final String? fileName;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool dark = theme.brightness == Brightness.dark;
    final int added = lines
        .where((SukoonDiffLine l) => l.kind == SukoonDiffKind.added)
        .length;
    final int removed = lines
        .where((SukoonDiffLine l) => l.kind == SukoonDiffKind.removed)
        .length;
    return Container(
      decoration: BoxDecoration(
        color: dark
            ? SukoonAgentColors.charcoalCode
            : scheme.surfaceContainerLow,
        borderRadius: SukoonRadius.petalSmall,
        border: Border.all(color: sukoonAgentHairline(context), width: 0.8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (fileName != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: sukoonAgentHairline(context),
                    width: 0.8,
                  ),
                ),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        fileName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.left,
                        style: sukoonAgentMono(
                          context,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurfaceVariant,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                  SukoonDiffPills(added: added, removed: removed),
                ],
              ),
            ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (final SukoonDiffLine line in lines)
                    Container(
                      constraints: const BoxConstraints(minWidth: 320),
                      color: switch (line.kind) {
                        SukoonDiffKind.added => SukoonAgentColors.added(
                          context,
                        ).withValues(alpha: dark ? 0.13 : 0.10),
                        SukoonDiffKind.removed => SukoonAgentColors.removed(
                          context,
                        ).withValues(alpha: dark ? 0.13 : 0.09),
                        SukoonDiffKind.context => Colors.transparent,
                      },
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 2.5,
                      ),
                      child: Text.rich(
                        TextSpan(
                          children: <TextSpan>[
                            TextSpan(
                              text: switch (line.kind) {
                                SukoonDiffKind.added => '+ ',
                                SukoonDiffKind.removed => '- ',
                                SukoonDiffKind.context => '  ',
                              },
                              style: TextStyle(
                                color: switch (line.kind) {
                                  SukoonDiffKind.added =>
                                    SukoonAgentColors.added(context),
                                  SukoonDiffKind.removed =>
                                    SukoonAgentColors.removed(context),
                                  SukoonDiffKind.context =>
                                    scheme.onSurfaceVariant,
                                },
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextSpan(text: line.text),
                          ],
                        ),
                        style: sukoonAgentMono(
                          context,
                          fontSize: 12,
                          height: 1.5,
                          color: line.kind == SukoonDiffKind.context
                              ? scheme.onSurfaceVariant
                              : scheme.onSurface,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A generated-artifact card: petal icon tile, title, type chip and an
/// open chevron. Tap opens the artifact (your callback).
class SukoonArtifactCard extends StatelessWidget {
  const SukoonArtifactCard({super.key, required this.artifact, this.onTap});

  /// The artifact to show.
  final SukoonArtifact artifact;

  /// Open callback.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String typeLabel = sukoonAgentLabel(
      context,
      artifact.kind.arabicLabel,
      artifact.kind.englishLabel,
    );
    return _AgentCard(
      onTap: onTap,
      semanticLabel: '${artifact.title} · $typeLabel',
      child: Row(
        children: <Widget>[
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: <Color>[
                  scheme.primary.withValues(alpha: 0.20),
                  scheme.primary.withValues(alpha: 0.07),
                ],
              ),
              borderRadius: const BorderRadiusDirectional.only(
                topStart: Radius.circular(16),
                topEnd: Radius.circular(16),
                bottomEnd: Radius.circular(16),
                bottomStart: Radius.circular(6),
              ),
              border: Border.all(
                color: scheme.primary.withValues(alpha: 0.22),
                width: 0.8,
              ),
            ),
            child: Icon(artifact.kind.icon, size: 22, color: scheme.primary),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  artifact.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(SukoonRadius.pill),
                      ),
                      child: Text(
                        typeLabel,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: scheme.primary,
                          height: 1.15,
                        ),
                      ),
                    ),
                    if (artifact.subtitle != null) ...<Widget>[
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          artifact.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(
            Icons.north_east_rounded,
            size: 18,
            color: scheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

/// The agent's plan as a calm timeline: dots on a hairline, the current
/// step pulsing with the golden seed. Use directly or via
/// [showSukoonSummarySheet].
class SukoonSummarySheet extends StatelessWidget {
  const SukoonSummarySheet({
    super.key,
    required this.steps,
    this.title,
    this.subtitle,
  });

  /// Plan steps in order.
  final List<SukoonAgentStep> steps;

  /// Sheet title; defaults to «ملخص المهمة» / "Task summary".
  final String? title;

  /// Optional quiet line under the title.
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int done = steps
        .where((SukoonAgentStep s) => s.status == SukoonStepStatus.done)
        .length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            const SukoonSeedDot(size: 8),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                title ??
                    sukoonAgentLabel(context, 'ملخص المهمة', 'Task summary'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              sukoonAgentLabel(
                context,
                '$done من ${steps.length}',
                '$done of ${steps.length}',
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        if (subtitle != null) ...<Widget>[
          const SizedBox(height: 4),
          Text(subtitle!, style: theme.textTheme.bodySmall),
        ],
        const SizedBox(height: 18),
        for (int i = 0; i < steps.length; i++)
          _SummaryStepRow(step: steps[i], isLast: i == steps.length - 1),
      ],
    );
  }
}

class _SummaryStepRow extends StatelessWidget {
  const _SummaryStepRow({required this.step, required this.isLast});

  final SukoonAgentStep step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool active = step.status == SukoonStepStatus.active;
    final bool done = step.status == SukoonStepStatus.done;
    final bool error = step.status == SukoonStepStatus.error;
    final Widget dot = switch (step.status) {
      SukoonStepStatus.active => const SukoonAgentPulseDot(size: 10),
      SukoonStepStatus.done => Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: scheme.primary,
        ),
        child: Icon(Icons.check_rounded, size: 14, color: scheme.onPrimary),
      ),
      SukoonStepStatus.error => Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: SukoonAgentColors.removed(context),
        ),
        child: const Icon(
          Icons.close_rounded,
          size: 14,
          color: Color(0xFFFFFFFF),
        ),
      ),
      SukoonStepStatus.pending => Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: scheme.outline, width: 1.4),
        ),
        child: Center(
          child: Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.outline,
            ),
          ),
        ),
      ),
    };
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 26,
            child: Column(
              children: <Widget>[
                SizedBox(height: 26, child: Center(child: dot)),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.6,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      decoration: BoxDecoration(
                        color: done
                            ? scheme.primary.withValues(alpha: 0.55)
                            : sukoonAgentHairline(context),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 3, bottom: isLast ? 2 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (active)
                    SukoonAgentShimmerText(
                      text: step.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    )
                  else
                    Text(
                      step.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: done || error
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: error
                            ? SukoonAgentColors.removed(context)
                            : done
                            ? scheme.onSurface
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  if (step.subtitle != null) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(step.subtitle!, style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shows [SukoonSummarySheet] as a petal-topped modal bottom sheet.
Future<void> showSukoonSummarySheet(
  BuildContext context, {
  required List<SukoonAgentStep> steps,
  String? title,
  String? subtitle,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadiusDirectional.vertical(
        top: Radius.circular(SukoonRadius.xl),
      ),
    ),
    builder: (BuildContext sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 26),
          child: SingleChildScrollView(
            child: SukoonSummarySheet(
              steps: steps,
              title: title,
              subtitle: subtitle,
            ),
          ),
        ),
      );
    },
  );
}

/// The files-changed bar: «٤ ملفات · +128 -24», file chips and an Apply
/// button. After applying it settles into a calm sage confirmation.
class SukoonFilesChangedBar extends StatelessWidget {
  const SukoonFilesChangedBar({
    super.key,
    required this.files,
    this.onApply,
    this.onFileTap,
    this.applied = false,
    this.applying = false,
  });

  /// Changed files.
  final List<SukoonFileChange> files;

  /// Apply-changes callback. Null disables the button.
  final VoidCallback? onApply;

  /// Tap on a file chip.
  final ValueChanged<SukoonFileChange>? onFileTap;

  /// Changes already applied — shows the confirmation state.
  final bool applied;

  /// Apply in flight — spinner in the button.
  final bool applying;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int totalAdded = files.fold(
      0,
      (int sum, SukoonFileChange f) => sum + f.added,
    );
    final int totalRemoved = files.fold(
      0,
      (int sum, SukoonFileChange f) => sum + f.removed,
    );
    return _AgentCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.difference_rounded, size: 18, color: scheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  sukoonAgentLabel(
                    context,
                    files.length == 1
                        ? 'ملف واحد تغيّر'
                        : '${files.length} ملفات تغيّرت',
                    files.length == 1
                        ? '1 file changed'
                        : '${files.length} files changed',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              SukoonDiffPills(added: totalAdded, removed: totalRemoved),
            ],
          ),
          if (files.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (final SukoonFileChange file in files)
                  Semantics(
                    button: onFileTap != null,
                    label: file.path,
                    child: InkWell(
                      onTap: onFileTap == null ? null : () => onFileTap!(file),
                      borderRadius: BorderRadius.circular(SukoonRadius.pill),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest.withValues(
                            alpha: 0.55,
                          ),
                          borderRadius: BorderRadius.circular(
                            SukoonRadius.pill,
                          ),
                          border: Border.all(
                            color: sukoonAgentHairline(context),
                            width: 0.7,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                file.fileName,
                                style: sukoonAgentMono(
                                  context,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  height: 1.15,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            SukoonDiffPills(
                              added: file.added,
                              removed: file.removed,
                              fontSize: 10,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: applied
                ? OutlinedButton.icon(
                    onPressed: null,
                    icon: const Icon(Icons.check_circle_rounded, size: 18),
                    label: Text(
                      sukoonAgentLabel(
                        context,
                        'تم تطبيق التغييرات',
                        'Changes applied',
                      ),
                    ),
                  )
                : FilledButton.icon(
                    onPressed: applying ? null : onApply,
                    icon: applying
                        ? const SizedBox(
                            width: 17,
                            height: 17,
                            child: CircularProgressIndicator(strokeWidth: 2.2),
                          )
                        : const Icon(Icons.check_rounded, size: 18),
                    label: Text(
                      sukoonAgentLabel(
                        context,
                        'تطبيق التغييرات',
                        'Apply changes',
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Stop / queue / steer chooser shown when the user sends while the
/// agent is still working. Use directly or via [showSukoonQueueMenu].
class SukoonQueueMenu extends StatelessWidget {
  const SukoonQueueMenu({super.key, required this.onSelected});

  /// Called with the chosen action.
  final ValueChanged<SukoonQueueAction> onSelected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<(SukoonQueueAction, IconData, String, String)> options =
        <(SukoonQueueAction, IconData, String, String)>[
          (
            SukoonQueueAction.queue,
            Icons.queue_rounded,
            sukoonAgentLabel(context, 'إضافة للطابور', 'Queue it'),
            sukoonAgentLabel(
              context,
              'تُرسل تلقائيًا لما الوكيل يخلّص شغله الحالي',
              'Sends automatically when the current run finishes',
            ),
          ),
          (
            SukoonQueueAction.steer,
            Icons.north_east_rounded,
            sukoonAgentLabel(context, 'توجيه الآن', 'Steer now'),
            sukoonAgentLabel(
              context,
              'توصل للوكيل فورًا من غير ما توقّف شغله',
              'Reaches the agent immediately without stopping it',
            ),
          ),
          (
            SukoonQueueAction.stop,
            Icons.stop_rounded,
            sukoonAgentLabel(context, 'إيقاف وإرسال', 'Stop & send'),
            sukoonAgentLabel(
              context,
              'يوقّف الشغل الحالي ويبدأ من رسالتك',
              'Stops the current run and starts from your message',
            ),
          ),
        ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            const SukoonAgentPulseDot(size: 8),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                sukoonAgentLabel(
                  context,
                  'الوكيل لسه شغال…',
                  'The agent is still working…',
                ),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          sukoonAgentLabel(
            context,
            'تحب رسالتك تتعامل إزاي؟',
            'How should your message be handled?',
          ),
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        for (final (
              SukoonQueueAction action,
              IconData icon,
              String title,
              String subtitle,
            )
            in options) ...<Widget>[
          _AgentCard(
            onTap: () => onSelected(action),
            semanticLabel: title,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.10),
                    borderRadius: const BorderRadiusDirectional.only(
                      topStart: Radius.circular(13),
                      topEnd: Radius.circular(13),
                      bottomEnd: Radius.circular(13),
                      bottomStart: Radius.circular(5),
                    ),
                  ),
                  child: Icon(icon, size: 19, color: scheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(subtitle, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
        ],
      ],
    );
  }
}

/// Shows [SukoonQueueMenu] as a bottom sheet; resolves to the chosen
/// action or null when dismissed.
Future<SukoonQueueAction?> showSukoonQueueMenu(BuildContext context) {
  return showModalBottomSheet<SukoonQueueAction>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadiusDirectional.vertical(
        top: Radius.circular(SukoonRadius.xl),
      ),
    ),
    builder: (BuildContext sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 26),
          child: SukoonQueueMenu(
            onSelected: (SukoonQueueAction action) =>
                Navigator.of(sheetContext).pop(action),
          ),
        ),
      );
    },
  );
}

/// A hairline divider with a centered «تفرّع من هنا» / "Fork from here"
/// button — branch the conversation from this point.
class SukoonForkDivider extends StatelessWidget {
  const SukoonForkDivider({super.key, this.onFork, this.label});

  /// Fork callback.
  final VoidCallback? onFork;

  /// Override the button label.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String text =
        label ?? sukoonAgentLabel(context, 'تفرّع من هنا', 'Fork from here');
    final Widget line = Expanded(
      child: Container(height: 0.8, color: sukoonAgentHairline(context)),
    );
    return Row(
      children: <Widget>[
        line,
        const SizedBox(width: 10),
        Semantics(
          button: true,
          label: text,
          child: OutlinedButton.icon(
            onPressed: onFork,
            icon: const Icon(Icons.call_split_rounded, size: 16),
            label: Text(text),
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.onSurfaceVariant,
              side: BorderSide(color: sukoonAgentHairline(context)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              textStyle: const TextStyle(
                fontFamily: 'SukoonArabic',
                fontFamilyFallback: <String>['SukoonSans'],
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        line,
      ],
    );
  }
}

/// «إنشاء طلب سحب» / "Create PR" button with an optional branch label
/// and a loading state while the PR is being opened.
class SukoonCreatePrButton extends StatelessWidget {
  const SukoonCreatePrButton({
    super.key,
    this.onPressed,
    this.branch,
    this.loading = false,
    this.label,
  });

  /// Create-PR callback.
  final VoidCallback? onPressed;

  /// Branch name shown in mono under/next to the label.
  final String? branch;

  /// PR creation in flight.
  final bool loading;

  /// Override the button label.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final String text =
        label ??
        sukoonAgentLabel(context, 'إنشاء طلب سحب', 'Create pull request');
    return FilledButton.icon(
      onPressed: loading ? null : onPressed,
      icon: loading
          ? const SizedBox(
              width: 17,
              height: 17,
              child: CircularProgressIndicator(strokeWidth: 2.2),
            )
          : const Icon(Icons.merge_rounded, size: 18),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(text),
          if (branch != null) ...<Widget>[
            const SizedBox(width: 8),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                branch!,
                style: sukoonAgentMono(
                  context,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onPrimary
                      .withValues(alpha: 0.85),
                  height: 1.1,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Deep-red error card with a «حاول تاني» / "Try again" button.
class SukoonAgentErrorCard extends StatelessWidget {
  const SukoonAgentErrorCard({
    super.key,
    required this.message,
    this.title,
    this.onRetry,
  });

  /// What went wrong, in human words.
  final String message;

  /// Card title; defaults to «حصلت مشكلة» / "Something went wrong".
  final String? title;

  /// Retry callback; hides the button when null.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool dark = theme.brightness == Brightness.dark;
    final Color red = SukoonAgentColors.removed(context);
    return _AgentCard(
      color: dark
          ? SukoonAgentColors.errorSurfaceDark
          : scheme.errorContainer.withValues(alpha: 0.55),
      borderColor: dark
          ? SukoonAgentColors.errorBorderDark
          : scheme.error.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.error_rounded, size: 20, color: red),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title ??
                      sukoonAgentLabel(
                        context,
                        'حصلت مشكلة',
                        'Something went wrong',
                      ),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: dark
                        ? const Color(0xFFF6C9C2)
                        : scheme.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          SelectableText(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: dark
                  ? const Color(0xFFF6C9C2).withValues(alpha: 0.88)
                  : scheme.onErrorContainer.withValues(alpha: 0.9),
              height: 1.55,
            ),
          ),
          if (onRetry != null) ...<Widget>[
            const SizedBox(height: 13),
            FilledButton.icon(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: dark ? const Color(0xFF8C2B1F) : scheme.error,
                foregroundColor: const Color(0xFFFFFFFF),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: Text(sukoonAgentLabel(context, 'حاول تاني', 'Try again')),
            ),
          ],
        ],
      ),
    );
  }
}

/// Review-state pill: pending (gold), approved (sage green) or changes
/// requested (soft red), with an optional custom [label].
class SukoonReviewBadge extends StatelessWidget {
  const SukoonReviewBadge({
    super.key,
    this.state = SukoonReviewState.pending,
    this.label,
  });

  /// Review state.
  final SukoonReviewState state;

  /// Override the label.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool dark = theme.brightness == Brightness.dark;
    final (Color color, IconData icon, String text) = switch (state) {
      SukoonReviewState.pending => (
        dark ? SukoonColors.darkSeed : SukoonColors.lightSeed,
        Icons.rate_review_rounded,
        label ??
            sukoonAgentLabel(context, 'بانتظار المراجعة', 'Awaiting review'),
      ),
      SukoonReviewState.approved => (
        SukoonAgentColors.added(context),
        Icons.verified_rounded,
        label ?? sukoonAgentLabel(context, 'تمت الموافقة', 'Approved'),
      ),
      SukoonReviewState.changesRequested => (
        SukoonAgentColors.removed(context),
        Icons.edit_rounded,
        label ??
            sukoonAgentLabel(context, 'مطلوب تعديلات', 'Changes requested'),
      ),
    };
    return Semantics(
      label: text,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(SukoonRadius.pill),
          border: Border.all(color: color.withValues(alpha: 0.32), width: 0.7),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              text,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// «لسه شغال…» / "Still working…" heartbeat with a live elapsed timer
/// and an optional stop action. Place above the composer during long
/// runs so the user never wonders if the agent froze.
class SukoonStillWorking extends StatefulWidget {
  const SukoonStillWorking({
    super.key,
    this.label,
    this.onStop,
    this.showElapsed = true,
  });

  /// Override the label.
  final String? label;

  /// Stop callback; hides the stop button when null.
  final VoidCallback? onStop;

  /// Show the counting elapsed time.
  final bool showElapsed;

  @override
  State<SukoonStillWorking> createState() => _SukoonStillWorkingState();
}

class _SukoonStillWorkingState extends State<SukoonStillWorking> {
  final Stopwatch _stopwatch = Stopwatch()..start();
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (Timer _) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  String get _elapsed {
    final Duration d = _stopwatch.elapsed;
    final String minutes = d.inMinutes.toString().padLeft(2, '0');
    final String seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const SukoonAgentPulseDot(size: 8),
        const SizedBox(width: 4),
        SukoonAgentShimmerText(
          text:
              widget.label ??
              sukoonAgentLabel(context, 'لسه شغال…', 'Still working…'),
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (widget.showElapsed) ...<Widget>[
          const SizedBox(width: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              _elapsed,
              style: sukoonAgentMono(
                context,
                fontSize: 12,
                color: scheme.onSurfaceVariant,
                height: 1.1,
              ),
            ),
          ),
        ],
        if (widget.onStop != null) ...<Widget>[
          const SizedBox(width: 6),
          TextButton.icon(
            onPressed: widget.onStop,
            icon: const Icon(Icons.stop_rounded, size: 15),
            label: Text(sukoonAgentLabel(context, 'إيقاف', 'Stop')),
            style: TextButton.styleFrom(
              foregroundColor: SukoonAgentColors.removed(context),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Floating «انزل لآخر المحادثة» button. Animates in/out with [visible];
/// the thread screen toggles it from scroll position.
class SukoonScrollToBottomFab extends StatelessWidget {
  const SukoonScrollToBottomFab({
    super.key,
    required this.onPressed,
    this.visible = true,
    this.hasNewMessages = false,
  });

  /// Scroll-to-bottom callback.
  final VoidCallback onPressed;

  /// Whether the FAB is shown (animated).
  final bool visible;

  /// Shows a golden seed dot when new content arrived below.
  final bool hasNewMessages;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return AnimatedScale(
      scale: visible ? 1 : 0,
      duration: SukoonMotion.bloom,
      curve: SukoonMotion.bloomCurve,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: SukoonMotion.quick,
        child: Semantics(
          button: true,
          label: sukoonAgentLabel(
            context,
            'انزل لآخر المحادثة',
            'Scroll to bottom',
          ),
          child: Material(
            color: scheme.surfaceContainerHigh,
            elevation: SukoonElevation.floating,
            shadowColor: scheme.shadow.withValues(alpha: 0.35),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SukoonRadius.pill),
              side: BorderSide(color: sukoonAgentHairline(context), width: 0.8),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: visible ? onPressed : null,
              child: SizedBox(
                width: 44,
                height: 44,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 24,
                      color: scheme.onSurface,
                    ),
                    if (hasNewMessages)
                      const PositionedDirectional(
                        top: 8,
                        end: 9,
                        child: SukoonSeedDot(size: 7),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The agent conversation thread: composes user bubbles, reasoning,
/// tool rows, file cards, code, artifacts and errors in calm order with
/// generous spacing. Scrolling is yours via [controller].
class SukoonAgentThread extends StatelessWidget {
  const SukoonAgentThread({
    super.key,
    required this.messages,
    this.controller,
    this.padding = const EdgeInsets.fromLTRB(18, 18, 18, 24),
    this.onRetry,
    this.onFork,
    this.onArtifactTap,
    this.onFileTap,
    this.footer,
    this.emptyState,
  });

  /// Messages in chronological order.
  final List<SukoonAgentMessage> messages;

  /// Scroll controller (for scroll-to-bottom FAB wiring).
  final ScrollController? controller;

  /// Thread padding.
  final EdgeInsetsGeometry padding;

  /// Retry callback for error cards; receives the failed message.
  final ValueChanged<SukoonAgentMessage>? onRetry;

  /// When set, a fork divider appears after each assistant turn;
  /// receives the message index to fork from.
  final ValueChanged<int>? onFork;

  /// Artifact card tap.
  final ValueChanged<SukoonArtifact>? onArtifactTap;

  /// File card tap.
  final ValueChanged<SukoonFileChange>? onFileTap;

  /// Extra content pinned after the last message (files bar, PR row…).
  final Widget? footer;

  /// Shown when [messages] is empty.
  final Widget? emptyState;

  @override
  Widget build(BuildContext context) {
    if (messages.isEmpty && emptyState != null) {
      return emptyState!;
    }
    return ListView.builder(
      controller: controller,
      padding: padding,
      itemCount: messages.length + (footer != null ? 1 : 0),
      itemBuilder: (BuildContext context, int index) {
        if (index == messages.length) {
          return Padding(
            padding: const EdgeInsets.only(top: 20),
            child: footer,
          );
        }
        final SukoonAgentMessage message = messages[index];
        return Padding(
          padding: EdgeInsets.only(
            bottom: index == messages.length - 1 && footer == null ? 0 : 26,
          ),
          child: _ThreadMessage(
            message: message,
            onRetry: onRetry == null ? null : () => onRetry!(message),
            onFork: onFork == null || message.role != SukoonAgentRole.assistant
                ? null
                : () => onFork!(index),
            onArtifactTap: onArtifactTap,
            onFileTap: onFileTap,
          ),
        );
      },
    );
  }
}

class _ThreadMessage extends StatelessWidget {
  const _ThreadMessage({
    required this.message,
    this.onRetry,
    this.onFork,
    this.onArtifactTap,
    this.onFileTap,
  });

  final SukoonAgentMessage message;
  final VoidCallback? onRetry;
  final VoidCallback? onFork;
  final ValueChanged<SukoonArtifact>? onArtifactTap;
  final ValueChanged<SukoonFileChange>? onFileTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    switch (message.role) {
      case SukoonAgentRole.user:
        return SukoonAgentUserBubble(
          text: message.text,
          contextChips: message.contextChips,
        );
      case SukoonAgentRole.system:
        return Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(SukoonRadius.pill),
              border: Border.all(
                color: sukoonAgentHairline(context),
                width: 0.7,
              ),
            ),
            child: Text(
              message.text,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      case SukoonAgentRole.assistant:
        final bool hasReasoning =
            message.isThinking ||
            (message.reasoning?.isNotEmpty ?? false) ||
            message.reasoningDuration != null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      colors: <Color>[
                        scheme.primary.withValues(alpha: 0.28),
                        scheme.primary.withValues(alpha: 0.10),
                      ],
                    ),
                    borderRadius: const BorderRadiusDirectional.only(
                      topStart: Radius.circular(10),
                      topEnd: Radius.circular(10),
                      bottomEnd: Radius.circular(10),
                      bottomStart: Radius.circular(4),
                    ),
                    border: Border.all(
                      color: scheme.primary.withValues(alpha: 0.25),
                      width: 0.7,
                    ),
                  ),
                  child: Center(
                    child: SukoonSeedDot(
                      size: 8,
                      color: theme.brightness == Brightness.dark
                          ? SukoonColors.darkSeed
                          : SukoonColors.lightSeed,
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                Text(
                  sukoonAgentLabel(context, 'سكون', 'Sukoon'),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 35, top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (hasReasoning) ...<Widget>[
                    SukoonReasoningBlock(
                      reasoning: message.reasoning,
                      duration: message.reasoningDuration,
                      thinking: message.isThinking,
                    ),
                    const SizedBox(height: 6),
                  ],
                  for (final SukoonToolCall call in message.toolCalls)
                    SukoonToolCallRow(call: call),
                  if (message.toolCalls.isNotEmpty && message.text.isNotEmpty)
                    const SizedBox(height: 10),
                  if (message.text.isNotEmpty)
                    _StreamingText(
                      text: message.text,
                      streaming: message.isStreaming,
                    ),
                  if (message.code?.isNotEmpty ?? false) ...<Widget>[
                    const SizedBox(height: 14),
                    SukoonCodeBlockPro(
                      code: message.code!,
                      language: message.codeLanguage,
                      fileName: message.codeFileName,
                    ),
                  ],
                  for (final SukoonFileChange file in message.fileChanges)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: SukoonFileWrittenCard(
                        file: file,
                        onTap: onFileTap == null
                            ? null
                            : () => onFileTap!(file),
                      ),
                    ),
                  if (message.artifact != null) ...<Widget>[
                    const SizedBox(height: 12),
                    SukoonArtifactCard(
                      artifact: message.artifact!,
                      onTap: onArtifactTap == null
                          ? null
                          : () => onArtifactTap!(message.artifact!),
                    ),
                  ],
                  if (message.errorMessage != null) ...<Widget>[
                    const SizedBox(height: 12),
                    SukoonAgentErrorCard(
                      message: message.errorMessage!,
                      onRetry: onRetry,
                    ),
                  ],
                  if (onFork != null) ...<Widget>[
                    const SizedBox(height: 18),
                    SukoonForkDivider(onFork: onFork),
                  ],
                ],
              ),
            ),
          ],
        );
    }
  }
}

/// Assistant body text with a blinking golden seed caret while streaming.
class _StreamingText extends StatefulWidget {
  const _StreamingText({required this.text, required this.streaming});

  final String text;
  final bool streaming;

  @override
  State<_StreamingText> createState() => _StreamingTextState();
}

class _StreamingTextState extends State<_StreamingText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncBlink();
  }

  @override
  void didUpdateWidget(_StreamingText oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncBlink();
  }

  void _syncBlink() {
    final bool animate =
        widget.streaming && !MediaQuery.disableAnimationsOf(context);
    if (animate && !_blink.isAnimating) {
      _blink.repeat(reverse: true);
    } else if (!animate && _blink.isAnimating) {
      _blink.stop();
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextStyle? style = theme.textTheme.bodyLarge?.copyWith(height: 1.65);
    if (!widget.streaming) {
      return SelectableText(widget.text, style: style);
    }
    final Color seed = theme.brightness == Brightness.dark
        ? SukoonColors.darkSeed
        : SukoonColors.lightSeed;
    return AnimatedBuilder(
      animation: _blink,
      builder: (BuildContext context, Widget? child) {
        return SelectableText.rich(
          TextSpan(
            children: <TextSpan>[
              TextSpan(text: widget.text),
              TextSpan(
                text: ' ●',
                style: TextStyle(
                  color: seed.withValues(alpha: 0.25 + 0.75 * _blink.value),
                  fontSize: 11,
                ),
              ),
            ],
          ),
          style: style,
        );
      },
    );
  }
}
