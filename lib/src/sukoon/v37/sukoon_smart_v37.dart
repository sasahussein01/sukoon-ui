// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v37 (smart) — the three v36 engines stop standing
/// alone and start acting together, under the same honesty rules:
///
///  * [SukoonMorningVoiceIslandPlannerV37] links the v36 learned
///    voice window to a LIVE island: one plan object carries the
///    window, the island pill's show/hide minutes, the voice
///    disposition and the voice-summary script built from the
///    very same host items the island shows — so what the pill
///    displays and what the voice says can never drift apart.
///    The plan starts unapplied; dispatching an unapplied plan
///    is refused whole and the adapter hears nothing. Quiet
///    hours are never broken: a voice minute inside quiet is
///    deferred to quiet's end, or cancelled for that morning
///    when quiet would push it past the latest minute or across
///    midnight — either outcome declared in Arabic, in the plan
///    and again at dispatch. [SukoonMorningVoiceIslandPlanV37
///    .liveStateAt] answers "what should the island be doing at
///    this minute?" from the same plan, re-checking quiet hours
///    as they stand NOW, so a quiet change after planning still
///    cannot be spoken through. Urgent always passes: it
///    consults no plan, no window and no quiet hours.
///  * [SukoonGroupKaraokeRoleDistributorV37] turns a v36
///    multi-singer alignment into automatic group roles: every
///    group line gets a lead singer by fair rotation (least
///    lead load first — words, then milliseconds, then longest
///    since they last led), chorus lines are unison with a
///    rotating lead, and a harmony singer is chosen the same
///    fair way among the others. A singer the host marked
///    unavailable is never assigned and the exclusion is
///    declared. Each singer exports their own synced lyrics —
///    LRC-style, JSON or text — with role cues and word timings
///    taken from their own alignment where they have one, and
///    labelled line-span estimates where they do not. A
///    fairness report states every singer's share in per-mille.
///  * [SukoonCollectiveConsentPricingV37] makes dynamic pricing
///    a collective decision: the declared bounds AND a declared
///    consent threshold (per-mille of a declared audience
///    roster) are published up front as the first audit entry.
///    Until live consent reaches the threshold, EVERYONE pays
///    the declared base — consenters included — and the quote
///    says why. Once the threshold is met, consenters move by
///    the stated integer rule, stepped, then clamped LAST to
///    their effective cap; non-consenters still pay exactly
///    the base. If revocations or expiries drop consent below
///    the threshold, dynamic pricing switches off again for
///    later quotes (past quotes are never rewritten) and the
///    flip is audited. [SukoonCollectiveConsentPricingV37
///    .fairnessReport] gives the audience an anonymised report
///    — price distribution, spread, consent coverage, threshold
///    status, an integer Gini per-mille — with no member ids,
///    while the operator audit export keeps the full ledger.
///
/// Honest limits, stated where they bite: this library speaks
/// nothing, records nothing, shows no island and captures no
/// consent — host adapters do, and the bundled mocks declare
/// that they simulated. A learned window is a weighted summary
/// of past reactions, not knowledge of the user. Alignment
/// matches numbers to words; role distribution trusts the
/// host's lines and availability. Consent here is only as real
/// as the host's capture; publishing bounds, threshold, rule
/// and every move makes pricing auditable, not automatically
/// fair — the fairness report shows the numbers so the audience
/// can judge. Money is integer piastres, times integer
/// minutes/milliseconds, shares/confidence integer per-mille.
///
/// Pure Dart: `dart:convert` plus the v36 smart engines this
/// file links together. No Flutter, no packages, no timers, no
/// network, no file-system reads — every clock is passed in.
library;

import 'dart:convert';

import '../v36/sukoon_smart_v36.dart';

/// Version stamp for v37 smart artifacts.
const String sukoonSmartV37Version = '37.0.0';

// Shared integer/Arabic helpers (file-local, v27–v36 voice) ---------------

int _clampInt(int v, int lo, int hi) => v < lo ? lo : (v > hi ? hi : v);

int _minuteOfDay(int minute) => ((minute % 1440) + 1440) % 1440;

/// Signed division rounded half away from zero, integer math only.
int _roundDiv(int numerator, int denominator) {
  assert(denominator > 0);
  if (numerator >= 0) return (numerator + denominator ~/ 2) ~/ denominator;
  return -((-numerator + denominator ~/ 2) ~/ denominator);
}

String _arabicDigits(int v) {
  final String sign = v < 0 ? '−' : '';
  return '$sign${v.abs().toString().split('').map((String d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d)]).join()}';
}

/// Minute-of-day as an Arabic clock label: 465 → «٧:٤٥».
String _clockLabel(int minuteOfDay) {
  final int m = _minuteOfDay(minuteOfDay);
  final int h = m ~/ 60;
  final int min = m % 60;
  return '${_arabicDigits(h)}:${_arabicDigits(min).padLeft(2, '٠')}';
}

/// Per-mille as an Arabic percent: 850 → «٨٥٪».
String _percentLabel(int permille) => '${_arabicDigits((permille + 5) ~/ 10)}٪';

/// Piastres as Arabic pounds/piastres: 12345 → «١٢٣ جنيه و٤٥ قرش».
String _piastresLabel(int piastres) {
  final int pounds = piastres ~/ 100;
  final int rest = piastres % 100;
  if (pounds == 0) return '${_arabicDigits(rest)} قرش';
  if (rest == 0) return '${_arabicDigits(pounds)} جنيه';
  return '${_arabicDigits(pounds)} جنيه و${_arabicDigits(rest)} قرش';
}

/// Milliseconds as an LRC timestamp: 75400 → `[01:15.400]`.
/// Machine format; digits stay Latin and fixed-width.
String _lrcTimestamp(int ms) {
  final int clamped = ms < 0 ? 0 : ms;
  final int minutes = clamped ~/ 60000;
  final int seconds = (clamped % 60000) ~/ 1000;
  final int millis = clamped % 1000;
  return '[${minutes.toString().padLeft(2, '0')}:'
      '${seconds.toString().padLeft(2, '0')}.'
      '${millis.toString().padLeft(3, '0')}]';
}

String _escapeTextField(String s) =>
    s.replaceAll('|', '/').replaceAll('\n', ' ').replaceAll('\r', ' ');

void _checkId(String id, String whatAr) {
  if (id.trim().isEmpty || id.contains('|') || id.contains('\n')) {
    throw ArgumentError(
      'معرّف $whatAr لازم يبقى غير فاضي ومن غير «|» أو سطر جديد '
      'عشان السجلات والتصديرات تفضل قابلة للقراءة.',
    );
  }
}

// ===========================================================================
// 1) Morning voice window linked to a live island, one plan for both
// ===========================================================================

/// One item of the morning summary, as the host states it. The
/// SAME item feeds the island pill ([islandLabelAr], short) and
/// the voice script ([voiceTextAr], spoken) — one source, so the
/// pill and the voice cannot tell different stories. This
/// library invents no items and no words.
class SukoonMorningSummaryItemV37 {
  const SukoonMorningSummaryItemV37({
    required this.itemId,
    required this.islandLabelAr,
    required this.voiceTextAr,
    this.urgent = false,
  });

  final String itemId;

  /// Short label for the island pill.
  final String islandLabelAr;

  /// The sentence the host wants spoken for this item.
  final String voiceTextAr;

  /// Urgent items never wait for the window, the pill or quiet
  /// hours; they are counted in the plan so the bypass is
  /// visible, and dispatched through the urgent path only.
  final bool urgent;

  bool get isWellFormed =>
      itemId.trim().isNotEmpty &&
      islandLabelAr.trim().isNotEmpty &&
      voiceTextAr.trim().isNotEmpty;

  Map<String, Object?> toJson() => <String, Object?>{
    'itemId': itemId,
    'islandLabelAr': islandLabelAr,
    'voiceTextAr': voiceTextAr,
    'urgent': urgent,
  };
}

/// What happens to the morning voice summary in the plan.
enum SukoonMorningVoiceDispositionV37 {
  /// Speaks at its minute, inside the window's free segment and
  /// outside quiet hours.
  scheduled,

  /// Its minute fell in quiet hours; deferred to quiet's end,
  /// still that morning and not past the latest minute.
  deferredByQuiet,

  /// Quiet would have pushed it past the latest minute or
  /// across midnight; cancelled for that morning, declared —
  /// the island still shows the written summary silently.
  cancelledByQuiet,

  /// Voice switched off in the plan; the island still shows.
  disabled,

  /// Nothing to say: every item was urgent (already delivered
  /// through the urgent path) or the host gave no items.
  nothingToSay,
}

extension SukoonMorningVoiceDispositionV37X
    on SukoonMorningVoiceDispositionV37 {
  String get labelAr => switch (this) {
    SukoonMorningVoiceDispositionV37.scheduled => 'الصوت في وقته',
    SukoonMorningVoiceDispositionV37.deferredByQuiet =>
      'الصوت اتأجل لنهاية الهدوء',
    SukoonMorningVoiceDispositionV37.cancelledByQuiet =>
      'الصوت اتلغى النهاردة عشان الهدوء',
    SukoonMorningVoiceDispositionV37.disabled => 'الصوت مقفول',
    SukoonMorningVoiceDispositionV37.nothingToSay => 'مفيش ملخص صوتي النهاردة',
  };

  bool get willSpeak =>
      this == SukoonMorningVoiceDispositionV37.scheduled ||
      this == SukoonMorningVoiceDispositionV37.deferredByQuiet;
}

/// The live island's state at one minute, read off the same plan
/// that holds the voice slot.
enum SukoonLiveIslandStateV37 {
  /// Island switched off in the plan.
  disabled,

  /// Before the pill is due.
  waiting,

  /// Pill showing the summary silently (visual, even in quiet).
  showing,

  /// Summary landed, voice held by quiet hours, pill still up
  /// saying so — the deferral is visible, not silent.
  quietHold,

  /// The voice minute is now (the host's TTS does the speaking).
  voiceDue,

  /// Voice cancelled by quiet; pill shows the written summary
  /// only, and says the voice was cancelled.
  voiceCancelled,

  /// Pill hidden and voice done/cancelled/off: morning over.
  done,
}

extension SukoonLiveIslandStateV37X on SukoonLiveIslandStateV37 {
  String get labelAr => switch (this) {
    SukoonLiveIslandStateV37.disabled => 'الجزيرة مقفولة',
    SukoonLiveIslandStateV37.waiting => 'لسه بدري على الملخص',
    SukoonLiveIslandStateV37.showing => 'حبة الجزيرة ظاهرة',
    SukoonLiveIslandStateV37.quietHold => 'الصوت مستني نهاية الهدوء',
    SukoonLiveIslandStateV37.voiceDue => 'وقت الملخص بالصوت',
    SukoonLiveIslandStateV37.voiceCancelled => 'الصوت اتلغى والملخص مكتوب بس',
    SukoonLiveIslandStateV37.done => 'ملخص الصبح خلص',
  };
}

/// The live island reading at one minute: state, what the pill
/// shows, how far through the island's life we are (per-mille),
/// when it next changes, and the Arabic why — all derived from
/// the one plan, with quiet hours re-checked as they stand now.
class SukoonLiveIslandReadingV37 {
  const SukoonLiveIslandReadingV37({
    required this.state,
    required this.atMinuteOfDay,
    required this.pillLabelAr,
    required this.progressPermille,
    required this.nextTransitionMinuteOfDay,
    required this.voiceMinuteOfDay,
    required this.voiceDisposition,
    required this.quietViolated,
    required this.explanationAr,
  });

  final SukoonLiveIslandStateV37 state;
  final int atMinuteOfDay;

  /// What the pill displays now; null when it is not showing.
  final String? pillLabelAr;

  /// 0 before the pill shows, 1000 once the morning is done,
  /// linear in between — integer per-mille of the island span.
  final int progressPermille;

  /// Next minute at which [state] changes; null when done or
  /// disabled. A host timer can sleep until then.
  final int? nextTransitionMinuteOfDay;

  /// The voice minute as it stands NOW (after re-checking
  /// current quiet hours); null when cancelled/off/nothing.
  final int? voiceMinuteOfDay;
  final SukoonMorningVoiceDispositionV37 voiceDisposition;

  /// Always false for planned voice. Only the urgent path —
  /// which never goes through this reading — may bypass quiet.
  final bool quietViolated;
  final String explanationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV37Version,
    'state': state.name,
    'atMinuteOfDay': atMinuteOfDay,
    'pillLabelAr': pillLabelAr,
    'progressPermille': progressPermille,
    'nextTransitionMinuteOfDay': nextTransitionMinuteOfDay,
    'voiceMinuteOfDay': voiceMinuteOfDay,
    'voiceDisposition': voiceDisposition.name,
    'quietViolated': quietViolated,
    'explanationAr': explanationAr,
  };
}

/// What applying (or refusing to apply) a plan did.
class SukoonMorningPlanApplyResultV37 {
  const SukoonMorningPlanApplyResultV37({
    required this.success,
    required this.applied,
    required this.reasonAr,
  });

  final bool success;

  /// The plan's applied state after the call.
  final bool applied;
  final String reasonAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV37Version,
    'success': success,
    'applied': applied,
    'reasonAr': reasonAr,
  };
}

/// ONE plan for one morning: the learned voice window, the live
/// island pill and the voice summary, built together so they
/// cannot disagree.
///
/// The plan starts unapplied; only the user's explicit
/// [applyByUser] flips it, and even then the plan performs
/// nothing by itself — a host adapter acts on it, or not.
/// Building, reading or exporting applies, schedules and speaks
/// nothing. [liveStateAt] is the live link: at any minute it
/// reads the island state, pill label, progress and next
/// transition off this same plan, re-checking quiet hours as
/// they stand at that moment.
class SukoonMorningVoiceIslandPlanV37 {
  SukoonMorningVoiceIslandPlanV37({
    required this.dayIndex,
    required this.channelLabelAr,
    required this.window,
    required this.windowApplied,
    required this.quietHours,
    required this.desiredMinuteOfDay,
    required this.summaryMinuteOfDay,
    required this.islandShowMinuteOfDay,
    required this.islandHideMinuteOfDay,
    required this.islandDelayedByQuiet,
    required this.voiceMinuteOfDay,
    required this.voiceDisposition,
    required this.voiceScriptAr,
    required this.items,
    required this.voiceEnabled,
    required this.islandEnabled,
    required this.latestVoiceMinuteOfDay,
    required this.voiceHoldMinutes,
    required this.explanationAr,
  });

  /// Host day counter for this morning (any epoch).
  final int dayIndex;
  final String channelLabelAr;

  /// The v36 learned window this plan was built from.
  final SukoonLearnedVoiceWindowV36 window;

  /// True when confidence was high enough for the window to
  /// move the desired minute; false means it was only shown.
  final bool windowApplied;
  final SukoonQuietHoursV36 quietHours;

  /// What the host asked for, before window/quiet rules.
  final int desiredMinuteOfDay;

  /// When the summary lands (desired clamped into the learned
  /// window when applied). The island and voice hang off this.
  final int summaryMinuteOfDay;

  /// Island pill show/hide minutes; null when island is off.
  /// Hide extends past a quiet-deferred voice minute, so the
  /// pill stays up through the hold instead of vanishing.
  final int? islandShowMinuteOfDay;
  final int? islandHideMinuteOfDay;

  /// True when the pill's lead time fell in quiet hours, so it
  /// shows with the summary instead of before it.
  final bool islandDelayedByQuiet;

  /// When the voice summary is due; null when cancelled, off,
  /// or nothing to say. Never inside [quietHours].
  final int? voiceMinuteOfDay;
  final SukoonMorningVoiceDispositionV37 voiceDisposition;

  /// The spoken script, built from the same non-urgent [items]
  /// the pill labels come from. Null when there is nothing
  /// non-urgent to say; the library invents no words.
  final String? voiceScriptAr;
  final List<SukoonMorningSummaryItemV37> items;
  final bool voiceEnabled;
  final bool islandEnabled;

  /// A quiet deferral landing after this minute is cancelled.
  final int latestVoiceMinuteOfDay;

