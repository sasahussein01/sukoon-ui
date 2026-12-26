// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v32 (smart) — the morning summary moves with sleep
/// debt and can be read aloud, a proposed rule is rehearsed for a
/// month, a duet aligns itself from its lyrics, and a silent
/// audience gets real seats with an offline door ledger.
///
/// Three linked pieces, all pure local logic on data the host app
/// feeds in (no microphone, no recording, no socket, no network,
/// no timers — every clock is injected or passed in, so results
/// are deterministic and testable):
///
///  * [SukoonSleepLinkedSummaryTimeV32] — v31 learned *when* a
///    channel's summary should land; v26 measured sleep debt.
///    This links them: the personal summary time is delayed by a
///    stated, capped amount that grows with the debt, never
///    advanced, never pushed past a stated latest time, and never
///    invented when either input is missing. Beside it,
///    [SukoonMorningVoiceSummaryBuilderV32] turns the plan plus
///    the host's real summary items into a spoken script, and
///    [SukoonVoiceSummaryAdapterV32] is the seam a host TTS engine
///    plugs into (the bundled mock speaks nothing and says so).
///    [SukoonChannelRuleMonthSimulatorV32] extends v31's week
///    rehearsal to thirty days, proposed rule against the rule in
///    force, with a per-week breakdown. Urgent notifications
///    deliver immediately under every rule. Simulating applies
///    nothing, and forecast counts are labelled a forecast.
///  * [SukoonLyricsParserV32] + [SukoonLyricsSectionAlignerV32] —
///    v31 aligned host-named duet segments. This reads the song
///    itself: LRC timestamps and verse/chorus section markers
///    (English or Arabic) become sections, reference/guest onset
///    taps are auto-assigned to the section they fall in, and
///    each section gets its own offset/drift/score with an Arabic
///    verdict. [SukoonMultitrackManifestBuilderV32] then exports
///    a multitrack manifest — tracks with offsets, drift and
///    gains — and PCM16 WAV bytes per track from samples the
///    host supplies. Nothing here records audio; a track with no
///    host samples exports nothing and says why.
///  * [SukoonSeatTicketV32] + [SukoonCheckInLedgerV32] — v31's
///    silent-audience ticket gains a real seat (row and seat,
///    allocated by [SukoonSeatAllocatorV32]), still rendered with
///    v29's QR-H encoder ([SukoonQrCodeH]). The door side is an
///    offline check-in ledger: it verifies expiry/tamper/room/
///    seat with Arabic reasons, refuses duplicates, and merges
///    with another door's ledger later under stated conflict
///    rules — the first check-in wins, later duplicates are
///    reported, never silently dropped.
///
/// Honest limits, stated where they bite: a ticket checksum
/// detects corruption and casual edits, it is not a signature —
/// anyone who can read the format can forge one, so a host that
/// needs anti-forgery must sign server-side. WAV bytes are only
/// as real as the samples the host hands in. A voice summary is
/// only as real as the items the host lists; an empty morning
/// reads as an empty morning, not invented news.
///
/// Design: calm identity (docs/ANTI_SLOP.md). Solid surfaces, one
/// sage accent, gold only as the seed micro-mark, ledger rows,
/// Arabic body line-height 1.8, never letter-spaced Arabic.
/// Glass appears only where it is functional. No glow, no blobs,
/// no gradient text, no emoji icons, no hype copy, no fake
/// metrics — every number below is computed from its inputs.
library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v26/sukoon_smart_v26.dart';
import '../v27/sukoon_smart_v27.dart';
import '../v29/sukoon_smart_v29.dart';
import '../v30/sukoon_smart_v30.dart';
import '../v31/sukoon_smart_v31.dart';

/// Version stamp for v32 smart artifacts.
const String sukoonSmartV32Version = '32.0.0';

// Palette (file-local, mirrors v27–v31 anti-slop tokens) ---------------------

const Color _ink = Color(0xFF15231A);
const Color _sage = Color(0xFF3E5C48);
const Color _muted = Color(0xFF5A6A5C);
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

String _arabicDigits(int v) {
  final String sign = v < 0 ? '−' : '';
  return '$sign${v.abs().toString().split('').map((String d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d)]).join()}';
}

/// One-decimal Arabic number: 2.5 → «٢٫٥», 3.0 → «٣».
String _arabicDecimal(double v) {
  final String fixed = v.toStringAsFixed(1);
  final List<String> parts = fixed.split('.');
  final int whole = int.parse(parts[0]);
  if (parts[1] == '0') return _arabicDigits(whole);
  return '${_arabicDigits(whole)}٫${_arabicDigits(int.parse(parts[1]))}';
}

double _round3(double v) => (v * 1000).round() / 1000;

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

class _CardHead extends StatelessWidget {
  const _CardHead({required this.kickerAr, required this.titleAr, this.noteAr});
  final String kickerAr;
  final String titleAr;
  final String? noteAr;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Row(
        children: <Widget>[
          const _Seed(),
          const SizedBox(width: 8),
          Text(kickerAr, style: _body(12.5, FontWeight.w700, _sage)),
        ],
      ),
      const SizedBox(height: 4),
      Text(titleAr, style: _title(22, _ink)),
      if (noteAr != null)
        Text(noteAr!, style: _body(14, FontWeight.w500, _muted)),
      const SizedBox(height: 8),
    ],
  );
}

/// A solid sage text action. No pill chrome, no glow: a word the
/// host wires up, in the ledger voice.
class _TextAction extends StatelessWidget {
  const _TextAction({required this.labelAr, required this.onTap});
  final String labelAr;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(labelAr, style: _body(14, FontWeight.w800, _sage)),
    ),
  );
}

/// A calm solid meter: hairline track, sage fill, gold seed at the
/// end of the fill. [fraction] is clamped 0..1.
class _Meter extends StatelessWidget {
  const _Meter({required this.fraction});
  final double fraction;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final double w = constraints.maxWidth;
      final double fill = w * fraction.clamp(0.0, 1.0);
      return SizedBox(
        height: 10,
        child: Stack(
          children: <Widget>[
            PositionedDirectional(
              start: 0,
              top: 4,
              child: Container(width: w, height: 2, color: _hairline),
            ),
            PositionedDirectional(
              start: 0,
              top: 3,
              child: Container(
                width: fill,
                height: 4,
                decoration: BoxDecoration(
                  color: _sage,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            if (fill > 0)
              PositionedDirectional(
                start: math.max(0, fill - 7),
                top: 1.5,
                child: const _Seed(),
              ),
          ],
        ),
      );
    },
  );
}

/// Shared audit description for the v32 smart ledgers, same
/// geometry as v28–v31: varied 4px-grid spacing, one hero tile
/// (no equal siblings), two radii, the full type scale, nothing
/// centred, zero decorative glass — functional glass only where
/// a surface floats over host content — one sage accent (gold
/// seed is a micro-mark), flat nesting, body line-height 1.8,
/// tap targets ≥ 48. Feed it to `SukoonSlopAudit.check`.
SukoonSlopAuditInput sukoonSmartAuditInputV32(List<String> copyLines) =>
    SukoonSlopAuditInput(
      copyLines: copyLines,
      spacings: const <double>[20, 24, 12, 28, 8, 20],
      cardHeights: const <double>[152],
      radii: const <double>[30, 20],
      typeSizes: SukoonTypeScaleV26.sizes,
      centeredBlocks: 0,
      totalBlocks: 6,
      functionalGlassCount: 1,
      minTapTarget: 48,
    );

// ===========================================================================
// 1. Morning summary linked to sleep debt (+ voice script)
// ===========================================================================

/// How much sleep debt is bending today's summary time. Bands
/// mirror v26's severity wording so the two screens agree.
enum SukoonSleepDebtBandV32 { rested, light, moderate, high, unknown }

extension SukoonSleepDebtBandV32X on SukoonSleepDebtBandV32 {
  String get labelAr => switch (this) {
    SukoonSleepDebtBandV32.rested => 'مفيش دين نوم',
    SukoonSleepDebtBandV32.light => 'دين نوم خفيف',
    SukoonSleepDebtBandV32.moderate => 'دين نوم متوسط',
    SukoonSleepDebtBandV32.high => 'دين نوم عالي',
    SukoonSleepDebtBandV32.unknown => 'دين النوم مش معروف',
  };
}

/// Whether a sleep-linked adjustment could honestly be made.
enum SukoonSleepLinkStatusV32 {
  /// Debt measured; the summary time moved (or honestly did not
  /// need to) by the stated rule.
  adjusted,

  /// No sleep nights recorded: the personal time stands as-is.
  noSleepData,

  /// The personal time itself is not known yet (v31 had too
  /// little evidence): nothing is invented to adjust.
  noPersonalTime,
}

extension SukoonSleepLinkStatusV32X on SukoonSleepLinkStatusV32 {
  String get labelAr => switch (this) {
    SukoonSleepLinkStatusV32.adjusted => 'الوقت اتظبط على نومك',
    SukoonSleepLinkStatusV32.noSleepData => 'مفيش ليالي نوم مسجلة',
    SukoonSleepLinkStatusV32.noPersonalTime => 'لسه مفيش وقت شخصي',
  };
}

/// One morning's summary-time plan: the personal time v31 learned
/// (or the host's current time), the sleep debt measured by v26,
/// and the adjusted time the summary should actually land.
///
/// The adjustment rule is stated and capped (see
/// [SukoonSleepLinkedSummaryTimeV32]): debt delays the summary in
/// quarter-hour steps, never advances it, and never pushes it
/// past the latest allowed time. Urgent items are not part of
/// this plan at all — they deliver immediately whatever it says.
@immutable
class SukoonSleepLinkedSummaryPlanV32 {
  const SukoonSleepLinkedSummaryPlanV32({
    required this.status,
    required this.channelLabelAr,
    required this.baseHour,
    required this.baseMinute,
    required this.adjustedHour,
    required this.adjustedMinute,
    required this.shiftMinutes,
    required this.debtHours,
    required this.band,
    required this.nightsCounted,
    required this.latestMinuteOfDay,
    required this.cappedByLatest,
    required this.explanationAr,
  });

  final SukoonSleepLinkStatusV32 status;

  /// Which channel's summary this plan times (display only).
  final String channelLabelAr;

  /// Personal summary time before the sleep adjustment; null
  /// when [status] is [SukoonSleepLinkStatusV32.noPersonalTime]
  /// and the host gave no current time either.
  final int? baseHour;
  final int? baseMinute;

  /// When the summary should land today; null exactly when
  /// [baseHour] is null — a time is never invented.
  final int? adjustedHour;
  final int? adjustedMinute;

  /// Minutes the debt delayed the summary (≥ 0; 0 = no move).
  final int shiftMinutes;

  /// Recency-weighted sleep debt in hours (v26's number); 0 when
  /// no nights are recorded, with [band] saying unknown.
  final double debtHours;
  final SukoonSleepDebtBandV32 band;

  /// Nights behind [debtHours].
  final int nightsCounted;

  /// The summary never lands after this minute of day.
  final int latestMinuteOfDay;

  /// True when the debt wanted a later time than
  /// [latestMinuteOfDay] allows and the cap held it back.
  final bool cappedByLatest;
  final String explanationAr;

  bool get hasTime => adjustedHour != null;
  bool get moved => shiftMinutes > 0;

  String get baseLabelAr => baseHour == null
      ? 'لسه مش معروف'
      : sukoonArabicClockLabel(baseHour!, baseMinute ?? 0);

  String get adjustedLabelAr => adjustedHour == null
      ? 'خليك على وقتك الحالي'
      : sukoonArabicClockLabel(adjustedHour!, adjustedMinute ?? 0);

  String get debtLabelAr => band == SukoonSleepDebtBandV32.unknown
      ? 'مش معروف — مفيش ليالي مسجلة'
      : '${_arabicDecimal(debtHours)} ساعة (${band.labelAr})';

  /// Every visible line, for `SukoonSlopAudit.check`.
  List<String> get copyLines => <String>[
    'ملخص الصبح ونومك — $channelLabelAr',
    'الملخص النهاردة: $adjustedLabelAr',
    explanationAr,
    'الوقت الشخصي: $baseLabelAr',
    'دين النوم: $debtLabelAr',
    'التأخير: ${_arabicDigits(shiftMinutes)} دقيقة',
    'العاجل بيوصلك فورًا مهما كان وقت الملخص',
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV32(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV32Version,
    'status': status.name,
    'channelLabelAr': channelLabelAr,
    'baseHour': baseHour,
    'baseMinute': baseMinute,
    'adjustedHour': adjustedHour,
    'adjustedMinute': adjustedMinute,
    'shiftMinutes': shiftMinutes,
    'debtHours': _round3(debtHours),
    'band': band.name,
    'nightsCounted': nightsCounted,
    'latestMinuteOfDay': latestMinuteOfDay,
    'cappedByLatest': cappedByLatest,
    'explanationAr': explanationAr,
  };

  factory SukoonSleepLinkedSummaryPlanV32.fromJson(Map<String, Object?> json) =>
      SukoonSleepLinkedSummaryPlanV32(
        status: SukoonSleepLinkStatusV32.values.byName(
          json['status']! as String,
        ),
        channelLabelAr: json['channelLabelAr']! as String,
        baseHour: (json['baseHour'] as num?)?.toInt(),
        baseMinute: (json['baseMinute'] as num?)?.toInt(),
        adjustedHour: (json['adjustedHour'] as num?)?.toInt(),
        adjustedMinute: (json['adjustedMinute'] as num?)?.toInt(),
        shiftMinutes: (json['shiftMinutes']! as num).toInt(),
        debtHours: (json['debtHours']! as num).toDouble(),
        band: SukoonSleepDebtBandV32.values.byName(json['band']! as String),
        nightsCounted: (json['nightsCounted']! as num).toInt(),
        latestMinuteOfDay: (json['latestMinuteOfDay']! as num).toInt(),
        cappedByLatest: json['cappedByLatest']! as bool,
        explanationAr: json['explanationAr']! as String,
      );

  String exportJson() => jsonEncode(toJson());

  /// Sample plan, labelled as such wherever the demo shows it:
  /// a ٧:٣٠ personal time delayed ٣٠ دقيقة by a moderate debt.
  /// Computed through the real rule, not hand-typed numbers.
  factory SukoonSleepLinkedSummaryPlanV32.demo() =>
      const SukoonSleepLinkedSummaryTimeV32().adjust(
        channelLabelAr: 'عروض المتجر',
        baseHour: 7,
        baseMinute: 30,
        sleepDebt: SukoonSleepDebt(
          nights: <SukoonSleepNight>[
            SukoonSleepNight(date: DateTime(2026, 12, 24), actualHours: 6.5),
            SukoonSleepNight(date: DateTime(2026, 12, 25), actualHours: 7),
            SukoonSleepNight(date: DateTime(2026, 12, 26), actualHours: 6),
          ],
        ),
      );
}

/// Links the personal summary time to sleep debt.
///
/// Rule (stated, inspectable): the debt band sets a delay —
/// rested (< ٠٫٢٥ ساعة) no delay, light (< ٢) a quarter hour,
/// moderate (< ٥) half an hour, high (≥ ٥) three quarters —
/// capped at [maxShiftMinutes]. The summary is only ever delayed,
/// never advanced: a rested night does not pull it earlier than
/// the time the user actually opens it. It also never lands
/// before [wakeBufferMinutes] after the habitual wake time in
/// the sleep record, and never after [latestMinuteOfDay]
/// (default ١١:٠٠ صباحًا — a morning summary that lands at noon
/// is not a morning summary). When the cap holds the delay back,
/// the plan says so instead of quietly landing late.
///
/// Missing inputs stay missing: no recorded nights means the
/// personal time stands; no personal time means no time is
/// invented to adjust. This suggests a landing time; the host
/// schedules (or not), exactly as with v31's suggestion.
class SukoonSleepLinkedSummaryTimeV32 {
  const SukoonSleepLinkedSummaryTimeV32({
    this.maxShiftMinutes = 45,
    this.latestMinuteOfDay = 11 * 60,
    this.wakeBufferMinutes = 15,
  });

  /// Hard cap on the debt delay, minutes.
  final int maxShiftMinutes;

  /// Latest minute of day the summary may land (660 = 11:00).
  final int latestMinuteOfDay;

  /// The summary lands at least this long after habitual wake.
  final int wakeBufferMinutes;

  /// Band for a debt figure; [nightsCounted] 0 means unknown,
  /// however the number looks.
  static SukoonSleepDebtBandV32 bandFor({
    required double debtHours,
    required int nightsCounted,
  }) {
    if (nightsCounted <= 0) return SukoonSleepDebtBandV32.unknown;
    if (debtHours < 0.25) return SukoonSleepDebtBandV32.rested;
    if (debtHours < 2) return SukoonSleepDebtBandV32.light;
    if (debtHours < 5) return SukoonSleepDebtBandV32.moderate;
    return SukoonSleepDebtBandV32.high;
  }

  /// The uncapped delay a band asks for, minutes.
  static int delayForBand(SukoonSleepDebtBandV32 band) => switch (band) {
    SukoonSleepDebtBandV32.rested || SukoonSleepDebtBandV32.unknown => 0,
    SukoonSleepDebtBandV32.light => 15,
    SukoonSleepDebtBandV32.moderate => 30,
    SukoonSleepDebtBandV32.high => 45,
  };

  /// Adjusts a known base time by the debt in [sleepDebt]
  /// (null or night-less = no sleep data; the base stands).
  SukoonSleepLinkedSummaryPlanV32 adjust({
    required String channelLabelAr,
    required int baseHour,
    int baseMinute = 0,
    SukoonSleepDebt? sleepDebt,
  }) {
    final int base = (baseHour % 24) * 60 + baseMinute.clamp(0, 59);
    final int nights = sleepDebt?.nights.length ?? 0;
    final double debt = nights == 0 ? 0 : sleepDebt!.debtHours;
    final SukoonSleepDebtBandV32 band = bandFor(
      debtHours: debt,
      nightsCounted: nights,
    );
    if (band == SukoonSleepDebtBandV32.unknown) {
      return SukoonSleepLinkedSummaryPlanV32(
        status: SukoonSleepLinkStatusV32.noSleepData,
        channelLabelAr: channelLabelAr,
        baseHour: base ~/ 60,
        baseMinute: base % 60,
        adjustedHour: base ~/ 60,
        adjustedMinute: base % 60,
        shiftMinutes: 0,
        debtHours: 0,
        band: band,
        nightsCounted: 0,
        latestMinuteOfDay: latestMinuteOfDay,
        cappedByLatest: false,
        explanationAr:
            'مفيش ليالي نوم مسجلة، فمش عارفين دين نومك ومش هنخمّنه — '
            'ملخص «$channelLabelAr» هيفضل في وقتك الشخصي '
            '${sukoonArabicClockLabel(base ~/ 60, base % 60)}. سجّل كام '
            'ليلة وهنظبط الوقت على نومك. والعاجل بيوصلك فورًا كده كده.',
      );
    }
    final int wanted = math.min(delayForBand(band), maxShiftMinutes);
    // Never before wake + buffer, never after the latest time,
    // and the cap may not pull it earlier than the base either.
    final int wakeFloor =
        ((sleepDebt!.wakeMinutes % 1440) + 1440) % 1440 + wakeBufferMinutes;
    int target = math.max(base + wanted, wakeFloor);
    final bool capped = target > latestMinuteOfDay && base < latestMinuteOfDay;
    if (target > latestMinuteOfDay) {
      target = math.max(base, latestMinuteOfDay);
    }
    final int shift = target - base;
    final String debtText =
        '${_arabicDecimal(debt)} ساعة (${band.labelAr}) من '
        '${_arabicDigits(nights)} ليلة مسجلة';
    final String explanation;
    if (shift == 0 && wanted == 0) {
      explanation =
          'نومك متوازن — دين النوم $debtText — فملخص «$channelLabelAr» '
          'هيفضل في وقتك الشخصي '
          '${sukoonArabicClockLabel(base ~/ 60, base % 60)} من غير تأخير. '
          'والعاجل بيوصلك فورًا مهما كان الوقت.';
    } else if (shift == 0) {
      explanation =
          'دين نومك $debtText وكان هيأخر ملخص «$channelLabelAr» '
          '${_arabicDigits(wanted)} دقيقة، بس وقتك الشخصي أصلًا عند '
          'آخر حد مسموح للملخص '
          '(${sukoonArabicClockLabel(latestMinuteOfDay ~/ 60, latestMinuteOfDay % 60)}) '
          'فمش هنأخره أكتر من كده. والعاجل بيوصلك فورًا كده كده.';
    } else {
      explanation =
          'دين نومك $debtText، فملخص «$channelLabelAr» هيتأخر '
          '${_arabicDigits(shift)} دقيقة عن وقتك الشخصي: '
          '${sukoonArabicClockLabel(target ~/ 60, target % 60)} بدل '
          '${sukoonArabicClockLabel(base ~/ 60, base % 60)}، عشان ما '
          'يصحّيكش على إشعارات وانت ناقص نوم.'
          '${capped ? ' وكان هيتأخر أكتر، بس وقفناه عند آخر حد للملخص (${sukoonArabicClockLabel(latestMinuteOfDay ~/ 60, latestMinuteOfDay % 60)}).' : ''} '
          'والعاجل بيوصلك فورًا مهما كان الوقت — التأخير على الملخص بس.';
    }
    return SukoonSleepLinkedSummaryPlanV32(
      status: SukoonSleepLinkStatusV32.adjusted,
      channelLabelAr: channelLabelAr,
      baseHour: base ~/ 60,
      baseMinute: base % 60,
      adjustedHour: target ~/ 60,
      adjustedMinute: target % 60,
      shiftMinutes: shift,
      debtHours: debt,
      band: band,
      nightsCounted: nights,
      latestMinuteOfDay: latestMinuteOfDay,
      cappedByLatest: capped,
      explanationAr: explanation,
    );
  }

