// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Island v5 (v15): the black notch island grows up.
///
/// Same matte black pill and gold seed as v4 — no glow — with real live
/// states: call, timer ring, charging, face-unlock check, share progress,
/// recording waveform, navigation turn, sports score, crypto price,
/// agent-working and music. Morphing uses a damped-spring curve, tapping
/// expands/compacts and swiping up (or sideways) dismisses.
///
/// Build content with [SukoonIslandRecipes] and drive it with
/// [SukoonIslandV5Controller], in a Stack or via [SukoonIslandV5.show].
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../icons.dart';
import 'sukoon_glass_tokens.dart';

/// What the island is currently showing.
enum SukoonIslandV5Kind {
  compact,
  call,
  timer,
  charging,
  faceUnlock,
  share,
  recording,
  navigation,
  sports,
  crypto,
  agentWorking,
  music,
  generic,
}

/// Content for one island state. Prefer [SukoonIslandRecipes] helpers.
@immutable
class SukoonIslandV5Data {
  const SukoonIslandV5Data({
    required this.kind,
    required this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.progress,
    this.valueText,
    this.accent,
    this.avatarLabel,
    this.waveform = const <double>[],
    this.changePercent,
    this.onAccept,
    this.onDecline,
    this.onStop,
  });

  final SukoonIslandV5Kind kind;
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? leading;

  /// 0–1 progress (timer ring, share, music, agent).
  final double? progress;

  /// Short trailing value: «٧٢٪», «05:00», «$67,240», «٢٥٠ م»…
  final String? valueText;
  final Color? accent;

  /// Initials for the call avatar.
  final String? avatarLabel;

  /// Recording waveform bar levels, each 0–1.
  final List<double> waveform;

  /// Signed percent change for crypto (+ up / − down).
  final double? changePercent;

  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final VoidCallback? onStop;

  SukoonIslandV5Data copyWith({
    String? title,
    String? subtitle,
    double? progress,
    String? valueText,
    List<double>? waveform,
    double? changePercent,
  }) {
    return SukoonIslandV5Data(
      kind: kind,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      icon: icon,
      leading: leading,
      progress: progress ?? this.progress,
      valueText: valueText ?? this.valueText,
      accent: accent,
      avatarLabel: avatarLabel,
      waveform: waveform ?? this.waveform,
      changePercent: changePercent ?? this.changePercent,
      onAccept: onAccept,
      onDecline: onDecline,
      onStop: onStop,
    );
  }
}

/// Ready-made island content. Arabic-first defaults, calm accents.
abstract final class SukoonIslandRecipes {
  static SukoonIslandV5Data compact() =>
      const SukoonIslandV5Data(kind: SukoonIslandV5Kind.compact, title: 'سكون');

  static SukoonIslandV5Data call({
    required String name,
    String timerText = '00:00',
    String? avatarLabel,
    VoidCallback? onAccept,
    VoidCallback? onDecline,
  }) => SukoonIslandV5Data(
    kind: SukoonIslandV5Kind.call,
    title: name,
    subtitle: 'مكالمة واردة',
    valueText: timerText,
    avatarLabel: avatarLabel ?? (name.isEmpty ? '؟' : name.characters.first),
    onAccept: onAccept,
    onDecline: onDecline,
  );

  static SukoonIslandV5Data timer({
    String label = 'المؤقّت',
    required String remaining,
    required double progress,
  }) => SukoonIslandV5Data(
    kind: SukoonIslandV5Kind.timer,
    title: label,
    subtitle: 'المتبقّي',
    valueText: remaining,
    progress: progress,
    icon: Icons.timer_outlined,
  );

  static SukoonIslandV5Data charging({required int percent}) =>
      SukoonIslandV5Data(
        kind: SukoonIslandV5Kind.charging,
        title: 'جارٍ الشحن',
        valueText: '$percent٪',
        progress: percent / 100,
        icon: Icons.bolt_rounded,
      );

  static SukoonIslandV5Data faceUnlock({String label = 'تم الفتح'}) =>
      SukoonIslandV5Data(
        kind: SukoonIslandV5Kind.faceUnlock,
        title: label,
        icon: Icons.check_rounded,
      );