  /// Minutes the pill stays in voice-due state from the voice
  /// minute (the host's TTS owns actual speaking duration).
  final int voiceHoldMinutes;
  final String explanationAr;

  bool _applied = false;
  int? _appliedAtMinute;

  /// False until the user applies the plan. An unapplied plan
  /// must never reach an adapter — the dispatcher enforces it.
  bool get applied => _applied;
  int? get appliedAtMinute => _appliedAtMinute;

  /// Urgent always bypasses this plan. A constant, so no host
  /// reading of the plan can talk itself out of it.
  bool get urgentBypassesAll => true;

  int get urgentCount =>
      items.where((SukoonMorningSummaryItemV37 i) => i.urgent).length;
  int get spokenItemCount => items.length - urgentCount;

  String get summaryLabelAr => _clockLabel(summaryMinuteOfDay);
  String get islandLabelAr => islandShowMinuteOfDay == null
      ? 'الجزيرة مقفولة'
      : 'من ${_clockLabel(islandShowMinuteOfDay!)} لـ'
            '${_clockLabel(islandHideMinuteOfDay ?? islandShowMinuteOfDay!)}';
  String get voiceLabelAr => voiceMinuteOfDay == null
      ? voiceDisposition.labelAr
      : _clockLabel(voiceMinuteOfDay!);

  /// The user applies the plan. This flips [applied] and records
  /// the host minute; it still schedules, shows and speaks
  /// nothing. Applying twice refuses: a second apply would
  /// pretend a new decision.
  SukoonMorningPlanApplyResultV37 applyByUser({required int atMinute}) {
    if (_applied) {
      return SukoonMorningPlanApplyResultV37(
        success: false,
        applied: true,
        reasonAr:
            'الخطة متطبقة أصلًا من الدقيقة '
            '${_arabicDigits(_appliedAtMinute ?? 0)} — تطبيق تاني '
            'مش هيغيّر حاجة، ولو عايز خطة جديدة اعمل خطة جديدة.',
      );
    }
    _applied = true;
    _appliedAtMinute = atMinute;
    return SukoonMorningPlanApplyResultV37(
      success: true,
      applied: true,
      reasonAr:
          'طبّقت خطة الصبح بنفسك: الملخص $summaryLabelAr، الجزيرة '
          '$islandLabelAr، والصوت $voiceLabelAr '
          '(${voiceDisposition.labelAr}). التطبيق نفسه ما جدوَلش '
          'ولا عرض ولا نطق حاجة — ده على التطبيق المضيف. '
          'والعاجل بيوصلك فورًا بره الخطة كلها.',
    );
  }

  /// Re-checks the planned voice minute against quiet hours as
  /// they stand NOW. A plan built under one quiet window must
  /// not speak through a quiet window the user set afterwards:
  /// the voice defers to the new quiet's end, or cancels when
  /// that lands past [latestVoiceMinuteOfDay] or across
  /// midnight. A voice already cancelled stays cancelled — a
  /// shorter quiet does not resurrect it silently; replanning
  /// is a visible act.
  ({int? minute, SukoonMorningVoiceDispositionV37 disposition, String noteAr})
  _voiceUnderCurrentQuiet(SukoonQuietHoursV36 currentQuiet) {
    final int? planned = voiceMinuteOfDay;
    if (planned == null || !voiceDisposition.willSpeak) {
      return (
        minute: planned,
        disposition: voiceDisposition,
        noteAr:
            voiceDisposition ==
                SukoonMorningVoiceDispositionV37.cancelledByQuiet
            ? 'الصوت كان ملغي من الخطة عشان الهدوء، وفضل ملغي — '
                  'تقصير الهدوء ما بيصحّيش صوت ملغي في صمت؛ اعمل '
                  'خطة جديدة لو عايزه يرجع.'
            : '',
      );
    }
    if (!currentQuiet.isQuietAt(planned)) {
      return (minute: planned, disposition: voiceDisposition, noteAr: '');
    }
    final int wait = currentQuiet.minutesUntilQuietEnd(planned);
    final int deferredAbsolute = planned + wait;
    final int deferred = deferredAbsolute % 1440;
    if (deferredAbsolute >= 1440 || deferred > latestVoiceMinuteOfDay) {
      return (
        minute: null,
        disposition: SukoonMorningVoiceDispositionV37.cancelledByQuiet,
        noteAr:
            'ساعات الهدوء اتغيّرت بعد الخطة (${currentQuiet.labelAr}) '
            'وبقت مغطية وقت الصوت ${_clockLabel(planned)}، ونهايتها '
            '${_clockLabel(deferred)}'
            '${deferredAbsolute >= 1440 ? ' تاني يوم' : ''} بعد آخر '
            'وقت مسموح ${_clockLabel(latestVoiceMinuteOfDay)} — '
            'الصوت اتلغى النهاردة والملخص المكتوب على الجزيرة بس. '
            'الهدوء ما اتكسرش.',
      );
    }
    return (
      minute: deferred,
      disposition: SukoonMorningVoiceDispositionV37.deferredByQuiet,
      noteAr:
          'ساعات الهدوء اتغيّرت بعد الخطة (${currentQuiet.labelAr}) '
          'وبقت مغطية وقت الصوت ${_clockLabel(planned)}، فالصوت '
          'اتأجل لنهايتها ${_clockLabel(deferred)} — الهدوء ما '
          'اتكسرش، والتأجيل معلن مش صامت.',
    );
  }

  /// The live island reading at [minuteOfDay]. Pass
  /// [currentQuietHours] when quiet hours may have changed
  /// since planning; the voice minute is re-checked against
  /// them and defers/cancels rather than speaking through.
  SukoonLiveIslandReadingV37 liveStateAt(
    int minuteOfDay, {
    SukoonQuietHoursV36? currentQuietHours,
  }) {
    final int m = _minuteOfDay(minuteOfDay);
    final SukoonQuietHoursV36 currentQuiet = currentQuietHours ?? quietHours;
    final ({
      int? minute,
      SukoonMorningVoiceDispositionV37 disposition,
      String noteAr,
    })
    voice = _voiceUnderCurrentQuiet(currentQuiet);
    final int? voiceMinute = voice.minute;
    final SukoonMorningVoiceDispositionV37 disposition = voice.disposition;

    SukoonLiveIslandReadingV37 reading(
      SukoonLiveIslandStateV37 state,
      String? pillLabelAr,
      int? nextTransition,
      String whyAr,
    ) {
      final int? show = islandShowMinuteOfDay;
      final int? hide = islandHideMinuteOfDay;
      final int progress;
      if (show == null || hide == null || hide <= show) {
        progress = state == SukoonLiveIslandStateV37.done ? 1000 : 0;
      } else if (m <= show) {
        progress = 0;
      } else if (m >= hide) {
        progress = 1000;
      } else {
        progress = (m - show) * 1000 ~/ (hide - show);
      }
      return SukoonLiveIslandReadingV37(
        state: state,
        atMinuteOfDay: m,
        pillLabelAr: pillLabelAr,
        progressPermille: progress,
        nextTransitionMinuteOfDay: nextTransition,
        voiceMinuteOfDay: voiceMinute,
        voiceDisposition: disposition,
        quietViolated: false,
        explanationAr:
            'الساعة ${_clockLabel(m)}: ${state.labelAr}. $whyAr'
            '${voice.noteAr.isEmpty ? '' : ' ${voice.noteAr}'} '
            'العاجل لو جه بيعدي الخطة والهدوء فورًا.',
      );
    }

    final String firstLabel = items.isEmpty
        ? 'ملخص الصبح'
        : items.first.islandLabelAr;
    final String countAr = items.length > 1
        ? ' (+${_arabicDigits(items.length - 1)})'
        : '';

    if (!islandEnabled) {
      final bool voiceNow =
          voiceMinute != null &&
          m >= voiceMinute &&
          m < voiceMinute + voiceHoldMinutes;
      final bool over =
          m >= summaryMinuteOfDay &&
          (voiceMinute == null || m >= voiceMinute + voiceHoldMinutes);
      return reading(
        over
            ? SukoonLiveIslandStateV37.done
            : SukoonLiveIslandStateV37.disabled,
        null,
        over
            ? null
            : (voiceMinute != null && m < voiceMinute
                  ? voiceMinute
                  : summaryMinuteOfDay),
        'الجزيرة مقفولة في الخطة، فمفيش حبة تظهر؛ الصوت '
        '${voiceMinute == null ? disposition.labelAr : 'ميعاده ${_clockLabel(voiceMinute)}'}'
        '${voiceNow ? ' وده وقته دلوقتي' : ''}.',
      );
    }

    final int show = islandShowMinuteOfDay!;
    final int hide = islandHideMinuteOfDay!;
    if (m < show) {
      return reading(
        SukoonLiveIslandStateV37.waiting,
        null,
        show,
        'حبة الجزيرة هتظهر ${_clockLabel(show)} والملخص يوصل '
        '$summaryLabelAr جوه النافذة ${window.labelAr}.',
      );
    }
    if (voiceMinute != null &&
        m >= voiceMinute &&
        m < voiceMinute + voiceHoldMinutes) {
      return reading(
        SukoonLiveIslandStateV37.voiceDue,
        '$firstLabel$countAr — الصوت دلوقتي',
        voiceMinute + voiceHoldMinutes < hide
            ? voiceMinute + voiceHoldMinutes
            : hide,
        'ده وقت الملخص بالصوت (${_clockLabel(voiceMinute)})، '
            'والنص اللي هيتقال هو نفس عناصر الحبة: '
            '«${voiceScriptAr ?? ''}».',
      );
    }
    if (m >= hide) {
      return reading(
        SukoonLiveIslandStateV37.done,
        null,
        null,
        'الحبة اختفت ${_clockLabel(hide)} والصوت '
        '${voiceMinute == null ? disposition.labelAr : 'كان ميعاده ${_clockLabel(voiceMinute)}'} '
        '— الصبح خلص.',
      );
    }
    if (disposition == SukoonMorningVoiceDispositionV37.deferredByQuiet &&
        voiceMinute != null &&
        m >= summaryMinuteOfDay &&
        m < voiceMinute) {
      return reading(
        SukoonLiveIslandStateV37.quietHold,
        '$firstLabel$countAr — الصوت ${_clockLabel(voiceMinute)} '
            'بعد الهدوء',
        voiceMinute,
        'الملخص وصل $summaryLabelAr بس الصوت مستني نهاية الهدوء '
            '(${currentQuiet.labelAr}) لحد ${_clockLabel(voiceMinute)} '
            '— الحبة ظاهرة وبتقول كده، مش ساكتة.',
      );
    }
    if (disposition == SukoonMorningVoiceDispositionV37.cancelledByQuiet &&
        m >= summaryMinuteOfDay) {
      return reading(
        SukoonLiveIslandStateV37.voiceCancelled,
        '$firstLabel$countAr — الصوت اتلغى عشان الهدوء',
        hide,
        'الصوت اتلغى النهاردة عشان الهدوء (${currentQuiet.labelAr})، '
            'والحبة عارضة الملخص المكتوب بس لحد ${_clockLabel(hide)}.',
      );
    }
    final int? next = voiceMinute != null && m < voiceMinute
        ? (disposition == SukoonMorningVoiceDispositionV37.deferredByQuiet &&
                  m < summaryMinuteOfDay
              ? summaryMinuteOfDay
              : voiceMinute)
        : hide;
    return reading(
      SukoonLiveIslandStateV37.showing,
      '$firstLabel$countAr',
      next,
      'الحبة ظاهرة من ${_clockLabel(show)} لـ${_clockLabel(hide)} '
          'عارضة ملخص $summaryLabelAr، والصوت '
          '${voiceMinute == null ? disposition.labelAr : 'ميعاده ${_clockLabel(voiceMinute)}'}.',
    );
  }

  List<String> get copyLines => <String>[
    'خطة صوت وجزيرة — $channelLabelAr',
    applied ? 'الخطة متطبقة' : 'الخطة لسه ما اتطبقتش — ما اتبعتش حاجة',
    explanationAr,
    'النافذة المتعلمة: ${window.labelAr}',
    'الملخص $summaryLabelAr، الجزيرة $islandLabelAr، الصوت '
        '$voiceLabelAr (${voiceDisposition.labelAr})',
    'ساعات الهدوء: ${quietHours.labelAr}',
    'العاجل بيوصلك فورًا بره الخطة دي كلها',
  ];

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV37Version,
    'dayIndex': dayIndex,
    'channelLabelAr': channelLabelAr,
    'applied': applied,
    'appliedAtMinute': _appliedAtMinute,
    'window': window.toJson(),
    'windowApplied': windowApplied,
    'quietHours': quietHours.toJson(),
    'desiredMinuteOfDay': desiredMinuteOfDay,
    'summaryMinuteOfDay': summaryMinuteOfDay,
    'islandShowMinuteOfDay': islandShowMinuteOfDay,
    'islandHideMinuteOfDay': islandHideMinuteOfDay,
    'islandDelayedByQuiet': islandDelayedByQuiet,
    'voiceMinuteOfDay': voiceMinuteOfDay,
    'voiceDisposition': voiceDisposition.name,
    'voiceScriptAr': voiceScriptAr,
    'items': items.map((SukoonMorningSummaryItemV37 i) => i.toJson()).toList(),
    'urgentCount': urgentCount,
    'urgentBypassesAll': urgentBypassesAll,
    'voiceEnabled': voiceEnabled,
    'islandEnabled': islandEnabled,
    'latestVoiceMinuteOfDay': latestVoiceMinuteOfDay,
    'explanationAr': explanationAr,
  };

  String exportJson() => const JsonEncoder.withIndent('  ').convert(toJson());
}

/// Builds the one morning plan from the v36 learned window.
///
/// Stated rule (inspectable, integer minutes): when the window
/// is learned and its confidence reaches [minConfidencePermille]
/// the desired minute is clamped into the window; that minute
/// is when the summary lands. The island pill shows
/// [islandLeadMinutes] before it — unless that lead falls in
/// quiet hours, when it shows with the summary instead,
/// declared — and hides [islandHoldMinutes] after the later of
/// summary and voice, so it stays up through a quiet hold.
/// Voice speaks at the summary minute unless that is inside
/// quiet hours: then it defers to quiet's end, or cancels for
/// the morning when quiet's end passes [latestVoiceMinuteOfDay]
/// or crosses midnight. Quiet rules apply LAST and absolutely;
/// the window never talks voice into quiet. The spoken script
/// is assembled from the same non-urgent items the pill labels
/// come from; urgent items are counted, never scripted, because
/// they already bypass everything.
class SukoonMorningVoiceIslandPlannerV37 {
  const SukoonMorningVoiceIslandPlannerV37({
    this.minConfidencePermille = 300,
    this.latestVoiceMinuteOfDay = 11 * 60,
    this.islandLeadMinutes = 10,
    this.islandHoldMinutes = 30,
    this.voiceHoldMinutes = 15,
  });

  final int minConfidencePermille;
  final int latestVoiceMinuteOfDay;
  final int islandLeadMinutes;
  final int islandHoldMinutes;
  final int voiceHoldMinutes;