  /// Adjusts a v31 [suggestion]: its suggested time when ready,
  /// else the host's current time when known, else an honest
  /// no-personal-time plan with no invented clock.
  SukoonSleepLinkedSummaryPlanV32 adjustSuggestion(
    SukoonSummaryTimeSuggestion suggestion, {
    SukoonSleepDebt? sleepDebt,
  }) {
    final int? hour = suggestion.suggestedHour ?? suggestion.currentHour;
    if (hour == null) {
      final int nights = sleepDebt?.nights.length ?? 0;
      final double debt = nights == 0 ? 0 : sleepDebt!.debtHours;
      return SukoonSleepLinkedSummaryPlanV32(
        status: SukoonSleepLinkStatusV32.noPersonalTime,
        channelLabelAr: suggestion.channelLabelAr,
        baseHour: null,
        baseMinute: null,
        adjustedHour: null,
        adjustedMinute: null,
        shiftMinutes: 0,
        debtHours: debt,
        band: bandFor(debtHours: debt, nightsCounted: nights),
        nightsCounted: nights,
        latestMinuteOfDay: latestMinuteOfDay,
        cappedByLatest: false,
        explanationAr:
            'لسه ما عندناش وقت شخصي لملخص «${suggestion.channelLabelAr}» '
            'عشان نظبطه على نومك — ${suggestion.explanationAr} '
            'لما الوقت يبان، دين النوم هيحرّكه بعد كده.',
      );
    }
    return adjust(
      channelLabelAr: suggestion.channelLabelAr,
      baseHour: hour,
      baseMinute: suggestion.suggestedHour == null
          ? 0
          : (suggestion.suggestedMinute ?? 0),
      sleepDebt: sleepDebt,
    );
  }
}

/// One channel's contribution to this morning's summary, as the
/// host counted it. Counts are the host's real numbers; the
/// voice script invents none of them.
@immutable
class SukoonMorningSummaryItemV32 {
  const SukoonMorningSummaryItemV32({
    required this.channelLabelAr,
    required this.count,
    this.urgentCount = 0,
    this.headlineAr,
  });

  final String channelLabelAr;

  /// Items waiting in the summary for this channel.
  final int count;

  /// Urgent items from this channel. These already delivered
  /// immediately; the script says so, it never holds them back
  /// to be read out with the summary.
  final int urgentCount;

  /// Optional host headline, read as given.
  final String? headlineAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'channelLabelAr': channelLabelAr,
    'count': count,
    'urgentCount': urgentCount,
    'headlineAr': headlineAr,
  };

  factory SukoonMorningSummaryItemV32.fromJson(Map<String, Object?> json) =>
      SukoonMorningSummaryItemV32(
        channelLabelAr: json['channelLabelAr']! as String,
        count: (json['count']! as num).toInt(),
        urgentCount: (json['urgentCount'] as num?)?.toInt() ?? 0,
        headlineAr: json['headlineAr'] as String?,
      );
}

/// A morning summary as a spoken script: ordered lines, the full
/// text, and an estimated reading time from the actual word
/// count at a stated Arabic speaking rate. The script is text —
/// speaking it is the host adapter's job.
@immutable
class SukoonMorningVoiceSummaryV32 {
  const SukoonMorningVoiceSummaryV32({
    required this.titleAr,
    required this.linesAr,
    required this.localeTag,
    required this.totalItems,
    required this.urgentItems,
    required this.estimatedSeconds,
    required this.isEmptyMorning,
  });

  final String titleAr;

  /// Lines in speaking order: sleep/time first, urgent stated,
  /// then one line per channel with items waiting.
  final List<String> linesAr;

  /// BCP-47 tag for the host TTS engine, e.g. `ar-EG`.
  final String localeTag;
  final int totalItems;
  final int urgentItems;

  /// Word count at [SukoonMorningVoiceSummaryBuilderV32.wordsPerMinute].
  final int estimatedSeconds;

  /// True when no channel had anything waiting — the script
  /// says the morning is empty instead of inventing news.
  final bool isEmptyMorning;

  String get scriptAr => linesAr.join(' ');

  int get wordCount =>
      linesAr.fold(0, (int s, String l) => s + l.split(RegExp(r'\s+')).length);

  List<String> get copyLines => <String>[
    titleAr,
    ...linesAr,
    'مدة القراءة التقريبية: ${_arabicDigits(estimatedSeconds)} ثانية',
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV32(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV32Version,
    'titleAr': titleAr,
    'linesAr': linesAr,
    'localeTag': localeTag,
    'totalItems': totalItems,
    'urgentItems': urgentItems,
    'estimatedSeconds': estimatedSeconds,
    'isEmptyMorning': isEmptyMorning,
  };

  factory SukoonMorningVoiceSummaryV32.fromJson(Map<String, Object?> json) =>
      SukoonMorningVoiceSummaryV32(
        titleAr: json['titleAr']! as String,
        linesAr: <String>[
          for (final Object? l in json['linesAr']! as List<Object?>)
            l! as String,
        ],
        localeTag: json['localeTag']! as String,
        totalItems: (json['totalItems']! as num).toInt(),
        urgentItems: (json['urgentItems']! as num).toInt(),
        estimatedSeconds: (json['estimatedSeconds']! as num).toInt(),
        isEmptyMorning: json['isEmptyMorning']! as bool,
      );

  String exportJson() => jsonEncode(toJson());

  /// Sample script through the real builder (labelled sample
  /// data in the demo): the demo plan plus two channels.
  factory SukoonMorningVoiceSummaryV32.demo() =>
      const SukoonMorningVoiceSummaryBuilderV32().build(
        plan: SukoonSleepLinkedSummaryPlanV32.demo(),
        items: const <SukoonMorningSummaryItemV32>[
          SukoonMorningSummaryItemV32(channelLabelAr: 'عروض المتجر', count: 4),
          SukoonMorningSummaryItemV32(
            channelLabelAr: 'رسايل الشغل',
            count: 2,
            urgentCount: 1,
            headlineAr: 'اجتماع الساعة ١١ اتأكد',
          ),
        ],
      );
}

/// Builds the spoken morning script from a sleep-linked [plan]
/// and the host's real summary [items]. Nothing is padded: a
/// channel with zero waiting items gets no line, and an empty
/// morning reads as empty.
class SukoonMorningVoiceSummaryBuilderV32 {
  const SukoonMorningVoiceSummaryBuilderV32({
    this.localeTag = 'ar-EG',
    this.wordsPerMinute = 130,
  });

  final String localeTag;

  /// Stated Arabic speaking rate behind the duration estimate.
  final int wordsPerMinute;

  SukoonMorningVoiceSummaryV32 build({
    required SukoonSleepLinkedSummaryPlanV32 plan,
    required List<SukoonMorningSummaryItemV32> items,
  }) {
    final List<String> lines = <String>[];
    // Sleep + landing time first: why the summary is now.
    if (plan.band == SukoonSleepDebtBandV32.unknown) {
      lines.add(
        'ملخص الصبح وصل في وقتك الشخصي ${plan.adjustedLabelAr}، '
        'ومفيش ليالي نوم مسجلة عشان نظبطه على نومك.',
      );
    } else if (plan.moved) {
      lines.add(
        'ملخص الصبح اتأخر ${_arabicDigits(plan.shiftMinutes)} دقيقة '
        'لحد ${plan.adjustedLabelAr}، لأن دين نومك '
        '${_arabicDecimal(plan.debtHours)} ساعة.',
      );
    } else {
      lines.add(
        'ملخص الصبح وصل في وقتك الشخصي ${plan.adjustedLabelAr}، '
        'ودين نومك ${_arabicDecimal(plan.debtHours)} ساعة.',
      );
    }
    final int urgent = items.fold(
      0,
      (int s, SukoonMorningSummaryItemV32 i) => s + math.max(0, i.urgentCount),
    );
    if (urgent > 0) {
      lines.add(
        'وصلّك ${_arabicDigits(urgent)} عاجل فورًا من قبل الملخص، '
        'العاجل ما بيستناش الملخص أبدًا.',
      );
    }
    final List<SukoonMorningSummaryItemV32> waiting = items
        .where((SukoonMorningSummaryItemV32 i) => i.count > 0)
        .toList();
    final int total = waiting.fold(
      0,
      (int s, SukoonMorningSummaryItemV32 i) => s + i.count,
    );
    if (waiting.isEmpty) {
      lines.add(
        'مفيش حاجة مستنية في الملخص النهاردة — '
        '${_arabicDigits(0)} عنصر من ${_arabicDigits(items.length)} قناة.',
      );
    } else {
      lines.add(
        'عندك ${_arabicDigits(total)} عنصر مستني من '
        '${_arabicDigits(waiting.length)} قناة.',
      );
      for (final SukoonMorningSummaryItemV32 item in waiting) {
        lines.add(
          '«${item.channelLabelAr}»: ${_arabicDigits(item.count)} عنصر'
          '${item.headlineAr == null ? '.' : '، وأهمها: ${item.headlineAr}.'}',
        );
      }
    }
    final int words = lines.fold(
      0,
      (int s, String l) =>
          s + l.split(RegExp(r'\s+')).where((String w) => w.isNotEmpty).length,
    );
    return SukoonMorningVoiceSummaryV32(
      titleAr: 'ملخص الصبح — ${plan.adjustedLabelAr}',
      linesAr: List<String>.unmodifiable(lines),
      localeTag: localeTag,
      totalItems: total,
      urgentItems: urgent,
      estimatedSeconds: wordsPerMinute <= 0
          ? 0
          : (words * 60 / wordsPerMinute).ceil(),
      isEmptyMorning: waiting.isEmpty,
    );
  }
}

/// What the host asks a voice adapter to speak.
@immutable
class SukoonVoiceSummaryRequestV32 {
  const SukoonVoiceSummaryRequestV32({
    required this.summary,
    this.voiceId,
    this.rate = 1,
  });

  final SukoonMorningVoiceSummaryV32 summary;

  /// Host TTS voice id, when the host has one to ask for.
  final String? voiceId;

  /// Speaking-rate multiplier, 1 = the engine's normal pace.
  final double rate;

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV32Version,
    'summary': summary.toJson(),
    'voiceId': voiceId,
    'rate': rate,
  };
}

/// The outcome of a voice-summary attempt.
@immutable
class SukoonVoiceSummaryResultV32 {
  const SukoonVoiceSummaryResultV32({
    required this.spoken,
    required this.simulated,
    required this.adapterId,
    required this.explanationAr,
    required this.estimatedSeconds,
  });

  /// True only when real audio was actually spoken by a host
  /// engine. The bundled mock never claims this.
  final bool spoken;

  /// True when nothing was spoken and this is a rehearsal/mock.
  final bool simulated;
  final String adapterId;
  final String explanationAr;
  final int estimatedSeconds;

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV32Version,
    'spoken': spoken,
    'simulated': simulated,
    'adapterId': adapterId,
    'explanationAr': explanationAr,
    'estimatedSeconds': estimatedSeconds,
  };
}

/// The seam between this library and the host's TTS engine: the
/// host implements speaking (platform TTS, a cloud voice, its
/// own player). This library writes the script; it synthesises
/// no audio itself.
abstract interface class SukoonVoiceSummaryAdapterV32 {
  Future<SukoonVoiceSummaryResultV32> speak(
    SukoonVoiceSummaryRequestV32 request,
  );
}

/// Reference adapter for tests and demos: records every request
/// and reports, honestly, that it spoke nothing.
class SukoonMockVoiceSummaryAdapterV32 implements SukoonVoiceSummaryAdapterV32 {
  SukoonMockVoiceSummaryAdapterV32();

  final List<SukoonVoiceSummaryRequestV32> requests =
      <SukoonVoiceSummaryRequestV32>[];

  @override
  Future<SukoonVoiceSummaryResultV32> speak(
    SukoonVoiceSummaryRequestV32 request,
  ) async {
    requests.add(request);
    return SukoonVoiceSummaryResultV32(
      spoken: false,
      simulated: true,
      adapterId: 'mock',
      explanationAr:
          'ده محوّل تجريبي: سجّل طلب القراءة '
          '(${_arabicDigits(request.summary.linesAr.length)} سطر، '
          'حوالي ${_arabicDigits(request.summary.estimatedSeconds)} '
          'ثانية) وما نطقش صوت حقيقي. النطق الفعلي على محرك الصوت '
          'بتاع التطبيق المضيف.',
      estimatedSeconds: request.summary.estimatedSeconds,
    );
  }
}

/// The sleep-linked plan as a ledger panel: adjusted time first,
/// then personal time, debt and delay with their numbers.
class SukoonSleepLinkedSummaryCardV32 extends StatelessWidget {
  const SukoonSleepLinkedSummaryCardV32({
    super.key,
    required this.plan,
    this.onApply,
    this.onKeepBase,
  });
  final SukoonSleepLinkedSummaryPlanV32 plan;
  final VoidCallback? onApply;
  final VoidCallback? onKeepBase;

  @override
  Widget build(BuildContext context) {
    final SukoonSleepLinkedSummaryPlanV32 p = plan;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'ملخص الصبح ونومك — ${p.channelLabelAr}',
            titleAr: p.hasTime
                ? 'الملخص النهاردة: ${p.adjustedLabelAr}'
                : p.status.labelAr,
            noteAr: p.explanationAr,
          ),
          if (p.band != SukoonSleepDebtBandV32.unknown) ...<Widget>[
            _Meter(fraction: (p.debtHours / 8).clamp(0.0, 1.0)),
            const SizedBox(height: 4),
          ],
          _LedgerRow(
            index: '01',
            label: 'الوقت الشخصي',
            value: p.baseLabelAr,
            note: 'الوقت اللي بتفتح فيه الملخص فعلًا',
          ),
          _LedgerRow(
            index: '02',
            label: 'دين النوم',
            value: p.debtLabelAr,
            note: p.nightsCounted == 0
                ? 'سجّل ليالي نوم وهنحسبه'
                : 'من ${_arabicDigits(p.nightsCounted)} ليلة مسجلة',
          ),
          _LedgerRow(
            index: '03',
            label: 'التأخير',
            value: '${_arabicDigits(p.shiftMinutes)} دقيقة',
            note: p.cappedByLatest
                ? 'وقفناه عند آخر حد للملخص عشان ما يوصلش الضهر'
                : 'العاجل بيوصلك فورًا مهما كان وقت الملخص',
            last: onApply == null && onKeepBase == null,
          ),
          if (onApply != null || onKeepBase != null)
            Wrap(
              spacing: 20,
              children: <Widget>[
                if (onApply != null)
                  _TextAction(labelAr: 'خليه في الوقت ده', onTap: onApply!),
                if (onKeepBase != null)
                  _TextAction(labelAr: 'خليك على وقتك', onTap: onKeepBase!),
              ],
            ),
        ],
      ),
    );
  }
}

/// The voice script as a ledger panel: title, each spoken line
/// numbered, the estimated duration, and a speak action the host
/// wires to its adapter.
class SukoonMorningVoiceSummaryCardV32 extends StatelessWidget {
  const SukoonMorningVoiceSummaryCardV32({
    super.key,
    required this.summary,
    this.onSpeak,
  });
  final SukoonMorningVoiceSummaryV32 summary;
  final VoidCallback? onSpeak;

  @override
  Widget build(BuildContext context) {
    final SukoonMorningVoiceSummaryV32 s = summary;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'ملخص الصبح بالصوت',
            titleAr: s.titleAr,
            noteAr:
                'النص اللي هيتقال زي ما هو — '
                '${_arabicDigits(s.linesAr.length)} سطر، حوالي '
                '${_arabicDigits(s.estimatedSeconds)} ثانية قراءة',
          ),
          for (int i = 0; i < s.linesAr.length; i++)
            _LedgerRow(
              index: '0${i + 1}',
              label: s.linesAr[i],
              value: '',
              last: i == s.linesAr.length - 1 && onSpeak == null,
            ),
          if (onSpeak != null)
            _TextAction(labelAr: 'اقراه بصوت', onTap: onSpeak!),
        ],
      ),
    );
  }
}

// ===========================================================================
// 1b. Month simulation of a proposed channel rule, before applying it
// ===========================================================================

/// Delivered / deferred / digested counts for one rule over a
/// month — v31's week counts type, aliased so v32 code reads in
/// its own version. The arithmetic is identical.
typedef SukoonRuleMonthCountsV32 = SukoonRuleWeekCounts;

/// One chunk of a simulated month: a calendar week of the
/// rehearsal (the last chunk holds the remaining days, so a
/// 30-day month reads ٧ + ٧ + ٧ + ٧ + ٢).
@immutable
class SukoonRuleMonthWeekV32 {
  const SukoonRuleMonthWeekV32({
    required this.index,
    required this.startDate,
    required this.dayCount,
    required this.proposed,
    required this.current,
  });

  /// 0-based week inside the simulated month.
  final int index;

  /// Local midnight starting this chunk.
  final DateTime startDate;
  final int dayCount;
  final SukoonRuleMonthCountsV32 proposed;
  final SukoonRuleMonthCountsV32 current;

  int get interruptionDelta => proposed.interruptions - current.interruptions;

  String get labelAr => 'الأسبوع ${_arabicDigits(index + 1)}';

  Map<String, Object?> toJson() => <String, Object?>{
    'index': index,
    'startDate': startDate.toIso8601String(),
    'dayCount': dayCount,
    'proposed': proposed.toJson(),
    'current': current.toJson(),
  };

  factory SukoonRuleMonthWeekV32.fromJson(Map<String, Object?> json) =>
      SukoonRuleMonthWeekV32(
        index: (json['index']! as num).toInt(),
        startDate: DateTime.parse(json['startDate']! as String),
        dayCount: (json['dayCount']! as num).toInt(),
        proposed: _countsFromJson(json['proposed']! as Map<String, Object?>),
        current: _countsFromJson(json['current']! as Map<String, Object?>),
      );
}

