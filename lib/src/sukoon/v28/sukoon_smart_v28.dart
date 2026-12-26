// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v28 (part C) — feedback that teaches, clocks that agree,
/// and a playlist you can scan.
///
/// Three linked pieces, all local logic on data the host app feeds in
/// (no microphone, no socket, no server inside the library):
///
///  * [SukoonFeedbackLearner] — parses Arabic voice/text feedback
///    («مش مهم», «ابعته بعدين», «ده مهم») about a notification into a
///    bounded, decaying weight adjustment on top of the v27
///    [SukoonRejectionPredictor], with a specific Arabic explanation.
///    Urgent is never suppressed, whatever the user said before.
///    Speech recognition itself is the host's adapter job; this file
///    consumes the transcript text only.
///  * [SukoonDuetClockSync] — an NTP-like offset/drift estimator over
///    ping samples from an abstract socket transport
///    ([SukoonDuetSocketTransport] + deterministic mock), so two
///    singers' devices can agree when «دلوقتي» is, with an Arabic
///    verdict that states the uncertainty instead of hiding it.
///  * [SukoonQrCode] — a pure-Dart QR encoder (byte mode, error
///    correction level M, versions 1–20 auto-selected, mask chosen
///    by the standard penalty rules) plus [SukoonAppLinks] generators
///    (assetlinks.json, Android intent-filter, apple-app-site-
///    association) so a weekly playlist deep link works as a
///    scannable QR and a verified https App Link / Universal Link.
///
/// Design: calm identity (docs/ANTI_SLOP.md). Solid surfaces, one
/// sage accent, gold only as the seed micro-mark, ledger rows,
/// Arabic body line-height 1.8, never letter-spaced Arabic.
/// No glow, no gradient text, no emoji icons, no hype copy.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../v26/sukoon_smart_v26.dart';
import '../v27/sukoon_smart_v27.dart';

/// Version stamp for v28 smart artifacts.
const String sukoonSmartV28Version = '28.0.0';

// Palette (file-local, mirrors v27 anti-slop tokens) -------------------------

const Color _ink = Color(0xFF15231A);
const Color _sage = Color(0xFF3E5C48);
const Color _muted = Color(0xFF5A6A5C);
const Color _cream = Color(0xFFF3EFE3);
const Color _gold = Color(0xFFC9A86A);
const Color _hairline = Color(0xFFD8D2BE);
const Color _surface = Color(0xFFFBF8EE);

const List<String> _fontFallback = <String>[
  'packages/sukoon_ui/SukoonArabic',
  'SukoonArabic',
];

/// Arabic body: line-height 1.8, no letter-spacing, ever.
TextStyle _body(double size, FontWeight w, Color c) => TextStyle(
  fontFamilyFallback: _fontFallback,
  fontSize: size,
  fontWeight: w,
  color: c,
  height: 1.8,
);

TextStyle _title(double size, Color c) => TextStyle(
  fontFamilyFallback: _fontFallback,
  fontSize: size,
  fontWeight: FontWeight.w800,
  color: c,
  height: 1.35,
);

BorderRadiusDirectional _petal(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

class _Seed extends StatelessWidget {
  const _Seed();
  @override
  Widget build(BuildContext context) => Container(
    width: 7,
    height: 7,
    decoration: const BoxDecoration(color: _gold, shape: BoxShape.circle),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
    decoration: BoxDecoration(
      color: _surface,
      borderRadius: _petal(28),
      border: Border.all(color: _hairline),
    ),
    child: child,
  );
}

class _LedgerRow extends StatelessWidget {
  const _LedgerRow({
    required this.index,
    required this.label,
    required this.value,
    this.note,
    this.last = false,
  });
  final String index;
  final String label;
  final String value;
  final String? note;
  final bool last;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      border: last ? null : const Border(bottom: BorderSide(color: _hairline)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 36,
          child: Text(index, style: _body(12.5, FontWeight.w800, _gold)),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(label, style: _body(15, FontWeight.w700, _ink)),
              if (note != null)
                Text(note!, style: _body(13, FontWeight.w500, _muted)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(value, style: _body(15, FontWeight.w800, _ink)),
      ],
    ),
  );
}

double _clamp01(double v) => v.isNaN ? 0 : v.clamp(0.0, 1.0);

// ===========================================================================
// 1. Rejection voice/text feedback learning
// ===========================================================================

/// What the user's spoken/typed feedback means for the predictor.
enum SukoonFeedbackIntent {
  /// «مش مهم» — push this channel toward digest.
  notImportant,

  /// «ابعته بعدين» — mild push toward deferring, not rejection.
  deferLater,

  /// «ده مهم» — pull this channel toward delivering now.
  important,

  /// «متزعجنيش تاني» — strong push toward digest for this channel.
  muteChannel,

  /// Nothing recognizable — no weight change, said out loud.
  unknown,
}

extension SukoonFeedbackIntentX on SukoonFeedbackIntent {
  String get labelAr => switch (this) {
    SukoonFeedbackIntent.notImportant => 'مش مهم',
    SukoonFeedbackIntent.deferLater => 'ابعته بعدين',
    SukoonFeedbackIntent.important => 'ده مهم',
    SukoonFeedbackIntent.muteChannel => 'متزعجنيش من القناة دي',
    SukoonFeedbackIntent.unknown => 'مش مفهومة',
  };

  /// Signed learning step before confidence scaling and clamping.
  /// Positive = more likely to be treated as rejectable.
  double get baseDelta => switch (this) {
    SukoonFeedbackIntent.notImportant => 0.18,
    SukoonFeedbackIntent.deferLater => 0.08,
    SukoonFeedbackIntent.important => -0.22,
    SukoonFeedbackIntent.muteChannel => 0.30,
    SukoonFeedbackIntent.unknown => 0,
  };
}

/// Result of parsing one feedback utterance.
@immutable
class SukoonFeedbackParse {
  const SukoonFeedbackParse({
    required this.intent,
    required this.confidence,
    required this.matchedPhraseAr,
    required this.normalizedText,
    required this.originalText,
  });

  final SukoonFeedbackIntent intent;

  /// 0..1 — exact phrase > contained phrase > single keyword.
  final double confidence;

  /// The phrase that matched ('' when unknown).
  final String matchedPhraseAr;

  /// Text after Arabic normalization (diacritics/hamza/ة/ى folded).
  final String normalizedText;
  final String originalText;

  String get explanationAr => intent == SukoonFeedbackIntent.unknown
      ? 'سمعت «$originalText» بس ما فهمتش قصدك — مفيش حاجة اتغيرت. '
            'جرّب: مش مهم، ابعته بعدين، أو ده مهم'
      : 'فهمتها «${intent.labelAr}» من كلمة «$matchedPhraseAr» '
            'بثقة ${(confidence * 100).round()}٪';
}

/// Egyptian-Arabic feedback parser. Rule-based and inspectable on
/// purpose: negation phrases («مش مهم», «متأجلهوش») are checked
/// before the positive words inside them, so «مش مهم» can never be
/// read as «مهم». The host supplies the transcript (its own speech
/// recognizer); this class never touches a microphone.
class SukoonFeedbackParser {
  const SukoonFeedbackParser._();

  /// Ordered: strongest/most specific first. Phrases are stored
  /// already normalized (see [normalize]).
  static const List<(SukoonFeedbackIntent, List<String>)> _rules =
      <(SukoonFeedbackIntent, List<String>)>[
        (
          SukoonFeedbackIntent.muteChannel,
          <String>[
            'متزعجنيش',
            'ما تزعجنيش',
            'متبعتش تاني',
            'ما تبعتش تاني',
            'وقف الاشعارات دي',
            'اسكت خالص',
            'زهقت من دي',
          ],
        ),
        (
          SukoonFeedbackIntent.notImportant,
          <String>[
            'مش مهم',
            'مش مهمه',
            'مالوش لازمه',
            'ملوش لازمه',
            'مش فارق',
            'مش فارقه',
            'مش محتاجه',
            'مش محتاجها',
            'تجاهل ده',
            'تجاهلها',
            'شيل ده',
            'مش لازم اشوفه',
          ],
        ),
        (
          SukoonFeedbackIntent.important,
          <String>[
            'متاجلهوش',
            'ما تاجلهوش',
            'ده مهم',
            'دي مهمه',
            'مهم جدا',
            'مهم اوي',
            'وصله دلوقتي',
            'لازم اشوفه',
            'لازم اشوفها',
            'ضروري',
            'مهم',
          ],
        ),
        (
          SukoonFeedbackIntent.deferLater,
          <String>[
            'ابعته بعدين',
            'ابعتها بعدين',
            'اجله',
            'اجلها',
            'فكرني بعدين',
            'مش دلوقتي',
            'وقت تاني',
            'لما افضي',
            'بكره',
            'بعدين',
          ],
        ),
      ];

