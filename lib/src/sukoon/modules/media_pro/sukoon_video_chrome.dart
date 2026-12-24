// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 media pro: video player chrome — play/pause, seek bar with a
// buffered track, playback-speed menu, captions toggle, fullscreen action
// and a title gradient. The chrome is player-agnostic: the host owns the
// real player and mirrors its state in, reacting to the callbacks.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../colors.dart';
import '../../../icons.dart';
import '../../../ink_well.dart';
import '../../../material.dart';
import '../../app/sukoon_app.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';

/// حالة التشغيل المعروضة في واجهة الفيديو.
///
/// Playback state mirrored into [SukoonVideoChrome] by the host player.
enum SukoonVideoPlaybackState {
  /// متوقف مؤقتًا — paused, ready to play.
  paused,

  /// يعمل — actively playing.
  playing,

  /// يُحمّل — buffering / loading.
  buffering,

  /// انتهى — reached the end.
  ended,
}

/// واجهة تحكّم فيديو كاملة: تشغيل/إيقاف، شريط تقدّم مع التخزين المؤقت،
/// قائمة سرعة، ترجمة، ملء الشاشة، وتدرّج عنوان.
///
/// Full video-player chrome over any [child] surface (a real player view,
/// a poster image, …). The host owns playback; this widget renders the
/// controls, auto-hides them while playing, supports tap-to-toggle,
/// double-tap ±10s seek, drag-to-scrub with a time bubble, a speed menu,
/// a captions toggle that renders [captionText], and a fullscreen action.
///
/// ```dart
/// SukoonVideoChrome(
///   title: 'درس اليوم',
///   position: pos, duration: dur, buffered: buf,
///   state: playing ? SukoonVideoPlaybackState.playing
///                  : SukoonVideoPlaybackState.paused,
///   onPlayPause: toggle, onSeek: seekTo, onSpeedChanged: setSpeed,
///   onFullscreen: goFullscreen,
///   child: MyPlayerView(),
/// )
/// ```
class SukoonVideoChrome extends StatefulWidget {
  const SukoonVideoChrome({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.buffered = Duration.zero,
    this.state = SukoonVideoPlaybackState.paused,
    this.speed = 1.0,
    this.speeds = const <double>[0.5, 0.75, 1.0, 1.25, 1.5, 2.0],
    this.captionsOn = false,
    this.captionText,
    this.aspectRatio = 16 / 9,
    this.autoHideAfter = const Duration(seconds: 3),
    this.onPlayPause,
    this.onSeek,
    this.onSpeedChanged,
    this.onCaptionsChanged,
    this.onFullscreen,
    this.onSkipBack,
    this.onSkipForward,
  });

  /// سطح الفيديو نفسه — the video surface under the chrome.
  final Widget child;

  /// عنوان يظهر فوق تدرّج علوي — title over the top gradient.
  final String? title;

  /// سطر فرعي تحت العنوان — secondary line under [title].
  final String? subtitle;

  /// الموضع الحالي — current playback position.
  final Duration position;

  /// المدة الكلية — total duration (zero = unknown / live).
  final Duration duration;

  /// ما تم تحميله مؤقتًا — buffered-up-to position.
  final Duration buffered;

  /// حالة التشغيل — playback state.
  final SukoonVideoPlaybackState state;

  /// سرعة التشغيل الحالية — current playback speed.
  final double speed;

  /// السرعات المتاحة في القائمة — speeds offered in the menu.
  final List<double> speeds;

  /// هل الترجمة مفعّلة — whether captions are enabled.
  final bool captionsOn;

  /// نص الترجمة الحالي — current caption line, shown when enabled.
  final String? captionText;

  /// نسبة العرض إلى الارتفاع — surface aspect ratio.
  final double aspectRatio;

  /// إخفاء عناصر التحكم بعد هذه المدة أثناء التشغيل.
  ///
  /// Controls auto-hide after this long while playing.
  final Duration autoHideAfter;

  /// تبديل التشغيل/الإيقاف — play/pause toggle requested.
  final VoidCallback? onPlayPause;