SukoonRuleMonthCountsV32 _countsFromJson(Map<String, Object?> json) =>
    SukoonRuleMonthCountsV32(
      delivered: (json['delivered']! as num).toInt(),
      deferred: (json['deferred']! as num).toInt(),
      digested: (json['digested']! as num).toInt(),
      urgentDelivered: (json['urgentDelivered']! as num).toInt(),
    );

/// The result of rehearsing a proposed rule for thirty days:
/// proposed vs current counts, per day, per week and in total,
/// with an Arabic verdict. Nothing was applied to produce this.
@immutable
class SukoonRuleMonthSimulationV32 {
  const SukoonRuleMonthSimulationV32({
    required this.appId,
    required this.channelId,
    required this.channelLabelAr,
    required this.proposedKind,
    required this.currentKind,
    required this.days,
    required this.weeks,
    required this.proposed,
    required this.current,
    required this.verdictAr,
    required this.explanationAr,
    required this.isForecast,
    required this.outsideWindow,
    required this.otherChannels,
  });

  final String appId;
  final String channelId;
  final String channelLabelAr;
  final SukoonChannelRuleKind proposedKind;

  /// The rule in force today; null means no learned rule (normal
  /// scheduling, which this simulation counts as delivered).
  final SukoonChannelRuleKind? currentKind;

  /// Exactly thirty days, in order, even when some are empty.
  final List<SukoonRuleSimulationDay> days;

  /// The same thirty days chunked ٧/٧/٧/٧/٢ for reading.
  final List<SukoonRuleMonthWeekV32> weeks;
  final SukoonRuleMonthCountsV32 proposed;
  final SukoonRuleMonthCountsV32 current;
  final String verdictAr;
  final String explanationAr;

  /// True when counts come from an expected-per-day forecast
  /// rather than replayed history — stated in the verdict and
  /// here, never disguised as a month that happened.
  final bool isForecast;

  /// Channel notifications outside the thirty-day window.
  final int outsideWindow;

  /// Notifications of other channels in the input, untouched by
  /// this rule and excluded from the counts.
  final int otherChannels;

  int get total => proposed.total;

  /// Proposed minus current interruptions. Negative = calmer.
  int get interruptionDelta => proposed.interruptions - current.interruptions;

  /// Urgent delivered under both rules — always all of them.
  int get urgentDelivered => proposed.urgentDelivered;

  /// False when the month contained nothing to simulate.
  bool get sufficientData => total > 0;

  /// Mean non-urgent interruptions per day under each rule,
  /// computed from the counts (never a typed-in metric).
  double get proposedInterruptionsPerDay =>
      days.isEmpty ? 0 : proposed.interruptions / days.length;
  double get currentInterruptionsPerDay =>
      days.isEmpty ? 0 : current.interruptions / days.length;

  List<String> get copyLines => <String>[
    'معاينة شهر قبل التطبيق — $channelLabelAr'
        '${isForecast ? ' (توقع، مش شهر حصل)' : ''}',
    verdictAr,
    explanationAr,
    'بالقاعدة المقترحة: فورًا ${_arabicDigits(proposed.delivered)} · '
        'صبح ${_arabicDigits(proposed.deferred)} · '
        'أسبوعي ${_arabicDigits(proposed.digested)}',
    'بالوضع الحالي: فورًا ${_arabicDigits(current.delivered)} · '
        'صبح ${_arabicDigits(current.deferred)} · '
        'أسبوعي ${_arabicDigits(current.digested)}',
    'العاجل ${_arabicDigits(urgentDelivered)} هيوصلك فورًا في الحالتين',
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV32(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV32Version,
    'appId': appId,
    'channelId': channelId,
    'channelLabelAr': channelLabelAr,
    'proposedKind': proposedKind.name,
    'currentKind': currentKind?.name,
    'isForecast': isForecast,
    'outsideWindow': outsideWindow,
    'otherChannels': otherChannels,
    'interruptionDelta': interruptionDelta,
    'proposed': proposed.toJson(),
    'current': current.toJson(),
    'days': days.map((SukoonRuleSimulationDay d) => d.toJson()).toList(),
    'weeks': weeks.map((SukoonRuleMonthWeekV32 w) => w.toJson()).toList(),
    'verdictAr': verdictAr,
    'explanationAr': explanationAr,
  };

  factory SukoonRuleMonthSimulationV32.fromJson(Map<String, Object?> json) {
    final List<SukoonRuleSimulationDay> days = <SukoonRuleSimulationDay>[
      for (final Object? row in json['days']! as List<Object?>)
        _dayFromJson(row! as Map<String, Object?>),
    ];
    return SukoonRuleMonthSimulationV32(
      appId: json['appId']! as String,
      channelId: json['channelId']! as String,
      channelLabelAr: json['channelLabelAr']! as String,
      proposedKind: SukoonChannelRuleKind.values.byName(
        json['proposedKind']! as String,
      ),
      currentKind: json['currentKind'] == null
          ? null
          : SukoonChannelRuleKind.values.byName(json['currentKind']! as String),
      days: days,
      weeks: <SukoonRuleMonthWeekV32>[
        for (final Object? row in json['weeks']! as List<Object?>)
          SukoonRuleMonthWeekV32.fromJson(row! as Map<String, Object?>),
      ],
      proposed: _countsFromJson(json['proposed']! as Map<String, Object?>),
      current: _countsFromJson(json['current']! as Map<String, Object?>),
      verdictAr: json['verdictAr']! as String,
      explanationAr: json['explanationAr']! as String,
      isForecast: json['isForecast']! as bool,
      outsideWindow: (json['outsideWindow']! as num).toInt(),
      otherChannels: (json['otherChannels']! as num).toInt(),
    );
  }

  static SukoonRuleSimulationDay _dayFromJson(Map<String, Object?> json) =>
      SukoonRuleSimulationDay(
        date: DateTime.parse(json['date']! as String),
        proposed: _countsFromJson(json['proposed']! as Map<String, Object?>),
        current: _countsFromJson(json['current']! as Map<String, Object?>),
      );

  String exportJson() => jsonEncode(toJson());

  /// Sample month through the real simulator (labelled sample
  /// data in the demo): a forecast of ٣ a day, ٠٫٢ of them
  /// urgent, proposed morning-only against no current rule.
  factory SukoonRuleMonthSimulationV32.demo() =>
      const SukoonChannelRuleMonthSimulatorV32().simulateForecast(
        appId: 'shop',
        channelId: 'promo',
        channelLabelAr: 'عروض المتجر',
        proposedKind: SukoonChannelRuleKind.morningSummaryOnly,
        expectedPerDay: 3,
        urgentPerDay: 0.2,
        startAt: DateTime(2026, 12, 1),
      );
}

/// Rehearses a proposed channel rule over thirty days before the
/// host applies it, comparing against the rule in force today —
/// v31's week rehearsal at month length, so a rule that looks
/// calm for a week but grinds over a month is visible.
///
/// Fate mapping is v31's, stated once there and reused here:
/// urgent always delivers; otherwise the proposed/current kind
/// decides delivered / deferred-to-morning / digested-weekly,
/// and no rule at all counts as delivered. This class holds no
/// state and applies nothing — [simulateProposal] reads the v30
/// engine's rules, never writes them.
class SukoonChannelRuleMonthSimulatorV32 {
  const SukoonChannelRuleMonthSimulatorV32();

  static const int simulationDays = 30;

  SukoonRuleMonthCountsV32 _countDay(
    List<SukoonSimulatedNotification> day,
    SukoonChannelRuleKind? kind,
  ) {
    int delivered = 0;
    int deferred = 0;
    int digested = 0;
    int urgent = 0;
    for (final SukoonSimulatedNotification n in day) {
      switch (SukoonChannelRuleWeekSimulator.fateFor(
        kind: kind,
        urgency: n.urgency,
      )) {
        case SukoonSimulatedFate.delivered:
          delivered++;
          if (n.isUrgent) urgent++;
        case SukoonSimulatedFate.deferred:
          deferred++;
        case SukoonSimulatedFate.digested:
          digested++;
      }
    }
    return SukoonRuleMonthCountsV32(
      delivered: delivered,
      deferred: deferred,
      digested: digested,
      urgentDelivered: urgent,
    );
  }

  /// Replays [notifications] over the thirty days starting at
  /// [startAt]'s local midnight. Only this channel's count;
  /// others and out-of-window items are reported, not hidden.
  SukoonRuleMonthSimulationV32 simulate({
    required String appId,
    required String channelId,
    String? channelLabelAr,
    required SukoonChannelRuleKind proposedKind,
    SukoonChannelRuleKind? currentKind,
    required Iterable<SukoonSimulatedNotification> notifications,
    required DateTime startAt,
  }) {
    final DateTime start = DateTime(startAt.year, startAt.month, startAt.day);
    final List<List<SukoonSimulatedNotification>> byDay =
        List<List<SukoonSimulatedNotification>>.generate(
          simulationDays,
          (_) => <SukoonSimulatedNotification>[],
        );
    int outside = 0;
    int other = 0;
    for (final SukoonSimulatedNotification n in notifications) {
      if (n.appId != appId || n.channelId != channelId) {
        other++;
        continue;
      }
      final int dayIndex = DateTime(
        n.at.year,
        n.at.month,
        n.at.day,
      ).difference(start).inDays;
      if (dayIndex < 0 || dayIndex >= simulationDays) {
        outside++;
        continue;
      }
      byDay[dayIndex].add(n);
    }
    return _build(
      appId: appId,
      channelId: channelId,
      channelLabelAr: channelLabelAr ?? channelId,
      proposedKind: proposedKind,
      currentKind: currentKind,
      start: start,
      byDay: byDay,
      isForecast: false,
      outsideWindow: outside,
      otherChannels: other,
    );
  }

  /// Forecast variant: [expectedPerDay] notifications a day for
  /// this channel, [urgentPerDay] of them urgent (clamped to the
  /// total). Fractional expectations spread across the month by
  /// cumulative rounding. The result is labelled a forecast in
  /// its verdict, explanation and [SukoonRuleMonthSimulationV32.isForecast]
  /// — a forecast is never presented as a month that happened.
  SukoonRuleMonthSimulationV32 simulateForecast({
    required String appId,
    required String channelId,
    String? channelLabelAr,
    required SukoonChannelRuleKind proposedKind,
    SukoonChannelRuleKind? currentKind,
    required double expectedPerDay,
    double urgentPerDay = 0,
    required DateTime startAt,
  }) {
    final DateTime start = DateTime(startAt.year, startAt.month, startAt.day);
    final double perDay = math.max(0, expectedPerDay);
    final double urgent = urgentPerDay.clamp(0.0, perDay);
    final List<List<SukoonSimulatedNotification>> byDay =
        <List<SukoonSimulatedNotification>>[];
    for (int d = 0; d < simulationDays; d++) {
      final int total = ((d + 1) * perDay).round() - (d * perDay).round();
      final int urgentCount = ((d + 1) * urgent).round() - (d * urgent).round();
      byDay.add(<SukoonSimulatedNotification>[
        for (int i = 0; i < total; i++)
          SukoonSimulatedNotification(
            appId: appId,
            channelId: channelId,
            at: start.add(Duration(days: d, hours: 9)),
            urgency: i < urgentCount
                ? SukoonNotificationUrgency.urgent
                : SukoonNotificationUrgency.normal,
          ),
      ]);
    }
    return _build(
      appId: appId,
      channelId: channelId,
      channelLabelAr: channelLabelAr ?? channelId,
      proposedKind: proposedKind,
      currentKind: currentKind,
      start: start,
      byDay: byDay,
      isForecast: true,
      outsideWindow: 0,
      otherChannels: 0,
    );
  }

  /// Rehearses a v30 [proposal] for a month against the rule the
  /// [engine] currently has applied. Reads the engine; applies
  /// nothing — `engine.ruleFor` is the same before and after.
  SukoonRuleMonthSimulationV32 simulateProposal({
    required SukoonMorningLearningEngine engine,
    required SukoonChannelRuleProposal proposal,
    required Iterable<SukoonSimulatedNotification> notifications,
    required DateTime startAt,
  }) => simulate(
    appId: proposal.appId,
    channelId: proposal.channelId,
    channelLabelAr: proposal.channelLabelAr,
    proposedKind: proposal.kind,
    currentKind: engine.ruleFor(proposal.appId, proposal.channelId)?.kind,
    notifications: notifications,
    startAt: startAt,
  );

  SukoonRuleMonthSimulationV32 _build({
    required String appId,
    required String channelId,
    required String channelLabelAr,
    required SukoonChannelRuleKind proposedKind,
    required SukoonChannelRuleKind? currentKind,
    required DateTime start,
    required List<List<SukoonSimulatedNotification>> byDay,
    required bool isForecast,
    required int outsideWindow,
    required int otherChannels,
  }) {
    final List<SukoonRuleSimulationDay> days = <SukoonRuleSimulationDay>[];
    SukoonRuleMonthCountsV32 proposedTotal = SukoonRuleMonthCountsV32.zero;
    SukoonRuleMonthCountsV32 currentTotal = SukoonRuleMonthCountsV32.zero;
    for (int d = 0; d < simulationDays; d++) {
      final SukoonRuleMonthCountsV32 p = _countDay(byDay[d], proposedKind);
      final SukoonRuleMonthCountsV32 c = _countDay(byDay[d], currentKind);
      proposedTotal = proposedTotal + p;
      currentTotal = currentTotal + c;
      days.add(
        SukoonRuleSimulationDay(
          date: start.add(Duration(days: d)),
          proposed: p,
          current: c,
        ),
      );
    }
    final List<SukoonRuleMonthWeekV32> weeks = <SukoonRuleMonthWeekV32>[];
    for (int w = 0; w * 7 < simulationDays; w++) {
      final int from = w * 7;
      final int to = math.min(from + 7, simulationDays);
      SukoonRuleMonthCountsV32 p = SukoonRuleMonthCountsV32.zero;
      SukoonRuleMonthCountsV32 c = SukoonRuleMonthCountsV32.zero;
      for (int d = from; d < to; d++) {
        p = p + days[d].proposed;
        c = c + days[d].current;
      }
      weeks.add(
        SukoonRuleMonthWeekV32(
          index: w,
          startDate: days[from].date,
          dayCount: to - from,
          proposed: p,
          current: c,
        ),
      );
    }
    final int delta = proposedTotal.interruptions - currentTotal.interruptions;
    final String basis = isForecast
        ? 'دي محاكاة على حجم متوقع — توقع، مش شهر حصل فعلًا'
        : 'دي محاكاة على شهر حقيقي من إشعاراتك';
    final String urgentNote = proposedTotal.urgentDelivered > 0
        ? ' والعاجل (${_arabicDigits(proposedTotal.urgentDelivered)}) '
              'هيوصلك فورًا في الحالتين — القاعدة ما بتمسكش العاجل أبدًا.'
        : ' ولو جه عاجل هيوصلك فورًا في الحالتين.';
    final String verdict;
    final String explanation;
    if (proposedTotal.total == 0) {
      verdict = 'مفيش إشعارات في الشهر ده للمحاكاة';
      explanation =
          'القناة «$channelLabelAr» ما بعتتش حاجة في التلاتين يوم دول، '
          'فالمحاكاة ما عندهاش حاجة تقارنها. جرّب شهر فيه حركة، '
          'أو محاكاة بالحجم المتوقع.';
    } else if (delta < 0) {
      verdict =
          'شهر أهدى: مقاطعات أقل بـ${_arabicDigits(-delta)}'
          '${isForecast ? ' (توقع)' : ''}';
      explanation =
          '$basis: بقاعدة «${proposedKind.labelAr}» هيقطعك '
          '${_arabicDigits(proposedTotal.delivered)} بدل '
          '${_arabicDigits(currentTotal.delivered)} على مدار '
          '${_arabicDigits(simulationDays)} يوم، و'
          '${_arabicDigits(proposedTotal.deferred)} هيستنى ملخص الصبح '
          'و${_arabicDigits(proposedTotal.digested)} هيتجمع أسبوعيًا.'
          '$urgentNote ولسه ما طبّقناش حاجة — دي معاينة بس.';
    } else if (delta > 0) {
      verdict =
          'مقاطعات أكتر بـ${_arabicDigits(delta)} — ده تمن القاعدة دي'
          '${isForecast ? ' (توقع)' : ''}';
      explanation =
          '$basis: بقاعدة «${proposedKind.labelAr}» هيوصلك فورًا '
          '${_arabicDigits(proposedTotal.delivered)} بدل '
          '${_arabicDigits(currentTotal.delivered)} دلوقتي على مدار '
          '${_arabicDigits(simulationDays)} يوم.'
          '$urgentNote لو القناة بتفرق معاك فعلًا ده مقصود، '
          'بس اعرفه قبل ما توافق. ولسه ما طبّقناش حاجة.';
    } else {
      verdict =
          'نفس الشهر بالظبط — القاعدة مش هتغيّر حاجة'
          '${isForecast ? ' (توقع)' : ''}';
      explanation =
          '$basis: المقاطعات ${_arabicDigits(proposedTotal.delivered)} '
          'في الحالتين على مدار ${_arabicDigits(simulationDays)} يوم، '
          'فالقاعدة المقترحة مش هتفرق في الشهر ده.$urgentNote';
    }
    return SukoonRuleMonthSimulationV32(
      appId: appId,
      channelId: channelId,
      channelLabelAr: channelLabelAr,
      proposedKind: proposedKind,
      currentKind: currentKind,
      days: List<SukoonRuleSimulationDay>.unmodifiable(days),
      weeks: List<SukoonRuleMonthWeekV32>.unmodifiable(weeks),
      proposed: proposedTotal,
      current: currentTotal,
      verdictAr: verdict,
      explanationAr: explanation,
      isForecast: isForecast,
      outsideWindow: outsideWindow,
      otherChannels: otherChannels,
    );
  }
}

/// A month simulation as a ledger panel: verdict first, proposed
/// vs current counts, the five week-chunks, then apply/keep as
/// plain words. Applying is the host's call, after seeing this.
class SukoonRuleMonthSimulationCardV32 extends StatelessWidget {
  const SukoonRuleMonthSimulationCardV32({
    super.key,
    required this.simulation,
    this.onApply,
    this.onKeepCurrent,
  });
  final SukoonRuleMonthSimulationV32 simulation;
  final VoidCallback? onApply;
  final VoidCallback? onKeepCurrent;

