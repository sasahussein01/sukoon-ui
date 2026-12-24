// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../../divider.dart';
import '../../filled_button.dart';
import '../../icon_button.dart';
import '../../icons.dart';
import '../../input_border.dart';
import '../../input_decorator.dart';
import '../../text_field.dart';
import '../app/sukoon_app.dart';
import '../feedback/sukoon_feedback.dart';
import '../inputs/sukoon_inputs.dart';
import '../sukoon_glass.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

/// Social & commerce kits: chat bubbles, reactions, voice notes, typing
/// indicator and composer, plus product cards, quantity stepper, cart
/// sheet and checkout summary.
///
/// Petal corners point the bubble tails, the golden seed marks reactions
/// and ratings, and everything mirrors correctly in RTL. Colors come
/// from the active theme; Arabic strings are defaults you can override.

// ---------------------------------------------------------------------------
// Chat
// ---------------------------------------------------------------------------

/// Delivery state of an outgoing [SukoonChatBubble] (read ticks).
enum SukoonMessageStatus {
  /// Sent, not yet delivered (single tick).
  sent,

  /// Delivered to the other device (double tick, muted).
  delivered,

  /// Read by the other person (double tick, golden seed).
  read,
}

/// One chat message bubble with a petal tail, timestamp and read ticks.
///
/// Outgoing ([isMe]) bubbles hug the reading-end edge in primary;
/// incoming bubbles hug the reading-start edge on a stone surface — both
/// flip automatically in RTL.
class SukoonChatBubble extends StatelessWidget {
  const SukoonChatBubble({
    super.key,
    required this.text,
    this.isMe = false,
    this.timeLabel,
    this.status,
    this.senderName,
    this.reaction,
    this.onTap,
    this.onLongPress,
  });

  /// Message body.
  final String text;

  /// True for the current user's own messages.
  final bool isMe;

  /// Formatted time, e.g. `٩:٤١ م` or `21:41`.
  final String? timeLabel;

  /// Read-tick state (outgoing messages only).
  final SukoonMessageStatus? status;

  /// Sender name shown above incoming group messages.
  final String? senderName;

  /// Emoji reaction chip overlapping the bubble's lower corner.
  final String? reaction;

  /// Tap handler.
  final VoidCallback? onTap;

