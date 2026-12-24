// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 social — stories tray + full-screen viewer with progress
// bars and tap zones, nested comments thread with composer, and a
// profile header with cover, stats and follow-button states.
// قصص مع عارض كامل، تعليقات متداخلة، وهيدر بروفايل مع متابعة.

import 'package:flutter/widgets.dart';

import '../../../filled_button.dart';
import '../../../icons.dart';
import '../../../input_decorator.dart';
import '../../../progress_indicator.dart';
import '../../../text_field.dart';
import '../../../theme.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';
import '../sukoon_life_common.dart';
import '../../../color_scheme.dart';
import '../../../input_border.dart';
import 'sukoon_social_feed.dart';

/// One story frame. إطار قصة واحد.
@immutable
class SukoonSocialStoryFrame {
  const SukoonSocialStoryFrame({
    this.image,
    this.seed = 0,
    this.caption,
    this.duration = const Duration(seconds: 5),
  });

  final ImageProvider? image;
  final int seed;
  final String? caption;
  final Duration duration;
}

/// A person's story bundle. قصص شخص واحد.
@immutable
class SukoonSocialStoryItem {
  const SukoonSocialStoryItem({
    required this.id,
    required this.author,
    required this.frames,
    this.avatarImage,
    this.seen = false,
    this.isLive = false,
    this.timeLabel,
  });

  final String id;
  final String author;
  final List<SukoonSocialStoryFrame> frames;
  final ImageProvider? avatarImage;
  final bool seen;
  final bool isLive;
  final String? timeLabel;
}

/// Stories tray: gradient-ring avatars, live + add-story entries.
/// شريط القصص بحلقات متدرجة.
class SukoonSocialStoriesTray extends StatelessWidget {
  const SukoonSocialStoriesTray({
    super.key,
    required this.stories,
    this.onOpenStory,
    this.onAddStory,
    this.myName = 'قصتي',
  });