  @override
  Widget build(BuildContext context) {
    final SukoonRuleMonthSimulationV32 s = simulation;
    String counts(SukoonRuleMonthCountsV32 c) =>
        'فورًا ${_arabicDigits(c.delivered)} · '
        'صبح ${_arabicDigits(c.deferred)} · '
        'أسبوعي ${_arabicDigits(c.digested)}';
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr:
                'معاينة شهر قبل التطبيق — ${s.channelLabelAr}'
                '${s.isForecast ? ' (توقع، مش شهر حصل)' : ''}',
            titleAr: s.verdictAr,
            noteAr: s.explanationAr,
          ),
          _LedgerRow(
            index: '01',
            label: 'بالقاعدة المقترحة: ${s.proposedKind.labelAr}',
            value: counts(s.proposed),
            note:
                'منهم عاجل ${_arabicDigits(s.urgentDelivered)} '
                'هيوصلك فورًا مهما حصل',
          ),
          _LedgerRow(
            index: '02',
            label:
                'بالوضع الحالي'
                '${s.currentKind == null ? ' (مفيش قاعدة)' : ': ${s.currentKind!.labelAr}'}',
            value: counts(s.current),
          ),
          for (int i = 0; i < s.weeks.length; i++)
            _LedgerRow(
              index: '0${i + 3}',
              label:
                  '${s.weeks[i].labelAr} '
                  '(${_arabicDigits(s.weeks[i].dayCount)} يوم)',
              value:
                  'مقترح ${_arabicDigits(s.weeks[i].proposed.delivered)}'
                  ' / حالي ${_arabicDigits(s.weeks[i].current.delivered)} '
                  'مقاطعة',
              last: i == s.weeks.length - 1,
            ),
          if (onApply != null || onKeepCurrent != null)
            Wrap(
              spacing: 20,
              children: <Widget>[
                if (onApply != null)
                  _TextAction(labelAr: 'طبّق القاعدة', onTap: onApply!),
                if (onKeepCurrent != null)
                  _TextAction(
                    labelAr: 'خليك على الحالي',
                    onTap: onKeepCurrent!,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

// ===========================================================================
// 2. Duet auto section alignment from lyrics (LRC) + multitrack export
// ===========================================================================

/// One timed lyric line, inside the section it belongs to.
@immutable
class SukoonLyricLineV32 {
  const SukoonLyricLineV32({
    required this.atMs,
    required this.text,
    required this.sectionId,
  });

  /// Milliseconds from song start (LRC stamp + file offset).
  final double atMs;
  final String text;
  final String sectionId;

  Map<String, Object?> toJson() => <String, Object?>{
    'atMs': _round3(atMs),
    'text': text,
    'sectionId': sectionId,
  };

  factory SukoonLyricLineV32.fromJson(Map<String, Object?> json) =>
      SukoonLyricLineV32(
        atMs: (json['atMs']! as num).toDouble(),
        text: json['text']! as String,
        sectionId: json['sectionId']! as String,
      );
}

/// One song section read from the lyrics: a verse, a chorus, …
/// with its timed lines. [endMs] is the next section's start, or
/// the song duration when the host gave one, or the last line's
/// stamp — [endIsEstimated] says which, so tap assignment never
/// pretends to know where the song ends.
@immutable
class SukoonLyricSectionV32 {
  const SukoonLyricSectionV32({
    required this.id,
    required this.kind,
    required this.labelAr,
    required this.startMs,
    required this.endMs,
    required this.endIsEstimated,
    required this.lines,
  });

  /// Deterministic: `section-1`, `section-2`, … in song order.
  final String id;
  final SukoonDuetSegmentKind kind;
  final String labelAr;
  final double startMs;
  final double endMs;
  final bool endIsEstimated;
  final List<SukoonLyricLineV32> lines;

  double get durationMs => math.max(0, endMs - startMs);

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'kind': kind.name,
    'labelAr': labelAr,
    'startMs': _round3(startMs),
    'endMs': _round3(endMs),
    'endIsEstimated': endIsEstimated,
    'lines': lines.map((SukoonLyricLineV32 l) => l.toJson()).toList(),
  };

  factory SukoonLyricSectionV32.fromJson(Map<String, Object?> json) =>
      SukoonLyricSectionV32(
        id: json['id']! as String,
        kind: SukoonDuetSegmentKind.values.byName(json['kind']! as String),
        labelAr: json['labelAr']! as String,
        startMs: (json['startMs']! as num).toDouble(),
        endMs: (json['endMs']! as num).toDouble(),
        endIsEstimated: json['endIsEstimated']! as bool,
        lines: <SukoonLyricLineV32>[
          for (final Object? row in json['lines']! as List<Object?>)
            SukoonLyricLineV32.fromJson(row! as Map<String, Object?>),
        ],
      );
}

/// A parsed LRC/sectioned lyric sheet: metadata, sections in
/// song order, and Arabic warnings for everything that could not
/// be read — malformed lines are reported, never silently eaten
/// and never a crash.
@immutable
class SukoonParsedLyricsV32 {
  const SukoonParsedLyricsV32({
    required this.title,
    required this.artist,
    required this.offsetMs,
    required this.sections,
    required this.warningsAr,
    required this.sourceLineCount,
    required this.ignoredLineCount,
  });

  final String? title;
  final String? artist;

  /// The file's `[offset:]` in milliseconds, already applied to
  /// every stamp (effective stamp = written stamp + offset, the
  /// convention this parser states and tests).
  final double offsetMs;
  final List<SukoonLyricSectionV32> sections;
  final List<String> warningsAr;
  final int sourceLineCount;

  /// Lines that carried no usable stamp, section or metadata.
  final int ignoredLineCount;

  List<SukoonLyricLineV32> get lines => <SukoonLyricLineV32>[
    for (final SukoonLyricSectionV32 s in sections) ...s.lines,
  ];

  bool get hasSections => sections.isNotEmpty;

  SukoonLyricSectionV32? sectionById(String id) {
    for (final SukoonLyricSectionV32 s in sections) {
      if (s.id == id) return s;
    }
    return null;
  }

  List<String> get copyLines => <String>[
    'كلمات الأغنية — ${title ?? 'من غير عنوان'}',
    'الأقسام: ${_arabicDigits(sections.length)} قسم، '
        '${_arabicDigits(lines.length)} سطر موقوت',
    for (final SukoonLyricSectionV32 s in sections)
      '${s.labelAr}: ${_arabicDigits(s.lines.length)} سطر',
    ...warningsAr,
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV32(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV32Version,
    'title': title,
    'artist': artist,
    'offsetMs': _round3(offsetMs),
    'sections': sections.map((SukoonLyricSectionV32 s) => s.toJson()).toList(),
    'warningsAr': warningsAr,
    'sourceLineCount': sourceLineCount,
    'ignoredLineCount': ignoredLineCount,
  };

  factory SukoonParsedLyricsV32.fromJson(Map<String, Object?> json) =>
      SukoonParsedLyricsV32(
        title: json['title'] as String?,
        artist: json['artist'] as String?,
        offsetMs: (json['offsetMs']! as num).toDouble(),
        sections: <SukoonLyricSectionV32>[
          for (final Object? row in json['sections']! as List<Object?>)
            SukoonLyricSectionV32.fromJson(row! as Map<String, Object?>),
        ],
        warningsAr: <String>[
          for (final Object? w in json['warningsAr']! as List<Object?>)
            w! as String,
        ],
        sourceLineCount: (json['sourceLineCount']! as num).toInt(),
        ignoredLineCount: (json['ignoredLineCount']! as num).toInt(),
      );

  String exportJson() => jsonEncode(toJson());

  /// Sample sheet through the real parser (labelled sample data
  /// in the demo): intro lines, a verse and a chorus.
  factory SukoonParsedLyricsV32.demo() => const SukoonLyricsParserV32().parse(
    SukoonLyricsParserV32.demoLyrics,
    songDurationMs: 60000,
  );
}

/// Parses LRC lyrics with section markers into sections.
///
/// Read forms (stated, tested):
///  * Timed lines `[mm:ss.xx] text`, `[mm:ss] text`, and several
///    stamps on one line (the line repeats at each stamp).
///  * Metadata `[ti:title]`, `[ar:artist]`, `[offset:+250]`.
///  * Section headers on their own line — `[Verse 1]`,
///    `[Chorus]`, `[الكوبليه]`, `[اللازمة ٢]` — or as a tag at
///    the start of a timed line's text: `[00:30.00] [Chorus] …`.
///    A header takes effect at the next timed line; lines before
///    the first header form an opening section.
///  * Kinds map from English or Arabic names (intro/المقدمة,
///    verse/الكوبليه, chorus/اللازمة, bridge/الجسر,
///    outro/الخاتمة); anything else is a custom section keeping
///    its written name.
///  * No markers at all: one section holding every timed line —
///    alignment still works, it just cannot split verse/chorus,
///    and the warnings say so.
///
/// Lines are sorted by stamp inside the song; a section's end is
/// the next section's start, else [songDurationMs] when given,
/// else its last line's stamp (flagged estimated).
class SukoonLyricsParserV32 {
  const SukoonLyricsParserV32();

  /// The demo sheet [SukoonParsedLyricsV32.demo] parses.
  static const String demoLyrics = '''
[ti:أغنية تجريبية]
[ar:صوتان]
[00:02.00] بنبدأ على مهلنا
[00:05.00] والليل لسه طويل
[Verse 1]
[00:10.00] ماشيين في سكة هادية
[00:14.00] والخطوة على قدنا
[00:18.00] والكلام بينا بسيط
[00:22.00] بيكفي يطمنا
[اللازمة]
[00:30.00] غني معايا على مهلك
[00:34.00] والصوت يوصل لقلبك
[00:38.00] غني معايا على مهلك
[00:42.00] والدنيا تهدى جنبك
''';

  static final RegExp _stamp = RegExp(
    r'\[(\d{1,3}):(\d{1,2})(?:[.:](\d{1,3}))?\]',
  );
  static final RegExp _meta = RegExp(r'^\[([a-zA-Z]+):(.*)\]$');
  static final RegExp _header = RegExp(r'^\[([^\[\]:]+)\]\s*(.*)$');

  static const Map<String, SukoonDuetSegmentKind> _kinds =
      <String, SukoonDuetSegmentKind>{
        'intro': SukoonDuetSegmentKind.intro,
        'المقدمة': SukoonDuetSegmentKind.intro,
        'مقدمة': SukoonDuetSegmentKind.intro,
        'verse': SukoonDuetSegmentKind.verse,
        'الكوبليه': SukoonDuetSegmentKind.verse,
        'كوبليه': SukoonDuetSegmentKind.verse,
        'المقطع': SukoonDuetSegmentKind.verse,
        'chorus': SukoonDuetSegmentKind.chorus,
        'اللازمة': SukoonDuetSegmentKind.chorus,
        'لازمة': SukoonDuetSegmentKind.chorus,
        'الكورس': SukoonDuetSegmentKind.chorus,
        'bridge': SukoonDuetSegmentKind.bridge,
        'الجسر': SukoonDuetSegmentKind.bridge,
        'outro': SukoonDuetSegmentKind.outro,
        'الخاتمة': SukoonDuetSegmentKind.outro,
        'النهاية': SukoonDuetSegmentKind.outro,
      };

  /// Kind + Arabic label for a written section name, keeping a
  /// trailing number («Verse 2» → «الكوبليه ٢»).
  static (SukoonDuetSegmentKind, String) describeSection(String rawName) {
    final String name = rawName.trim();
    final RegExpMatch? numbered = RegExp(r'^(.*?)\s*([0-9٠-٩]+)$')
        .firstMatch(name);
    final String base = (numbered?.group(1) ?? name).trim();
    final SukoonDuetSegmentKind? kind =
        _kinds[base.toLowerCase()] ?? _kinds[base];
    if (kind == null) return (SukoonDuetSegmentKind.custom, name);
    String label = kind.labelAr;
    if (numbered != null) {
      final String digits = numbered.group(2)!;
      final int? n = int.tryParse(
        digits.split('').map((String d) {
          final int i = '٠١٢٣٤٥٦٧٨٩'.indexOf(d);
          return i < 0 ? d : '$i';
        }).join(),
      );
      if (n != null) label = '$label ${_arabicDigits(n)}';
    }
    return (kind, label);
  }

  SukoonParsedLyricsV32 parse(String source, {double? songDurationMs}) {
    String? title;
    String? artist;
    double offsetMs = 0;
    final List<String> warnings = <String>[];
    int ignored = 0;
    final List<String> rawLines = source.split('\n');

    // Sections under construction, in order of first timed line.
    final List<_SectionDraft> drafts = <_SectionDraft>[];
    (SukoonDuetSegmentKind, String)? pendingHeader;
    bool sawHeader = false;

    _SectionDraft currentDraft() {
      if (pendingHeader != null) {
        final _SectionDraft draft = _SectionDraft(
          kind: pendingHeader!.$1,
          labelAr: pendingHeader!.$2,
        );
        drafts.add(draft);
        pendingHeader = null;
        return draft;
      }
      if (drafts.isEmpty) {
        final _SectionDraft draft = _SectionDraft(
          kind: SukoonDuetSegmentKind.intro,
          labelAr: 'البداية',
        );
        drafts.add(draft);
        return draft;
      }
      return drafts.last;
    }

    for (final String raw in rawLines) {
      final String line = raw.trim();
      if (line.isEmpty) continue;
      // Metadata first: [ti:…] has a colon, headers do not.
      final RegExpMatch? meta = _meta.firstMatch(line);
      if (meta != null && !_stamp.hasMatch(line)) {
        final String key = meta.group(1)!.toLowerCase();
        final String value = meta.group(2)!.trim();
        switch (key) {
          case 'ti':
            title = value;
          case 'ar':
            artist = value;
          case 'offset':
            offsetMs = double.tryParse(value.replaceAll('+', '')) ?? 0;
          default:
            // Other LRC tags (al, by, length…) are read and set
            // aside without a warning; they are not lyrics.
            break;
        }
        continue;
      }
      final List<RegExpMatch> stamps = _stamp.allMatches(line).toList();
      if (stamps.isEmpty) {
        final RegExpMatch? header = _header.firstMatch(line);
        if (header != null && header.group(2)!.trim().isEmpty) {
          pendingHeader = describeSection(header.group(1)!);
          sawHeader = true;
          continue;
        }
        ignored++;
        warnings.add('سطر من غير توقيت اتساب: «$line»');
        continue;
      }
      String text = line.replaceAll(_stamp, '').trim();
      // Inline section tag at the start of the text.
      final RegExpMatch? inline = _header.firstMatch(text);
      if (inline != null) {
        final (SukoonDuetSegmentKind, String) described = describeSection(
          inline.group(1)!,
        );
        if (described.$1 != SukoonDuetSegmentKind.custom ||
            _kinds.containsKey(inline.group(1)!.trim().toLowerCase())) {
          pendingHeader = described;
          sawHeader = true;
          text = inline.group(2)!.trim();
        }
      }
      final _SectionDraft draft = currentDraft();
      for (final RegExpMatch stamp in stamps) {
        final int minutes = int.parse(stamp.group(1)!);
        final int seconds = int.parse(stamp.group(2)!);
        final String fraction = (stamp.group(3) ?? '0').padRight(3, '0');
        final double atMs =
            minutes * 60000 + seconds * 1000 + int.parse(fraction) + offsetMs;
        draft.stamps.add((math.max(0, atMs), text));
      }
    }
    if (pendingHeader != null) {
      warnings.add('قسم «${pendingHeader!.$2}» مفيش بعده سطور موقوتة، فاتساب.');
    }
    if (drafts.isEmpty) {
      warnings.add('مفيش سطور موقوتة في الكلمات — المحاذاة محتاجة توقيتات.');
    } else if (!sawHeader) {
      warnings.add(
        'مفيش علامات أقسام (كوبليه/لازمة) في الكلمات، فالأغنية '
        'اتقسمت قسم واحد — المحاذاة هتبقى على الأغنية كلها.',
      );
      // One unnamed section reads as the whole song, not an intro.
      drafts.first.kind = SukoonDuetSegmentKind.custom;
      drafts.first.labelAr = 'الأغنية كلها';
    }

    // Sort each draft's lines; sections ordered by first stamp.
    for (final _SectionDraft draft in drafts) {
      draft.stamps.sort(
        ((double, String) a, (double, String) b) => a.$1.compareTo(b.$1),
      );
    }
    drafts.sort(
      (_SectionDraft a, _SectionDraft b) =>
          a.stamps.first.$1.compareTo(b.stamps.first.$1),
    );
    final List<SukoonLyricSectionV32> sections = <SukoonLyricSectionV32>[];
    for (int i = 0; i < drafts.length; i++) {
      final _SectionDraft draft = drafts[i];
      final String id = 'section-${i + 1}';
      final double start = draft.stamps.first.$1;
      final double end;
      final bool estimated;
      if (i + 1 < drafts.length) {
        end = drafts[i + 1].stamps.first.$1;
        estimated = false;
      } else if (songDurationMs != null && songDurationMs > start) {
        end = songDurationMs;
        estimated = false;
      } else {
        end = draft.stamps.last.$1;
        estimated = true;
      }
      sections.add(
        SukoonLyricSectionV32(
          id: id,
          kind: draft.kind,
          labelAr: draft.labelAr,
          startMs: start,
          endMs: end,
          endIsEstimated: estimated,
          lines: <SukoonLyricLineV32>[
            for (final (double atMs, String text) in draft.stamps)
              SukoonLyricLineV32(atMs: atMs, text: text, sectionId: id),
          ],
        ),
      );
    }
    return SukoonParsedLyricsV32(
      title: title,
      artist: artist,
      offsetMs: offsetMs,
      sections: List<SukoonLyricSectionV32>.unmodifiable(sections),
      warningsAr: List<String>.unmodifiable(warnings),
      sourceLineCount: rawLines.where((String l) => l.trim().isNotEmpty).length,
      ignoredLineCount: ignored,
    );
  }
}

class _SectionDraft {
  _SectionDraft({required this.kind, required this.labelAr});
  SukoonDuetSegmentKind kind;
  String labelAr;
  final List<(double, String)> stamps = <(double, String)>[];
}

/// Which taps landed in one section, after auto-assignment.
@immutable
class SukoonSectionTapAssignmentV32 {
  const SukoonSectionTapAssignmentV32({
    required this.sectionId,
    required this.labelAr,
    required this.referenceTapsMs,
    required this.guestTapsMs,
  });

  final String sectionId;
  final String labelAr;
  final List<double> referenceTapsMs;
  final List<double> guestTapsMs;

  Map<String, Object?> toJson() => <String, Object?>{
    'sectionId': sectionId,
    'labelAr': labelAr,
    'referenceTapsMs': referenceTapsMs.map(_round3).toList(),
    'guestTapsMs': guestTapsMs.map(_round3).toList(),
  };

  factory SukoonSectionTapAssignmentV32.fromJson(Map<String, Object?> json) =>
      SukoonSectionTapAssignmentV32(
        sectionId: json['sectionId']! as String,
        labelAr: json['labelAr']! as String,
        referenceTapsMs: <double>[
          for (final Object? v in json['referenceTapsMs']! as List<Object?>)
            (v! as num).toDouble(),
        ],
        guestTapsMs: <double>[
          for (final Object? v in json['guestTapsMs']! as List<Object?>)
            (v! as num).toDouble(),
        ],
      );
}

/// A duet aligned from its lyrics: the parsed sections, the taps
/// auto-assigned to each, v31's per-section fit (offset, drift,
/// score, Arabic verdict per section), and the taps that fell
/// outside every section — reported, never dropped quietly.
@immutable
class SukoonLyricsAlignmentV32 {
  const SukoonLyricsAlignmentV32({
    required this.parsed,
    required this.assignments,
    required this.segmented,
    required this.unassignedReferenceMs,
    required this.unassignedGuestMs,
    required this.verdictAr,
    required this.explanationAr,
  });

  final SukoonParsedLyricsV32 parsed;
  final List<SukoonSectionTapAssignmentV32> assignments;

  /// v31's segment-by-segment fit over the auto-assigned taps.
  final SukoonSegmentedDuetAlignment segmented;
  final List<double> unassignedReferenceMs;
  final List<double> unassignedGuestMs;
  final String verdictAr;
  final String explanationAr;

  bool get sufficientData => segmented.sufficientData;
  SukoonDuetSegmentAlignment? get worstSection => segmented.worstSegment;
  SukoonDuetSegmentAlignment? get bestSection => segmented.bestSegment;

  List<String> get copyLines => <String>[
    'محاذاة الدويتو من الكلمات — ${parsed.title ?? 'أغنية'}',
    verdictAr,
    explanationAr,
    for (final SukoonDuetSegmentAlignment s in segmented.segments) s.verdictAr,
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV32(copyLines);

  /// Stores the parsed sheet and the assigned taps; [fromJson]
  /// re-runs the deterministic aligner, so the fit round-trips
  /// exactly instead of being serialised number by number.
  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV32Version,
    'parsed': parsed.toJson(),
    'assignments': assignments
        .map((SukoonSectionTapAssignmentV32 a) => a.toJson())
        .toList(),
    'unassignedReferenceMs': unassignedReferenceMs.map(_round3).toList(),
    'unassignedGuestMs': unassignedGuestMs.map(_round3).toList(),
    'segmented': segmented.toJson(),
    'verdictAr': verdictAr,
    'explanationAr': explanationAr,
  };

  factory SukoonLyricsAlignmentV32.fromJson(Map<String, Object?> json) {
    final SukoonParsedLyricsV32 parsed = SukoonParsedLyricsV32.fromJson(
      json['parsed']! as Map<String, Object?>,
    );
    final List<double> reference = <double>[];
    final List<double> guest = <double>[];
    for (final Object? row in json['assignments']! as List<Object?>) {
      final SukoonSectionTapAssignmentV32 a =
          SukoonSectionTapAssignmentV32.fromJson(row! as Map<String, Object?>);
      reference.addAll(a.referenceTapsMs);
      guest.addAll(a.guestTapsMs);
    }
    reference.addAll(<double>[
      for (final Object? v in json['unassignedReferenceMs']! as List<Object?>)
        (v! as num).toDouble(),
    ]);
    guest.addAll(<double>[
      for (final Object? v in json['unassignedGuestMs']! as List<Object?>)
        (v! as num).toDouble(),
    ]);
    return const SukoonLyricsSectionAlignerV32().align(
      parsed: parsed,
      referenceTapsMs: reference,
      guestTapsMs: guest,
    );
  }

  String exportJson() => jsonEncode(toJson());

  /// Sample alignment through the real parser + aligner
  /// (labelled sample data in the demo): guest taps run a
  /// steady ١٢٠ مللي ثانية late, a little more in the chorus.
  factory SukoonLyricsAlignmentV32.demo() {
    final SukoonParsedLyricsV32 parsed = SukoonParsedLyricsV32.demo();
    final List<double> reference = <double>[
      for (final SukoonLyricLineV32 l in parsed.lines) l.atMs,
    ];
    final List<double> guest = <double>[
      for (final SukoonLyricLineV32 l in parsed.lines)
        l.atMs + (l.atMs >= 30000 ? 180 : 120),
    ];
    return const SukoonLyricsSectionAlignerV32().align(
      parsed: parsed,
      referenceTapsMs: reference,
      guestTapsMs: guest,
    );
  }
}

/// Auto-assigns onset taps to lyric sections and aligns each
/// section with v31's robust segment aligner.
///
/// Assignment rule (stated): a tap belongs to the section whose
/// `[startMs, endMs)` window contains it; the last section also
/// includes its end. With [boundaryGraceMs] > 0, a tap landing
/// that many milliseconds *before* a section's start is assigned
/// to that section instead (a singer breathing in early on the
/// chorus downbeat) — grace never steals a tap from an earlier
/// section it already falls inside. Taps outside every window
/// are returned unassigned, counted in the explanation.
class SukoonLyricsSectionAlignerV32 {
  const SukoonLyricsSectionAlignerV32({
    this.segmentAligner = const SukoonDuetSegmentAligner(),
    this.boundaryGraceMs = 0,
  });

  final SukoonDuetSegmentAligner segmentAligner;
  final double boundaryGraceMs;

  /// The section a tap at [atMs] belongs to, or null.
  SukoonLyricSectionV32? sectionForTap(
    SukoonParsedLyricsV32 parsed,
    double atMs,
  ) {
    final List<SukoonLyricSectionV32> sections = parsed.sections;
    for (int i = 0; i < sections.length; i++) {
      final SukoonLyricSectionV32 s = sections[i];
      final bool isLast = i == sections.length - 1;
      if (atMs >= s.startMs &&
          (atMs < s.endMs || (isLast && atMs <= s.endMs))) {
        return s;
      }
    }
    if (boundaryGraceMs > 0) {
      for (final SukoonLyricSectionV32 s in sections) {
        if (atMs >= s.startMs - boundaryGraceMs && atMs < s.startMs) {
          return s;
        }
      }
    }
    return null;
  }

  SukoonLyricsAlignmentV32 align({
    required SukoonParsedLyricsV32 parsed,
    required List<double> referenceTapsMs,
    required List<double> guestTapsMs,
  }) {
    final Map<String, List<double>> refBySection = <String, List<double>>{
      for (final SukoonLyricSectionV32 s in parsed.sections) s.id: <double>[],
    };
    final Map<String, List<double>> guestBySection = <String, List<double>>{
      for (final SukoonLyricSectionV32 s in parsed.sections) s.id: <double>[],
    };
    final List<double> unassignedRef = <double>[];
    final List<double> unassignedGuest = <double>[];
    for (final double tap in referenceTapsMs) {
      final SukoonLyricSectionV32? s = sectionForTap(parsed, tap);
      if (s == null) {
        unassignedRef.add(tap);
      } else {
        refBySection[s.id]!.add(tap);
      }
    }
    for (final double tap in guestTapsMs) {
      final SukoonLyricSectionV32? s = sectionForTap(parsed, tap);
      if (s == null) {
        unassignedGuest.add(tap);
      } else {
        guestBySection[s.id]!.add(tap);
      }
    }
    final List<SukoonSectionTapAssignmentV32> assignments =
        <SukoonSectionTapAssignmentV32>[
          for (final SukoonLyricSectionV32 s in parsed.sections)
            SukoonSectionTapAssignmentV32(
              sectionId: s.id,
              labelAr: s.labelAr,
              referenceTapsMs: List<double>.unmodifiable(
                List<double>.of(refBySection[s.id]!)..sort(),
              ),
              guestTapsMs: List<double>.unmodifiable(
                List<double>.of(guestBySection[s.id]!)..sort(),
              ),
            ),
        ];
    final SukoonSegmentedDuetAlignment segmented = segmentAligner.align(
      <SukoonDuetSegmentInput>[
        for (final SukoonLyricSectionV32 s in parsed.sections)
          SukoonDuetSegmentInput(
            id: s.id,
            labelAr: s.labelAr,
            kind: s.kind,
            referenceStartMs: s.startMs,
            referenceEndMs: s.endMs,
            referenceOnsetsMs: refBySection[s.id]!,
            guestOnsetsMs: guestBySection[s.id]!,
          ),
      ],
    );
    final int unassigned = unassignedRef.length + unassignedGuest.length;
    final String unassignedNote = unassigned == 0
        ? ''
        : ' وفي ${_arabicDigits(unassigned)} نقرة وقعت بره كل الأقسام '
              '(${_arabicDigits(unassignedRef.length)} أساسية و'
              '${_arabicDigits(unassignedGuest.length)} ضيف) — اتسابت '
              'بره الحساب واتقال عليها، ما اترمتش في صمت.';
    final String verdict;
    final String explanation;
    if (parsed.sections.isEmpty) {
      verdict = 'مفيش أقسام في الكلمات للمحاذاة';
      explanation =
          'الكلمات ما فيهاش سطور موقوتة، فمش عارفين نقسم الأغنية ولا '
          'نوزع النقرات. هات كلمات بتوقيتات (LRC) وهنحاذي كل قسم لوحده.'
          '$unassignedNote';
    } else if (!segmented.sufficientData) {
      verdict = 'نقرات مش كفاية لمحاذاة الأغنية';
      explanation =
          'اتوزعت النقرات على ${_arabicDigits(parsed.sections.length)} '
          'قسم من الكلمات، بس المتقابل منها '
          '${_arabicDigits(segmented.overall.pairedCount)} بس — محتاجين '
          'نقرات أكتر من التسجيلين عشان نحكم على الفرق والانجراف.'
          '$unassignedNote';
    } else {
      verdict = segmented.verdictAr;
      explanation =
          'اتقسمت الأغنية من كلماتها لـ'
          '${_arabicDigits(parsed.sections.length)} قسم واتوزعت النقرات '
          'عليهم تلقائيًا. ${segmented.explanationAr}$unassignedNote';
    }
    return SukoonLyricsAlignmentV32(
      parsed: parsed,
      assignments: List<SukoonSectionTapAssignmentV32>.unmodifiable(
        assignments,
      ),
      segmented: segmented,
      unassignedReferenceMs: List<double>.unmodifiable(unassignedRef),
      unassignedGuestMs: List<double>.unmodifiable(unassignedGuest),
      verdictAr: verdict,
      explanationAr: explanation,
    );
  }

  /// Convenience: parse [lyrics] and align in one call.
  SukoonLyricsAlignmentV32 alignLyrics({
    required String lyrics,
    required List<double> referenceTapsMs,
    required List<double> guestTapsMs,
    double? songDurationMs,
  }) => align(
    parsed: const SukoonLyricsParserV32().parse(
      lyrics,
      songDurationMs: songDurationMs,
    ),
    referenceTapsMs: referenceTapsMs,
    guestTapsMs: guestTapsMs,
  );
}

/// Lyrics alignment as a ledger panel: overall verdict first,
/// then one row per section with grade, local offset and drift.
class SukoonLyricsAlignmentCardV32 extends StatelessWidget {
  const SukoonLyricsAlignmentCardV32({
    super.key,
    required this.alignment,
    this.onExportManifest,
  });
  final SukoonLyricsAlignmentV32 alignment;
  final VoidCallback? onExportManifest;

  @override
  Widget build(BuildContext context) {
    final SukoonLyricsAlignmentV32 a = alignment;
    final List<SukoonDuetSegmentAlignment> segments = a.segmented.segments;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr:
                'محاذاة الدويتو من الكلمات — '
                '${a.parsed.title ?? 'أغنية'}',
            titleAr: a.verdictAr,
            noteAr: a.explanationAr,
          ),
          if (a.sufficientData) ...<Widget>[
            _Meter(fraction: a.segmented.overall.score / 100),
            const SizedBox(height: 4),
          ],
          for (int i = 0; i < segments.length; i++)
            _LedgerRow(
              index: '0${i + 1}',
              label:
                  '${segments[i].segment.labelAr} — '
                  '${segments[i].grade.labelAr}',
              value: segments[i].sufficientData
                  ? '${_arabicDigits(segments[i].alignment.score.round())}'
                        ' من ١٠٠'
                  : 'من غير درجة',
              note: segments[i].verdictAr,
              last: i == segments.length - 1,
            ),
          if (segments.isEmpty)
            const _LedgerRow(
              index: '01',
              label: 'الأقسام',
              value: 'لسه فاضية',
              note: 'هات كلمات بتوقيتات وهنقسمها كوبليه ولازمة',
              last: true,
            ),
          if (onExportManifest != null)
            _TextAction(
              labelAr: 'صدّر بيان التراكات',
              onTap: onExportManifest!,
            ),
        ],
      ),
    );
  }
}

// --- Multitrack export manifest + per-track WAV ------------------------------

/// What a track in the manifest is.
enum SukoonMultitrackRoleV32 { reference, guest, guestSection }

extension SukoonMultitrackRoleV32X on SukoonMultitrackRoleV32 {
  String get labelAr => switch (this) {
    SukoonMultitrackRoleV32.reference => 'التراك الأساسي',
    SukoonMultitrackRoleV32.guest => 'تراك الضيف المصحح',
    SukoonMultitrackRoleV32.guestSection => 'جزء من تراك الضيف',
  };
}

/// One track of a multitrack export: where it lands on the
/// reference timeline ([offsetMs] shift to apply, [driftRatio]
/// stretch), how loud ([gainDb]), and what audio actually backs
/// it. A track whose host samples are missing carries
/// [sufficientData] false and a [problemAr] — the manifest never
/// invents a recording to fill it.
@immutable
class SukoonMultitrackTrackV32 {
  const SukoonMultitrackTrackV32({
    required this.id,
    required this.labelAr,
    required this.role,
    required this.fileName,
    required this.offsetMs,
    required this.driftRatio,
    required this.gainDb,
    required this.pan,
    required this.startMs,
    required this.endMs,
    required this.sampleRate,
    required this.channels,
    required this.frameCount,
    required this.sufficientData,
    required this.problemAr,
  });