  static SukoonIslandV5Data share({
    required String device,
    required double progress,
  }) => SukoonIslandV5Data(
    kind: SukoonIslandV5Kind.share,
    title: 'المشاركة إلى $device',
    subtitle: 'جارٍ الإرسال…',
    valueText: '${(progress.clamp(0.0, 1.0) * 100).round()}٪',
    progress: progress,
    icon: Icons.ios_share_rounded,
  );

  static SukoonIslandV5Data recording({
    String durationText = '00:00',
    List<double> waveform = const <double>[
      0.3,
      0.55,
      0.8,
      0.45,
      0.95,
      0.6,
      0.35,
      0.7,
      0.5,
      0.85,
      0.4,
      0.65,
    ],
    VoidCallback? onStop,
  }) => SukoonIslandV5Data(
    kind: SukoonIslandV5Kind.recording,
    title: 'جارٍ التسجيل',
    valueText: durationText,
    waveform: waveform,
    onStop: onStop,
  );

  static SukoonIslandV5Data navigation({
    required String instruction,
    required String distance,
    IconData turnIcon = Icons.turn_right_rounded,
  }) => SukoonIslandV5Data(
    kind: SukoonIslandV5Kind.navigation,
    title: instruction,
    subtitle: 'بعد $distance',
    valueText: distance,
    icon: turnIcon,
  );

  static SukoonIslandV5Data sports({
    required String home,
    required String away,
    required int homeScore,
    required int awayScore,
    String clock = '',
  }) => SukoonIslandV5Data(
    kind: SukoonIslandV5Kind.sports,
    title: '$home  $homeScore — $awayScore  $away',
    subtitle: clock.isEmpty ? 'مباشر' : 'مباشر • $clock',
    valueText: '$homeScore-$awayScore',
    icon: Icons.sports_soccer_rounded,
  );

  static SukoonIslandV5Data crypto({
    required String symbol,
    required String price,
    required double changePercent,
  }) => SukoonIslandV5Data(
    kind: SukoonIslandV5Kind.crypto,
    title: symbol,
    subtitle: changePercent >= 0 ? 'صاعد اليوم' : 'هابط اليوم',
    valueText: price,
    changePercent: changePercent,
    icon: Icons.currency_bitcoin_rounded,
  );

  static SukoonIslandV5Data agentWorking({
    required String step,
    double? progress,
  }) => SukoonIslandV5Data(
    kind: SukoonIslandV5Kind.agentWorking,
    title: 'الوكيل يعمل',
    subtitle: step,
    progress: progress,
  );

  static SukoonIslandV5Data music({
    required String title,
    String? artist,
    double? progress,
  }) => SukoonIslandV5Data(
    kind: SukoonIslandV5Kind.music,
    title: title,
    subtitle: artist,
    progress: progress,
    icon: Icons.music_note_rounded,
  );
}

/// Drives a [SukoonIslandV5]: content, expanded/compact, visibility.
class SukoonIslandV5Controller extends ChangeNotifier {
  SukoonIslandV5Controller({SukoonIslandV5Data? data, bool expanded = false})
    : _data = data,
      _expanded = expanded;

  SukoonIslandV5Data? _data;
  bool _expanded;
  bool _visible = true;

  SukoonIslandV5Data? get data => _data;
  SukoonIslandV5Kind get kind => _data?.kind ?? SukoonIslandV5Kind.compact;
  bool get expanded => _expanded;
  bool get isVisible => _visible;

  /// Shows [data]; expands unless [expanded] is false.
  void show(SukoonIslandV5Data data, {bool expanded = true}) {
    _data = data;
    _expanded = expanded;
    _visible = true;
    notifyListeners();
  }

  /// Updates content in place (ticks: timer, waveform, price…).
  void update(SukoonIslandV5Data data) {
    _data = data;
    notifyListeners();
  }

  void expand() {
    if (!_expanded) {
      _expanded = true;
      notifyListeners();
    }
  }

  void compact() {
    if (_expanded) {
      _expanded = false;
      notifyListeners();
    }
  }

  void toggle() => _expanded ? compact() : expand();

  /// Morphs away; content is kept for re-show.
  void dismiss() {
    _visible = false;
    notifyListeners();
  }

  void restore() {
    _visible = true;
    notifyListeners();
  }
}

/// Damped-spring easing for island morphs: a slight overshoot that
/// settles calmly — spring physics, not a bounce.
class SukoonIslandSpringCurve extends Curve {
  const SukoonIslandSpringCurve({this.damping = 0.78, this.frequency = 9.5});

