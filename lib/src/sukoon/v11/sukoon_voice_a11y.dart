// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// الصوت وإمكانية الوصول الاحترافية في سكون (v11) — مكتبة قابلة
// لإعادة الاستخدام: كرة صوت نابضة، مطابِق أوامر عربي نقي قابل
// للاختبار، لوحة أوامر صوتية، مُعلِن لقارئ الشاشة، مُصوِّر ترتيب
// التركيز، إعداد قراءة مريحة لعسر القراءة، وضع وصول بيد واحدة،
// ومؤلِّف إيقاع اهتزازي. كل البيانات تأتي من نماذج وكولباكس —
// لا شاشات تجريبية مدمجة.
// Sukoon Voice & Accessibility Pro (v11): reusable library APIs —
// a listening voice orb, a pure testable Arabic command matcher, a
// voice command sheet, a screen-reader announcer, a focus-order
// visualizer, a dyslexia-friendly readable preset, one-hand
// reachability, and a haptic rhythm composer. Data flows in through
// models and callbacks; nothing here is a demo screen.
//
// ```dart
// final matcher = SukoonVoiceMatcher.arabicDefaults();
// final match = matcher.match('شغّل الموسيقى');
// // match?.command.id == 'play', match?.confidence ≈ 0.9
//
// SukoonVoiceOrb(
//   state: SukoonVoiceState.listening,
//   level: 0.6,
//   onTap: () => setState(() => state = SukoonVoiceState.idle),
// )
// ```

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../../icons.dart';
import '../../progress_indicator.dart';
import '../../theme.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

// ---------------------------------------------------------------------------
// Voice state + orb
// ---------------------------------------------------------------------------

/// حالة مساعد الصوت.
/// The voice assistant's current state.
enum SukoonVoiceState {
  /// خامل — ينتظر التفعيل.
  idle,

  /// يستمع — يلتقط الكلام الآن.
  listening,

  /// يفكّر — يعالج ما سمعه.
  thinking,

  /// يتكلّم — يردّ صوتيًا.
  speaking,
}

/// تسميات وأيقونات حالات الصوت بالعربية والإنجليزية.
extension SukoonVoiceStateLabel on SukoonVoiceState {
  /// Arabic label, e.g. `يستمع الآن`.
  String get labelAr => switch (this) {
    SukoonVoiceState.idle => 'خامل',
    SukoonVoiceState.listening => 'يستمع الآن',
    SukoonVoiceState.thinking => 'يفكّر',
    SukoonVoiceState.speaking => 'يتكلّم',
  };

  /// English label.
  String get labelEn => switch (this) {
    SukoonVoiceState.idle => 'Idle',
    SukoonVoiceState.listening => 'Listening',
    SukoonVoiceState.thinking => 'Thinking',
    SukoonVoiceState.speaking => 'Speaking',
  };

  /// Icon that represents the state.
  IconData get icon => switch (this) {
    SukoonVoiceState.idle => Icons.mic_off_rounded,
    SukoonVoiceState.listening => Icons.mic_rounded,
    SukoonVoiceState.thinking => Icons.psychology_rounded,
    SukoonVoiceState.speaking => Icons.volume_up_rounded,
  };
}

/// كرة الصوت: حلقات نابضة وموجة صوتية مرسومة، تتغيّر مع الحالة
/// ومستوى الصوت. تحترم تقليل الحركة (رسم ثابت) وRTL والدلالات.
/// The listening orb: pulsing rings plus a painted waveform whose
/// amplitude follows [state] and [level] (0..1 microphone/speech
/// level supplied by the host app). Honors reduced motion.
///
/// ```dart
/// SukoonVoiceOrb(
///   state: SukoonVoiceState.listening,
///   level: micLevel, // 0..1 from your speech engine
///   onTap: toggleListening,
/// )
/// ```
class SukoonVoiceOrb extends StatefulWidget {
  const SukoonVoiceOrb({
    super.key,
    this.state = SukoonVoiceState.idle,
    this.level = 0,
    this.size = 168,
    this.onTap,
    this.semanticLabel,
    this.showStateLabel = true,
  }) : assert(level >= 0 && level <= 1, 'level يجب أن يكون بين 0 و1'),
       assert(size > 0, 'size يجب أن يكون موجبًا');

  /// Current assistant state.
  final SukoonVoiceState state;

  /// Live audio level, 0..1. Drives waveform amplitude.
  final double level;

  /// Orb diameter in logical pixels (rings included).
  final double size;

  /// Tap handler (typically toggles listening). Null = display only.
  final VoidCallback? onTap;

  /// Overrides the default Arabic semantic label.
  final String? semanticLabel;

  /// Shows the Arabic state label under the orb.
  final bool showStateLabel;

  @override
  State<SukoonVoiceOrb> createState() => _SukoonVoiceOrbState();
}

