// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Island v4 (Glass Island, v14): the black notch pill with the gold
/// seed as its signature — compact, expanded, split, live activity and a
/// lock-screen notification stack. Matte black, calm morph, no glow.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../colors.dart';
import 'sukoon_glass_surface.dart';
import 'sukoon_glass_tokens.dart';

/// Island presentation states.
enum SukoonIslandV4State {
  compact,
  expanded,
  split,
  liveActivity,
  lockStack,
  hidden,
}

/// Content shown by the island.
@immutable
class SukoonIslandV4Data {
  const SukoonIslandV4Data({
    required this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.progress,
    this.trailingText,
    this.trailing,
    this.accent,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;

  /// Custom leading widget (wins over [icon]).
  final Widget? leading;

  /// 0–1 progress for live activities.
  final double? progress;

  /// Short trailing text, e.g. a countdown «١٢ د».
  final String? trailingText;

  /// Custom trailing widget (wins over [trailingText]).
  final Widget? trailing;

  /// Leading tile colour; defaults to sage.
  final Color? accent;
}

/// Drives a [SukoonIslandV4]. Usable in a Stack, or via
/// [SukoonIslandV4.show] as an overlay.
class SukoonIslandV4Controller extends ChangeNotifier {
  SukoonIslandV4Controller({
    SukoonIslandV4Data? data,
    SukoonIslandV4State state = SukoonIslandV4State.compact,
    List<SukoonIslandV4Data> notifications = const <SukoonIslandV4Data>[],
  }) : _data = data,
       _state = state,
       _notifications = notifications;

  SukoonIslandV4Data? _data;
  SukoonIslandV4State _state;
  List<SukoonIslandV4Data> _notifications;

  SukoonIslandV4Data? get data => _data;
  SukoonIslandV4State get state => _state;
  List<SukoonIslandV4Data> get notifications => _notifications;
  bool get isVisible => _state != SukoonIslandV4State.hidden;

  /// Shows [data] in [state] (expanded by default).
  void show(
    SukoonIslandV4Data data, [
    SukoonIslandV4State state = SukoonIslandV4State.expanded,
  ]) {
    _data = data;
    _state = state;
    notifyListeners();
  }

  /// Updates content without changing state (live activity ticks).
  void update(SukoonIslandV4Data data) {
    _data = data;
    notifyListeners();
  }

  void setState(SukoonIslandV4State state) {
    _state = state;
    notifyListeners();
  }

  void expand() => setState(SukoonIslandV4State.expanded);
  void compact() => setState(SukoonIslandV4State.compact);
  void split() => setState(SukoonIslandV4State.split);

  /// Shows the lock-screen stack with [notifications].
  void showLockStack(List<SukoonIslandV4Data> notifications) {
    _notifications = notifications;
    _state = SukoonIslandV4State.lockStack;
    notifyListeners();
  }

  /// Hides the island (morphs away; content is kept for re-show).
  void dismiss() => setState(SukoonIslandV4State.hidden);
}

/// The black island. Place it at the top centre of a Stack, or present it
/// with [SukoonIslandV4.show]. Tapping toggles compact ⇄ expanded when
/// there is content (unless [onTap] is provided).
class SukoonIslandV4 extends StatefulWidget {
  const SukoonIslandV4({
    super.key,
    this.controller,
    this.data,
    this.state,
    this.notifications = const <SukoonIslandV4Data>[],
    this.onTap,
  });

  final SukoonIslandV4Controller? controller;

  /// Initial content when no [controller] is given.
  final SukoonIslandV4Data? data;

  /// Initial state when no [controller] is given.
  final SukoonIslandV4State? state;

  /// Lock-stack notifications when no [controller] is given.
  final List<SukoonIslandV4Data> notifications;
  final VoidCallback? onTap;

  /// Presents the island as a top-centre overlay and returns its
  /// controller, so callers can update/dismiss it. When [duration] is
  /// given the island auto-dismisses and removes itself afterwards.
  static SukoonIslandV4Controller show(
    BuildContext context,
    SukoonIslandV4Data data, {
    SukoonIslandV4State state = SukoonIslandV4State.expanded,
    Duration? duration,
    SukoonIslandV4Controller? controller,
  }) {
    final SukoonIslandV4Controller c = controller ?? SukoonIslandV4Controller();
    c.show(data, state);
    final OverlayState overlay = Overlay.of(context);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (BuildContext context) => Positioned(
        top: 12,
        left: 16,
        right: 16,
        child: Center(child: SukoonIslandV4(controller: c)),
      ),
    );
    overlay.insert(entry);
    if (duration != null) {
      Timer(duration, () {
        c.dismiss();
        Timer(const Duration(milliseconds: 450), entry.remove);
      });
    }
    return c;
  }

  @override
  State<SukoonIslandV4> createState() => _SukoonIslandV4State();
}

class _SukoonIslandV4State extends State<SukoonIslandV4> {
  SukoonIslandV4Controller? _own;

