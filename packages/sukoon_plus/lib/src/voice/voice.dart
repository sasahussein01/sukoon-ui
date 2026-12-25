// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// الصوت — جسرا flutter_tts وspeech_to_text بالعربية (ar-EG افتراضيًا)،
// موصولان بكرة صوت سكون، ومحميان: بدون إذن/جهاز يعمل الوضع التجريبي.
// Voice — flutter_tts + speech_to_text bridges, Arabic (ar-EG) by
// default, wired to the core SukoonVoiceOrb, and guarded: without
// permission or a recognizer, mock mode keeps the UI alive.

import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import '../common/guarded.dart';

/// إعدادات الصوت.
class SukoonVoiceConfig {
  const SukoonVoiceConfig({
    this.mode = SukoonPlusMode.mock,
    this.ttsLocale = 'ar-EG',
    this.sttLocaleId = 'ar_EG',
    this.speechRate = 0.45,
    this.pitch = 1.0,
    this.mockPhraseAr = 'شغّل الموسيقى الهادئة من فضلك',
    this.mockDelay = const Duration(milliseconds: 700),
  });

  final SukoonPlusMode mode;

  /// لغة النطق (BCP-47).
  final String ttsLocale;

  /// لغة التعرّف على الكلام.
  final String sttLocaleId;
  final double speechRate;
  final double pitch;

  /// العبارة التي «يسمعها» الوضع التجريبي.
  final String mockPhraseAr;
  final Duration mockDelay;
}

/// نتيجة استماع واحدة.
class SukoonSpeechResult {
  const SukoonSpeechResult({
    required this.text,
    this.isFinal = false,
    this.confidence = 0,
    this.isMock = false,
  });

  final String text;
  final bool isFinal;
  final double confidence;
  final bool isMock;
}

/// تطبيع مستوى الصوت من speech_to_text (تقريبًا -٢..١٠) إلى ٠..١
/// لكرة الصوت. نقي وقابل للاختبار.
/// Normalizes a raw sound level to 0..1 for the orb. Pure.
double sukoonNormalizeSoundLevel(double raw) {
  const double min = -2;
  const double max = 10;
  return ((raw - min) / (max - min)).clamp(0.0, 1.0);
}

/// محرك صوت موحّد: نطق + استماع + حالة، تجريبي افتراضيًا.
/// Unified voice engine: speak + listen + state, mock by default.
class SukoonVoice extends ChangeNotifier {
  SukoonVoice({this.config = const SukoonVoiceConfig()});

  final SukoonVoiceConfig config;
  // Lazy: FlutterTts() touches a MethodChannel in its constructor, so
  // constructing SukoonVoice (mock mode, tests, before binding init)
  // must not create it. Only live paths below instantiate the plugins.
  late final FlutterTts _tts = FlutterTts();
  late final SpeechToText _stt = SpeechToText();
  bool _ttsTouched = false;
  bool _sttTouched = false;

  SukoonVoiceState _state = SukoonVoiceState.idle;
  double _level = 0;
  String _lastHeard = '';
  SukoonPlusStatus _status = SukoonPlusStatus.mockReady;
  bool _sttReady = false;
  Timer? _mockTimer;

  SukoonVoiceState get state => _state;
  double get level => _level;
  String get lastHeard => _lastHeard;
  SukoonPlusStatus get status => _status;

  void _set(SukoonVoiceState state, {double? level, String? heard}) {
    _state = state;
    if (level != null) _level = level;
    if (heard != null) _lastHeard = heard;
    notifyListeners();
  }