  /// Folds Arabic spelling variants so «أجّله» and «اجله» match:
  /// strips diacritics/tatweel, folds hamza forms to ا, ة→ه, ى→ي,
  /// ؤ→و, ئ→ي, drops punctuation, collapses whitespace.
  static String normalize(String text) {
    final StringBuffer out = StringBuffer();
    for (final int rune in text.runes) {
      // Diacritics (fatha..sukun, superscript alef) and tatweel.
      if ((rune >= 0x064B && rune <= 0x0652) ||
          rune == 0x0670 ||
          rune == 0x0640) {
        continue;
      }
      final String ch = String.fromCharCode(rune);
      out.write(switch (ch) {
        'إ' || 'أ' || 'آ' || 'ٱ' => 'ا',
        'ة' => 'ه',
        'ى' => 'ي',
        'ؤ' => 'و',
        'ئ' => 'ي',
        '؟' || '?' || '!' || '،' || ',' || '.' || '؛' || ':' => ' ',
        _ => ch,
      });
    }
    return out.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static SukoonFeedbackParse parse(String text) {
    final String normalized = normalize(text);
    if (normalized.isNotEmpty) {
      for (final (SukoonFeedbackIntent intent, List<String> phrases)
          in _rules) {
        for (final String phrase in phrases) {
          if (normalized == phrase) {
            return SukoonFeedbackParse(
              intent: intent,
              confidence: 0.95,
              matchedPhraseAr: phrase,
              normalizedText: normalized,
              originalText: text,
            );
          }
          if (normalized.contains(phrase)) {
            // Longer phrase inside a sentence = surer than one word.
            final bool multiWord = phrase.contains(' ');
            return SukoonFeedbackParse(
              intent: intent,
              confidence: multiWord ? 0.85 : 0.65,
              matchedPhraseAr: phrase,
              normalizedText: normalized,
              originalText: text,
            );
          }
        }
      }
    }
    return SukoonFeedbackParse(
      intent: SukoonFeedbackIntent.unknown,
      confidence: 0,
      matchedPhraseAr: '',
      normalizedText: normalized,
      originalText: text,
    );
  }
}

/// Learned bias for one (app, channel) pair. Positive bias adds to
/// the rejection probability; it decays with a half-life so one
/// annoyed evening does not mute a channel forever.
@immutable
class SukoonChannelBias {
  const SukoonChannelBias({
    required this.appId,
    required this.channelId,
    required this.bias,
    required this.samples,
    required this.updatedAt,
    required this.lastIntent,
  });

  final String appId;
  final String channelId;

  /// -0.45..0.45 at [updatedAt] (before decay).
  final double bias;
  final int samples;
  final DateTime updatedAt;
  final SukoonFeedbackIntent lastIntent;

  /// Bias after exponential decay to [at] (half-life in days).
  double effectiveBias(DateTime at, {double halfLifeDays = 14}) {
    final double ageDays =
        at.difference(updatedAt).inMicroseconds / Duration.microsecondsPerDay;
    if (ageDays <= 0) return bias;
    return bias * math.pow(0.5, ageDays / halfLifeDays).toDouble();
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'appId': appId,
    'channelId': channelId,
    'bias': bias,
    'samples': samples,
    'updatedAt': updatedAt.toIso8601String(),
    'lastIntent': lastIntent.name,
  };

  static SukoonChannelBias? fromJson(Map<String, Object?> json) {
    final Object? app = json['appId'];
    final Object? ch = json['channelId'];
    final Object? bias = json['bias'];
    final Object? at = json['updatedAt'];
    if (app is! String || ch is! String || bias is! num || at is! String) {
      return null;
    }
    final DateTime? when = DateTime.tryParse(at);
    if (when == null) return null;
    SukoonFeedbackIntent intent = SukoonFeedbackIntent.unknown;
    for (final SukoonFeedbackIntent i in SukoonFeedbackIntent.values) {
      if (i.name == json['lastIntent']) intent = i;
    }
    return SukoonChannelBias(
      appId: app,
      channelId: ch,
      bias: bias.toDouble().clamp(-0.45, 0.45),
      samples: (json['samples'] as num?)?.toInt() ?? 1,
      updatedAt: when,
      lastIntent: intent,
    );
  }
}

/// What one feedback utterance changed, explained in Arabic.
@immutable
class SukoonFeedbackLearningResult {
  const SukoonFeedbackLearningResult({
    required this.parse,
    required this.appId,
    required this.channelId,
    required this.biasBefore,
    required this.biasAfter,
    required this.urgentProtected,
    required this.explanationAr,
  });

  final SukoonFeedbackParse parse;
  final String appId;
  final String channelId;

  /// Effective (decayed) bias before/after, -0.45..0.45.
  final double biasBefore;
  final double biasAfter;

  /// True when the feedback was about an urgent notification: the
  /// weight still learns, but delivery was never at risk.
  final bool urgentProtected;
  final String explanationAr;

  double get delta => biasAfter - biasBefore;
}

/// A v27 prediction adjusted by learned feedback bias.
@immutable
class SukoonAdjustedPrediction {
  const SukoonAdjustedPrediction({
    required this.base,
    required this.adjustedProbability,
    required this.action,
    required this.biasApplied,
    required this.urgentOverride,
    required this.explanationAr,
  });

  final SukoonRejectionPrediction base;
  final double adjustedProbability;
  final SukoonRejectionAction action;

  /// Decayed bias that was added (0 when nothing was learned).
  final double biasApplied;
  final bool urgentOverride;
  final String explanationAr;

  int get adjustedPercent => (adjustedProbability * 100).round();
}

/// Learns per-channel bias from Arabic feedback and applies it on
/// top of [SukoonRejectionPredictor] without forking its model:
/// adjusted p = clamp(base p + decayed bias), same decision
/// thresholds as v27, urgent always delivers.
class SukoonFeedbackLearner {
  SukoonFeedbackLearner({
    this.halfLifeDays = 14,
    DateTime Function()? clock,
    List<SukoonChannelBias> biases = const <SukoonChannelBias>[],
  }) : _clock = clock ?? DateTime.now,
       _biases = <String, SukoonChannelBias>{
         for (final SukoonChannelBias b in biases)
           '${b.appId}/${b.channelId}': b,
       };

  /// Days for a learned bias to fade to half. Default two weeks.
  final double halfLifeDays;
  final DateTime Function() _clock;
  final Map<String, SukoonChannelBias> _biases;

  static const double maxBias = 0.45;

  List<SukoonChannelBias> get biases =>
      List<SukoonChannelBias>.unmodifiable(_biases.values);

  /// Current decayed bias for a pair (0 when nothing learned).
  double biasFor(String appId, String channelId, {DateTime? at}) {
    final SukoonChannelBias? b = _biases['$appId/$channelId'];
    if (b == null) return 0;
    return b.effectiveBias(at ?? _clock(), halfLifeDays: halfLifeDays);
  }

  /// Parses [text] and, when understood, moves the channel bias.
  /// Unknown text changes nothing and says so. Feedback about an
  /// urgent notification still teaches the channel, but the result
  /// states plainly that urgent delivery was never suppressed.
  SukoonFeedbackLearningResult learn({
    required String text,
    required String appId,
    required String channelId,
    SukoonNotificationUrgency urgency = SukoonNotificationUrgency.normal,
    DateTime? at,
  }) {
    final DateTime when = at ?? _clock();
    final SukoonFeedbackParse parse = SukoonFeedbackParser.parse(text);
    final double before = biasFor(appId, channelId, at: when);
    final bool urgent = urgency == SukoonNotificationUrgency.urgent;
    if (parse.intent == SukoonFeedbackIntent.unknown) {
      return SukoonFeedbackLearningResult(
        parse: parse,
        appId: appId,
        channelId: channelId,
        biasBefore: before,
        biasAfter: before,
        urgentProtected: urgent,
        explanationAr: parse.explanationAr,
      );
    }
    final double after = (before + parse.intent.baseDelta * parse.confidence)
        .clamp(-maxBias, maxBias);
    final SukoonChannelBias? old = _biases['$appId/$channelId'];
    _biases['$appId/$channelId'] = SukoonChannelBias(
      appId: appId,
      channelId: channelId,
      bias: after,
      samples: (old?.samples ?? 0) + 1,
      updatedAt: when,
      lastIntent: parse.intent,
    );
    String pct(double v) => '${(v.abs() * 100).round()}٪';
    String dir(double v) =>
        v > 0.005 ? 'للمرفوض' : (v < -0.005 ? 'للمفتوح' : 'محايد');
    final String explanation =
        '${parse.explanationAr}. ميل $appId/$channelId اتحرك من '
        '${pct(before)} ${dir(before)} لـ${pct(after)} ${dir(after)}، '
        'وبيقل للنص كل ${halfLifeDays.round()} يوم لو ما كررتهاش'
        '${urgent ? '. وده كان عاجل، فوصوله ما كانش مهدد أصلًا — العاجل برّه التعلم' : ''}.';
    return SukoonFeedbackLearningResult(
      parse: parse,
      appId: appId,
      channelId: channelId,
      biasBefore: before,
      biasAfter: after,
      urgentProtected: urgent,
      explanationAr: explanation,
    );
  }