  SukoonMorningVoiceIslandPlanV37 plan({
    required int dayIndex,
    required String channelLabelAr,
    required int desiredMinuteOfDay,
    required SukoonLearnedVoiceWindowV36 window,
    required SukoonQuietHoursV36 quietHours,
    required List<SukoonMorningSummaryItemV37> items,
    bool voiceEnabled = true,
    bool islandEnabled = true,
  }) {
    if (minConfidencePermille < 0 || minConfidencePermille > 1000) {
      throw ArgumentError(
        'حد ثقة تطبيق النافذة لازم يبقى ٠..١٠٠٠‰ — وصلنا '
        '${_arabicDigits(minConfidencePermille)}.',
      );
    }
    if (islandLeadMinutes < 0 ||
        islandHoldMinutes <= 0 ||
        voiceHoldMinutes <= 0) {
      throw ArgumentError(
        'تقديم الجزيرة ما يبقاش سالب، ومدة بقائها ومدة حالة '
        'الصوت لازم يبقوا أكبر من صفر دقيقة.',
      );
    }
    final Set<String> seenIds = <String>{};
    for (final SukoonMorningSummaryItemV37 item in items) {
      if (!item.isWellFormed) {
        throw ArgumentError(
          'عنصر ملخص ناقص (معرّف أو عنوان جزيرة أو نص صوت فاضي) '
          '— الخطة ما بتخترعش كلمات ناقصة.',
        );
      }
      if (!seenIds.add(item.itemId)) {
        throw ArgumentError(
          'عنصر الملخص «${item.itemId}» مكرر — كل عنصر مرة واحدة '
          'في خطة الصبح.',
        );
      }
    }

    final int desired = _minuteOfDay(desiredMinuteOfDay);
    final bool windowApplied =
        window.isLearned && window.confidencePermille >= minConfidencePermille;
    final int summary = windowApplied
        ? _clampInt(desired, window.startMinuteOfDay, window.endMinuteOfDay)
        : desired;
    final String windowAr = windowApplied
        ? 'النافذة المتعلمة ${window.labelAr}'
              '${summary != desired ? '، فاتنقل الملخص من ${_clockLabel(desired)} لـ${_clockLabel(summary)}' : '، والطلب جواها أصلًا'}'
        : 'الثقة ${_percentLabel(window.confidencePermille)} أقل من '
              'حد التطبيق ${_percentLabel(minConfidencePermille)}، '
              'فالنافذة ${window.labelAr} ما حرّكتش الطلب';

    final List<SukoonMorningSummaryItemV37> spoken = items
        .where((SukoonMorningSummaryItemV37 i) => !i.urgent)
        .toList();
    final int urgentCount = items.length - spoken.length;
    final String? script = spoken.isEmpty
        ? null
        : 'ملخص الصبح، عندك ${_arabicDigits(spoken.length)} '
              '${spoken.length == 1 ? 'حاجة' : 'حاجات'}: '
              '${spoken.map((SukoonMorningSummaryItemV37 i) => i.voiceTextAr.trim()).join(' ')}';

    final SukoonMorningVoiceDispositionV37 disposition;
    final int? voiceMinute;
    final String voiceAr;
    if (!voiceEnabled) {
      disposition = SukoonMorningVoiceDispositionV37.disabled;
      voiceMinute = null;
      voiceAr = 'الصوت مقفول في الخطة، فالملخص مكتوب على الجزيرة بس';
    } else if (spoken.isEmpty) {
      disposition = SukoonMorningVoiceDispositionV37.nothingToSay;
      voiceMinute = null;
      voiceAr = items.isEmpty
          ? 'المضيف ما ادّاش عناصر ملخص، فمفيش صوت ومفيش كلمات '
                'مخترعة'
          : 'كل العناصر عاجلة وعدّت خلاص من الطريق العاجل، فمفيش '
                'ملخص صوتي يتقال تاني';
    } else if (!quietHours.isQuietAt(summary)) {
      disposition = SukoonMorningVoiceDispositionV37.scheduled;
      voiceMinute = summary;
      voiceAr =
          'الصوت ${_clockLabel(summary)} مع وصول الملخص، بره '
          'ساعات الهدوء (${quietHours.labelAr})';
    } else {
      final int wait = quietHours.minutesUntilQuietEnd(summary);
      final int deferredAbsolute = summary + wait;
      final int deferred = deferredAbsolute % 1440;
      if (deferredAbsolute >= 1440 || deferred > latestVoiceMinuteOfDay) {
        disposition = SukoonMorningVoiceDispositionV37.cancelledByQuiet;
        voiceMinute = null;
        voiceAr =
            'الصوت اتلغى النهاردة: الملخص وصل ${_clockLabel(summary)} '
            'جوه ساعات الهدوء (${quietHours.labelAr})، ونهايتها '
            '${_clockLabel(deferred)}'
            '${deferredAbsolute >= 1440 ? ' تاني يوم' : ''} بعد آخر '
            'وقت مسموح ${_clockLabel(latestVoiceMinuteOfDay)} — '
            'الملخص المكتوب على الجزيرة، والصوت ما بيكسرش الهدوء '
            'عشان يلحق';
      } else {
        disposition = SukoonMorningVoiceDispositionV37.deferredByQuiet;
        voiceMinute = deferred;
        voiceAr =
            'الصوت اتأجل من ${_clockLabel(summary)} '
            'لـ${_clockLabel(deferred)}: الملخص وصل جوه ساعات '
            'الهدوء (${quietHours.labelAr}) فاستنى '
            '${_arabicDigits(wait)} دقيقة لنهايتها، والحبة هتفضل '
            'ظاهرة بتقول كده — الهدوء ما اتكسرش والتأجيل معلن';
      }
    }

    int? islandShow;
    int? islandHide;
    bool islandDelayed = false;
    String islandAr;
    if (!islandEnabled) {
      islandAr = 'الجزيرة مقفولة في الخطة';
    } else {
      int show = summary - islandLeadMinutes;
      if (show < 0) show = 0;
      if (quietHours.isQuietAt(show) && show < summary) {
        islandDelayed = true;
        show = summary;
      }
      final int anchor = voiceMinute != null && voiceMinute > summary
          ? voiceMinute
          : summary;
      int hide = anchor + islandHoldMinutes;
      if (voiceMinute != null && hide < voiceMinute + voiceHoldMinutes) {
        hide = voiceMinute + voiceHoldMinutes;
      }
      if (hide > 1439) hide = 1439;
      if (hide <= show) hide = show + 1 > 1439 ? 1439 : show + 1;
      islandShow = show;
      islandHide = hide;
      islandAr =
          'حبة الجزيرة من ${_clockLabel(show)} لـ${_clockLabel(hide)}'
          '${islandDelayed ? ' (تقديمها كان هيقع في الهدوء فظهرت مع الملخص نفسه)' : ''}'
          '${disposition == SukoonMorningVoiceDispositionV37.deferredByQuiet ? '، وممتدة لحد بعد الصوت المؤجل عشان تفضل تقول إنه مستني' : ''}';
    }

    return SukoonMorningVoiceIslandPlanV37(
      dayIndex: dayIndex,
      channelLabelAr: channelLabelAr,
      window: window,
      windowApplied: windowApplied,
      quietHours: quietHours,
      desiredMinuteOfDay: desired,
      summaryMinuteOfDay: summary,
      islandShowMinuteOfDay: islandShow,
      islandHideMinuteOfDay: islandHide,
      islandDelayedByQuiet: islandDelayed,
      voiceMinuteOfDay: voiceMinute,
      voiceDisposition: disposition,
      voiceScriptAr: script,
      items: List<SukoonMorningSummaryItemV37>.unmodifiable(items),
      voiceEnabled: voiceEnabled,
      islandEnabled: islandEnabled,
      latestVoiceMinuteOfDay: latestVoiceMinuteOfDay,
      voiceHoldMinutes: voiceHoldMinutes,
      explanationAr:
          'خطة صبح واحدة للصوت والجزيرة: $windowAr. الملخص يوصل '
          '${_clockLabel(summary)}، و$islandAr. $voiceAr.'
          '${urgentCount > 0 ? ' وفيه ${_arabicDigits(urgentCount)} عنصر عاجل عدى فورًا بره الخطة والهدوء، ومش داخل في نص الملخص عشان ما يتقالش مرتين.' : ''} '
          'نص الصوت وعناوين الحبة من نفس العناصر، فمش هيحكوا '
          'حكايتين مختلفتين. الخطة لسه ما اتطبقتش — ما اتجدولش '
          'ولا اتعرض ولا اتنطق حاجة.',
    );
  }
}

/// One request handed to the host: show this island pill and/or
/// speak this script at the planned minute, from the one plan.
/// This library writes the request; it shows and speaks nothing.
class SukoonMorningDispatchRequestV37 {
  const SukoonMorningDispatchRequestV37({
    required this.requestId,
    required this.dayIndex,
    required this.islandShowMinuteOfDay,
    required this.islandHideMinuteOfDay,
    required this.pillLabelAr,
    required this.voiceMinuteOfDay,
    required this.voiceScriptAr,
    required this.voiceDisposition,
    required this.urgent,
    this.languageTag = 'ar-EG',
  });

  final String requestId;
  final int dayIndex;

  /// Island span; null when the island is off or urgent.
  final int? islandShowMinuteOfDay;
  final int? islandHideMinuteOfDay;
  final String? pillLabelAr;

  /// Voice minute; null when cancelled/off/nothing — and for
  /// urgent, which is immediate and waits for no slot.
  final int? voiceMinuteOfDay;
  final String? voiceScriptAr;
  final SukoonMorningVoiceDispositionV37 voiceDisposition;
  final bool urgent;
  final String languageTag;

  String get voiceSlotLabelAr => urgent
      ? 'فورًا — عاجل'
      : (voiceMinuteOfDay == null
            ? voiceDisposition.labelAr
            : _clockLabel(voiceMinuteOfDay!));

  Map<String, Object?> toJson() => <String, Object?>{
    'requestId': requestId,
    'dayIndex': dayIndex,
    'islandShowMinuteOfDay': islandShowMinuteOfDay,
    'islandHideMinuteOfDay': islandHideMinuteOfDay,
    'pillLabelAr': pillLabelAr,
    'voiceMinuteOfDay': voiceMinuteOfDay,
    'voiceScriptAr': voiceScriptAr,
    'voiceDisposition': voiceDisposition.name,
    'urgent': urgent,
    'languageTag': languageTag,
  };
}

/// What a host adapter reports back for one request.
class SukoonMorningDispatchResultV37 {
  const SukoonMorningDispatchResultV37({
    required this.requestId,
    required this.accepted,
    required this.simulated,
    required this.adapterId,
    required this.explanationAr,
  });

  final String requestId;

  /// True only when a real host adapter accepted the request
  /// for its island/TTS. The bundled mock never claims this.
  final bool accepted;

  /// True when nothing was shown or spoken: a rehearsal.
  final bool simulated;
  final String adapterId;
  final String explanationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV37Version,
    'requestId': requestId,
    'accepted': accepted,
    'simulated': simulated,
    'adapterId': adapterId,
    'explanationAr': explanationAr,
  };
}

/// The seam between this library and the host's live island +
/// text-to-speech: the host implements showing and speaking
/// with its own surfaces, engine, voice and permissions. This
/// library writes requests; it renders no pill and synthesises
/// no audio.
abstract interface class SukoonHostMorningAdapterV37 {
  Future<SukoonMorningDispatchResultV37> dispatch(
    SukoonMorningDispatchRequestV37 request,
  );
  Future<SukoonMorningDispatchResultV37> cancel(String requestId);
}

/// Reference adapter for tests and demos: records every request
/// and declares, honestly, that it simulated and did nothing.
class SukoonMockMorningAdapterV37 implements SukoonHostMorningAdapterV37 {
  SukoonMockMorningAdapterV37();

  final List<SukoonMorningDispatchRequestV37> requests =
      <SukoonMorningDispatchRequestV37>[];
  final List<String> cancelledIds = <String>[];

  @override
  Future<SukoonMorningDispatchResultV37> dispatch(
    SukoonMorningDispatchRequestV37 request,
  ) async {
    requests.add(request);
    return SukoonMorningDispatchResultV37(
      requestId: request.requestId,
      accepted: false,
      simulated: true,
      adapterId: 'mock-morning',
      explanationAr:
          'ده محوّل تجريبي — محاكاة بس: سجّل طلب '
          '${request.urgent ? 'عاجل فوري' : 'خطة الصبح'} '
          '(جزيرة ${request.islandShowMinuteOfDay == null ? 'مقفولة' : 'من ${_clockLabel(request.islandShowMinuteOfDay!)}'}، '
          'صوت ${request.voiceSlotLabelAr}) وما عرضش ولا نطق حاجة '
          'فعلًا. العرض والنطق الحقيقي على التطبيق المضيف.',
    );
  }

  @override
  Future<SukoonMorningDispatchResultV37> cancel(String requestId) async {
    cancelledIds.add(requestId);
    return SukoonMorningDispatchResultV37(
      requestId: requestId,
      accepted: false,
      simulated: true,
      adapterId: 'mock-morning',
      explanationAr:
          'محاكاة إلغاء: سجّلنا إلغاء الطلب «$requestId» وما كانش '
          'فيه جزيرة ولا صوت شغالين أصلًا عشان يقفوا.',
    );
  }
}

/// What dispatching a plan did — including an honest refusal.
class SukoonMorningPlanDispatchOutcomeV37 {
  const SukoonMorningPlanDispatchOutcomeV37({
    required this.dispatched,
    required this.request,
    required this.result,
    required this.voiceDisposition,
    required this.reasonAr,
  });

  /// False when the plan was unapplied and nothing was sent.
  final bool dispatched;
  final SukoonMorningDispatchRequestV37? request;
  final SukoonMorningDispatchResultV37? result;

  /// The voice disposition as dispatched, after re-checking
  /// current quiet hours — defer/cancel declared here too.
  final SukoonMorningVoiceDispositionV37 voiceDisposition;
  final String reasonAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV37Version,
    'dispatched': dispatched,
    'request': request?.toJson(),
    'result': result?.toJson(),
    'voiceDisposition': voiceDisposition.name,
    'reasonAr': reasonAr,
  };
}

/// Hands an applied plan to a host adapter, island and voice
/// together, from the same plan object.
///
/// The gate is the point: an unapplied plan is refused whole
/// and the adapter hears nothing. Applied, exactly one request
/// goes out carrying the island span, the pill label and the
/// voice slot/script; a quiet-deferred voice goes at its
/// deferred minute and a quiet-cancelled voice goes as an
/// island-only request with the cancellation declared — never
/// silently dropped, never spoken through quiet. Quiet hours
/// are re-checked at dispatch ([currentQuietHours]) so a quiet
/// change after planning still defers/cancels. Urgent goes
/// through [dispatchUrgent], which consults no plan and no
/// quiet hours: urgent always delivers.
class SukoonMorningPlanDispatcherV37 {
  const SukoonMorningPlanDispatcherV37();

  Future<SukoonMorningPlanDispatchOutcomeV37> dispatchPlan(
    SukoonMorningVoiceIslandPlanV37 plan,
    SukoonHostMorningAdapterV37 adapter, {
    SukoonQuietHoursV36? currentQuietHours,
  }) async {
    if (!plan.applied) {
      return SukoonMorningPlanDispatchOutcomeV37(
        dispatched: false,
        request: null,
        result: null,
        voiceDisposition: plan.voiceDisposition,
        reasonAr:
            'الخطة دي لسه ما اتطبقتش، فما بعتنا أي طلب للمحوّل — '
            'لا جزيرة ولا صوت. طبّق الخطة بنفسك الأول لو عايزها '
            'تشتغل. والعاجل مش مستني الخطة أصلًا.',
      );
    }
    final SukoonLiveIslandReadingV37 reading = plan.liveStateAt(
      plan.summaryMinuteOfDay,
      currentQuietHours: currentQuietHours,
    );
    final SukoonMorningVoiceDispositionV37 disposition =
        reading.voiceDisposition;
    final int? voiceMinute = reading.voiceMinuteOfDay;
    final SukoonMorningDispatchRequestV37 request =
        SukoonMorningDispatchRequestV37(
          requestId: 'morning-plan-day-${plan.dayIndex}',
          dayIndex: plan.dayIndex,
          islandShowMinuteOfDay: plan.islandShowMinuteOfDay,
          islandHideMinuteOfDay: plan.islandHideMinuteOfDay,
          pillLabelAr: plan.items.isEmpty
              ? null
              : plan.items.first.islandLabelAr,
          voiceMinuteOfDay: disposition.willSpeak ? voiceMinute : null,
          voiceScriptAr: disposition.willSpeak ? plan.voiceScriptAr : null,
          voiceDisposition: disposition,
          urgent: false,
        );
    final SukoonMorningDispatchResultV37 result = await adapter.dispatch(
      request,
    );
    final String voiceAr = switch (disposition) {
      SukoonMorningVoiceDispositionV37.scheduled =>
        'الصوت هيتقال ${_clockLabel(voiceMinute!)} من نفس عناصر '
            'الحبة',
      SukoonMorningVoiceDispositionV37.deferredByQuiet =>
        'الصوت مؤجل لنهاية الهدوء ${_clockLabel(voiceMinute!)} '
            'والتأجيل معلن في الطلب نفسه، والحبة ممتدة لحد بعده',
      SukoonMorningVoiceDispositionV37.cancelledByQuiet =>
        'الصوت ملغي النهاردة عشان الهدوء، فالطلب جزيرة بس '
            'والإلغاء معلن فيه — ما اتبعتش نص صوت خالص',
      SukoonMorningVoiceDispositionV37.disabled =>
        'الصوت مقفول، فالطلب جزيرة بس',
      SukoonMorningVoiceDispositionV37.nothingToSay =>
        'مفيش ملخص صوتي النهاردة، فالطلب جزيرة بس من غير كلمات '
            'مخترعة',
    };
    return SukoonMorningPlanDispatchOutcomeV37(
      dispatched: true,
      request: request,
      result: result,
      voiceDisposition: disposition,
      reasonAr:
          'بعتنا طلب واحد للمحوّل من الخطة المتطبقة: جزيرة '
          '${plan.islandLabelAr}، و$voiceAr. اللي اتعرض أو اتنطق '
          'فعلًا ده كلام المحوّل في نتيجته — احنا ما بنعرضش ولا '
          'بننطق.',
    );
  }

