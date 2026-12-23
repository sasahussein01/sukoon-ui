// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Island (جزيرة سكون): an original floating notification pill in
// Sukoon's own identity — deep stone glass, golden seed dot, petal
// corners, Seed Bloom spring morphing. Inspired by the idea of a living
// status area, designed from scratch for Sukoon; no Apple assets,
// names or trademarks are used.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../icon_button.dart';
import '../../colors.dart';
import '../../filled_button.dart';
import '../../icons.dart';
import '../../material.dart';
import '../../progress_indicator.dart';
import '../../outlined_button.dart';
import '../feedback/sukoon_feedback.dart';
import '../media/sukoon_media.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

/// Priority of an island notification. Higher priority interrupts lower.
enum SukoonIslandPriority { low, normal, high, critical }

/// Content shown inside [SukoonIsland].
class SukoonIslandContent {
  const SukoonIslandContent({
    required this.compact,
    this.expanded,
    this.minimal,
    this.expandedWidth = 340,
    this.expandedHeight = 150,
    this.duration = const Duration(seconds: 4),
    this.priority = SukoonIslandPriority.normal,
    this.persistent = false,
    this.onTap,
    this.id,
  });

  /// Compact pill content (icon + short text).
  final Widget compact;

  /// Rich expanded card content. Tap the pill to expand.
  final Widget? expanded;

  /// Minimal dot content (defaults to the golden seed dot).
  final Widget? minimal;

  /// Expanded card width.
  final double expandedWidth;

  /// Expanded card height.
  final double expandedHeight;

  /// Auto-dismiss delay (ignored when [persistent]).
  final Duration duration;

  /// Queue priority.
  final SukoonIslandPriority priority;

  /// Live activities stay until dismissed/updated.
  final bool persistent;

  /// Called when the compact pill is tapped (instead of expanding).
  final VoidCallback? onTap;

  /// Identity for live-activity updates.
  final String? id;
}

/// Handle for a live activity: update its content or dismiss it.
class SukoonLiveActivity {
  SukoonLiveActivity._(this.id);

  /// Activity id.
  final String id;

  /// Replace the activity content in place (morphs smoothly).
  void update(SukoonIslandContent content) =>
      SukoonIsland._controller.updateLive(id, content);

  /// End the activity.
  void dismiss() => SukoonIsland._controller.dismissId(id);
}

enum _IslandState { hidden, compact, expanded, minimal }

class _IslandController extends ChangeNotifier {
  SukoonIslandContent? current;
  _IslandState state = _IslandState.hidden;
  final List<SukoonIslandContent> _queue = <SukoonIslandContent>[];
  Timer? _timer;

  void show(SukoonIslandContent content) {
    if (current == null) {
      _present(content);
    } else if (content.priority.index > current!.priority.index &&
        !current!.persistent) {
      _queue.insert(0, current!);
      _present(content);
    } else {
      _queue.add(content);
      _queue.sort((a, b) => b.priority.index.compareTo(a.priority.index));
    }
  }

  void _present(SukoonIslandContent content) {
    current = content;
    state = _IslandState.compact;
    HapticFeedback.mediumImpact();
    SukoonSounds.instance.bloom();
    _armTimer();
    notifyListeners();
  }

  void _armTimer() {
    _timer?.cancel();
    final SukoonIslandContent? c = current;
    if (c == null || c.persistent) return;
    _timer = Timer(c.duration, dismiss);
  }

  void expand() {
    if (current?.expanded == null) return;
    state = _IslandState.expanded;
    _timer?.cancel();
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void collapse() {
    state = _IslandState.compact;
    _armTimer();
    notifyListeners();
  }

  void minimize() {
    state = _IslandState.minimal;
    notifyListeners();
  }

  void dismiss() {
    _timer?.cancel();
    current = null;
    state = _IslandState.hidden;
    notifyListeners();
    if (_queue.isNotEmpty) {
      final SukoonIslandContent next = _queue.removeAt(0);
      Future<void>.delayed(const Duration(milliseconds: 320), () {
        if (current == null) _present(next);
      });
    }
  }

  void dismissId(String id) {
    _queue.removeWhere((SukoonIslandContent c) => c.id == id);
    if (current?.id == id) dismiss();
  }

  void updateLive(String id, SukoonIslandContent content) {
    if (current?.id == id) {
      current = content;
      notifyListeners();
    } else {
      show(content);
    }
  }
}

/// Sukoon Island API — floating morphing notifications and live
/// activities at the top of the screen.
///
/// Setup (once): wrap your app with [SukoonIslandHost], or simply use
/// `SukoonApp(island: true, ...)`. Then from anywhere:
///
/// ```dart
/// SukoonIsland.success(context, 'تم الحفظ بنجاح');
/// SukoonIsland.music(context, title: 'ليلة هادئة', artist: 'سارة');
/// final timer = SukoonIsland.timer(context, duration: Duration(minutes: 5));
/// ```
abstract final class SukoonIsland {
  static final _IslandController _controller = _IslandController();