  /// Base prediction from [predictor], adjusted by learned bias.
  /// Same thresholds as v27 (<0.45 deliver, 0.45–0.75 defer,
  /// >0.75 digest); urgent always delivers now.
  SukoonAdjustedPrediction predictAdjusted(
    SukoonRejectionPredictor predictor, {
    required String appId,
    required String channelId,
    SukoonNotificationUrgency urgency = SukoonNotificationUrgency.normal,
    DateTime? at,
  }) {
    final DateTime when = at ?? _clock();
    final SukoonRejectionPrediction base = predictor.predict(
      appId: appId,
      channelId: channelId,
      urgency: urgency,
      at: when,
    );
    final double bias = biasFor(appId, channelId, at: when);
    final double p = _clamp01(base.rejectionProbability + bias);
    final bool urgent = urgency == SukoonNotificationUrgency.urgent;
    final SukoonRejectionAction action;
    if (urgent) {
      action = SukoonRejectionAction.deliverNow;
    } else if (predictor.isQuietHour(when.hour) || p > 0.75) {
      action = SukoonRejectionAction.addToDigest;
    } else if (p >= 0.45) {
      action = SukoonRejectionAction.deferToBetterHour;
    } else {
      action = SukoonRejectionAction.deliverNow;
    }
    final String biasNote = bias.abs() < 0.005
        ? 'مفيش تعلم سابق من كلامك عن القناة دي'
        : 'كلامك السابق حرّك الاحتمال من ${base.rejectionPercent}٪ '
              'لـ${(p * 100).round()}٪ '
              '(${bias > 0 ? 'قلت قبل كده إنها مش مهمة' : 'قلت قبل كده إنها مهمة'})';
    return SukoonAdjustedPrediction(
      base: base,
      adjustedProbability: p,
      action: action,
      biasApplied: bias,
      urgentOverride: urgent && p >= 0.45,
      explanationAr:
          '${action.labelAr} — احتمال الرفض ${(p * 100).round()}٪. '
          '$biasNote'
          '${urgent && p >= 0.45 ? '. وهو عاجل، فهيوصل دلوقتي مهما قال التعلم' : ''}.',
    );
  }

  String encode() => jsonEncode(<String, Object?>{
    'version': sukoonSmartV28Version,
    'halfLifeDays': halfLifeDays,
    'biases': _biases.values.map((b) => b.toJson()).toList(),
  });

  /// Never throws on corrupt data: bad rows are skipped.
  static SukoonFeedbackLearner decode(
    String encoded, {
    DateTime Function()? clock,
  }) {
    try {
      final Object? decoded = jsonDecode(encoded);
      if (decoded is Map<String, Object?>) {
        final Object? rows = decoded['biases'];
        final Object? half = decoded['halfLifeDays'];
        return SukoonFeedbackLearner(
          clock: clock,
          halfLifeDays: half is num ? half.toDouble() : 14,
          biases: <SukoonChannelBias>[
            if (rows is List<Object?>)
              for (final Object? row in rows)
                if (row is Map<String, Object?> &&
                    SukoonChannelBias.fromJson(row) != null)
                  SukoonChannelBias.fromJson(row)!,
          ],
        );
      }
    } on FormatException {
      // fall through to empty
    }
    return SukoonFeedbackLearner(clock: clock);
  }
}

/// Feedback panel: what was heard, what it changed, and tappable
/// example phrases (the host wires real speech recognition and
/// feeds transcripts to [SukoonFeedbackLearner.learn]).
class SukoonVoiceFeedbackCard extends StatelessWidget {
  const SukoonVoiceFeedbackCard({
    super.key,
    required this.result,
    this.onPhrase,
  });
  final SukoonFeedbackLearningResult result;
  final void Function(String phraseAr)? onPhrase;