  /// Long-press handler (typically opens [SukoonReactionBar]).
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color background = isMe ? scheme.primary : scheme.surfaceContainer;
    final Color foreground = isMe ? scheme.onPrimary : scheme.onSurface;
    // Petal tail: the small seed corner sits at the sender's outer edge.
    final BorderRadiusDirectional radius = BorderRadiusDirectional.only(
      topStart: const Radius.circular(SukoonRadius.lg),
      topEnd: const Radius.circular(SukoonRadius.lg),
      bottomStart: Radius.circular(isMe ? SukoonRadius.lg : 6),
      bottomEnd: Radius.circular(isMe ? 6 : SukoonRadius.lg),
    );
    final Widget bubble = Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.78,
      ),
      padding: const EdgeInsets.fromLTRB(
        SukoonSpacing.md,
        SukoonSpacing.sm,
        SukoonSpacing.md,
        SukoonSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: radius,
        border: isMe ? null : Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (!isMe && senderName != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(
                senderName!,
                style: context.textTheme.labelMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          Text(
            text,
            style: context.textTheme.bodyLarge?.copyWith(
              color: foreground,
              height: 1.45,
            ),
          ),
          if (timeLabel != null || (isMe && status != null))
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (timeLabel != null)
                    Text(
                      timeLabel!,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: foreground.withValues(alpha: 0.75),
                      ),
                    ),
                  if (isMe && status != null) ...<Widget>[
                    const SizedBox(width: 4),
                    Icon(
                      status == SukoonMessageStatus.sent
                          ? Icons.check_rounded
                          : Icons.done_all_rounded,
                      size: 16,
                      color: status == SukoonMessageStatus.read
                          ? scheme.tertiaryContainer
                          : foreground.withValues(alpha: 0.75),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
    return Align(
      alignment: isMe
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Semantics(
        label:
            '${isMe ? 'أنت' : (senderName ?? 'الطرف الآخر')}: $text'
            '${timeLabel == null ? '' : '، $timeLabel'}'
            '${status == SukoonMessageStatus.read ? '، تمت قراءتها' : ''}',
        child: GestureDetector(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.only(bottom: reaction == null ? 0 : 12),
                child: bubble,
              ),
              if (reaction != null)
                PositionedDirectional(
                  bottom: 0,
                  start: isMe ? null : 10,
                  end: isMe ? 10 : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(SukoonRadius.pill),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Text(
                      reaction!,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Floating glass emoji reaction bar with a Seed Bloom pop on tap.
///
/// Typically shown above a long-pressed [SukoonChatBubble].
class SukoonReactionBar extends StatefulWidget {
  const SukoonReactionBar({
    super.key,
    this.reactions = const <String>['❤️', '😂', '😮', '😢', '👍', '🙏'],
    this.selectedReaction,
    this.onReactionSelected,
    this.onAddReaction,
    this.addLabel = 'المزيد من التفاعلات',
  });

  /// Emoji offered, in order.
  final List<String> reactions;

  /// Currently chosen reaction (highlighted with a golden ring).
  final String? selectedReaction;

  /// Called with the tapped emoji.
  final ValueChanged<String>? onReactionSelected;

  /// Optional "+" button handler for a full emoji picker.
  final VoidCallback? onAddReaction;

  /// Semantics label for the "+" button.
  final String addLabel;

  @override
  State<SukoonReactionBar> createState() => _SukoonReactionBarState();
}

class _SukoonReactionBarState extends State<SukoonReactionBar> {
  String? _popped;

  void _tap(String reaction) {
    HapticFeedback.selectionClick();
    widget.onReactionSelected?.call(reaction);
    if (MediaQuery.disableAnimationsOf(context)) return;
    setState(() => _popped = reaction);
    Future<void>.delayed(SukoonMotion.bloom, () {
      if (mounted && _popped == reaction) {
        setState(() => _popped = null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    return SukoonGlassSurface(
      radius: SukoonRadius.pill,
      padding: const EdgeInsets.symmetric(
        horizontal: SukoonSpacing.xs,
        vertical: 6,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (final String reaction in widget.reactions)
            Semantics(
              button: true,
              selected: reaction == widget.selectedReaction,
              label: 'تفاعل $reaction',
              child: SukoonPressable(
                onTap: () => _tap(reaction),
                haptics: false,
                child: AnimatedScale(
                  scale: _popped == reaction
                      ? 1.45
                      : (reaction == widget.selectedReaction ? 1.18 : 1),
                  duration: reduce ? Duration.zero : SukoonMotion.bloom,
                  curve: SukoonMotion.bloomCurve,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: reaction == widget.selectedReaction
                          ? scheme.tertiaryContainer.withValues(alpha: 0.85)
                          : Colors.transparent,
                    ),
                    alignment: Alignment.center,
                    child: Text(reaction, style: const TextStyle(fontSize: 24)),
                  ),
                ),
              ),
            ),
          if (widget.onAddReaction != null)
            Semantics(
              button: true,
              label: widget.addLabel,
              child: SukoonPressable(
                onTap: widget.onAddReaction,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.surfaceContainer.withValues(alpha: 0.8),
                  ),
                  child: Icon(
                    Icons.add_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Voice-message bubble: petal play button, seed waveform bars and
/// duration. Playback state is owned by the caller.
class SukoonVoiceNote extends StatelessWidget {
  const SukoonVoiceNote({
    super.key,
    required this.duration,
    this.progress = 0,
    this.isPlaying = false,
    this.isMe = false,
    this.onPlayPause,
    this.waveform,
    this.timeLabel,
    this.playLabel = 'تشغيل الرسالة الصوتية',
    this.pauseLabel = 'إيقاف الرسالة الصوتية',
  });

  /// Total length of the recording.
  final Duration duration;

  /// Playback progress, 0..1 (bars before it turn golden).
  final double progress;

  /// Whether audio is currently playing.
  final bool isPlaying;

  /// Outgoing styling (primary bubble) when true.
  final bool isMe;

  /// Play / pause handler.
  final VoidCallback? onPlayPause;

  /// Bar heights as 0..1 fractions; a calm deterministic wave is
  /// generated when null.
  final List<double>? waveform;

  /// Optional message time shown after the duration.
  final String? timeLabel;

  /// Semantics label while paused.
  final String playLabel;

  /// Semantics label while playing.
  final String pauseLabel;

  String get _durationLabel {
    final int minutes = duration.inMinutes;
    final int seconds = duration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color foreground = isMe ? scheme.onPrimary : scheme.onSurface;
    final List<double> bars =
        waveform ??
        List<double>.generate(
          28,
          (int i) =>
              0.35 +
              0.55 * (0.5 + 0.5 * math.sin(i * 1.7)) * (i.isEven ? 1 : 0.7),
        );
    final int playedBars = (progress.clamp(0.0, 1.0) * bars.length).round();
    return Align(
      alignment: isMe
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: SukoonSpacing.sm,
          vertical: SukoonSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: isMe ? scheme.primary : scheme.surfaceContainer,
          borderRadius: BorderRadiusDirectional.only(
            topStart: const Radius.circular(SukoonRadius.lg),
            topEnd: const Radius.circular(SukoonRadius.lg),
            bottomStart: Radius.circular(isMe ? SukoonRadius.lg : 6),
            bottomEnd: Radius.circular(isMe ? 6 : SukoonRadius.lg),
          ),
          border: isMe ? null : Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Semantics(
              button: true,
              label: isPlaying ? pauseLabel : playLabel,
              child: SukoonPressable(
                onTap: onPlayPause,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: ShapeDecoration(
                    color: isMe
                        ? scheme.onPrimary.withValues(alpha: 0.18)
                        : scheme.primary,
                    shape: const SukoonPetalBorder(radius: 18, seedRadius: 7),
                  ),
                  child: Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: scheme.onPrimary,
                    size: 26,
                  ),
                ),
              ),
            ),
            const SizedBox(width: SukoonSpacing.sm),
            Directionality(
              // Waveforms read left-to-right with playback time.
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  for (int i = 0; i < bars.length; i++)
                    Container(
                      width: 3,
                      height: 6 + 22 * bars[i].clamp(0.0, 1.0),
                      margin: const EdgeInsets.symmetric(horizontal: 1.2),
                      decoration: BoxDecoration(
                        color: i < playedBars
                            ? scheme.tertiary
                            : foreground.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: SukoonSpacing.sm),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  _durationLabel,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (timeLabel != null)
                  Text(
                    timeLabel!,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: foreground.withValues(alpha: 0.75),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "Typing…" indicator: three seed dots bouncing in a petal bubble.
/// Static dots under reduced-motion.
class SukoonTypingIndicator extends StatefulWidget {
  const SukoonTypingIndicator({
    super.key,
    this.label = 'يكتب الآن…',
    this.showLabel = false,
  });

  /// Semantics (and optional visible) label.
  final String label;

  /// Show [label] next to the dots.
  final bool showLabel;

  @override
  State<SukoonTypingIndicator> createState() => _SukoonTypingIndicatorState();
}

class _SukoonTypingIndicatorState extends State<SukoonTypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1050),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !MediaQuery.disableAnimationsOf(context)) {
        _controller.repeat();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Semantics(
      liveRegion: true,
      label: widget.label,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: SukoonSpacing.md,
          vertical: SukoonSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: const BorderRadiusDirectional.only(
            topStart: Radius.circular(SukoonRadius.lg),
            topEnd: Radius.circular(SukoonRadius.lg),
            bottomStart: Radius.circular(6),
            bottomEnd: Radius.circular(SukoonRadius.lg),
          ),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AnimatedBuilder(
              animation: _controller,
              builder: (BuildContext context, Widget? child) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    for (int i = 0; i < 3; i++)
                      Transform.translate(
                        offset: Offset(
                          0,
                          -5 *
                              math.max(
                                0,
                                math.sin(
                                  (_controller.value - i * 0.16) * math.pi * 2,
                                ),
                              ),
                        ),
                        child: Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 2.5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == 1
                                ? scheme.tertiary
                                : scheme.onSurfaceVariant.withValues(
                                    alpha: 0.65,
                                  ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            if (widget.showLabel) ...<Widget>[
              const SizedBox(width: SukoonSpacing.xs),
              Text(
                widget.label,
                style: context.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Message composer: petal input field whose mic button blooms into a
/// send button as soon as text is typed.
class SukoonChatComposer extends StatefulWidget {
  const SukoonChatComposer({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText = 'اكتب رسالة…',
    this.onSend,
    this.onMicTap,
    this.onAttachTap,
    this.onChanged,
    this.enabled = true,
    this.sendLabel = 'إرسال',
    this.micLabel = 'رسالة صوتية',
    this.attachLabel = 'إرفاق',
  });

  /// Optional external text controller (internal one otherwise).
  final TextEditingController? controller;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Placeholder text.
  final String hintText;

  /// Called with the trimmed message; the field clears afterwards.
  final ValueChanged<String>? onSend;

  /// Mic handler, shown while the field is empty.
  final VoidCallback? onMicTap;

  /// Optional attach ("+") handler at the reading-start edge.
  final VoidCallback? onAttachTap;

  /// Called on every text change.
  final ValueChanged<String>? onChanged;

  /// Whether the composer accepts input.
  final bool enabled;

  /// Semantics label for the send button.
  final String sendLabel;

  /// Semantics label for the mic button.
  final String micLabel;

  /// Semantics label for the attach button.
  final String attachLabel;

  @override
  State<SukoonChatComposer> createState() => _SukoonChatComposerState();
}

class _SukoonChatComposerState extends State<SukoonChatComposer> {
  TextEditingController? _internal;

  TextEditingController get _controller =>
      widget.controller ?? (_internal ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onText);
  }

  @override
  void didUpdateWidget(SukoonChatComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _internal)?.removeListener(_onText);
      _controller.addListener(_onText);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onText);
    _internal?.dispose();
    super.dispose();
  }

  void _onText() {
    if (mounted) setState(() {});
  }

  void _send() {
    final String text = _controller.text.trim();
    if (text.isEmpty) return;
    HapticFeedback.selectionClick();
    _controller.clear();
    widget.onSend?.call(text);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    final bool hasText = _controller.text.trim().isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: ShapeDecoration(
        color: scheme.surfaceContainerLow,
        shape: SukoonPetalBorder(
          radius: 30,
          seedRadius: 12,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          if (widget.onAttachTap != null)
            IconButton(
              tooltip: widget.attachLabel,
              onPressed: widget.enabled ? widget.onAttachTap : null,
              icon: Icon(Icons.add_rounded, color: scheme.onSurfaceVariant),
            ),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: widget.focusNode,
              enabled: widget.enabled,
              minLines: 1,
              maxLines: 5,
              textInputAction: TextInputAction.newline,
              onChanged: widget.onChanged,
              decoration: InputDecoration(
                hintText: widget.hintText,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: SukoonSpacing.sm,
                  vertical: SukoonSpacing.sm,
                ),
              ),
            ),
          ),
          // Mic ⇄ send morph.
          AnimatedSwitcher(
            duration: reduce ? Duration.zero : SukoonMotion.bloom,
            switchInCurve: SukoonMotion.bloomCurve,
            transitionBuilder: (Widget child, Animation<double> animation) {
              return ScaleTransition(
                scale: animation,
                child: FadeTransition(opacity: animation, child: child),
              );
            },
            child: hasText
                ? Semantics(
                    key: const ValueKey<String>('send'),
                    button: true,
                    label: widget.sendLabel,
                    child: SukoonPressable(
                      onTap: widget.enabled ? _send : null,
                      haptics: false,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: ShapeDecoration(
                          color: scheme.primary,
                          shape: const SukoonPetalBorder(
                            radius: 20,
                            seedRadius: 8,
                          ),
                        ),
                        child: Icon(
                          Icons.send_rounded,
                          color: scheme.onPrimary,
                          size: 22,
                        ),
                      ),
                    ),
                  )
                : Semantics(
                    key: const ValueKey<String>('mic'),
                    button: true,
                    label: widget.micLabel,
                    child: SukoonPressable(
                      onTap: widget.enabled ? widget.onMicTap : null,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: ShapeDecoration(
                          color: scheme.tertiaryContainer,
                          shape: const SukoonPetalBorder(
                            radius: 20,
                            seedRadius: 8,
                          ),
                        ),
                        child: Icon(
                          Icons.mic_rounded,
                          color: scheme.onTertiaryContainer,
                          size: 24,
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

// ---------------------------------------------------------------------------
// Shop
// ---------------------------------------------------------------------------

/// Product card: petal image area (photo or calm gradient + icon),
/// golden rating, price with optional strikethrough, add-to-cart button.
class SukoonProductCard extends StatelessWidget {
  const SukoonProductCard({
    super.key,
    required this.title,
    required this.priceLabel,
    this.oldPriceLabel,
    this.rating,
    this.ratingCount,
    this.image,
    this.icon = Icons.shopping_bag_rounded,
    this.badgeLabel,
    this.onTap,
    this.onAdd,
    this.addLabel = 'أضف إلى السلة',
  });

  /// Product name (up to two lines).
  final String title;

  /// Formatted price — formatting is yours.
  final String priceLabel;

  /// Pre-discount price, shown struck through.
  final String? oldPriceLabel;

  /// Star rating 0..5 (hidden when null).
  final double? rating;

  /// Number of ratings shown next to the stars.
  final int? ratingCount;

  /// Product photo; a gradient + [icon] placeholder is used when null.
  final ImageProvider? image;

  /// Placeholder icon when [image] is null.
  final IconData icon;

  /// Corner badge, e.g. `خصم ٢٠٪` or `جديد`.
  final String? badgeLabel;

  /// Card tap handler (open details).
  final VoidCallback? onTap;

  /// Add-to-cart handler (button hidden when null).
  final VoidCallback? onAdd;

  /// Semantics label for the add button.
  final String addLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Widget card = Container(
      decoration: ShapeDecoration(
        color: scheme.surfaceContainerLow,
        shape: SukoonPetalBorder(
          radius: SukoonRadius.lg,
          seedRadius: SukoonRadius.xs,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AspectRatio(
            aspectRatio: 1.18,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                if (image != null)
                  Image(image: image!, fit: BoxFit.cover)
                else
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.topStart,
                        end: AlignmentDirectional.bottomEnd,
                        colors: <Color>[
                          scheme.primaryContainer,
                          scheme.tertiaryContainer.withValues(alpha: 0.8),
                        ],
                      ),
                    ),
                    child: Icon(
                      icon,
                      size: 58,
                      color: scheme.primary.withValues(alpha: 0.65),
                    ),
                  ),
                if (badgeLabel != null)
                  PositionedDirectional(
                    top: SukoonSpacing.sm,
                    start: SukoonSpacing.sm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.tertiary,
                        borderRadius: BorderRadius.circular(SukoonRadius.pill),
                      ),
                      child: Text(
                        badgeLabel!,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: scheme.onTertiary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(SukoonSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
                if (rating != null) ...<Widget>[
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: SukoonRatingStars(value: rating!, size: 16),
                        ),
                      ),
                      if (ratingCount != null) ...<Widget>[
                        const SizedBox(width: 4),
                        Text(
                          '($ratingCount)',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
                const SizedBox(height: SukoonSpacing.sm),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        children: <Widget>[
                          Text(
                            priceLabel,
                            style: context.textTheme.titleMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (oldPriceLabel != null)
                            Text(
                              oldPriceLabel!,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (onAdd != null)
                      Semantics(
                        button: true,
                        label: '$addLabel: $title',
                        child: SukoonPressable(
                          onTap: onAdd,
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: ShapeDecoration(
                              color: scheme.primary,
                              shape: const SukoonPetalBorder(
                                radius: 18,
                                seedRadius: 7,
                              ),
                            ),
                            child: Icon(
                              Icons.add_shopping_cart_rounded,
                              color: scheme.onPrimary,
                              size: 21,
                            ),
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
    );
    if (onTap == null) return card;
    return Semantics(
      button: true,
      label: '$title، $priceLabel',
      child: SukoonPressable(onTap: onTap, child: card),
    );
  }
}

/// Compact quantity stepper for cart rows and product pages, with a
/// Seed Bloom number swap.
class SukoonQuantityStepper extends StatelessWidget {
  const SukoonQuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 99,
    this.decreaseLabel = 'تقليل الكمية',
    this.increaseLabel = 'زيادة الكمية',
  });

  /// Current quantity.
  final int value;

  /// Called with the new quantity (already clamped to [min]..[max]).
  final ValueChanged<int> onChanged;

  /// Minimum quantity.
  final int min;

  /// Maximum quantity.
  final int max;

  /// Semantics label for the minus button.
  final String decreaseLabel;

  /// Semantics label for the plus button.
  final String increaseLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    Widget stepButton({
      required IconData icon,
      required String label,
      required bool enabled,
      required int delta,
    }) {
      return Semantics(
        button: true,
        label: label,
        child: SukoonPressable(
          onTap: enabled
              ? () {
                  HapticFeedback.selectionClick();
                  onChanged((value + delta).clamp(min, max));
                }
              : null,
          haptics: false,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: enabled
                  ? scheme.primaryContainer
                  : scheme.surfaceContainer,
            ),
            child: Icon(
              icon,
              size: 19,
              color: enabled
                  ? scheme.onPrimaryContainer
                  : scheme.onSurfaceVariant.withValues(alpha: 0.45),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(SukoonRadius.pill),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          stepButton(
            icon: Icons.remove_rounded,
            label: decreaseLabel,
            enabled: value > min,
            delta: -1,
          ),
          SizedBox(
            width: 38,
            child: Semantics(
              label: 'الكمية $value',
              child: AnimatedSwitcher(
                duration: reduce ? Duration.zero : SukoonMotion.bloom,
                switchInCurve: SukoonMotion.bloomCurve,
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return ScaleTransition(
                    scale: animation,
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: Text(
                  '$value',
                  key: ValueKey<int>(value),
                  textAlign: TextAlign.center,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
          stepButton(
            icon: Icons.add_rounded,
            label: increaseLabel,
            enabled: value < max,
            delta: 1,
          ),
        ],
      ),
    );
  }
}

/// Price breakdown card: subtotal, delivery, optional discount and a
/// bold total, on a stone petal surface.
class SukoonCheckoutSummary extends StatelessWidget {
  const SukoonCheckoutSummary({
    super.key,
    required this.totalValue,
    this.subtotalValue,
    this.deliveryValue,
    this.discountValue,
    this.subtotalLabel = 'المجموع الفرعي',
    this.deliveryLabel = 'التوصيل',
    this.discountLabel = 'الخصم',
    this.totalLabel = 'الإجمالي',
    this.note,
  });

  /// Formatted grand total (required).
  final String totalValue;

  /// Formatted subtotal (row hidden when null).
  final String? subtotalValue;

  /// Formatted delivery fee, e.g. `مجاني` (row hidden when null).
  final String? deliveryValue;

  /// Formatted discount (row hidden when null).
  final String? discountValue;

  /// Subtotal row label.
  final String subtotalLabel;

  /// Delivery row label.
  final String deliveryLabel;

  /// Discount row label.
  final String discountLabel;

  /// Total row label.
  final String totalLabel;

  /// Optional small print under the total.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    Widget row(String label, String value, {bool discount = false}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: SukoonSpacing.xs),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            Text(
              value,
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: discount ? scheme.primary : scheme.onSurface,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.md),
      decoration: ShapeDecoration(
        color: scheme.surfaceContainerLow,
        shape: SukoonPetalBorder(
          radius: SukoonRadius.lg,
          seedRadius: SukoonRadius.xs,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (subtotalValue != null) row(subtotalLabel, subtotalValue!),
          if (deliveryValue != null) row(deliveryLabel, deliveryValue!),
          if (discountValue != null)
            row(discountLabel, discountValue!, discount: true),
          if (subtotalValue != null ||
              deliveryValue != null ||
              discountValue != null) ...<Widget>[
            const Divider(height: SukoonSpacing.lg),
          ],
          Row(
            children: <Widget>[
              Expanded(
                child: Row(
                  children: <Widget>[
                    const SukoonSeedDot(),
                    const SizedBox(width: SukoonSpacing.xs),
                    Text(
                      totalLabel,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                totalValue,
                style: context.textTheme.titleLarge?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          if (note != null) ...<Widget>[
            const SizedBox(height: SukoonSpacing.xs),
            Text(
              note!,
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One line in [SukoonCartSheet].
class SukoonCartItem {
  const SukoonCartItem({
    required this.id,
    required this.title,
    required this.priceLabel,
    this.quantity = 1,
    this.subtitle,
    this.image,
    this.icon = Icons.shopping_bag_rounded,
  });

  /// Stable identifier handed back through the callbacks.
  final String id;

  /// Product name.
  final String title;

  /// Formatted unit (or line) price.
  final String priceLabel;

  /// Quantity in the cart.
  final int quantity;

  /// Variant / size line.
  final String? subtitle;

  /// Product photo; gradient + [icon] placeholder when null.
  final ImageProvider? image;

  /// Placeholder icon when [image] is null.
  final IconData icon;
}

/// Cart sheet content: item rows with quantity steppers, checkout
/// summary and a checkout CTA. Present it with [showSukoonCartSheet]
/// or drop it into any sheet / page.
class SukoonCartSheet extends StatelessWidget {
  const SukoonCartSheet({
    super.key,
    required this.items,
    required this.totalValue,
    this.subtotalValue,
    this.deliveryValue,
    this.discountValue,
    this.onQuantityChanged,
    this.onRemove,
    this.onCheckout,
    this.title = 'سلة التسوق',
    this.emptyLabel = 'سلتك فارغة بعد',
    this.checkoutLabel = 'إتمام الشراء',
    this.removeLabel = 'حذف من السلة',
  });

  /// Cart lines.
  final List<SukoonCartItem> items;

  /// Formatted grand total.
  final String totalValue;

  /// Formatted subtotal (summary row hidden when null).
  final String? subtotalValue;

  /// Formatted delivery fee (summary row hidden when null).
  final String? deliveryValue;

  /// Formatted discount (summary row hidden when null).
  final String? discountValue;

  /// Called with the item and its new quantity.
  final void Function(SukoonCartItem item, int quantity)? onQuantityChanged;

  /// Called when an item's remove button is tapped (hidden when null).
  final ValueChanged<SukoonCartItem>? onRemove;

  /// Checkout CTA handler.
  final VoidCallback? onCheckout;

  /// Sheet headline.
  final String title;

  /// Message shown when [items] is empty.
  final String emptyLabel;

  /// Checkout button label.
  final String checkoutLabel;

  /// Semantics label for remove buttons.
  final String removeLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            const SukoonSeedDot(size: 10),
            const SizedBox(width: SukoonSpacing.xs),
            Expanded(
              child: Text(
                title,
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (items.isNotEmpty)
              Text(
                '${items.fold<int>(0, (int sum, SukoonCartItem i) => sum + i.quantity)} منتج',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        const SizedBox(height: SukoonSpacing.md),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: SukoonSpacing.xxl),
            child: Column(
              children: <Widget>[
                Icon(
                  Icons.shopping_basket_outlined,
                  size: 52,
                  color: scheme.outline,
                ),
                const SizedBox(height: SukoonSpacing.sm),
                Text(
                  emptyLabel,
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          )
        else ...<Widget>[
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.42,
            ),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: items.length,
              separatorBuilder: (BuildContext context, int i) =>
                  const Divider(height: SukoonSpacing.lg),
              itemBuilder: (BuildContext context, int i) {
                final SukoonCartItem item = items[i];
                return Row(
                  children: <Widget>[
                    Container(
                      width: 58,
                      height: 58,
                      decoration: ShapeDecoration(
                        gradient: item.image == null
                            ? LinearGradient(
                                begin: AlignmentDirectional.topStart,
                                end: AlignmentDirectional.bottomEnd,
                                colors: <Color>[
                                  scheme.primaryContainer,
                                  scheme.tertiaryContainer.withValues(
                                    alpha: 0.8,
                                  ),
                                ],
                              )
                            : null,
                        image: item.image == null
                            ? null
                            : DecorationImage(
                                image: item.image!,
                                fit: BoxFit.cover,
                              ),
                        shape: const SukoonPetalBorder(
                          radius: 20,
                          seedRadius: 8,
                        ),
                      ),
                      child: item.image == null
                          ? Icon(
                              item.icon,
                              color: scheme.primary.withValues(alpha: 0.7),
                            )
                          : null,
                    ),
                    const SizedBox(width: SukoonSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (item.subtitle != null)
                            Text(
                              item.subtitle!,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          Text(
                            item.priceLabel,
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (onQuantityChanged != null)
                      SukoonQuantityStepper(
                        value: item.quantity,
                        onChanged: (int q) => onQuantityChanged!(item, q),
                      ),
                    if (onRemove != null)
                      IconButton(
                        tooltip: '$removeLabel: ${item.title}',
                        onPressed: () => onRemove!(item),
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: scheme.error,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          SukoonCheckoutSummary(
            totalValue: totalValue,
            subtotalValue: subtotalValue,
            deliveryValue: deliveryValue,
            discountValue: discountValue,
          ),
          const SizedBox(height: SukoonSpacing.md),
          SizedBox(
            height: 56,
            child: FilledButton.icon(
              onPressed: onCheckout,
              icon: const Icon(Icons.lock_rounded, size: 20),
              label: Text(checkoutLabel),
            ),
          ),
        ],
      ],
    );
  }
}

/// Shows [SukoonCartSheet] in a Sukoon modal bottom sheet (petal shape,
/// drag handle, safe padding).
Future<void> showSukoonCartSheet(
  BuildContext context, {
  required List<SukoonCartItem> items,
  required String totalValue,
  String? subtotalValue,
  String? deliveryValue,
  String? discountValue,
  void Function(SukoonCartItem item, int quantity)? onQuantityChanged,
  ValueChanged<SukoonCartItem>? onRemove,
  VoidCallback? onCheckout,
  String title = 'سلة التسوق',
  String checkoutLabel = 'إتمام الشراء',
}) {
  return SukoonSheets.show<void>(
    context,
    builder: (BuildContext context) => SukoonCartSheet(
      items: items,
      totalValue: totalValue,
      subtotalValue: subtotalValue,
      deliveryValue: deliveryValue,
      discountValue: discountValue,
      onQuantityChanged: onQuantityChanged,
      onRemove: onRemove,
      onCheckout: onCheckout,
      title: title,
      checkoutLabel: checkoutLabel,
    ),
  );
}