  final List<SukoonSocialStoryItem> stories;
  final ValueChanged<int>? onOpenStory;
  final VoidCallback? onAddStory;
  final String myName;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool dark = scheme.brightness == Brightness.dark;
    final Color seed = dark ? SukoonColors.darkSeed : SukoonColors.lightSeed;
    Widget label(String text, {bool bold = false}) => SizedBox(
      width: 72,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: theme.textTheme.labelSmall?.copyWith(
          color: scheme.onSurface,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
        ),
      ),
    );
    return SizedBox(
      height: 104,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: SukoonSpacing.md,
        ),
        itemCount: stories.length + (onAddStory == null ? 0 : 1),
        separatorBuilder: (_, _) => const SizedBox(width: SukoonSpacing.sm),
        itemBuilder: (BuildContext context, int i) {
          if (onAddStory != null && i == 0) {
            return Semantics(
              button: true,
              label: 'إضافة قصة جديدة',
              child: GestureDetector(
                onTap: onAddStory,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Stack(
                      children: <Widget>[
                        SukoonLifeAvatar(name: myName, size: 62),
                        PositionedDirectional(
                          bottom: 0,
                          end: 0,
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: scheme.surface,
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              Icons.add_rounded,
                              size: 14,
                              color: scheme.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    label(myName),
                  ],
                ),
              ),
            );
          }
          final int index = onAddStory == null ? i : i - 1;
          final SukoonSocialStoryItem story = stories[index];
          return Semantics(
            button: true,
            label:
                'قصة ${story.author}${story.seen ? '، شوهدت' : ''}${story.isLive ? '، بث مباشر' : ''}',
            child: GestureDetector(
              onTap: onOpenStory == null ? null : () => onOpenStory!(index),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsetsDirectional.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: story.seen
                              ? null
                              : LinearGradient(
                                  begin: AlignmentDirectional.topStart,
                                  end: AlignmentDirectional.bottomEnd,
                                  colors: <Color>[seed, scheme.primary],
                                ),
                          color: story.seen
                              ? scheme.surfaceContainerHighest
                              : null,
                        ),
                        child: Container(
                          padding: const EdgeInsetsDirectional.all(2),
                          decoration: BoxDecoration(
                            color: scheme.surface,
                            shape: BoxShape.circle,
                          ),
                          child: SukoonLifeAvatar(
                            name: story.author,
                            image: story.avatarImage,
                            size: 56,
                          ),
                        ),
                      ),
                      if (story.isLive)
                        const PositionedDirectional(
                          bottom: -4,
                          start: 0,
                          end: 0,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: SukoonSocialLiveBadge(label: 'مباشر'),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  label(story.author, bold: !story.seen),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Full-screen story viewer: segmented progress bars, tap zones
/// (next/previous), hold-to-pause, reply field. عارض قصص كامل الشاشة.
class SukoonSocialStoryViewer extends StatefulWidget {
  const SukoonSocialStoryViewer({
    super.key,
    required this.stories,
    this.initialStory = 0,
    this.onClose,
    this.onReply,
    this.onLike,
  });

  final List<SukoonSocialStoryItem> stories;
  final int initialStory;
  final VoidCallback? onClose;
  final void Function(SukoonSocialStoryItem story, String text)? onReply;
  final ValueChanged<SukoonSocialStoryItem>? onLike;

  @override
  State<SukoonSocialStoryViewer> createState() =>
      _SukoonSocialStoryViewerState();
}

class _SukoonSocialStoryViewerState extends State<SukoonSocialStoryViewer>
    with SingleTickerProviderStateMixin {
  late int _storyIndex;
  int _frameIndex = 0;
  late final AnimationController _progress;
  final TextEditingController _replyController = TextEditingController();
  bool _liked = false;

  SukoonSocialStoryItem get _story => widget.stories[_storyIndex];
  SukoonSocialStoryFrame get _frame => _story.frames[_frameIndex];

  @override
  void initState() {
    super.initState();
    _storyIndex = widget.initialStory.clamp(0, widget.stories.length - 1);
    _progress = AnimationController(vsync: this, duration: _frame.duration)
      ..addStatusListener((AnimationStatus status) {
        if (status == AnimationStatus.completed) {
          _next();
        }
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _restart();
  }

  void _restart() {
    _progress
      ..duration = _frame.duration
      ..reset();
    if (MediaQuery.disableAnimationsOf(context)) {
      // Reduced motion: no auto-advance; user taps through manually.
      _progress.value = 0;
    } else {
      _progress.forward();
    }
  }

  void _next() {
    if (_frameIndex < _story.frames.length - 1) {
      setState(() => _frameIndex += 1);
      _restart();
    } else if (_storyIndex < widget.stories.length - 1) {
      setState(() {
        _storyIndex += 1;
        _frameIndex = 0;
        _liked = false;
      });
      _restart();
    } else {
      widget.onClose?.call();
    }
  }

  void _previous() {
    if (_frameIndex > 0) {
      setState(() => _frameIndex -= 1);
    } else if (_storyIndex > 0) {
      setState(() {
        _storyIndex -= 1;
        _frameIndex = widget.stories[_storyIndex].frames.length - 1;
      });
    }
    _restart();
  }

  @override
  void dispose() {
    _progress.dispose();
    _replyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      label:
          'قصة ${_story.author}، إطار ${SukoonLifeFormat.digits(_frameIndex + 1)} من ${SukoonLifeFormat.digits(_story.frames.length)}',
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          SukoonLifeThumb(
            image: _frame.image,
            icon: Icons.photo_camera_rounded,
            seed: _frame.seed,
            radius: 0,
            semanticLabel: _frame.caption ?? 'قصة ${_story.author}',
          ),
          // Readability scrim top + bottom.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  scheme.scrim.withValues(alpha: 0.45),
                  scheme.scrim.withValues(alpha: 0),
                  scheme.scrim.withValues(alpha: 0),
                  scheme.scrim.withValues(alpha: 0.5),
                ],
                stops: const <double>[0, 0.25, 0.7, 1],
              ),
            ),
          ),
          // Tap zones + hold to pause (below the chrome).
          Row(
            children: <Widget>[
              Expanded(
                flex: 1,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: rtl ? _next : _previous,
                  onLongPressStart: (_) => _progress.stop(),
                  onLongPressEnd: (_) {
                    if (!MediaQuery.disableAnimationsOf(context)) {
                      _progress.forward();
                    }
                  },
                ),
              ),
              Expanded(
                flex: 2,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: rtl ? _previous : _next,
                  onLongPressStart: (_) => _progress.stop(),
                  onLongPressEnd: (_) {
                    if (!MediaQuery.disableAnimationsOf(context)) {
                      _progress.forward();
                    }
                  },
                ),
              ),
            ],
          ),
          SafeArea(
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    SukoonSpacing.sm,
                    SukoonSpacing.sm,
                    SukoonSpacing.sm,
                    0,
                  ),
                  child: Row(
                    children: <Widget>[
                      for (
                        int i = 0;
                        i < _story.frames.length;
                        i++
                      ) ...<Widget>[
                        if (i > 0) const SizedBox(width: 5),
                        Expanded(
                          child: AnimatedBuilder(
                            animation: _progress,
                            builder: (BuildContext context, Widget? child) {
                              final double value = i < _frameIndex
                                  ? 1
                                  : i == _frameIndex
                                  ? _progress.value
                                  : 0;
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: value,
                                  minHeight: 3.5,
                                  backgroundColor: scheme.surface.withValues(
                                    alpha: 0.35,
                                  ),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    scheme.surface,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.all(SukoonSpacing.md),
                  child: Row(
                    children: <Widget>[
                      SukoonLifeAvatar(
                        name: _story.author,
                        image: _story.avatarImage,
                        size: 40,
                      ),
                      const SizedBox(width: SukoonSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              _story.author,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: scheme.surface,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (_story.timeLabel != null)
                              Text(
                                _story.timeLabel!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.surface.withValues(alpha: 0.8),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (_story.isLive) const SukoonSocialLiveBadge(),
                      Semantics(
                        button: true,
                        label: 'إغلاق القصة',
                        child: GestureDetector(
                          onTap: widget.onClose,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.all(6),
                            child: Icon(
                              Icons.close_rounded,
                              color: scheme.surface,
                              size: 26,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (_frame.caption != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: SukoonSpacing.lg,
                    ),
                    child: Text(
                      _frame.caption!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.surface,
                        fontWeight: FontWeight.w700,
                        shadows: <Shadow>[
                          Shadow(
                            color: scheme.scrim.withValues(alpha: 0.6),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsetsDirectional.all(SukoonSpacing.md),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          controller: _replyController,
                          style: TextStyle(color: scheme.surface),
                          decoration: InputDecoration(
                            hintText: 'رد على ${_story.author}…',
                            hintStyle: TextStyle(
                              color: scheme.surface.withValues(alpha: 0.75),
                            ),
                            filled: true,
                            fillColor: scheme.scrim.withValues(alpha: 0.35),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(99),
                              borderSide: BorderSide(
                                color: scheme.surface.withValues(alpha: 0.5),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(99),
                              borderSide: BorderSide(
                                color: scheme.surface.withValues(alpha: 0.5),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(99),
                              borderSide: BorderSide(color: scheme.surface),
                            ),
                            contentPadding:
                                const EdgeInsetsDirectional.symmetric(
                                  horizontal: SukoonSpacing.md,
                                  vertical: SukoonSpacing.sm,
                                ),
                          ),
                          onSubmitted: (String text) {
                            if (text.trim().isEmpty) {
                              return;
                            }
                            widget.onReply?.call(_story, text.trim());
                            _replyController.clear();
                          },
                        ),
                      ),
                      const SizedBox(width: SukoonSpacing.sm),
                      SukoonSocialLikeBurst(
                        liked: _liked,
                        size: 28,
                        semanticLabel: 'إعجاب بقصة ${_story.author}',
                        onTap: () {
                          setState(() => _liked = !_liked);
                          if (_liked) {
                            widget.onLike?.call(_story);
                          }
                        },
                      ),
                    ],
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

/// A comment, optionally with nested replies. تعليق مع ردود متداخلة.
@immutable
class SukoonSocialComment {
  const SukoonSocialComment({
    required this.id,
    required this.author,
    required this.text,
    this.timeLabel,
    this.likeCount = 0,
    this.liked = false,
    this.verified = false,
    this.replies = const <SukoonSocialComment>[],
  });

  final String id;
  final String author;
  final String text;
  final String? timeLabel;
  final int likeCount;
  final bool liked;
  final bool verified;
  final List<SukoonSocialComment> replies;

  SukoonSocialComment copyWith({bool? liked, int? likeCount}) {
    return SukoonSocialComment(
      id: id,
      author: author,
      text: text,
      timeLabel: timeLabel,
      likeCount: likeCount ?? this.likeCount,
      liked: liked ?? this.liked,
      verified: verified,
      replies: replies,
    );
  }
}

/// Comments thread: nested replies, like, reply targeting, composer.
/// سلسلة تعليقات مع ردود وإعجاب وحقل كتابة.
class SukoonSocialCommentsThread extends StatefulWidget {
  const SukoonSocialCommentsThread({
    super.key,
    required this.comments,
    this.onSubmit,
    this.onLikeChanged,
    this.currentUserName = 'أنت',
    this.title = 'التعليقات',
  });

  final List<SukoonSocialComment> comments;

  /// (text, parentCommentId?) — null parent = top-level.
  /// نص التعليق ومعرّف التعليق الأب إن كان ردًا.
  final void Function(String text, String? parentId)? onSubmit;
  final void Function(SukoonSocialComment comment, bool liked)? onLikeChanged;
  final String currentUserName;
  final String title;

  @override
  State<SukoonSocialCommentsThread> createState() =>
      _SukoonSocialCommentsThreadState();
}

class _SukoonSocialCommentsThreadState
    extends State<SukoonSocialCommentsThread> {
  final TextEditingController _composer = TextEditingController();
  final Set<String> _expanded = <String>{};
  final Map<String, bool> _likedOverride = <String, bool>{};
  SukoonSocialComment? _replyTarget;

  int get _totalCount {
    int count(List<SukoonSocialComment> list) => list.fold<int>(
      0,
      (int a, SukoonSocialComment c) => a + 1 + count(c.replies),
    );
    return count(widget.comments);
  }

  @override
  void dispose() {
    _composer.dispose();
    super.dispose();
  }

  void _submit() {
    final String text = _composer.text.trim();
    if (text.isEmpty) {
      return;
    }
    widget.onSubmit?.call(text, _replyTarget?.id);
    _composer.clear();
    setState(() => _replyTarget = null);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SukoonLifeSectionTitle(
          title: widget.title,
          subtitle: '${SukoonLifeFormat.compactCount(_totalCount)} تعليق',
        ),
        const SizedBox(height: SukoonSpacing.md),
        for (final SukoonSocialComment comment in widget.comments)
          _commentTile(context, comment, depth: 0),
        if (_replyTarget != null) ...<Widget>[
          const SizedBox(height: SukoonSpacing.xs),
          Row(
            children: <Widget>[
              Icon(Icons.reply_rounded, size: 16, color: scheme.primary),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'بترد على ${_replyTarget!.author}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: 'إلغاء الرد',
                child: GestureDetector(
                  onTap: () => setState(() => _replyTarget = null),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: SukoonSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            SukoonLifeAvatar(name: widget.currentUserName, size: 38),
            const SizedBox(width: SukoonSpacing.sm),
            Expanded(
              child: TextField(
                controller: _composer,
                minLines: 1,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: _replyTarget == null
                      ? 'اكتب تعليقًا هادئًا…'
                      : 'اكتب ردك…',
                  filled: true,
                  fillColor: scheme.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: SukoonRadius.petalFixed,
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsetsDirectional.symmetric(
                    horizontal: SukoonSpacing.md,
                    vertical: SukoonSpacing.sm,
                  ),
                ),
                onSubmitted: (_) => _submit(),
              ),
            ),
            const SizedBox(width: SukoonSpacing.xs),
            Semantics(
              button: true,
              label: 'إرسال التعليق',
              child: GestureDetector(
                onTap: _submit,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.send_rounded,
                    size: 20,
                    color: scheme.onPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _commentTile(
    BuildContext context,
    SukoonSocialComment comment, {
    required int depth,
  }) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool liked = _likedOverride[comment.id] ?? comment.liked;
    final int likes =
        comment.likeCount + (liked == comment.liked ? 0 : (liked ? 1 : -1));
    final bool expanded = _expanded.contains(comment.id);
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: depth == 0 ? 0 : SukoonSpacing.xl,
        bottom: SukoonSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SukoonLifeAvatar(
                name: comment.author,
                size: depth == 0 ? 38 : 32,
              ),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: SukoonSpacing.sm,
                    vertical: SukoonSpacing.xs,
                  ),
                  decoration: ShapeDecoration(
                    color: scheme.surfaceContainerLow,
                    shape: const SukoonPetalBorder(
                      radius: SukoonRadius.md,
                      seedRadius: 8,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              comment.author,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurface,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (comment.verified) ...<Widget>[
                            const SizedBox(width: 4),
                            const SukoonSocialVerifiedBadge(size: 14),
                          ],
                          if (comment.timeLabel != null) ...<Widget>[
                            const SizedBox(width: 6),
                            Text(
                              comment.timeLabel!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        comment.text,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurface,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: (depth == 0 ? 38 : 32) + SukoonSpacing.sm,
              top: 4,
            ),
            child: Row(
              children: <Widget>[
                Semantics(
                  button: true,
                  selected: liked,
                  label: 'إعجاب بتعليق ${comment.author}',
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _likedOverride[comment.id] = !liked);
                      widget.onLikeChanged?.call(comment, !liked);
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          liked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 16,
                          color: liked ? scheme.error : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          SukoonLifeFormat.compactCount(likes),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: liked
                                ? scheme.error
                                : scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: SukoonSpacing.md),
                Semantics(
                  button: true,
                  label: 'الرد على ${comment.author}',
                  child: GestureDetector(
                    onTap: () => setState(() => _replyTarget = comment),
                    child: Text(
                      'رد',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                if (comment.replies.isNotEmpty) ...<Widget>[
                  const SizedBox(width: SukoonSpacing.md),
                  Semantics(
                    button: true,
                    label: expanded
                        ? 'إخفاء الردود'
                        : 'عرض ${SukoonLifeFormat.digits(comment.replies.length)} رد',
                    child: GestureDetector(
                      onTap: () => setState(() {
                        if (expanded) {
                          _expanded.remove(comment.id);
                        } else {
                          _expanded.add(comment.id);
                        }
                      }),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Container(
                            width: 22,
                            height: 1.6,
                            color: scheme.outline,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            expanded
                                ? 'إخفاء الردود'
                                : 'عرض ${SukoonLifeFormat.digits(comment.replies.length)} رد',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (expanded)
            for (final SukoonSocialComment reply in comment.replies)
              _commentTile(context, reply, depth: depth + 1),
        ],
      ),
    );
  }
}

/// Follow relationship state. حالة علاقة المتابعة.
enum SukoonSocialFollowState {
  notFollowing('متابعة'),
  following('تتابعه'),
  requested('تم إرسال الطلب'),
  mutual('تتابعان بعضكما');

  const SukoonSocialFollowState(this.label);

  final String label;
}

/// Follow button with state morphing. زر متابعة متحوّل الحالات.
class SukoonSocialFollowButton extends StatelessWidget {
  const SukoonSocialFollowButton({
    super.key,
    required this.state,
    required this.onPressed,
    this.expanded = false,
  });

  final SukoonSocialFollowState state;
  final VoidCallback? onPressed;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final bool active =
        state == SukoonSocialFollowState.following ||
        state == SukoonSocialFollowState.mutual;
    final Widget button = switch (state) {
      SukoonSocialFollowState.notFollowing => FilledButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.person_add_alt_rounded, size: 18),
        label: Text(state.label),
      ),
      SukoonSocialFollowState.requested => FilledButton.tonalIcon(
        onPressed: onPressed,
        icon: const Icon(Icons.hourglass_top_rounded, size: 18),
        label: Text(state.label),
      ),
      _ => FilledButton.tonalIcon(
        onPressed: onPressed,
        icon: Icon(
          active ? Icons.check_rounded : Icons.person_add_alt_rounded,
          size: 18,
        ),
        label: Text(state.label),
      ),
    };
    return Semantics(
      button: true,
      selected: active,
      label: state.label,
      child: expanded
          ? SizedBox(width: double.infinity, child: button)
          : button,
    );
  }
}

/// A social profile. ملف شخصي اجتماعي.
@immutable
class SukoonSocialProfile {
  const SukoonSocialProfile({
    required this.name,
    this.handle,
    this.bio,
    this.verified = false,
    this.avatarImage,
    this.coverImage,
    this.coverSeed = 1,
    this.postCount = 0,
    this.followerCount = 0,
    this.followingCount = 0,
    this.followState = SukoonSocialFollowState.notFollowing,
    this.isOwnProfile = false,
    this.highlights = const <String>[],
  });

  final String name;
  final String? handle;
  final String? bio;
  final bool verified;
  final ImageProvider? avatarImage;
  final ImageProvider? coverImage;
  final int coverSeed;
  final int postCount;
  final int followerCount;
  final int followingCount;
  final SukoonSocialFollowState followState;
  final bool isOwnProfile;

  /// Story-highlight labels. عناوين القصص المميزة.
  final List<String> highlights;
}

/// Profile header: cover, avatar, stats, follow/message actions,
/// highlights rail. هيدر بروفايل: غلاف وإحصائيات وأزرار متابعة.
class SukoonSocialProfileHeader extends StatefulWidget {
  const SukoonSocialProfileHeader({
    super.key,
    required this.profile,
    this.onFollowChanged,
    this.onMessage,
    this.onEditProfile,
    this.onStatTap,
    this.onHighlightTap,
  });

  final SukoonSocialProfile profile;
  final ValueChanged<SukoonSocialFollowState>? onFollowChanged;
  final VoidCallback? onMessage;
  final VoidCallback? onEditProfile;

  /// 'posts' | 'followers' | 'following'. نوع الإحصائية المضغوطة.
  final ValueChanged<String>? onStatTap;
  final ValueChanged<int>? onHighlightTap;

  @override
  State<SukoonSocialProfileHeader> createState() =>
      _SukoonSocialProfileHeaderState();
}

class _SukoonSocialProfileHeaderState extends State<SukoonSocialProfileHeader> {
  late SukoonSocialFollowState _state;
  late int _followers;

  @override
  void initState() {
    super.initState();
    _state = widget.profile.followState;
    _followers = widget.profile.followerCount;
  }

  void _toggleFollow() {
    setState(() {
      switch (_state) {
        case SukoonSocialFollowState.notFollowing:
          _state = SukoonSocialFollowState.following;
          _followers += 1;
        case SukoonSocialFollowState.following:
        case SukoonSocialFollowState.mutual:
          _state = SukoonSocialFollowState.notFollowing;
          _followers -= 1;
        case SukoonSocialFollowState.requested:
          _state = SukoonSocialFollowState.notFollowing;
      }
    });
    widget.onFollowChanged?.call(_state);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonSocialProfile profile = widget.profile;
    Widget stat(String key, int value, String label) {
      return Semantics(
        button: widget.onStatTap != null,
        label: '$label ${SukoonLifeFormat.compactCount(value)}',
        child: GestureDetector(
          onTap: widget.onStatTap == null ? null : () => widget.onStatTap!(key),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                SukoonLifeFormat.compactCount(value),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            AspectRatio(
              aspectRatio: 2.6,
              child: SukoonLifeThumb(
                image: profile.coverImage,
                icon: Icons.landscape_rounded,
                seed: profile.coverSeed,
                radius: SukoonRadius.lg,
                semanticLabel: 'صورة غلاف ${profile.name}',
              ),
            ),
            PositionedDirectional(
              bottom: -34,
              start: SukoonSpacing.md,
              child: Container(
                padding: const EdgeInsetsDirectional.all(3),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  shape: BoxShape.circle,
                ),
                child: SukoonLifeAvatar(
                  name: profile.name,
                  image: profile.avatarImage,
                  size: 78,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 42),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: SukoonSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      profile.name,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (profile.verified) ...<Widget>[
                    const SizedBox(width: 5),
                    const SukoonSocialVerifiedBadge(size: 19),
                  ],
                ],
              ),
              if (profile.handle != null)
                Text(
                  profile.handle!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              if (profile.bio != null) ...<Widget>[
                const SizedBox(height: SukoonSpacing.xs),
                Text(
                  profile.bio!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurface,
                    height: 1.55,
                  ),
                ),
              ],
              const SizedBox(height: SukoonSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: <Widget>[
                  stat('posts', profile.postCount, 'منشور'),
                  stat('followers', _followers, 'متابِع'),
                  stat('following', profile.followingCount, 'يُتابِع'),
                ],
              ),
              const SizedBox(height: SukoonSpacing.md),
              if (profile.isOwnProfile)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    onPressed: widget.onEditProfile,
                    icon: const Icon(Icons.edit_rounded, size: 18),
                    label: const Text('تعديل الملف الشخصي'),
                  ),
                )
              else
                Row(
                  children: <Widget>[
                    Expanded(
                      child: SukoonSocialFollowButton(
                        state: _state,
                        expanded: true,
                        onPressed: _toggleFollow,
                      ),
                    ),
                    if (widget.onMessage != null) ...<Widget>[
                      const SizedBox(width: SukoonSpacing.sm),
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: widget.onMessage,
                          icon: const Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 18,
                          ),
                          label: const Text('مراسلة'),
                        ),
                      ),
                    ],
                  ],
                ),
              if (profile.highlights.isNotEmpty) ...<Widget>[
                const SizedBox(height: SukoonSpacing.lg),
                SizedBox(
                  height: 88,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: profile.highlights.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: SukoonSpacing.md),
                    itemBuilder: (BuildContext context, int i) {
                      return Semantics(
                        button: true,
                        label: 'قصة مميزة: ${profile.highlights[i]}',
                        child: GestureDetector(
                          onTap: widget.onHighlightTap == null
                              ? null
                              : () => widget.onHighlightTap!(i),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              SukoonLifeThumb(
                                width: 58,
                                height: 58,
                                icon: Icons.auto_awesome_rounded,
                                seed: i,
                                radius: SukoonRadius.pill,
                              ),
                              const SizedBox(height: 5),
                              SizedBox(
                                width: 66,
                                child: Text(
                                  profile.highlights[i],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Simulated social content. محتوى اجتماعي تجريبي.
abstract final class SukoonSocialStorySamples {
  static const List<SukoonSocialStoryItem> stories = <SukoonSocialStoryItem>[
    SukoonSocialStoryItem(
      id: 's1',
      author: 'مريم أحمد',
      timeLabel: 'منذ ٢٠ دقيقة',
      frames: <SukoonSocialStoryFrame>[
        SukoonSocialStoryFrame(seed: 0, caption: 'قهوة الصبح بهدوء ☕'),
        SukoonSocialStoryFrame(seed: 2, caption: 'مشي على الكورنيش'),
      ],
    ),
    SukoonSocialStoryItem(
      id: 's2',
      author: 'سكون',
      timeLabel: 'منذ ساعة',
      isLive: true,
      frames: <SukoonSocialStoryFrame>[
        SukoonSocialStoryFrame(seed: 1, caption: 'إصدار البتلة وصل 🌿'),
      ],
    ),
    SukoonSocialStoryItem(
      id: 's3',
      author: 'كريم سامي',
      timeLabel: 'منذ ٣ ساعات',
      frames: <SukoonSocialStoryFrame>[
        SukoonSocialStoryFrame(seed: 3, caption: 'تمرين اليوم خلص 💪'),
        SukoonSocialStoryFrame(seed: 0),
        SukoonSocialStoryFrame(seed: 1, caption: 'عشا خفيف'),
      ],
    ),
    SukoonSocialStoryItem(
      id: 's4',
      author: 'هبة محمود',
      seen: true,
      timeLabel: 'منذ ٦ ساعات',
      frames: <SukoonSocialStoryFrame>[SukoonSocialStoryFrame(seed: 2)],
    ),
  ];

  static const List<SukoonSocialComment> comments = <SukoonSocialComment>[
    SukoonSocialComment(
      id: 'c1',
      author: 'نور الدين',
      text: 'التصميم ده فعلًا هادي ومريح للعين، برافو 👏',
      timeLabel: 'منذ ساعة',
      likeCount: 128,
      verified: true,
      replies: <SukoonSocialComment>[
        SukoonSocialComment(
          id: 'c1-r1',
          author: 'سكون',
          text: 'شكرًا يا نور، رأيك يهمنا جدًا 🌿',
          timeLabel: 'منذ ٥٠ دقيقة',
          likeCount: 45,
          verified: true,
        ),
        SukoonSocialComment(
          id: 'c1-r2',
          author: 'هبة محمود',
          text: 'متفقة معاك تمامًا',
          timeLabel: 'منذ ٤٠ دقيقة',
          likeCount: 12,
        ),
      ],
    ),
    SukoonSocialComment(
      id: 'c2',
      author: 'كريم سامي',
      text: 'إمتى الإصدار الجاي؟ مستني أجرب وضع الليل الجديد',
      timeLabel: 'منذ ساعتين',
      likeCount: 34,
    ),
  ];

  static const SukoonSocialProfile profile = SukoonSocialProfile(
    name: 'سكون',
    handle: '@sukoon',
    bio: 'نظام تصميم هادئ لتطبيقات أندرويد 🌿 بتلات وبذرة ذهبية وحركة ناعمة.',
    verified: true,
    postCount: 248,
    followerCount: 128400,
    followingCount: 312,
    highlights: <String>['الإصدارات', 'كواليس', 'نصائح', 'المجتمع'],
  );
}