  @override
  Widget build(BuildContext context) {
    const List<String> phrases = <String>['مش مهم', 'ابعته بعدين', 'ده مهم'];
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const _Seed(),
              const SizedBox(width: 8),
              Text(
                'كلامك بيعلّم الإشعارات',
                style: _body(12.5, FontWeight.w700, _sage),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('«${result.parse.originalText}»', style: _title(22, _ink)),
          const SizedBox(height: 8),
          _LedgerRow(
            index: '01',
            label: 'الفهم',
            value: result.parse.intent.labelAr,
            note: result.parse.explanationAr,
          ),
          _LedgerRow(
            index: '02',
            label: 'ميل القناة بعد التعلم',
            value: '${(result.biasAfter.abs() * 100).round()}٪',
            note: result.explanationAr,
            last: true,
          ),
          if (onPhrase != null) ...<Widget>[
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              children: <Widget>[
                for (final String phrase in phrases)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onPhrase!(phrase),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        'قول: $phrase',
                        style: _body(14, FontWeight.w800, _sage),
                      ),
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

// ===========================================================================
// 2. Duet socket clock-sync (NTP-like offset + drift estimation)
// ===========================================================================

/// One ping round-trip, NTP four-timestamp style (milliseconds).
/// t0/t3 are client clock, t1/t2 are server clock. The host's
/// socket fills these; the estimator does the math.
@immutable
class SukoonClockPingSample {
  const SukoonClockPingSample({
    required this.t0ClientSendMs,
    required this.t1ServerRecvMs,
    required this.t2ServerSendMs,
    required this.t3ClientRecvMs,
  });

  final double t0ClientSendMs;
  final double t1ServerRecvMs;
  final double t2ServerSendMs;
  final double t3ClientRecvMs;

  /// Server clock minus client clock, assuming symmetric delay.
  double get offsetMs =>
      ((t1ServerRecvMs - t0ClientSendMs) + (t2ServerSendMs - t3ClientRecvMs)) /
      2;

  /// Round-trip network time, server processing excluded.
  double get rttMs =>
      (t3ClientRecvMs - t0ClientSendMs) - (t2ServerSendMs - t1ServerRecvMs);

  /// Client-clock midpoint of the exchange (regression x value).
  double get clientMidMs => (t0ClientSendMs + t3ClientRecvMs) / 2;

  bool get isSane => rttMs >= 0 && t3ClientRecvMs >= t0ClientSendMs;
}

/// How much the estimate can be trusted, from measured uncertainty.
enum SukoonClockSyncQuality { excellent, good, fair, poor, measuring }

extension SukoonClockSyncQualityX on SukoonClockSyncQuality {
  String get labelAr => switch (this) {
    SukoonClockSyncQuality.excellent => 'ممتازة',
    SukoonClockSyncQuality.good => 'كويسة',
    SukoonClockSyncQuality.fair => 'مقبولة',
    SukoonClockSyncQuality.poor => 'ضعيفة',
    SukoonClockSyncQuality.measuring => 'لسه بنقيس',
  };
}

/// Offset + drift estimate with honest uncertainty.
@immutable
class SukoonClockSyncEstimate {
  const SukoonClockSyncEstimate({
    required this.offsetMs,
    required this.driftPpm,
    required this.bestRttMs,
    required this.jitterMs,
    required this.uncertaintyMs,
    required this.sampleCount,
    required this.usedSampleCount,
    required this.atClientMs,
  });

  /// Server − client clock at [atClientMs].
  final double offsetMs;

  /// Client clock drift relative to server, parts per million
  /// (positive = client runs fast, offset shrinks over time).
  final double driftPpm;
  final double bestRttMs;

  /// Spread (std-dev) of kept samples' offsets.
  final double jitterMs;

  /// ±ms the true offset plausibly sits within. Never hidden.
  final double uncertaintyMs;
  final int sampleCount;
  final int usedSampleCount;

  /// Client-clock instant [offsetMs] refers to.
  final double atClientMs;

  SukoonClockSyncQuality get quality {
    if (usedSampleCount < 3) return SukoonClockSyncQuality.measuring;
    if (uncertaintyMs <= 10) return SukoonClockSyncQuality.excellent;
    if (uncertaintyMs <= 30) return SukoonClockSyncQuality.good;
    if (uncertaintyMs <= 80) return SukoonClockSyncQuality.fair;
    return SukoonClockSyncQuality.poor;
  }

  /// Offset projected to a later client instant via drift.
  double offsetAtClientMs(double clientMs) =>
      offsetMs - driftPpm * 1e-6 * (clientMs - atClientMs);

  /// Server-clock reading corresponding to a client-clock reading.
  double toServerMs(double clientMs) => clientMs + offsetAtClientMs(clientMs);

  /// Client-clock reading corresponding to a server-clock target —
  /// «ابدأ الغنا لما ساعة السيرفر تبقى كذا» becomes a local timer.
  double toClientMs(double serverMs) =>
      serverMs - offsetAtClientMs(serverMs - offsetMs);

  String get verdictAr {
    if (quality == SukoonClockSyncQuality.measuring) {
      return 'لسه بنقيس — $usedSampleCount عينات بس، محتاجين ٣ على الأقل '
          'قبل ما نثق في أي رقم';
    }
    final String dir = offsetMs >= 0 ? 'قدام' : 'ورا';
    final String base =
        'ساعة السيرفر $dir ساعتك بـ${offsetMs.abs().round()} مللي ثانية، '
        'بهامش ±${uncertaintyMs.round()} — مزامنة ${quality.labelAr} '
        'من $usedSampleCount عينة (أحسن رايح-جاي ${bestRttMs.round()} مللي)';
    return switch (quality) {
      SukoonClockSyncQuality.excellent ||
      SukoonClockSyncQuality.good => '$base. ينفع نبدأ الدويتو على عدّ موحّد',
      SukoonClockSyncQuality.fair =>
        '$base. ينفع بروفة، والمنافسة تستنى شبكة أهدى',
      _ =>
        '$base. الشبكة مهزوزة — أجّلوا البداية الموحّدة أو قرّبوا من الراوتر',
    };
  }
}

/// NTP-like estimator: drops insane/outlier samples (RTT far above
/// the best), weights the rest by 1/(rtt+1), and fits offset vs.
/// time by weighted least squares so drift comes out of the slope.
/// Pure math on samples — testable without any socket.
class SukoonClockSyncEstimator {
  const SukoonClockSyncEstimator._();

  static SukoonClockSyncEstimate estimate(List<SukoonClockPingSample> samples) {
    final List<SukoonClockPingSample> sane = samples
        .where((s) => s.isSane)
        .toList();
    if (sane.isEmpty) {
      return const SukoonClockSyncEstimate(
        offsetMs: 0,
        driftPpm: 0,
        bestRttMs: 0,
        jitterMs: 0,
        uncertaintyMs: 999,
        sampleCount: 0,
        usedSampleCount: 0,
        atClientMs: 0,
      );
    }
    final double bestRtt = sane.map((s) => s.rttMs).reduce(math.min);
    // Outlier gate: a sample whose RTT is far above the best took a
    // detour; its offset is the least trustworthy. Keep at least 3
    // (or all, when fewer) so the gate never starves the fit.
    List<SukoonClockPingSample> kept = sane
        .where((s) => s.rttMs <= bestRtt * 2 + 50)
        .toList();
    if (kept.length < 3 && sane.length >= 3) {
      final List<SukoonClockPingSample> byRtt = List<SukoonClockPingSample>.of(
        sane,
      )..sort((a, b) => a.rttMs.compareTo(b.rttMs));
      kept = byRtt.take(3).toList();
    }

    // Weighted least squares: offset = a + b*(t - tRef).
    final double tRef = kept.last.clientMidMs;
    double sw = 0, sx = 0, sy = 0, sxx = 0, sxy = 0;
    for (final SukoonClockPingSample s in kept) {
      final double w = 1 / (s.rttMs + 1);
      final double x = s.clientMidMs - tRef;
      final double y = s.offsetMs;
      sw += w;
      sx += w * x;
      sy += w * y;
      sxx += w * x * x;
      sxy += w * x * y;
    }
    final double denom = sw * sxx - sx * sx;
    double slope = denom.abs() < 1e-9 ? 0 : (sw * sxy - sx * sy) / denom;
    // Drift from a short, jittery window is mostly noise: damp the
    // slope toward zero until the sample span earns trust, and
    // clamp to physically plausible clock drift (±1000 ppm).
    final double spanMs = kept.last.clientMidMs - kept.first.clientMidMs;
    slope *= spanMs / (spanMs + 20000);
    slope = slope.clamp(-0.001, 0.001);
    final double offsetAtRef = (sy - slope * sx) / sw;

    // Residual spread around the fit = jitter; uncertainty combines
    // half the best RTT (asymmetry bound) with jitter, damped by n.
    double varSum = 0;
    for (final SukoonClockPingSample s in kept) {
      final double predicted = offsetAtRef + slope * (s.clientMidMs - tRef);
      final double d = s.offsetMs - predicted;
      varSum += d * d;
    }
    final double jitter = math.sqrt(varSum / kept.length);
    final double uncertainty = bestRtt / 2 / math.sqrt(kept.length) + jitter;
    return SukoonClockSyncEstimate(
      offsetMs: offsetAtRef,
      // slope = d(offset)/dt; client fast => offset shrinks.
      driftPpm: -slope * 1e6,
      bestRttMs: bestRtt,
      jitterMs: jitter,
      uncertaintyMs: uncertainty,
      sampleCount: samples.length,
      usedSampleCount: kept.length,
      atClientMs: tRef,
    );
  }
}

/// A scheduled duet start, in server time, convertible to local.
@immutable
class SukoonDuetStartCue {
  const SukoonDuetStartCue({
    required this.cueId,
    required this.startAtServerMs,
    this.countInBeats = 4,
    this.bpm = 90,
  });

  final String cueId;
  final double startAtServerMs;
  final int countInBeats;
  final double bpm;

  /// Milliseconds of count-in before the first sung beat.
  double get countInMs => countInBeats * 60000 / bpm;

  /// Client-clock instant to start the count-in, given an estimate.
  double countInStartClientMs(SukoonClockSyncEstimate estimate) =>
      estimate.toClientMs(startAtServerMs - countInMs);

  String labelAr(SukoonClockSyncEstimate estimate, double nowClientMs) {
    final double inMs = countInStartClientMs(estimate) - nowClientMs;
    if (inMs <= 0) return 'العدّ بدأ — $countInBeats ضربات على $bpm';
    return 'العدّ يبدأ بعد ${(inMs / 1000).toStringAsFixed(1)} ثانية، '
        '$countInBeats ضربات على ${bpm.round()} في الدقيقة';
  }
}

/// Transport the host wires to its real socket/WebRTC data channel.
/// The library defines the contract and the math; it opens nothing.
abstract interface class SukoonDuetSocketTransport {
  /// One four-timestamp ping exchange with the server/peer.
  Future<SukoonClockPingSample> ping();

  /// Sends a start cue (server-time based) to the room.
  Future<void> sendStartCue(SukoonDuetStartCue cue);

  Future<void> close();
}

/// Deterministic mock transport: a virtual server clock with a
/// known offset/drift and seeded jitter, so tests can assert the
/// estimator recovers the truth. Virtual time advances per ping —
/// no real waiting, no randomness between runs.
class SukoonMockDuetSocketTransport implements SukoonDuetSocketTransport {
  SukoonMockDuetSocketTransport({
    this.trueOffsetMs = 250,
    this.trueDriftPpm = 40,
    this.baseRttMs = 60,
    this.jitterMs = 8,
    this.serverProcessingMs = 2,
    this.pingIntervalMs = 1000,
    int seed = 28,
    double startClientMs = 1700000000000,
  }) : _state = seed & 0x7fffffff,
       _nowClientMs = startClientMs,
       _epochClientMs = startClientMs;

  /// Server − client at construction time.
  final double trueOffsetMs;

  /// Positive = client clock runs fast.
  final double trueDriftPpm;
  final double baseRttMs;

  /// ± jitter applied independently to each leg.
  final double jitterMs;
  final double serverProcessingMs;
  final double pingIntervalMs;

  int _state;
  double _nowClientMs;
  final double _epochClientMs;
  final List<SukoonDuetStartCue> sentCues = <SukoonDuetStartCue>[];
  bool closed = false;

  double get nowClientMs => _nowClientMs;

  double _nextJitter() {
    // LCG (Numerical Recipes constants) — deterministic by seed.
    _state = (_state * 1664525 + 1013904223) & 0xffffffff;
    final double unit = (_state >> 8) / 16777216.0; // 0..1
    return (unit * 2 - 1) * jitterMs;
  }

  double _serverNow(double clientMs) =>
      clientMs +
      trueOffsetMs -
      trueDriftPpm * 1e-6 * (clientMs - _epochClientMs);

  @override
  Future<SukoonClockPingSample> ping() async {
    final double t0 = _nowClientMs;
    final double up = math.max(1, baseRttMs / 2 + _nextJitter());
    final double down = math.max(1, baseRttMs / 2 + _nextJitter());
    final double t1 = _serverNow(t0 + up);
    final double t2 = t1 + serverProcessingMs;
    final double t3 = t0 + up + serverProcessingMs + down;
    _nowClientMs = t0 + pingIntervalMs;
    return SukoonClockPingSample(
      t0ClientSendMs: t0,
      t1ServerRecvMs: t1,
      t2ServerSendMs: t2,
      t3ClientRecvMs: t3,
    );
  }

  @override
  Future<void> sendStartCue(SukoonDuetStartCue cue) async {
    sentCues.add(cue);
  }

  @override
  Future<void> close() async {
    closed = true;
  }
}

/// Runs ping rounds over a transport and keeps the estimate fresh.
class SukoonDuetClockSync {
  SukoonDuetClockSync({required this.transport, this.maxSamples = 24});

  final SukoonDuetSocketTransport transport;
  final int maxSamples;
  final List<SukoonClockPingSample> _samples = <SukoonClockPingSample>[];

  List<SukoonClockPingSample> get samples =>
      List<SukoonClockPingSample>.unmodifiable(_samples);

  SukoonClockSyncEstimate get estimate =>
      SukoonClockSyncEstimator.estimate(_samples);

  /// Pings [rounds] times (host controls pacing between rounds in
  /// real use; the mock advances virtual time itself).
  Future<SukoonClockSyncEstimate> sync({int rounds = 8}) async {
    for (int i = 0; i < rounds; i++) {
      _samples.add(await transport.ping());
      if (_samples.length > maxSamples) _samples.removeAt(0);
    }
    return estimate;
  }

  /// Builds a cue starting [leadMs] of server time from now and
  /// sends it through the transport.
  Future<SukoonDuetStartCue> scheduleCue({
    required String cueId,
    required double nowClientMs,
    double leadMs = 4000,
    int countInBeats = 4,
    double bpm = 90,
  }) async {
    final SukoonDuetStartCue cue = SukoonDuetStartCue(
      cueId: cueId,
      startAtServerMs: estimate.toServerMs(nowClientMs) + leadMs,
      countInBeats: countInBeats,
      bpm: bpm,
    );
    await transport.sendStartCue(cue);
    return cue;
  }
}

/// Clock-sync panel: verdict first, then the measured ledger.
class SukoonDuetSyncCard extends StatelessWidget {
  const SukoonDuetSyncCard({
    super.key,
    required this.estimate,
    this.cueLabelAr,
  });
  final SukoonClockSyncEstimate estimate;
  final String? cueLabelAr;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const _Seed(),
              const SizedBox(width: 8),
              Text(
                'ساعتين على إيقاع واحد',
                style: _body(12.5, FontWeight.w700, _sage),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('مزامنة ${estimate.quality.labelAr}', style: _title(22, _ink)),
          Text(estimate.verdictAr, style: _body(14, FontWeight.w500, _muted)),
          const SizedBox(height: 8),
          _LedgerRow(
            index: '01',
            label: 'فرق الساعة',
            value: '${estimate.offsetMs.round()} مللي',
            note: 'سيرفر ناقص جهازك، بهامش ±${estimate.uncertaintyMs.round()}',
          ),
          _LedgerRow(
            index: '02',
            label: 'انحراف ساعتك',
            value: '${estimate.driftPpm.toStringAsFixed(0)} ppm',
            note: 'بيتعوّض في كل تحويل، فالعدّ ما بيهربش مع الوقت',
          ),
          _LedgerRow(
            index: '03',
            label: 'الشبكة',
            value: '${estimate.bestRttMs.round()} مللي',
            note:
                'أحسن رايح-جاي من ${estimate.usedSampleCount} عينة، '
                'اهتزاز ${estimate.jitterMs.toStringAsFixed(1)} مللي',
            last: cueLabelAr == null,
          ),
          if (cueLabelAr != null)
            _LedgerRow(
              index: '04',
              label: 'بداية موحّدة',
              value: 'جاهزة',
              note: cueLabelAr,
              last: true,
            ),
        ],
      ),
    );
  }
}

// ===========================================================================
// 3. Playlist QR (pure-Dart QR encoder) + App Links generators
// ===========================================================================

/// Thrown when a payload exceeds version 20-M byte capacity.
class SukoonQrTooLargeException implements Exception {
  const SukoonQrTooLargeException({
    required this.payloadBytes,
    required this.maxBytes,
  });
  final int payloadBytes;
  final int maxBytes;
  String get messageAr =>
      'الرابط $payloadBytes بايت وأكبر QR عندنا (إصدار ٢٠، تصحيح M) '
      'بيشيل $maxBytes بايت — قصّر القائمة أو ابعت الرابط نصًا';
  @override
  String toString() => messageAr;
}

/// A QR code matrix, ready to render. Byte mode, error-correction
/// level M, versions 1–20 auto-selected (smallest that fits), mask
/// chosen by the standard four penalty rules. Implemented from the
/// QR specification structure (function patterns, BCH format/version
/// bits, Reed–Solomon over GF(256), block interleaving) in pure
/// Dart — no package, works on every platform including web.
@immutable
class SukoonQrCode {
  const SukoonQrCode._({
    required this.payload,
    required this.version,
    required this.mask,
    required this.modules,
    required this.capacityBytes,
  });

