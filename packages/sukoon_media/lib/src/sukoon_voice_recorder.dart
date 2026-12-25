// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// تسجيل صوتي حقيقي محمي (record) — real voice notes via record ^7.2:
// guarded permission, amplitude stream normalized for SukoonWaveformBars,
// Arabic results. Pair with SukoonVoiceWaveformPlayer for playback.

import 'dart:async';
import 'dart:math' as math;

import 'package:record/record.dart' as rec;
import 'package:sukoon_ui/sukoon_ui.dart';

import 'sukoon_media_common.dart';
import 'sukoon_voice_waveform.dart';

/// حالة المسجّل — recorder lifecycle.
enum SukoonVoiceRecorderState {
  idle('جاهز'),
  recording('بيسجّل…'),
  paused('إيقاف مؤقت'),
  denied('إذن الميكروفون مرفوض'),
  failed('تعذّر التسجيل');

  const SukoonVoiceRecorderState(this.arabicLabel);
  final String arabicLabel;
}

/// إعدادات رسالة صوتية — voice-note recording preset.
@immutable
class SukoonVoiceRecordConfig {
  const SukoonVoiceRecordConfig({
    this.encoder = rec.AudioEncoder.aacLc,
    this.bitRate = 64000,
    this.sampleRate = 44100,
    this.numChannels = 1,
    this.maxDuration = const Duration(minutes: 5),
    this.minDuration = const Duration(milliseconds: 600),
  });

  final rec.AudioEncoder encoder;
  final int bitRate;
  final int sampleRate;
  final int numChannels;
  final Duration maxDuration;

  /// Shorter recordings are discarded as accidental taps.
  final Duration minDuration;

  /// File extension matching [encoder].
  String get extension => switch (encoder) {
    rec.AudioEncoder.aacLc ||
    rec.AudioEncoder.aacEld ||
    rec.AudioEncoder.aacHe => 'm4a',
    rec.AudioEncoder.opus => 'opus',
    rec.AudioEncoder.flac => 'flac',
    rec.AudioEncoder.wav => 'wav',
    rec.AudioEncoder.pcm16bits => 'pcm',
    _ => 'm4a',
  };

  rec.RecordConfig toRecordConfig() => rec.RecordConfig(
    encoder: encoder,
    bitRate: bitRate,
    sampleRate: sampleRate,
    numChannels: numChannels,
    autoGain: true,
    echoCancel: true,
    noiseSuppress: true,
  );
}

/// Convert a record amplitude (dBFS, roughly -60..0) to 0..1.
/// Pure + testable.
double sukoonAmplitudeToLevel(double dbfs) {
  if (dbfs.isNaN || dbfs.isInfinite) return 0;
  return ((dbfs + 60) / 60).clamp(0.0, 1.0);
}

/// مسجّل صوت سكون — guarded voice recorder controller.
///
/// ```dart
/// final recorder = SukoonVoiceRecorder();
/// final ok = await recorder.start(path: '$docsDir/note.m4a');
/// recorder.levels.listen((level) => setState(() => bars.add(level)));
/// final result = await recorder.stop(); // null if too short/denied
/// ```
///
/// Never throws: permission denial → [SukoonVoiceRecorderState.denied]
/// + Arabic [lastErrorAr]. Native setup: Android `RECORD_AUDIO`,
/// iOS `NSMicrophoneUsageDescription` (README).
class SukoonVoiceRecorder extends ChangeNotifier {
  SukoonVoiceRecorder({
    this.config = const SukoonVoiceRecordConfig(),
    rec.AudioRecorder? recorder,
  }) : _recorder = recorder ?? rec.AudioRecorder();

  final SukoonVoiceRecordConfig config;
  final rec.AudioRecorder _recorder;

  SukoonVoiceRecorderState _state = SukoonVoiceRecorderState.idle;
  String? _lastErrorAr;
  DateTime? _startedAt;
  Duration _accumulated = Duration.zero;
  final List<double> _levels = <double>[];
  final StreamController<double> _levelController =
      StreamController<double>.broadcast();
  StreamSubscription<rec.Amplitude>? _amplitudeSub;
  Timer? _maxTimer;
  bool _disposed = false;

  SukoonVoiceRecorderState get state => _state;
  String? get lastErrorAr => _lastErrorAr;
  bool get isRecording => _state == SukoonVoiceRecorderState.recording;
  bool get isPaused => _state == SukoonVoiceRecorderState.paused;

