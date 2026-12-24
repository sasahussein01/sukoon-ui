// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 social — feed post card with an animated seed-burst like,
// reactions picker, share sheet v2 grid, painted verified badge and a
// pulsing live badge. Arabic RTL first, reduced-motion aware.
// بطاقة منشور مع انفجار إعجاب، منتقي تفاعلات، مشاركة وشارات.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../bottom_sheet.dart';
import '../../../icons.dart';
import '../../../theme.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';
import '../sukoon_life_common.dart';
import '../../../color_scheme.dart';

/// A feed post. منشور في الخلاصة.
@immutable
class SukoonSocialPost {
  const SukoonSocialPost({
    required this.id,
    required this.author,
    required this.text,
    this.handle,
    this.timeLabel,
    this.verified = false,
    this.avatarImage,
    this.mediaImage,
    this.mediaSeed = 0,
    this.likeCount = 0,
    this.commentCount = 0,
    this.shareCount = 0,
    this.liked = false,
    this.saved = false,
    this.location,
    this.isLive = false,
    this.liveViewers = 0,
  });

  final String id;
  final String author;
  final String? handle;
  final String? timeLabel;
  final bool verified;
  final ImageProvider? avatarImage;
  final String text;
  final ImageProvider? mediaImage;

  /// Painted media when [mediaImage] is null; -1 hides media entirely.
  /// وسائط مرسومة، و-١ يخفي الوسائط.
  final int mediaSeed;
  final int likeCount;
  final int commentCount;
  final int shareCount;
  final bool liked;
  final bool saved;
  final String? location;
  final bool isLive;
  final int liveViewers;

  bool get hasMedia => mediaImage != null || mediaSeed >= 0;
}

/// Reaction kinds with Arabic labels. أنواع التفاعل.
enum SukoonSocialReaction {
  like('أعجبني', '👍'),
  love('أحببته', '❤️'),
  calm('هادئ', '🌿'),
  wow('مدهش', '😮'),
  laugh('ضحكني', '😂'),
  support('أدعمك', '🤲');

  const SukoonSocialReaction(this.label, this.emoji);

  final String label;
  final String emoji;
}

/// Painted verified badge: a petal-seal with a check. شارة توثيق مرسومة.
class SukoonSocialVerifiedBadge extends StatelessWidget {
  const SukoonSocialVerifiedBadge({super.key, this.size = 16, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'حساب موثّق',
      child: CustomPaint(
        size: Size.square(size),
        painter: SukoonSocialVerifiedPainter(
          sealColor: color ?? scheme.primary,
          checkColor: scheme.onPrimary,
        ),
      ),
    );
  }
}

/// Painter for [SukoonSocialVerifiedBadge]. رسّام شارة التوثيق.
class SukoonSocialVerifiedPainter extends CustomPainter {
  const SukoonSocialVerifiedPainter({
    required this.sealColor,
    required this.checkColor,
  });

  final Color sealColor;
  final Color checkColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    // Scalloped petal seal: 8 soft lobes around the centre.
    final Path seal = Path();
    for (int i = 0; i <= 64; i++) {
      final double angle = i / 64 * math.pi * 2;
      final double radius = r * (0.88 + 0.12 * math.cos(angle * 8));
      final Offset p =
          center + Offset(math.cos(angle), math.sin(angle)) * radius;
      if (i == 0) {
        seal.moveTo(p.dx, p.dy);
      } else {
        seal.lineTo(p.dx, p.dy);
      }
    }
    seal.close();
    canvas.drawPath(seal, Paint()..color = sealColor);
    final Paint check = Paint()
      ..color = checkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.shortestSide * 0.14
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Path tick = Path()
      ..moveTo(center.dx - r * 0.42, center.dy + r * 0.02)
      ..lineTo(center.dx - r * 0.12, center.dy + r * 0.34)
      ..lineTo(center.dx + r * 0.46, center.dy - r * 0.36);
    canvas.drawPath(tick, check);
  }

  @override
  bool shouldRepaint(SukoonSocialVerifiedPainter oldDelegate) =>
      oldDelegate.sealColor != sealColor ||
      oldDelegate.checkColor != checkColor;
}