  final String payload;

  /// 1..20.
  final int version;

  /// 0..7, the mask that won the penalty evaluation.
  final int mask;

  /// Row-major modules, true = dark. No quiet zone included.
  final List<List<bool>> modules;

  /// Byte capacity of this version at level M.
  final int capacityBytes;

  int get size => modules.length;
  bool isDark(int x, int y) => modules[y][x];
  int get darkCount =>
      modules.fold(0, (sum, row) => sum + row.where((m) => m).length);

  String get explanationAr =>
      'QR إصدار $version (${size}×$size وحدة)، تصحيح خطأ M، '
      'قناع $mask — بيشيل لحد $capacityBytes بايت، '
      'ورابطك ${utf8.encode(payload).length} بايت';

  /// Encodes [text] as UTF-8 bytes. [forceMask] exists for tests
  /// and spec cross-checks; production callers leave it null.
  static SukoonQrCode encode(String text, {int? forceMask}) {
    final List<int> bytes = utf8.encode(text);
    for (int version = 1; version <= _maxVersion; version++) {
      if (bytes.length <= _byteCapacity(version)) {
        return _encodeAtVersion(text, bytes, version, forceMask);
      }
    }
    throw SukoonQrTooLargeException(
      payloadBytes: bytes.length,
      maxBytes: _byteCapacity(_maxVersion),
    );
  }

  /// Null instead of throwing when the payload is too large.
  static SukoonQrCode? tryEncode(String text) {
    try {
      return encode(text);
    } on SukoonQrTooLargeException {
      return null;
    }
  }

  static const int _maxVersion = 20;

  /// EC codewords per block, level M, versions 1..20.
  static const List<int> _ecPerBlockM = <int>[
    10,
    16,
    26,
    18,
    24,
    16,
    18,
    22,
    22,
    26,
    30,
    22,
    22,
    24,
    24,
    28,
    28,
    26,
    26,
    26,
  ];

  /// Number of EC blocks, level M, versions 1..20.
  static const List<int> _numBlocksM = <int>[
    1,
    1,
    1,
    2,
    2,
    4,
    4,
    4,
    5,
    5,
    5,
    8,
    9,
    9,
    10,
    10,
    11,
    13,
    14,
    16,
  ];

  static int _totalCodewords(int version) {
    int result = (16 * version + 128) * version + 64;
    if (version >= 2) {
      final int numAlign = version ~/ 7 + 2;
      result -= (25 * numAlign - 10) * numAlign - 55;
      if (version >= 7) result -= 36;
    }
    return result ~/ 8;
  }