  SukoonIslandV4Controller get _controller =>
      widget.controller ??
      (_own ??= SukoonIslandV4Controller(
        data: widget.data,
        state: widget.state ?? SukoonIslandV4State.compact,
        notifications: widget.notifications,
      ));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.onTap != null) {
      widget.onTap!();
      return;
    }
    final SukoonIslandV4Controller c = _controller;
    if (c.data == null) return;
    switch (c.state) {
      case SukoonIslandV4State.compact:
      case SukoonIslandV4State.split:
        c.expand();
      case SukoonIslandV4State.expanded:
      case SukoonIslandV4State.liveActivity:
        c.compact();
      case SukoonIslandV4State.lockStack:
      case SukoonIslandV4State.hidden:
        break;
    }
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
            : const Duration(milliseconds: 420);
        final SukoonIslandV4State state = _controller.state;
        final Widget content = switch (state) {
          SukoonIslandV4State.hidden => const SizedBox.shrink(),
          SukoonIslandV4State.compact => _compact(context),
          SukoonIslandV4State.split => _split(context),
          SukoonIslandV4State.expanded => _expanded(context, live: false),
          SukoonIslandV4State.liveActivity => _expanded(context, live: true),
          SukoonIslandV4State.lockStack => _lockStack(context),
        };
        return Semantics(
          button: _controller.data != null,
          label: _semanticsLabel(state),
          child: GestureDetector(
            onTap: _handleTap,
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: duration,
              curve: Curves.easeOutCubic,
              child: AnimatedSwitcher(
                duration: duration,
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (Widget child, Animation<double> anim) =>
                    FadeTransition(
                      opacity: anim,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.94, end: 1).animate(anim),
                        child: child,
                      ),
                    ),
                child: KeyedSubtree(
                  key: ValueKey<SukoonIslandV4State>(state),
                  child: content,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _semanticsLabel(SukoonIslandV4State state) {
    final SukoonIslandV4Data? d = _controller.data;
    return switch (state) {
      SukoonIslandV4State.hidden => 'الجزيرة مخفية',
      SukoonIslandV4State.compact => 'جزيرة سكون',
      SukoonIslandV4State.lockStack =>
        'إشعارات: ${_controller.notifications.length}',
      _ => d == null ? 'جزيرة سكون' : '${d.title}، ${d.subtitle ?? ''}',
    };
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

  Widget _compact(BuildContext context) {
    final SukoonIslandV4Data? d = _controller.data;
    return Container(
      width: 118,
      height: 34,
      decoration: BoxDecoration(
        color: SukoonGlassColors.island,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          if (d?.icon != null) ...<Widget>[
            Icon(d!.icon, size: 15, color: SukoonGlassColors.sageSoft),
            const SizedBox(width: 7),
          ],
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
          const SizedBox(width: 14),
        ],
      ),
    );
  }

  Widget _split(BuildContext context) {
    final SukoonIslandV4Data? d = _controller.data;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _compact(context),
        const SizedBox(width: 10),
        Container(
          width: 44,
          height: 34,
          decoration: BoxDecoration(
            color: SukoonGlassColors.island,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Center(
            child: d?.trailingText != null
                ? Text(
                    d!.trailingText!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: SukoonGlassColors.sageSoft,
                    ),
                  )
                : Icon(d?.icon, size: 16, color: SukoonGlassColors.sageSoft),
          ),
        ),
      ],
    );
  }

  Widget _leadingTile(SukoonIslandV4Data d, {double size = 42}) {
    if (d.leading != null) return d.leading!;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: d.accent ?? SukoonGlassColors.sage,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(size * 0.34),
          topRight: Radius.circular(size * 0.34),
          bottomLeft: Radius.circular(size * 0.34),
          bottomRight: Radius.circular(size * 0.16),
        ),
      ),
      child: Icon(d.icon, color: Colors.white, size: size * 0.52),
    );
  }

  Widget _expanded(BuildContext context, {required bool live}) {
    final SukoonIslandV4Data d =
        _controller.data ?? const SukoonIslandV4Data(title: 'سكون');
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
        decoration: _pill(context, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                _leadingTile(d),
                const SizedBox(width: 12),
                Expanded(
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
                ),
                const SizedBox(width: 10),
                d.trailing ??
                    (d.trailingText != null
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                d.trailingText!,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: SukoonGlassColors.sageSoft,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const SukoonGlassSeed(size: 8),
                            ],
                          )
                        : const SukoonGlassSeed(size: 8)),
              ],
            ),
            if (live && d.progress != null) ...<Widget>[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: SizedBox(
                  height: 5,
                  child: Stack(
                    children: <Widget>[
                      Container(color: Colors.white.withValues(alpha: 0.16)),
                      FractionallySizedBox(
                        widthFactor: d.progress!.clamp(0.0, 1.0),
                        child: Container(color: SukoonGlassColors.sageSoft),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _lockStack(BuildContext context) {
    final List<SukoonIslandV4Data> items = _controller.notifications;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(child: _compact(context)),
          const SizedBox(height: 12),
          for (int i = 0; i < items.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 10),
            SukoonGlassSurface(
              tokens: SukoonGlassTokens.midnight,
              radius: 26,
              petal: true,
              padding: const EdgeInsets.all(15),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _leadingTile(items[i], size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                items[i].title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  height: 1.35,
                                  color: SukoonGlassColors.inkDark,
                                ),
                              ),
                            ),
                            if (items[i].trailingText != null)
                              Text(
                                items[i].trailingText!,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: SukoonGlassColors.inkDark.withValues(
                                    alpha: 0.55,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (items[i].subtitle != null)
                          Text(
                            items[i].subtitle!,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.45,
                              color: SukoonGlassColors.inkDark.withValues(
                                alpha: 0.78,
                              ),
                            ),
                          ),
                      ],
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