  final String id;
  final String labelAr;
  final SukoonMultitrackRoleV32 role;

  /// Suggested file name for the track's WAV, e.g.
  /// `guest-corrected.wav`. The host owns the destination.
  final String fileName;

  /// Shift to apply to this track's audio to land it on the
  /// reference timeline (negative = move earlier). For the guest
  /// this is the alignment correction, not a guess.
  final double offsetMs;

  /// Stretch factor from the alignment fit (1 = no drift).
  final double driftRatio;

  /// Gain in decibels, clamped to −24..+12 by the builder.
  final double gainDb;

  /// Stereo pan −1 (start side) .. +1, 0 = centre.
  final double pan;

  /// Window on the reference timeline; null end = whole track.
  final double? startMs;
  final double? endMs;

  /// Backing audio shape, from the host samples (0 when none).
  final int sampleRate;
  final int channels;
  final int frameCount;
  final bool sufficientData;
  final String? problemAr;

  double get gainLinear => math.pow(10, gainDb / 20).toDouble();

  double get durationMs => sampleRate <= 0 ? 0 : frameCount * 1000 / sampleRate;

  /// PCM16 WAV size this track exports to (44-byte header +
  /// 2 bytes per sample); 0 when there is nothing to export.
  int get wavByteCount => sufficientData ? 44 + frameCount * channels * 2 : 0;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'role': role.name,
    'fileName': fileName,
    'offsetMs': _round3(offsetMs),
    'driftRatio': driftRatio,
    'gainDb': _round3(gainDb),
    'pan': _round3(pan),
    'startMs': startMs == null ? null : _round3(startMs!),
    'endMs': endMs == null ? null : _round3(endMs!),
    'sampleRate': sampleRate,
    'channels': channels,
    'frameCount': frameCount,
    'sufficientData': sufficientData,
    'problemAr': problemAr,
  };

  factory SukoonMultitrackTrackV32.fromJson(Map<String, Object?> json) =>
      SukoonMultitrackTrackV32(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        role: SukoonMultitrackRoleV32.values.byName(json['role']! as String),
        fileName: json['fileName']! as String,
        offsetMs: (json['offsetMs']! as num).toDouble(),
        driftRatio: (json['driftRatio']! as num).toDouble(),
        gainDb: (json['gainDb']! as num).toDouble(),
        pan: (json['pan']! as num).toDouble(),
        startMs: (json['startMs'] as num?)?.toDouble(),
        endMs: (json['endMs'] as num?)?.toDouble(),
        sampleRate: (json['sampleRate']! as num).toInt(),
        channels: (json['channels']! as num).toInt(),
        frameCount: (json['frameCount']! as num).toInt(),
        sufficientData: json['sufficientData']! as bool,
        problemAr: json['problemAr'] as String?,
      );
}

/// A multitrack export manifest: every track with its offset,
/// drift and gain, ready for the host's mixer/exporter, plus
/// Arabic warnings for anything that could not be backed by
/// real host samples.
@immutable
class SukoonMultitrackManifestV32 {
  const SukoonMultitrackManifestV32({
    required this.titleAr,
    required this.tracks,
    required this.explanationAr,
    required this.warningsAr,
  });

  final String titleAr;
  final List<SukoonMultitrackTrackV32> tracks;
  final String explanationAr;
  final List<String> warningsAr;

  int get exportableTracks =>
      tracks.where((SukoonMultitrackTrackV32 t) => t.sufficientData).length;

  /// Longest track duration among exportable tracks.
  double get totalDurationMs => tracks.fold(
    0.0,
    (double m, SukoonMultitrackTrackV32 t) => math.max(m, t.durationMs),
  );

  SukoonMultitrackTrackV32? trackById(String id) {
    for (final SukoonMultitrackTrackV32 t in tracks) {
      if (t.id == id) return t;
    }
    return null;
  }

  List<String> get copyLines => <String>[
    'بيان التراكات — $titleAr',
    explanationAr,
    for (final SukoonMultitrackTrackV32 t in tracks)
      '${t.labelAr}: إزاحة ${t.offsetMs.round()} مللي ثانية، '
          'كسب ${_arabicDecimal(t.gainDb)} ديسيبل',
    ...warningsAr,
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV32(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV32Version,
    'titleAr': titleAr,
    'tracks': tracks.map((SukoonMultitrackTrackV32 t) => t.toJson()).toList(),
    'explanationAr': explanationAr,
    'warningsAr': warningsAr,
  };

  factory SukoonMultitrackManifestV32.fromJson(Map<String, Object?> json) =>
      SukoonMultitrackManifestV32(
        titleAr: json['titleAr']! as String,
        tracks: <SukoonMultitrackTrackV32>[
          for (final Object? row in json['tracks']! as List<Object?>)
            SukoonMultitrackTrackV32.fromJson(row! as Map<String, Object?>),
        ],
        explanationAr: json['explanationAr']! as String,
        warningsAr: <String>[
          for (final Object? w in json['warningsAr']! as List<Object?>)
            w! as String,
        ],
      );

  String exportJson() => jsonEncode(toJson());

  /// Sample manifest through the real builder (labelled sample
  /// data in the demo): demo alignment, no host samples, so the
  /// tracks honestly report nothing to export yet.
  factory SukoonMultitrackManifestV32.demo() =>
      const SukoonMultitrackManifestBuilderV32().build(
        alignment: SukoonLyricsAlignmentV32.demo(),
        includeSectionTracks: true,
      );
}

/// One track's WAV export outcome: v31's export result plus the
/// track it belongs to.
@immutable
class SukoonMultitrackWavExportV32 {
  const SukoonMultitrackWavExportV32({
    required this.trackId,
    required this.result,
  });

  final String trackId;
  final SukoonWavExportResult result;

  bool get sufficientData => result.sufficientData;
  Uint8List get bytes => result.bytes;
  String get fileName => result.fileName;
}

/// Builds the multitrack manifest from a lyrics alignment and
/// exports per-track PCM16 WAV bytes from host samples.
///
/// Offsets come from the fit, stated: the reference track sits
/// at 0; the guest track shifts by `−overall.offsetMs` with the
/// overall drift ratio; each optional section track shifts by
/// `−localOffsetMs` for its section window, so a chorus that
/// drifted more than the verse can be nudged on its own. Gains
/// clamp to −24..+12 dB with a warning when clamped. Section
/// WAVs slice the guest samples by the section's guest-side
/// window (`reference window + local offset`); an empty slice
/// exports nothing and says so. No samples, no audio — this
/// builder records and invents nothing.
class SukoonMultitrackManifestBuilderV32 {
  const SukoonMultitrackManifestBuilderV32({
    this.writer = const SukoonWavWriter(),
  });

  final SukoonWavWriter writer;

  static const double minGainDb = -24;
  static const double maxGainDb = 12;