  /// Urgent delivery: immediate, no plan, no window, no quiet
  /// hours, no slot. This path exists so "urgent always
  /// delivers" is code, not a promise in a comment.
  Future<SukoonMorningDispatchResultV37> dispatchUrgent({
    required String textAr,
    required SukoonHostMorningAdapterV37 adapter,
    String requestId = 'urgent-morning',
    int dayIndex = 0,
  }) {
    if (textAr.trim().isEmpty) {
      throw ArgumentError(
        'نص العاجل فاضي — العاجل بيعدي كل حاجة بس لازم يبقى فيه '
        'حاجة تتقال.',
      );
    }
    return adapter.dispatch(
      SukoonMorningDispatchRequestV37(
        requestId: requestId,
        dayIndex: dayIndex,
        islandShowMinuteOfDay: null,
        islandHideMinuteOfDay: null,
        pillLabelAr: textAr,
        voiceMinuteOfDay: null,
        voiceScriptAr: textAr,
        voiceDisposition: SukoonMorningVoiceDispositionV37.scheduled,
        urgent: true,
      ),
    );
  }
}

// ===========================================================================
// 2) Group karaoke: automatic role distribution from the alignment
// ===========================================================================

/// What kind of group line this is, as the host states it.
/// Chorus lines are sung by everyone (unison) with a rotating
/// lead; the rest rotate lead and harmony fairly.
enum SukoonGroupLineKindV37 { verse, chorus, bridge, outro }

extension SukoonGroupLineKindV37X on SukoonGroupLineKindV37 {
  String get labelAr => switch (this) {
    SukoonGroupLineKindV37.verse => 'مقطع',
    SukoonGroupLineKindV37.chorus => 'كورس جماعي',
    SukoonGroupLineKindV37.bridge => 'جسر',
    SukoonGroupLineKindV37.outro => 'ختام',
  };

  bool get isUnison => this == SukoonGroupLineKindV37.chorus;
}

/// One group lyric line: text plus its span on the song
/// timeline, integer milliseconds. [lineIndex] must match the
/// line's index in the v36 alignment inputs for word timings to
/// be picked up per singer; when a singer has no aligned words
/// for the line, their cue falls back to this span, labelled
/// an estimate.
class SukoonGroupLineInputV37 {
  const SukoonGroupLineInputV37({
    required this.lineIndex,
    required this.text,
    required this.startMs,
    required this.endMs,
    this.kind = SukoonGroupLineKindV37.verse,
  });

  final int lineIndex;
  final String text;
  final int startMs;
  final int endMs;
  final SukoonGroupLineKindV37 kind;

  List<String> get words => text
      .trim()
      .split(RegExp(r'\s+'))
      .where((String w) => w.isNotEmpty)
      .toList();

  bool get isWellFormed =>
      lineIndex >= 0 && words.isNotEmpty && startMs >= 0 && endMs > startMs;

  Map<String, Object?> toJson() => <String, Object?>{
    'lineIndex': lineIndex,
    'text': text,
    'startMs': startMs,
    'endMs': endMs,
    'kind': kind.name,
  };
}

/// One singer in the group roster. [available] is host-stated:
/// an unavailable singer is never assigned a role and the
/// exclusion is declared in the report, never silent.
class SukoonGroupSingerV37 {
  const SukoonGroupSingerV37({
    required this.singerId,
    required this.labelAr,
    this.available = true,
  });

  final String singerId;
  final String labelAr;
  final bool available;

  Map<String, Object?> toJson() => <String, Object?>{
    'singerId': singerId,
    'labelAr': labelAr,
    'available': available,
  };
}

/// A singer's role on one group line.
enum SukoonKaraokeRoleV37 { lead, harmony, unison, rest }

extension SukoonKaraokeRoleV37X on SukoonKaraokeRoleV37 {
  String get labelAr => switch (this) {
    SukoonKaraokeRoleV37.lead => 'قائد السطر',
    SukoonKaraokeRoleV37.harmony => 'هارموني',
    SukoonKaraokeRoleV37.unison => 'غنا جماعي',
    SukoonKaraokeRoleV37.rest => 'راحة',
  };

  /// Short cue tag for synced-lyrics exports.
  String get cueTag => switch (this) {
    SukoonKaraokeRoleV37.lead => 'LEAD',
    SukoonKaraokeRoleV37.harmony => 'HARMONY',
    SukoonKaraokeRoleV37.unison => 'UNISON',
    SukoonKaraokeRoleV37.rest => 'REST',
  };
}

/// The role assignment for one group line: who leads, who
/// harmonises, whether everyone sings, and every roster
/// singer's role (unavailable singers are rest, declared).
class SukoonGroupLineAssignmentV37 {
  const SukoonGroupLineAssignmentV37({
    required this.line,
    required this.leadSingerId,
    required this.harmonySingerId,
    required this.rolesBySingerId,
    required this.explanationAr,
  });

  final SukoonGroupLineInputV37 line;
  final String leadSingerId;

  /// Null on unison lines and when only one singer is available.
  final String? harmonySingerId;

  /// Every roster singer's role on this line, roster order.
  final Map<String, SukoonKaraokeRoleV37> rolesBySingerId;
  final String explanationAr;

  bool get isUnison => line.kind.isUnison;

  SukoonKaraokeRoleV37 roleOf(String singerId) =>
      rolesBySingerId[singerId] ?? SukoonKaraokeRoleV37.rest;

  Map<String, Object?> toJson() => <String, Object?>{
    'line': line.toJson(),
    'leadSingerId': leadSingerId,
    'harmonySingerId': harmonySingerId,
    'isUnison': isUnison,
    'rolesBySingerId': <String, Object?>{
      for (final MapEntry<String, SukoonKaraokeRoleV37> e
          in rolesBySingerId.entries)
        e.key: e.value.name,
    },
    'explanationAr': explanationAr,
  };
}

/// One singer's load and share after distribution — the fairness
/// ledger. Shares are integer per-mille of all lead words.
class SukoonSingerRoleLoadV37 {
  const SukoonSingerRoleLoadV37({
    required this.singerId,
    required this.labelAr,
    required this.available,
    required this.leadLines,
    required this.harmonyLines,
    required this.unisonLines,
    required this.restLines,
    required this.leadWords,
    required this.leadMs,
    required this.leadSharePermille,
    required this.alignmentConfidencePermille,
    required this.explanationAr,
  });

  final String singerId;
  final String labelAr;
  final bool available;
  final int leadLines;
  final int harmonyLines;
  final int unisonLines;
  final int restLines;
  final int leadWords;
  final int leadMs;

  /// This singer's share of all lead words, per-mille.
  final int leadSharePermille;

  /// The singer's v36 alignment confidence, when the alignment
  /// has a report for them; shown, never used to favour anyone
  /// in the rotation — fairness first, confidence declared.
  final int? alignmentConfidencePermille;
  final String explanationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'singerId': singerId,
    'labelAr': labelAr,
    'available': available,
    'leadLines': leadLines,
    'harmonyLines': harmonyLines,
    'unisonLines': unisonLines,
    'restLines': restLines,
    'leadWords': leadWords,
    'leadMs': leadMs,
    'leadSharePermille': leadSharePermille,
    'alignmentConfidencePermille': alignmentConfidencePermille,
    'explanationAr': explanationAr,
  };
}

/// One timed cue in a singer's own synced lyrics.
class SukoonSingerLyricCueV37 {
  const SukoonSingerLyricCueV37({
    required this.singerId,
    required this.lineIndex,
    required this.role,
    required this.startMs,
    required this.endMs,
    required this.text,
    required this.timingSourceAr,
    required this.timingMeasured,
  });

  final String singerId;
  final int lineIndex;
  final SukoonKaraokeRoleV37 role;
  final int startMs;
  final int endMs;
  final String text;

  /// Where the timing came from, honestly: this singer's aligned
  /// words, or the line span as a labelled estimate.
  final String timingSourceAr;
  final bool timingMeasured;

  Map<String, Object?> toJson() => <String, Object?>{
    'singerId': singerId,
    'lineIndex': lineIndex,
    'role': role.name,
    'startMs': startMs,
    'endMs': endMs,
    'text': text,
    'timingSourceAr': timingSourceAr,
    'timingMeasured': timingMeasured,
  };
}

/// The whole group distribution plus per-singer synced-lyrics
/// exports and the fairness report. Exports are deterministic
/// byte-for-byte for the same inputs (singers sorted by id in
/// whole-group exports, cues in line order, no timestamps).
class SukoonGroupKaraokeDistributionV37 {
  const SukoonGroupKaraokeDistributionV37({
    required this.titleAr,
    required this.singers,
    required this.assignments,
    required this.loads,
    required this.alignment,
    required this.explanationAr,
  });

  final String titleAr;
  final List<SukoonGroupSingerV37> singers;

  /// Assignments in song order (start, then line index).
  final List<SukoonGroupLineAssignmentV37> assignments;

  /// Fairness ledger, roster order.
  final List<SukoonSingerRoleLoadV37> loads;

  /// The v36 alignment the timings came from.
  final SukoonMultiSingerKaraokeV36 alignment;
  final String explanationAr;

  List<String> get excludedSingerIds => <String>[
    for (final SukoonGroupSingerV37 s in singers)
      if (!s.available) s.singerId,
  ];

  int get totalLeadWords =>
      loads.fold(0, (int sum, SukoonSingerRoleLoadV37 l) => sum + l.leadWords);

  /// Widest minus narrowest lead share among AVAILABLE singers,
  /// per-mille. 0 is perfectly even; one line's worth of words
  /// is the usual floor when lines do not divide evenly.
  int get leadShareSpreadPermille {
    final List<SukoonSingerRoleLoadV37> available = loads
        .where((SukoonSingerRoleLoadV37 l) => l.available)
        .toList();
    if (available.length < 2) return 0;
    int lo = available.first.leadSharePermille;
    int hi = lo;
    for (final SukoonSingerRoleLoadV37 l in available) {
      if (l.leadSharePermille < lo) lo = l.leadSharePermille;
      if (l.leadSharePermille > hi) hi = l.leadSharePermille;
    }
    return hi - lo;
  }

  SukoonSingerRoleLoadV37? loadOf(String singerId) {
    for (final SukoonSingerRoleLoadV37 l in loads) {
      if (l.singerId == singerId) return l;
    }
    return null;
  }

  /// This singer's cues in song order. Rest lines are included
  /// only when [includeRestCues] — a singer's sheet usually
  /// shows where they sing, with rests available on request.
  List<SukoonSingerLyricCueV37> cuesFor(
    String singerId, {
    bool includeRestCues = false,
  }) {
    if (loadOf(singerId) == null) {
      throw ArgumentError(
        'المغني «$singerId» مش في قائمة المجموعة — مفيش ورقة '
        'كلمات لحد مش موجود.',
      );
    }
    final SukoonSingerAlignmentReportV36? report = alignment.singerById(
      singerId,
    );
    final List<SukoonSingerLyricCueV37> cues = <SukoonSingerLyricCueV37>[];
    for (final SukoonGroupLineAssignmentV37 assignment in assignments) {
      final SukoonKaraokeRoleV37 role = assignment.roleOf(singerId);
      if (role == SukoonKaraokeRoleV37.rest && !includeRestCues) continue;
      final List<SukoonSingerAlignedWordV36> words = report == null
          ? <SukoonSingerAlignedWordV36>[]
          : (report.words
                .where(
                  (SukoonSingerAlignedWordV36 w) =>
                      w.lineIndex == assignment.line.lineIndex,
                )
                .toList()
              ..sort(
                (SukoonSingerAlignedWordV36 a, SukoonSingerAlignedWordV36 b) =>
                    a.wordIndex.compareTo(b.wordIndex),
              ));
      if (words.isNotEmpty) {
        final bool measured = words.every(
          (SukoonSingerAlignedWordV36 w) => w.source.isMeasured,
        );
        cues.add(
          SukoonSingerLyricCueV37(
            singerId: singerId,
            lineIndex: assignment.line.lineIndex,
            role: role,
            startMs: words.first.startMs,
            endMs: words.last.endMs,
            text: assignment.line.text,
            timingSourceAr: measured
                ? 'من كلمات المغني المحاذاة لنبضاته في v36'
                : 'من كلمات المغني المحاذاة في v36 وفيها تقديرات '
                      'معلنة',
            timingMeasured: measured,
          ),
        );
      } else {
        cues.add(
          SukoonSingerLyricCueV37(
            singerId: singerId,
            lineIndex: assignment.line.lineIndex,
            role: role,
            startMs: assignment.line.startMs,
            endMs: assignment.line.endMs,
            text: assignment.line.text,
            timingSourceAr:
                'تقدير من حدود السطر — المغني ده ما عندوش كلمات '
                'محاذاة للسطر ده في v36',
            timingMeasured: false,
          ),
        );
      }
    }
    return cues;
  }

  /// One singer's synced lyrics, LRC-style: a header naming the
  /// singer and their fairness share, then `[mm:ss.mmm]` cues
  /// tagged with their role. Deterministic; Latin digits as
  /// lyric players expect.
  String exportSyncedLyricsFor(
    String singerId, {
    bool includeRestCues = false,
  }) {
    final SukoonSingerRoleLoadV37? found = loadOf(singerId);
    if (found == null) {
      throw ArgumentError(
        'المغني «$singerId» مش في قائمة المجموعة — مفيش ورقة '
        'كلمات لحد مش موجود.',
      );
    }
    final SukoonSingerRoleLoadV37 load = found;
    final StringBuffer out = StringBuffer()
      ..writeln('[ti:${_escapeTextField(titleAr)}]')
      ..writeln('[ar:${_escapeTextField(load.labelAr)}]')
      ..writeln(
        '# sukoon-group-karaoke v$sukoonSmartV37Version '
        'singer=${_escapeTextField(singerId)} '
        'leadLines=${load.leadLines} harmonyLines=${load.harmonyLines} '
        'unisonLines=${load.unisonLines} '
        'leadSharePermille=${load.leadSharePermille}',
      );
    for (final SukoonSingerLyricCueV37 cue in cuesFor(
      singerId,
      includeRestCues: includeRestCues,
    )) {
      out.writeln(
        '${_lrcTimestamp(cue.startMs)}[${cue.role.cueTag}] '
        '${_escapeTextField(cue.text)}',
      );
    }
    return out.toString();
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV37Version,
    'titleAr': titleAr,
    'singers': singers.map((SukoonGroupSingerV37 s) => s.toJson()).toList(),
    'excludedSingerIds': excludedSingerIds,
    'totalLeadWords': totalLeadWords,
    'leadShareSpreadPermille': leadShareSpreadPermille,
    'assignments': assignments
        .map((SukoonGroupLineAssignmentV37 a) => a.toJson())
        .toList(),
    'loads': loads.map((SukoonSingerRoleLoadV37 l) => l.toJson()).toList(),
    'explanationAr': explanationAr,
  };