  /// Normalized 0..1 mic levels while recording.
  Stream<double> get levels => _levelController.stream;

  /// Levels captured so far (for the waveform preview).
  List<double> get capturedLevels => List<double>.unmodifiable(_levels);

  Duration get elapsed {
    if (_startedAt == null) return _accumulated;
    return _accumulated + DateTime.now().difference(_startedAt!);
  }

  void _setState(SukoonVoiceRecorderState state, {String? errorAr}) {
    _state = state;
    _lastErrorAr = errorAr;
    if (!_disposed) notifyListeners();
  }

  Future<bool> hasPermission({bool request = true}) async {
    try {
      return await _recorder.hasPermission(request: request);
    } catch (_) {
      return false;
    }
  }

  /// Start recording to [path]. Returns false (with Arabic
  /// [lastErrorAr]) on denial/failure instead of throwing.
  Future<bool> start({required String path}) async {
    if (isRecording) return true;
    try {
      final bool granted = await _recorder.hasPermission();
      if (!granted) {
        _setState(
          SukoonVoiceRecorderState.denied,
          errorAr: 'محتاجين إذن الميكروفون عشان نسجّل الرسالة الصوتية.',
        );
        return false;
      }
      _levels.clear();
      _accumulated = Duration.zero;
      await _recorder.start(config.toRecordConfig(), path: path);
      _startedAt = DateTime.now();
      _amplitudeSub = _recorder
          .onAmplitudeChanged(const Duration(milliseconds: 90))
          .listen((rec.Amplitude amplitude) {
            final double level = sukoonAmplitudeToLevel(amplitude.current);
            _levels.add(level);
            if (!_levelController.isClosed) _levelController.add(level);
          }, onError: (_) {});
      _maxTimer?.cancel();
      _maxTimer = Timer(config.maxDuration, () {
        unawaited(stop());
      });
      _setState(SukoonVoiceRecorderState.recording);
      return true;
    } catch (e) {
      _setState(
        SukoonVoiceRecorderState.failed,
        errorAr: 'تعذّر بدء التسجيل، جرّب تاني بهدوء.',
      );
      return false;
    }
  }

  Future<void> pause() async {
    if (!isRecording) return;
    try {
      await _recorder.pause();
      _accumulated = elapsed;
      _startedAt = null;
      _setState(SukoonVoiceRecorderState.paused);
    } catch (_) {
      // Guarded.
    }
  }

  Future<void> resume() async {
    if (!isPaused) return;
    try {
      await _recorder.resume();
      _startedAt = DateTime.now();
      _setState(SukoonVoiceRecorderState.recording);
    } catch (_) {
      // Guarded.
    }
  }

  /// Stop and return the note, or null when denied/too short/failed.
  Future<SukoonVoiceNoteResult?> stop() async {
    if (!isRecording && !isPaused) return null;
    _maxTimer?.cancel();
    final Duration duration = elapsed;
    try {
      final String? path = await _recorder.stop();
      await _amplitudeSub?.cancel();
      _amplitudeSub = null;
      _startedAt = null;
      _accumulated = Duration.zero;
      if (path == null || path.isEmpty) {
        _setState(
          SukoonVoiceRecorderState.failed,
          errorAr: 'تعذّر حفظ التسجيل، جرّب تاني.',
        );
        return null;
      }
      if (duration < config.minDuration) {
        _setState(SukoonVoiceRecorderState.idle);
        return null;
      }
      _setState(SukoonVoiceRecorderState.idle);
      return SukoonVoiceNoteResult(
        path: path,
        duration: duration,
        waveform: sukoonNormalizeWaveform(_levels),
      );
    } catch (e) {
      _setState(
        SukoonVoiceRecorderState.failed,
        errorAr: 'تعذّر إنهاء التسجيل، جرّب تاني.',
      );
      return null;
    }
  }

  Future<void> cancel() async {
    _maxTimer?.cancel();
    try {
      await _recorder.cancel();
    } catch (_) {
      // Guarded.
    }
    await _amplitudeSub?.cancel();
    _amplitudeSub = null;
    _startedAt = null;
    _accumulated = Duration.zero;
    _levels.clear();
    _setState(SukoonVoiceRecorderState.idle);
  }

  @override
  void dispose() {
    _disposed = true;
    _maxTimer?.cancel();
    unawaited(_amplitudeSub?.cancel());
    unawaited(_levelController.close());
    // Guarded: dispose must never surface a plugin error async.
    unawaited(_recorder.dispose().catchError((Object _) {}));
    super.dispose();
  }
}