  SukoonMultitrackManifestV32 build({
    required SukoonLyricsAlignmentV32 alignment,
    SukoonPcmSamples? referenceSamples,
    SukoonPcmSamples? guestSamples,
    double referenceGainDb = 0,
    double guestGainDb = -1,
    double referencePan = 0,
    double guestPan = 0,
    bool includeSectionTracks = false,
  }) {
    final List<String> warnings = <String>[];
    double clampGain(double gainDb, String labelAr) {
      final double clamped = gainDb.clamp(minGainDb, maxGainDb);
      if (clamped != gainDb) {
        warnings.add(
          'كسب «$labelAr» كان ${_arabicDecimal(gainDb)} ديسيبل '
          'واتحدد عند ${_arabicDecimal(clamped)} — الحد المسموح من '
          '${_arabicDigits(minGainDb.round())} لـ'
          '${_arabicDigits(maxGainDb.round())}.',
        );
      }
      return clamped;
    }

    SukoonMultitrackTrackV32 track({
      required String id,
      required String labelAr,
      required SukoonMultitrackRoleV32 role,
      required String fileName,
      required double offsetMs,
      required double driftRatio,
      required double gainDb,
      required double pan,
      required double? startMs,
      required double? endMs,
      required SukoonPcmSamples? samples,
      required int frameCount,
    }) {
      final String? problem = samples == null
          ? 'مفيش عينات صوت من عندك للتراك ده — البيان جاهز، '
                'والصوت نفسه على التطبيق المضيف.'
          : samples.problemAr ??
                (frameCount <= 0
                    ? 'نافذة الجزء ده فاضية في عينات الضيف، فمفيش '
                          'حاجة تتصدّر منه.'
                    : null);
      if (problem != null) warnings.add('«$labelAr»: $problem');
      return SukoonMultitrackTrackV32(
        id: id,
        labelAr: labelAr,
        role: role,
        fileName: fileName,
        offsetMs: offsetMs,
        driftRatio: driftRatio,
        gainDb: gainDb,
        pan: pan.clamp(-1.0, 1.0),
        startMs: startMs,
        endMs: endMs,
        sampleRate: samples?.sampleRate ?? 0,
        channels: samples?.channels ?? 0,
        frameCount: problem == null ? frameCount : 0,
        sufficientData: problem == null,
        problemAr: problem,
      );
    }

    final SukoonDuetAlignment overall = alignment.segmented.overall;
    final List<SukoonMultitrackTrackV32> tracks = <SukoonMultitrackTrackV32>[
      track(
        id: 'reference',
        labelAr: 'التراك الأساسي',
        role: SukoonMultitrackRoleV32.reference,
        fileName: 'reference.wav',
        offsetMs: 0,
        driftRatio: 1,
        gainDb: clampGain(referenceGainDb, 'التراك الأساسي'),
        pan: referencePan,
        startMs: 0,
        endMs: null,
        samples: referenceSamples,
        frameCount: referenceSamples?.frameCount ?? 0,
      ),
      track(
        id: 'guest',
        labelAr: 'تراك الضيف المصحح',
        role: SukoonMultitrackRoleV32.guest,
        fileName: 'guest-corrected.wav',
        offsetMs: -overall.offsetMs,
        driftRatio: overall.driftRatio,
        gainDb: clampGain(guestGainDb, 'تراك الضيف المصحح'),
        pan: guestPan,
        startMs: 0,
        endMs: null,
        samples: guestSamples,
        frameCount: guestSamples?.frameCount ?? 0,
      ),
    ];
    if (includeSectionTracks) {
      for (final SukoonDuetSegmentAlignment s in alignment.segmented.segments) {
        final int frames = guestSamples == null
            ? 0
            : _sliceFrameCount(
                guestSamples,
                s.segment.referenceStartMs + s.localOffsetMs,
                s.segment.referenceEndMs + s.localOffsetMs,
              );
        tracks.add(
          track(
            id: 'guest-${s.segment.id}',
            labelAr: 'الضيف — ${s.segment.labelAr}',
            role: SukoonMultitrackRoleV32.guestSection,
            fileName: 'guest-${s.segment.id}.wav',
            offsetMs: -s.localOffsetMs,
            driftRatio: s.alignment.driftRatio,
            gainDb: clampGain(guestGainDb, 'الضيف — ${s.segment.labelAr}'),
            pan: guestPan,
            startMs: s.segment.referenceStartMs,
            endMs: s.segment.referenceEndMs,
            samples: guestSamples,
            frameCount: frames,
          ),
        );
      }
    }
    final int exportable = tracks
        .where((SukoonMultitrackTrackV32 t) => t.sufficientData)
        .length;
    return SukoonMultitrackManifestV32(
      titleAr: alignment.parsed.title ?? 'دويتو',
      tracks: List<SukoonMultitrackTrackV32>.unmodifiable(tracks),
      explanationAr:
          'بيان ${_arabicDigits(tracks.length)} تراك: الأساسي في مكانه، '
          'والضيف مزاح ${(-overall.offsetMs).round()} مللي ثانية عشان '
          'يلحق الأساسي، بكسب ${_arabicDecimal(guestGainDb.clamp(minGainDb, maxGainDb))} '
          'ديسيبل. اللي جاهز للتصدير فعلًا '
          '${_arabicDigits(exportable)} من ${_arabicDigits(tracks.length)} '
          '— الباقي مستني عينات صوت من عندك.',
      warningsAr: List<String>.unmodifiable(warnings),
    );
  }

  int _sliceFrameCount(SukoonPcmSamples samples, double fromMs, double toMs) {
    if (samples.sampleRate <= 0) return 0;
    final int from = math.max(0, (fromMs * samples.sampleRate / 1000).round());
    final int to = math.min(
      samples.frameCount,
      (toMs * samples.sampleRate / 1000).round(),
    );
    return math.max(0, to - from);
  }

  SukoonPcmSamples _slice(
    SukoonPcmSamples samples,
    double fromMs,
    double toMs,
    double gainLinear,
  ) {
    final int from = math.max(0, (fromMs * samples.sampleRate / 1000).round());
    final int to = math.min(
      samples.frameCount,
      (toMs * samples.sampleRate / 1000).round(),
    );
    return SukoonPcmSamples(
      sampleRate: samples.sampleRate,
      channels: samples.channels,
      interleaved: <double>[
        for (int f = from; f < to; f++)
          for (int c = 0; c < samples.channels; c++)
            samples.interleaved[f * samples.channels + c] * gainLinear,
      ],
    );
  }

  SukoonPcmSamples _withGain(SukoonPcmSamples samples, double gainLinear) =>
      SukoonPcmSamples(
        sampleRate: samples.sampleRate,
        channels: samples.channels,
        interleaved: <double>[
          for (final double v in samples.interleaved) v * gainLinear,
        ],
      );

  /// Exports PCM16 WAV bytes for every track in [manifest],
  /// applying each track's gain. Reference/guest tracks use the
  /// whole host take; section tracks slice the guest take by
  /// their window. A track with no usable samples exports empty
  /// bytes with an Arabic reason — never padded fake audio.
  List<SukoonMultitrackWavExportV32> exportWavs({
    required SukoonMultitrackManifestV32 manifest,
    SukoonPcmSamples? referenceSamples,
    SukoonPcmSamples? guestSamples,
  }) {
    final List<SukoonMultitrackWavExportV32> out =
        <SukoonMultitrackWavExportV32>[];
    for (final SukoonMultitrackTrackV32 t in manifest.tracks) {
      final SukoonPcmSamples? source = switch (t.role) {
        SukoonMultitrackRoleV32.reference => referenceSamples,
        SukoonMultitrackRoleV32.guest ||
        SukoonMultitrackRoleV32.guestSection => guestSamples,
      };
      SukoonWavExportResult failure(String reasonAr) => SukoonWavExportResult(
        sufficientData: false,
        bytes: Uint8List(0),
        fileName: t.fileName,
        durationMs: 0,
        explanationAr: reasonAr,
      );
      if (source == null) {
        out.add(
          SukoonMultitrackWavExportV32(
            trackId: t.id,
            result: failure(
              t.problemAr ??
                  'مفيش عينات صوت للتراك ده — احنا ما بنسجلش '
                      'ولا بنخترع صوت.',
            ),
          ),
        );
        continue;
      }
      final SukoonPcmSamples prepared =
          t.role == SukoonMultitrackRoleV32.guestSection &&
              t.startMs != null &&
              t.endMs != null
          ? _slice(
              source,
              t.startMs! - t.offsetMs,
              t.endMs! - t.offsetMs,
              t.gainLinear,
            )
          : _withGain(source, t.gainLinear);
      final String? problem = prepared.problemAr;
      if (problem != null) {
        out.add(
          SukoonMultitrackWavExportV32(trackId: t.id, result: failure(problem)),
        );
        continue;
      }
      final Uint8List bytes = writer.writePcm16(prepared);
      out.add(
        SukoonMultitrackWavExportV32(
          trackId: t.id,
          result: SukoonWavExportResult(
            sufficientData: true,
            bytes: bytes,
            fileName: t.fileName,
            durationMs: prepared.durationMs,
            explanationAr:
                'اتجهز «${t.labelAr}» WAV من عيناتك: '
                '${_arabicDigits(prepared.frameCount)} فريم، '
                '${_arabicDigits(bytes.length)} بايت، بإزاحة '
                '${t.offsetMs.round()} مللي ثانية على الخط الأساسي. '
                'الحفظ نفسه على التطبيق المضيف.',
          ),
        ),
      );
    }
    return out;
  }
}

/// The manifest as a ledger panel: one row per track with its
/// offset, gain and whether real samples back it.
class SukoonMultitrackManifestCardV32 extends StatelessWidget {
  const SukoonMultitrackManifestCardV32({
    super.key,
    required this.manifest,
    this.onExport,
  });
  final SukoonMultitrackManifestV32 manifest;
  final VoidCallback? onExport;

  @override
  Widget build(BuildContext context) {
    final SukoonMultitrackManifestV32 m = manifest;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'بيان التراكات — ${m.titleAr}',
            titleAr:
                '${_arabicDigits(m.exportableTracks)} من '
                '${_arabicDigits(m.tracks.length)} تراك جاهز للتصدير',
            noteAr: m.explanationAr,
          ),
          for (int i = 0; i < m.tracks.length; i++)
            _LedgerRow(
              index: '0${i + 1}',
              label: m.tracks[i].labelAr,
              value: m.tracks[i].sufficientData
                  ? '${_arabicDigits(m.tracks[i].wavByteCount)} بايت'
                  : 'مستني عينات',
              note:
                  'إزاحة ${m.tracks[i].offsetMs.round()} مللي ثانية · '
                  'كسب ${_arabicDecimal(m.tracks[i].gainDb)} ديسيبل'
                  '${m.tracks[i].problemAr == null ? '' : ' · ${m.tracks[i].problemAr}'}',
              last: i == m.tracks.length - 1,
            ),
          if (onExport != null)
            _TextAction(labelAr: 'صدّر التراكات WAV', onTap: onExport!),
        ],
      ),
    );
  }
}

// ===========================================================================
// 3. Audience seat tickets + offline check-in ledger with sync merge
// ===========================================================================

/// A real seat: row and seat number, optionally in a named
/// section of the room. Row/seat are 1-based, as printed on
/// doors and tickets.
@immutable
class SukoonSeatAssignmentV32 {
  const SukoonSeatAssignmentV32({
    required this.row,
    required this.seat,
    this.sectionLabelAr,
  }) : assert(row >= 1, 'row is 1-based'),
       assert(seat >= 1, 'seat is 1-based');

  /// Validated construction for host input: throws
  /// [ArgumentError] with an Arabic reason on a bad row/seat.
  factory SukoonSeatAssignmentV32.checked({
    required int row,
    required int seat,
    String? sectionLabelAr,
  }) {
    if (row < 1 || seat < 1) {
      throw ArgumentError(
        'المقعد محتاج صف ورقم أكبر من صفر — '
        'وصلنا صف ${_arabicDigits(row)} مقعد ${_arabicDigits(seat)}.',
      );
    }
    return SukoonSeatAssignmentV32(
      row: row,
      seat: seat,
      sectionLabelAr: sectionLabelAr,
    );
  }

  final int row;
  final int seat;
  final String? sectionLabelAr;

  /// Stable key for ledgers/maps: `r3s12` (section not included;
  /// a room's seat map is one section unless the host says so).
  String get key => 'r${row}s$seat';

  String get labelAr =>
      '${sectionLabelAr == null ? '' : '$sectionLabelAr · '}'
      'صف ${_arabicDigits(row)} · مقعد ${_arabicDigits(seat)}';

  Map<String, Object?> toJson() => <String, Object?>{
    'row': row,
    'seat': seat,
    'sectionLabelAr': sectionLabelAr,
  };

  factory SukoonSeatAssignmentV32.fromJson(Map<String, Object?> json) =>
      SukoonSeatAssignmentV32.checked(
        row: (json['row']! as num).toInt(),
        seat: (json['seat']! as num).toInt(),
        sectionLabelAr: json['sectionLabelAr'] as String?,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonSeatAssignmentV32 &&
      other.row == row &&
      other.seat == seat &&
      other.sectionLabelAr == sectionLabelAr;

  @override
  int get hashCode => Object.hash(row, seat, sectionLabelAr);
}

/// Allocates seats in a rows × seats-per-row room: next free
/// seat in row-major order, a specific seat when asked, release
/// back to the pool. Deterministic — the same taken set always
/// hands out the same next seat, so two hosts rehearsing the
/// same room agree.
class SukoonSeatAllocatorV32 {
  SukoonSeatAllocatorV32({
    required this.rows,
    required this.seatsPerRow,
    this.sectionLabelAr,
    Iterable<SukoonSeatAssignmentV32> taken = const <SukoonSeatAssignmentV32>[],
  }) : _taken = <String>{for (final SukoonSeatAssignmentV32 s in taken) s.key} {
    if (rows < 1 || seatsPerRow < 1) {
      throw ArgumentError('الأوضة محتاجة صف واحد ومقعد واحد على الأقل.');
    }
  }

  final int rows;
  final int seatsPerRow;
  final String? sectionLabelAr;
  final Set<String> _taken;

  int get capacity => rows * seatsPerRow;
  int get takenCount => _taken.length;
  int get remaining => capacity - takenCount;
  bool get isFull => remaining <= 0;

  bool isTaken(SukoonSeatAssignmentV32 seat) => _taken.contains(seat.key);

  bool _inRoom(SukoonSeatAssignmentV32 seat) =>
      seat.row >= 1 &&
      seat.row <= rows &&
      seat.seat >= 1 &&
      seat.seat <= seatsPerRow;

  /// Takes a specific seat; null when it is taken or outside
  /// the room (the caller reads [isTaken]/bounds for the why).
  SukoonSeatAssignmentV32? assignSpecific(SukoonSeatAssignmentV32 seat) {
    if (!_inRoom(seat) || isTaken(seat)) return null;
    _taken.add(seat.key);
    return SukoonSeatAssignmentV32(
      row: seat.row,
      seat: seat.seat,
      sectionLabelAr: seat.sectionLabelAr ?? sectionLabelAr,
    );
  }

  /// Takes the next free seat, row-major from [preferredRow]
  /// (wrapping to the front rows after the last). Null when
  /// the room is full — a full room is reported, not overbooked.
  SukoonSeatAssignmentV32? assignNext({int preferredRow = 1}) {
    for (int offset = 0; offset < rows; offset++) {
      final int row = ((preferredRow - 1 + offset) % rows) + 1;
      for (int seat = 1; seat <= seatsPerRow; seat++) {
        final SukoonSeatAssignmentV32 candidate = SukoonSeatAssignmentV32(
          row: row,
          seat: seat,
          sectionLabelAr: sectionLabelAr,
        );
        if (!isTaken(candidate)) {
          _taken.add(candidate.key);
          return candidate;
        }
      }
    }
    return null;
  }

  /// Returns a seat to the pool; false when it was not taken.
  bool release(SukoonSeatAssignmentV32 seat) => _taken.remove(seat.key);

  List<SukoonSeatAssignmentV32> get takenSeats => <SukoonSeatAssignmentV32>[
    for (int row = 1; row <= rows; row++)
      for (int seat = 1; seat <= seatsPerRow; seat++)
        if (_taken.contains('r${row}s$seat'))
          SukoonSeatAssignmentV32(
            row: row,
            seat: seat,
            sectionLabelAr: sectionLabelAr,
          ),
  ];

  String get summaryAr =>
      'الأوضة ${_arabicDigits(rows)} صف × '
      '${_arabicDigits(seatsPerRow)} مقعد: اتاخد '
      '${_arabicDigits(takenCount)} من ${_arabicDigits(capacity)}، '
      'وفاضل ${_arabicDigits(remaining)}'
      '${isFull ? ' — الأوضة كملت، مفيش مقاعد تانية' : ''}.';

  List<String> get copyLines => <String>[
    'مقاعد الأوضة',
    summaryAr,
    'المقاعد المتاخدة: ${_arabicDigits(takenCount)}',
    'المقاعد الفاضية: ${_arabicDigits(remaining)}',
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV32(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV32Version,
    'rows': rows,
    'seatsPerRow': seatsPerRow,
    'sectionLabelAr': sectionLabelAr,
    'taken': takenSeats.map((SukoonSeatAssignmentV32 s) => s.toJson()).toList(),
  };

  factory SukoonSeatAllocatorV32.fromJson(Map<String, Object?> json) =>
      SukoonSeatAllocatorV32(
        rows: (json['rows']! as num).toInt(),
        seatsPerRow: (json['seatsPerRow']! as num).toInt(),
        sectionLabelAr: json['sectionLabelAr'] as String?,
        taken: <SukoonSeatAssignmentV32>[
          for (final Object? row in json['taken']! as List<Object?>)
            SukoonSeatAssignmentV32.fromJson(row! as Map<String, Object?>),
        ],
      );

  String exportJson() => jsonEncode(toJson());

  /// Sample room (labelled sample data in the demo): ٦ صفوف ×
  /// ١٠ مقاعد with the first row partly taken.
  factory SukoonSeatAllocatorV32.demo() => SukoonSeatAllocatorV32(
    rows: 6,
    seatsPerRow: 10,
    taken: const <SukoonSeatAssignmentV32>[
      SukoonSeatAssignmentV32(row: 1, seat: 1),
      SukoonSeatAssignmentV32(row: 1, seat: 2),
      SukoonSeatAssignmentV32(row: 2, seat: 5),
    ],
  );
}

String _b64V32(String value) =>
    base64Url.encode(utf8.encode(value)).replaceAll('=', '');

String? _unb64V32(String value) {
  try {
    final String padded = value.padRight(
      value.length + (4 - value.length % 4) % 4,
      '=',
    );
    return utf8.decode(base64Url.decode(padded));
  } on FormatException {
    return null;
  }
}

/// A silent-audience ticket with a real seat: who may listen to
/// which room, from which seat, until when. The payload carries
/// ids, row/seat, issue/expiry moments and a checksum, and
/// renders through v29's QR-H encoder so the seed mark can sit
/// in the centre.
///
/// Honest limit, same as v31: the checksum detects tampering
/// and corruption; it is not a signature and does not
/// authenticate the issuer. Anyone who can read this format can
/// mint a payload that verifies. A host that needs anti-forgery
/// must sign tickets server-side — this class is the calm front
/// door, not a lock.
@immutable
class SukoonSeatTicketV32 {
  const SukoonSeatTicketV32._({
    required this.ticketId,
    required this.roomId,
    required this.holderLabelAr,
    required this.seat,
    required this.issuedAt,
    required this.expiresAt,
    required this.nonce,
  });

  /// Issues a seat ticket. Throws [ArgumentError] (Arabic
  /// reason) when ids are empty or expiry is not after issue.
  factory SukoonSeatTicketV32.issue({
    required String ticketId,
    required String roomId,
    String holderLabelAr = 'مستمع صامت',
    required SukoonSeatAssignmentV32 seat,
    required DateTime issuedAt,
    required DateTime expiresAt,
    String nonce = '',
  }) {
    if (ticketId.trim().isEmpty || roomId.trim().isEmpty) {
      throw ArgumentError('التذكرة محتاجة رقم وأوضة — من غيرهم مفيش دخول.');
    }
    if (!expiresAt.isAfter(issuedAt)) {
      throw ArgumentError('انتهاء التذكرة لازم يبقى بعد إصدارها.');
    }
    return SukoonSeatTicketV32._(
      ticketId: ticketId,
      roomId: roomId,
      holderLabelAr: holderLabelAr,
      seat: seat,
      issuedAt: issuedAt,
      expiresAt: expiresAt,
      nonce: nonce,
    );
  }

  final String ticketId;
  final String roomId;

  /// Display only; deliberately not in the QR payload (names do
  /// not belong in a scannable string, and Arabic bytes are dear).
  final String holderLabelAr;
  final SukoonSeatAssignmentV32 seat;
  final DateTime issuedAt;
  final DateTime expiresAt;