  /// Show custom island content.
  static void show(BuildContext context, SukoonIslandContent content) =>
      _controller.show(content);

  /// Start a persistent live activity; update/dismiss via the handle.
  static SukoonLiveActivity liveActivity(
    BuildContext context,
    SukoonIslandContent content,
  ) {
    final String id =
        content.id ?? 'live-${DateTime.now().microsecondsSinceEpoch}';
    _controller.show(
      SukoonIslandContent(
        compact: content.compact,
        expanded: content.expanded,
        minimal: content.minimal,
        expandedWidth: content.expandedWidth,
        expandedHeight: content.expandedHeight,
        priority: content.priority,
        persistent: true,
        onTap: content.onTap,
        id: id,
      ),
    );
    return SukoonLiveActivity._(id);
  }

  /// Dismiss the current island (next queued item appears).
  static void dismiss() => _controller.dismiss();

  /// Expand the current island.
  static void expand() => _controller.expand();

  /// Collapse to the compact pill.
  static void collapse() => _controller.collapse();

  /// Shrink to the minimal seed dot.
  static void minimize() => _controller.minimize();

  // ---------------------------------------------------------------------
  // Presets
  // ---------------------------------------------------------------------

  static Widget _row(
    IconData icon,
    String text,
    Color color, {
    Widget? trailing,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 19, color: color),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              fontFamily: SukoonType.arabicFamily,
              fontFamilyFallback: <String>[SukoonType.latinFamily],
            ),
          ),
        ),
        if (trailing != null) ...<Widget>[const SizedBox(width: 8), trailing],
      ],
    );
  }

  static TextStyle get _title => const TextStyle(
    color: Colors.white,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    fontFamily: SukoonType.arabicFamily,
    fontFamilyFallback: <String>[SukoonType.latinFamily],
  );

  static TextStyle get _sub => TextStyle(
    color: Colors.white.withValues(alpha: 0.72),
    fontSize: 13.5,
    fontFamily: SukoonType.arabicFamily,
    fontFamilyFallback: <String>[SukoonType.latinFamily],
  );

  /// Success check pill.
  static void success(BuildContext context, String message) {
    SukoonSounds.instance.success();
    show(
      context,
      SukoonIslandContent(
        compact: _row(
          Icons.check_circle_rounded,
          message,
          const Color(0xFF7FD1B9),
        ),
        expanded: _expandedSimple(
          Icons.check_circle_rounded,
          message,
          'اكتمل بنجاح',
          const Color(0xFF7FD1B9),
        ),
        expandedHeight: 118,
      ),
    );
  }

  /// Error pill.
  static void error(BuildContext context, String message) {
    SukoonSounds.instance.error();
    show(
      context,
      SukoonIslandContent(
        compact: _row(Icons.error_rounded, message, const Color(0xFFF2B8B5)),
        expanded: _expandedSimple(
          Icons.error_rounded,
          message,
          'حاول مرة أخرى',
          const Color(0xFFF2B8B5),
        ),
        expandedHeight: 118,
        priority: SukoonIslandPriority.high,
      ),
    );
  }

  static Widget _expandedSimple(
    IconData icon,
    String title,
    String subtitle,
    Color color,
  ) {
    return Row(
      children: <Widget>[
        Container(
          width: 52,
          height: 52,
          decoration: ShapeDecoration(
            color: color.withValues(alpha: 0.18),
            shape: const SukoonPetalBorder(radius: 20, seedRadius: 9),
          ),
          child: Icon(icon, color: color, size: 27),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: _title, maxLines: 2),
              const SizedBox(height: 3),
              Text(subtitle, style: _sub),
            ],
          ),
        ),
        const SukoonSeedDot(size: 7),
      ],
    );
  }

  /// Message notification with avatar and preview.
  static void message(
    BuildContext context, {
    required String sender,
    required String preview,
    VoidCallback? onTap,
  }) {
    show(
      context,
      SukoonIslandContent(
        compact: _row(
          Icons.chat_bubble_rounded,
          sender,
          const Color(0xFF7FD1B9),
          trailing: const SukoonSeedDot(size: 7),
        ),
        expanded: Row(
          children: <Widget>[
            Container(
              width: 52,
              height: 52,
              decoration: const ShapeDecoration(
                color: Color(0xFF1E4A3C),
                shape: SukoonPetalBorder(radius: 20, seedRadius: 9),
              ),
              alignment: Alignment.center,
              child: Text(
                sender.isEmpty ? 'س' : sender[0],
                style: const TextStyle(
                  color: Color(0xFFC9EAD9),
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  fontFamily: SukoonType.arabicFamily,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(sender, style: _title),
                  const SizedBox(height: 3),
                  Text(
                    preview,
                    style: _sub,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        expandedHeight: 118,
        onTap: onTap,
      ),
    );
  }

  /// Incoming call with accept/decline (expanded by default tap).
  static void incomingCall(
    BuildContext context, {
    required String caller,
    String subtitle = 'مكالمة واردة',
    VoidCallback? onAccept,
    VoidCallback? onDecline,
  }) {
    show(
      context,
      SukoonIslandContent(
        compact: _row(
          Icons.call_rounded,
          caller,
          const Color(0xFF7FD1B9),
          trailing: const _PulseDot(),
        ),
        expanded: _CallExpanded(
          caller: caller,
          subtitle: subtitle,
          onAccept: () {
            dismiss();
            onAccept?.call();
          },
          onDecline: () {
            dismiss();
            onDecline?.call();
          },
        ),
        expandedHeight: 168,
        priority: SukoonIslandPriority.critical,
        persistent: true,
      ),
    );
  }

  /// Music now-playing live activity with waveform and controls.
  static SukoonLiveActivity music(
    BuildContext context, {
    required String title,
    required String artist,
    bool playing = true,
    VoidCallback? onPlayPause,
    VoidCallback? onNext,
    VoidCallback? onPrevious,
  }) {
    return liveActivity(
      context,
      SukoonIslandContent(
        id: 'sukoon-music',
        compact: _row(
          Icons.music_note_rounded,
          title,
          const Color(0xFFE4B96E),
          trailing: const _Waveform(playing: true, compact: true),
        ),
        expanded: _MusicExpanded(
          title: title,
          artist: artist,
          playing: playing,
          onPlayPause: onPlayPause,
          onNext: onNext,
          onPrevious: onPrevious,
        ),
        expandedHeight: 182,
      ),
    );
  }

  /// Countdown timer live activity with progress ring.
  static SukoonLiveActivity timer(
    BuildContext context, {
    required Duration duration,
    String label = 'المؤقّت',
    VoidCallback? onDone,
  }) {
    return liveActivity(
      context,
      SukoonIslandContent(
        id: 'sukoon-timer',
        compact: _TimerCompact(duration: duration),
        expanded: _TimerExpanded(
          duration: duration,
          label: label,
          onDone: onDone,
        ),
        expandedHeight: 140,
      ),
    );
  }

  /// Charging / battery pill.
  static void charging(BuildContext context, {required int percent}) {
    show(
      context,
      SukoonIslandContent(
        compact: _row(Icons.bolt_rounded, '$percent%', const Color(0xFFE4B96E)),
        expanded: _expandedSimple(
          Icons.battery_charging_full_rounded,
          'جارٍ الشحن — $percent%',
          'البطارية تمتلئ بهدوء',
          const Color(0xFFE4B96E),
        ),
        expandedHeight: 118,
      ),
    );
  }

  /// Download/upload progress live activity. Update via the handle:
  /// `activity.update(...)` or call again with new [progress].
  static SukoonLiveActivity download(
    BuildContext context, {
    required String fileName,
    required double progress,
    bool upload = false,
  }) {
    final String pct = '${(progress * 100).round()}%';
    return liveActivity(
      context,
      SukoonIslandContent(
        id: 'sukoon-download',
        compact: _row(
          upload ? Icons.upload_rounded : Icons.download_rounded,
          pct,
          const Color(0xFF7FD1B9),
        ),
        expanded: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  upload ? Icons.upload_rounded : Icons.download_rounded,
                  color: const Color(0xFF7FD1B9),
                  size: 24,
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(fileName, style: _title, maxLines: 1)),
                Text(pct, style: _title),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: progress.clamp(0, 1),
                minHeight: 9,
                backgroundColor: Colors.white.withValues(alpha: 0.16),
                color: const Color(0xFF7FD1B9),
              ),
            ),
            const SizedBox(height: 10),
            Text(upload ? 'جارٍ الرفع…' : 'جارٍ التنزيل…', style: _sub),
          ],
        ),
        expandedHeight: 140,
      ),
    );
  }

  /// Navigation direction pill.
  static void navigation(
    BuildContext context, {
    required String instruction,
    required String distance,
    IconData icon = Icons.turn_right_rounded,
  }) {
    show(
      context,
      SukoonIslandContent(
        compact: _row(icon, distance, const Color(0xFF7FD1B9)),
        expanded: _expandedSimple(
          icon,
          instruction,
          'بعد $distance',
          const Color(0xFF7FD1B9),
        ),
        expandedHeight: 118,
        priority: SukoonIslandPriority.high,
      ),
    );
  }

  /// Recording indicator live activity.
  static SukoonLiveActivity recording(
    BuildContext context, {
    String label = 'جارٍ التسجيل',
  }) {
    return liveActivity(
      context,
      SukoonIslandContent(
        id: 'sukoon-recording',
        compact: _row(
          Icons.fiber_manual_record_rounded,
          label,
          const Color(0xFFF2B8B5),
          trailing: const _PulseDot(color: Color(0xFFF2B8B5)),
        ),
        expanded: _expandedSimple(
          Icons.mic_rounded,
          label,
          'اضغط للإيقاف',
          const Color(0xFFF2B8B5),
        ),
        expandedHeight: 118,
        onTap: dismiss,
      ),
    );
  }

  /// Unlock-style check (face/fingerprint confirmed).
  static void unlock(BuildContext context, {String label = 'تم الفتح'}) {
    SukoonSounds.instance.success();
    show(
      context,
      SukoonIslandContent(
        compact: _row(Icons.lock_open_rounded, label, const Color(0xFF7FD1B9)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Share / receive pill.
  static void share(
    BuildContext context, {
    required String from,
    required String item,
    VoidCallback? onAccept,
  }) {
    show(
      context,
      SukoonIslandContent(
        compact: _row(Icons.ios_share_rounded, from, const Color(0xFFE4B96E)),
        expanded: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('$from يشارك معك', style: _title),
            const SizedBox(height: 4),
            Text(item, style: _sub),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      dismiss();
                      onAccept?.call();
                    },
                    child: const Text('قبول'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: dismiss,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.35),
                      ),
                    ),
                    child: const Text('رفض'),
                  ),
                ),
              ],
            ),
          ],
        ),
        expandedHeight: 168,
        priority: SukoonIslandPriority.high,
      ),
    );
  }

  /// Silent-mode toggle pill.
  static void silentMode(BuildContext context, {required bool on}) {
    show(
      context,
      SukoonIslandContent(
        compact: _row(
          on ? Icons.notifications_off_rounded : Icons.notifications_rounded,
          on ? 'الصامت مفعّل' : 'الصامت متوقف',
          const Color(0xFFE4B96E),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot({this.color = const Color(0xFF7FD1B9)});

  final Color color;

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.35, end: 1).animate(_controller),
      child: SukoonSeedDot(size: 8, color: widget.color),
    );
  }
}

