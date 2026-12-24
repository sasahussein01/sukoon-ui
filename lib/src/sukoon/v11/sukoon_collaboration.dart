// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// تعاون سكون (v11) — مكوّنات مكتبة جاهزة للإسقاط في أي تطبيق: حضور
// (متصل/يكتب/خامل)، مؤشرات حية متحركة فوق أي لوحة، دبابيس تعليقات
// بخيوط رد وحل، سجل نشاط، تاريخ إصدارات مع استعادة، وورقة مشاركة
// بأدوار (مشاهد/محرر/مالك). كلها نماذج نظيفة وcallbacks — الشبكة
// والمزامنة على التطبيق المضيف.
// Sukoon Collaboration (v11): drop-in library components for any app —
// presence (online/typing/idle), live cursors over any canvas, comment
// pins with reply/resolve threads, an activity feed, version history
// with restore, and a share sheet with roles (viewer/editor/owner).
// Clean models + callbacks throughout; networking/sync stays with the
// host app, which feeds positions, comments and events in.
//
// ```dart
// SukoonPresenceStack(collaborators: team)
// SukoonLiveCursors.simulated(collaborators: team, child: canvas)
// await showSukoonCollabShareSheet(context, link: url, people: people,
//     onInvite: (email, role) => invite(email, role),
//     onRoleChanged: (person, role) => setRole(person, role));
// ```

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../bottom_sheet.dart';
import '../../color_scheme.dart';
import '../../colors.dart';
import '../../icons.dart';
import '../../input_border.dart';
import '../../input_decorator.dart';
import '../../popup_menu.dart';
import '../../text_field.dart';
import '../../theme.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

// ---------------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------------

/// حالة حضور متعاون.
/// A collaborator's presence state.
enum SukoonPresenceState {
  /// متصل الآن.
  online('متصل الآن', 'Online', Color(0xFF2E9E6B)),

  /// يكتب الآن.
  typing('يكتب الآن', 'Typing', Color(0xFFB57E24)),

  /// خامل منذ فترة.
  idle('خامل', 'Idle', Color(0xFFE0A83C)),

  /// غير متصل.
  offline('غير متصل', 'Offline', Color(0xFF9AA5A0));

  const SukoonPresenceState(this.labelAr, this.labelEn, this.dotColor);

  final String labelAr;
  final String labelEn;

  /// Status dot color.
  final Color dotColor;

  String labelFor({required bool arabic}) => arabic ? labelAr : labelEn;
}

/// دور المشاركة في مستند أو مساحة عمل.
/// A sharing role for a document or workspace.
enum SukoonShareRole {
  /// مشاهد: يرى فقط.
  viewer('مشاهد', 'Viewer', Icons.visibility_rounded),

  /// محرر: يرى ويعدّل ويعلّق.
  editor('محرر', 'Editor', Icons.edit_rounded),

  /// مالك: كل الصلاحيات بما فيها إدارة الأشخاص.
  owner('مالك', 'Owner', Icons.workspace_premium_rounded);

  const SukoonShareRole(this.labelAr, this.labelEn, this.icon);

  final String labelAr;
  final String labelEn;
  final IconData icon;

  String labelFor({required bool arabic}) => arabic ? labelAr : labelEn;
}

/// متعاون واحد: هوية ولون وحالة حضور.
/// One collaborator: identity, identity color, presence status.
class SukoonCollaborator {
  const SukoonCollaborator({
    required this.id,
    required this.name,
    this.color,
    this.status = SukoonPresenceState.online,
    this.role,
    this.email,
  });

  final String id;

  /// Display name (Arabic or Latin).
  final String name;

  /// Identity color for avatar/cursor; derived from [id] when null.
  final Color? color;

  final SukoonPresenceState status;

  /// Sharing role, when relevant (share sheet, presence tooltips).
  final SukoonShareRole? role;

  final String? email;

  /// Identity color, deterministic per id when not supplied.
  Color get identityColor => color ?? sukoonIdentityColor(id);

