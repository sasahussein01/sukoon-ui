// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// موجات صوتية بهوية سكون: مسجّل ومشغّل رسائل صوتية (audio_waveforms).
// Sukoon voice waveforms (audio_waveforms ^3.0): voice-note recorder
// + player UI in Sukoon identity, guarded — permission denial or a
// missing file shows the calm error seed, never a crash. Plus a pure
// bars widget for mock/preview waveforms (no plugin needed).

import 'dart:async';
import 'dart:math' as math;

import 'package:audio_waveforms/audio_waveforms.dart' as aw;
import 'package:sukoon_ui/sukoon_ui.dart';

import 'sukoon_media_common.dart';

/// Normalize raw amplitude samples (any scale) to 0..1 bars.
/// Pure + testable; empty input yields a calm flat seed line.
List<double> sukoonNormalizeWaveform(List<double> samples, {int bars = 36}) {
  if (bars <= 0) return const <double>[];
  if (samples.isEmpty) return List<double>.filled(bars, 0.08);
  final double peak = samples.fold<double>(
    0,
    (double m, double v) => math.max(m, v.abs()),
  );
  if (peak == 0) return List<double>.filled(bars, 0.08);
  final List<double> out = <double>[];
  for (int i = 0; i < bars; i++) {
    final int start = (i * samples.length / bars).floor();
    final int end = math.max(
      start + 1,
      ((i + 1) * samples.length / bars).ceil(),
    );
    double bucket = 0;
    for (int j = start; j < end && j < samples.length; j++) {
      bucket = math.max(bucket, samples[j].abs());
    }
    out.add((0.08 + 0.92 * (bucket / peak)).clamp(0.0, 1.0));
  }
  return out;
}

/// Deterministic demo waveform (seeded) for previews/tests.
List<double> sukoonDemoWaveform({int bars = 36, int seed = 7}) {
  final math.Random random = math.Random(seed);
  return List<double>.generate(bars, (int i) {
    final double envelope = math.sin(i / bars * math.pi);
    return (0.15 + 0.75 * envelope * (0.4 + random.nextDouble() * 0.6)).clamp(
      0.0,
      1.0,
    );
  });
}

/// أشرطة موجة صوتية نقية — pure waveform bars (no plugin).
///
/// [progress] 0..1 colors played bars with the primary color; tap/drag
/// seeks when [onSeek] is set. RTL-aware: bars grow from the start.
class SukoonWaveformBars extends StatelessWidget {
  const SukoonWaveformBars({
    super.key,
    required this.bars,
    this.progress = 0,
    this.height = 40,
    this.onSeek,
    this.playedColor,
    this.remainingColor,
  });

  /// Normalized 0..1 bar heights (see [sukoonNormalizeWaveform]).
  final List<double> bars;
  final double progress;
  final double height;
  final ValueChanged<double>? onSeek;
  final Color? playedColor;
  final Color? remainingColor;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : 280;
        Widget barsWidget = CustomPaint(
          size: Size(width, height),
          painter: _WaveformBarsPainter(
            bars: bars,
            progress: progress.clamp(0.0, 1.0),
            played: playedColor ?? colors.primary,
            remaining:
                remainingColor ??
                colors.onSurfaceVariant.withValues(alpha: 0.35),
            rtl: rtl,
          ),
        );
        if (onSeek != null) {
          void seekAt(double dx) {
            double fraction = (dx / width).clamp(0.0, 1.0);
            if (rtl) fraction = 1 - fraction;
            onSeek!(fraction);
          }

          barsWidget = GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (TapDownDetails d) => seekAt(d.localPosition.dx),
            onHorizontalDragUpdate: (DragUpdateDetails d) =>
                seekAt(d.localPosition.dx),
            child: barsWidget,
          );
        }
        return SizedBox(width: width, height: height, child: barsWidget);
      },
    );
  }
}

class _WaveformBarsPainter extends CustomPainter {
  const _WaveformBarsPainter({
    required this.bars,
    required this.progress,
    required this.played,
    required this.remaining,
    required this.rtl,
  });