  /// تهيئة محرك التعرّف (محمية؛ تعيد الحالة فقط).
  Future<SukoonPlusStatus> initialize() async {
    if (config.mode == SukoonPlusMode.mock) {
      _status = SukoonPlusStatus.mockReady;
      notifyListeners();
      return _status;
    }
    try {
      _sttTouched = true;
      _sttReady = await _stt.initialize(
        onError: (_) => _set(SukoonVoiceState.idle, level: 0),
        onStatus: (String status) {
          if (status == 'done' || status == 'notListening') {
            _set(SukoonVoiceState.idle, level: 0);
          }
        },
      );
      _status = _sttReady
          ? SukoonPlusStatus.ready
          : SukoonPlusStatus.unavailable;
    } catch (_) {
      _sttReady = false;
      _status = SukoonPlusStatus.unavailable;
    }
    notifyListeners();
    return _status;
  }

  /// نطق نص بالعربية. يعيد false بهدوء إن تعذّر (أو في التجريبي
  /// يحاكي حالة «يتكلّم» ثم يعود خاملًا).
  /// Speaks Arabic text; mock mode simulates the speaking state.
  Future<bool> speak(String textAr) async {
    if (textAr.trim().isEmpty) return false;
    if (config.mode == SukoonPlusMode.mock) {
      _set(SukoonVoiceState.speaking, level: 0.6);
      await Future<void>.delayed(config.mockDelay);
      _set(SukoonVoiceState.idle, level: 0);
      return true;
    }
    try {
      _ttsTouched = true;
      await _tts.setLanguage(config.ttsLocale);
      await _tts.setSpeechRate(config.speechRate);
      await _tts.setPitch(config.pitch);
      _tts.setStartHandler(() => _set(SukoonVoiceState.speaking, level: 0.6));
      _tts.setCompletionHandler(() => _set(SukoonVoiceState.idle, level: 0));
      _tts.setErrorHandler(
        (dynamic _) => _set(SukoonVoiceState.idle, level: 0),
      );
      final dynamic result = await _tts.speak(textAr);
      return result == 1 || result == true;
    } catch (_) {
      _set(SukoonVoiceState.idle, level: 0);
      return false;
    }
  }

  Future<void> stopSpeaking() async {
    if (!_ttsTouched) {
      _set(SukoonVoiceState.idle, level: 0);
      return;
    }
    try {
      await _tts.stop();
    } catch (_) {}
    _set(SukoonVoiceState.idle, level: 0);
  }

  /// بدء الاستماع؛ النتائج الجزئية والنهائية عبر [onResult].
  /// Starts listening; partial/final results via [onResult]. Mock mode
  /// emits the configured Arabic phrase deterministically.
  Future<bool> listen({
    required void Function(SukoonSpeechResult result) onResult,
  }) async {
    if (config.mode == SukoonPlusMode.mock) {
      _set(SukoonVoiceState.listening, level: 0.45, heard: '');
      final List<String> words = config.mockPhraseAr.split(' ');
      int index = 0;
      _mockTimer?.cancel();
      _mockTimer = Timer.periodic(
        config.mockDelay ~/ 3 + const Duration(milliseconds: 60),
        (Timer timer) {
          index++;
          final bool done = index >= words.length;
          final String text = words.take(index).join(' ');
          _set(
            done ? SukoonVoiceState.idle : SukoonVoiceState.listening,
            level: done ? 0 : 0.35 + (index % 3) * 0.2,
            heard: text,
          );
          onResult(
            SukoonSpeechResult(
              text: text,
              isFinal: done,
              confidence: done ? 0.95 : 0.7,
              isMock: true,
            ),
          );
          if (done) timer.cancel();
        },
      );
      return true;
    }
    if (!_sttReady) {
      final SukoonPlusStatus status = await initialize();
      if (status != SukoonPlusStatus.ready) return false;
    }
    try {
      _set(SukoonVoiceState.listening, level: 0.2, heard: '');
      await _stt.listen(
        listenOptions: SpeechListenOptions(
          localeId: config.sttLocaleId,
          partialResults: true,
          cancelOnError: true,
        ),
        onSoundLevelChange: (double raw) {
          _level = sukoonNormalizeSoundLevel(raw);
          notifyListeners();
        },
        onResult: (SpeechRecognitionResult result) {
          _set(
            result.finalResult
                ? SukoonVoiceState.idle
                : SukoonVoiceState.listening,
            heard: result.recognizedWords,
            level: result.finalResult ? 0 : _level,
          );
          onResult(
            SukoonSpeechResult(
              text: result.recognizedWords,
              isFinal: result.finalResult,
              confidence: result.confidence,
            ),
          );
        },
      );
      return true;
    } catch (_) {
      _set(SukoonVoiceState.idle, level: 0);
      return false;
    }
  }