/// Pulsing LIVE badge. شارة بث مباشر نابضة.
class SukoonSocialLiveBadge extends StatefulWidget {
  const SukoonSocialLiveBadge({super.key, this.viewers, this.label = 'مباشر'});

  final int? viewers;
  final String label;

  @override
  State<SukoonSocialLiveBadge> createState() => _SukoonSocialLiveBadgeState();
}

class _SukoonSocialLiveBadgeState extends State<SukoonSocialLiveBadge>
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
      _controller.value = 0.5;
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Semantics(
      label: widget.viewers == null
          ? 'بث مباشر الآن'
          : 'بث مباشر، ${SukoonLifeFormat.compactCount(widget.viewers!)} مشاهد',
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 9,
          vertical: 4,
        ),
        decoration: ShapeDecoration(
          color: scheme.error,
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AnimatedBuilder(
              animation: _controller,
              builder: (BuildContext context, Widget? child) {
                final double t = _controller.value;
                return Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: scheme.onError.withValues(alpha: 0.45 + 0.55 * t),
                    shape: BoxShape.circle,
                  ),
                );
              },
            ),
            const SizedBox(width: 5),
            Text(
              widget.label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onError,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (widget.viewers != null) ...<Widget>[
              const SizedBox(width: 5),
              Icon(Icons.visibility_rounded, size: 13, color: scheme.onError),
              const SizedBox(width: 2),
              Text(
                SukoonLifeFormat.compactCount(widget.viewers!),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onError,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Seed-burst like animation: a heart blooms while golden seeds scatter.
/// انفجار بذور ذهبية حول قلب الإعجاب.
class SukoonSocialLikeBurst extends StatefulWidget {
  const SukoonSocialLikeBurst({
    super.key,
    required this.liked,
    this.size = 24,
    this.onTap,
    this.semanticLabel = 'إعجاب',
  });

  final bool liked;
  final double size;
  final VoidCallback? onTap;
  final String semanticLabel;

  @override
  State<SukoonSocialLikeBurst> createState() => _SukoonSocialLikeBurstState();
}

class _SukoonSocialLikeBurstState extends State<SukoonSocialLikeBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  @override
  void didUpdateWidget(SukoonSocialLikeBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.liked && !oldWidget.liked) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1;
      } else {
        _controller.forward(from: 0);
      }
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
    final bool dark = scheme.brightness == Brightness.dark;
    final Color seed = dark ? SukoonColors.darkSeed : SukoonColors.lightSeed;
    return Semantics(
      button: true,
      selected: widget.liked,
      label: widget.semanticLabel,
      child: GestureDetector(
        onTap: widget.onTap,
        child: SizedBox(
          width: widget.size + 18,
          height: widget.size + 18,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? child) {
              final double t = _controller.value;
              final double heartScale = widget.liked
                  ? 0.6 + 0.55 * Curves.easeOutBack.transform(t.clamp(0, 1))
                  : 1;
              return Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  if (widget.liked && t > 0 && t < 1)
                    CustomPaint(
                      size: Size.square(widget.size + 18),
                      painter: _SeedBurstPainter(progress: t, color: seed),
                    ),
                  Transform.scale(
                    scale: heartScale.clamp(0.6, 1.2),
                    child: Icon(
                      widget.liked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: widget.size,
                      color: widget.liked
                          ? scheme.error
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SeedBurstPainter extends CustomPainter {
  const _SeedBurstPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double maxR = size.shortestSide / 2;
    final Paint paint = Paint();
    for (int i = 0; i < 8; i++) {
      final double angle = i / 8 * math.pi * 2 - math.pi / 2;
      final double dist = maxR * (0.35 + 0.6 * progress);
      final Offset p = center + Offset(math.cos(angle), math.sin(angle)) * dist;
      final double r = 3.2 * (1 - progress) + 0.8;
      paint.color = color.withValues(alpha: (1 - progress).clamp(0, 1));
      canvas.drawCircle(p, r, paint);
    }
    // Expanding halo ring.
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6 * (1 - progress)
      ..color = color.withValues(alpha: 0.5 * (1 - progress));
    canvas.drawCircle(center, maxR * (0.3 + 0.65 * progress), paint);
  }

  @override
  bool shouldRepaint(_SeedBurstPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

/// Reactions picker popup row (long-press the like button to reveal).
/// منتقي التفاعلات المنبثق.
class SukoonSocialReactionsPicker extends StatelessWidget {
  const SukoonSocialReactionsPicker({
    super.key,
    required this.onPick,
    this.selected,
  });

  final ValueChanged<SukoonSocialReaction> onPick;
  final SukoonSocialReaction? selected;

  /// Shows the picker anchored above [context]'s widget via a sheet.
  /// يعرض المنتقي في ورقة سفلية هادئة.
  static Future<SukoonSocialReaction?> show(BuildContext context) {
    return showModalBottomSheet<SukoonSocialReaction>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(SukoonSpacing.lg),
            child: SukoonSocialReactionsPicker(
              onPick: (SukoonSocialReaction r) =>
                  Navigator.of(sheetContext).pop(r),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: SukoonSpacing.sm,
        vertical: SukoonSpacing.xs,
      ),
      decoration: ShapeDecoration(
        color: scheme.surfaceContainerLowest,
        shape: StadiumBorder(side: BorderSide(color: scheme.outlineVariant)),
        shadows: <BoxShadow>[
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 0; i < SukoonSocialReaction.values.length; i++)
            _ReactionBubble(
              reaction: SukoonSocialReaction.values[i],
              index: i,
              selected: SukoonSocialReaction.values[i] == selected,
              reducedMotion: reduced,
              onTap: () => onPick(SukoonSocialReaction.values[i]),
            ),
        ],
      ),
    );
  }
}

class _ReactionBubble extends StatefulWidget {
  const _ReactionBubble({
    required this.reaction,
    required this.index,
    required this.selected,
    required this.reducedMotion,
    required this.onTap,
  });

  final SukoonSocialReaction reaction;
  final int index;
  final bool selected;
  final bool reducedMotion;
  final VoidCallback onTap;

  @override
  State<_ReactionBubble> createState() => _ReactionBubbleState();
}

class _ReactionBubbleState extends State<_ReactionBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SukoonMotion.bloom,
  );
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    if (widget.reducedMotion) {
      _controller.value = 1;
    } else {
      Future<void>.delayed(Duration(milliseconds: 45 * widget.index), () {
        if (mounted) {
          _controller.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.reaction.label,
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (BuildContext context, Widget? child) {
            final double bloom = Curves.easeOutBack.transform(
              _controller.value.clamp(0, 1),
            );
            return Transform.scale(
              scale: (0.4 + 0.6 * bloom) * (_pressed ? 1.25 : 1),
              child: child,
            );
          },
          child: Container(
            width: 52,
            height: 52,
            margin: const EdgeInsetsDirectional.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: widget.selected
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerLow,
              shape: BoxShape.circle,
              border: widget.selected
                  ? Border.all(color: scheme.primary, width: 2)
                  : null,
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  widget.reaction.emoji,
                  style: const TextStyle(fontSize: 17, height: 1.1),
                ),
                Text(
                  widget.reaction.label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 8.5,
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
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

/// A share destination in the share-sheet grid. وجهة مشاركة.
@immutable
class SukoonSocialShareTarget {
  const SukoonSocialShareTarget({
    required this.id,
    required this.label,
    required this.icon,
    this.isPerson = false,
  });

  final String id;
  final String label;
  final IconData icon;

  /// People render as initial avatars. الأشخاص يظهرون كصور رمزية.
  final bool isPerson;

  static const List<SukoonSocialShareTarget> defaults =
      <SukoonSocialShareTarget>[
        SukoonSocialShareTarget(
          id: 'copy',
          label: 'نسخ الرابط',
          icon: Icons.link_rounded,
        ),
        SukoonSocialShareTarget(
          id: 'whatsapp',
          label: 'واتساب',
          icon: Icons.chat_rounded,
        ),
        SukoonSocialShareTarget(
          id: 'telegram',
          label: 'تيليجرام',
          icon: Icons.send_rounded,
        ),
        SukoonSocialShareTarget(
          id: 'x',
          label: 'إكس',
          icon: Icons.alternate_email_rounded,
        ),
        SukoonSocialShareTarget(
          id: 'facebook',
          label: 'فيسبوك',
          icon: Icons.facebook_rounded,
        ),
        SukoonSocialShareTarget(
          id: 'email',
          label: 'بريد',
          icon: Icons.mail_rounded,
        ),
        SukoonSocialShareTarget(
          id: 'qr',
          label: 'رمز QR',
          icon: Icons.qr_code_2_rounded,
        ),
        SukoonSocialShareTarget(
          id: 'more',
          label: 'المزيد',
          icon: Icons.more_horiz_rounded,
        ),
      ];

  static const List<SukoonSocialShareTarget> people = <SukoonSocialShareTarget>[
    SukoonSocialShareTarget(
      id: 'p1',
      label: 'مريم',
      icon: Icons.person_rounded,
      isPerson: true,
    ),
    SukoonSocialShareTarget(
      id: 'p2',
      label: 'كريم',
      icon: Icons.person_rounded,
      isPerson: true,
    ),
    SukoonSocialShareTarget(
      id: 'p3',
      label: 'نور',
      icon: Icons.person_rounded,
      isPerson: true,
    ),
    SukoonSocialShareTarget(
      id: 'p4',
      label: 'هبة',
      icon: Icons.person_rounded,
      isPerson: true,
    ),
  ];
}

/// Share sheet v2: people rail + destination grid + copy-link row.
/// ورقة مشاركة: أشخاص وشبكة وجهات ونسخ رابط.
class SukoonSocialShareSheet extends StatelessWidget {
  const SukoonSocialShareSheet({
    super.key,
    required this.onShare,
    this.title = 'مشاركة',
    this.link,
    this.people = SukoonSocialShareTarget.people,
    this.targets = SukoonSocialShareTarget.defaults,
    this.onCopyLink,
  });

  final ValueChanged<SukoonSocialShareTarget> onShare;
  final String title;
  final String? link;
  final List<SukoonSocialShareTarget> people;
  final List<SukoonSocialShareTarget> targets;
  final VoidCallback? onCopyLink;

  /// Shows the share sheet modally. يعرض ورقة المشاركة.
  static Future<SukoonSocialShareTarget?> show(
    BuildContext context, {
    String? link,
  }) {
    return showModalBottomSheet<SukoonSocialShareTarget>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: SukoonSocialShareSheet(
            link: link,
            onShare: (SukoonSocialShareTarget t) =>
                Navigator.of(sheetContext).pop(t),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    Widget targetTile(SukoonSocialShareTarget target) {
      return Semantics(
        button: true,
        label: 'مشاركة عبر ${target.label}',
        child: GestureDetector(
          onTap: () => onShare(target),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (target.isPerson)
                SukoonLifeAvatar(name: target.label, size: 54)
              else
                Container(
                  width: 54,
                  height: 54,
                  decoration: ShapeDecoration(
                    color: scheme.surfaceContainerLow,
                    shape: const SukoonPetalBorder(
                      radius: SukoonRadius.md,
                      seedRadius: 8,
                    ),
                  ),
                  child: Icon(
                    target.icon,
                    size: 24,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              const SizedBox(height: 5),
              Text(
                target.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        SukoonSpacing.lg,
        SukoonSpacing.sm,
        SukoonSpacing.lg,
        SukoonSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Center(
            child: Container(
              width: 42,
              height: 5,
              decoration: ShapeDecoration(
                color: scheme.surfaceContainerHighest,
                shape: const StadiumBorder(),
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          SukoonLifeSectionTitle(title: title),
          if (people.isNotEmpty) ...<Widget>[
            const SizedBox(height: SukoonSpacing.md),
            SizedBox(
              height: 84,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: people.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: SukoonSpacing.md),
                itemBuilder: (_, int i) => targetTile(people[i]),
              ),
            ),
          ],
          const SizedBox(height: SukoonSpacing.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: SukoonSpacing.md,
              crossAxisSpacing: SukoonSpacing.sm,
              childAspectRatio: 0.82,
            ),
            itemCount: targets.length,
            itemBuilder: (_, int i) => targetTile(targets[i]),
          ),
          if (link != null) ...<Widget>[
            const SizedBox(height: SukoonSpacing.md),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: SukoonSpacing.md,
                vertical: SukoonSpacing.sm,
              ),
              decoration: ShapeDecoration(
                color: scheme.surfaceContainerLow,
                shape: const StadiumBorder(),
              ),
              child: Row(
                children: <Widget>[
                  Icon(Icons.link_rounded, size: 18, color: scheme.primary),
                  const SizedBox(width: SukoonSpacing.xs),
                  Expanded(
                    child: Text(
                      link!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'نسخ الرابط',
                    child: GestureDetector(
                      onTap: onCopyLink,
                      child: Text(
                        'نسخ',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Feed post card: header, media (double-tap to like), actions with
/// animated like burst, long-press reactions, save toggle.
/// بطاقة منشور كاملة مع إعجاب متحرك وتفاعلات وحفظ.
class SukoonSocialPostCard extends StatefulWidget {
  const SukoonSocialPostCard({
    super.key,
    required this.post,
    this.onLikeChanged,
    this.onReaction,
    this.onComment,
    this.onShare,
    this.onSaveChanged,
    this.onAuthorTap,
    this.onMore,
  });

  final SukoonSocialPost post;
  final ValueChanged<bool>? onLikeChanged;
  final ValueChanged<SukoonSocialReaction>? onReaction;
  final VoidCallback? onComment;
  final VoidCallback? onShare;
  final ValueChanged<bool>? onSaveChanged;
  final VoidCallback? onAuthorTap;
  final VoidCallback? onMore;

  @override
  State<SukoonSocialPostCard> createState() => _SukoonSocialPostCardState();
}

class _SukoonSocialPostCardState extends State<SukoonSocialPostCard> {
  late bool _liked;
  late bool _saved;
  late int _likeCount;
  SukoonSocialReaction? _reaction;
  bool _showReactions = false;
  bool _mediaHeart = false;

  @override
  void initState() {
    super.initState();
    _liked = widget.post.liked;
    _saved = widget.post.saved;
    _likeCount = widget.post.likeCount;
  }

  void _toggleLike() {
    setState(() {
      _liked = !_liked;
      _likeCount += _liked ? 1 : -1;
      if (!_liked) {
        _reaction = null;
      }
    });
    widget.onLikeChanged?.call(_liked);
  }

  void _doubleTapMedia() {
    if (!_liked) {
      _toggleLike();
    }
    setState(() => _mediaHeart = true);
    Future<void>.delayed(const Duration(milliseconds: 650), () {
      if (mounted) {
        setState(() => _mediaHeart = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonSocialPost post = widget.post;
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    Widget action({
      required IconData icon,
      required String label,
      required int count,
      required VoidCallback? onTap,
      Color? color,
    }) {
      return Semantics(
        button: true,
        label: '$label، ${SukoonLifeFormat.compactCount(count)}',
        child: GestureDetector(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 4,
              vertical: 6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: 23, color: color ?? scheme.onSurfaceVariant),
                const SizedBox(width: 5),
                Text(
                  SukoonLifeFormat.compactCount(count),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SukoonLifeCard(
      padding: const EdgeInsetsDirectional.all(SukoonSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              SukoonLifeAvatar(
                name: post.author,
                image: post.avatarImage,
                size: 46,
                onTap: widget.onAuthorTap,
              ),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: GestureDetector(
                  onTap: widget.onAuthorTap,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              post.author,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: scheme.onSurface,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (post.verified) ...<Widget>[
                            const SizedBox(width: 4),
                            const SukoonSocialVerifiedBadge(size: 16),
                          ],
                        ],
                      ),
                      Text(
                        <String?>[
                          post.handle,
                          post.timeLabel,
                          post.location,
                        ].whereType<String>().join(' • '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (post.isLive)
                SukoonSocialLiveBadge(viewers: post.liveViewers)
              else if (widget.onMore != null)
                Semantics(
                  button: true,
                  label: 'خيارات المنشور',
                  child: GestureDetector(
                    onTap: widget.onMore,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(6),
                      child: Icon(
                        Icons.more_horiz_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          Text(
            post.text,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurface,
              height: 1.55,
            ),
          ),
          if (post.hasMedia) ...<Widget>[
            const SizedBox(height: SukoonSpacing.sm),
            GestureDetector(
              onDoubleTap: _doubleTapMedia,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  AspectRatio(
                    aspectRatio: 1.35,
                    child: SukoonLifeThumb(
                      image: post.mediaImage,
                      icon: Icons.photo_camera_rounded,
                      seed: post.mediaSeed,
                      radius: SukoonRadius.lg,
                      semanticLabel: 'صورة منشور ${post.author}',
                    ),
                  ),
                  AnimatedScale(
                    scale: _mediaHeart ? 1 : 0.4,
                    duration: reduced ? Duration.zero : SukoonMotion.bloom,
                    curve: SukoonMotion.bloomCurve,
                    child: AnimatedOpacity(
                      opacity: _mediaHeart ? 1 : 0,
                      duration: reduced ? Duration.zero : SukoonMotion.quick,
                      child: Icon(
                        Icons.favorite_rounded,
                        size: 84,
                        color: scheme.surface.withValues(alpha: 0.92),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (_showReactions) ...<Widget>[
            const SizedBox(height: SukoonSpacing.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SukoonSocialReactionsPicker(
                selected: _reaction,
                onPick: (SukoonSocialReaction r) {
                  setState(() {
                    _reaction = r;
                    _showReactions = false;
                    if (!_liked) {
                      _liked = true;
                      _likeCount += 1;
                    }
                  });
                  widget.onReaction?.call(r);
                  widget.onLikeChanged?.call(true);
                },
              ),
            ),
          ],
          const SizedBox(height: SukoonSpacing.xxs),
          Row(
            children: <Widget>[
              GestureDetector(
                onLongPress: () =>
                    setState(() => _showReactions = !_showReactions),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SukoonSocialLikeBurst(
                      liked: _liked,
                      onTap: _toggleLike,
                      semanticLabel: _reaction == null
                          ? 'إعجاب بمنشور ${post.author}'
                          : 'تفاعلك: ${_reaction!.label}',
                    ),
                    Text(
                      _reaction == null
                          ? SukoonLifeFormat.compactCount(_likeCount)
                          : '${_reaction!.emoji} ${SukoonLifeFormat.compactCount(_likeCount)}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: _liked ? scheme.error : scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: SukoonSpacing.sm),
              action(
                icon: Icons.mode_comment_outlined,
                label: 'تعليق',
                count: post.commentCount,
                onTap: widget.onComment,
              ),
              action(
                icon: Icons.share_outlined,
                label: 'مشاركة',
                count: post.shareCount,
                onTap: widget.onShare,
              ),
              const Spacer(),
              Semantics(
                button: true,
                selected: _saved,
                label: _saved ? 'إزالة من المحفوظة' : 'حفظ المنشور',
                child: GestureDetector(
                  onTap: () {
                    setState(() => _saved = !_saved);
                    widget.onSaveChanged?.call(_saved);
                  },
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(6),
                    child: Icon(
                      _saved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      size: 24,
                      color: _saved ? scheme.primary : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Simulated feed content. محتوى خلاصة تجريبي.
abstract final class SukoonSocialSamples {
  static const List<SukoonSocialPost> posts = <SukoonSocialPost>[
    SukoonSocialPost(
      id: 'post-1',
      author: 'سكون',
      handle: '@sukoon',
      timeLabel: 'منذ ساعتين',
      verified: true,
      text:
          'صباح هادئ من قلب المدينة 🌿 إصدار البتلة الجديد وصل، '
          'وكل تفصيلة فيه معمولة عشان يومك يبقى أخف.',
      mediaSeed: 0,
      likeCount: 12840,
      commentCount: 342,
      shareCount: 918,
      location: 'القاهرة',
    ),
    SukoonSocialPost(
      id: 'post-2',
      author: 'مريم أحمد',
      handle: '@mariam',
      timeLabel: 'منذ ٥ ساعات',
      text:
          'جربت المشي الصبح قبل الشغل أسبوع كامل… فرق رهيب في الطاقة والمزاج.',
      mediaSeed: 2,
      likeCount: 856,
      commentCount: 64,
      shareCount: 21,
      liked: true,
    ),
    SukoonSocialPost(
      id: 'post-3',
      author: 'كريم سامي',
      handle: '@karim',
      timeLabel: 'الآن',
      verified: true,
      text: 'لايف دلوقتي: بنجاوب على أسئلتكم عن التصميم الهادئ 🎙️',
      mediaSeed: -1,
      likeCount: 2100,
      commentCount: 480,
      shareCount: 96,
      isLive: true,
      liveViewers: 3400,
    ),
  ];
}