  /// One or two initials from the name.
  String get initials {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return '؟';
    }
    if (parts.length == 1) {
      return parts.first.characters.take(1).toString();
    }
    return '${parts.first.characters.first}${parts.last.characters.first}';
  }

  SukoonCollaborator copyWith({
    SukoonPresenceState? status,
    SukoonShareRole? role,
  }) {
    return SukoonCollaborator(
      id: id,
      name: name,
      color: color,
      status: status ?? this.status,
      role: role ?? this.role,
      email: email,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonCollaborator && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// لون هوية حتمي من أي معرّف — لوحة سكون الهادئة.
/// A deterministic identity color from any id, from Sukoon's calm
/// palette (sage-teal, gold, clay, slate…). Same id, same color,
/// every device — no coordination needed between clients.
Color sukoonIdentityColor(String id) {
  const List<Color> palette = <Color>[
    Color(0xFF0B6552), // sage-teal
    Color(0xFFB57E24), // golden seed
    Color(0xFF3E8E7E),
    Color(0xFF96684A), // clay
    Color(0xFF4E6B8A), // slate blue
    Color(0xFF7A5C8E), // muted plum
    Color(0xFF8A4E5E), // muted rose
    Color(0xFF5B7268),
  ];
  int hash = 0;
  for (final int code in id.codeUnits) {
    hash = (hash * 31 + code) & 0x7fffffff;
  }
  return palette[hash % palette.length];
}

/// وقت نسبي بالعربية: «الآن»، «قبل ٥ دقائق» بصياغة سليمة.
/// Arabic relative time with correct plural forms:
/// الآن / قبل دقيقة / قبل دقيقتين / قبل 5 دقائق / قبل 12 دقيقة /
/// قبل ساعة / قبل 3 ساعات / قبل يوم / قبل أسبوع…
String sukoonRelativeTimeAr(DateTime at, {DateTime? now}) {
  final Duration diff = (now ?? DateTime.now()).difference(at);
  if (diff.isNegative || diff.inSeconds < 45) {
    return 'الآن';
  }
  if (diff.inMinutes < 60) {
    return 'قبل ${_arabicCount(diff.inMinutes, 'دقيقة', 'دقيقتين', 'دقائق')}';
  }
  if (diff.inHours < 24) {
    return 'قبل ${_arabicCount(diff.inHours, 'ساعة', 'ساعتين', 'ساعات')}';
  }
  if (diff.inDays < 7) {
    return 'قبل ${_arabicCount(diff.inDays, 'يوم', 'يومين', 'أيام')}';
  }
  if (diff.inDays < 30) {
    final int weeks = diff.inDays ~/ 7;
    return 'قبل ${_arabicCount(weeks, 'أسبوع', 'أسبوعين', 'أسابيع')}';
  }
  if (diff.inDays < 365) {
    final int months = diff.inDays ~/ 30;
    return 'قبل ${_arabicCount(months, 'شهر', 'شهرين', 'أشهر')}';
  }
  final int years = diff.inDays ~/ 365;
  return 'قبل ${_arabicCount(years, 'سنة', 'سنتين', 'سنوات')}';
}

String _arabicCount(int n, String one, String two, String few) {
  if (n <= 1) {
    return one;
  }
  if (n == 2) {
    return two;
  }
  if (n <= 10) {
    return '$n $few';
  }
  return '$n $one';
}

bool _isArabic(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar' ||
    Directionality.of(context) == TextDirection.rtl;

// ---------------------------------------------------------------------------
// Presence
// ---------------------------------------------------------------------------

/// صورة متعاون بأحرف أولى ونقطة حالة حضور.
/// A collaborator avatar: initials on their identity color, with a
/// presence dot (online/typing/idle/offline). Typing pulses gently
/// unless reduced motion is on.
class SukoonCollaboratorAvatar extends StatelessWidget {
  const SukoonCollaboratorAvatar({
    super.key,
    required this.collaborator,
    this.size = 40,
    this.showStatus = true,
    this.ringColor,
  });

  final SukoonCollaborator collaborator;
  final double size;
  final bool showStatus;

  /// Ring around the avatar (for stacking over surfaces).
  final Color? ringColor;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool arabic = _isArabic(context);
    final Color identity = collaborator.identityColor;
    return Semantics(
      label:
          '${collaborator.name} — '
          '${collaborator.status.labelFor(arabic: arabic)}',
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: identity.withValues(alpha: 0.16),
                shape: BoxShape.circle,
                border: Border.all(
                  color: ringColor ?? scheme.surfaceContainerLowest,
                  width: 2,
                ),
              ),
              child: Text(
                collaborator.initials,
                style: TextStyle(
                  fontSize: size * 0.38,
                  fontWeight: FontWeight.w800,
                  color: identity,
                ),
              ),
            ),
            if (showStatus)
              PositionedDirectional(
                end: 0,
                bottom: 0,
                child: _StatusDot(
                  status: collaborator.status,
                  size: math.max(10, size * 0.3),
                  ringColor: ringColor ?? scheme.surfaceContainerLowest,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusDot extends StatefulWidget {
  const _StatusDot({
    required this.status,
    required this.size,
    required this.ringColor,
  });

  final SukoonPresenceState status;
  final double size;
  final Color ringColor;

  @override
  State<_StatusDot> createState() => _StatusDotState();
}

class _StatusDotState extends State<_StatusDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_StatusDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    if (widget.status == SukoonPresenceState.typing && !reduced) {
      if (!_pulse.isAnimating) {
        _pulse.repeat(reverse: true);
      }
    } else {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (BuildContext context, Widget? child) {
        final double scale = 1 + _pulse.value * 0.35;
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: widget.status.dotColor,
          shape: BoxShape.circle,
          border: Border.all(color: widget.ringColor, width: 2),
        ),
      ),
    );
  }
}

/// كومة صور حضور متداخلة مع عدّاد فيض «+3».
/// An overlapping presence stack with a `+N` overflow bubble. Online
/// collaborators sort first. Tap reports through [onTap] (e.g. open
/// the share sheet).
class SukoonPresenceStack extends StatelessWidget {
  const SukoonPresenceStack({
    super.key,
    required this.collaborators,
    this.maxVisible = 4,
    this.size = 38,
    this.onTap,
  });

  final List<SukoonCollaborator> collaborators;

  /// Avatars shown before the overflow bubble.
  final int maxVisible;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool arabic = _isArabic(context);
    final List<SukoonCollaborator> sorted =
        List<SukoonCollaborator>.of(collaborators)
          ..sort((SukoonCollaborator a, SukoonCollaborator b) {
            int rank(SukoonPresenceState s) => switch (s) {
              SukoonPresenceState.online => 0,
              SukoonPresenceState.typing => 1,
              SukoonPresenceState.idle => 2,
              SukoonPresenceState.offline => 3,
            };
            return rank(a.status) - rank(b.status);
          });
    final List<SukoonCollaborator> visible = sorted.take(maxVisible).toList();
    final int overflow = sorted.length - visible.length;
    final double overlap = size * 0.32;
    final int slots = visible.length + (overflow > 0 ? 1 : 0);
    final double width = slots == 0 ? 0 : size + (slots - 1) * (size - overlap);
    final int onlineCount = sorted
        .where(
          (SukoonCollaborator c) =>
              c.status == SukoonPresenceState.online ||
              c.status == SukoonPresenceState.typing,
        )
        .length;

    return Semantics(
      button: onTap != null,
      label: arabic
          ? '$onlineCount متصل من ${sorted.length}'
          : '$onlineCount of ${sorted.length} online',
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: width,
          height: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              for (int i = 0; i < visible.length; i++)
                PositionedDirectional(
                  start: i * (size - overlap),
                  child: SukoonCollaboratorAvatar(
                    collaborator: visible[i],
                    size: size,
                  ),
                ),
              if (overflow > 0)
                PositionedDirectional(
                  start: visible.length * (size - overlap),
                  child: Container(
                    width: size,
                    height: size,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainer,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: scheme.surfaceContainerLowest,
                        width: 2,
                      ),
                    ),
                    child: Text(
                      '+$overflow',
                      style: TextStyle(
                        fontSize: size * 0.34,
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurfaceVariant,
                      ),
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

// ---------------------------------------------------------------------------
// Live cursors
// ---------------------------------------------------------------------------

/// موضع مؤشر حي لمتعاون — إحداثيات معيارية 0..1 فوق اللوحة.
/// One live cursor: who, and where (normalized 0..1 over the canvas,
/// so it maps across screen sizes and platforms).
class SukoonLiveCursorData {
  const SukoonLiveCursorData({
    required this.collaborator,
    required this.position,
    this.message,
  });

  final SukoonCollaborator collaborator;

  /// Normalized position: (0,0) top-start corner, (1,1) bottom-end.
  final Offset position;

  /// Optional chat bubble text trailing the cursor.
  final String? message;
}

/// مؤشرات حية متحركة فوق أي محتوى — من قائمة، أو بث، أو محاكاة.
/// Animated named cursor flags floating over [child]. Feed real
/// positions via [cursors] or [stream] (your sync layer), or use
/// [SukoonLiveCursors.simulated] for a lively demo/offline state.
/// Movement eases between updates (Seed Bloom travel); reduced motion
/// snaps. Cursors never intercept touches.
class SukoonLiveCursors extends StatefulWidget {
  const SukoonLiveCursors({
    super.key,
    required this.child,
    this.cursors = const <SukoonLiveCursorData>[],
    this.stream,
  }) : simulatedCollaborators = null;

  /// Simulated wandering cursors for [collaborators] — smooth
  /// deterministic paths, no data needed.
  const SukoonLiveCursors.simulated({
    super.key,
    required this.child,
    required List<SukoonCollaborator> collaborators,
  }) : cursors = const <SukoonLiveCursorData>[],
       stream = null,
       simulatedCollaborators = collaborators;

  final Widget child;
  final List<SukoonLiveCursorData> cursors;

  /// Live position updates from the host's sync layer.
  final Stream<List<SukoonLiveCursorData>>? stream;

  final List<SukoonCollaborator>? simulatedCollaborators;

  @override
  State<SukoonLiveCursors> createState() => _SukoonLiveCursorsState();
}

class _SukoonLiveCursorsState extends State<SukoonLiveCursors>
    with SingleTickerProviderStateMixin {
  AnimationController? _wander;

  bool get _simulated => widget.simulatedCollaborators != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_simulated && !MediaQuery.disableAnimationsOf(context)) {
      _wander ??= AnimationController(
        vsync: this,
        duration: const Duration(seconds: 24),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _wander?.dispose();
    super.dispose();
  }

  List<SukoonLiveCursorData> _simulatedAt(double t) {
    final List<SukoonCollaborator> people = widget.simulatedCollaborators!;
    return <SukoonLiveCursorData>[
      for (int i = 0; i < people.length; i++)
        SukoonLiveCursorData(
          collaborator: people[i],
          position: Offset(
            0.5 +
                0.36 *
                    math.sin(t * math.pi * 2 * (1 + i * 0.37) + i * 2.1) *
                    math.cos(t * math.pi * (0.7 + i * 0.23) + i),
            0.5 +
                0.34 *
                    math.cos(t * math.pi * 2 * (0.83 + i * 0.29) + i * 1.7) *
                    math.sin(t * math.pi * (0.9 + i * 0.19) + i * 0.6),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    Widget layer(List<SukoonLiveCursorData> cursors) {
      return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final Size size = Size(
            constraints.maxWidth.isFinite ? constraints.maxWidth : 0,
            constraints.maxHeight.isFinite ? constraints.maxHeight : 0,
          );
          final Widget stack = Stack(
            clipBehavior: Clip.none,
            fit: constraints.hasBoundedWidth && constraints.hasBoundedHeight
                ? StackFit.expand
                : StackFit.loose,
            children: <Widget>[
              widget.child,
              for (final SukoonLiveCursorData cursor in cursors)
                _AnimatedCursor(
                  key: ValueKey<String>(cursor.collaborator.id),
                  cursor: cursor,
                  canvasSize: size,
                  rtl: rtl,
                ),
            ],
          );
          if (constraints.hasBoundedWidth && constraints.hasBoundedHeight) {
            return SizedBox(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              child: stack,
            );
          }
          return stack;
        },
      );
    }

    if (_simulated) {
      if (_wander == null) {
        return layer(_simulatedAt(0.13));
      }
      return AnimatedBuilder(
        animation: _wander!,
        builder: (BuildContext context, Widget? _) =>
            layer(_simulatedAt(_wander!.value)),
      );
    }
    if (widget.stream != null) {
      return StreamBuilder<List<SukoonLiveCursorData>>(
        stream: widget.stream,
        initialData: widget.cursors,
        builder: (
          BuildContext context,
          AsyncSnapshot<List<SukoonLiveCursorData>> snapshot,
        ) => layer(snapshot.data ?? widget.cursors),
      );
    }
    return layer(widget.cursors);
  }
}

class _AnimatedCursor extends StatelessWidget {
  const _AnimatedCursor({
    super.key,
    required this.cursor,
    required this.canvasSize,
    required this.rtl,
  });

  final SukoonLiveCursorData cursor;
  final Size canvasSize;
  final bool rtl;

  @override
  Widget build(BuildContext context) {
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    final double x =
        (rtl ? 1 - cursor.position.dx : cursor.position.dx) * canvasSize.width;
    final double y = cursor.position.dy * canvasSize.height;
    final Color color = cursor.collaborator.identityColor;
    return AnimatedPositioned(
      duration: reduced ? Duration.zero : const Duration(milliseconds: 420),
      curve: SukoonMotion.travelCurve,
      left: x,
      top: y,
      child: IgnorePointer(
        child: Semantics(
          label: cursor.collaborator.name,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Transform.flip(
                flipX: rtl,
                child: CustomPaint(
                  size: const Size(18, 22),
                  painter: _CursorArrowPainter(color),
                ),
              ),
              Container(
                margin: const EdgeInsetsDirectional.only(start: 12, top: 1),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: ShapeDecoration(
                  color: color,
                  shape: const SukoonPetalBorder(radius: 12, seedRadius: 4),
                ),
                child: Text(
                  cursor.message == null
                      ? cursor.collaborator.name
                      : '${cursor.collaborator.name} · ${cursor.message}',
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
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

class _CursorArrowPainter extends CustomPainter {
  const _CursorArrowPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path()
      ..moveTo(1, 1)
      ..lineTo(size.width - 1, size.height * 0.62)
      ..lineTo(size.width * 0.52, size.height * 0.66)
      ..lineTo(size.width * 0.68, size.height - 1)
      ..lineTo(size.width * 0.42, size.height - 1)
      ..lineTo(size.width * 0.3, size.height * 0.72)
      ..lineTo(1, size.height * 0.92)
      ..close();
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      )
      ..drawPath(path, Paint()..color = color)
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = Colors.white,
      );
  }

  @override
  bool shouldRepaint(_CursorArrowPainter oldDelegate) =>
      oldDelegate.color != color;
}

// ---------------------------------------------------------------------------
// Comments
// ---------------------------------------------------------------------------

/// تعليق واحد داخل خيط.
/// One comment inside a thread.
class SukoonComment {
  const SukoonComment({
    required this.id,
    required this.author,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final SukoonCollaborator author;
  final String text;
  final DateTime createdAt;
}

/// خيط تعليقات مثبّت على نقطة في الواجهة.
/// A comment thread pinned to a point on the UI. [anchor] is
/// normalized 0..1 over the host canvas, like live cursors.
class SukoonCommentThread {
  const SukoonCommentThread({
    required this.id,
    required this.anchor,
    required this.comments,
    this.title,
    this.resolved = false,
  });

  final String id;

  /// Normalized pin position over the canvas.
  final Offset anchor;

  /// Comments in chronological order; the first is the opener.
  final List<SukoonComment> comments;

  /// Optional thread title (defaults to the first comment's text).
  final String? title;

  /// Resolved threads render as a quiet check pin.
  final bool resolved;

  SukoonCommentThread copyWith({
    List<SukoonComment>? comments,
    bool? resolved,
  }) {
    return SukoonCommentThread(
      id: id,
      anchor: anchor,
      comments: comments ?? this.comments,
      title: title,
      resolved: resolved ?? this.resolved,
    );
  }
}

/// دبوس تعليق: فقاعة بتلة بعدد الردود، أو علامة حل هادئة.
/// A comment pin: a petal bubble with the reply count, or a quiet
/// check when resolved. Tap opens the thread (host decides how —
/// [SukoonCommentLayer] wires it to the sheet for you).
class SukoonCommentPin extends StatelessWidget {
  const SukoonCommentPin({
    super.key,
    required this.thread,
    this.number,
    this.onTap,
    this.size = 34,
  });

  final SukoonCommentThread thread;

  /// Optional pin number shown instead of the reply count.
  final int? number;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool arabic = _isArabic(context);
    final bool resolved = thread.resolved;
    final Color bg = resolved ? scheme.surfaceContainer : scheme.primary;
    final Color fg = resolved ? scheme.onSurfaceVariant : scheme.onPrimary;
    return Semantics(
      button: true,
      label: arabic
          ? (resolved
                ? 'خيط تعليقات محلول، ${thread.comments.length} تعليق'
                : 'خيط تعليقات، ${thread.comments.length} تعليق')
          : '${resolved ? 'Resolved' : 'Open'} comment thread, '
                '${thread.comments.length} comments',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: bg,
            shape: SukoonPetalBorder(
              radius: size * 0.5,
              seedRadius: 4,
              side: BorderSide(color: scheme.surfaceContainerLowest, width: 2),
            ),
            shadows: <BoxShadow>[
              BoxShadow(
                color: scheme.shadow.withValues(alpha: 0.22),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: resolved
              ? Icon(Icons.check_rounded, size: size * 0.55, color: fg)
              : Text(
                  '${number ?? thread.comments.length}',
                  style: TextStyle(
                    fontSize: size * 0.42,
                    fontWeight: FontWeight.w800,
                    color: fg,
                  ),
                ),
        ),
      ),
    );
  }
}

/// طبقة دبابيس فوق أي محتوى — النقر يفتح خيط التعليقات.
/// Comment pins layered over any [child] canvas; tapping a pin opens
/// its thread sheet. Replies/resolves update local state immediately
/// and report through callbacks so the host can sync.
class SukoonCommentLayer extends StatefulWidget {
  const SukoonCommentLayer({
    super.key,
    required this.child,
    required this.threads,
    required this.currentUser,
    this.onReply,
    this.onResolveChanged,
    this.showResolved = true,
  });

  final Widget child;
  final List<SukoonCommentThread> threads;

  /// Author attributed to new replies.
  final SukoonCollaborator currentUser;

  /// (thread, new comment) after a reply is posted.
  final void Function(SukoonCommentThread thread, SukoonComment comment)?
  onReply;

  /// (thread, resolved) after the resolve toggle flips.
  final void Function(SukoonCommentThread thread, bool resolved)?
  onResolveChanged;

  /// Hide resolved pins when false.
  final bool showResolved;

  @override
  State<SukoonCommentLayer> createState() => _SukoonCommentLayerState();
}

class _SukoonCommentLayerState extends State<SukoonCommentLayer> {
  late List<SukoonCommentThread> _threads;

  @override
  void initState() {
    super.initState();
    _threads = List<SukoonCommentThread>.of(widget.threads);
  }

  @override
  void didUpdateWidget(SukoonCommentLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.threads != widget.threads) {
      _threads = List<SukoonCommentThread>.of(widget.threads);
    }
  }

  void _replace(SukoonCommentThread updated) {
    setState(() {
      _threads = <SukoonCommentThread>[
        for (final SukoonCommentThread t in _threads)
          if (t.id == updated.id) updated else t,
      ];
    });
  }

  Future<void> _open(SukoonCommentThread thread) async {
    final SukoonCommentThread? updated = await showSukoonCommentThread(
      context,
      thread: thread,
      currentUser: widget.currentUser,
      onReply: widget.onReply,
      onResolveChanged: widget.onResolveChanged,
    );
    if (updated != null && mounted) {
      _replace(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final List<SukoonCommentThread> visible = <SukoonCommentThread>[
      for (final SukoonCommentThread t in _threads)
        if (widget.showResolved || !t.resolved) t,
    ];
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double w = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 0;
        final double h = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : 0;
        final Widget stack = Stack(
          clipBehavior: Clip.none,
          fit: constraints.hasBoundedWidth && constraints.hasBoundedHeight
              ? StackFit.expand
              : StackFit.loose,
          children: <Widget>[
            widget.child,
            for (int i = 0; i < visible.length; i++)
              Positioned(
                left:
                    (rtl ? 1 - visible[i].anchor.dx : visible[i].anchor.dx) * w,
                top: visible[i].anchor.dy * h,
                child: Transform.translate(
                  offset: const Offset(-17, -17),
                  child: SukoonCommentPin(
                    thread: visible[i],
                    number: i + 1,
                    onTap: () => _open(visible[i]),
                  ),
                ),
              ),
          ],
        );
        if (constraints.hasBoundedWidth && constraints.hasBoundedHeight) {
          return SizedBox(width: w, height: h, child: stack);
        }
        return stack;
      },
    );
  }
}

/// ورقة خيط تعليقات: ردود، حقل رد، ومفتاح حل.
/// The comment thread sheet body: comments, a reply field, and a
/// resolve toggle. Embed it, or present with [showSukoonCommentThread]
/// which resolves with the updated thread.
class SukoonCommentThreadSheet extends StatefulWidget {
  const SukoonCommentThreadSheet({
    super.key,
    required this.thread,
    required this.currentUser,
    this.onReply,
    this.onResolveChanged,
    this.onChanged,
    this.now,
  });

  final SukoonCommentThread thread;
  final SukoonCollaborator currentUser;
  final void Function(SukoonCommentThread thread, SukoonComment comment)?
  onReply;
  final void Function(SukoonCommentThread thread, bool resolved)?
  onResolveChanged;

  /// Fires with the updated thread after any local change.
  final ValueChanged<SukoonCommentThread>? onChanged;

  /// Clock override for relative times (tests, previews).
  final DateTime? now;

  @override
  State<SukoonCommentThreadSheet> createState() =>
      _SukoonCommentThreadSheetState();
}

class _SukoonCommentThreadSheetState extends State<SukoonCommentThreadSheet> {
  final TextEditingController _reply = TextEditingController();
  late SukoonCommentThread _thread;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _thread = widget.thread;
  }

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  void _update(SukoonCommentThread updated) {
    setState(() => _thread = updated);
    widget.onChanged?.call(updated);
  }

  void _send() {
    final String text = _reply.text.trim();
    if (text.isEmpty) {
      return;
    }
    final SukoonComment comment = SukoonComment(
      id: 'c-${DateTime.now().microsecondsSinceEpoch}',
      author: widget.currentUser,
      text: text,
      createdAt: DateTime.now(),
    );
    final SukoonCommentThread updated = _thread.copyWith(
      comments: <SukoonComment>[..._thread.comments, comment],
      resolved: false,
    );
    _reply.clear();
    setState(() => _hasText = false);
    _update(updated);
    widget.onReply?.call(updated, comment);
  }

  void _toggleResolved() {
    final SukoonCommentThread updated = _thread.copyWith(
      resolved: !_thread.resolved,
    );
    _update(updated);
    widget.onResolveChanged?.call(updated, updated.resolved);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool arabic = _isArabic(context);
    final String title =
        _thread.title ??
        (_thread.comments.isEmpty
            ? (arabic ? 'تعليقات' : 'Comments')
            : _thread.comments.first.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(Icons.mode_comment_rounded, size: 21, color: scheme.primary),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: scheme.onSurface,
                ),
              ),
            ),
            GestureDetector(
              onTap: _toggleResolved,
              child: Semantics(
                button: true,
                label: _thread.resolved
                    ? (arabic ? 'إعادة فتح الخيط' : 'Reopen thread')
                    : (arabic ? 'حل الخيط' : 'Resolve thread'),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: ShapeDecoration(
                    color: _thread.resolved
                        ? scheme.primaryContainer
                        : scheme.surfaceContainer,
                    shape: const SukoonPetalBorder(radius: SukoonRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        _thread.resolved
                            ? Icons.check_circle_rounded
                            : Icons.check_rounded,
                        size: 15,
                        color: _thread.resolved
                            ? scheme.onPrimaryContainer
                            : scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _thread.resolved
                            ? (arabic ? 'محلول' : 'Resolved')
                            : (arabic ? 'حل' : 'Resolve'),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: _thread.resolved
                              ? scheme.onPrimaryContainer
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
        const SizedBox(height: 14),
        Flexible(
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: _thread.comments.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(height: 14),
            itemBuilder: (BuildContext context, int index) {
              final SukoonComment comment = _thread.comments[index];
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SukoonCollaboratorAvatar(
                    collaborator: comment.author,
                    size: 34,
                    showStatus: false,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Flexible(
                              child: Text(
                                comment.author.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              arabic
                                  ? sukoonRelativeTimeAr(
                                      comment.createdAt,
                                      now: widget.now,
                                    )
                                  : _relativeEn(
                                      comment.createdAt,
                                      now: widget.now,
                                    ),
                              style: TextStyle(
                                fontSize: 11.5,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          comment.text,
                          style: TextStyle(
                            fontSize: 14.5,
                            height: 1.45,
                            color: scheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            SukoonCollaboratorAvatar(
              collaborator: widget.currentUser,
              size: 34,
              showStatus: false,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsetsDirectional.fromSTEB(14, 2, 6, 2),
                decoration: ShapeDecoration(
                  color: scheme.surfaceContainer,
                  shape: const SukoonPetalBorder(radius: SukoonRadius.lg),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        controller: _reply,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.send,
                        style: TextStyle(fontSize: 15, color: scheme.onSurface),
                        decoration: InputDecoration(
                          hintText: arabic ? 'اكتب ردًا…' : 'Write a reply…',
                          hintStyle: TextStyle(
                            fontSize: 14.5,
                            color: scheme.onSurfaceVariant,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10,
                          ),
                        ),
                        onChanged: (String v) =>
                            setState(() => _hasText = v.trim().isNotEmpty),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    GestureDetector(
                      onTap: _hasText ? _send : null,
                      child: Semantics(
                        button: true,
                        label: arabic ? 'إرسال الرد' : 'Send reply',
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: _hasText
                                ? scheme.primary
                                : scheme.surfaceContainerHigh,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            arabic
                                ? Icons.arrow_back_rounded
                                : Icons.arrow_forward_rounded,
                            size: 19,
                            color: _hasText
                                ? scheme.onPrimary
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

String _relativeEn(DateTime at, {DateTime? now}) {
  final Duration diff = (now ?? DateTime.now()).difference(at);
  if (diff.isNegative || diff.inSeconds < 45) {
    return 'now';
  }
  if (diff.inMinutes < 60) {
    return '${diff.inMinutes}m ago';
  }
  if (diff.inHours < 24) {
    return '${diff.inHours}h ago';
  }
  return '${diff.inDays}d ago';
}

/// يعرض خيط التعليقات كورقة سفلية ويعيد الخيط المحدّث.
/// Presents a comment thread as a bottom sheet; resolves with the
/// updated thread (replies/resolve applied), or null if untouched.
Future<SukoonCommentThread?> showSukoonCommentThread(
  BuildContext context, {
  required SukoonCommentThread thread,
  required SukoonCollaborator currentUser,
  void Function(SukoonCommentThread thread, SukoonComment comment)? onReply,
  void Function(SukoonCommentThread thread, bool resolved)? onResolveChanged,
}) async {
  SukoonCommentThread? latest;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) {
      final ColorScheme scheme = Theme.of(sheetContext).colorScheme;
      final double keyboard = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Container(
        margin: EdgeInsets.fromLTRB(12, 12, 12, 12 + keyboard),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.82,
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 18),
        decoration: ShapeDecoration(
          color: scheme.surfaceContainerLowest,
          shape: SukoonPetalBorder(
            radius: SukoonRadius.xl,
            side: BorderSide(color: scheme.outlineVariant),
          ),
        ),
        child: SukoonCommentThreadSheet(
          thread: thread,
          currentUser: currentUser,
          onReply: onReply,
          onResolveChanged: onResolveChanged,
          onChanged: (SukoonCommentThread updated) => latest = updated,
        ),
      );
    },
  );
  return latest;
}

// ---------------------------------------------------------------------------
// Activity feed
// ---------------------------------------------------------------------------

/// نوع حدث في سجل النشاط.
/// Kind of activity-feed event.
enum SukoonActivityKind {
  edit(Icons.edit_rounded, 'عدّل'),
  comment(Icons.mode_comment_rounded, 'علّق'),
  join(Icons.login_rounded, 'انضم'),
  leave(Icons.logout_rounded, 'غادر'),
  share(Icons.share_rounded, 'شارك'),
  restore(Icons.restore_rounded, 'استعاد'),
  resolve(Icons.check_circle_rounded, 'حلّ خيطًا'),
  create(Icons.add_circle_rounded, 'أنشأ');

  const SukoonActivityKind(this.icon, this.verbAr);

  final IconData icon;

  /// Arabic verb used when composing a default description.
  final String verbAr;
}

/// حدث واحد في سجل النشاط.
/// One activity-feed event. Give [descriptionAr] for full control, or
/// just [target] and the feed composes «سارة عدّلت الصفحة الرئيسية».
class SukoonActivityItem {
  const SukoonActivityItem({
    required this.id,
    required this.actor,
    required this.kind,
    required this.at,
    this.descriptionAr,
    this.descriptionEn,
    this.target,
  });

  final String id;
  final SukoonCollaborator actor;
  final SukoonActivityKind kind;
  final DateTime at;
  final String? descriptionAr;
  final String? descriptionEn;

  /// What was acted on, e.g. «الصفحة الرئيسية».
  final String? target;

  String descriptionFor({required bool arabic}) {
    if (arabic) {
      return descriptionAr ??
          '${actor.name} ${kind.verbAr}${target == null ? '' : ' $target'}';
    }
    return descriptionEn ??
        '${actor.name} ${kind.name}${target == null ? '' : ' $target'}';
  }
}

/// سجل نشاط بخط زمني وأيقونات ووقت نسبي عربي.
/// Activity timeline with a seed-dot rail, kind icons and Arabic
/// relative times. Newest first is the host's ordering choice; the
/// feed renders in list order.
class SukoonActivityFeed extends StatelessWidget {
  const SukoonActivityFeed({
    super.key,
    required this.items,
    this.now,
    this.onItemTap,
    this.shrinkWrap = true,
  });

  final List<SukoonActivityItem> items;

  /// Clock override for relative times.
  final DateTime? now;
  final ValueChanged<SukoonActivityItem>? onItemTap;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool arabic = _isArabic(context);
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.history_rounded,
              size: 32,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 10),
            Text(
              arabic ? 'لا نشاط بعد' : 'No activity yet',
              style: TextStyle(fontSize: 14.5, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      itemCount: items.length,
      itemBuilder: (BuildContext context, int index) {
        final SukoonActivityItem item = items[index];
        final bool last = index == items.length - 1;
        return GestureDetector(
          onTap: onItemTap == null ? null : () => onItemTap!(item),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Rail: kind icon node + connecting line.
                SizedBox(
                  width: 38,
                  child: Column(
                    children: <Widget>[
                      Container(
                        width: 34,
                        height: 34,
                        decoration: ShapeDecoration(
                          color: scheme.primaryContainer,
                          shape: const SukoonPetalBorder(
                            radius: SukoonRadius.sm,
                          ),
                        ),
                        child: Icon(
                          item.kind.icon,
                          size: 17,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      if (!last)
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            decoration: BoxDecoration(
                              color: scheme.outlineVariant,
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
                    padding: EdgeInsets.only(bottom: last ? 4 : 20, top: 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          item.descriptionFor(arabic: arabic),
                          style: TextStyle(
                            fontSize: 14.5,
                            height: 1.4,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: <Widget>[
                            SukoonCollaboratorAvatar(
                              collaborator: item.actor,
                              size: 18,
                              showStatus: false,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              arabic
                                  ? sukoonRelativeTimeAr(item.at, now: now)
                                  : _relativeEn(item.at, now: now),
                              style: TextStyle(
                                fontSize: 12,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Version history
// ---------------------------------------------------------------------------

/// إصدار واحد في تاريخ المستند.
/// One entry in a document's version history.
class SukoonVersionEntry {
  const SukoonVersionEntry({
    required this.id,
    required this.labelAr,
    required this.author,
    required this.at,
    this.labelEn,
    this.additions = 0,
    this.deletions = 0,
    this.isCurrent = false,
    this.noteAr,
  });

  final String id;

  /// e.g. «الإصدار ١٢» / «قبل النشر».
  final String labelAr;
  final String? labelEn;
  final SukoonCollaborator author;
  final DateTime at;

  /// Diff summary counts (lines/blocks added and removed).
  final int additions;
  final int deletions;

  /// The live version — restore is disabled, a «الحالي» chip shows.
  final bool isCurrent;

  final String? noteAr;

  String labelFor({required bool arabic}) =>
      arabic ? labelAr : (labelEn ?? labelAr);
}

/// تاريخ إصدارات مع شرائح فروق (+/−) وأزرار استعادة.
/// Version-history timeline with diff chips and restore buttons.
/// Restoring is reported via [onRestore]; the host performs it.
class SukoonVersionHistory extends StatelessWidget {
  const SukoonVersionHistory({
    super.key,
    required this.entries,
    this.onRestore,
    this.now,
    this.shrinkWrap = true,
  });

  final List<SukoonVersionEntry> entries;
  final ValueChanged<SukoonVersionEntry>? onRestore;
  final DateTime? now;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool arabic = _isArabic(context);
    final bool dark = scheme.brightness == Brightness.dark;
    return ListView.builder(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      itemCount: entries.length,
      itemBuilder: (BuildContext context, int index) {
        final SukoonVersionEntry entry = entries[index];
        final bool last = index == entries.length - 1;
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                width: 22,
                child: Column(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: entry.isCurrent
                          ? const SukoonSeedDot(size: 11)
                          : Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerLowest,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: scheme.outline,
                                  width: 2,
                                ),
                              ),
                            ),
                    ),
                    if (!last)
                      Expanded(
                        child: Container(
                          width: 2,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            color: scheme.outlineVariant,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  margin: EdgeInsets.only(bottom: last ? 0 : 12),
                  padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 12, 12),
                  decoration: ShapeDecoration(
                    color: entry.isCurrent
                        ? scheme.primaryContainer.withValues(alpha: 0.55)
                        : scheme.surfaceContainerLowest,
                    shape: SukoonPetalBorder(
                      radius: SukoonRadius.md,
                      side: BorderSide(color: scheme.outlineVariant),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              entry.labelFor(arabic: arabic),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                          if (entry.isCurrent)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: ShapeDecoration(
                                color: scheme.primary,
                                shape: const SukoonPetalBorder(
                                  radius: SukoonRadius.pill,
                                ),
                              ),
                              child: Text(
                                arabic ? 'الحالي' : 'Current',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: scheme.onPrimary,
                                ),
                              ),
                            )
                          else
                            GestureDetector(
                              onTap: onRestore == null
                                  ? null
                                  : () => onRestore!(entry),
                              child: Semantics(
                                button: true,
                                label: arabic
                                    ? 'استعادة ${entry.labelAr}'
                                    : 'Restore ${entry.labelFor(arabic: false)}',
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 6,
                                  ),
                                  decoration: ShapeDecoration(
                                    color: scheme.surfaceContainer,
                                    shape: const SukoonPetalBorder(
                                      radius: SukoonRadius.pill,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Icon(
                                        Icons.restore_rounded,
                                        size: 14,
                                        color: scheme.primary,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        arabic ? 'استعادة' : 'Restore',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: scheme.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (entry.noteAr != null) ...<Widget>[
                        const SizedBox(height: 3),
                        Text(
                          entry.noteAr!,
                          style: TextStyle(
                            fontSize: 13,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 9),
                      Row(
                        children: <Widget>[
                          SukoonCollaboratorAvatar(
                            collaborator: entry.author,
                            size: 22,
                            showStatus: false,
                          ),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              '${entry.author.name} · '
                              '${arabic ? sukoonRelativeTimeAr(entry.at, now: now) : _relativeEn(entry.at, now: now)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (entry.additions > 0)
                            _DiffChip(
                              label: '+${entry.additions}',
                              color: dark
                                  ? const Color(0xFF7FD1A9)
                                  : const Color(0xFF1E7A4C),
                            ),
                          if (entry.deletions > 0) ...<Widget>[
                            const SizedBox(width: 6),
                            _DiffChip(
                              label: '−${entry.deletions}',
                              color: scheme.error,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DiffChip extends StatelessWidget {
  const _DiffChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Share sheet
// ---------------------------------------------------------------------------

/// شخص في قائمة المشاركة مع دوره.
/// One person in the share list, with their role.
class SukoonSharePerson {
  const SukoonSharePerson({
    required this.collaborator,
    required this.role,
    this.isYou = false,
  });

  final SukoonCollaborator collaborator;
  final SukoonShareRole role;

  /// Marks the signed-in user («أنت»); owners cannot be demoted here.
  final bool isYou;

  String get id => collaborator.id;

  SukoonSharePerson copyWith({SukoonShareRole? role}) {
    return SukoonSharePerson(
      collaborator: collaborator.copyWith(role: role ?? this.role),
      role: role ?? this.role,
      isYou: isYou,
    );
  }
}

/// تحقق بسيط من صيغة البريد الإلكتروني.
/// Pragmatic email-shape check for invite fields.
bool sukoonIsValidEmail(String value) {
  final String v = value.trim();
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$').hasMatch(v);
}

/// ورقة مشاركة: دعوة بالبريد، نسخ رابط، وقائمة أشخاص بأدوار قابلة
/// للتغيير (مشاهد/محرر/مالك).
/// Share sheet: invite by email with a role picker, copy-link row,
/// and a people list with per-person role dropdowns. Local state
/// updates instantly; every change also reports through callbacks so
/// the host can persist/sync.
class SukoonCollabShareSheet extends StatefulWidget {
  const SukoonCollabShareSheet({
    super.key,
    required this.people,
    this.link,
    this.titleAr = 'مشاركة',
    this.titleEn = 'Share',
    this.onInvite,
    this.onRoleChanged,
    this.onCopyLink,
    this.defaultInviteRole = SukoonShareRole.editor,
  });

  final List<SukoonSharePerson> people;

  /// Shareable link; the copy row hides when null.
  final String? link;
  final String titleAr;
  final String titleEn;

  /// (email, role) when an invite is sent.
  final void Function(String email, SukoonShareRole role)? onInvite;

  /// (person, new role) when a role dropdown changes.
  final void Function(SukoonSharePerson person, SukoonShareRole role)?
  onRoleChanged;

  /// Fires after the link is copied to the clipboard.
  final VoidCallback? onCopyLink;

  final SukoonShareRole defaultInviteRole;

  @override
  State<SukoonCollabShareSheet> createState() => _SukoonCollabShareSheetState();
}

class _SukoonCollabShareSheetState extends State<SukoonCollabShareSheet> {
  final TextEditingController _email = TextEditingController();
  late List<SukoonSharePerson> _people;
  late SukoonShareRole _inviteRole;
  bool _copied = false;
  bool _emailTouched = false;
  Timer? _copiedTimer;

  @override
  void initState() {
    super.initState();
    _people = List<SukoonSharePerson>.of(widget.people);
    _inviteRole = widget.defaultInviteRole;
  }

  @override
  void dispose() {
    _email.dispose();
    _copiedTimer?.cancel();
    super.dispose();
  }

  bool get _emailValid => sukoonIsValidEmail(_email.text);

  void _invite() {
    if (!_emailValid) {
      setState(() => _emailTouched = true);
      return;
    }
    final String email = _email.text.trim();
    widget.onInvite?.call(email, _inviteRole);
    setState(() {
      _people = <SukoonSharePerson>[
        ..._people,
        SukoonSharePerson(
          collaborator: SukoonCollaborator(
            id: 'invite-$email',
            name: email.split('@').first,
            email: email,
            status: SukoonPresenceState.offline,
            role: _inviteRole,
          ),
          role: _inviteRole,
        ),
      ];
      _email.clear();
      _emailTouched = false;
    });
  }

  Future<void> _copyLink() async {
    final String? link = widget.link;
    if (link == null) {
      return;
    }
    await Clipboard.setData(ClipboardData(text: link));
    widget.onCopyLink?.call();
    if (!mounted) {
      return;
    }
    setState(() => _copied = true);
    _copiedTimer?.cancel();
    _copiedTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  void _changeRole(SukoonSharePerson person, SukoonShareRole role) {
    final SukoonSharePerson updated = person.copyWith(role: role);
    setState(() {
      _people = <SukoonSharePerson>[
        for (final SukoonSharePerson p in _people)
          if (p.id == person.id) updated else p,
      ];
    });
    widget.onRoleChanged?.call(updated, role);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool arabic = _isArabic(context);
    final bool showEmailError =
        _emailTouched && _email.text.isNotEmpty && !_emailValid;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(Icons.share_rounded, size: 22, color: scheme.primary),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                arabic ? widget.titleAr : widget.titleEn,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: scheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const SukoonSeedDot(size: 7),
          ],
        ),
        const SizedBox(height: 16),
        // Invite row.
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Container(
                padding: const EdgeInsetsDirectional.fromSTEB(14, 2, 14, 2),
                decoration: ShapeDecoration(
                  color: scheme.surfaceContainer,
                  shape: SukoonPetalBorder(
                    radius: SukoonRadius.lg,
                    side: BorderSide(
                      color: showEmailError ? scheme.error : Colors.transparent,
                    ),
                  ),
                ),
                child: TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.send,
                  style: TextStyle(fontSize: 15, color: scheme.onSurface),
                  decoration: InputDecoration(
                    hintText: arabic ? 'البريد الإلكتروني…' : 'Email address…',
                    hintStyle: TextStyle(
                      fontSize: 14.5,
                      color: scheme.onSurfaceVariant,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _invite(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _invite,
              child: Semantics(
                button: true,
                label: arabic ? 'إرسال الدعوة' : 'Send invite',
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    color: _emailValid
                        ? scheme.primary
                        : scheme.surfaceContainerHigh,
                    shape: const SukoonPetalBorder(radius: SukoonRadius.lg),
                  ),
                  child: Text(
                    arabic ? 'دعوة' : 'Invite',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: _emailValid
                          ? scheme.onPrimary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (showEmailError)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 14, 0),
            child: Text(
              arabic
                  ? 'أدخل بريدًا إلكترونيًا صحيحًا'
                  : 'Enter a valid email address',
              style: TextStyle(fontSize: 12.5, color: scheme.error),
            ),
          ),
        const SizedBox(height: 12),
        // Invite role picker.
        Row(
          children: <Widget>[
            Text(
              arabic ? 'الدور:' : 'Role:',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 10),
            for (final SukoonShareRole role in SukoonShareRole.values)
              if (role != SukoonShareRole.owner) ...<Widget>[
                _RoleChip(
                  role: role,
                  arabic: arabic,
                  selected: _inviteRole == role,
                  onTap: () => setState(() => _inviteRole = role),
                ),
                const SizedBox(width: 8),
              ],
          ],
        ),
        if (widget.link != null) ...<Widget>[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 8, 8),
            decoration: ShapeDecoration(
              color: scheme.surfaceContainerLowest,
              shape: SukoonPetalBorder(
                radius: SukoonRadius.lg,
                side: BorderSide(color: scheme.outlineVariant),
              ),
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.link_rounded,
                  size: 19,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    widget.link!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _copyLink,
                  child: Semantics(
                    button: true,
                    label: arabic ? 'نسخ الرابط' : 'Copy link',
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 8,
                      ),
                      decoration: ShapeDecoration(
                        color: _copied
                            ? scheme.primaryContainer
                            : scheme.surfaceContainer,
                        shape: const SukoonPetalBorder(
                          radius: SukoonRadius.pill,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            _copied
                                ? Icons.check_rounded
                                : Icons.content_copy_rounded,
                            size: 15,
                            color: _copied
                                ? scheme.onPrimaryContainer
                                : scheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _copied
                                ? (arabic ? 'نُسخ' : 'Copied')
                                : (arabic ? 'نسخ' : 'Copy'),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: _copied
                                  ? scheme.onPrimaryContainer
                                  : scheme.primary,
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
        ],
        const SizedBox(height: 18),
        Text(
          arabic ? 'من لديه حق الوصول' : 'Who has access',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Flexible(
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: _people.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(height: 6),
            itemBuilder: (BuildContext context, int index) {
              final SukoonSharePerson person = _people[index];
              return _SharePersonRow(
                person: person,
                arabic: arabic,
                onRoleChanged: (SukoonShareRole role) =>
                    _changeRole(person, role),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({
    required this.role,
    required this.arabic,
    required this.selected,
    required this.onTap,
  });

  final SukoonShareRole role;
  final bool arabic;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: role.labelFor(arabic: arabic),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : SukoonMotion.quick,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: ShapeDecoration(
            color: selected ? scheme.primaryContainer : scheme.surfaceContainer,
            shape: SukoonPetalBorder(
              radius: SukoonRadius.pill,
              side: BorderSide(
                color: selected ? scheme.primary : Colors.transparent,
              ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                role.icon,
                size: 15,
                color: selected
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                role.labelFor(arabic: arabic),
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SharePersonRow extends StatelessWidget {
  const _SharePersonRow({
    required this.person,
    required this.arabic,
    required this.onRoleChanged,
  });

  final SukoonSharePerson person;
  final bool arabic;
  final ValueChanged<SukoonShareRole> onRoleChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final SukoonCollaborator c = person.collaborator;
    final bool locked = person.role == SukoonShareRole.owner;
    final Widget roleControl = Container(
      padding: const EdgeInsetsDirectional.fromSTEB(11, 7, 7, 7),
      decoration: ShapeDecoration(
        color: scheme.surfaceContainer,
        shape: const SukoonPetalBorder(radius: SukoonRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(person.role.icon, size: 14, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            person.role.labelFor(arabic: arabic),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          if (!locked) ...<Widget>[
            const SizedBox(width: 3),
            Icon(
              Icons.expand_more_rounded,
              size: 16,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          SukoonCollaboratorAvatar(collaborator: c, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  person.isYou
                      ? '${c.name} (${arabic ? 'أنت' : 'you'})'
                      : c.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                if (c.email != null)
                  Text(
                    c.email!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (locked)
            Semantics(
              label: person.role.labelFor(arabic: arabic),
              child: roleControl,
            )
          else
            PopupMenuButton<SukoonShareRole>(
              tooltip: arabic ? 'تغيير الدور' : 'Change role',
              onSelected: onRoleChanged,
              itemBuilder: (BuildContext context) =>
                  <PopupMenuEntry<SukoonShareRole>>[
                    for (final SukoonShareRole role in SukoonShareRole.values)
                      PopupMenuItem<SukoonShareRole>(
                        value: role,
                        child: Row(
                          children: <Widget>[
                            Icon(role.icon, size: 17, color: scheme.primary),
                            const SizedBox(width: 10),
                            Text(role.labelFor(arabic: arabic)),
                            if (role == person.role) ...<Widget>[
                              const SizedBox(width: 10),
                              const SukoonSeedDot(size: 6),
                            ],
                          ],
                        ),
                      ),
                  ],
              child: roleControl,
            ),
        ],
      ),
    );
  }
}

/// يعرض ورقة المشاركة كورقة سفلية.
/// Presents the share sheet as a bottom sheet — the one-liner:
///
/// ```dart
/// await showSukoonCollabShareSheet(context, people: people, link: url,
///   onInvite: invite, onRoleChanged: setRole);
/// ```
Future<void> showSukoonCollabShareSheet(
  BuildContext context, {
  required List<SukoonSharePerson> people,
  String? link,
  String titleAr = 'مشاركة',
  void Function(String email, SukoonShareRole role)? onInvite,
  void Function(SukoonSharePerson person, SukoonShareRole role)? onRoleChanged,
  VoidCallback? onCopyLink,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) {
      final ColorScheme scheme = Theme.of(sheetContext).colorScheme;
      final double keyboard = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Container(
        margin: EdgeInsets.fromLTRB(12, 12, 12, 12 + keyboard),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.88,
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 18),
        decoration: ShapeDecoration(
          color: scheme.surfaceContainerLowest,
          shape: SukoonPetalBorder(
            radius: SukoonRadius.xl,
            side: BorderSide(color: scheme.outlineVariant),
          ),
        ),
        child: SukoonCollabShareSheet(
          people: people,
          link: link,
          titleAr: titleAr,
          onInvite: onInvite,
          onRoleChanged: onRoleChanged,
          onCopyLink: onCopyLink,
        ),
      );
    },
  );
}