  String exportJson() => const JsonEncoder.withIndent('  ').convert(toJson());

  /// Whole-group export as text: fairness ledger first (singers
  /// sorted by id), then one synced-lyrics block per singer in
  /// the same order. Same inputs → same bytes.
  String exportText() {
    final List<SukoonSingerRoleLoadV37> sorted =
        List<SukoonSingerRoleLoadV37>.of(loads)..sort(
          (SukoonSingerRoleLoadV37 a, SukoonSingerRoleLoadV37 b) =>
              a.singerId.compareTo(b.singerId),
        );
    final StringBuffer out = StringBuffer()
      ..writeln('# sukoon-group-karaoke v$sukoonSmartV37Version')
      ..writeln('# title: ${_escapeTextField(titleAr)}')
      ..writeln(
        '# leadShareSpreadPermille=$leadShareSpreadPermille '
        'totalLeadWords=$totalLeadWords',
      );
    for (final SukoonSingerRoleLoadV37 load in sorted) {
      out.writeln(
        'LOAD singer=${_escapeTextField(load.singerId)} '
        'available=${load.available} leadLines=${load.leadLines} '
        'harmonyLines=${load.harmonyLines} '
        'unisonLines=${load.unisonLines} restLines=${load.restLines} '
        'leadWords=${load.leadWords} leadMs=${load.leadMs} '
        'leadSharePermille=${load.leadSharePermille}',
      );
    }
    for (final SukoonSingerRoleLoadV37 load in sorted) {
      out
        ..writeln('--- singer=${_escapeTextField(load.singerId)}')
        ..write(exportSyncedLyricsFor(load.singerId));
    }
    return out.toString();
  }
}

/// Distributes group karaoke roles from a v36 alignment.
///
/// Stated fair-rotation rule (inspectable, integer math): lines
/// are taken in song order. Each line's lead is the available
/// singer with the least lead load so far — lead words first,
/// then lead milliseconds, then whoever led longest ago (never
/// led counts as longest), then roster order. Chorus lines are
/// unison: everyone available sings, the rotating lead still
/// counts toward lead load, and there is no separate harmony.
/// Other lines get a harmony singer by the same least-load rule
/// over harmony load, among available singers other than the
/// lead, when at least two are available. Unavailable singers
/// are never assigned and are declared excluded. Alignment
/// confidence is reported per singer but never used to favour
/// anyone — the rotation is fair first, and the ledger shows
/// the resulting shares in per-mille so anyone can check.
class SukoonGroupKaraokeRoleDistributorV37 {
  const SukoonGroupKaraokeRoleDistributorV37();

  SukoonGroupKaraokeDistributionV37 distribute({
    required String titleAr,
    required List<SukoonGroupLineInputV37> lines,
    required List<SukoonGroupSingerV37> singers,
    required SukoonMultiSingerKaraokeV36 alignment,
  }) {
    if (lines.isEmpty) {
      throw ArgumentError(
        'مفيش سطور جماعية أصلًا عشان نوزع أدوارها — التوزيع من '
        'غير سطور كلام فاضي.',
      );
    }
    if (singers.isEmpty) {
      throw ArgumentError('مفيش مغنيين في المجموعة عشان نوزع عليهم الأدوار.');
    }
    final Set<String> singerIds = <String>{};
    for (final SukoonGroupSingerV37 singer in singers) {
      _checkId(singer.singerId, 'المغني');
      if (!singerIds.add(singer.singerId)) {
        throw ArgumentError(
          'المغني «${singer.singerId}» مكرر في القائمة — كل مغني '
          'مرة واحدة.',
        );
      }
    }
    final Set<int> lineIndexes = <int>{};
    for (final SukoonGroupLineInputV37 line in lines) {
      if (!line.isWellFormed) {
        throw ArgumentError(
          'سطر جماعي مش سليم (نص فاضي أو حدود زمنية غلط) عند '
          'السطر ${_arabicDigits(line.lineIndex + 1)}.',
        );
      }
      if (!lineIndexes.add(line.lineIndex)) {
        throw ArgumentError(
          'السطر ${_arabicDigits(line.lineIndex + 1)} مكرر — كل '
          'سطر مرة واحدة في التوزيع.',
        );
      }
    }
    final List<SukoonGroupSingerV37> available = singers
        .where((SukoonGroupSingerV37 s) => s.available)
        .toList();
    if (available.isEmpty) {
      throw ArgumentError(
        'كل المغنيين مش متاحين — مفيش حد يغني، والتوزيع مش '
        'هيخترع مغني.',
      );
    }

    final List<SukoonGroupLineInputV37> ordered =
        List<SukoonGroupLineInputV37>.of(lines)
          ..sort((SukoonGroupLineInputV37 a, SukoonGroupLineInputV37 b) {
            final int byStart = a.startMs.compareTo(b.startMs);
            return byStart != 0 ? byStart : a.lineIndex.compareTo(b.lineIndex);
          });

    final Map<String, int> leadWords = <String, int>{
      for (final SukoonGroupSingerV37 s in singers) s.singerId: 0,
    };
    final Map<String, int> leadMs = <String, int>{
      for (final SukoonGroupSingerV37 s in singers) s.singerId: 0,
    };
    final Map<String, int> harmonyWords = <String, int>{
      for (final SukoonGroupSingerV37 s in singers) s.singerId: 0,
    };
    final Map<String, int> harmonyMs = <String, int>{
      for (final SukoonGroupSingerV37 s in singers) s.singerId: 0,
    };
    final Map<String, int> lastLeadOrder = <String, int>{
      for (final SukoonGroupSingerV37 s in singers) s.singerId: -1,
    };
    final Map<String, int> lastHarmonyOrder = <String, int>{
      for (final SukoonGroupSingerV37 s in singers) s.singerId: -1,
    };
    final Map<String, int> rosterOrder = <String, int>{
      for (int i = 0; i < singers.length; i++) singers[i].singerId: i,
    };

    int compareLoad(
      SukoonGroupSingerV37 a,
      SukoonGroupSingerV37 b,
      Map<String, int> words,
      Map<String, int> ms,
      Map<String, int> lastOrder,
    ) {
      final int byWords = words[a.singerId]!.compareTo(words[b.singerId]!);
      if (byWords != 0) return byWords;
      final int byMs = ms[a.singerId]!.compareTo(ms[b.singerId]!);
      if (byMs != 0) return byMs;
      final int byRecency = lastOrder[a.singerId]!.compareTo(
        lastOrder[b.singerId]!,
      );
      if (byRecency != 0) return byRecency;
      return rosterOrder[a.singerId]!.compareTo(rosterOrder[b.singerId]!);
    }

    String labelOf(String singerId) => singers
        .firstWhere((SukoonGroupSingerV37 s) => s.singerId == singerId)
        .labelAr;

    final List<SukoonGroupLineAssignmentV37> assignments =
        <SukoonGroupLineAssignmentV37>[];
    for (int order = 0; order < ordered.length; order++) {
      final SukoonGroupLineInputV37 line = ordered[order];
      final List<SukoonGroupSingerV37> leadCandidates =
          List<SukoonGroupSingerV37>.of(available)..sort(
            (SukoonGroupSingerV37 a, SukoonGroupSingerV37 b) =>
                compareLoad(a, b, leadWords, leadMs, lastLeadOrder),
          );
      final SukoonGroupSingerV37 lead = leadCandidates.first;
      final int leadWordsBefore = leadWords[lead.singerId]!;
      leadWords[lead.singerId] = leadWordsBefore + line.words.length;
      leadMs[lead.singerId] =
          leadMs[lead.singerId]! + (line.endMs - line.startMs);
      lastLeadOrder[lead.singerId] = order;

      String? harmonyId;
      String harmonyAr;
      if (line.kind.isUnison) {
        harmonyAr =
            'سطر كورس جماعي: كل المتاحين بيغنوا مع بعض '
            'والقائد بيتناوب بعدل';
      } else if (available.length < 2) {
        harmonyAr = 'مغني واحد متاح بس، فمفيش هارموني منفصل';
      } else {
        final List<SukoonGroupSingerV37> harmonyCandidates =
            available
                .where((SukoonGroupSingerV37 s) => s.singerId != lead.singerId)
                .toList()
              ..sort(
                (SukoonGroupSingerV37 a, SukoonGroupSingerV37 b) => compareLoad(
                  a,
                  b,
                  harmonyWords,
                  harmonyMs,
                  lastHarmonyOrder,
                ),
              );
        final SukoonGroupSingerV37 harmony = harmonyCandidates.first;
        harmonyId = harmony.singerId;
        harmonyWords[harmony.singerId] =
            harmonyWords[harmony.singerId]! + line.words.length;
        harmonyMs[harmony.singerId] =
            harmonyMs[harmony.singerId]! + (line.endMs - line.startMs);
        lastHarmonyOrder[harmony.singerId] = order;
        harmonyAr = 'الهارموني ${harmony.labelAr} بأقل حمل هارموني';
      }

      final Map<String, SukoonKaraokeRoleV37> roles =
          <String, SukoonKaraokeRoleV37>{
            for (final SukoonGroupSingerV37 s in singers)
              s.singerId: !s.available
                  ? SukoonKaraokeRoleV37.rest
                  : s.singerId == lead.singerId
                  ? SukoonKaraokeRoleV37.lead
                  : s.singerId == harmonyId
                  ? SukoonKaraokeRoleV37.harmony
                  : line.kind.isUnison
                  ? SukoonKaraokeRoleV37.unison
                  : SukoonKaraokeRoleV37.rest,
          };
      assignments.add(
        SukoonGroupLineAssignmentV37(
          line: line,
          leadSingerId: lead.singerId,
          harmonySingerId: harmonyId,
          rolesBySingerId: Map<String, SukoonKaraokeRoleV37>.unmodifiable(
            roles,
          ),
          explanationAr:
              'السطر ${_arabicDigits(line.lineIndex + 1)} '
              '(${line.kind.labelAr}، ${_arabicDigits(line.words.length)} '
              'كلمة): القائد ${lead.labelAr} لأنه كان أقل حمل قيادة '
              '(${_arabicDigits(leadWordsBefore)} كلمة قبل السطر ده) '
              'في التناوب العادل، و$harmonyAr.',
        ),
      );
    }

    final int totalLeadWords = leadWords.values.fold(
      0,
      (int sum, int v) => sum + v,
    );
    final List<SukoonSingerRoleLoadV37> loads = <SukoonSingerRoleLoadV37>[];
    for (final SukoonGroupSingerV37 singer in singers) {
      int leadLines = 0;
      int harmonyLines = 0;
      int unisonLines = 0;
      int restLines = 0;
      for (final SukoonGroupLineAssignmentV37 assignment in assignments) {
        switch (assignment.roleOf(singer.singerId)) {
          case SukoonKaraokeRoleV37.lead:
            leadLines++;
          case SukoonKaraokeRoleV37.harmony:
            harmonyLines++;
          case SukoonKaraokeRoleV37.unison:
            unisonLines++;
          case SukoonKaraokeRoleV37.rest:
            restLines++;
        }
      }
      final int share = totalLeadWords == 0
          ? 0
          : leadWords[singer.singerId]! * 1000 ~/ totalLeadWords;
      final SukoonSingerAlignmentReportV36? report = alignment.singerById(
        singer.singerId,
      );
      loads.add(
        SukoonSingerRoleLoadV37(
          singerId: singer.singerId,
          labelAr: singer.labelAr,
          available: singer.available,
          leadLines: leadLines,
          harmonyLines: harmonyLines,
          unisonLines: unisonLines,
          restLines: restLines,
          leadWords: leadWords[singer.singerId]!,
          leadMs: leadMs[singer.singerId]!,
          leadSharePermille: share,
          alignmentConfidencePermille: report?.confidencePermille,
          explanationAr: singer.available
              ? '${singer.labelAr}: قاد ${_arabicDigits(leadLines)} '
                    'سطر (${_arabicDigits(leadWords[singer.singerId]!)} '
                    'كلمة، ${_percentLabel(share)} من كلمات القيادة)، '
                    'هارموني ${_arabicDigits(harmonyLines)}، جماعي '
                    '${_arabicDigits(unisonLines)}، راحة '
                    '${_arabicDigits(restLines)}'
                    '${report == null ? '، ومفيش تقرير محاذاة ليه في v36 فتوقيتاته تقدير من حدود السطور' : '، وثقة محاذاته ${_percentLabel(report.confidencePermille)} (معروضة بس، ما فضّلتوش في التناوب)'}.'
              : '${singer.labelAr} مش متاح — ما خدش أي دور، '
                    'والاستبعاد معلن هنا مش صامت.',
        ),
      );
    }

    final SukoonGroupKaraokeDistributionV37 distribution =
        SukoonGroupKaraokeDistributionV37(
          titleAr: titleAr,
          singers: List<SukoonGroupSingerV37>.unmodifiable(singers),
          assignments: List<SukoonGroupLineAssignmentV37>.unmodifiable(
            assignments,
          ),
          loads: List<SukoonSingerRoleLoadV37>.unmodifiable(loads),
          alignment: alignment,
          explanationAr: '',
        );
    final List<String> excluded = distribution.excludedSingerIds;
    return SukoonGroupKaraokeDistributionV37(
      titleAr: titleAr,
      singers: distribution.singers,
      assignments: distribution.assignments,
      loads: distribution.loads,
      alignment: alignment,
      explanationAr:
          'اتوزعت ${_arabicDigits(assignments.length)} سطر على '
          '${_arabicDigits(available.length)} مغني متاح بالتناوب '
          'العادل (أقل حمل قيادة الأول: كلمات، بعدين مللي ثانية، '
          'بعدين الأقدم قيادة)'
          '${excluded.isEmpty ? '' : '، واتستبعد ${excluded.map(labelOf).join(' و')} عشان مش متاحين — معلن مش صامت'}. '
          'فرق حصص القيادة بين المتاحين '
          '${_percentLabel(distribution.leadShareSpreadPermille)} '
          'من كلمات القيادة، وكل مغني ليه ورقة كلمات متزامنة '
          'بأدواره وتوقيتات محاذاته هو.',
    );
  }
}

// ===========================================================================
// 3) Collective-consent dynamic pricing + audience fairness report
// ===========================================================================

/// Kinds of collective-pricing audit entries. The log is
/// append-only; refusals and gate flips are entries too — a
/// ledger with gaps is not a ledger.
enum SukoonCollectiveAuditKindV37 {
  collectiveDeclared,
  consentGranted,
  consentDeclined,
  consentRevoked,
  consentExpired,
  consentTransitionRefused,
  collectiveActivated,
  collectiveDeactivated,
  priceQuoted,
  priceRefused,
}

extension SukoonCollectiveAuditKindV37X on SukoonCollectiveAuditKindV37 {
  String get labelAr => switch (this) {
    SukoonCollectiveAuditKindV37.collectiveDeclared =>
      'إعلان الحدود وعتبة الموافقة الجماعية',
    SukoonCollectiveAuditKindV37.consentGranted => 'موافقة',
    SukoonCollectiveAuditKindV37.consentDeclined => 'رفض موافقة',
    SukoonCollectiveAuditKindV37.consentRevoked => 'سحب موافقة',
    SukoonCollectiveAuditKindV37.consentExpired => 'انتهاء موافقة',
    SukoonCollectiveAuditKindV37.consentTransitionRefused =>
      'انتقال موافقة مرفوض',
    SukoonCollectiveAuditKindV37.collectiveActivated =>
      'الموافقة الجماعية اكتملت — السعر المتحرك اشتغل',
    SukoonCollectiveAuditKindV37.collectiveDeactivated =>
      'الموافقة الجماعية نقصت — السعر المتحرك وقف',
    SukoonCollectiveAuditKindV37.priceQuoted => 'سعر معروض',
    SukoonCollectiveAuditKindV37.priceRefused => 'سعر مرفوض',
  };
}

/// One append-only audit entry: sequence, host minute, kind,
/// member, the collective gate facts, price/cap when relevant,
/// and the Arabic why.
class SukoonCollectiveAuditEntryV37 {
  const SukoonCollectiveAuditEntryV37({
    required this.sequence,
    required this.atMinute,
    required this.kind,
    required this.memberId,
    required this.consentState,
    required this.collectiveActive,
    required this.consentingCount,
    required this.pricePiastres,
    required this.effectiveCapPiastres,
    required this.explanationAr,
  });