  final List<double> bars;
  final double progress;
  final Color played;
  final Color remaining;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;
    final double slot = size.width / bars.length;
    final double barWidth = math.max(2.0, slot * 0.55);
    final Paint paint = Paint()..strokeCap = StrokeCap.round;
    for (int i = 0; i < bars.length; i++) {
      final double fraction = (i + 0.5) / bars.length;
      paint.color = fraction <= progress ? played : remaining;
      paint.strokeWidth = barWidth;
      final double x = rtl ? size.width - slot * (i + 0.5) : slot * (i + 0.5);
      final double h = math.max(3.0, bars[i].clamp(0.0, 1.0) * size.height);
      canvas.drawLine(
        Offset(x, (size.height - h) / 2),
        Offset(x, (size.height + h) / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_WaveformBarsPainter old) =>
      old.bars != bars ||
      old.progress != progress ||
      old.played != played ||
      old.remaining != remaining ||
      old.rtl != rtl;
}

/// نتيجة تسجيل رسالة صوتية — finished voice-note recording.
@immutable
class SukoonVoiceNoteResult {
  const SukoonVoiceNoteResult({
    required this.path,
    required this.duration,
    this.waveform = const <double>[],
  });

  final String path;
  final Duration duration;

  /// Normalized bars captured while recording (may be empty).
  final List<double> waveform;
}

/// مسجّل رسائل صوتية بالموجات — waveform voice-note recorder.
///
/// Uses audio_waveforms' own recorder (mic permission requested by
/// the plugin; denial shows an Arabic error seed with retry).
/// [onRecorded] receives path + duration; [path] optionally pins the
/// output file (host should pass an app-documents path).
///
/// Native setup: Android `RECORD_AUDIO` permission, iOS
/// `NSMicrophoneUsageDescription` (see README).
class SukoonVoiceWaveformRecorder extends StatefulWidget {
  const SukoonVoiceWaveformRecorder({
    super.key,
    required this.onRecorded,
    this.path,
    this.maxDuration = const Duration(minutes: 5),
    this.onError,
  });

  final ValueChanged<SukoonVoiceNoteResult> onRecorded;
  final String? path;
  final Duration maxDuration;
  final ValueChanged<String>? onError;

  @override
  State<SukoonVoiceWaveformRecorder> createState() =>
      _SukoonVoiceWaveformRecorderState();
}

class _SukoonVoiceWaveformRecorderState
    extends State<SukoonVoiceWaveformRecorder> {
  final aw.RecorderController _controller = aw.RecorderController();
  StreamSubscription<Duration>? _durationSub;
  Duration _elapsed = Duration.zero;
  bool _recording = false;
  bool _paused = false;
  String? _error;

  @override
  void dispose() {
    unawaited(_durationSub?.cancel());
    _controller.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() => _error = null);
    try {
      final bool granted = await _controller.checkPermission();
      if (!granted) {
        const String message =
            'محتاجين إذن الميكروفون عشان نسجّل الرسالة الصوتية.';
        setState(() => _error = message);
        widget.onError?.call(message);
        return;
      }
      await _controller.record(path: widget.path);
      _durationSub ??= _controller.onCurrentDuration.listen((Duration d) {
        if (!mounted) return;
        setState(() => _elapsed = d);
        if (d >= widget.maxDuration && _recording) {
          unawaited(_stop());
        }
      });
      if (mounted) {
        setState(() {
          _recording = true;
          _paused = false;
        });
      }
    } catch (e) {
      const String message = 'تعذّر بدء التسجيل، جرّب تاني بهدوء.';
      if (mounted) setState(() => _error = message);
      widget.onError?.call(message);
    }
  }

  Future<void> _pauseResume() async {
    try {
      if (_paused) {
        await _controller.record(path: widget.path);
      } else {
        await _controller.pause();
      }
      if (mounted) setState(() => _paused = !_paused);
    } catch (_) {
      // Guarded: keep current state.
    }
  }

  Future<void> _stop() async {
    // Capture bars before stop() resets the recorder's wave data.
    final List<double> bars = sukoonNormalizeWaveform(
      _controller.waveData.map((double v) => v.abs()).toList(),
    );
    try {
      final String? path = await _controller.stop();
      if (!mounted) return;
      setState(() {
        _recording = false;
        _paused = false;
      });
      if (path != null && path.isNotEmpty) {
        widget.onRecorded(
          SukoonVoiceNoteResult(path: path, duration: _elapsed, waveform: bars),
        );
      }
      setState(() => _elapsed = Duration.zero);
    } catch (e) {
      const String message = 'تعذّر إنهاء التسجيل، جرّب تاني.';
      if (mounted) setState(() => _error = message);
      widget.onError?.call(message);
    }
  }

  Future<void> _cancel() async {
    try {
      await _controller.stop();
    } catch (_) {
      // Guarded.
    }
    if (mounted) {
      setState(() {
        _recording = false;
        _paused = false;
        _elapsed = Duration.zero;
        _error = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    if (_error != null && !_recording) {
      return SukoonMediaErrorSeed(
        message: 'تعذّر التسجيل',
        detail: _error,
        icon: Icons.mic_off_rounded,
        onRetry: () => unawaited(_start()),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SukoonSpacing.md,
        vertical: SukoonSpacing.sm,
      ),
      decoration: ShapeDecoration(
        color: colors.surfaceContainerLow,
        shape: const SukoonPetalBorder(
          radius: SukoonRadius.lg,
          seedRadius: SukoonRadius.sm,
        ),
      ),
      child: Row(
        children: <Widget>[
          if (!_recording)
            FilledButton.icon(
              onPressed: () => unawaited(_start()),
              icon: const Icon(Icons.mic_rounded),
              label: const Text('سجّل رسالة صوتية'),
            )
          else ...<Widget>[
            IconButton.filled(
              onPressed: () => unawaited(_stop()),
              icon: const Icon(Icons.stop_rounded),
              tooltip: 'إنهاء وإرسال',
            ),
            IconButton(
              onPressed: () => unawaited(_pauseResume()),
              icon: Icon(
                _paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
              ),
              tooltip: _paused ? 'استكمال' : 'إيقاف مؤقت',
            ),
            IconButton(
              onPressed: () => unawaited(_cancel()),
              icon: const Icon(Icons.delete_outline_rounded),
              tooltip: 'إلغاء',
            ),
          ],
          const SizedBox(width: SukoonSpacing.sm),
          Expanded(
            child: _recording
                ? LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                          return aw.AudioWaveforms(
                            size: Size(constraints.maxWidth, 44),
                            recorderController: _controller,
                            waveStyle: aw.WaveStyle(
                              waveColor: colors.primary,
                              middleLineColor: colors.secondary,
                              showMiddleLine: true,
                              extendWaveform: true,
                              showDurationLabel: false,
                            ),
                          );
                        },
                  )
                : SukoonWaveformBars(bars: sukoonDemoWaveform(), height: 36),
          ),
          const SizedBox(width: SukoonSpacing.sm),
          Text(
            sukoonFormatDuration(_elapsed),
            style: context.textTheme.labelMedium?.copyWith(
              color: _recording ? colors.error : colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// مشغّل رسالة صوتية بالموجات — waveform voice-note player.
///
/// [path] is a local file (recorded note). Extraction/playback
/// failures show the error seed. [waveform] pre-supplied bars skip
/// extraction and render instantly (also the test/preview path).
class SukoonVoiceWaveformPlayer extends StatefulWidget {
  const SukoonVoiceWaveformPlayer({
    super.key,
    required this.path,
    this.waveform,
    this.duration,
    this.onError,
  });

  final String path;
  final List<double>? waveform;
  final Duration? duration;
  final ValueChanged<String>? onError;

  @override
  State<SukoonVoiceWaveformPlayer> createState() =>
      _SukoonVoiceWaveformPlayerState();
}

class _SukoonVoiceWaveformPlayerState extends State<SukoonVoiceWaveformPlayer> {
  final aw.PlayerController _controller = aw.PlayerController();
  StreamSubscription<aw.PlayerState>? _stateSub;
  StreamSubscription<int>? _positionSub;
  bool _ready = false;
  bool _playing = false;
  String? _error;
  Duration _position = Duration.zero;
  Duration _total = Duration.zero;

  @override
  void initState() {
    super.initState();
    _total = widget.duration ?? Duration.zero;
    unawaited(_prepare());
  }

  Future<void> _prepare() async {
    try {
      await _controller.preparePlayer(
        path: widget.path,
        shouldExtractWaveform: widget.waveform == null,
        noOfSamples: 48,
      );
      await _controller.setFinishMode(finishMode: aw.FinishMode.stop);
      final int totalMs = await _controller.getDuration();
      _stateSub = _controller.onPlayerStateChanged.listen((
        aw.PlayerState state,
      ) {
        if (!mounted) return;
        setState(() => _playing = state == aw.PlayerState.playing);
      });
      _positionSub = _controller.onCurrentDurationChanged.listen((int ms) {
        if (mounted) setState(() => _position = Duration(milliseconds: ms));
      });
      if (mounted) {
        setState(() {
          _ready = true;
          if (totalMs > 0) _total = Duration(milliseconds: totalMs);
        });
      }
    } catch (e) {
      const String message = 'تعذّر تشغيل الرسالة الصوتية.';
      if (mounted) setState(() => _error = message);
      widget.onError?.call(message);
    }
  }

  @override
  void dispose() {
    unawaited(_stateSub?.cancel());
    unawaited(_positionSub?.cancel());
    _controller.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    try {
      if (_playing) {
        await _controller.pausePlayer();
      } else {
        await _controller.startPlayer();
      }
    } catch (_) {
      // Guarded: state stream reconciles the icon.
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    if (_error != null) {
      return SukoonMediaErrorSeed(
        message: 'تعذّر التشغيل',
        detail: _error,
        icon: Icons.volume_off_rounded,
        compact: true,
        onRetry: () {
          setState(() => _error = null);
          unawaited(_prepare());
        },
      );
    }
    final double progress = _total.inMilliseconds == 0
        ? 0
        : (_position.inMilliseconds / _total.inMilliseconds).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SukoonSpacing.sm,
        vertical: SukoonSpacing.xs,
      ),
      decoration: ShapeDecoration(
        color: colors.surfaceContainerLow,
        shape: const SukoonPetalBorder(
          radius: SukoonRadius.lg,
          seedRadius: SukoonRadius.sm,
        ),
      ),
      child: Row(
        children: <Widget>[
          IconButton.filled(
            onPressed: _ready ? () => unawaited(_toggle()) : null,
            icon: Icon(
              _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
            ),
            tooltip: _playing ? 'إيقاف مؤقت' : 'تشغيل',
          ),
          const SizedBox(width: SukoonSpacing.xs),
          Expanded(
            child: widget.waveform != null
                ? SukoonWaveformBars(
                    bars: sukoonNormalizeWaveform(widget.waveform!),
                    progress: progress,
                    height: 40,
                  )
                : LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                          return aw.AudioFileWaveforms(
                            size: Size(constraints.maxWidth, 44),
                            playerController: _controller,
                            playerWaveStyle: aw.PlayerWaveStyle(
                              fixedWaveColor: colors.onSurfaceVariant
                                  .withValues(alpha: 0.35),
                              liveWaveColor: colors.primary,
                              seekLineColor: colors.secondary,
                            ),
                          );
                        },
                  ),
          ),
          const SizedBox(width: SukoonSpacing.xs),
          Text(
            sukoonFormatDuration(
              _playing || _position > Duration.zero ? _position : _total,
            ),
            style: context.textTheme.labelMedium,
          ),
        ],
      ),
    );
  }
}