  /// طلب الانتقال لموضع — seek requested (scrub end / double-tap skip).
  final ValueChanged<Duration>? onSeek;

  /// تغيّرت السرعة — a new speed was picked.
  final ValueChanged<double>? onSpeedChanged;

  /// تبدّلت الترجمة — captions toggled.
  final ValueChanged<bool>? onCaptionsChanged;

  /// طلب ملء الشاشة — fullscreen requested.
  final VoidCallback? onFullscreen;

  /// تخطّي للخلف — skip-back requested (defaults to seek −10s).
  final VoidCallback? onSkipBack;

  /// تخطّي للأمام — skip-forward requested (defaults to seek +10s).
  final VoidCallback? onSkipForward;

  @override
  State<SukoonVideoChrome> createState() => _SukoonVideoChromeState();
}

class _SukoonVideoChromeState extends State<SukoonVideoChrome> {
  bool _controlsVisible = true;
  bool _speedMenuOpen = false;
  double? _scrubFraction;
  Timer? _hideTimer;
  String? _flashLabel;
  Timer? _flashTimer;

  bool get _playing => widget.state == SukoonVideoPlaybackState.playing;

  double get _fraction {
    if (_scrubFraction != null) return _scrubFraction!;
    final int total = widget.duration.inMilliseconds;
    if (total <= 0) return 0;
    return (widget.position.inMilliseconds / total).clamp(0.0, 1.0);
  }

  double get _bufferedFraction {
    final int total = widget.duration.inMilliseconds;
    if (total <= 0) return 0;
    return (widget.buffered.inMilliseconds / total).clamp(0.0, 1.0);
  }

  Duration get _shownPosition {
    if (_scrubFraction == null) return widget.position;
    return Duration(
      milliseconds: (widget.duration.inMilliseconds * _scrubFraction!).round(),
    );
  }

  @override
  void initState() {
    super.initState();
    _scheduleHide();
  }

  @override
  void didUpdateWidget(SukoonVideoChrome oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      if (_playing) {
        _scheduleHide();
      } else {
        _hideTimer?.cancel();
        _controlsVisible = true;
      }
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _flashTimer?.cancel();
    super.dispose();
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    if (!_playing || MediaQuery.disableAnimationsOf(context)) return;
    _hideTimer = Timer(widget.autoHideAfter, () {
      if (mounted && _playing && !_speedMenuOpen && _scrubFraction == null) {
        setState(() => _controlsVisible = false);
      }
    });
  }

  void _poke() {
    setState(() => _controlsVisible = true);
    _scheduleHide();
  }