  /// Host-supplied uniqueness (e.g. a random suffix). Carried in
  /// the payload and covered by the checksum.
  final String nonce;

  static const String payloadPrefix = 'sukoon-seat:v1';

  /// The checksum honesty note, shown wherever a ticket is.
  static const String checksumNoteAr =
      'بصمة التذكرة بتكشف أي تعديل في الرمز، بس هي مش توقيع — '
      'الحماية من التزوير على المضيف';

  /// `sukoon-seat:v1:<room>:<ticket>:<row>:<seat>:<issuedEpoch>:
  /// <expiryEpoch>:<nonce>:<checksum>` with ids base64url so any
  /// id survives. The seat is inside the checksum: editing the
  /// row/seat in the string is tampering, and verification
  /// catches it before it ever looks at expiry.
  String get payload {
    final String body =
        '$payloadPrefix:${_b64V32(roomId)}:${_b64V32(ticketId)}:'
        '${seat.row}:${seat.seat}:'
        '${issuedAt.millisecondsSinceEpoch ~/ 1000}:'
        '${expiresAt.millisecondsSinceEpoch ~/ 1000}:'
        '${_b64V32(nonce)}';
    return '$body:${sukoonTicketChecksum(body)}';
  }

  /// The payload as a v29 QR-H code (centre seed view ready).
  /// Throws [SukoonQrHTooLargeException] for oversized ids;
  /// [tryQr] returns null instead.
  SukoonQrCodeH get qr => SukoonQrCodeH.encode(payload);
  SukoonQrCodeH? get tryQr => SukoonQrCodeH.tryEncode(payload);

  bool isExpiredAt(DateTime at) => !at.isBefore(expiresAt);

  String get expiryLabelAr =>
      'تنتهي ${expiresAt.year}/${expiresAt.month}/${expiresAt.day} '
      '${sukoonArabicClockLabel(expiresAt.hour, expiresAt.minute)}';

  List<String> get copyLines => <String>[
    'تذكرة مستمع صامت — $holderLabelAr',
    'المقعد: ${seat.labelAr}',
    'الأوضة: $roomId',
    'الانتهاء: $expiryLabelAr',
    checksumNoteAr,
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV32(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV32Version,
    'ticketId': ticketId,
    'roomId': roomId,
    'holderLabelAr': holderLabelAr,
    'seat': seat.toJson(),
    'issuedAt': issuedAt.toIso8601String(),
    'expiresAt': expiresAt.toIso8601String(),
    'nonce': nonce,
    'payload': payload,
  };

  /// Restores a ticket; when the stored payload does not match
  /// the fields, the JSON was edited — a [FormatException] with
  /// an Arabic reason, never a quietly trusted ticket.
  factory SukoonSeatTicketV32.fromJson(Map<String, Object?> json) {
    final SukoonSeatTicketV32 ticket = SukoonSeatTicketV32.issue(
      ticketId: json['ticketId']! as String,
      roomId: json['roomId']! as String,
      holderLabelAr: json['holderLabelAr'] as String? ?? 'مستمع صامت',
      seat: SukoonSeatAssignmentV32.fromJson(
        json['seat']! as Map<String, Object?>,
      ),
      issuedAt: DateTime.parse(json['issuedAt']! as String),
      expiresAt: DateTime.parse(json['expiresAt']! as String),
      nonce: json['nonce'] as String? ?? '',
    );
    final Object? stored = json['payload'];
    if (stored is String && stored != ticket.payload) {
      throw const FormatException(
        'بيانات التذكرة مش مطابقة لبصمتها — اتعدّلت بعد الإصدار.',
      );
    }
    return ticket;
  }

  String exportJson() => jsonEncode(toJson());

  /// Sample ticket (labelled sample data in the demo): صف ٣
  /// مقعد ٧ in a demo room, valid through the demo evening.
  factory SukoonSeatTicketV32.demo() => SukoonSeatTicketV32.issue(
    ticketId: 'demo-ticket-7',
    roomId: 'demo-room',
    holderLabelAr: 'مستمع صامت',
    seat: const SukoonSeatAssignmentV32(row: 3, seat: 7),
    issuedAt: DateTime(2026, 12, 26, 18),
    expiresAt: DateTime(2026, 12, 26, 23),
    nonce: 'demo',
  );
}

/// Why a seat ticket verified, or did not.
enum SukoonSeatTicketStatusV32 {
  valid,
  expired,
  notYetValid,
  tampered,
  malformed,
  wrongRoom,
  wrongSeat,
}

extension SukoonSeatTicketStatusV32X on SukoonSeatTicketStatusV32 {
  String get labelAr => switch (this) {
    SukoonSeatTicketStatusV32.valid => 'تذكرة سليمة',
    SukoonSeatTicketStatusV32.expired => 'التذكرة انتهت',
    SukoonSeatTicketStatusV32.notYetValid => 'التذكرة لسه ما بدأتش',
    SukoonSeatTicketStatusV32.tampered => 'التذكرة متعدّلة',
    SukoonSeatTicketStatusV32.malformed => 'دي مش تذكرة مقعد',
    SukoonSeatTicketStatusV32.wrongRoom => 'تذكرة أوضة تانية',
    SukoonSeatTicketStatusV32.wrongSeat => 'تذكرة مقعد تاني',
  };
}

/// The outcome of verifying a scanned seat-ticket payload, with
/// the Arabic reason a door host can read out as-is.
@immutable
class SukoonSeatTicketVerificationV32 {
  const SukoonSeatTicketVerificationV32({
    required this.status,
    required this.reasonAr,
    this.ticketId,
    this.roomId,
    this.seat,
    this.issuedAt,
    this.expiresAt,
  });

  final SukoonSeatTicketStatusV32 status;
  final String reasonAr;

  /// Parsed fields, when the payload was readable enough to
  /// have them. On [SukoonSeatTicketStatusV32.tampered] these
  /// are shown for the host's log but must not be trusted.
  final String? ticketId;
  final String? roomId;
  final SukoonSeatAssignmentV32? seat;
  final DateTime? issuedAt;
  final DateTime? expiresAt;

  bool get valid => status == SukoonSeatTicketStatusV32.valid;
}

/// Verifies a scanned seat-ticket [payload] at [at] (default
/// now), optionally against the room and seat being entered.
///
/// Order matters and is stated: shape first, then checksum
/// (tamper beats expiry — an edited expiry or seat is
/// tampering, not a better ticket), then room, then seat, then
/// the validity window.
SukoonSeatTicketVerificationV32 sukoonVerifySeatTicketV32(
  String payload, {
  DateTime? at,
  String? expectedRoomId,
  SukoonSeatAssignmentV32? expectedSeat,
}) {
  final DateTime when = at ?? DateTime.now();
  const SukoonSeatTicketVerificationV32 malformed =
      SukoonSeatTicketVerificationV32(
        status: SukoonSeatTicketStatusV32.malformed,
        reasonAr:
            'الرمز ده مش تذكرة مقعد أصلًا — شكله مش شكل تذاكرنا. '
            'اطلب تذكرة جديدة من المضيف.',
      );
  final List<String> parts = payload.trim().split(':');
  // sukoon-seat : v1 : room : ticket : row : seat : issued :
  // expiry : nonce : checksum
  if (parts.length != 10 || parts[0] != 'sukoon-seat' || parts[1] != 'v1') {
    return malformed;
  }
  final String? roomId = _unb64V32(parts[2]);
  final String? ticketId = _unb64V32(parts[3]);
  final int? row = int.tryParse(parts[4]);
  final int? seatNumber = int.tryParse(parts[5]);
  final int? issuedEpoch = int.tryParse(parts[6]);
  final int? expiryEpoch = int.tryParse(parts[7]);
  final String? nonce = _unb64V32(parts[8]);
  if (roomId == null ||
      ticketId == null ||
      row == null ||
      seatNumber == null ||
      row < 1 ||
      seatNumber < 1 ||
      issuedEpoch == null ||
      expiryEpoch == null ||
      nonce == null ||
      roomId.isEmpty ||
      ticketId.isEmpty) {
    return malformed;
  }
  final SukoonSeatAssignmentV32 seat = SukoonSeatAssignmentV32(
    row: row,
    seat: seatNumber,
  );
  final DateTime issuedAt = DateTime.fromMillisecondsSinceEpoch(
    issuedEpoch * 1000,
  );
  final DateTime expiresAt = DateTime.fromMillisecondsSinceEpoch(
    expiryEpoch * 1000,
  );
  SukoonSeatTicketVerificationV32 result(
    SukoonSeatTicketStatusV32 status,
    String reasonAr,
  ) => SukoonSeatTicketVerificationV32(
    status: status,
    reasonAr: reasonAr,
    ticketId: ticketId,
    roomId: roomId,
    seat: seat,
    issuedAt: issuedAt,
    expiresAt: expiresAt,
  );
  final String body = parts.sublist(0, 9).join(':');
  if (parts[9].toLowerCase() != sukoonTicketChecksum(body)) {
    return result(
      SukoonSeatTicketStatusV32.tampered,
      'بصمة التذكرة مش مطابقة لمحتواها — يعني اتعدّلت أو اتلخبطت '
      'في النقل. ما تدخلش بيها، واطلب واحدة جديدة من المضيف.',
    );
  }
  if (expectedRoomId != null && roomId != expectedRoomId) {
    return result(
      SukoonSeatTicketStatusV32.wrongRoom,
      'التذكرة سليمة بس لأوضة تانية، مش الأوضة دي. '
      'اتأكد إنك في المكان الصح.',
    );
  }
  if (expectedSeat != null &&
      (expectedSeat.row != row || expectedSeat.seat != seatNumber)) {
    return result(
      SukoonSeatTicketStatusV32.wrongSeat,
      'التذكرة سليمة بس لمقعد تاني: ${seat.labelAr}، '
      'مش ${expectedSeat.labelAr}. روح لمقعدك المكتوب عليها.',
    );
  }
  if (when.isBefore(issuedAt)) {
    return result(
      SukoonSeatTicketStatusV32.notYetValid,
      'التذكرة لسه ما بدأتش — إصدارها '
      '${sukoonArabicClockLabel(issuedAt.hour, issuedAt.minute)}. '
      'استنى شوية وجرّب تاني.',
    );
  }
  if (!when.isBefore(expiresAt)) {
    return result(
      SukoonSeatTicketStatusV32.expired,
      'التذكرة انتهت '
      '${sukoonArabicClockLabel(expiresAt.hour, expiresAt.minute)} — '
      'اطلب تذكرة جديدة من المضيف عشان تدخل.',
    );
  }
  return result(
    SukoonSeatTicketStatusV32.valid,
    'أهلًا بيك — تذكرة سليمة، مقعدك ${seat.labelAr}. اسمع على مهلك '
    'وصفق أو ابعت بذرة لما يعجبك. تنتهي '
    '${sukoonArabicClockLabel(expiresAt.hour, expiresAt.minute)}.',
  );
}

/// A seat ticket as a ledger panel: QR-H with the seed first,
/// then seat/room/expiry rows and the honest checksum note.
class SukoonSeatTicketCardV32 extends StatelessWidget {
  const SukoonSeatTicketCardV32({
    super.key,
    required this.ticket,
    this.verification,
    this.onShare,
  });
  final SukoonSeatTicketV32 ticket;

  /// When the host already verified (door side), its verdict row.
  final SukoonSeatTicketVerificationV32? verification;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final SukoonQrCodeH? qr = ticket.tryQr;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'تذكرة مستمع صامت',
            titleAr: ticket.holderLabelAr,
            noteAr:
                'امسح الرمز عند الدخول — الاستماع صامت، والتفاعل '
                'بالتصفيق والبذور بس',
          ),
          if (qr != null)
            Center(
              child: SukoonQrSeedView(
                qr: qr,
                moduleSize: qr.size > 60 ? 3.4 : 5,
              ),
            )
          else
            Text(
              'معرفات التذكرة طويلة على رمز QR — قصّرها أو ابعتها كنص.',
              style: _body(14, FontWeight.w700, _sage),
            ),
          const SizedBox(height: 12),
          _LedgerRow(
            index: '01',
            label: 'المقعد',
            value: ticket.seat.labelAr,
            note: 'الأوضة: ${ticket.roomId}',
          ),
          _LedgerRow(
            index: '02',
            label: 'الانتهاء',
            value: ticket.expiryLabelAr,
            note: 'بعد الوقت ده الرمز ما بيدخّلش، مهما كان سليم الشكل',
          ),
          _LedgerRow(
            index: '03',
            label: verification?.status.labelAr ?? 'بصمة التذكرة',
            value: verification == null
                ? 'محسوبة على المحتوى'
                : (verification!.valid ? 'تدخل' : 'ما تدخلش'),
            note: verification?.reasonAr ?? SukoonSeatTicketV32.checksumNoteAr,
            last: onShare == null,
          ),
          if (onShare != null)
            _TextAction(labelAr: 'شارك التذكرة', onTap: onShare!),
        ],
      ),
    );
  }
}

// --- Offline check-in ledger + later sync merge ------------------------------

/// One accepted door check-in, recorded offline on one device.
/// [recordId] is device-scoped (`<deviceId>:<ticketId>` by
/// default) so two doors recording the same ticket produce
/// distinguishable records for the merge to judge.
@immutable
class SukoonCheckInRecordV32 {
  const SukoonCheckInRecordV32({
    required this.recordId,
    required this.ticketId,
    required this.roomId,
    required this.seat,
    required this.checkedInAt,
    required this.deviceId,
    this.gateLabelAr = 'الباب الرئيسي',
    this.synced = false,
  });

  final String recordId;
  final String ticketId;
  final String roomId;
  final SukoonSeatAssignmentV32 seat;
  final DateTime checkedInAt;

  /// Which door device recorded this, offline.
  final String deviceId;
  final String gateLabelAr;

  /// True once the host confirms this record reached its server.
  /// The ledger itself syncs nothing; it tracks what is pending.
  final bool synced;

  SukoonCheckInRecordV32 copyWith({bool? synced}) => SukoonCheckInRecordV32(
    recordId: recordId,
    ticketId: ticketId,
    roomId: roomId,
    seat: seat,
    checkedInAt: checkedInAt,
    deviceId: deviceId,
    gateLabelAr: gateLabelAr,
    synced: synced ?? this.synced,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'recordId': recordId,
    'ticketId': ticketId,
    'roomId': roomId,
    'seat': seat.toJson(),
    'checkedInAt': checkedInAt.toIso8601String(),
    'deviceId': deviceId,
    'gateLabelAr': gateLabelAr,
    'synced': synced,
  };

  factory SukoonCheckInRecordV32.fromJson(Map<String, Object?> json) =>
      SukoonCheckInRecordV32(
        recordId: json['recordId']! as String,
        ticketId: json['ticketId']! as String,
        roomId: json['roomId']! as String,
        seat: SukoonSeatAssignmentV32.fromJson(
          json['seat']! as Map<String, Object?>,
        ),
        checkedInAt: DateTime.parse(json['checkedInAt']! as String),
        deviceId: json['deviceId']! as String,
        gateLabelAr: json['gateLabelAr'] as String? ?? 'الباب الرئيسي',
        synced: json['synced'] as bool? ?? false,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonCheckInRecordV32 && other.recordId == recordId;

  @override
  int get hashCode => recordId.hashCode;
}

/// What one door attempt did.
enum SukoonCheckInOutcomeV32 {
  /// Verified and recorded; the seat is theirs.
  accepted,

  /// The ticket (or seat) was already checked in — first wins.
  duplicate,

  /// Verification failed (tamper/expiry/room/shape).
  rejected,
}

extension SukoonCheckInOutcomeV32X on SukoonCheckInOutcomeV32 {
  String get labelAr => switch (this) {
    SukoonCheckInOutcomeV32.accepted => 'دخل',
    SukoonCheckInOutcomeV32.duplicate => 'دخل قبل كده',
    SukoonCheckInOutcomeV32.rejected => 'ما دخلش',
  };
}

/// One door attempt, accepted or not — the ledger keeps the
/// refusals too, so a duplicate at the door is explainable
/// later instead of a mystery.
@immutable
class SukoonCheckInAttemptV32 {
  const SukoonCheckInAttemptV32({
    required this.outcome,
    required this.reasonAr,
    required this.at,
    this.ticketId,
    this.seat,
  });

  final SukoonCheckInOutcomeV32 outcome;
  final String reasonAr;
  final DateTime at;
  final String? ticketId;
  final SukoonSeatAssignmentV32? seat;

  Map<String, Object?> toJson() => <String, Object?>{
    'outcome': outcome.name,
    'reasonAr': reasonAr,
    'at': at.toIso8601String(),
    'ticketId': ticketId,
    'seat': seat?.toJson(),
  };

  factory SukoonCheckInAttemptV32.fromJson(Map<String, Object?> json) =>
      SukoonCheckInAttemptV32(
        outcome: SukoonCheckInOutcomeV32.values.byName(
          json['outcome']! as String,
        ),
        reasonAr: json['reasonAr']! as String,
        at: DateTime.parse(json['at']! as String),
        ticketId: json['ticketId'] as String?,
        seat: json['seat'] == null
            ? null
            : SukoonSeatAssignmentV32.fromJson(
                json['seat']! as Map<String, Object?>,
              ),
      );
}

/// The outcome of one check-in attempt at the door.
@immutable
class SukoonCheckInResultV32 {
  const SukoonCheckInResultV32({
    required this.outcome,
    required this.reasonAr,
    this.record,
    this.existingRecord,
    this.verification,
  });

  final SukoonCheckInOutcomeV32 outcome;
  final String reasonAr;

  /// The new record, when [outcome] is accepted.
  final SukoonCheckInRecordV32? record;

  /// The record that already held the ticket/seat, when
  /// [outcome] is duplicate — first check-in wins, and this
  /// names it.
  final SukoonCheckInRecordV32? existingRecord;

  /// The payload verification behind the decision.
  final SukoonSeatTicketVerificationV32? verification;

  bool get accepted => outcome == SukoonCheckInOutcomeV32.accepted;
}

/// One merge conflict: a record that lost to an earlier one for
/// the same ticket or the same seat, with both named in Arabic.
/// Conflicts are reported, never silently dropped.
@immutable
class SukoonCheckInConflictV32 {
  const SukoonCheckInConflictV32({
    required this.keptRecord,
    required this.rejectedRecord,
    required this.reasonAr,
  });

  final SukoonCheckInRecordV32 keptRecord;
  final SukoonCheckInRecordV32 rejectedRecord;
  final String reasonAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'keptRecord': keptRecord.toJson(),
    'rejectedRecord': rejectedRecord.toJson(),
    'reasonAr': reasonAr,
  };
}

/// The outcome of merging two doors' ledgers: the merged ledger
/// (originals unchanged), what was newly accepted from the
/// other side, and every duplicate/conflict with its reason.
@immutable
class SukoonCheckInMergeResultV32 {
  const SukoonCheckInMergeResultV32({
    required this.ledger,
    required this.acceptedRecords,
    required this.conflicts,
    required this.wrongRoomRecords,
    required this.summaryAr,
  });

  final SukoonCheckInLedgerV32 ledger;

  /// Records from the other ledger that joined the merged one.
  final List<SukoonCheckInRecordV32> acceptedRecords;

  /// Later duplicates of a ticket or seat that lost to the
  /// first check-in, each reported in Arabic.
  final List<SukoonCheckInConflictV32> conflicts;

  /// Records for a different room, set aside untouched.
  final List<SukoonCheckInRecordV32> wrongRoomRecords;
  final String summaryAr;

  int get duplicateCount => conflicts.length;