  /// 1-based, gapless, in append order.
  final int sequence;
  final int atMinute;
  final SukoonCollectiveAuditKindV37 kind;
  final String? memberId;
  final SukoonPricingConsentStateV36? consentState;

  /// Whether the collective threshold was met at this entry.
  final bool collectiveActive;

  /// Live consenters in the roster at this entry.
  final int consentingCount;
  final int? pricePiastres;
  final int? effectiveCapPiastres;
  final String explanationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'sequence': sequence,
    'atMinute': atMinute,
    'kind': kind.name,
    'memberId': memberId,
    'consentState': consentState?.name,
    'collectiveActive': collectiveActive,
    'consentingCount': consentingCount,
    'pricePiastres': pricePiastres,
    'effectiveCapPiastres': effectiveCapPiastres,
    'explanationAr': explanationAr,
  };
}

/// The collective gate as it stands at one minute: how many of
/// the declared roster consent live, how many the declared
/// threshold requires, and whether dynamic pricing may move.
class SukoonCollectiveGateV37 {
  const SukoonCollectiveGateV37({
    required this.rosterCount,
    required this.consentingCount,
    required this.requiredCount,
    required this.thresholdPermille,
    required this.consentingPermille,
    required this.active,
    required this.explanationAr,
  });

  final int rosterCount;
  final int consentingCount;

  /// Smallest consenting count meeting the threshold:
  /// ceil(threshold‰ × roster ÷ ١٠٠٠), exact integer math.
  final int requiredCount;
  final int thresholdPermille;
  final int consentingPermille;
  final bool active;
  final String explanationAr;

  /// Consenters still needed; 0 when active.
  int get missingCount => active ? 0 : requiredCount - consentingCount;

  Map<String, Object?> toJson() => <String, Object?>{
    'rosterCount': rosterCount,
    'consentingCount': consentingCount,
    'requiredCount': requiredCount,
    'thresholdPermille': thresholdPermille,
    'consentingPermille': consentingPermille,
    'active': active,
    'missingCount': missingCount,
    'explanationAr': explanationAr,
  };
}

/// Result of a consent transition attempt.
class SukoonCollectiveConsentResultV37 {
  const SukoonCollectiveConsentResultV37({
    required this.success,
    required this.record,
    required this.gate,
    required this.explanationAr,
  });

  final bool success;
  final SukoonPricingConsentRecordV36 record;

  /// The collective gate after the attempt.
  final SukoonCollectiveGateV37 gate;
  final String explanationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'success': success,
    'record': record.toJson(),
    'gate': gate.toJson(),
    'explanationAr': explanationAr,
  };
}

/// One member's collective-consent price quote: exact piastres
/// or an honest refusal, with the gate facts that decided it.
class SukoonCollectivePriceQuoteV37 {
  const SukoonCollectivePriceQuoteV37({
    required this.success,
    required this.memberId,
    required this.inRoster,
    required this.consentState,
    required this.collectiveActive,
    required this.consentingCount,
    required this.rosterCount,
    required this.thresholdPermille,
    required this.dynamicApplied,
    required this.pricePiastres,
    required this.rawPiastres,
    required this.steppedPiastres,
    required this.effectiveCapPiastres,
    required this.bounds,
    required this.demandPermille,
    required this.waitlistLength,
    required this.boundHit,
    required this.explanationAr,
  });

  final bool success;
  final String memberId;

  /// False for someone outside the declared roster: they pay
  /// the base, declared — the collective never priced them.
  final bool inRoster;
  final SukoonPricingConsentStateV36 consentState;

  /// Whether the declared threshold was met for this quote.
  final bool collectiveActive;
  final int consentingCount;
  final int rosterCount;
  final int thresholdPermille;

  /// True only under live consent AND an active collective
  /// gate; otherwise the price is exactly the declared base.
  final bool dynamicApplied;

  /// Null only when refused (a personal cap no price can
  /// honour together with the declared bounds/base rule).
  final int? pricePiastres;
  final int rawPiastres;
  final int steppedPiastres;
  final int effectiveCapPiastres;
  final SukoonDeclaredPriceBoundsV36 bounds;
  final int demandPermille;
  final int waitlistLength;
  final SukoonPriceBoundHitV36 boundHit;
  final String explanationAr;

  bool get neverAboveCap =>
      pricePiastres == null || pricePiastres! <= effectiveCapPiastres;
  bool get neverAboveDeclaredCap =>
      pricePiastres == null || pricePiastres! <= bounds.ceilingPiastres;
  bool get withinBounds =>
      pricePiastres == null || bounds.contains(pricePiastres!);

  /// The no-consent promise, as a checkable fact.
  bool get baseWhenNoConsent =>
      consentState.allowsDynamic && collectiveActive && inRoster
      ? true
      : pricePiastres == null || pricePiastres == bounds.basePiastres;

  String get priceLabelAr =>
      pricePiastres == null ? 'مفيش سعر' : _piastresLabel(pricePiastres!);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV37Version,
    'success': success,
    'memberId': memberId,
    'inRoster': inRoster,
    'consentState': consentState.name,
    'collectiveActive': collectiveActive,
    'consentingCount': consentingCount,
    'rosterCount': rosterCount,
    'thresholdPermille': thresholdPermille,
    'dynamicApplied': dynamicApplied,
    'pricePiastres': pricePiastres,
    'rawPiastres': rawPiastres,
    'steppedPiastres': steppedPiastres,
    'effectiveCapPiastres': effectiveCapPiastres,
    'bounds': bounds.toJson(),
    'demandPermille': demandPermille,
    'waitlistLength': waitlistLength,
    'boundHit': boundHit.name,
    'neverAboveCap': neverAboveCap,
    'withinBounds': withinBounds,
    'explanationAr': explanationAr,
  };
}

/// The audience fairness report: anonymised aggregates over a
/// set of quotes — no member ids anywhere — so the audience
/// can judge the pricing without anyone's price being exposed.
class SukoonPricingFairnessReportV37 {
  const SukoonPricingFairnessReportV37({
    required this.atMinute,
    required this.bounds,
    required this.gate,
    required this.quoteCount,
    required this.pricedCount,
    required this.refusedCount,
    required this.dynamicCount,
    required this.basePriceCount,
    required this.countByPricePiastres,
    required this.minPricePiastres,
    required this.maxPricePiastres,
    required this.meanPricePiastres,
    required this.medianPricePiastres,
    required this.spreadPiastres,
    required this.spreadPermilleOfBase,
    required this.aboveBaseCount,
    required this.atBaseCount,
    required this.belowBaseCount,
    required this.giniPermille,
    required this.explanationAr,
  });

  final int atMinute;
  final SukoonDeclaredPriceBoundsV36 bounds;
  final SukoonCollectiveGateV37 gate;
  final int quoteCount;
  final int pricedCount;
  final int refusedCount;

  /// Quotes where dynamic pricing actually applied.
  final int dynamicCount;

  /// Quotes at exactly the declared base.
  final int basePriceCount;

  /// Price → how many paid it, ascending price order.
  final Map<int, int> countByPricePiastres;
  final int? minPricePiastres;
  final int? maxPricePiastres;
  final int? meanPricePiastres;
  final int? medianPricePiastres;
  final int spreadPiastres;

  /// (max − min) as per-mille of the base price.
  final int spreadPermilleOfBase;
  final int aboveBaseCount;
  final int atBaseCount;
  final int belowBaseCount;

  /// Integer Gini coefficient of quoted prices, per-mille:
  /// ٠ means everyone paid the same. Exact pairwise formula,
  /// no floats. A statistic, not a verdict — the report shows
  /// the distribution beside it.
  final int giniPermille;
  final String explanationAr;

  int _sharePermille(int count) =>
      pricedCount == 0 ? 0 : count * 1000 ~/ pricedCount;

  int get aboveBasePermille => _sharePermille(aboveBaseCount);
  int get atBasePermille => _sharePermille(atBaseCount);
  int get belowBasePermille => _sharePermille(belowBaseCount);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV37Version,
    'kind': 'sukoon-collective-pricing-fairness',
    'atMinute': atMinute,
    'bounds': bounds.toJson(),
    'gate': gate.toJson(),
    'quoteCount': quoteCount,
    'pricedCount': pricedCount,
    'refusedCount': refusedCount,
    'dynamicCount': dynamicCount,
    'basePriceCount': basePriceCount,
    'countByPricePiastres': <String, Object?>{
      for (final MapEntry<int, int> e in countByPricePiastres.entries)
        '${e.key}': e.value,
    },
    'minPricePiastres': minPricePiastres,
    'maxPricePiastres': maxPricePiastres,
    'meanPricePiastres': meanPricePiastres,
    'medianPricePiastres': medianPricePiastres,
    'spreadPiastres': spreadPiastres,
    'spreadPermilleOfBase': spreadPermilleOfBase,
    'aboveBaseCount': aboveBaseCount,
    'atBaseCount': atBaseCount,
    'belowBaseCount': belowBaseCount,
    'aboveBasePermille': aboveBasePermille,
    'atBasePermille': atBasePermille,
    'belowBasePermille': belowBasePermille,
    'giniPermille': giniPermille,
    'explanationAr': explanationAr,
  };

  String exportJson() => const JsonEncoder.withIndent('  ').convert(toJson());

  /// Audience-facing text: the declared bounds and threshold,
  /// the gate status, and the anonymised distribution. No
  /// member ids — nobody's individual price is exposed.
  String exportAudienceText() {
    final StringBuffer out = StringBuffer()
      ..writeln('# sukoon-collective-pricing-fairness v$sukoonSmartV37Version')
      ..writeln(
        '# bounds base=${bounds.basePiastres} '
        'floor=${bounds.floorPiastres} cap=${bounds.ceilingPiastres} '
        'thresholdPermille=${gate.thresholdPermille} '
        'roster=${gate.rosterCount} consenting=${gate.consentingCount} '
        'collectiveActive=${gate.active}',
      )
      ..writeln(explanationAr);
    for (final MapEntry<int, int> e in countByPricePiastres.entries) {
      out.writeln(
        'PRICE piastres=${e.key} count=${e.value} '
        'sharePermille=${_sharePermille(e.value)}',
      );
    }
    return out.toString();
  }
}

/// Dynamic pricing gated by collective consent.
///
/// Declared up front, as the first audit entry: the price
/// bounds (floor/base/ceiling cap, exact integer piastres), the
/// audience roster, and the consent threshold — the per-mille
/// of the roster whose live consent switches dynamic pricing
/// on. Stated rule (inspectable, integer math): the gate is
/// active exactly when `consenting × ١٠٠٠ ≥ threshold‰ ×
/// roster`. While inactive, EVERYONE pays the declared base —
/// consenters included — and each quote declares the missing
/// consenters. While active, a consenting member's price moves
/// as in v36 (demand adjustment base × (demand‰ − ٥٠٠) ÷ ٢٠٠٠,
/// waitlist base × min(waitlist, ٢٠) ÷ ٢٠٠), is stepped, then
/// clamped LAST to [floor, effective cap], so no input or
/// rounding can land above the cap; a non-consenting or
/// non-roster member still pays exactly the base. A personal
/// cap no price can honour with the bounds (below the floor,
/// or below the base while the gate is off) refuses the quote
/// rather than breaking either promise. Revocations/expiries
/// that drop consent below the threshold switch the gate off
/// for later quotes; past quotes stand and the flip is audited.
///
/// Every consent transition, gate flip and quote/refusal
/// appends to the audit log; [exportAuditJson] /
/// [exportAuditText] are deterministic byte-for-byte for the
/// same history. Capturing real consent is the host's job; this
/// engine records the states it is told and invents none.
class SukoonCollectiveConsentPricingV37 {
  SukoonCollectiveConsentPricingV37({
    required this.bounds,
    required List<String> rosterMemberIds,
    required this.thresholdPermille,
    required int declaredAtMinute,
    this.stepPiastres = 100,
  }) : rosterMemberIds = List<String>.unmodifiable(
         List<String>.of(rosterMemberIds)..sort(),
       ) {
    if (!bounds.isWellFormed) {
      throw ArgumentError(
        'حدود السعر المعلنة مش سليمة: أساس '
        '${_arabicDigits(bounds.basePiastres)} وحد أدنى '
        '${_arabicDigits(bounds.floorPiastres)} وسقف '
        '${_arabicDigits(bounds.ceilingPiastres)} قرش — لازم '
        'الأدنى ≤ الأساس ≤ السقف ومفيش سعر سالب.',
      );
    }
    if (thresholdPermille <= 0 || thresholdPermille > 1000) {
      throw ArgumentError(
        'عتبة الموافقة الجماعية لازم تبقى ١..١٠٠٠‰ من الجمهور '
        'المعلن — وصلنا ${_arabicDigits(thresholdPermille)}‰. '
        'عتبة صفر معناها سعر متحرك من غير موافقة حد، وده مش '
        'موافقة جماعية.',
      );
    }
    if (this.rosterMemberIds.isEmpty) {
      throw ArgumentError(
        'قائمة الجمهور فاضية — الموافقة الجماعية لازم جمهور '
        'معلن تتحسب منه العتبة.',
      );
    }
    for (int i = 0; i < this.rosterMemberIds.length; i++) {
      _checkId(this.rosterMemberIds[i], 'العضو');
      if (i > 0 && this.rosterMemberIds[i] == this.rosterMemberIds[i - 1]) {
        throw ArgumentError(
          'العضو «${this.rosterMemberIds[i]}» مكرر في قائمة '
          'الجمهور — كل عضو صوت واحد في العتبة.',
        );
      }
    }
    if (stepPiastres <= 0) {
      throw ArgumentError(
        'خطوة السعر لازم تبقى أكبر من صفر قرش — وصلنا '
        '${_arabicDigits(stepPiastres)}.',
      );
    }
    _appendAudit(
      atMinute: declaredAtMinute,
      kind: SukoonCollectiveAuditKindV37.collectiveDeclared,
      memberId: null,
      consentState: null,
      gate: gateAt(declaredAtMinute),
      pricePiastres: bounds.basePiastres,
      effectiveCapPiastres: bounds.ceilingPiastres,
      explanationAr:
          'اتعلن قبل أي حركة سعر: الحدود ${bounds.labelAr}، '
          'وخطوة التقريب ${_piastresLabel(stepPiastres)}، '
          'والجمهور ${_arabicDigits(this.rosterMemberIds.length)} '
          'عضو، وعتبة الموافقة الجماعية '
          '${_percentLabel(thresholdPermille)} منهم '
          '(${_arabicDigits(requiredConsentingCount)} موافقة حية '
          'على الأقل). قبل ما العتبة تكتمل الكل على الأساس '
          'المعلن ${_piastresLabel(bounds.basePiastres)} حتى '
          'الموافقين، وبعدها السعر ما يعديش السقف المعلن أبدًا '
          'وما يتحركش غير للموافقين.',
    );
  }

  final SukoonDeclaredPriceBoundsV36 bounds;

  /// The declared audience, sorted by member id. Only roster
  /// members count toward the threshold or can consent.
  final List<String> rosterMemberIds;

  /// Declared consent threshold, per-mille of the roster.
  final int thresholdPermille;
  final int stepPiastres;

  final Map<String, SukoonPricingConsentRecordV36> _records =
      <String, SukoonPricingConsentRecordV36>{};
  final List<SukoonCollectiveAuditEntryV37> _audit =
      <SukoonCollectiveAuditEntryV37>[];
  bool _lastKnownGateActive = false;

  /// Smallest live-consenting count meeting the threshold:
  /// ceil(threshold‰ × roster ÷ ١٠٠٠).
  int get requiredConsentingCount =>
      (thresholdPermille * rosterMemberIds.length + 999) ~/ 1000;

  bool isInRoster(String memberId) => rosterMemberIds.contains(memberId);

  List<SukoonCollectiveAuditEntryV37> get auditLog =>
      List<SukoonCollectiveAuditEntryV37>.unmodifiable(_audit);