  static int _dataCodewords(int version) =>
      _totalCodewords(version) -
      _ecPerBlockM[version - 1] * _numBlocksM[version - 1];

  static int _byteCapacity(int version) {
    final int headerBits = 4 + (version <= 9 ? 8 : 16);
    return (_dataCodewords(version) * 8 - headerBits) ~/ 8;
  }

  /// Byte capacity at level M for [version] (1..20), for hosts that
  /// want to budget link length before encoding.
  static int byteCapacityForVersion(int version) {
    assert(version >= 1 && version <= _maxVersion);
    return _byteCapacity(version);
  }

  static SukoonQrCode _encodeAtVersion(
    String text,
    List<int> bytes,
    int version,
    int? forceMask,
  ) {
    final List<int> data = _dataCodewordsFor(bytes, version);
    final List<int> codewords = _addEccAndInterleave(data, version);
    final int size = version * 4 + 17;

    List<List<bool>>? best;
    int bestMask = 0;
    int bestPenalty = 1 << 62;
    for (int mask = 0; mask < 8; mask++) {
      if (forceMask != null && mask != forceMask) continue;
      final _QrCanvas canvas = _QrCanvas(size);
      canvas.drawFunctionPatterns(version);
      canvas.drawCodewords(codewords, mask);
      canvas.drawFormatBits(mask);
      final int penalty = canvas.penaltyScore();
      if (penalty < bestPenalty) {
        bestPenalty = penalty;
        bestMask = mask;
        best = canvas.modules;
      }
    }
    return SukoonQrCode._(
      payload: text,
      version: version,
      mask: bestMask,
      modules: List<List<bool>>.unmodifiable(
        best!.map((row) => List<bool>.unmodifiable(row)),
      ),
      capacityBytes: _byteCapacity(version),
    );
  }

  /// Bitstream: mode 0100, length, bytes, terminator, pad EC/11.
  static List<int> _dataCodewordsFor(List<int> bytes, int version) {
    final int capacityBits = _dataCodewords(version) * 8;
    final List<bool> bits = <bool>[];
    void append(int value, int length) {
      for (int i = length - 1; i >= 0; i--) {
        bits.add(((value >>> i) & 1) != 0);
      }
    }

    append(0x4, 4); // byte mode
    append(bytes.length, version <= 9 ? 8 : 16);
    for (final int b in bytes) {
      append(b, 8);
    }
    append(0, math.min(4, capacityBits - bits.length));
    append(0, (8 - bits.length % 8) % 8);
    for (int pad = 0xEC; bits.length < capacityBits; pad ^= 0xEC ^ 0x11) {
      append(pad, 8);
    }
    return <int>[
      for (int i = 0; i < bits.length; i += 8)
        bits
            .sublist(i, i + 8)
            .fold(0, (acc, bit) => (acc << 1) | (bit ? 1 : 0)),
    ];
  }

  static List<int> _addEccAndInterleave(List<int> data, int version) {
    final int numBlocks = _numBlocksM[version - 1];
    final int ecLen = _ecPerBlockM[version - 1];
    final int total = _totalCodewords(version);
    final int numShortBlocks = numBlocks - total % numBlocks;
    final int shortBlockLen = total ~/ numBlocks;
    final List<List<int>> blocks = <List<int>>[];
    final List<int> divisor = _reedSolomonDivisor(ecLen);
    int k = 0;
    for (int i = 0; i < numBlocks; i++) {
      final int datLen = shortBlockLen - ecLen + (i >= numShortBlocks ? 1 : 0);
      final List<int> block = data.sublist(k, k + datLen);
      k += datLen;
      final List<int> ecc = _reedSolomonRemainder(block, divisor);
      if (i < numShortBlocks) block.add(0); // pad slot, skipped below
      blocks.add(<int>[...block, ...ecc]);
    }
    final List<int> result = <int>[];
    final int maxLen = blocks.map((b) => b.length).reduce(math.max);
    for (int i = 0; i < maxLen; i++) {
      for (int j = 0; j < blocks.length; j++) {
        if (i != shortBlockLen - ecLen || j >= numShortBlocks) {
          result.add(blocks[j][i]);
        }
      }
    }
    return result;
  }

  static List<int> _reedSolomonDivisor(int degree) {
    final List<int> result = <int>[...List<int>.filled(degree - 1, 0), 1];
    int root = 1;
    for (int i = 0; i < degree; i++) {
      for (int j = 0; j < result.length; j++) {
        result[j] = _gfMultiply(result[j], root);
        if (j + 1 < result.length) result[j] ^= result[j + 1];
      }
      root = _gfMultiply(root, 0x02);
    }
    return result;
  }

  static List<int> _reedSolomonRemainder(List<int> data, List<int> divisor) {
    final List<int> result = List<int>.filled(
      divisor.length,
      0,
      growable: true,
    );
    for (final int b in data) {
      final int factor = b ^ result.removeAt(0);
      result.add(0);
      for (int i = 0; i < result.length; i++) {
        result[i] ^= _gfMultiply(divisor[i], factor);
      }
    }
    return result;
  }

  /// GF(256) multiply, primitive polynomial x^8+x^4+x^3+x^2+1.
  static int _gfMultiply(int x, int y) {
    int z = 0;
    for (int i = 7; i >= 0; i--) {
      z = (z << 1) ^ ((z >>> 7) * 0x11D);
      if (((y >>> i) & 1) != 0) z ^= x;
    }
    return z;
  }
}

/// Mutable module canvas used only while encoding.
class _QrCanvas {
  _QrCanvas(this.size)
    : modules = List<List<bool>>.generate(
        size,
        (_) => List<bool>.filled(size, false),
      ),
      _function = List<List<bool>>.generate(
        size,
        (_) => List<bool>.filled(size, false),
      );

  final int size;
  final List<List<bool>> modules;
  final List<List<bool>> _function;

  void _setFunction(int x, int y, bool dark) {
    if (x < 0 || x >= size || y < 0 || y >= size) return;
    modules[y][x] = dark;
    _function[y][x] = true;
  }

  static bool _bit(int value, int i) => ((value >>> i) & 1) != 0;

  void drawFunctionPatterns(int version) {
    // Timing.
    for (int i = 0; i < size; i++) {
      _setFunction(6, i, i % 2 == 0);
      _setFunction(i, 6, i % 2 == 0);
    }
    // Finders.
    _drawFinder(3, 3);
    _drawFinder(size - 4, 3);
    _drawFinder(3, size - 4);
    // Alignment.
    final List<int> align = _alignmentPositions(version);
    for (int i = 0; i < align.length; i++) {
      for (int j = 0; j < align.length; j++) {
        final bool corner =
            (i == 0 && j == 0) ||
            (i == 0 && j == align.length - 1) ||
            (i == align.length - 1 && j == 0);
        if (!corner) _drawAlignment(align[j], align[i]);
      }
    }
    // Reserve format bits (drawn for real after masking) + version.
    drawFormatBits(0);
    if (version >= 7) _drawVersionBits(version);
  }

  List<int> _alignmentPositions(int version) {
    if (version == 1) return const <int>[];
    final int num = version ~/ 7 + 2;
    final int step = version == 32
        ? 26
        : ((version * 4 + num * 2 + 1) ~/ (num * 2 - 2)) * 2;
    final List<int> result = List<int>.filled(num, 0);
    result[0] = 6;
    int pos = size - 7;
    for (int i = num - 1; i >= 1; i--, pos -= step) {
      result[i] = pos;
    }
    return result;
  }

  void _drawFinder(int cx, int cy) {
    for (int dy = -4; dy <= 4; dy++) {
      for (int dx = -4; dx <= 4; dx++) {
        final int dist = math.max(dx.abs(), dy.abs());
        _setFunction(cx + dx, cy + dy, dist != 2 && dist != 4);
      }
    }
  }

  void _drawAlignment(int cx, int cy) {
    for (int dy = -2; dy <= 2; dy++) {
      for (int dx = -2; dx <= 2; dx++) {
        _setFunction(cx + dx, cy + dy, math.max(dx.abs(), dy.abs()) != 1);
      }
    }
  }