class _SukoonVoiceOrbState extends State<SukoonVoiceOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(SukoonVoiceOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _syncAnimation() {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool shouldAnimate =
        !reduceMotion && widget.state != SukoonVoiceState.idle;
    if (shouldAnimate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!shouldAnimate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _stateColor(ColorScheme scheme) => switch (widget.state) {
    SukoonVoiceState.idle => scheme.onSurfaceVariant,
    SukoonVoiceState.listening => scheme.primary,
    SukoonVoiceState.thinking => scheme.tertiary,
    SukoonVoiceState.speaking => scheme.primary,
  };

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color color = _stateColor(scheme);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final String label =
        widget.semanticLabel ??
        'مساعد الصوت: ${widget.state.labelAr}'
            '${widget.onTap != null ? ' — اضغط للتبديل' : ''}';

    final Widget orb = SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) {
          return CustomPaint(
            painter: _VoiceOrbPainter(
              state: widget.state,
              level: widget.level,
              phase: reduceMotion ? 0.25 : _controller.value,
              color: color,
              seedColor: scheme.tertiary,
              coreColor: scheme.primaryContainer,
              barColor: scheme.onPrimaryContainer,
              textDirection: Directionality.of(context),
            ),
            child: Center(
              child: Padding(
                // Keep the icon clear of the waveform band.
                padding: EdgeInsets.only(bottom: widget.size * 0.34),
                child: Icon(
                  widget.state.icon,
                  size: widget.size * 0.16,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
          );
        },
      ),
    );

    return Semantics(
      button: widget.onTap != null,
      label: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (widget.onTap != null)
            GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                widget.onTap!.call();
              },
              child: orb,
            )
          else
            orb,
          if (widget.showStateLabel) ...<Widget>[
            const SizedBox(height: SukoonSpacing.xs),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SukoonSeedDot(size: 6, color: scheme.tertiary),
                const SizedBox(width: 6),
                Text(
                  widget.state.labelAr,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _VoiceOrbPainter extends CustomPainter {
  const _VoiceOrbPainter({
    required this.state,
    required this.level,
    required this.phase,
    required this.color,
    required this.seedColor,
    required this.coreColor,
    required this.barColor,
    required this.textDirection,
  });

  final SukoonVoiceState state;
  final double level;
  final double phase; // 0..1 loop
  final Color color;
  final Color seedColor;
  final Color coreColor;
  final Color barColor;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double maxRadius = size.shortestSide / 2;
    final double coreRadius = maxRadius * 0.58;
    final bool active = state != SukoonVoiceState.idle;

    // Pulsing rings — expand and fade, staggered by a third of a loop.
    if (active) {
      for (int i = 0; i < 3; i++) {
        final double t = (phase + i / 3) % 1.0;
        final double radius = coreRadius + (maxRadius - coreRadius) * t;
        final double alpha =
            (1 - t) * (state == SukoonVoiceState.thinking ? 0.28 : 0.42);
        canvas.drawCircle(
          center,
          radius,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2 - 1.2 * t
            ..color = color.withValues(alpha: alpha),
        );
      }
    } else {
      canvas.drawCircle(
        center,
        coreRadius + (maxRadius - coreRadius) * 0.45,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = color.withValues(alpha: 0.22),
      );
    }

    // Core: soft radial bloom, sage-teal into the container tone.
    final Paint corePaint = Paint()
      ..shader = ui.Gradient.radial(center, coreRadius, <Color>[
        Color.lerp(coreColor, color, 0.35)!,
        coreColor,
      ]);
    canvas.drawCircle(center, coreRadius, corePaint);
    canvas.drawCircle(
      center,
      coreRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = color.withValues(alpha: 0.55),
    );

    // Golden seed dot at the top of the core — the Sukoon motif.
    canvas.drawCircle(
      center + Offset(0, -coreRadius * 0.78),
      coreRadius * 0.055 + 1.5,
      Paint()..color = seedColor,
    );

    // Waveform bars across the lower-center band.
    const int barCount = 17;
    final double bandWidth = coreRadius * 1.45;
    final double barWidth = bandWidth / (barCount * 1.9);
    final double baseAmplitude = switch (state) {
      SukoonVoiceState.idle => 0.10,
      SukoonVoiceState.listening => 0.30 + 0.70 * level,
      SukoonVoiceState.thinking => 0.38,
      SukoonVoiceState.speaking => 0.45 + 0.55 * level,
    };
    final double maxBarHeight = coreRadius * 0.52;
    final Paint barPaint = Paint()
      ..color = barColor.withValues(alpha: active ? 0.92 : 0.45)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = barWidth;
    final double startX = center.dx - bandWidth / 2;
    final double bandY = center.dy + coreRadius * 0.30;
    for (int i = 0; i < barCount; i++) {
      final double x = startX + bandWidth * (i / (barCount - 1));
      // Envelope: taller in the middle, like a petal silhouette.
      final double envelope = math.sin(math.pi * i / (barCount - 1));
      final double wave =
          0.55 +
          0.45 *
              math.sin(phase * math.pi * 4 + i * 0.85) *
              math.cos(phase * math.pi * 2 - i * 0.4);
      final double height = math.max(
        3.0,
        maxBarHeight * baseAmplitude * envelope * wave,
      );
      canvas.drawLine(
        Offset(x, bandY - height / 2),
        Offset(x, bandY + height / 2),
        barPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_VoiceOrbPainter oldDelegate) =>
      oldDelegate.state != state ||
      oldDelegate.level != level ||
      oldDelegate.phase != phase ||
      oldDelegate.color != color ||
      oldDelegate.coreColor != coreColor;
}

// ---------------------------------------------------------------------------
// Voice commands + Arabic matcher (pure, testable)
// ---------------------------------------------------------------------------

/// أمر صوتي واحد: معرّف ثابت، عنوان عربي، وعبارات مفتاحية تُطابَق
/// مع النص المسموع بعد التطبيع.
/// One voice command: stable [id], Arabic [title], and the keyword
/// [phrases] matched against normalized transcripts.
class SukoonVoiceCommand {
  const SukoonVoiceCommand({
    required this.id,
    required this.title,
    required this.phrases,
    this.icon = Icons.settings_voice_rounded,
    this.example,
  });

  /// Stable intent id, e.g. `play`, `open_home`.
  final String id;

  /// Arabic display title, e.g. `تشغيل`.
  final String title;

  /// Keyword phrases (Arabic and/or English) that trigger this command.
  final List<String> phrases;

  /// Icon shown in chips and match cards.
  final IconData icon;

  /// Example utterance shown as a hint, e.g. `«شغّل الموسيقى»`.
  final String? example;

  @override
  bool operator ==(Object other) =>
      other is SukoonVoiceCommand && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// نتيجة مطابقة أمر صوتي مع درجة الثقة.
/// A matched command with its [confidence] (0..1).
class SukoonVoiceMatch {
  const SukoonVoiceMatch({
    required this.command,
    required this.confidence,
    required this.matchedPhrase,
    required this.normalizedTranscript,
  });

  final SukoonVoiceCommand command;

  /// 0..1 — 1 is an exact phrase match.
  final double confidence;

  /// The command phrase that matched best.
  final String matchedPhrase;

  /// The transcript after Arabic normalization.
  final String normalizedTranscript;

  /// Confidence as a whole percent, e.g. `92٪` ready.
  int get confidencePercent => (confidence * 100).round();

  @override
  String toString() => 'SukoonVoiceMatch(${command.id}, $confidencePercent%)';
}

/// مطابِق أوامر صوتي عربي نقي: يطبّع النص (تشكيل، همزات، ة/ه،
/// ى/ي، تطويل) ثم يقيّم العبارات المفتاحية. بلا واجهة — قابل
/// للاختبار مباشرة.
/// Pure Arabic voice-command matcher: normalizes the transcript
/// (diacritics, hamza forms, ة/ه, ى/ي, tatweel, punctuation) and
/// scores keyword phrases. No UI — unit-test it directly.
///
/// ```dart
/// final matcher = SukoonVoiceMatcher.arabicDefaults();
/// matcher.match('افتح الاعدادات')?.command.id; // 'open_settings'
/// matcher.match('كلام غير معروف');              // null
/// ```
class SukoonVoiceMatcher {
  const SukoonVoiceMatcher(this.commands, {this.threshold = 0.35});

  /// Built-in Arabic command set (home, search, play/pause, call,
  /// message, reminder, navigation, settings, back, confirm, cancel,
  /// volume, dark/light mode, flashlight).
  factory SukoonVoiceMatcher.arabicDefaults({double threshold = 0.35}) {
    return SukoonVoiceMatcher(defaultCommands, threshold: threshold);
  }

  /// Commands this matcher knows.
  final List<SukoonVoiceCommand> commands;

  /// Minimum confidence for [match] to return a result.
  final double threshold;

  /// The built-in Arabic command catalogue.
  static const List<SukoonVoiceCommand> defaultCommands = <SukoonVoiceCommand>[
    SukoonVoiceCommand(
      id: 'open_home',
      title: 'الرئيسية',
      phrases: <String>['الرئيسية', 'افتح الرئيسية', 'الصفحة الرئيسية', 'home'],
      icon: Icons.home_rounded,
      example: '«افتح الرئيسية»',
    ),
    SukoonVoiceCommand(
      id: 'search',
      title: 'بحث',
      phrases: <String>['ابحث', 'بحث', 'دور على', 'search'],
      icon: Icons.search_rounded,
      example: '«ابحث عن مطعم»',
    ),
    SukoonVoiceCommand(
      id: 'play',
      title: 'تشغيل',
      phrases: <String>['شغل', 'تشغيل', 'ابدأ التشغيل', 'play'],
      icon: Icons.play_arrow_rounded,
      example: '«شغّل الموسيقى»',
    ),
    SukoonVoiceCommand(
      id: 'pause',
      title: 'إيقاف مؤقت',
      phrases: <String>['وقف', 'إيقاف', 'اوقف', 'pause', 'stop'],
      icon: Icons.pause_rounded,
      example: '«وقّف الفيديو»',
    ),
    SukoonVoiceCommand(
      id: 'call',
      title: 'اتصال',
      phrases: <String>['اتصل', 'كلم', 'اتصال', 'call'],
      icon: Icons.call_rounded,
      example: '«اتصل بأحمد»',
    ),
    SukoonVoiceCommand(
      id: 'message',
      title: 'رسالة',
      phrases: <String>['ابعت رسالة', 'ارسل رسالة', 'رسالة', 'message'],
      icon: Icons.chat_bubble_rounded,
      example: '«ابعت رسالة لسارة»',
    ),
    SukoonVoiceCommand(
      id: 'reminder',
      title: 'تذكير',
      phrases: <String>['ذكرني', 'تذكير', 'نبهني', 'remind'],
      icon: Icons.notifications_rounded,
      example: '«ذكرني بالاجتماع»',
    ),
    SukoonVoiceCommand(
      id: 'navigate',
      title: 'تنقّل',
      phrases: <String>['وديني', 'روح', 'اتجه', 'navigate', 'directions'],
      icon: Icons.navigation_rounded,
      example: '«وديني المطار»',
    ),
    SukoonVoiceCommand(
      id: 'open_settings',
      title: 'الإعدادات',
      phrases: <String>['الإعدادات', 'افتح الإعدادات', 'settings'],
      icon: Icons.settings_rounded,
      example: '«افتح الإعدادات»',
    ),
    SukoonVoiceCommand(
      id: 'back',
      title: 'رجوع',
      phrases: <String>['ارجع', 'رجوع', 'back'],
      icon: Icons.arrow_back_rounded,
      example: '«ارجع»',
    ),
    SukoonVoiceCommand(
      id: 'confirm',
      title: 'تأكيد',
      phrases: <String>['تمام', 'أكد', 'تأكيد', 'موافق', 'yes', 'ok'],
      icon: Icons.check_rounded,
      example: '«تمام»',
    ),
    SukoonVoiceCommand(
      id: 'cancel',
      title: 'إلغاء',
      phrases: <String>['إلغاء', 'الغى', 'كنسل', 'cancel'],
      icon: Icons.close_rounded,
      example: '«إلغاء»',
    ),
    SukoonVoiceCommand(
      id: 'volume_up',
      title: 'رفع الصوت',
      phrases: <String>['علي الصوت', 'ارفع الصوت', 'الصوت اعلى', 'volume up'],
      icon: Icons.volume_up_rounded,
      example: '«علّي الصوت»',
    ),
    SukoonVoiceCommand(
      id: 'volume_down',
      title: 'خفض الصوت',
      phrases: <String>['وطي الصوت', 'اخفض الصوت', 'الصوت اوطى', 'volume down'],
      icon: Icons.volume_down_rounded,
      example: '«وطّي الصوت»',
    ),
    SukoonVoiceCommand(
      id: 'dark_mode',
      title: 'الوضع الليلي',
      phrases: <String>['الوضع الليلي', 'الوضع المظلم', 'dark mode'],
      icon: Icons.dark_mode_rounded,
      example: '«شغّل الوضع الليلي»',
    ),
    SukoonVoiceCommand(
      id: 'light_mode',
      title: 'الوضع النهاري',
      phrases: <String>['الوضع النهاري', 'الوضع الفاتح', 'light mode'],
      icon: Icons.light_mode_rounded,
      example: '«الوضع النهاري»',
    ),
  ];

  /// تطبيع نص عربي للمقارنة: حذف التشكيل والتطويل، توحيد الهمزات
  /// وة/ه وى/ي، حذف علامات الترقيم، وتصغير الحروف اللاتينية.
  /// Normalizes Arabic text for comparison.
  static String normalizeArabic(String input) {
    final StringBuffer buffer = StringBuffer();
    for (final int rune in input.runes) {
      // Tashkeel (diacritics) and superscript alef.
      if ((rune >= 0x064B && rune <= 0x0652) || rune == 0x0670) {
        continue;
      }
      // Tatweel (kashida).
      if (rune == 0x0640) {
        continue;
      }
      final String char = String.fromCharCode(rune);
      switch (char) {
        case 'إ':
        case 'أ':
        case 'آ':
        case 'ٱ':
          buffer.write('ا');
        case 'ة':
          buffer.write('ه');
        case 'ى':
          buffer.write('ي');
        case 'ؤ':
          buffer.write('و');
        case 'ئ':
          buffer.write('ي');
        case '،':
        case '؟':
        case '؛':
        case '.':
        case ',':
        case '?':
        case '!':
        case '«':
        case '»':
        case '"':
        case "'":
        case ':':
        case ';':
          buffer.write(' ');
        default:
          buffer.write(char.toLowerCase());
      }
    }
    return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// أفضل أمر مطابق، أو null إن كانت الثقة دون [threshold].
  /// Best matching command, or null below [threshold].
  SukoonVoiceMatch? match(String transcript) {
    final List<SukoonVoiceMatch> all = matchAll(transcript);
    if (all.isEmpty || all.first.confidence < threshold) {
      return null;
    }
    return all.first;
  }

  /// كل الأوامر مرتبة تنازليًا بالثقة (فقط ما له درجة موجبة).
  /// All commands with a positive score, best first.
  List<SukoonVoiceMatch> matchAll(String transcript) {
    final String normalized = normalizeArabic(transcript);
    if (normalized.isEmpty) {
      return const <SukoonVoiceMatch>[];
    }
    final List<SukoonVoiceMatch> results = <SukoonVoiceMatch>[];
    for (final SukoonVoiceCommand command in commands) {
      double best = 0;
      String bestPhrase = '';
      for (final String phrase in command.phrases) {
        final double score = _scorePhrase(normalized, normalizeArabic(phrase));
        if (score > best) {
          best = score;
          bestPhrase = phrase;
        }
      }
      if (best > 0) {
        results.add(
          SukoonVoiceMatch(
            command: command,
            confidence: best.clamp(0.0, 1.0),
            matchedPhrase: bestPhrase,
            normalizedTranscript: normalized,
          ),
        );
      }
    }
    results.sort(
      (SukoonVoiceMatch a, SukoonVoiceMatch b) =>
          b.confidence.compareTo(a.confidence),
    );
    return results;
  }

  double _scorePhrase(String transcript, String phrase) {
    if (phrase.isEmpty) {
      return 0;
    }
    if (transcript == phrase) {
      return 1;
    }
    final List<String> transcriptWords = transcript.split(' ');
    final List<String> phraseWords = phrase.split(' ');
    if (transcript.contains(phrase)) {
      // Whole phrase inside a longer utterance: strong, scaled by how
      // much of the utterance the phrase covers.
      final double coverage = phraseWords.length / transcriptWords.length;
      return 0.72 + 0.26 * coverage;
    }
    // Partial token overlap (word order may differ).
    final Set<String> transcriptSet = transcriptWords.toSet();
    final int hits = phraseWords.where(transcriptSet.contains).length;
    if (hits == 0) {
      return 0;
    }
    return 0.55 * (hits / phraseWords.length);
  }
}

// ---------------------------------------------------------------------------
// Voice command sheet
// ---------------------------------------------------------------------------

/// لوحة الأوامر الصوتية: كرة صوت، نص مسموع يُكشف كلمةً كلمة،
/// الأمر المطابق مميّزًا مع درجة الثقة، وشرائح أوامر مقترحة.
/// عند اختيار أمر (تأكيد المطابق أو شريحة) يُستدعى [onCommandChosen].
/// Voice command sheet: orb, word-by-word transcript reveal, the
/// matched command highlighted with its confidence, and suggested
/// command chips. Choosing (confirm or chip) fires [onCommandChosen].
///
/// ```dart
/// SukoonVoiceCommandSheet(
///   transcript: heardText,
///   state: SukoonVoiceState.listening,
///   onCommandChosen: (match) => runIntent(match.command.id),
///   onMicTap: toggleListening,
/// )
/// ```
class SukoonVoiceCommandSheet extends StatefulWidget {
  const SukoonVoiceCommandSheet({
    super.key,
    required this.transcript,
    required this.onCommandChosen,
    this.state = SukoonVoiceState.listening,
    this.level = 0,
    this.matcher,
    this.suggestions,
    this.onMicTap,
    this.revealWords = true,
    this.title = 'أوامر صوتية',
  });

  /// Heard text so far (partial results welcome — reveal animates).
  final String transcript;

  /// Called with the chosen command + confidence.
  final ValueChanged<SukoonVoiceMatch> onCommandChosen;

  /// Assistant state shown by the orb.
  final SukoonVoiceState state;

  /// Live audio level 0..1 for the orb waveform.
  final double level;

  /// Matcher used to highlight the best command. Defaults to
  /// [SukoonVoiceMatcher.arabicDefaults].
  final SukoonVoiceMatcher? matcher;

  /// Suggested commands as chips. Defaults to a starter set.
  final List<SukoonVoiceCommand>? suggestions;

  /// Mic/orb tap handler.
  final VoidCallback? onMicTap;

  /// Reveal the transcript word by word (ignored under reduced motion).
  final bool revealWords;

  /// Sheet title (Arabic).
  final String title;

  @override
  State<SukoonVoiceCommandSheet> createState() =>
      _SukoonVoiceCommandSheetState();
}

class _SukoonVoiceCommandSheetState extends State<SukoonVoiceCommandSheet> {
  Timer? _revealTimer;
  int _revealedWords = 0;

  SukoonVoiceMatcher get _matcher =>
      widget.matcher ?? SukoonVoiceMatcher.arabicDefaults();

  List<String> get _words => widget.transcript.trim().isEmpty
      ? const <String>[]
      : widget.transcript.trim().split(RegExp(r'\s+'));

  @override
  void initState() {
    super.initState();
    _startReveal();
  }

  @override
  void didUpdateWidget(SukoonVoiceCommandSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.transcript != widget.transcript) {
      _startReveal();
    }
  }

  void _startReveal() {
    _revealTimer?.cancel();
    if (!widget.revealWords) {
      _revealedWords = _words.length;
      return;
    }
    _revealedWords = 0;
    if (_words.isEmpty) {
      return;
    }
    _revealTimer = Timer.periodic(const Duration(milliseconds: 160), (
      Timer timer,
    ) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _revealedWords = math.min(_revealedWords + 1, _words.length);
        if (_revealedWords >= _words.length) {
          timer.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    super.dispose();
  }

  void _chooseChip(SukoonVoiceCommand command) {
    HapticFeedback.selectionClick();
    widget.onCommandChosen(
      SukoonVoiceMatch(
        command: command,
        confidence: 1,
        matchedPhrase: command.title,
        normalizedTranscript: SukoonVoiceMatcher.normalizeArabic(
          widget.transcript,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final List<String> words = _words;
    final int shown = reduceMotion || !widget.revealWords
        ? words.length
        : math.min(_revealedWords, words.length);
    final SukoonVoiceMatch? match = widget.transcript.trim().isEmpty
        ? null
        : _matcher.match(widget.transcript);
    final List<SukoonVoiceCommand> suggestions =
        widget.suggestions ??
        SukoonVoiceMatcher.defaultCommands.take(6).toList();

    return Container(
      padding: const EdgeInsets.fromLTRB(
        SukoonSpacing.lg,
        SukoonSpacing.md,
        SukoonSpacing.lg,
        SukoonSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: SukoonRadius.petalLarge.resolve(
          Directionality.of(context),
        ),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              SukoonSeedDot(size: 7, color: scheme.tertiary),
              const SizedBox(width: SukoonSpacing.xs),
              Text(
                widget.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.md),
          Center(
            child: SukoonVoiceOrb(
              state: widget.state,
              level: widget.level,
              size: 132,
              onTap: widget.onMicTap,
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          // Transcript, revealed word by word.
          Semantics(
            label: words.isEmpty
                ? 'بانتظار الكلام'
                : 'النص المسموع: ${widget.transcript}',
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(
                horizontal: SukoonSpacing.md,
                vertical: SukoonSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: SukoonRadius.petalSmall.resolve(
                  Directionality.of(context),
                ),
              ),
              child: words.isEmpty
                  ? Text(
                      'قل أمرًا… مثل «شغّل الموسيقى»',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    )
                  : Wrap(
                      spacing: 5,
                      runSpacing: 4,
                      children: <Widget>[
                        for (int i = 0; i < words.length; i++)
                          AnimatedOpacity(
                            opacity: i < shown ? 1 : 0.18,
                            duration: reduceMotion
                                ? Duration.zero
                                : SukoonMotion.quick,
                            child: Text(
                              words[i],
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: scheme.onSurface,
                                height: 1.5,
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
          if (match != null) ...<Widget>[
            const SizedBox(height: SukoonSpacing.sm),
            _MatchedCommandCard(
              match: match,
              onConfirm: () {
                HapticFeedback.mediumImpact();
                widget.onCommandChosen(match);
              },
            ),
          ] else if (words.isNotEmpty) ...<Widget>[
            const SizedBox(height: SukoonSpacing.sm),
            Row(
              children: <Widget>[
                Icon(
                  Icons.hearing_rounded,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'لم أتعرّف على أمر بعد — جرّب صياغة أخرى أو اختر من المقترحات.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: SukoonSpacing.md),
          Text(
            'أوامر مقترحة',
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: SukoonSpacing.xs),
          Wrap(
            spacing: SukoonSpacing.xs,
            runSpacing: SukoonSpacing.xs,
            children: <Widget>[
              for (final SukoonVoiceCommand command in suggestions)
                _VoiceCommandChip(
                  command: command,
                  highlighted: match?.command.id == command.id,
                  onTap: () => _chooseChip(command),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MatchedCommandCard extends StatelessWidget {
  const _MatchedCommandCard({required this.match, required this.onConfirm});

  final SukoonVoiceMatch match;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Semantics(
      container: true,
      label:
          'الأمر المطابق: ${match.command.title}، '
          'الثقة ${match.confidencePercent} بالمئة',
      child: Container(
        padding: const EdgeInsets.all(SukoonSpacing.sm),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: SukoonRadius.petalSmall.resolve(
            Directionality.of(context),
          ),
          border: Border.all(color: scheme.primary.withValues(alpha: 0.45)),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: SukoonRadius.petalSmall.resolve(
                  Directionality.of(context),
                ),
              ),
              child: Icon(
                match.command.icon,
                color: scheme.onPrimary,
                size: 22,
              ),
            ),
            const SizedBox(width: SukoonSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    match.command.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Confidence bar.
                  ClipRRect(
                    borderRadius: BorderRadius.circular(SukoonRadius.pill),
                    child: LinearProgressIndicator(
                      value: match.confidence,
                      minHeight: 6,
                      backgroundColor: scheme.onPrimaryContainer.withValues(
                        alpha: 0.18,
                      ),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        scheme.tertiary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'الثقة ${match.confidencePercent}٪ — «${match.matchedPhrase}»',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: SukoonSpacing.sm),
            Semantics(
              button: true,
              label: 'تنفيذ أمر ${match.command.title}',
              child: GestureDetector(
                onTap: onConfirm,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(SukoonRadius.pill),
                  ),
                  child: Text(
                    'تنفيذ',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoiceCommandChip extends StatelessWidget {
  const _VoiceCommandChip({
    required this.command,
    required this.highlighted,
    required this.onTap,
  });

  final SukoonVoiceCommand command;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: highlighted,
      label: 'أمر مقترح: ${command.title}',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: SukoonMotion.quick,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: highlighted
                ? scheme.primaryContainer
                : scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
            border: Border.all(
              color: highlighted ? scheme.primary : scheme.outlineVariant,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                command.icon,
                size: 17,
                color: highlighted
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                command.title,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: highlighted
                      ? scheme.onPrimaryContainer
                      : scheme.onSurface,
                ),
              ),
              if (highlighted) ...<Widget>[
                const SizedBox(width: 6),
                SukoonSeedDot(size: 6, color: scheme.tertiary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Screen-reader announcer
// ---------------------------------------------------------------------------

/// مُعلِن سكون: إعلانات لقارئ الشاشة عبر [SemanticsService] مع
/// مرآة بصرية اختيارية (تنبيه حبّة بتلة أسفل الشاشة) لمن لا يستخدم
/// قارئ شاشة لكنه فعّل الإعلانات المرئية.
/// Screen-reader announcements with an optional visual toast mirror.
///
/// ```dart
/// SukoonAnnouncer.announce(context, 'تم حفظ التغييرات');
/// SukoonAnnouncer.announce(context, 'فشل الاتصال',
///     assertive: true, showToast: true);
/// ```
abstract final class SukoonAnnouncer {
  static OverlayEntry? _toastEntry;
  static Timer? _toastTimer;

  /// Announces [message] to assistive technology. With [showToast],
  /// also mirrors it visually for [toastDuration]. [assertive]
  /// interrupts current speech (web engines honor the level).
  static Future<void> announce(
    BuildContext context,
    String message, {
    bool assertive = false,
    bool showToast = false,
    Duration toastDuration = const Duration(seconds: 3),
  }) async {
    final TextDirection direction = Directionality.of(context);
    final ui.FlutterView view = View.of(context);
    if (showToast) {
      _showToast(context, message, toastDuration);
    }
    await SemanticsService.sendAnnouncement(
      view,
      message,
      direction,
      assertiveness: assertive ? Assertiveness.assertive : Assertiveness.polite,
    );
  }

  /// Removes the visual toast mirror, if shown.
  static void clearToast() {
    _toastTimer?.cancel();
    _toastTimer = null;
    _toastEntry?.remove();
    _toastEntry = null;
  }

  static void _showToast(
    BuildContext context,
    String message,
    Duration duration,
  ) {
    final OverlayState? overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      return;
    }
    clearToast();
    final ThemeData theme = Theme.of(context);
    final TextDirection direction = Directionality.of(context);
    _toastEntry = OverlayEntry(
      builder: (BuildContext overlayContext) {
        return Positioned(
          left: SukoonSpacing.lg,
          right: SukoonSpacing.lg,
          bottom: SukoonSpacing.xl,
          child: Directionality(
            textDirection: direction,
            child: Theme(
              data: theme,
              child: SukoonAnnouncementToast(message: message),
            ),
          ),
        );
      },
    );
    overlay.insert(_toastEntry!);
    _toastTimer = Timer(duration, clearToast);
  }
}

/// التنبيه المرئي المرافق للإعلان — حبّة بتلة داكنة بنقطة بذرة.
/// The visual mirror of an announcement (also usable standalone).
class SukoonAnnouncementToast extends StatelessWidget {
  const SukoonAnnouncementToast({super.key, required this.message, this.icon});

  final String message;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      liveRegion: true,
      label: message,
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: reduceMotion ? Duration.zero : SukoonMotion.bloom,
          curve: SukoonMotion.bloomCurve,
          builder: (BuildContext context, double t, Widget? child) {
            return Opacity(
              opacity: t.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(0, 14 * (1 - t)),
                child: child,
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: SukoonSpacing.md,
              vertical: SukoonSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: scheme.inverseSurface,
              borderRadius: SukoonRadius.petal.resolve(
                Directionality.of(context),
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.22),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  icon ?? Icons.record_voice_over_rounded,
                  size: 18,
                  color: scheme.onInverseSurface,
                ),
                const SizedBox(width: SukoonSpacing.xs),
                Flexible(
                  child: Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onInverseSurface,
                      height: 1.45,
                    ),
                  ),
                ),
                const SizedBox(width: SukoonSpacing.xs),
                SukoonSeedDot(size: 6, color: scheme.tertiary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// منطقة حيّة: كلما تغيّرت [message] أُعلنت لقارئ الشاشة، و[child]
/// يُعرض كما هو. مفيدة لحالات التحميل والنتائج.
/// Live region: announces whenever [message] changes.
class SukoonLiveRegion extends StatefulWidget {
  const SukoonLiveRegion({
    super.key,
    required this.message,
    required this.child,
    this.assertive = false,
  });

  /// Current status text; changes are announced.
  final String message;

  final Widget child;
  final bool assertive;

  @override
  State<SukoonLiveRegion> createState() => _SukoonLiveRegionState();
}

class _SukoonLiveRegionState extends State<SukoonLiveRegion> {
  @override
  void didUpdateWidget(SukoonLiveRegion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.message != widget.message && widget.message.isNotEmpty) {
      SukoonAnnouncer.announce(
        context,
        widget.message,
        assertive: widget.assertive,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: widget.message,
      child: widget.child,
    );
  }
}

// ---------------------------------------------------------------------------
// Focus order visualizer (debug aid)
// ---------------------------------------------------------------------------

/// مستطيل قابل للتركيز مع تسميته، لتصوير ترتيب التركيز.
/// A focusable rectangle + label for the focus-order visualizer.
/// Coordinates are in the visualizer's local space.
class SukoonFocusRect {
  const SukoonFocusRect({required this.rect, required this.label});

  final Rect rect;

  /// Arabic label of the focusable element.
  final String label;
}

/// مُصوِّر ترتيب التركيز: يرسم إطارًا مرقّمًا فوق كل مستطيل بالترتيب
/// المُعطى — أداة تصحيح للمطوّرين لمراجعة مسار التنقّل بلوحة
/// المفاتيح وقارئ الشاشة. لا يتداخل مع اللمس ولا الدلالات.
/// Focus-order visualizer (debug aid): numbered outlines over the
/// given rects, in order. Ignores pointers and semantics.
///
/// ```dart
/// SukoonFocusOrderVisualizer(
///   rects: const [
///     SukoonFocusRect(rect: Rect.fromLTWH(16, 16, 120, 48), label: 'بحث'),
///   ],
///   child: myScreen,
/// )
/// ```
class SukoonFocusOrderVisualizer extends StatelessWidget {
  const SukoonFocusOrderVisualizer({
    super.key,
    required this.rects,
    this.child,
    this.enabled = true,
  });

  /// Focusable rects in traversal order.
  final List<SukoonFocusRect> rects;

  /// Content under the overlay. Null sizes to the rects' bounds.
  final Widget? child;

  /// When false, renders [child] untouched.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return child ?? const SizedBox.shrink();
    }
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Widget overlay = ExcludeSemantics(
      child: IgnorePointer(
        child: CustomPaint(
          painter: _FocusOrderPainter(
            rects: rects,
            lineColor: scheme.tertiary,
            badgeColor: scheme.tertiary,
            badgeTextColor: scheme.onTertiary,
            textDirection: Directionality.of(context),
          ),
          size: Size.infinite,
        ),
      ),
    );
    if (child == null) {
      return overlay;
    }
    return Stack(
      children: <Widget>[
        child!,
        Positioned.fill(child: overlay),
      ],
    );
  }
}

class _FocusOrderPainter extends CustomPainter {
  const _FocusOrderPainter({
    required this.rects,
    required this.lineColor,
    required this.badgeColor,
    required this.badgeTextColor,
    required this.textDirection,
  });

  final List<SukoonFocusRect> rects;
  final Color lineColor;
  final Color badgeColor;
  final Color badgeTextColor;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = lineColor;
    final Paint fillPaint = Paint()..color = lineColor.withValues(alpha: 0.10);
    for (int i = 0; i < rects.length; i++) {
      final Rect rect = rects[i].rect;
      final RRect rrect = RRect.fromRectAndRadius(
        rect,
        const Radius.circular(SukoonRadius.sm),
      );
      canvas.drawRRect(rrect, fillPaint);
      canvas.drawRRect(rrect, linePaint);

      // Number badge at the reading-start top corner.
      final double badgeRadius = 11;
      final Offset badgeCenter = Offset(
        textDirection == TextDirection.rtl ? rect.right : rect.left,
        rect.top,
      );
      canvas.drawCircle(badgeCenter, badgeRadius, Paint()..color = badgeColor);
      final TextPainter textPainter = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: TextStyle(
            color: badgeTextColor,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        badgeCenter - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(_FocusOrderPainter oldDelegate) =>
      oldDelegate.rects != rects ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.textDirection != textDirection;
}

// ---------------------------------------------------------------------------
// Readable preset + large targets + a11y scope
// ---------------------------------------------------------------------------

/// إعداد قراءة مريحة: تباعد حروف وكلمات وأسطر أوسع وتكبير خط —
/// مصمّم لعسر القراءة وضعف البصر. طبّقه على أي [TextStyle].
/// Dyslexia-friendly readable preset: wider letter/word/line spacing
/// plus a font scale. Apply it to any [TextStyle] with [applyTo].
///
/// ```dart
/// Text('نص مريح', style: SukoonReadablePreset.dyslexiaFriendly
///     .applyTo(theme.textTheme.bodyLarge!))
/// ```
class SukoonReadablePreset {
  const SukoonReadablePreset({
    required this.id,
    required this.labelAr,
    this.letterSpacing = 0,
    this.wordSpacing = 0,
    this.lineHeight = 1.5,
    this.fontScale = 1,
  });

  /// Stable id: `standard`, `dyslexia`, `large_print`, or custom.
  final String id;

  /// Arabic label for settings UI.
  final String labelAr;

  /// Extra letter spacing in logical pixels.
  final double letterSpacing;

  /// Extra word spacing in logical pixels.
  final double wordSpacing;

  /// Line height multiplier.
  final double lineHeight;

  /// Font size multiplier.
  final double fontScale;

  /// Default Sukoon reading rhythm.
  static const SukoonReadablePreset standard = SukoonReadablePreset(
    id: 'standard',
    labelAr: 'قياسي',
    lineHeight: 1.5,
  );

  /// Wider spacing + taller lines for dyslexia-friendly reading.
  static const SukoonReadablePreset dyslexiaFriendly = SukoonReadablePreset(
    id: 'dyslexia',
    labelAr: 'مريح لعسر القراءة',
    letterSpacing: 0.9,
    wordSpacing: 3.2,
    lineHeight: 1.9,
    fontScale: 1.08,
  );

  /// Bigger type with generous spacing for low vision.
  static const SukoonReadablePreset largePrint = SukoonReadablePreset(
    id: 'large_print',
    labelAr: 'خط كبير',
    letterSpacing: 0.5,
    wordSpacing: 2,
    lineHeight: 1.8,
    fontScale: 1.3,
  );

  /// All built-in presets, in settings order.
  static const List<SukoonReadablePreset> presets = <SukoonReadablePreset>[
    standard,
    dyslexiaFriendly,
    largePrint,
  ];

  /// True when this preset changes anything vs [standard].
  bool get isEnhanced => id != standard.id;

  /// Returns [style] with this preset's spacing and scale applied.
  TextStyle applyTo(TextStyle style) {
    return style.copyWith(
      letterSpacing: (style.letterSpacing ?? 0) + letterSpacing,
      wordSpacing: (style.wordSpacing ?? 0) + wordSpacing,
      height: lineHeight,
      fontSize: (style.fontSize ?? 14) * fontScale,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonReadablePreset && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// بلاطة تبديل القراءة المريحة مع معاينة حيّة للنص.
/// Toggle tile for the readable preset with a live text preview.
/// Controlled: pass [enabled] and react to [onChanged].
class SukoonReadableToggleTile extends StatelessWidget {
  const SukoonReadableToggleTile({
    super.key,
    required this.enabled,
    required this.onChanged,
    this.preset = SukoonReadablePreset.dyslexiaFriendly,
    this.previewText = 'القراءة الهادئة تبدأ من حروف تتنفّس ومسافات واضحة.',
  });

  final bool enabled;
  final ValueChanged<bool> onChanged;

  /// Preset previewed/applied when enabled.
  final SukoonReadablePreset preset;

  /// Sample sentence rendered with/without the preset.
  final String previewText;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextStyle base =
        theme.textTheme.bodyLarge ?? const TextStyle(fontSize: 16);
    return Semantics(
      container: true,
      toggled: enabled,
      label: 'القراءة المريحة: ${preset.labelAr}',
      child: Container(
        padding: const EdgeInsets.all(SukoonSpacing.md),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: SukoonRadius.petal.resolve(Directionality.of(context)),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: enabled
                        ? scheme.primaryContainer
                        : scheme.surfaceContainer,
                    borderRadius: SukoonRadius.petalSmall.resolve(
                      Directionality.of(context),
                    ),
                  ),
                  child: Icon(
                    Icons.spellcheck_rounded,
                    size: 21,
                    color: enabled
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: SukoonSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'قراءة مريحة',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        preset.labelAr,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                _SukoonA11ySwitch(
                  value: enabled,
                  semanticLabel: 'تبديل القراءة المريحة',
                  onChanged: onChanged,
                ),
              ],
            ),
            const SizedBox(height: SukoonSpacing.sm),
            Container(
              padding: const EdgeInsets.all(SukoonSpacing.sm),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: SukoonRadius.petalSmall.resolve(
                  Directionality.of(context),
                ),
              ),
              child: Text(
                previewText,
                style: (enabled ? preset.applyTo(base) : base).copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// مفتاح تبديل بتلة صغير مشترك داخل هذا الملف.
class _SukoonA11ySwitch extends StatelessWidget {
  const _SukoonA11ySwitch({
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      button: true,
      toggled: value,
      label: semanticLabel,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onChanged(!value);
        },
        child: AnimatedContainer(
          duration: reduceMotion ? Duration.zero : SukoonMotion.quick,
          width: 56,
          height: 34,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? scheme.primary : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
            border: Border.all(
              color: value ? scheme.primary : scheme.outlineVariant,
            ),
          ),
          child: AnimatedAlign(
            duration: reduceMotion ? Duration.zero : SukoonMotion.bloom,
            curve: SukoonMotion.bloomCurve,
            alignment: value
                ? (rtl ? Alignment.centerLeft : Alignment.centerRight)
                : (rtl ? Alignment.centerRight : Alignment.centerLeft),
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: value ? scheme.onPrimary : scheme.onSurfaceVariant,
                shape: BoxShape.circle,
              ),
              child: value
                  ? Icon(Icons.check_rounded, size: 15, color: scheme.primary)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// مساعد الأهداف الكبيرة: حد أدنى لحجم اللمس أكبر من القياسي.
/// Large-target mode helper (bigger minimum touch targets).
abstract final class SukoonLargeTargetMode {
  /// Standard Sukoon touch target.
  static const double standardSize = SukoonSpacing.touch; // 48

  /// Large-target size when the mode is on.
  static const double largeSize = 64;

  /// Minimum target size for the given mode.
  static double minSize(bool enabled) => enabled ? largeSize : standardSize;

  /// Padding to add around a [visualSize] control so its hit area
  /// reaches the minimum target.
  static double extraPadding(bool enabled, double visualSize) =>
      math.max(0, (minSize(enabled) - visualSize) / 2);
}

/// يفرض حدًا أدنى لحجم اللمس على [child] عند تفعيل الأهداف الكبيرة.
/// Enforces a minimum hit area around [child] in large-target mode.
class SukoonLargeTarget extends StatelessWidget {
  const SukoonLargeTarget({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return child;
    }
    final double min = SukoonLargeTargetMode.minSize(true);
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: min, minHeight: min),
      child: Center(widthFactor: 1, heightFactor: 1, child: child),
    );
  }
}

/// إعدادات إمكانية الوصول المشتركة عبر الشجرة.
/// Shared accessibility settings distributed via [SukoonA11yScope].
class SukoonA11ySettings {
  const SukoonA11ySettings({
    this.readablePreset = SukoonReadablePreset.standard,
    this.largeTargets = false,
    this.announceVisually = false,
  });

  final SukoonReadablePreset readablePreset;
  final bool largeTargets;

  /// Mirror screen-reader announcements as visual toasts.
  final bool announceVisually;

  SukoonA11ySettings copyWith({
    SukoonReadablePreset? readablePreset,
    bool? largeTargets,
    bool? announceVisually,
  }) {
    return SukoonA11ySettings(
      readablePreset: readablePreset ?? this.readablePreset,
      largeTargets: largeTargets ?? this.largeTargets,
      announceVisually: announceVisually ?? this.announceVisually,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonA11ySettings &&
      other.readablePreset == readablePreset &&
      other.largeTargets == largeTargets &&
      other.announceVisually == announceVisually;

  @override
  int get hashCode =>
      Object.hash(readablePreset, largeTargets, announceVisually);
}

/// يوزّع [SukoonA11ySettings] على الشجرة؛ اقرأها بـ
/// [SukoonA11yScope.of].
/// Distributes [SukoonA11ySettings] down the tree.
class SukoonA11yScope extends InheritedWidget {
  const SukoonA11yScope({
    super.key,
    required this.settings,
    required super.child,
  });

  final SukoonA11ySettings settings;

  /// Nearest settings, or defaults when no scope is present.
  static SukoonA11ySettings of(BuildContext context) {
    final SukoonA11yScope? scope = context
        .dependOnInheritedWidgetOfExactType<SukoonA11yScope>();
    return scope?.settings ?? const SukoonA11ySettings();
  }

  @override
  bool updateShouldNotify(SukoonA11yScope oldWidget) =>
      oldWidget.settings != settings;
}

// ---------------------------------------------------------------------------
// One-hand reachability
// ---------------------------------------------------------------------------

/// جهة الإبهام في وضع الوصول بيد واحدة.
enum SukoonReachSide {
  /// نحو بداية القراءة (يمين في RTL).
  start,

  /// نحو نهاية القراءة (يسار في RTL).
  end,

  /// للأسفل فقط دون إزاحة جانبية.
  center,
}

/// وضع الوصول بيد واحدة: يُزيح المحتوى للأسفل ونحو جهة الإبهام مع
/// مقبض للتبديل، فيصل الإبهام لأعلى الشاشة. متحكَّم به أو داخلي.
/// One-hand reachability: shifts content down and toward the thumb
/// side behind a toggle handle. Controlled via [shifted] or internal.
///
/// ```dart
/// SukoonReachabilityV2(
///   side: SukoonReachSide.end,
///   child: Scaffold(...),
/// )
/// ```
class SukoonReachabilityV2 extends StatefulWidget {
  const SukoonReachabilityV2({
    super.key,
    required this.child,
    this.shifted,
    this.onShiftedChanged,
    this.side = SukoonReachSide.end,
    this.shiftDown = 190,
    this.shiftSide = 26,
    this.showHandle = true,
  });

  final Widget child;

  /// Controlled shifted state; null = manage internally.
  final bool? shifted;
  final ValueChanged<bool>? onShiftedChanged;

  /// Thumb side the content leans toward.
  final SukoonReachSide side;

  /// Downward travel in logical pixels when shifted.
  final double shiftDown;

  /// Sideways travel toward [side].
  final double shiftSide;

  /// Shows the floating toggle handle.
  final bool showHandle;

  @override
  State<SukoonReachabilityV2> createState() => _SukoonReachabilityV2State();
}

class _SukoonReachabilityV2State extends State<SukoonReachabilityV2> {
  bool _internalShifted = false;

  bool get _shifted => widget.shifted ?? _internalShifted;

  void _setShifted(bool value) {
    HapticFeedback.selectionClick();
    if (widget.shifted == null) {
      setState(() => _internalShifted = value);
    }
    widget.onShiftedChanged?.call(value);
    SukoonAnnouncer.announce(
      context,
      value ? 'وضع اليد الواحدة مفعّل' : 'وضع اليد الواحدة متوقف',
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double sideSign = switch (widget.side) {
      SukoonReachSide.center => 0,
      SukoonReachSide.start => rtl ? 1 : -1,
      SukoonReachSide.end => rtl ? -1 : 1,
    };
    final Offset target = _shifted
        ? Offset(sideSign * widget.shiftSide, widget.shiftDown)
        : Offset.zero;

    return Stack(
      children: <Widget>[
        // Scrim behind shifted content; tap restores.
        if (_shifted)
          Positioned.fill(
            child: GestureDetector(
              onTap: () => _setShifted(false),
              child: ColoredBox(color: scheme.scrim.withValues(alpha: 0.28)),
            ),
          ),
        AnimatedContainer(
          duration: reduceMotion ? Duration.zero : SukoonMotion.settle,
          curve: SukoonMotion.travelCurve,
          transform: Matrix4.translationValues(target.dx, target.dy, 0),
          child: ClipRRect(
            borderRadius: _shifted
                ? SukoonRadius.petalLarge.resolve(Directionality.of(context))
                : BorderRadius.zero,
            child: widget.child,
          ),
        ),
        if (widget.showHandle)
          PositionedDirectional(
            bottom: SukoonSpacing.md,
            end: SukoonSpacing.md,
            child: Semantics(
              button: true,
              toggled: _shifted,
              label: _shifted
                  ? 'إيقاف وضع اليد الواحدة'
                  : 'تفعيل وضع اليد الواحدة',
              child: GestureDetector(
                onTap: () => _setShifted(!_shifted),
                onVerticalDragEnd: (DragEndDetails details) {
                  final double velocity = details.primaryVelocity ?? 0;
                  if (velocity > 250 && !_shifted) {
                    _setShifted(true);
                  } else if (velocity < -250 && _shifted) {
                    _setShifted(false);
                  }
                },
                child: AnimatedContainer(
                  duration: reduceMotion ? Duration.zero : SukoonMotion.quick,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: _shifted ? scheme.primary : scheme.inverseSurface,
                    borderRadius: BorderRadius.circular(SukoonRadius.pill),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.back_hand_rounded,
                        size: 18,
                        color: _shifted
                            ? scheme.onPrimary
                            : scheme.onInverseSurface,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'يد واحدة',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: _shifted
                              ? scheme.onPrimary
                              : scheme.onInverseSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 6),
                      SukoonSeedDot(size: 6, color: scheme.tertiary),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Haptic rhythm composer
// ---------------------------------------------------------------------------

/// قوة نبضة اهتزازية واحدة.
enum SukoonHapticStrength {
  /// خفيفة — نقرة تحديد.
  light,

  /// متوسطة — ارتطام متوسط.
  medium,

  /// قوية — ارتطام ثقيل.
  heavy,
}

/// تسميات ومدد قوى الاهتزاز.
extension SukoonHapticStrengthInfo on SukoonHapticStrength {
  /// Arabic label.
  String get labelAr => switch (this) {
    SukoonHapticStrength.light => 'خفيفة',
    SukoonHapticStrength.medium => 'متوسطة',
    SukoonHapticStrength.heavy => 'قوية',
  };

  /// Nominal vibration duration for export patterns.
  int get durationMs => switch (this) {
    SukoonHapticStrength.light => 24,
    SukoonHapticStrength.medium => 55,
    SukoonHapticStrength.heavy => 110,
  };
}

/// نبضة واحدة في إيقاع: إزاحة زمنية وقوة.
/// One beat: [offsetMs] from pattern start plus [strength].
class SukoonHapticRhythmBeat {
  const SukoonHapticRhythmBeat({
    required this.offsetMs,
    this.strength = SukoonHapticStrength.medium,
  }) : assert(offsetMs >= 0, 'offsetMs لا يكون سالبًا');

  final int offsetMs;
  final SukoonHapticStrength strength;

  @override
  bool operator ==(Object other) =>
      other is SukoonHapticRhythmBeat &&
      other.offsetMs == offsetMs &&
      other.strength == strength;

  @override
  int get hashCode => Object.hash(offsetMs, strength);

  @override
  String toString() => 'Beat(${offsetMs}ms, ${strength.name})';
}

/// نمط اهتزازي نقي قابل للتصدير: قائمة نبضات مرتبة، تصدير بصيغة
/// [انتظار، اهتزاز، انتظار، اهتزاز…] المتوافقة مع واجهات الاهتزاز،
/// وتكميم إيقاعي اختياري. قابل للاختبار دون واجهة.
/// Pure haptic pattern: ordered beats, export as the standard
/// `[wait, vibrate, wait, vibrate…]` list, optional quantization.
///
/// ```dart
/// var pattern = SukoonHapticRhythm.empty
///     .addBeat(const SukoonHapticRhythmBeat(offsetMs: 0))
///     .addBeat(const SukoonHapticRhythmBeat(offsetMs: 300,
///         strength: SukoonHapticStrength.heavy));
/// pattern.toExportList(); // [0, 55, 245, 110]
/// ```
class SukoonHapticRhythm {
  const SukoonHapticRhythm(this.beats);

  /// Beats sorted by offset (constructor does not sort — use
  /// [SukoonHapticRhythm.fromBeats] for unsorted input).
  final List<SukoonHapticRhythmBeat> beats;

  /// Empty pattern.
  static const SukoonHapticRhythm empty = SukoonHapticRhythm(
    <SukoonHapticRhythmBeat>[],
  );

  /// Builds a pattern from unsorted beats (sorts + de-duplicates
  /// beats closer than 30ms, keeping the stronger one).
  factory SukoonHapticRhythm.fromBeats(List<SukoonHapticRhythmBeat> input) {
    final List<SukoonHapticRhythmBeat> sorted =
        List<SukoonHapticRhythmBeat>.of(input)..sort(
          (SukoonHapticRhythmBeat a, SukoonHapticRhythmBeat b) =>
              a.offsetMs.compareTo(b.offsetMs),
        );
    final List<SukoonHapticRhythmBeat> result = <SukoonHapticRhythmBeat>[];
    for (final SukoonHapticRhythmBeat beat in sorted) {
      if (result.isNotEmpty && beat.offsetMs - result.last.offsetMs < 30) {
        if (beat.strength.index > result.last.strength.index) {
          result[result.length - 1] = SukoonHapticRhythmBeat(
            offsetMs: result.last.offsetMs,
            strength: beat.strength,
          );
        }
        continue;
      }
      result.add(beat);
    }
    return SukoonHapticRhythm(
      List<SukoonHapticRhythmBeat>.unmodifiable(result),
    );
  }

  /// Preset: double-thump heartbeat.
  static const SukoonHapticRhythm heartbeat = SukoonHapticRhythm(
    <SukoonHapticRhythmBeat>[
      SukoonHapticRhythmBeat(offsetMs: 0, strength: SukoonHapticStrength.heavy),
      SukoonHapticRhythmBeat(
        offsetMs: 220,
        strength: SukoonHapticStrength.medium,
      ),
      SukoonHapticRhythmBeat(
        offsetMs: 900,
        strength: SukoonHapticStrength.heavy,
      ),
      SukoonHapticRhythmBeat(
        offsetMs: 1120,
        strength: SukoonHapticStrength.medium,
      ),
    ],
  );

  /// Preset: rising success triple.
  static const SukoonHapticRhythm success = SukoonHapticRhythm(
    <SukoonHapticRhythmBeat>[
      SukoonHapticRhythmBeat(offsetMs: 0, strength: SukoonHapticStrength.light),
      SukoonHapticRhythmBeat(
        offsetMs: 140,
        strength: SukoonHapticStrength.medium,
      ),
      SukoonHapticRhythmBeat(
        offsetMs: 300,
        strength: SukoonHapticStrength.heavy,
      ),
    ],
  );

  /// Preset: urgent alert.
  static const SukoonHapticRhythm
  alert = SukoonHapticRhythm(<SukoonHapticRhythmBeat>[
    SukoonHapticRhythmBeat(offsetMs: 0, strength: SukoonHapticStrength.heavy),
    SukoonHapticRhythmBeat(offsetMs: 180, strength: SukoonHapticStrength.heavy),
    SukoonHapticRhythmBeat(offsetMs: 360, strength: SukoonHapticStrength.heavy),
  ]);

  bool get isEmpty => beats.isEmpty;
  int get beatCount => beats.length;

  /// Total span including the last beat's vibration.
  int get durationMs =>
      beats.isEmpty ? 0 : beats.last.offsetMs + beats.last.strength.durationMs;

  /// Returns a new pattern with [beat] inserted in order.
  SukoonHapticRhythm addBeat(SukoonHapticRhythmBeat beat) =>
      SukoonHapticRhythm.fromBeats(<SukoonHapticRhythmBeat>[...beats, beat]);

  /// Returns a new pattern without the last beat.
  SukoonHapticRhythm removeLast() => beats.isEmpty
      ? this
      : SukoonHapticRhythm(beats.sublist(0, beats.length - 1));

  /// Snaps every beat to the nearest [stepMs] grid (musical quantize).
  SukoonHapticRhythm quantized({int stepMs = 100}) {
    assert(stepMs > 0, 'stepMs يجب أن يكون موجبًا');
    return SukoonHapticRhythm.fromBeats(<SukoonHapticRhythmBeat>[
      for (final SukoonHapticRhythmBeat beat in beats)
        SukoonHapticRhythmBeat(
          offsetMs: (beat.offsetMs / stepMs).round() * stepMs,
          strength: beat.strength,
        ),
    ]);
  }

  /// Exports `[wait, vibrate, wait, vibrate…]` milliseconds — the
  /// format Android/iOS vibration APIs accept.
  List<int> toExportList() {
    final List<int> result = <int>[];
    int cursor = 0;
    for (final SukoonHapticRhythmBeat beat in beats) {
      result.add(math.max(0, beat.offsetMs - cursor));
      result.add(beat.strength.durationMs);
      cursor = beat.offsetMs + beat.strength.durationMs;
    }
    return result;
  }

  /// Rebuilds a pattern from an exported `[wait, vibrate, …]` list.
  /// Vibration length maps back to the nearest strength.
  factory SukoonHapticRhythm.fromExportList(List<int> exported) {
    final List<SukoonHapticRhythmBeat> result = <SukoonHapticRhythmBeat>[];
    int cursor = 0;
    for (int i = 0; i + 1 < exported.length; i += 2) {
      cursor += exported[i];
      final int vibrate = exported[i + 1];
      final SukoonHapticStrength strength = vibrate <= 35
          ? SukoonHapticStrength.light
          : vibrate <= 80
          ? SukoonHapticStrength.medium
          : SukoonHapticStrength.heavy;
      result.add(SukoonHapticRhythmBeat(offsetMs: cursor, strength: strength));
      cursor += vibrate;
    }
    return SukoonHapticRhythm.fromBeats(result);
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonHapticRhythm &&
      other.beats.length == beats.length &&
      List.generate(
        beats.length,
        (int i) => beats[i] == other.beats[i],
      ).every((bool e) => e);

  @override
  int get hashCode => Object.hashAll(beats);
}

/// مؤلِّف الإيقاع الاهتزازي: ثلاث وسائد (خفيفة/متوسطة/قوية) تُنقر
/// لبناء نمط، خط زمني بصري، تشغيل عبر [HapticFeedback]، وتصدير
/// النمط عبر [onPatternChanged] / [onExport].
/// Haptic rhythm composer: tap strength pads to record beats on a
/// timeline, play them back through [HapticFeedback], export the
/// pattern. Recording starts at the first tap.
///
/// ```dart
/// SukoonHapticRhythmComposer(
///   onPatternChanged: (pattern) => save(pattern.toExportList()),
/// )
/// ```
class SukoonHapticRhythmComposer extends StatefulWidget {
  const SukoonHapticRhythmComposer({
    super.key,
    this.initialPattern = SukoonHapticRhythm.empty,
    this.onPatternChanged,
    this.onExport,
    this.windowMs = 4000,
    this.beatPlayer,
  }) : assert(windowMs > 0, 'windowMs يجب أن يكون موجبًا');

  final SukoonHapticRhythm initialPattern;
  final ValueChanged<SukoonHapticRhythm>? onPatternChanged;

  /// Called with the exported `[wait, vibrate, …]` list.
  final ValueChanged<List<int>>? onExport;

  /// Timeline window length in milliseconds.
  final int windowMs;

  /// Injectable beat player (tests / custom haptic engines).
  /// Defaults to [HapticFeedback] by strength.
  final void Function(SukoonHapticRhythmBeat beat)? beatPlayer;

  @override
  State<SukoonHapticRhythmComposer> createState() =>
      _SukoonHapticRhythmComposerState();
}

class _SukoonHapticRhythmComposerState
    extends State<SukoonHapticRhythmComposer> {
  late SukoonHapticRhythm _pattern = widget.initialPattern;
  DateTime? _recordStart;
  bool _playing = false;
  final List<Timer> _playTimers = <Timer>[];

  @override
  void dispose() {
    for (final Timer timer in _playTimers) {
      timer.cancel();
    }
    super.dispose();
  }

  void _playBeat(SukoonHapticRhythmBeat beat) {
    if (widget.beatPlayer != null) {
      widget.beatPlayer!(beat);
      return;
    }
    switch (beat.strength) {
      case SukoonHapticStrength.light:
        HapticFeedback.selectionClick();
      case SukoonHapticStrength.medium:
        HapticFeedback.mediumImpact();
      case SukoonHapticStrength.heavy:
        HapticFeedback.heavyImpact();
    }
  }

  void _tapPad(SukoonHapticStrength strength) {
    final DateTime now = DateTime.now();
    _recordStart ??= now;
    final int offset = now.difference(_recordStart!).inMilliseconds;
    if (offset > widget.windowMs) {
      // Window full: restart recording from this tap.
      _recordStart = now;
      setState(() {
        _pattern = SukoonHapticRhythm.fromBeats(<SukoonHapticRhythmBeat>[
          SukoonHapticRhythmBeat(offsetMs: 0, strength: strength),
        ]);
      });
    } else {
      setState(() {
        _pattern = _pattern.addBeat(
          SukoonHapticRhythmBeat(offsetMs: offset, strength: strength),
        );
      });
    }
    _playBeat(SukoonHapticRhythmBeat(offsetMs: offset, strength: strength));
    widget.onPatternChanged?.call(_pattern);
  }

  void _play() {
    if (_pattern.isEmpty || _playing) {
      return;
    }
    setState(() => _playing = true);
    for (final SukoonHapticRhythmBeat beat in _pattern.beats) {
      _playTimers.add(
        Timer(Duration(milliseconds: beat.offsetMs), () => _playBeat(beat)),
      );
    }
    _playTimers.add(
      Timer(Duration(milliseconds: _pattern.durationMs + 60), () {
        if (mounted) {
          setState(() => _playing = false);
        }
      }),
    );
  }

  void _setPattern(SukoonHapticRhythm pattern) {
    setState(() {
      _pattern = pattern;
      _recordStart = null;
    });
    widget.onPatternChanged?.call(_pattern);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: SukoonRadius.petal.resolve(Directionality.of(context)),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.vibration, size: 20, color: scheme.primary),
              const SizedBox(width: SukoonSpacing.xs),
              Expanded(
                child: Text(
                  'إيقاع اهتزازي',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${_pattern.beatCount} نبضة · ${_pattern.durationMs}ms',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          // Timeline.
          Semantics(
            label: 'الخط الزمني: ${_pattern.beatCount} نبضة',
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: SukoonRadius.petalSmall.resolve(
                  Directionality.of(context),
                ),
              ),
              child: CustomPaint(
                painter: _HapticTimelinePainter(
                  pattern: _pattern,
                  windowMs: widget.windowMs,
                  lineColor: scheme.outlineVariant,
                  beatColor: scheme.primary,
                  seedColor: scheme.tertiary,
                  textDirection: Directionality.of(context),
                ),
                size: Size.infinite,
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          // Strength pads.
          Row(
            children: <Widget>[
              for (final SukoonHapticStrength strength
                  in SukoonHapticStrength.values) ...<Widget>[
                Expanded(
                  child: Semantics(
                    button: true,
                    label: 'وسادة نبضة ${strength.labelAr}',
                    child: GestureDetector(
                      onTap: () => _tapPad(strength),
                      child: Container(
                        height: 58 + strength.index * 10,
                        decoration: BoxDecoration(
                          color: Color.lerp(
                            scheme.primaryContainer,
                            scheme.primary,
                            strength.index / 2.4,
                          ),
                          borderRadius: SukoonRadius.petalSmall.resolve(
                            Directionality.of(context),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(
                              Icons.ads_click_rounded,
                              size: 18 + strength.index * 3,
                              color: strength == SukoonHapticStrength.heavy
                                  ? scheme.onPrimary
                                  : scheme.onPrimaryContainer,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              strength.labelAr,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: strength == SukoonHapticStrength.heavy
                                    ? scheme.onPrimary
                                    : scheme.onPrimaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (strength != SukoonHapticStrength.heavy)
                  const SizedBox(width: SukoonSpacing.xs),
              ],
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          // Presets.
          Wrap(
            spacing: SukoonSpacing.xs,
            children: <Widget>[
              _ComposerActionChip(
                label: 'نبض قلب',
                icon: Icons.favorite_rounded,
                onTap: () => _setPattern(SukoonHapticRhythm.heartbeat),
              ),
              _ComposerActionChip(
                label: 'نجاح',
                icon: Icons.check_circle_rounded,
                onTap: () => _setPattern(SukoonHapticRhythm.success),
              ),
              _ComposerActionChip(
                label: 'تنبيه',
                icon: Icons.warning_amber_rounded,
                onTap: () => _setPattern(SukoonHapticRhythm.alert),
              ),
              _ComposerActionChip(
                label: 'تكميم',
                icon: Icons.grid_on_rounded,
                onTap: _pattern.isEmpty
                    ? null
                    : () => _setPattern(_pattern.quantized()),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  button: true,
                  label: _playing ? 'جارٍ التشغيل' : 'تشغيل الإيقاع',
                  child: GestureDetector(
                    onTap: _pattern.isEmpty ? null : _play,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _pattern.isEmpty
                            ? scheme.surfaceContainerHighest
                            : scheme.primary,
                        borderRadius: BorderRadius.circular(SukoonRadius.pill),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            _playing
                                ? Icons.graphic_eq_rounded
                                : Icons.play_arrow_rounded,
                            size: 19,
                            color: _pattern.isEmpty
                                ? scheme.onSurfaceVariant
                                : scheme.onPrimary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _playing ? 'يُشغَّل…' : 'تشغيل',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: _pattern.isEmpty
                                  ? scheme.onSurfaceVariant
                                  : scheme.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: SukoonSpacing.xs),
              _ComposerIconButton(
                icon: Icons.undo_rounded,
                semanticLabel: 'تراجع عن آخر نبضة',
                onTap: _pattern.isEmpty
                    ? null
                    : () => _setPattern(_pattern.removeLast()),
              ),
              _ComposerIconButton(
                icon: Icons.delete_outline_rounded,
                semanticLabel: 'مسح الإيقاع',
                onTap: _pattern.isEmpty
                    ? null
                    : () => _setPattern(SukoonHapticRhythm.empty),
              ),
              _ComposerIconButton(
                icon: Icons.ios_share_rounded,
                semanticLabel: 'تصدير الإيقاع',
                onTap: _pattern.isEmpty
                    ? null
                    : () {
                        HapticFeedback.selectionClick();
                        widget.onExport?.call(_pattern.toExportList());
                        SukoonAnnouncer.announce(
                          context,
                          'تم تصدير إيقاع من ${_pattern.beatCount} نبضة',
                        );
                      },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ComposerActionChip extends StatelessWidget {
  const _ComposerActionChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Opacity(
          opacity: onTap == null ? 0.45 : 1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(SukoonRadius.pill),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: 15, color: scheme.onSurfaceVariant),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurface,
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

class _ComposerIconButton extends StatelessWidget {
  const _ComposerIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        child: Opacity(
          opacity: onTap == null ? 0.4 : 1,
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: scheme.surface,
              shape: BoxShape.circle,
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Icon(icon, size: 20, color: scheme.onSurface),
          ),
        ),
      ),
    );
  }
}

class _HapticTimelinePainter extends CustomPainter {
  const _HapticTimelinePainter({
    required this.pattern,
    required this.windowMs,
    required this.lineColor,
    required this.beatColor,
    required this.seedColor,
    required this.textDirection,
  });

  final SukoonHapticRhythm pattern;
  final int windowMs;
  final Color lineColor;
  final Color beatColor;
  final Color seedColor;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    const double pad = 14;
    final double y = size.height / 2;
    final double usable = size.width - pad * 2;
    // Baseline + second ticks.
    canvas.drawLine(
      Offset(pad, y),
      Offset(size.width - pad, y),
      Paint()
        ..color = lineColor
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    final int seconds = windowMs ~/ 1000;
    for (int s = 0; s <= seconds; s++) {
      final double fraction = (s * 1000) / windowMs;
      final double x = textDirection == TextDirection.rtl
          ? size.width - pad - usable * fraction
          : pad + usable * fraction;
      canvas.drawLine(
        Offset(x, y - 5),
        Offset(x, y + 5),
        Paint()
          ..color = lineColor
          ..strokeWidth = 1.4,
      );
    }
    for (final SukoonHapticRhythmBeat beat in pattern.beats) {
      final double fraction = (beat.offsetMs / windowMs).clamp(0.0, 1.0);
      final double x = textDirection == TextDirection.rtl
          ? size.width - pad - usable * fraction
          : pad + usable * fraction;
      final double radius = 5.0 + beat.strength.index * 2.6;
      final double barHeight = 12.0 + beat.strength.index * 8;
      canvas.drawLine(
        Offset(x, y - barHeight / 2),
        Offset(x, y + barHeight / 2),
        Paint()
          ..color = beatColor
          ..strokeWidth = 3.4
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
        Offset(x, y),
        radius * 0.62,
        Paint()..color = seedColor,
      );
    }
  }

  @override
  bool shouldRepaint(_HapticTimelinePainter oldDelegate) =>
      oldDelegate.pattern != pattern ||
      oldDelegate.windowMs != windowMs ||
      oldDelegate.textDirection != textDirection;
}