  /// Consent records sorted by member id (deterministic).
  List<SukoonPricingConsentRecordV36> get records {
    final List<SukoonPricingConsentRecordV36> list = _records.values.toList()
      ..sort(
        (SukoonPricingConsentRecordV36 a, SukoonPricingConsentRecordV36 b) =>
            a.memberId.compareTo(b.memberId),
      );
    return List<SukoonPricingConsentRecordV36>.unmodifiable(list);
  }

  SukoonPricingConsentRecordV36 recordFor(String memberId) =>
      _records[memberId] ??
      SukoonPricingConsentRecordV36(
        memberId: memberId,
        state: SukoonPricingConsentStateV36.notAsked,
        updatedAtMinute: 0,
      );

  int _consentingCountAt(int atMinute) {
    int count = 0;
    for (final String memberId in rosterMemberIds) {
      if (recordFor(memberId).effectiveStateAt(atMinute).allowsDynamic) {
        count++;
      }
    }
    return count;
  }

  /// The collective gate at [atMinute]. Pure: reading never
  /// mutates records or the audit log.
  SukoonCollectiveGateV37 gateAt(int atMinute) {
    final int roster = rosterMemberIds.length;
    final int consenting = _consentingCountAt(atMinute);
    final int required = requiredConsentingCount;
    final bool active = consenting * 1000 >= thresholdPermille * roster;
    final int permille = consenting * 1000 ~/ roster;
    return SukoonCollectiveGateV37(
      rosterCount: roster,
      consentingCount: consenting,
      requiredCount: required,
      thresholdPermille: thresholdPermille,
      consentingPermille: permille,
      active: active,
      explanationAr: active
          ? 'الموافقة الجماعية مكتملة: ${_arabicDigits(consenting)} '
                'من ${_arabicDigits(roster)} موافقتهم حية '
                '(${_percentLabel(permille)}) والعتبة المعلنة '
                '${_percentLabel(thresholdPermille)} '
                '(${_arabicDigits(required)} على الأقل) — السعر '
                'المتحرك شغال للموافقين بس، والباقي على الأساس.'
          : 'الموافقة الجماعية لسه ما اكتملتش: '
                '${_arabicDigits(consenting)} من '
                '${_arabicDigits(roster)} موافقتهم حية '
                '(${_percentLabel(permille)}) والعتبة المعلنة '
                '${_percentLabel(thresholdPermille)} '
                '(${_arabicDigits(required)} على الأقل)، ناقص '
                '${_arabicDigits(required - consenting)} موافقة — '
                'الكل على الأساس المعلن '
                '${_piastresLabel(bounds.basePiastres)} حتى '
                'الموافقين.',
    );
  }

  void _appendAudit({
    required int atMinute,
    required SukoonCollectiveAuditKindV37 kind,
    required String? memberId,
    required SukoonPricingConsentStateV36? consentState,
    required SukoonCollectiveGateV37 gate,
    required int? pricePiastres,
    required int? effectiveCapPiastres,
    required String explanationAr,
  }) {
    _audit.add(
      SukoonCollectiveAuditEntryV37(
        sequence: _audit.length + 1,
        atMinute: atMinute,
        kind: kind,
        memberId: memberId,
        consentState: consentState,
        collectiveActive: gate.active,
        consentingCount: gate.consentingCount,
        pricePiastres: pricePiastres,
        effectiveCapPiastres: effectiveCapPiastres,
        explanationAr: explanationAr,
      ),
    );
  }

  /// Audits a gate flip since the last known state, if any.
  /// Called after consent changes and before quotes, so expiry
  /// by passing time is declared at the first quote it affects.
  SukoonCollectiveGateV37 _noteGateFlip(int atMinute) {
    final SukoonCollectiveGateV37 gate = gateAt(atMinute);
    if (gate.active != _lastKnownGateActive) {
      _lastKnownGateActive = gate.active;
      _appendAudit(
        atMinute: atMinute,
        kind: gate.active
            ? SukoonCollectiveAuditKindV37.collectiveActivated
            : SukoonCollectiveAuditKindV37.collectiveDeactivated,
        memberId: null,
        consentState: null,
        gate: gate,
        pricePiastres: bounds.basePiastres,
        effectiveCapPiastres: bounds.ceilingPiastres,
        explanationAr: gate.active
            ? 'العتبة اكتملت عند الدقيقة ${_arabicDigits(atMinute)}: '
                  '${gate.explanationAr} من هنا الأسعار المتحركة '
                  'للموافقين بس وجوه الحدود المعلنة.'
            : 'الموافقة نقصت عن العتبة عند الدقيقة '
                  '${_arabicDigits(atMinute)}: ${gate.explanationAr} '
                  'الأسعار اللي جاية كلها على الأساس، والأسعار '
                  'اللي فاتت ما بتتغيّرش بأثر رجعي لكنها متسجلة.',
      );
    }
    return gate;
  }

  SukoonCollectiveConsentResultV37 _refusedTransition(
    String memberId,
    int atMinute,
    String explanationAr,
  ) {
    final SukoonCollectiveGateV37 gate = gateAt(atMinute);
    _appendAudit(
      atMinute: atMinute,
      kind: SukoonCollectiveAuditKindV37.consentTransitionRefused,
      memberId: memberId,
      consentState: recordFor(memberId).effectiveStateAt(atMinute),
      gate: gate,
      pricePiastres: null,
      effectiveCapPiastres: bounds.ceilingPiastres,
      explanationAr: explanationAr,
    );
    return SukoonCollectiveConsentResultV37(
      success: false,
      record: recordFor(memberId),
      gate: gate,
      explanationAr: explanationAr,
    );
  }

  /// Record a roster member's consent, optionally with their
  /// own cap and/or an expiry minute. Non-roster consent is
  /// refused and logged: the collective is the declared roster.
  SukoonCollectiveConsentResultV37 grant({
    required String memberId,
    required int atMinute,
    int? personalCapPiastres,
    int? validUntilMinute,
  }) {
    _checkId(memberId, 'العضو');
    if (personalCapPiastres != null && personalCapPiastres <= 0) {
      throw ArgumentError(
        'السقف الشخصي لازم يبقى أكبر من صفر قرش — وصلنا '
        '${_arabicDigits(personalCapPiastres)}.',
      );
    }
    if (validUntilMinute != null && validUntilMinute <= atMinute) {
      throw ArgumentError(
        'موافقة بتنتهي قبل ما تبدأ مش موافقة: الانتهاء '
        '${_arabicDigits(validUntilMinute)} والآن '
        '${_arabicDigits(atMinute)}.',
      );
    }
    if (!isInRoster(memberId)) {
      return _refusedTransition(
        memberId,
        atMinute,
        'موافقة «$memberId» اترفضت: مش في قائمة الجمهور المعلنة '
        '(${_arabicDigits(rosterMemberIds.length)} عضو)، فصوته '
        'ما بيتحسبش في العتبة وسعره الأساس المعلن. القائمة '
        'تتغيّر بإعلان جديد، مش بموافقة من بره.',
      );
    }
    final SukoonPricingConsentRecordV36 previous = recordFor(memberId);
    final SukoonPricingConsentStateV36 state = personalCapPiastres == null
        ? SukoonPricingConsentStateV36.granted
        : SukoonPricingConsentStateV36.grantedWithCap;
    final SukoonPricingConsentRecordV36 record = SukoonPricingConsentRecordV36(
      memberId: memberId,
      state: state,
      updatedAtMinute: atMinute,
      personalCapPiastres: personalCapPiastres,
      validUntilMinute: validUntilMinute,
    );
    _records[memberId] = record;
    final int effectiveCap = personalCapPiastres == null
        ? bounds.ceilingPiastres
        : (personalCapPiastres < bounds.ceilingPiastres
              ? personalCapPiastres
              : bounds.ceilingPiastres);
    final SukoonCollectiveGateV37 gate = gateAt(atMinute);
    final String explanationAr =
        'العضو «$memberId» ${state.labelAr}'
        '${personalCapPiastres == null ? '، والسقف اللي بيحكمه هو السقف المعلن ${_piastresLabel(bounds.ceilingPiastres)}' : ' بسقف شخصي ${_piastresLabel(personalCapPiastres)}${personalCapPiastres > bounds.ceilingPiastres ? ' — أعلى من السقف المعلن، فالمعلن هو اللي بيحكم: ${_piastresLabel(bounds.ceilingPiastres)}' : ''}'}'
        '${validUntilMinute == null ? '' : '، والموافقة حية لحد الدقيقة ${_arabicDigits(validUntilMinute)}'}'
        '. الحالة قبلها: ${previous.effectiveStateAt(atMinute).labelAr}. '
        '${gate.explanationAr}';
    _appendAudit(
      atMinute: atMinute,
      kind: SukoonCollectiveAuditKindV37.consentGranted,
      memberId: memberId,
      consentState: state,
      gate: gate,
      pricePiastres: null,
      effectiveCapPiastres: effectiveCap,
      explanationAr: explanationAr,
    );
    final SukoonCollectiveGateV37 afterFlip = _noteGateFlip(atMinute);
    return SukoonCollectiveConsentResultV37(
      success: true,
      record: record,
      gate: afterFlip,
      explanationAr: explanationAr,
    );
  }

  /// Record a refusal. A declined member pays the base, always,
  /// and does not count toward the threshold.
  SukoonCollectiveConsentResultV37 decline({
    required String memberId,
    required int atMinute,
  }) {
    _checkId(memberId, 'العضو');
    if (!isInRoster(memberId)) {
      return _refusedTransition(
        memberId,
        atMinute,
        'رفض «$memberId» ما اتسجلش كحالة: مش في قائمة الجمهور '
        'المعلنة، وسعره الأساس المعلن على أي حال.',
      );
    }
    final SukoonPricingConsentRecordV36 record = SukoonPricingConsentRecordV36(
      memberId: memberId,
      state: SukoonPricingConsentStateV36.declined,
      updatedAtMinute: atMinute,
    );
    _records[memberId] = record;
    final SukoonCollectiveGateV37 gate = gateAt(atMinute);
    final String explanationAr =
        'العضو «$memberId» رفض السعر المتحرك — سعره هيفضل '
        'الأساس المعلن ${_piastresLabel(bounds.basePiastres)} '
        'مهما الطلب علي، وصوته مش محسوب في العتبة. '
        '${gate.explanationAr}';
    _appendAudit(
      atMinute: atMinute,
      kind: SukoonCollectiveAuditKindV37.consentDeclined,
      memberId: memberId,
      consentState: SukoonPricingConsentStateV36.declined,
      gate: gate,
      pricePiastres: bounds.basePiastres,
      effectiveCapPiastres: bounds.ceilingPiastres,
      explanationAr: explanationAr,
    );
    final SukoonCollectiveGateV37 afterFlip = _noteGateFlip(atMinute);
    return SukoonCollectiveConsentResultV37(
      success: true,
      record: record,
      gate: afterFlip,
      explanationAr: explanationAr,
    );
  }

  /// Withdraw consent. Refused (and logged) when there is no
  /// live consent to withdraw. A withdrawal that drops the
  /// collective below its threshold switches dynamic pricing
  /// off for later quotes, audited as a gate flip.
  SukoonCollectiveConsentResultV37 revoke({
    required String memberId,
    required int atMinute,
  }) {
    _checkId(memberId, 'العضو');
    final SukoonPricingConsentRecordV36 previous = recordFor(memberId);
    final SukoonPricingConsentStateV36 effective = previous.effectiveStateAt(
      atMinute,
    );
    if (!isInRoster(memberId) || !effective.allowsDynamic) {
      return _refusedTransition(
        memberId,
        atMinute,
        'سحب موافقة «$memberId» اترفض: '
        '${isInRoster(memberId) ? 'حالته ${effective.labelAr}، مفيش موافقة حية تتسحب' : 'مش في قائمة الجمهور المعلنة أصلًا'}. '
        'الحالة زي ما هي، والمحاولة متسجلة.',
      );
    }
    final SukoonPricingConsentRecordV36 record = SukoonPricingConsentRecordV36(
      memberId: memberId,
      state: SukoonPricingConsentStateV36.revoked,
      updatedAtMinute: atMinute,
    );
    _records[memberId] = record;
    final SukoonCollectiveGateV37 gate = gateAt(atMinute);
    final String explanationAr =
        'العضو «$memberId» سحب موافقته — من دلوقتي سعره الأساس '
        'المعلن ${_piastresLabel(bounds.basePiastres)}، وأي سعر '
        'متحرك سابق ما بيتلغيش بأثر رجعي لكنه متسجل. '
        '${gate.explanationAr}';
    _appendAudit(
      atMinute: atMinute,
      kind: SukoonCollectiveAuditKindV37.consentRevoked,
      memberId: memberId,
      consentState: SukoonPricingConsentStateV36.revoked,
      gate: gate,
      pricePiastres: bounds.basePiastres,
      effectiveCapPiastres: bounds.ceilingPiastres,
      explanationAr: explanationAr,
    );
    final SukoonCollectiveGateV37 afterFlip = _noteGateFlip(atMinute);
    return SukoonCollectiveConsentResultV37(
      success: true,
      record: record,
      gate: afterFlip,
      explanationAr: explanationAr,
    );
  }

  /// Materialise expiries at [atMinute]: live consents past
  /// their validity become expired records, one audit entry
  /// each, in member-id order, then any gate flip is audited.
  /// Returns how many expired. (Quotes already treat them as
  /// expired without this sweep; the sweep states it in the log.)
  int expireSweep({required int atMinute}) {
    int expired = 0;
    for (final SukoonPricingConsentRecordV36 record in records) {
      if (record.state.allowsDynamic &&
          record.validUntilMinute != null &&
          atMinute >= record.validUntilMinute!) {
        _records[record.memberId] = SukoonPricingConsentRecordV36(
          memberId: record.memberId,
          state: SukoonPricingConsentStateV36.expired,
          updatedAtMinute: atMinute,
          personalCapPiastres: record.personalCapPiastres,
          validUntilMinute: record.validUntilMinute,
        );
        expired++;
        _appendAudit(
          atMinute: atMinute,
          kind: SukoonCollectiveAuditKindV37.consentExpired,
          memberId: record.memberId,
          consentState: SukoonPricingConsentStateV36.expired,
          gate: gateAt(atMinute),
          pricePiastres: bounds.basePiastres,
          effectiveCapPiastres: bounds.ceilingPiastres,
          explanationAr:
              'موافقة «${record.memberId}» انتهت عند الدقيقة '
              '${_arabicDigits(record.validUntilMinute!)} — سعره '
              'رجع للأساس المعلن '
              '${_piastresLabel(bounds.basePiastres)} وصوته خرج من '
              'حساب العتبة لحد ما يوافق من جديد.',
        );
      }
    }
    if (expired > 0) _noteGateFlip(atMinute);
    return expired;
  }

  /// Quote one member at the host-stated demand. Appends exactly
  /// one quote/refusal audit entry, plus a gate-flip entry first
  /// when passing time (expiry) flipped the collective gate.
  SukoonCollectivePriceQuoteV37 quote({
    required String memberId,
    required int atMinute,
    required int demandPermille,
    int waitlistLength = 0,
  }) {
    final SukoonCollectiveGateV37 gate = _noteGateFlip(atMinute);
    return _quoteWithGate(
      memberId: memberId,
      atMinute: atMinute,
      demandPermille: demandPermille,
      waitlistLength: waitlistLength,
      gate: gate,
    );
  }