  void drawFormatBits(int mask) {
    // Level M format bits = 0b00.
    final int data = mask;
    int rem = data;
    for (int i = 0; i < 10; i++) {
      rem = (rem << 1) ^ ((rem >>> 9) * 0x537);
    }
    final int bits = ((data << 10) | rem) ^ 0x5412;
    for (int i = 0; i <= 5; i++) {
      _setFunction(8, i, _bit(bits, i));
    }
    _setFunction(8, 7, _bit(bits, 6));
    _setFunction(8, 8, _bit(bits, 7));
    _setFunction(7, 8, _bit(bits, 8));
    for (int i = 9; i < 15; i++) {
      _setFunction(14 - i, 8, _bit(bits, i));
    }
    for (int i = 0; i < 8; i++) {
      _setFunction(size - 1 - i, 8, _bit(bits, i));
    }
    for (int i = 8; i < 15; i++) {
      _setFunction(8, size - 15 + i, _bit(bits, i));
    }
    _setFunction(8, size - 8, true); // dark module
  }

  void _drawVersionBits(int version) {
    int rem = version;
    for (int i = 0; i < 12; i++) {
      rem = (rem << 1) ^ ((rem >>> 11) * 0x1F25);
    }
    final int bits = (version << 12) | rem;
    for (int i = 0; i < 18; i++) {
      final bool dark = _bit(bits, i);
      _setFunction(size - 11 + i % 3, i ~/ 3, dark);
      _setFunction(i ~/ 3, size - 11 + i % 3, dark);
    }
  }

  void drawCodewords(List<int> codewords, int mask) {
    int i = 0; // bit index
    final int totalBits = codewords.length * 8;
    bool upward = true;
    for (int right = size - 1; right >= 1; right -= 2) {
      if (right == 6) right = 5;
      for (int vert = 0; vert < size; vert++) {
        for (int j = 0; j < 2; j++) {
          final int x = right - j;
          final int y = upward ? size - 1 - vert : vert;
          if (!_function[y][x]) {
            bool dark = false;
            if (i < totalBits) {
              dark = _bit(codewords[i >>> 3], 7 - (i & 7));
            }
            modules[y][x] = dark ^ _maskBit(mask, x, y);
            i++;
          }
        }
      }
      upward = !upward;
    }
  }

  static bool _maskBit(int mask, int x, int y) => switch (mask) {
    0 => (x + y) % 2 == 0,
    1 => y % 2 == 0,
    2 => x % 3 == 0,
    3 => (x + y) % 3 == 0,
    4 => (x ~/ 3 + y ~/ 2) % 2 == 0,
    5 => (x * y) % 2 + (x * y) % 3 == 0,
    6 => ((x * y) % 2 + (x * y) % 3) % 2 == 0,
    _ => ((x + y) % 2 + (x * y) % 3) % 2 == 0,
  };

  /// Standard mask penalty: runs, 2×2 blocks, finder-like
  /// patterns, dark-ratio deviation.
  int penaltyScore() {
    int result = 0;
    // Runs in rows and columns.
    for (int y = 0; y < size; y++) {
      result += _runPenalty(<bool>[
        for (int x = 0; x < size; x++) modules[y][x],
      ]);
      result += _runPenalty(<bool>[
        for (int x = 0; x < size; x++) modules[x][y],
      ]);
    }
    // 2x2 blocks.
    for (int y = 0; y < size - 1; y++) {
      for (int x = 0; x < size - 1; x++) {
        final bool c = modules[y][x];
        if (c == modules[y][x + 1] &&
            c == modules[y + 1][x] &&
            c == modules[y + 1][x + 1]) {
          result += 3;
        }
      }
    }
    // Finder-like 1011101 with four light modules on either side.
    for (int y = 0; y < size; y++) {
      result += _finderLikePenalty(<bool>[
        for (int x = 0; x < size; x++) modules[y][x],
      ]);
      result += _finderLikePenalty(<bool>[
        for (int x = 0; x < size; x++) modules[x][y],
      ]);
    }
    // Dark ratio deviation in 5% steps.
    final int dark = modules.fold(
      0,
      (sum, row) => sum + row.where((m) => m).length,
    );
    final int total = size * size;
    final int k = math.max(
      0,
      ((dark * 20 - total * 10).abs() + total - 1) ~/ total - 1,
    );
    result += k * 10;
    return result;
  }

  static int _runPenalty(List<bool> line) {
    int result = 0;
    bool runColor = line.first;
    int runLen = 1;
    for (int i = 1; i < line.length; i++) {
      if (line[i] == runColor) {
        runLen++;
      } else {
        if (runLen >= 5) result += 3 + (runLen - 5);
        runColor = line[i];
        runLen = 1;
      }
    }
    if (runLen >= 5) result += 3 + (runLen - 5);
    return result;
  }

  static int _finderLikePenalty(List<bool> line) {
    const List<bool> a = <bool>[
      true,
      false,
      true,
      true,
      true,
      false,
      true,
      false,
      false,
      false,
      false,
    ];
    const List<bool> b = <bool>[
      false,
      false,
      false,
      false,
      true,
      false,
      true,
      true,
      true,
      false,
      true,
    ];
    int result = 0;
    for (int i = 0; i + 11 <= line.length; i++) {
      bool matchA = true;
      bool matchB = true;
      for (int j = 0; j < 11; j++) {
        if (line[i + j] != a[j]) matchA = false;
        if (line[i + j] != b[j]) matchB = false;
      }
      if (matchA || matchB) result += 40;
    }
    return result;
  }
}

/// Renders a [SukoonQrCode] with its 4-module quiet zone, ink on
/// cream — calm, but contrast stays scanner-grade (never tinted
/// modules, never a logo punched through the middle).
class SukoonQrCodeView extends StatelessWidget {
  const SukoonQrCodeView({
    super.key,
    required this.qr,
    this.moduleSize = 6,
    this.darkColor = _ink,
    this.lightColor = _cream,
  });

  final SukoonQrCode qr;
  final double moduleSize;
  final Color darkColor;
  final Color lightColor;