  final double damping;
  final double frequency;

  @override
  double transformInternal(double t) {
    if (t == 0 || t == 1) return t;
    // Step response of a damped spring: ~2% overshoot, settled by t = 1.
    final double z = damping;
    final double wd = frequency * math.sqrt(1 - z * z);
    return 1 -
        math.exp(-z * frequency * t) *
            (math.cos(wd * t) + z / math.sqrt(1 - z * z) * math.sin(wd * t));
  }
}

/// The v5 black island. Tap toggles compact ⇄ expanded; swipe up or
/// sideways dismisses (when [swipeDismiss] is true). Place at the top
/// centre of a Stack, or present with [SukoonIslandV5.show].
class SukoonIslandV5 extends StatefulWidget {
  const SukoonIslandV5({
    super.key,
    this.controller,
    this.data,
    this.expanded = false,
    this.onTap,
    this.onDismiss,
    this.swipeDismiss = true,
  });

  final SukoonIslandV5Controller? controller;

  /// Initial content when no [controller] is given.
  final SukoonIslandV5Data? data;
  final bool expanded;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;
  final bool swipeDismiss;

  /// Presents the island as a top-centre overlay; returns its controller.
  /// With [duration] it auto-dismisses and removes itself afterwards.
  static SukoonIslandV5Controller show(
    BuildContext context,
    SukoonIslandV5Data data, {
    Duration? duration,
    SukoonIslandV5Controller? controller,
  }) {
    final SukoonIslandV5Controller c = controller ?? SukoonIslandV5Controller();
    c.show(data);
    final OverlayState overlay = Overlay.of(context);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (BuildContext context) => Positioned(
        top: 12,
        left: 16,
        right: 16,
        child: Center(child: SukoonIslandV5(controller: c)),
      ),
    );
    overlay.insert(entry);
    if (duration != null) {
      Timer(duration, () {
        c.dismiss();
        Timer(const Duration(milliseconds: 500), entry.remove);
      });
    }
    return c;
  }

  @override
  State<SukoonIslandV5> createState() => _SukoonIslandV5State();
}

class _SukoonIslandV5State extends State<SukoonIslandV5> {
  SukoonIslandV5Controller? _own;
  double _dragY = 0;
  double _dragX = 0;