/// ويدجت تسجيل رسالة صوتية — hold-free tap-to-record voice note bar.
///
/// [pathProvider] supplies the output path (host owns storage, e.g.
/// app documents + timestamp + `.m4a`). Live bars come from the real
/// mic amplitude; denial shows the Arabic error seed.
class SukoonVoiceNoteBar extends StatefulWidget {
  const SukoonVoiceNoteBar({
    super.key,
    required this.pathProvider,
    required this.onRecorded,
    this.config = const SukoonVoiceRecordConfig(),
    this.onError,
  });

  final Future<String> Function() pathProvider;
  final ValueChanged<SukoonVoiceNoteResult> onRecorded;
  final SukoonVoiceRecordConfig config;
  final ValueChanged<String>? onError;

  @override
  State<SukoonVoiceNoteBar> createState() => _SukoonVoiceNoteBarState();
}

class _SukoonVoiceNoteBarState extends State<SukoonVoiceNoteBar> {
  late final SukoonVoiceRecorder _recorder = SukoonVoiceRecorder(
    config: widget.config,
  );
  final List<double> _bars = <double>[];
  StreamSubscription<double>? _levelSub;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _recorder.addListener(_onRecorderChanged);
    _levelSub = _recorder.levels.listen((double level) {
      if (!mounted) return;
      setState(() {
        _bars.add(math.max(0.06, level));
        if (_bars.length > 48) _bars.removeAt(0);
      });
    });
  }

  void _onRecorderChanged() {
    if (!mounted) return;
    if (_recorder.state == SukoonVoiceRecorderState.denied ||
        _recorder.state == SukoonVoiceRecorderState.failed) {
      final String? error = _recorder.lastErrorAr;
      if (error != null) widget.onError?.call(error);
    }
    _ticker?.cancel();
    if (_recorder.isRecording) {
      _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (mounted) setState(() {});
      });
    }
    setState(() {});
  }

  @override
  void dispose() {
    _ticker?.cancel();
    unawaited(_levelSub?.cancel());
    _recorder.removeListener(_onRecorderChanged);
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_recorder.isRecording || _recorder.isPaused) {
      final SukoonVoiceNoteResult? result = await _recorder.stop();
      if (result != null) widget.onRecorded(result);
      if (mounted) setState(_bars.clear);
      return;
    }
    setState(_bars.clear);
    final String path = await widget.pathProvider();
    await _recorder.start(path: path);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool active = _recorder.isRecording || _recorder.isPaused;
    if ((_recorder.state == SukoonVoiceRecorderState.denied ||
            _recorder.state == SukoonVoiceRecorderState.failed) &&
        !active) {
      return SukoonMediaErrorSeed(
        message: 'تعذّر التسجيل',
        detail: _recorder.lastErrorAr,
        icon: Icons.mic_off_rounded,
        onRetry: () => unawaited(_toggle()),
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
          IconButton.filled(
            onPressed: () => unawaited(_toggle()),
            icon: Icon(active ? Icons.stop_rounded : Icons.mic_rounded),
            tooltip: active ? 'إنهاء وإرسال' : 'سجّل رسالة صوتية',
          ),
          if (active) ...<Widget>[
            IconButton(
              onPressed: () => unawaited(
                _recorder.isPaused ? _recorder.resume() : _recorder.pause(),
              ),
              icon: Icon(
                _recorder.isPaused
                    ? Icons.play_arrow_rounded
                    : Icons.pause_rounded,
              ),
              tooltip: _recorder.isPaused ? 'استكمال' : 'إيقاف مؤقت',
            ),
            IconButton(
              onPressed: () async {
                await _recorder.cancel();
                if (mounted) setState(_bars.clear);
              },
              icon: const Icon(Icons.delete_outline_rounded),
              tooltip: 'إلغاء',
            ),
          ],
          const SizedBox(width: SukoonSpacing.sm),
          Expanded(
            child: SukoonWaveformBars(
              bars: _bars.isEmpty ? sukoonDemoWaveform() : _bars,
              progress: active ? 1 : 0,
              height: 38,
            ),
          ),
          const SizedBox(width: SukoonSpacing.sm),
          Text(
            active ? sukoonFormatDuration(_recorder.elapsed) : 'رسالة صوتية',
            style: context.textTheme.labelMedium?.copyWith(
              color: active ? colors.error : colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