  Future<void> stopListening() async {
    _mockTimer?.cancel();
    if (!_sttTouched) {
      _set(SukoonVoiceState.idle, level: 0);
      return;
    }
    try {
      await _stt.stop();
    } catch (_) {}
    _set(SukoonVoiceState.idle, level: 0);
  }

  /// اللغات المتاحة للنطق على الجهاز (فارغة عند التعذّر).
  Future<List<String>> ttsLanguages() async {
    if (config.mode == SukoonPlusMode.mock) {
      return const <String>['ar-EG', 'ar-SA', 'en-US'];
    }
    try {
      _ttsTouched = true;
      final dynamic languages = await _tts.getLanguages;
      if (languages is List) {
        return languages.map((dynamic e) => e.toString()).toList();
      }
    } catch (_) {}
    return const <String>[];
  }

  @override
  void dispose() {
    _mockTimer?.cancel();
    super.dispose();
  }
}

/// لوحة صوت عربية: كرة سكون + نص مسموع + زرّا استماع ونطق.
/// Arabic voice panel: Sukoon orb + heard text + listen/speak actions.
class SukoonPlusVoicePanel extends StatefulWidget {
  const SukoonPlusVoicePanel({
    super.key,
    this.voice,
    this.speakTextAr = 'أهلًا بك في سكون، كيف أقدر أساعدك اليوم؟',
    this.onFinalResult,
  });

  final SukoonVoice? voice;
  final String speakTextAr;
  final void Function(String text)? onFinalResult;

  @override
  State<SukoonPlusVoicePanel> createState() => _SukoonPlusVoicePanelState();
}

class _SukoonPlusVoicePanelState extends State<SukoonPlusVoicePanel> {
  late final SukoonVoice _voice = widget.voice ?? SukoonVoice();

  @override
  void initState() {
    super.initState();
    _voice.addListener(_onChange);
    _voice.initialize();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _voice.removeListener(_onChange);
    if (widget.voice == null) _voice.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool listening = _voice.state == SukoonVoiceState.listening;
    return SukoonPlusCard(
      titleAr: 'المساعد الصوتي',
      subtitleAr: 'استمع وتكلّم بالعربية',
      icon: Icons.mic_rounded,
      status: _voice.status,
      child: Column(
        children: <Widget>[
          SukoonVoiceOrb(
            state: _voice.state,
            level: _voice.level,
            size: 132,
            onTap: listening
                ? _voice.stopListening
                : () => _voice.listen(
                    onResult: (SukoonSpeechResult result) {
                      if (result.isFinal) {
                        widget.onFinalResult?.call(result.text);
                      }
                    },
                  ),
          ),
          const SizedBox(height: 8),
          Text(
            _voice.lastHeard.isEmpty
                ? 'اضغط الكرة وقل طلبك…'
                : '«${_voice.lastHeard}»',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              FilledButton.icon(
                onPressed: listening
                    ? _voice.stopListening
                    : () => _voice.listen(
                        onResult: (SukoonSpeechResult result) {
                          if (result.isFinal) {
                            widget.onFinalResult?.call(result.text);
                          }
                        },
                      ),
                icon: Icon(listening ? Icons.stop_rounded : Icons.mic_rounded),
                label: Text(listening ? 'إيقاف' : 'استمع'),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () => _voice.speak(widget.speakTextAr),
                icon: const Icon(Icons.volume_up_rounded),
                label: const Text('انطق ترحيبًا'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