  SukoonIslandV5Controller get _controller =>
      widget.controller ??
      (_own ??= SukoonIslandV5Controller(
        data: widget.data,
        expanded: widget.expanded,
      ));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  void _dismiss() {
    _controller.dismiss();
    widget.onDismiss?.call();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (BuildContext context, Widget? child) {
        final bool reduced =
            MediaQuery.maybeOf(context)?.disableAnimations ?? false;
        final Duration duration = reduced
            ? Duration.zero
            : const Duration(milliseconds: 540);
        final SukoonIslandV5Controller c = _controller;
        final Widget content;
        if (!c.isVisible) {
          content = const SizedBox.shrink(key: ValueKey<String>('hidden'));
        } else if (!c.expanded || c.kind == SukoonIslandV5Kind.compact) {
          content = _compact(context, c.data);
        } else {
          content = _expanded(context, c.data!);
        }
        return Semantics(
          button: c.data != null && c.isVisible,
          label: _semanticsLabel(c),
          child: GestureDetector(
            onTap: () {
              if (widget.onTap != null) {
                widget.onTap!();
              } else if (c.data != null &&
                  c.kind != SukoonIslandV5Kind.compact) {
                c.toggle();
              }
            },
            onVerticalDragUpdate: widget.swipeDismiss
                ? (DragUpdateDetails d) => _dragY += d.delta.dy
                : null,
            onVerticalDragEnd: widget.swipeDismiss
                ? (DragEndDetails d) {
                    if (_dragY < -24 || (d.primaryVelocity ?? 0) < -300) {
                      _dismiss();
                    }
                    _dragY = 0;
                  }
                : null,
            onHorizontalDragUpdate: widget.swipeDismiss
                ? (DragUpdateDetails d) => _dragX += d.delta.dx
                : null,
            onHorizontalDragEnd: widget.swipeDismiss
                ? (DragEndDetails d) {
                    if (_dragX.abs() > 56 ||
                        (d.primaryVelocity ?? 0).abs() > 500) {
                      _dismiss();
                    }
                    _dragX = 0;
                  }
                : null,
            behavior: HitTestBehavior.opaque,
            child: AnimatedSize(
              duration: duration,
              curve: const SukoonIslandSpringCurve(),
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: reduced
                    ? Duration.zero
                    : const Duration(milliseconds: 300),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (Widget child, Animation<double> anim) =>
                    FadeTransition(
                      opacity: anim,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.95, end: 1).animate(anim),
                        child: child,
                      ),
                    ),
                child: KeyedSubtree(
                  key: ValueKey<String>(
                    '${c.kind}-${c.expanded}-${c.isVisible}',
                  ),
                  child: content,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _semanticsLabel(SukoonIslandV5Controller c) {
    if (!c.isVisible) return 'الجزيرة مخفية';
    final SukoonIslandV5Data? d = c.data;
    if (d == null || !c.expanded) return 'جزيرة سكون';
    return '${d.title}، ${d.subtitle ?? ''} ${d.valueText ?? ''}'.trim();
  }

  BoxDecoration _pill(BuildContext context, double radius) => BoxDecoration(
    color: SukoonGlassColors.island,
    borderRadius: sukoonGlassPetalRadius(radius, Directionality.of(context)),
    boxShadow: <BoxShadow>[
      BoxShadow(
        color: const Color(0xFF101208).withValues(alpha: 0.22),
        blurRadius: 18,
        offset: const Offset(0, 6),
      ),
    ],
  );

  IconData? _kindIcon(SukoonIslandV5Data? d) {
    if (d == null) return null;
    return d.icon ??
        switch (d.kind) {
          SukoonIslandV5Kind.call => Icons.call_rounded,
          SukoonIslandV5Kind.recording => Icons.mic_rounded,
          SukoonIslandV5Kind.agentWorking => Icons.auto_awesome_rounded,
          SukoonIslandV5Kind.faceUnlock => Icons.check_rounded,
          _ => null,
        };
  }

  Widget _compact(BuildContext context, SukoonIslandV5Data? d) {
    final IconData? icon = _kindIcon(d);
    final bool live = d != null && d.kind != SukoonIslandV5Kind.compact;
    return Container(
      key: const ValueKey<String>('island-compact'),
      constraints: const BoxConstraints(minWidth: 118, maxWidth: 230),
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: SukoonGlassColors.island,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (live && icon != null) ...<Widget>[
            Icon(icon, size: 15, color: _accent(d)),
            const SizedBox(width: 7),
          ],
          if (live && d.valueText != null) ...<Widget>[
            Flexible(
              child: Text(
                d.valueText!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: _accent(d),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          const Spacer(),
          const SukoonGlassSeed(size: 6),
          const SizedBox(width: 10),
          Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: SukoonGlassColors.islandLens,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  Color _accent(SukoonIslandV5Data d) =>
      d.accent ??
      switch (d.kind) {
        SukoonIslandV5Kind.recording => const Color(0xFFD08A7A),
        SukoonIslandV5Kind.charging ||
        SukoonIslandV5Kind.faceUnlock => SukoonGlassColors.goldSoft,
        SukoonIslandV5Kind.crypto =>
          (d.changePercent ?? 0) >= 0
              ? SukoonGlassColors.sageSoft
              : const Color(0xFFD08A7A),
        _ => SukoonGlassColors.sageSoft,
      };

  Widget _titleBlock(SukoonIslandV5Data d) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            d.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              height: 1.35,
              color: Colors.white,
            ),
          ),
          if (d.subtitle != null)
            Text(
              d.subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: Colors.white.withValues(alpha: 0.65),
              ),
            ),
        ],
      ),
    );
  }

  Widget _value(SukoonIslandV5Data d) => Text(
    d.valueText ?? '',
    style: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: _accent(d),
    ),
  );

  Widget _tile(SukoonIslandV5Data d, {double size = 42}) {
    if (d.leading != null) return d.leading!;
    if (d.kind == SukoonIslandV5Kind.call) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: SukoonGlassColors.sage,
          borderRadius: sukoonGlassPetalRadius(
            size * 0.36,
            Directionality.of(context),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          d.avatarLabel ?? '؟',
          style: TextStyle(
            fontSize: size * 0.42,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: d.accent ?? SukoonGlassColors.sage,
        borderRadius: sukoonGlassPetalRadius(
          size * 0.36,
          Directionality.of(context),
        ),
      ),
      child: Icon(_kindIcon(d), color: Colors.white, size: size * 0.52),
    );
  }

  Widget _roundButton({
    required IconData icon,
    required Color color,
    required String label,
    VoidCallback? onPressed,
  }) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onPressed,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white, size: 21),
        ),
      ),
    );
  }

  Widget _progressBar(SukoonIslandV5Data d) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: 5,
        child: Stack(
          children: <Widget>[
            Container(color: Colors.white.withValues(alpha: 0.16)),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: (d.progress ?? 0).clamp(0.0, 1.0),
              child: Container(color: _accent(d)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _expanded(BuildContext context, SukoonIslandV5Data d) {
    final Widget body = switch (d.kind) {
      SukoonIslandV5Kind.call => Row(
        children: <Widget>[
          _tile(d, size: 46),
          const SizedBox(width: 12),
          _titleBlock(d),
          const SizedBox(width: 8),
          _value(d),
          const SizedBox(width: 12),
          _roundButton(
            icon: Icons.call_end_rounded,
            color: const Color(0xFF9A4A3C),
            label: 'رفض المكالمة',
            onPressed: d.onDecline,
          ),
          const SizedBox(width: 10),
          _roundButton(
            icon: Icons.call_rounded,
            color: SukoonGlassColors.sage,
            label: 'قبول المكالمة',
            onPressed: d.onAccept,
          ),
        ],
      ),
      SukoonIslandV5Kind.timer => Row(
        children: <Widget>[
          _RingProgress(
            progress: d.progress ?? 0,
            color: SukoonGlassColors.sageSoft,
            size: 48,
            child: const Icon(
              Icons.timer_outlined,
              size: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          _titleBlock(d),
          _value(d),
        ],
      ),
      SukoonIslandV5Kind.charging => Row(
        children: <Widget>[
          _BatteryGlyph(percent: ((d.progress ?? 0) * 100).round()),
          const SizedBox(width: 12),
          _titleBlock(d),
          _value(d),
        ],
      ),
      SukoonIslandV5Kind.faceUnlock => Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.6, end: 1),
            duration: (MediaQuery.maybeOf(context)?.disableAnimations ?? false)
                ? Duration.zero
                : const Duration(milliseconds: 420),
            curve: const SukoonIslandSpringCurve(),
            builder: (BuildContext context, double s, Widget? child) =>
                Transform.scale(scale: s, child: child),
            child: Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: SukoonGlassColors.sage,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 12),
          _titleBlock(d),
          const SukoonGlassSeed(size: 8),
        ],
      ),
      SukoonIslandV5Kind.share => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              _tile(d),
              const SizedBox(width: 12),
              _titleBlock(d),
              _value(d),
            ],
          ),
          const SizedBox(height: 12),
          _progressBar(d),
        ],
      ),
      SukoonIslandV5Kind.recording => Row(
        children: <Widget>[
          Container(
            width: 11,
            height: 11,
            decoration: const BoxDecoration(
              color: Color(0xFFD08A7A),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                d.title,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              _value(d),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(child: _Waveform(levels: d.waveform)),
          const SizedBox(width: 12),
          _roundButton(
            icon: Icons.stop_rounded,
            color: const Color(0xFF9A4A3C),
            label: 'إيقاف التسجيل',
            onPressed: d.onStop,
          ),
        ],
      ),
      SukoonIslandV5Kind.navigation => Row(
        children: <Widget>[
          _tile(d, size: 46),
          const SizedBox(width: 12),
          _titleBlock(d),
          _value(d),
        ],
      ),
      SukoonIslandV5Kind.sports => Row(
        children: <Widget>[
          _tile(d),
          const SizedBox(width: 12),
          _titleBlock(d),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(99),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SukoonGlassSeed(size: 6),
                SizedBox(width: 6),
                Text(
                  'مباشر',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      SukoonIslandV5Kind.crypto => Row(
        children: <Widget>[
          _tile(d),
          const SizedBox(width: 12),
          _titleBlock(d),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _value(d),
              if (d.changePercent != null)
                Text(
                  '${d.changePercent! >= 0 ? '+' : ''}'
                  '${d.changePercent!.toStringAsFixed(2)}٪',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _accent(d),
                  ),
                ),
            ],
          ),
        ],
      ),
      SukoonIslandV5Kind.agentWorking => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              const _AgentSpinner(),
              const SizedBox(width: 12),
              _titleBlock(d),
              const SukoonGlassSeed(size: 8),
            ],
          ),
          if (d.progress != null) ...<Widget>[
            const SizedBox(height: 12),
            _progressBar(d),
          ],
        ],
      ),
      SukoonIslandV5Kind.music => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              _tile(d),
              const SizedBox(width: 12),
              _titleBlock(d),
              const _Waveform(
                levels: <double>[0.5, 0.9, 0.35, 0.75],
                color: SukoonGlassColors.goldSoft,
                height: 20,
              ),
            ],
          ),
          if (d.progress != null) ...<Widget>[
            const SizedBox(height: 12),
            _progressBar(d),
          ],
        ],
      ),
      _ => Row(
        children: <Widget>[
          _tile(d),
          const SizedBox(width: 12),
          _titleBlock(d),
          if (d.valueText != null) _value(d),
        ],
      ),
    };
    return ConstrainedBox(
      key: ValueKey<String>('island-expanded-${d.kind.name}'),
      constraints: const BoxConstraints(maxWidth: 400),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
        decoration: _pill(context, 30),
        child: body,
      ),
    );
  }
}