  SukoonCollectivePriceQuoteV37 _quoteWithGate({
    required String memberId,
    required int atMinute,
    required int demandPermille,
    required int waitlistLength,
    required SukoonCollectiveGateV37 gate,
  }) {
    _checkId(memberId, 'العضو');
    final bool inRoster = isInRoster(memberId);
    final SukoonPricingConsentRecordV36 record = recordFor(memberId);
    final SukoonPricingConsentStateV36 state = inRoster
        ? record.effectiveStateAt(atMinute)
        : SukoonPricingConsentStateV36.notAsked;
    final int demand = _clampInt(demandPermille, 0, 1000);
    final int waitlist = waitlistLength < 0 ? 0 : waitlistLength;
    final String clampAr = demand != demandPermille
        ? ' (الطلب وصل ${_arabicDigits(demandPermille)}‰ واتثبت '
              'عند ${_arabicDigits(demand)}‰)'
        : '';
    final int? personalCap =
        state == SukoonPricingConsentStateV36.grantedWithCap
        ? record.personalCapPiastres
        : null;
    final int effectiveCap = personalCap == null
        ? bounds.ceilingPiastres
        : (personalCap < bounds.ceilingPiastres
              ? personalCap
              : bounds.ceilingPiastres);

    SukoonCollectivePriceQuoteV37 refuse(String explanationAr) {
      _appendAudit(
        atMinute: atMinute,
        kind: SukoonCollectiveAuditKindV37.priceRefused,
        memberId: memberId,
        consentState: state,
        gate: gate,
        pricePiastres: null,
        effectiveCapPiastres: effectiveCap,
        explanationAr: explanationAr,
      );
      return SukoonCollectivePriceQuoteV37(
        success: false,
        memberId: memberId,
        inRoster: inRoster,
        consentState: state,
        collectiveActive: gate.active,
        consentingCount: gate.consentingCount,
        rosterCount: gate.rosterCount,
        thresholdPermille: thresholdPermille,
        dynamicApplied: false,
        pricePiastres: null,
        rawPiastres: bounds.basePiastres,
        steppedPiastres: bounds.basePiastres,
        effectiveCapPiastres: effectiveCap,
        bounds: bounds,
        demandPermille: demand,
        waitlistLength: waitlist,
        boundHit: SukoonPriceBoundHitV36.personalCap,
        explanationAr: explanationAr,
      );
    }

    // A personal cap below the floor can never be honoured
    // together with the declared bounds, gate or no gate.
    if (personalCap != null && effectiveCap < bounds.floorPiastres) {
      return refuse(
        'مفيش سعر لـ«$memberId»: سقفه الشخصي '
        '${_piastresLabel(effectiveCap)} أقل من الحد الأدنى '
        'المعلن ${_piastresLabel(bounds.floorPiastres)} — أي سعر '
        'هيكسر حد من الاتنين، فالعرض اترفض بدل ما نكسر وعد. '
        'يرفع سقفه أو البائع ينزّل حده الأدنى، بقرار معلن.',
      );
    }

    final bool dynamicAllowed = inRoster && state.allowsDynamic && gate.active;
    if (!dynamicAllowed) {
      // Gate off means base for everyone — but a personal cap
      // below the base cannot be honoured by the base price,
      // so that quote refuses instead of breaking the cap.
      if (personalCap != null && personalCap < bounds.basePiastres) {
        return refuse(
          'مفيش سعر لـ«$memberId» دلوقتي: سقفه الشخصي '
          '${_piastresLabel(personalCap)} أقل من الأساس المعلن '
          '${_piastresLabel(bounds.basePiastres)}، والموافقة '
          'الجماعية ${gate.active ? 'مكتملة' : 'لسه ما اكتملتش'} '
          'فمفيش سعر متحرك ينزل بيه تحت الأساس — العرض اترفض '
          'بدل ما نكسر سقفه. ${gate.explanationAr}',
        );
      }
      final String whyAr = !inRoster
          ? 'مش في قائمة الجمهور المعلنة، فالموافقة الجماعية ما '
                'سعّرتهوش أصلًا'
          : !state.allowsDynamic
          ? 'حالته ${state.labelAr}، فالسعر المتحرك ما اتطبقش '
                'عليه مهما كان الطلب'
          : 'وافق، بس الموافقة الجماعية لسه ما اكتملتش '
                '(${_arabicDigits(gate.consentingCount)} من '
                '${_arabicDigits(gate.rosterCount)} والعتبة '
                '${_percentLabel(thresholdPermille)}، ناقص '
                '${_arabicDigits(gate.missingCount)} موافقة) فحتى '
                'الموافقين على الأساس لحد ما تكتمل';
      final String explanationAr =
          'سعر «$memberId» هو الأساس المعلن '
          '${_piastresLabel(bounds.basePiastres)}: $whyAr. الطلب '
          '${_percentLabel(demand)}$clampAr ما حرّكش حاجة، '
          'والسقف المعلن ${_piastresLabel(bounds.ceilingPiastres)} '
          'ما اتعداش.';
      _appendAudit(
        atMinute: atMinute,
        kind: SukoonCollectiveAuditKindV37.priceQuoted,
        memberId: memberId,
        consentState: state,
        gate: gate,
        pricePiastres: bounds.basePiastres,
        effectiveCapPiastres: effectiveCap,
        explanationAr: explanationAr,
      );
      return SukoonCollectivePriceQuoteV37(
        success: true,
        memberId: memberId,
        inRoster: inRoster,
        consentState: state,
        collectiveActive: gate.active,
        consentingCount: gate.consentingCount,
        rosterCount: gate.rosterCount,
        thresholdPermille: thresholdPermille,
        dynamicApplied: false,
        pricePiastres: bounds.basePiastres,
        rawPiastres: bounds.basePiastres,
        steppedPiastres: bounds.basePiastres,
        effectiveCapPiastres: effectiveCap,
        bounds: bounds,
        demandPermille: demand,
        waitlistLength: waitlist,
        boundHit: SukoonPriceBoundHitV36.none,
        explanationAr: explanationAr,
      );
    }

    final int demandAdjustment = bounds.basePiastres * (demand - 500) ~/ 2000;
    final int waitlistAdjustment =
        bounds.basePiastres * (waitlist > 20 ? 20 : waitlist) ~/ 200;
    final int raw = bounds.basePiastres + demandAdjustment + waitlistAdjustment;
    final int stepped = _roundDiv(raw, stepPiastres) * stepPiastres;
    // Clamp LAST: the never-above-cap guarantee lives here.
    final int price = bounds.clampPrice(
      stepped,
      effectiveCapPiastres: effectiveCap,
    );
    final SukoonPriceBoundHitV36 boundHit = stepped > effectiveCap
        ? (personalCap != null &&
                  effectiveCap == personalCap &&
                  personalCap < bounds.ceilingPiastres
              ? SukoonPriceBoundHitV36.personalCap
              : SukoonPriceBoundHitV36.declaredCap)
        : (stepped < bounds.floorPiastres
              ? SukoonPriceBoundHitV36.floor
              : SukoonPriceBoundHitV36.none);
    final String explanationAr =
        'سعر «$memberId» ${_piastresLabel(price)} بموافقته '
        '(${state.labelAr}) وبموافقة جماعية مكتملة '
        '(${_arabicDigits(gate.consentingCount)} من '
        '${_arabicDigits(gate.rosterCount)}، العتبة '
        '${_percentLabel(thresholdPermille)}): الأساس '
        '${_piastresLabel(bounds.basePiastres)} + تعديل طلب '
        '${_arabicDigits(demandAdjustment)} قرش (طلب '
        '${_percentLabel(demand)}$clampAr) + تعديل قائمة انتظار '
        '${_arabicDigits(waitlistAdjustment)} قرش '
        '(${_arabicDigits(waitlist)} في الانتظار) = خام '
        '${_arabicDigits(raw)} قرش، اتقرب لخطوة '
        '${_piastresLabel(stepPiastres)} فبقى '
        '${_arabicDigits(stepped)}، واتثبت أخيرًا جوه '
        '${_piastresLabel(bounds.floorPiastres)}..'
        '${_piastresLabel(effectiveCap)} — ${boundHit.labelAr}، '
        'والسقف ما اتعداش.';
    _appendAudit(
      atMinute: atMinute,
      kind: SukoonCollectiveAuditKindV37.priceQuoted,
      memberId: memberId,
      consentState: state,
      gate: gate,
      pricePiastres: price,
      effectiveCapPiastres: effectiveCap,
      explanationAr: explanationAr,
    );
    return SukoonCollectivePriceQuoteV37(
      success: true,
      memberId: memberId,
      inRoster: inRoster,
      consentState: state,
      collectiveActive: gate.active,
      consentingCount: gate.consentingCount,
      rosterCount: gate.rosterCount,
      thresholdPermille: thresholdPermille,
      dynamicApplied: true,
      pricePiastres: price,
      rawPiastres: raw,
      steppedPiastres: stepped,
      effectiveCapPiastres: effectiveCap,
      bounds: bounds,
      demandPermille: demand,
      waitlistLength: waitlist,
      boundHit: boundHit,
      explanationAr: explanationAr,
    );
  }

  /// Quote many members under ONE gate snapshot, so a batch can
  /// never straddle a threshold flip. Member ids are sorted
  /// first, so audit order does not depend on host listing
  /// order. Duplicates throw.
  List<SukoonCollectivePriceQuoteV37> quoteAudience({
    required List<String> memberIds,
    required int atMinute,
    required int demandPermille,
    int waitlistLength = 0,
  }) {
    final List<String> sorted = List<String>.of(memberIds)..sort();
    for (int i = 1; i < sorted.length; i++) {
      if (sorted[i] == sorted[i - 1]) {
        throw ArgumentError(
          'العضو «${sorted[i]}» مكرر في طلب الأسعار — كل عضو '
          'سعر واحد في الطلب الواحد.',
        );
      }
    }
    final SukoonCollectiveGateV37 gate = _noteGateFlip(atMinute);
    return <SukoonCollectivePriceQuoteV37>[
      for (final String id in sorted)
        _quoteWithGate(
          memberId: id,
          atMinute: atMinute,
          demandPermille: demandPermille,
          waitlistLength: waitlistLength,
          gate: gate,
        ),
    ];
  }

  /// The anonymised fairness report over [quotes] (typically one
  /// [quoteAudience] batch). Pure read: appends nothing.
  SukoonPricingFairnessReportV37 fairnessReport({
    required List<SukoonCollectivePriceQuoteV37> quotes,
    required int atMinute,
  }) {
    final SukoonCollectiveGateV37 gate = gateAt(atMinute);
    final List<int> prices = <int>[
      for (final SukoonCollectivePriceQuoteV37 q in quotes)
        if (q.pricePiastres != null) q.pricePiastres!,
    ]..sort();
    final int refused = quotes.length - prices.length;
    final int dynamicCount = quotes
        .where((SukoonCollectivePriceQuoteV37 q) => q.dynamicApplied)
        .length;
    final Map<int, int> countByPrice = <int, int>{};
    int aboveBase = 0;
    int atBase = 0;
    int belowBase = 0;
    int sum = 0;
    for (final int price in prices) {
      countByPrice[price] = (countByPrice[price] ?? 0) + 1;
      sum += price;
      if (price > bounds.basePiastres) {
        aboveBase++;
      } else if (price < bounds.basePiastres) {
        belowBase++;
      } else {
        atBase++;
      }
    }
    final int? minPrice = prices.isEmpty ? null : prices.first;
    final int? maxPrice = prices.isEmpty ? null : prices.last;
    final int? meanPrice = prices.isEmpty
        ? null
        : _roundDiv(sum, prices.length);
    final int? medianPrice = prices.isEmpty
        ? null
        : (prices.length.isOdd
              ? prices[prices.length ~/ 2]
              : _roundDiv(
                  prices[prices.length ~/ 2 - 1] + prices[prices.length ~/ 2],
                  2,
                ));
    final int spread = minPrice == null || maxPrice == null
        ? 0
        : maxPrice - minPrice;
    final int spreadPermille = bounds.basePiastres == 0
        ? 0
        : spread * 1000 ~/ bounds.basePiastres;
    int pairwise = 0;
    for (int i = 0; i < prices.length; i++) {
      for (int j = 0; j < prices.length; j++) {
        pairwise += (prices[i] - prices[j]).abs();
      }
    }
    final int gini = prices.isEmpty || sum == 0
        ? 0
        : pairwise * 1000 ~/ (2 * prices.length * sum);

    final String explanationAr = prices.isEmpty
        ? 'مفيش أسعار معروضة في التقرير ده '
              '(${_arabicDigits(refused)} عرض مرفوض) — مفيش توزيع '
              'يتقاس. ${gate.explanationAr}'
        : 'تقرير عدالة للجمهور من غير أسماء: '
              '${_arabicDigits(prices.length)} سعر معروض'
              '${refused > 0 ? ' و${_arabicDigits(refused)} مرفوض بأسباب معلنة في السجل' : ''}، '
              'الحدود المعلنة ${bounds.labelAr} وعتبة الموافقة '
              'الجماعية ${_percentLabel(thresholdPermille)}. '
              '${gate.explanationAr} '
              'الأسعار من ${_piastresLabel(minPrice!)} '
              'لـ${_piastresLabel(maxPrice!)} (فرق '
              '${_piastresLabel(spread)}، '
              '${_percentLabel(spreadPermille)} من الأساس)، '
              'المتوسط ${_piastresLabel(meanPrice!)} والوسيط '
              '${_piastresLabel(medianPrice!)}. '
              '${_arabicDigits(aboveBase)} دفعوا فوق الأساس و'
              '${_arabicDigits(atBase)} على الأساس بالظبط و'
              '${_arabicDigits(belowBase)} تحت الأساس؛ السعر '
              'المتحرك اتطبق على ${_arabicDigits(dynamicCount)} '
              'بس، وهم الموافقين بعد اكتمال العتبة. معامل جيني '
              '${_arabicDigits(gini)}‰ (صفر يعني الكل دفع زي '
              'بعضه) — رقم للتوزيع، والحكم للجمهور من الأرقام '
              'المعلنة دي.';
    return SukoonPricingFairnessReportV37(
      atMinute: atMinute,
      bounds: bounds,
      gate: gate,
      quoteCount: quotes.length,
      pricedCount: prices.length,
      refusedCount: refused,
      dynamicCount: dynamicCount,
      basePriceCount: atBase,
      countByPricePiastres: Map<int, int>.unmodifiable(countByPrice),
      minPricePiastres: minPrice,
      maxPricePiastres: maxPrice,
      meanPricePiastres: meanPrice,
      medianPricePiastres: medianPrice,
      spreadPiastres: spread,
      spreadPermilleOfBase: spreadPermille,
      aboveBaseCount: aboveBase,
      atBaseCount: atBase,
      belowBaseCount: belowBase,
      giniPermille: gini,
      explanationAr: explanationAr,
    );
  }

  /// Deterministic operator audit export as JSON: bounds,
  /// threshold, roster, records sorted by member id, entries in
  /// sequence order, no wall-clock timestamps.
  String exportAuditJson() {
    final Map<String, Object?> doc = <String, Object?>{
      'version': sukoonSmartV37Version,
      'kind': 'sukoon-collective-consent-pricing-audit',
      'bounds': bounds.toJson(),
      'thresholdPermille': thresholdPermille,
      'requiredConsentingCount': requiredConsentingCount,
      'stepPiastres': stepPiastres,
      'rosterMemberIds': rosterMemberIds,
      'records': records
          .map((SukoonPricingConsentRecordV36 r) => r.toJson())
          .toList(),
      'entries': _audit
          .map((SukoonCollectiveAuditEntryV37 e) => e.toJson())
          .toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(doc);
  }

  /// Deterministic operator audit export as text: one
  /// pipe-separated line per entry, sequence first.
  String exportAuditText() {
    final StringBuffer out = StringBuffer()
      ..writeln(
        '# sukoon-collective-consent-pricing-audit '
        'v$sukoonSmartV37Version',
      )
      ..writeln(
        '# bounds base=${bounds.basePiastres} '
        'floor=${bounds.floorPiastres} cap=${bounds.ceilingPiastres} '
        'step=$stepPiastres thresholdPermille=$thresholdPermille '
        'roster=${rosterMemberIds.length} '
        'required=$requiredConsentingCount',
      );
    for (final SukoonCollectiveAuditEntryV37 e in _audit) {
      out.writeln(
        '${e.sequence}|${e.atMinute}|${e.kind.name}|'
        '${e.memberId ?? '-'}|${e.consentState?.name ?? '-'}|'
        'active=${e.collectiveActive}|consenting=${e.consentingCount}|'
        '${e.pricePiastres ?? '-'}|${e.effectiveCapPiastres ?? '-'}|'
        '${_escapeTextField(e.explanationAr)}',
      );
    }
    return out.toString();
  }
}