class _Waveform extends StatefulWidget {
  const _Waveform({required this.playing, this.compact = false});

  final bool playing;
  final bool compact;

  @override
  State<_Waveform> createState() => _WaveformState();
}

class _WaveformState extends State<_Waveform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.playing) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_Waveform old) {
    super.didUpdateWidget(old);
    if (widget.playing && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.playing) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int bars = widget.compact ? 4 : 18;
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            for (int i = 0; i < bars; i++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 1.4),
                width: 3,
                height: widget.compact
                    ? 6 +
                          9 *
                              (0.5 +
                                  0.5 *
                                      math.sin(
                                        _controller.value * math.pi * 2 +
                                            i * 1.3,
                                      ))
                    : 8 +
                          20 *
                              (0.5 +
                                  0.5 *
                                      math.sin(
                                        _controller.value * math.pi * 2 +
                                            i * 0.9,
                                      )),
                decoration: BoxDecoration(
                  color: const Color(0xFFE4B96E),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CallExpanded extends StatelessWidget {
  const _CallExpanded({
    required this.caller,
    required this.subtitle,
    required this.onAccept,
    required this.onDecline,
  });

  final String caller;
  final String subtitle;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 52,
              height: 52,
              decoration: const ShapeDecoration(
                color: Color(0xFF1E4A3C),
                shape: SukoonPetalBorder(radius: 20, seedRadius: 9),
              ),
              alignment: Alignment.center,
              child: Text(
                caller.isEmpty ? 'س' : caller[0],
                style: const TextStyle(
                  color: Color(0xFFC9EAD9),
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  fontFamily: SukoonType.arabicFamily,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(caller, style: SukoonIsland._title),
                  const SizedBox(height: 3),
                  Text(subtitle, style: SukoonIsland._sub),
                ],
              ),
            ),
            const _PulseDot(),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            Expanded(
              child: FilledButton.icon(
                onPressed: onAccept,
                icon: const Icon(Icons.call_rounded, size: 19),
                label: const Text('رد'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2FA36B),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: onDecline,
                icon: const Icon(Icons.call_end_rounded, size: 19),
                label: const Text('رفض'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFB3261E),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MusicExpanded extends StatefulWidget {
  const _MusicExpanded({
    required this.title,
    required this.artist,
    required this.playing,
    this.onPlayPause,
    this.onNext,
    this.onPrevious,
  });

  final String title;
  final String artist;
  final bool playing;
  final VoidCallback? onPlayPause;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;

  @override
  State<_MusicExpanded> createState() => _MusicExpandedState();
}

class _MusicExpandedState extends State<_MusicExpanded> {
  late bool _playing = widget.playing;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 56,
              height: 56,
              decoration: const ShapeDecoration(
                gradient: LinearGradient(
                  colors: <Color>[Color(0xFF0B6552), Color(0xFF1E4A3C)],
                ),
                shape: SukoonPetalBorder(radius: 20, seedRadius: 9),
              ),
              child: const Icon(
                Icons.music_note_rounded,
                color: Color(0xFFE4B96E),
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(widget.title, style: SukoonIsland._title, maxLines: 1),
                  const SizedBox(height: 3),
                  Text(widget.artist, style: SukoonIsland._sub),
                ],
              ),
            ),
            _Waveform(playing: _playing, compact: true),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            IconButton(
              onPressed: widget.onPrevious,
              icon: const Icon(
                Icons.skip_previous_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: 10),
            SukoonPressable(
              onTap: () {
                HapticFeedback.mediumImpact();
                setState(() => _playing = !_playing);
                widget.onPlayPause?.call();
              },
              child: Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: const Color(0xFF0C1712),
                  size: 30,
                ),
              ),
            ),
            const SizedBox(width: 10),
            IconButton(
              onPressed: widget.onNext,
              icon: const Icon(
                Icons.skip_next_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TimerCompact extends StatefulWidget {
  const _TimerCompact({required this.duration});

  final Duration duration;

  @override
  State<_TimerCompact> createState() => _TimerCompactState();
}

class _TimerCompactState extends State<_TimerCompact> {
  late int _seconds = widget.duration.inSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _seconds <= 0) return;
      setState(() => _seconds--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int m = _seconds ~/ 60;
    final int s = _seconds % 60;
    return SukoonIsland._row(
      Icons.timer_rounded,
      '$m:${s.toString().padLeft(2, '0')}',
      const Color(0xFFE4B96E),
    );
  }
}

class _TimerExpanded extends StatefulWidget {
  const _TimerExpanded({
    required this.duration,
    required this.label,
    this.onDone,
  });

  final Duration duration;
  final String label;
  final VoidCallback? onDone;

  @override
  State<_TimerExpanded> createState() => _TimerExpandedState();
}

class _TimerExpandedState extends State<_TimerExpanded> {
  late int _seconds = widget.duration.inSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_seconds <= 1) {
        _timer?.cancel();
        setState(() => _seconds = 0);
        SukoonSounds.instance.success();
        widget.onDone?.call();
      } else {
        setState(() => _seconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int m = _seconds ~/ 60;
    final int s = _seconds % 60;
    final double progress = widget.duration.inSeconds == 0
        ? 1
        : 1 - _seconds / widget.duration.inSeconds;
    return Row(
      children: <Widget>[
        SukoonProgressRing(
          value: progress,
          size: 84,
          center: Text(
            '$m:${s.toString().padLeft(2, '0')}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(widget.label, style: SukoonIsland._title),
              const SizedBox(height: 4),
              Text('الوقت المتبقي', style: SukoonIsland._sub),
            ],
          ),
        ),
        IconButton(
          onPressed: SukoonIsland.dismiss,
          icon: const Icon(Icons.close_rounded, color: Colors.white70),
        ),
      ],
    );
  }
}

/// Host that renders the island above your app. Wrap your home (or use
/// `SukoonApp(island: true)` which does it for you).
class SukoonIslandHost extends StatelessWidget {
  const SukoonIslandHost({super.key, required this.child});

  /// App content below the island.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(children: <Widget>[child, const _IslandLayer()]);
  }
}

class _IslandLayer extends StatelessWidget {
  const _IslandLayer();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: SukoonIsland._controller,
      builder: (BuildContext context, _) {
        final _IslandController controller = SukoonIsland._controller;
        final SukoonIslandContent? content = controller.current;
        final double top = MediaQuery.paddingOf(context).top + 10;
        final bool hidden =
            content == null || controller.state == _IslandState.hidden;
        final bool expanded = controller.state == _IslandState.expanded;
        final bool minimal = controller.state == _IslandState.minimal;
        final double width = hidden
            ? 120
            : minimal
            ? 46
            : expanded
            ? content.expandedWidth.clamp(
                0,
                MediaQuery.sizeOf(context).width - 24,
              )
            : 230;
        final double height = hidden
            ? 36
            : minimal
            ? 36
            : expanded
            ? content.expandedHeight
            : 46;
        return Positioned(
          top: top,
          left: 0,
          right: 0,
          child: Center(
            child: AnimatedSlide(
              offset: hidden ? const Offset(0, -2.2) : Offset.zero,
              duration: SukoonMotion.settle,
              curve: SukoonMotion.bloomCurve,
              child: AnimatedOpacity(
                opacity: hidden ? 0 : 1,
                duration: SukoonMotion.quick,
                child: GestureDetector(
                  onTap: () {
                    if (content == null) return;
                    if (minimal) {
                      controller.collapse();
                    } else if (expanded) {
                      controller.collapse();
                    } else if (content.onTap != null) {
                      content.onTap!();
                    } else {
                      controller.expand();
                    }
                  },
                  onLongPress: controller.expand,
                  onVerticalDragEnd: (DragEndDetails details) {
                    if ((details.primaryVelocity ?? 0) < -220) {
                      controller.dismiss();
                    } else if ((details.primaryVelocity ?? 0) > 220) {
                      controller.expand();
                    }
                  },
                  child: AnimatedContainer(
                    duration: SukoonMotion.settle,
                    curve: SukoonMotion.bloomCurve,
                    width: width,
                    height: height,
                    padding: EdgeInsets.symmetric(
                      horizontal: expanded ? 20 : 16,
                      vertical: expanded ? 16 : 0,
                    ),
                    decoration: ShapeDecoration(
                      color: const Color(0xF20C1712),
                      shape: SukoonPetalBorder(
                        radius: expanded ? 34 : 26,
                        seedRadius: expanded ? 14 : 26,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                      shadows: <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: content == null
                        ? const SizedBox.shrink()
                        : Material(
                            type: MaterialType.transparency,
                            child: DefaultTextStyle(
                              style: const TextStyle(
                                color: Colors.white,
                                decoration: TextDecoration.none,
                                fontFamily: SukoonType.arabicFamily,
                                fontFamilyFallback: <String>[
                                  SukoonType.latinFamily,
                                ],
                              ),
                              child: _islandBody(
                                controller,
                                content,
                                expanded,
                                minimal,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

Widget _islandBody(
  _IslandController controller,
  SukoonIslandContent content,
  bool expanded,
  bool minimal,
) {
  return AnimatedSwitcher(
    duration: SukoonMotion.bloom,
    switchInCurve: SukoonMotion.bloomCurve,
    transitionBuilder: (Widget child, Animation<double> anim) {
      return FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1).animate(anim),
          child: child,
        ),
      );
    },
    child: KeyedSubtree(
      key: ValueKey<String>('${content.id}-${controller.state}'),
      child: minimal
          ? Center(child: content.minimal ?? const SukoonSeedDot(size: 9))
          : expanded
          ? (content.expanded ?? content.compact)
          : Center(child: content.compact),
    ),
  );
}