/// Countdown ring around a centre glyph.
class _RingProgress extends StatelessWidget {
  const _RingProgress({
    required this.progress,
    required this.color,
    required this.size,
    required this.child,
  });

  final double progress;
  final Color color;
  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(progress: progress.clamp(0.0, 1.0), color: color),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Paint track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = Colors.white.withValues(alpha: 0.16);
    final Paint arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(rect.deflate(2), 0, math.pi * 2, false, track);
    canvas.drawArc(
      rect.deflate(2),
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color;
}

/// Battery outline with a calm gold fill level and bolt.
class _BatteryGlyph extends StatelessWidget {
  const _BatteryGlyph({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 46,
          height: 24,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.55),
              width: 1.4,
            ),
            borderRadius: BorderRadius.circular(7),
          ),
          child: FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: (percent / 100).clamp(0.04, 1.0),
            child: Container(
              decoration: BoxDecoration(
                color: SukoonGlassColors.goldSoft,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
        Container(
          width: 3.5,
          height: 11,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        const Icon(
          Icons.bolt_rounded,
          size: 17,
          color: SukoonGlassColors.goldSoft,
        ),
      ],
    );
  }
}

/// Calm waveform bars (recording / music equaliser).
class _Waveform extends StatelessWidget {
  const _Waveform({
    required this.levels,
    this.color = const Color(0xFFD08A7A),
    this.height = 30,
  });