  @override
  Widget build(BuildContext context) {
    final double side = (qr.size + 8) * moduleSize;
    return Semantics(
      label: 'رمز QR: ${qr.explanationAr}',
      child: Container(
        width: side,
        height: side,
        color: lightColor,
        child: CustomPaint(
          painter: _QrPainter(qr, moduleSize, darkColor),
          size: Size(side, side),
        ),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  const _QrPainter(this.qr, this.moduleSize, this.darkColor);
  final SukoonQrCode qr;
  final double moduleSize;
  final Color darkColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = darkColor;
    for (int y = 0; y < qr.size; y++) {
      for (int x = 0; x < qr.size; x++) {
        if (qr.isDark(x, y)) {
          canvas.drawRect(
            Rect.fromLTWH(
              (x + 4) * moduleSize,
              (y + 4) * moduleSize,
              moduleSize,
              moduleSize,
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) =>
      old.qr != qr || old.moduleSize != moduleSize;
}

/// Host configuration for verified https links. The domain must be
/// one the host actually controls: Android/iOS verify ownership by
/// fetching the generated files from `https://domain/.well-known/`.
/// The library generates file contents; hosting them is the host's
/// (and the honest limit is stated in every generated artifact).
@immutable
class SukoonAppLinkConfig {
  const SukoonAppLinkConfig({
    required this.domain,
    required this.androidPackage,
    required this.sha256CertFingerprints,
    required this.iosTeamId,
    required this.iosBundleId,
    this.pathPrefix = '/playlist',
  });

  /// Bare host, no scheme: `links.example.com`.
  final String domain;
  final String androidPackage;

  /// Signing-cert SHA-256 fingerprints, colon-separated hex
  /// (from `keytool -list -v` / Play Console). One per signing key.
  final List<String> sha256CertFingerprints;
  final String iosTeamId;
  final String iosBundleId;

  /// URL path prefix playlist links live under.
  final String pathPrefix;

  static final RegExp _fingerprintPattern = RegExp(
    r'^([0-9A-Fa-f]{2}:){31}[0-9A-Fa-f]{2}$',
  );

  /// Problems that would make verification fail, in Arabic.
  /// Empty = ready to host.
  List<String> get problemsAr {
    final List<String> out = <String>[];
    if (domain.contains('://') || domain.contains('/') || domain.isEmpty) {
      out.add('الدومين لازم يكون اسم مضيف بس من غير https:// ولا مسار');
    }
    if (!domain.contains('.')) out.add('الدومين شكله مش دومين حقيقي');
    if (androidPackage.isEmpty || !androidPackage.contains('.')) {
      out.add('اسم حزمة أندرويد ناقص أو مش بصيغة com.example.app');
    }
    if (sha256CertFingerprints.isEmpty) {
      out.add('مفيش بصمة شهادة توقيع — أندرويد مش هيتحقق من الرابط');
    }
    for (final String fp in sha256CertFingerprints) {
      if (!_fingerprintPattern.hasMatch(fp.trim())) {
        out.add('بصمة شهادة مش بصيغة ٣٢ بايت hex مفصولة بنقطتين');
      }
    }
    if (iosTeamId.length != 10) {
      out.add('معرّف فريق آبل لازم يكون ١٠ رموز');
    }
    if (iosBundleId.isEmpty || !iosBundleId.contains('.')) {
      out.add('معرّف حزمة iOS ناقص');
    }
    if (!pathPrefix.startsWith('/')) {
      out.add('مسار الرابط لازم يبدأ بـ /');
    }
    return List<String>.unmodifiable(out);
  }

  bool get isReady => problemsAr.isEmpty;
}

/// Generators turning the v27 `sukoon://playlist/…` payload into a
/// verified https App Link / Universal Link, plus the two
/// well-known files and the Android intent-filter that make phones
/// open the app instead of the browser.
class SukoonAppLinks {
  const SukoonAppLinks._();

  /// https form of a playlist link (same checksummed payload).
  static String playlistHttpsLink(
    SukoonWeeklySharePlaylist playlist,
    SukoonAppLinkConfig config, {
    DateTime? issuedAt,
  }) {
    final String sukoonLink = SukoonPlaylistDeepLink.encode(
      playlist,
      issuedAt: issuedAt,
    );
    final String tail = sukoonLink.substring('sukoon://playlist/'.length);
    return 'https://${config.domain}${config.pathPrefix}/$tail';
  }

  /// Opens an https playlist link by handing its payload to the
  /// v27 validator (checksum + expiry still enforced).
  static SukoonPlaylistOpenResult openHttpsLink(String link, {DateTime? now}) {
    final Uri? uri = Uri.tryParse(link.trim());
    if (uri == null || uri.scheme != 'https' || uri.pathSegments.isEmpty) {
      return const SukoonPlaylistOpenResult(
        ok: false,
        messageAr: 'ده مش رابط قائمة https — انسخه كامل زي ما وصلك',
      );
    }
    return SukoonPlaylistDeepLink.open(
      'sukoon://playlist/${uri.pathSegments.last}',
      now: now,
    );
  }

  /// `/.well-known/assetlinks.json` content (Android App Links).
  static String assetLinksJson(SukoonAppLinkConfig config) {
    return const JsonEncoder.withIndent('  ').convert(<Object?>[
      <String, Object?>{
        'relation': <String>['delegate_permission/common.handle_all_urls'],
        'target': <String, Object?>{
          'namespace': 'android_app',
          'package_name': config.androidPackage,
          'sha256_cert_fingerprints': config.sha256CertFingerprints
              .map((fp) => fp.trim().toUpperCase())
              .toList(),
        },
      },
    ]);
  }

  /// `/.well-known/apple-app-site-association` content (Universal
  /// Links), modern `components` form plus legacy `paths`.
  static String appleAppSiteAssociation(SukoonAppLinkConfig config) {
    final String appId = '${config.iosTeamId}.${config.iosBundleId}';
    return const JsonEncoder.withIndent('  ').convert(<String, Object?>{
      'applinks': <String, Object?>{
        'details': <Object?>[
          <String, Object?>{
            'appIDs': <String>[appId],
            'components': <Object?>[
              <String, Object?>{
                '/': '${config.pathPrefix}/*',
                'comment': 'Sukoon weekly playlist links',
              },
            ],
            'paths': <String>['${config.pathPrefix}/*'],
          },
        ],
      },
    });
  }

  /// AndroidManifest intent-filter snippet (autoVerify) to paste
  /// inside the main activity. The custom scheme filter keeps
  /// `sukoon://playlist/…` working for in-app shares.
  static String androidIntentFilterXml(SukoonAppLinkConfig config) {
    return '''
<!-- Sukoon playlist App Links: حط ده جوه الـ activity الرئيسية.
     التحقق بيحتاج assetlinks.json على https://${config.domain}/.well-known/ -->
<intent-filter android:autoVerify="true">
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data android:scheme="https"
          android:host="${config.domain}"
          android:pathPrefix="${config.pathPrefix}" />
</intent-filter>
<intent-filter>
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data android:scheme="sukoon" android:host="playlist" />
</intent-filter>''';
  }

  /// Setup checklist in Arabic, including the hosting limit.
  static String setupChecklistAr(SukoonAppLinkConfig config) {
    final List<String> problems = config.problemsAr;
    final StringBuffer b = StringBuffer()
      ..writeln(
        '١. ارفع assetlinks.json على '
        'https://${config.domain}/.well-known/assetlinks.json',
      )
      ..writeln(
        '٢. ارفع apple-app-site-association على '
        'https://${config.domain}/.well-known/apple-app-site-association '
        'من غير امتداد ومن غير تحويلات',
      )
      ..writeln(
        '٣. الصق الـ intent-filter في AndroidManifest، '
        'وضيف Associated Domains في iOS: applinks:${config.domain}',
      )
      ..writeln(
        '٤. المكتبة بتولّد الملفات بس — الاستضافة والتحقق '
        'على دومينك مسؤوليتك، ومن غيرها الرابط هيفتح في المتصفح',
      );
    if (problems.isNotEmpty) {
      b.writeln('مشاكل لازم تتصلح الأول: ${problems.join('؛ ')}');
    }
    return b.toString().trimRight();
  }
}

/// Playlist + QR + https link bundle. The QR encodes the https
/// link (camera apps open it; verified domains route to the app,
/// unverified ones land on the web fallback the host serves).
@immutable
class SukoonPlaylistQr {
  const SukoonPlaylistQr({
    required this.playlist,
    required this.httpsLink,
    required this.sukoonLink,
    required this.qr,
    required this.noteAr,
  });

  final SukoonWeeklySharePlaylist playlist;
  final String httpsLink;
  final String sukoonLink;

  /// Null when even version 20-M cannot hold the link — the note
  /// says so instead of rendering a broken code.
  final SukoonQrCode? qr;
  final String noteAr;

  static SukoonPlaylistQr build(
    SukoonWeeklySharePlaylist playlist,
    SukoonAppLinkConfig config, {
    DateTime? issuedAt,
  }) {
    final String https = SukoonAppLinks.playlistHttpsLink(
      playlist,
      config,
      issuedAt: issuedAt,
    );
    final SukoonQrCode? qr = SukoonQrCode.tryEncode(https);
    return SukoonPlaylistQr(
      playlist: playlist,
      httpsLink: https,
      sukoonLink: SukoonPlaylistDeepLink.encode(playlist, issuedAt: issuedAt),
      qr: qr,
      noteAr: qr == null
          ? 'القائمة طويلة على QR — ابعت الرابط نصًا بدل المسح'
          : 'امسح بالكاميرا: ${qr.explanationAr}. '
                'فتح التطبيق مباشرة بيحتاج ملفات التحقق على ${config.domain}',
    );
  }
}

/// Playlist QR panel: code first, then what scanning does and
/// what it honestly needs from the host's domain.
class SukoonPlaylistQrCard extends StatelessWidget {
  const SukoonPlaylistQrCard({
    super.key,
    required this.bundle,
    this.onShareLink,
  });
  final SukoonPlaylistQr bundle;
  final VoidCallback? onShareLink;

  @override
  Widget build(BuildContext context) {
    final SukoonQrCode? qr = bundle.qr;
    final String shown = bundle.httpsLink.length > 54
        ? '${bundle.httpsLink.substring(0, 54)}…'
        : bundle.httpsLink;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const _Seed(),
              const SizedBox(width: 8),
              Text(
                bundle.playlist.weekLabelAr,
                style: _body(12.5, FontWeight.w700, _sage),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(bundle.playlist.titleAr, style: _title(22, _ink)),
          Text(
            '${bundle.playlist.tracks.length} أغنية · '
            '${bundle.playlist.durationLabelAr}',
            style: _body(14, FontWeight.w500, _muted),
          ),
          const SizedBox(height: 12),
          if (qr != null)
            Center(
              child: SukoonQrCodeView(
                qr: qr,
                moduleSize: qr.size > 60 ? 3.4 : 5,
              ),
            )
          else
            Text(bundle.noteAr, style: _body(14, FontWeight.w700, _sage)),
          const SizedBox(height: 12),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              shown,
              style: const TextStyle(
                fontFamilyFallback: _fontFallback,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _sage,
                height: 1.8,
              ),
            ),
          ),
          Text(bundle.noteAr, style: _body(13, FontWeight.w500, _muted)),
          if (onShareLink != null)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onShareLink,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'شارك الرابط',
                  style: _body(14, FontWeight.w800, _sage),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