  void _flash(String label) {
    _flashTimer?.cancel();
    setState(() => _flashLabel = label);
    _flashTimer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _flashLabel = null);
    });
  }

  void _togglePlay() {
    HapticFeedback.selectionClick();
    _flash(_playing ? 'إيقاف مؤقت' : 'تشغيل');
    widget.onPlayPause?.call();
    _poke();
  }

  void _skip(bool forward) {
    HapticFeedback.selectionClick();
    _flash(forward ? '+١٠ ثوانٍ' : '−١٠ ثوانٍ');
    if (forward) {
      if (widget.onSkipForward != null) {
        widget.onSkipForward!();
      } else {
        widget.onSeek?.call(
          _clampPos(widget.position + const Duration(seconds: 10)),
        );
      }
    } else {
      if (widget.onSkipBack != null) {
        widget.onSkipBack!();
      } else {
        widget.onSeek?.call(
          _clampPos(widget.position - const Duration(seconds: 10)),
        );
      }
    }
    _poke();
  }

  Duration _clampPos(Duration d) {
    if (d < Duration.zero) return Duration.zero;
    if (widget.duration > Duration.zero && d > widget.duration) {
      return widget.duration;
    }
    return d;
  }

  static String _fmt(Duration d) {
    final int h = d.inHours;
    final int m = d.inMinutes.remainder(60);
    final int s = d.inSeconds.remainder(60);
    String two(int v) => v.toString().padLeft(2, '0');
    final String core = h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
    return core.replaceAllMapped(
      RegExp('[0-9]'),
      (Match m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)],
    );
  }

  static String _speedLabel(double s) {
    final String raw = s == s.roundToDouble()
        ? s.toStringAsFixed(0)
        : s.toString().replaceAll(RegExp(r'0+$'), '');
    return '${raw.replaceAll('.', '٫').replaceAllMapped(RegExp('[0-9]'), (Match m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)])}×';
  }

  @override
  Widget build(BuildContext context) {
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      container: true,
      label: 'مشغّل فيديو${widget.title != null ? ': ${widget.title}' : ''}',
      child: AspectRatio(
        aspectRatio: widget.aspectRatio,
        child: ClipRRect(
          borderRadius: SukoonRadius.petal,
          child: ColoredBox(
            color: Colors.black,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                widget.child,
                // Tap layer: single tap toggles controls, double-tap sides skip.
                Positioned.fill(
                  child: Row(
                    children: <Widget>[
                      Expanded(child: _tapZone(forward: false)),
                      Expanded(child: _tapZone(forward: true)),
                    ],
                  ),
                ),
                if (_flashLabel != null)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SukoonSpacing.md,
                        vertical: SukoonSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(SukoonRadius.pill),
                      ),
                      child: Text(
                        _flashLabel!,
                        style: context.textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                if (widget.captionsOn &&
                    (widget.captionText?.isNotEmpty ?? false))
                  PositionedDirectional(
                    start: SukoonSpacing.lg,
                    end: SukoonSpacing.lg,
                    bottom: 76,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: SukoonSpacing.sm,
                          vertical: SukoonSpacing.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(SukoonRadius.xs),
                        ),
                        child: Text(
                          widget.captionText!,
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                AnimatedOpacity(
                  opacity: _controlsVisible ? 1 : 0,
                  duration: reduce ? Duration.zero : SukoonMotion.quick,
                  child: IgnorePointer(
                    ignoring: !_controlsVisible,
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        _topGradient(context),
                        _centerControls(context),
                        _bottomBar(context),
                      ],
                    ),
                  ),
                ),
                if (_speedMenuOpen) _speedMenu(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tapZone({required bool forward}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (_speedMenuOpen) {
          setState(() => _speedMenuOpen = false);
          return;
        }
        setState(() => _controlsVisible = !_controlsVisible);
        if (_controlsVisible) _scheduleHide();
      },
      onDoubleTap: () => _skip(forward),
      child: const SizedBox.expand(),
    );
  }

  Widget _topGradient(BuildContext context) {
    if (widget.title == null && widget.subtitle == null) {
      return const SizedBox.shrink();
    }
    return PositionedDirectional(
      start: 0,
      end: 0,
      top: 0,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(
          SukoonSpacing.lg,
          SukoonSpacing.md,
          SukoonSpacing.lg,
          SukoonSpacing.xl,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Colors.black.withValues(alpha: 0.65),
              Colors.black.withValues(alpha: 0),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (widget.title != null)
              Text(
                widget.title!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
            if (widget.subtitle != null)
              Text(
                widget.subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _centerControls(BuildContext context) {
    final bool buffering = widget.state == SukoonVideoPlaybackState.buffering;
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _roundButton(
            icon: Icons.replay_10,
            label: 'رجوع ١٠ ثوانٍ',
            size: 48,
            onTap: () => _skip(false),
          ),
          const SizedBox(width: SukoonSpacing.xl),
          if (buffering)
            const SizedBox(
              width: 72,
              height: 72,
              child: Center(child: SukoonSeedLoader(size: 40)),
            )
          else
            _roundButton(
              icon: _playing ? Icons.pause : Icons.play_arrow,
              label: _playing ? 'إيقاف مؤقت' : 'تشغيل',
              size: 72,
              iconSize: 40,
              seed: true,
              onTap: _togglePlay,
            ),
          const SizedBox(width: SukoonSpacing.xl),
          _roundButton(
            icon: Icons.forward_10,
            label: 'تقديم ١٠ ثوانٍ',
            size: 48,
            onTap: () => _skip(true),
          ),
        ],
      ),
    );
  }

  Widget _roundButton({
    required IconData icon,
    required String label,
    required double size,
    double iconSize = 26,
    bool seed = false,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: seed
            ? SukoonColors.lightSeed.withValues(alpha: 0.92)
            : Colors.black.withValues(alpha: 0.45),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(
              icon,
              size: iconSize,
              color: seed ? Colors.black : Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _bottomBar(BuildContext context) {
    return PositionedDirectional(
      start: 0,
      end: 0,
      bottom: 0,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(
          SukoonSpacing.md,
          SukoonSpacing.xl,
          SukoonSpacing.md,
          SukoonSpacing.sm,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: <Color>[
              Colors.black.withValues(alpha: 0.7),
              Colors.black.withValues(alpha: 0),
            ],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _seekBar(context),
            const SizedBox(height: SukoonSpacing.xxs),
            Row(
              children: <Widget>[
                _iconAction(
                  icon: _playing ? Icons.pause : Icons.play_arrow,
                  label: _playing ? 'إيقاف مؤقت' : 'تشغيل',
                  onTap: _togglePlay,
                ),
                Text(
                  '${_fmt(_shownPosition)} / ${_fmt(widget.duration)}',
                  style: context.textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                _iconAction(
                  icon: Icons.speed,
                  label: 'سرعة التشغيل ${_speedLabel(widget.speed)}',
                  text: _speedLabel(widget.speed),
                  onTap: () {
                    setState(() => _speedMenuOpen = !_speedMenuOpen);
                    _poke();
                  },
                ),
                _iconAction(
                  icon: widget.captionsOn
                      ? Icons.closed_caption
                      : Icons.closed_caption_outlined,
                  label: widget.captionsOn ? 'إيقاف الترجمة' : 'تشغيل الترجمة',
                  active: widget.captionsOn,
                  onTap: () {
                    widget.onCaptionsChanged?.call(!widget.captionsOn);
                    _poke();
                  },
                ),
                _iconAction(
                  icon: Icons.fullscreen,
                  label: 'ملء الشاشة',
                  onTap: () {
                    widget.onFullscreen?.call();
                    _poke();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconAction({
    required IconData icon,
    required String label,
    String? text,
    bool active = false,
    required VoidCallback onTap,
  }) {
    final Color fg = active ? SukoonColors.lightSeed : Colors.white;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(SukoonRadius.pill),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SukoonSpacing.xs,
              vertical: SukoonSpacing.xs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: 22, color: fg),
                if (text != null) ...<Widget>[
                  const SizedBox(width: SukoonSpacing.xxs),
                  Text(
                    text,
                    style: context.textTheme.labelMedium?.copyWith(color: fg),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _seekBar(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      slider: true,
      label: 'شريط التقدم',
      value: '${_fmt(_shownPosition)} من ${_fmt(widget.duration)}',
      increasedValue: _fmt(
        _clampPos(_shownPosition + const Duration(seconds: 10)),
      ),
      decreasedValue: _fmt(
        _clampPos(_shownPosition - const Duration(seconds: 10)),
      ),
      onIncrease: () => _skip(true),
      onDecrease: () => _skip(false),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double width = constraints.maxWidth;
          double fractionAt(double dx) {
            final double raw = (dx / width).clamp(0.0, 1.0);
            return rtl ? 1 - raw : raw;
          }

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (DragStartDetails d) {
              _hideTimer?.cancel();
              setState(() => _scrubFraction = fractionAt(d.localPosition.dx));
            },
            onHorizontalDragUpdate: (DragUpdateDetails d) {
              setState(() => _scrubFraction = fractionAt(d.localPosition.dx));
            },
            onHorizontalDragEnd: (DragEndDetails d) {
              final double f = _scrubFraction ?? _fraction;
              setState(() => _scrubFraction = null);
              widget.onSeek?.call(
                Duration(
                  milliseconds: (widget.duration.inMilliseconds * f).round(),
                ),
              );
              _poke();
            },
            onTapDown: (TapDownDetails d) {
              final double f = fractionAt(d.localPosition.dx);
              widget.onSeek?.call(
                Duration(
                  milliseconds: (widget.duration.inMilliseconds * f).round(),
                ),
              );
              _poke();
            },
            child: SizedBox(
              height: 28,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  CustomPaint(
                    size: Size(width, 28),
                    painter: _SeekPainter(
                      fraction: _fraction,
                      buffered: _bufferedFraction,
                      rtl: rtl,
                      active: SukoonColors.lightSeed,
                      scrubbing: _scrubFraction != null,
                    ),
                  ),
                  if (_scrubFraction != null)
                    PositionedDirectional(
                      start: (width * _fraction - 28).clamp(0.0, width - 56),
                      top: 0,
                      child: Container(
                        width: 56,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(SukoonRadius.xs),
                        ),
                        child: Text(
                          _fmt(_shownPosition),
                          style: context.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _speedMenu(BuildContext context) {
    final colors = context.colors;
    return PositionedDirectional(
      end: SukoonSpacing.md,
      bottom: 84,
      child: Material(
        color: colors.surfaceContainerHigh,
        elevation: SukoonElevation.floating,
        shape: SukoonPetalBorder(
          side: BorderSide(color: colors.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: SukoonSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SukoonSpacing.md,
                  vertical: SukoonSpacing.xxs,
                ),
                child: Text(
                  'سرعة التشغيل',
                  style: context.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              for (final double s in widget.speeds)
                InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _speedMenuOpen = false);
                    widget.onSpeedChanged?.call(s);
                    _poke();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SukoonSpacing.md,
                      vertical: SukoonSpacing.xs,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          s == widget.speed ? Icons.check : Icons.remove,
                          size: 18,
                          color: s == widget.speed
                              ? colors.primary
                              : Colors.transparent,
                        ),
                        const SizedBox(width: SukoonSpacing.xs),
                        Text(
                          _speedLabel(s),
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurface,
                            fontWeight: s == widget.speed
                                ? FontWeight.w700
                                : FontWeight.w400,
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
    );
  }
}

class _SeekPainter extends CustomPainter {
  const _SeekPainter({
    required this.fraction,
    required this.buffered,
    required this.rtl,
    required this.active,
    required this.scrubbing,
  });

  final double fraction;
  final double buffered;
  final bool rtl;
  final Color active;
  final bool scrubbing;

  @override
  void paint(Canvas canvas, Size size) {
    final double cy = size.height / 2 + 6;
    final double h = scrubbing ? 6 : 4;
    final RRect track = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, cy - h / 2, size.width, h),
      Radius.circular(h / 2),
    );
    canvas.drawRRect(
      track,
      Paint()..color = Colors.white.withValues(alpha: 0.28),
    );
    void bar(double f, Color color) {
      if (f <= 0) return;
      final double w = size.width * f.clamp(0.0, 1.0);
      final double x = rtl ? size.width - w : 0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, cy - h / 2, w, h),
          Radius.circular(h / 2),
        ),
        Paint()..color = color,
      );
    }

    bar(buffered, Colors.white.withValues(alpha: 0.55));
    bar(fraction, active);
    final double thumbX = rtl
        ? size.width * (1 - fraction.clamp(0.0, 1.0))
        : size.width * fraction.clamp(0.0, 1.0);
    final double r = scrubbing ? 9 : 7;
    // Seed dot thumb: golden core with a soft halo.
    canvas.drawCircle(
      Offset(thumbX, cy),
      r + 4,
      Paint()..color = active.withValues(alpha: 0.3),
    );
    canvas.drawCircle(Offset(thumbX, cy), r, Paint()..color = active);
    canvas.drawCircle(
      Offset(thumbX, cy),
      math.max(2.0, r * 0.4),
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_SeekPainter old) =>
      old.fraction != fraction ||
      old.buffered != buffered ||
      old.rtl != rtl ||
      old.scrubbing != scrubbing;
}