  final List<double> levels;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final List<double> bars = levels.isEmpty
        ? const <double>[0.4, 0.7, 0.5, 0.85, 0.45]
        : levels;
    return SizedBox(
      height: height,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          for (int i = 0; i < bars.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 3.5),
            Container(
              width: 3.5,
              height: math.max(4, height * bars[i].clamp(0.05, 1.0)),
              decoration: BoxDecoration(
                color: color.withValues(
                  alpha: 0.55 + 0.45 * bars[i].clamp(0.0, 1.0),
                ),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Rotating arc spinner for the agent-working state. Stops (static arc)
/// when animations are disabled.
class _AgentSpinner extends StatefulWidget {
  const _AgentSpinner();

  @override
  State<_AgentSpinner> createState() => _AgentSpinnerState();
}

class _AgentSpinnerState extends State<_AgentSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduced =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduced) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 42,
      height: 42,
      child: AnimatedBuilder(
        animation: _c,
        builder: (BuildContext context, Widget? child) => CustomPaint(
          painter: _SpinnerPainter(turns: _c.value),
          child: const Center(child: SukoonGlassSeed(size: 8)),
        ),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  const _SpinnerPainter({required this.turns});

  final double turns;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = (Offset.zero & size).deflate(3);
    final Paint track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..color = Colors.white.withValues(alpha: 0.14);
    final Paint arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..color = SukoonGlassColors.sageSoft;
    canvas.drawArc(rect, 0, math.pi * 2, false, track);
    canvas.drawArc(rect, turns * math.pi * 2, math.pi * 0.85, false, arc);
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) => old.turns != turns;
}