  List<String> get copyLines => <String>[
    'دمج سجلات الدخول',
    summaryAr,
    'اتقبل من الباب التاني: ${_arabicDigits(acceptedRecords.length)}',
    'تكرارات اترفضت: ${_arabicDigits(duplicateCount)}',
    for (final SukoonCheckInConflictV32 c in conflicts) c.reasonAr,
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV32(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV32Version,
    'ledger': ledger.toJson(),
    'acceptedRecords': acceptedRecords
        .map((SukoonCheckInRecordV32 r) => r.toJson())
        .toList(),
    'conflicts': conflicts
        .map((SukoonCheckInConflictV32 c) => c.toJson())
        .toList(),
    'wrongRoomRecords': wrongRoomRecords
        .map((SukoonCheckInRecordV32 r) => r.toJson())
        .toList(),
    'summaryAr': summaryAr,
  };

  String exportJson() => jsonEncode(toJson());
}

/// An offline door ledger for one room: verifies seat tickets
/// with no network, records first check-ins, refuses duplicates
/// with Arabic reasons, and merges with another door's ledger
/// when the devices meet again.
///
/// Conflict rules (stated, tested): records are judged in
/// check-in time order, ties broken by device id then record
/// id, so every device merging the same records reaches the
/// same result. The first record for a ticket wins; the first
/// record for a seat wins; later ones become reported
/// conflicts. Records for another room are set aside, never
/// merged in. A kept record counts as synced if any copy of it
/// was synced. [merge] is pure — neither original changes;
/// [absorb] applies a merge to this ledger.
class SukoonCheckInLedgerV32 {
  SukoonCheckInLedgerV32({
    required this.roomId,
    required this.deviceId,
    this.capacity,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final String roomId;

  /// This door device's id, stamped on records it makes.
  final String deviceId;

  /// Room capacity for occupancy, when the host knows it.
  final int? capacity;
  final DateTime Function() _clock;

  final List<SukoonCheckInRecordV32> _records = <SukoonCheckInRecordV32>[];
  final List<SukoonCheckInAttemptV32> _attempts = <SukoonCheckInAttemptV32>[];

  List<SukoonCheckInRecordV32> get records =>
      List<SukoonCheckInRecordV32>.unmodifiable(_records);
  List<SukoonCheckInAttemptV32> get attempts =>
      List<SukoonCheckInAttemptV32>.unmodifiable(_attempts);

  int get checkedInCount => _records.length;
  int get duplicateAttempts => _attempts
      .where(
        (SukoonCheckInAttemptV32 a) =>
            a.outcome == SukoonCheckInOutcomeV32.duplicate,
      )
      .length;
  int get rejectedAttempts => _attempts
      .where(
        (SukoonCheckInAttemptV32 a) =>
            a.outcome == SukoonCheckInOutcomeV32.rejected,
      )
      .length;

  /// Records still waiting for the host to sync them.
  List<SukoonCheckInRecordV32> get pendingSyncRecords =>
      _records.where((SukoonCheckInRecordV32 r) => !r.synced).toList();

  /// Checked-in fraction of [capacity]; null when unknown.
  double? get occupancyFraction => capacity == null || capacity! <= 0
      ? null
      : (checkedInCount / capacity!).clamp(0.0, 1.0);

  SukoonCheckInRecordV32? recordForTicket(String ticketId) {
    for (final SukoonCheckInRecordV32 r in _records) {
      if (r.ticketId == ticketId) return r;
    }
    return null;
  }

  SukoonCheckInRecordV32? recordForSeat(SukoonSeatAssignmentV32 seat) {
    for (final SukoonCheckInRecordV32 r in _records) {
      if (r.seat.row == seat.row && r.seat.seat == seat.seat) return r;
    }
    return null;
  }

  bool isCheckedIn(String ticketId) => recordForTicket(ticketId) != null;

  /// Checks a scanned [payload] in at this door, offline.
  /// Verification failures and duplicates are recorded as
  /// attempts with their Arabic reasons; only a first, valid
  /// check-in becomes a record.
  SukoonCheckInResultV32 checkIn(
    String payload, {
    DateTime? at,
    String gateLabelAr = 'الباب الرئيسي',
  }) {
    final DateTime when = at ?? _clock();
    final SukoonSeatTicketVerificationV32 verification =
        sukoonVerifySeatTicketV32(payload, at: when, expectedRoomId: roomId);
    SukoonCheckInResultV32 finish(SukoonCheckInResultV32 result) {
      _attempts.add(
        SukoonCheckInAttemptV32(
          outcome: result.outcome,
          reasonAr: result.reasonAr,
          at: when,
          ticketId: verification.ticketId,
          seat: verification.seat,
        ),
      );
      return result;
    }

    if (!verification.valid) {
      return finish(
        SukoonCheckInResultV32(
          outcome: SukoonCheckInOutcomeV32.rejected,
          reasonAr: verification.reasonAr,
          verification: verification,
        ),
      );
    }
    final String ticketId = verification.ticketId!;
    final SukoonSeatAssignmentV32 seat = verification.seat!;
    final SukoonCheckInRecordV32? sameTicket = recordForTicket(ticketId);
    if (sameTicket != null) {
      return finish(
        SukoonCheckInResultV32(
          outcome: SukoonCheckInOutcomeV32.duplicate,
          reasonAr:
              'التذكرة دي دخلت قبل كده من ${sameTicket.gateLabelAr} '
              'الساعة ${sukoonArabicClockLabel(sameTicket.checkedInAt.hour, sameTicket.checkedInAt.minute)} '
              'والمقعد ${sameTicket.seat.labelAr} — أول دخول هو اللي '
              'بيتحسب، والتكرار ما بيدخّلش تاني.',
          existingRecord: sameTicket,
          verification: verification,
        ),
      );
    }
    final SukoonCheckInRecordV32? sameSeat = recordForSeat(seat);
    if (sameSeat != null) {
      return finish(
        SukoonCheckInResultV32(
          outcome: SukoonCheckInOutcomeV32.duplicate,
          reasonAr:
              'المقعد ${seat.labelAr} دخله حد قبل كده من '
              '${sameSeat.gateLabelAr} الساعة '
              '${sukoonArabicClockLabel(sameSeat.checkedInAt.hour, sameSeat.checkedInAt.minute)} '
              '— أول دخول للمقعد هو اللي بيتحسب. راجع المضيف لو '
              'المقعد ده بتاعك فعلًا.',
          existingRecord: sameSeat,
          verification: verification,
        ),
      );
    }
    final SukoonCheckInRecordV32 record = SukoonCheckInRecordV32(
      recordId: '$deviceId:$ticketId',
      ticketId: ticketId,
      roomId: roomId,
      seat: seat,
      checkedInAt: when,
      deviceId: deviceId,
      gateLabelAr: gateLabelAr,
    );
    _records.add(record);
    return finish(
      SukoonCheckInResultV32(
        outcome: SukoonCheckInOutcomeV32.accepted,
        reasonAr:
            'دخلت — مقعدك ${seat.labelAr}. اتسجل دخولك على الجهاز ده '
            'وهيتزامن لما النت يرجع.',
        record: record,
        verification: verification,
      ),
    );
  }

  /// Checks a known [ticket] in through its payload, so the
  /// same verification path judges it.
  SukoonCheckInResultV32 checkInTicket(
    SukoonSeatTicketV32 ticket, {
    DateTime? at,
    String gateLabelAr = 'الباب الرئيسي',
  }) => checkIn(ticket.payload, at: at, gateLabelAr: gateLabelAr);

  /// Marks records synced (host confirmed upload). Unknown ids
  /// are ignored; returns how many actually flipped.
  int markSynced(Iterable<String> recordIds) {
    final Set<String> ids = recordIds.toSet();
    int flipped = 0;
    for (int i = 0; i < _records.length; i++) {
      if (ids.contains(_records[i].recordId) && !_records[i].synced) {
        _records[i] = _records[i].copyWith(synced: true);
        flipped++;
      }
    }
    return flipped;
  }

  static int _recordOrder(SukoonCheckInRecordV32 a, SukoonCheckInRecordV32 b) {
    final int byTime = a.checkedInAt.compareTo(b.checkedInAt);
    if (byTime != 0) return byTime;
    final int byDevice = a.deviceId.compareTo(b.deviceId);
    if (byDevice != 0) return byDevice;
    return a.recordId.compareTo(b.recordId);
  }

  /// Merges [other] into a new ledger under the stated conflict
  /// rules. Pure: neither this nor [other] changes. Attempts
  /// from both doors carry over, in time order.
  SukoonCheckInMergeResultV32 merge(SukoonCheckInLedgerV32 other) {
    final List<SukoonCheckInRecordV32> candidates = <SukoonCheckInRecordV32>[
      ..._records,
      ...other._records,
    ]..sort(_recordOrder);
    final Map<String, SukoonCheckInRecordV32> byTicket =
        <String, SukoonCheckInRecordV32>{};
    final Map<String, SukoonCheckInRecordV32> bySeat =
        <String, SukoonCheckInRecordV32>{};
    final List<SukoonCheckInRecordV32> kept = <SukoonCheckInRecordV32>[];
    final List<SukoonCheckInConflictV32> conflicts =
        <SukoonCheckInConflictV32>[];
    final List<SukoonCheckInRecordV32> wrongRoom = <SukoonCheckInRecordV32>[];
    final Set<String> ownRecordIds = <String>{
      for (final SukoonCheckInRecordV32 r in _records) r.recordId,
    };
    for (final SukoonCheckInRecordV32 record in candidates) {
      if (record.roomId != roomId) {
        wrongRoom.add(record);
        continue;
      }
      final SukoonCheckInRecordV32? ticketWinner = byTicket[record.ticketId];
      if (ticketWinner != null) {
        if (ticketWinner.recordId == record.recordId) {
          // Same record seen on both devices: keep one copy,
          // synced if either copy was.
          final int i = kept.indexWhere(
            (SukoonCheckInRecordV32 r) => r.recordId == record.recordId,
          );
          if (i >= 0 && record.synced && !kept[i].synced) {
            kept[i] = kept[i].copyWith(synced: true);
            byTicket[record.ticketId] = kept[i];
            bySeat[record.seat.key] = kept[i];
          }
          continue;
        }
        conflicts.add(
          SukoonCheckInConflictV32(
            keptRecord: ticketWinner,
            rejectedRecord: record,
            reasonAr:
                'تكرار تذكرة: دخلت أول مرة من ${ticketWinner.gateLabelAr} '
                '(${ticketWinner.deviceId}) الساعة '
                '${sukoonArabicClockLabel(ticketWinner.checkedInAt.hour, ticketWinner.checkedInAt.minute)}، '
                'والدخول التاني من ${record.gateLabelAr} '
                '(${record.deviceId}) الساعة '
                '${sukoonArabicClockLabel(record.checkedInAt.hour, record.checkedInAt.minute)} '
                'اترفض — أول دخول بيكسب.',
          ),
        );
        continue;
      }
      final SukoonCheckInRecordV32? seatWinner = bySeat[record.seat.key];
      if (seatWinner != null) {
        conflicts.add(
          SukoonCheckInConflictV32(
            keptRecord: seatWinner,
            rejectedRecord: record,
            reasonAr:
                'تكرار مقعد ${record.seat.labelAr}: دخله أول مرة '
                'بتذكرة تانية من ${seatWinner.gateLabelAr} '
                '(${seatWinner.deviceId}) الساعة '
                '${sukoonArabicClockLabel(seatWinner.checkedInAt.hour, seatWinner.checkedInAt.minute)}، '
                'ودخول ${record.gateLabelAr} (${record.deviceId}) '
                'الساعة ${sukoonArabicClockLabel(record.checkedInAt.hour, record.checkedInAt.minute)} '
                'اترفض — أول دخول للمقعد بيكسب.',
          ),
        );
        continue;
      }
      byTicket[record.ticketId] = record;
      bySeat[record.seat.key] = record;
      kept.add(record);
    }
    kept.sort(_recordOrder);
    final SukoonCheckInLedgerV32 merged = SukoonCheckInLedgerV32(
      roomId: roomId,
      deviceId: deviceId,
      capacity: capacity,
      clock: _clock,
    );
    merged._records.addAll(kept);
    merged._attempts.addAll(
      <SukoonCheckInAttemptV32>[..._attempts, ...other._attempts]..sort(
        (SukoonCheckInAttemptV32 a, SukoonCheckInAttemptV32 b) =>
            a.at.compareTo(b.at),
      ),
    );
    final List<SukoonCheckInRecordV32> accepted = kept
        .where((SukoonCheckInRecordV32 r) => !ownRecordIds.contains(r.recordId))
        .toList();
    final String summary =
        'اتدمج سجل ${other.deviceId} في سجل $deviceId: '
        'اتقبل ${_arabicDigits(accepted.length)} دخول جديد، '
        'واترفض ${_arabicDigits(conflicts.length)} تكرار (أول دخول '
        'بيكسب)، '
        '${wrongRoom.isEmpty ? 'ومفيش سجلات لأوض تانية' : 'واتساب ${_arabicDigits(wrongRoom.length)} سجل لأوضة تانية بره الدمج'}. '
        'اللي دخلوا دلوقتي ${_arabicDigits(kept.length)}'
        '${capacity == null ? '' : ' من ${_arabicDigits(capacity!)} مقعد'}.';
    return SukoonCheckInMergeResultV32(
      ledger: merged,
      acceptedRecords: List<SukoonCheckInRecordV32>.unmodifiable(accepted),
      conflicts: List<SukoonCheckInConflictV32>.unmodifiable(conflicts),
      wrongRoomRecords: List<SukoonCheckInRecordV32>.unmodifiable(wrongRoom),
      summaryAr: summary,
    );
  }

  /// Applies [merge] to this ledger and returns its result —
  /// the later-sync moment when two doors meet again.
  SukoonCheckInMergeResultV32 absorb(SukoonCheckInLedgerV32 other) {
    final SukoonCheckInMergeResultV32 result = merge(other);
    _records
      ..clear()
      ..addAll(result.ledger._records);
    _attempts
      ..clear()
      ..addAll(result.ledger._attempts);
    return result;
  }

  String get summaryAr =>
      'دخل ${_arabicDigits(checkedInCount)}'
      '${capacity == null ? '' : ' من ${_arabicDigits(capacity!)}'}، '
      'واترفض ${_arabicDigits(duplicateAttempts)} تكرار و'
      '${_arabicDigits(rejectedAttempts)} تذكرة مش سليمة، '
      'ومستني مزامنة ${_arabicDigits(pendingSyncRecords.length)} سجل.';

  List<String> get copyLines => <String>[
    'سجل دخول الأوضة — $roomId',
    summaryAr,
    'اللي دخلوا: ${_arabicDigits(checkedInCount)}',
    'تكرارات اترفضت: ${_arabicDigits(duplicateAttempts)}',
    'مستني مزامنة: ${_arabicDigits(pendingSyncRecords.length)} سجل',
    SukoonSeatTicketV32.checksumNoteAr,
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV32(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV32Version,
    'roomId': roomId,
    'deviceId': deviceId,
    'capacity': capacity,
    'records': _records.map((SukoonCheckInRecordV32 r) => r.toJson()).toList(),
    'attempts': _attempts
        .map((SukoonCheckInAttemptV32 a) => a.toJson())
        .toList(),
  };

  factory SukoonCheckInLedgerV32.fromJson(
    Map<String, Object?> json, {
    DateTime Function()? clock,
  }) {
    final SukoonCheckInLedgerV32 ledger = SukoonCheckInLedgerV32(
      roomId: json['roomId']! as String,
      deviceId: json['deviceId']! as String,
      capacity: (json['capacity'] as num?)?.toInt(),
      clock: clock,
    );
    ledger._records.addAll(<SukoonCheckInRecordV32>[
      for (final Object? row in json['records']! as List<Object?>)
        SukoonCheckInRecordV32.fromJson(row! as Map<String, Object?>),
    ]);
    ledger._attempts.addAll(<SukoonCheckInAttemptV32>[
      for (final Object? row in json['attempts']! as List<Object?>)
        SukoonCheckInAttemptV32.fromJson(row! as Map<String, Object?>),
    ]);
    return ledger;
  }

  String exportJson() => jsonEncode(toJson());

  static SukoonCheckInLedgerV32 decode(
    String encoded, {
    DateTime Function()? clock,
  }) => SukoonCheckInLedgerV32.fromJson(
    jsonDecode(encoded) as Map<String, Object?>,
    clock: clock,
  );

  /// Sample ledger through the real check-in path (labelled
  /// sample data in the demo): the demo ticket checked in, then
  /// the same ticket refused as a duplicate.
  factory SukoonCheckInLedgerV32.demo() {
    final SukoonCheckInLedgerV32 ledger = SukoonCheckInLedgerV32(
      roomId: 'demo-room',
      deviceId: 'door-a',
      capacity: 60,
    );
    final SukoonSeatTicketV32 ticket = SukoonSeatTicketV32.demo();
    ledger.checkInTicket(ticket, at: DateTime(2026, 12, 26, 19, 5));
    ledger.checkInTicket(ticket, at: DateTime(2026, 12, 26, 19, 20));
    return ledger;
  }

  /// Sample merge (labelled sample data in the demo): a second
  /// door checked the same demo ticket in later, offline; the
  /// merge keeps the first and reports the duplicate in Arabic.
  static SukoonCheckInMergeResultV32 demoMerge() {
    final SukoonCheckInLedgerV32 doorB = SukoonCheckInLedgerV32(
      roomId: 'demo-room',
      deviceId: 'door-b',
      capacity: 60,
    );
    doorB.checkInTicket(
      SukoonSeatTicketV32.demo(),
      at: DateTime(2026, 12, 26, 19, 12),
      gateLabelAr: 'الباب الجانبي',
    );
    return SukoonCheckInLedgerV32.demo().merge(doorB);
  }
}

/// The door ledger as a panel: who is in, what was refused, what
/// still waits to sync, and the most recent records.
class SukoonCheckInLedgerCardV32 extends StatelessWidget {
  const SukoonCheckInLedgerCardV32({
    super.key,
    required this.ledger,
    this.mergeResult,
    this.maxRecordsShown = 4,
  });
  final SukoonCheckInLedgerV32 ledger;

  /// When a sync merge just happened, its summary row.
  final SukoonCheckInMergeResultV32? mergeResult;
  final int maxRecordsShown;

  @override
  Widget build(BuildContext context) {
    final SukoonCheckInLedgerV32 l = ledger;
    final List<SukoonCheckInRecordV32> shown = l.records
        .take(maxRecordsShown)
        .toList();
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'سجل دخول الأوضة — ${l.roomId}',
            titleAr:
                'دخل ${_arabicDigits(l.checkedInCount)}'
                '${l.capacity == null ? '' : ' من ${_arabicDigits(l.capacity!)}'}',
            noteAr: mergeResult?.summaryAr ?? l.summaryAr,
          ),
          if (l.occupancyFraction != null) ...<Widget>[
            _Meter(fraction: l.occupancyFraction!),
            const SizedBox(height: 4),
          ],
          _LedgerRow(
            index: '01',
            label: 'تكرارات اترفضت',
            value: _arabicDigits(l.duplicateAttempts),
            note: 'أول دخول بيكسب، والتكرار بيترفض ويتسجل',
          ),
          _LedgerRow(
            index: '02',
            label: 'مستني مزامنة',
            value: '${_arabicDigits(l.pendingSyncRecords.length)} سجل',
            note: 'اتسجل على الجهاز ده وهيتزامن لما النت يرجع',
            last: shown.isEmpty,
          ),
          for (int i = 0; i < shown.length; i++)
            _LedgerRow(
              index: '0${i + 3}',
              label: shown[i].seat.labelAr,
              value: sukoonArabicClockLabel(
                shown[i].checkedInAt.hour,
                shown[i].checkedInAt.minute,
              ),
              note:
                  '${shown[i].gateLabelAr} · '
                  '${shown[i].synced ? 'اتزامن' : 'لسه ما اتزامنش'}',
              last: i == shown.length - 1,
            ),
        ],
      ),
    );
  }
}
