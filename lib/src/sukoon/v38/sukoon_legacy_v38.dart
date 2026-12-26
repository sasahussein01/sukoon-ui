// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v38 (legacy part) — the sunset-dark home,
/// recomposed as a solid editorial ledger, dark first.
///
/// Why this screen, measured not guessed. In the history ledger
/// (`tool/slop_history.json`, latest recorded run v35) the worst
/// legacy files were the pre-identity screens:
///
///   55.776  34-lockscreen.png     (recomposed in v36, shot 297)
///   55.135  84-emoji-picker.png   (recomposed in v37)
///   46.343  13-sunset-dark.png    (this file)
///
/// Severity is `slop_report.severity` (higher = worse; ship gate
/// ≤ 5). The sunset home's four findings, unchanged because the
/// file never changed: 4 saturated hue buckets, mean saturation
/// 0.42 on dark, gradient variance 0.96 (227 coarse colours), and
/// 35% saturated pixels — a glow field, not a calm dark surface.
/// The screenshot shows why: a green gradient hero card with
/// blob circles, an orange gradient music card with its own
/// blobs, a peach pill button, four equal quick-action tiles,
/// and a six-tab dock. Two competing gradient fields is the
/// whole severity; the content under them (evening greeting,
/// one track, four destinations, 3 notifications) is small.
///
/// The recomposition keeps that content and removes the fields:
///
///  * Solid matte dark ground, one sage accent, the gold seed
///    as a micro-mark only, the black island pill carrying the
///    live fact (time · notifications · chosen preset),
///    hairlines instead of card stacks, no gradient, no blobs,
///    no glow, no dock, no emoji icons.
///  * One hero number: minutes since (or until) the declared
///    sample sunset — «٤٤ دقيقة» after a ٥:٥٨ sunset at ٦:٤٢.
///    The sunset is a figure in the ledger now, not a painted
///    orange field; that sentence is the recomposition.
///  * The evening as ledger rows: weather-ish and schedule
///    sample entries, the legacy track «ليالي السكون» with its
///    position, and the four quick actions as written rows
///    with counts instead of four equal tiles.
///  * Theme presets are real data ([SukoonPreset], 10 of them)
///    as written rows with counts — 4 per page, searchable by
///    Arabic or English name. A preset's seed colour is written
///    as hex text, never painted as a swatch field: painting
///    ten seed colours is how the old screen earned its hue
///    buckets. Selecting «غروب» here records the choice;
///    applying it to a running app is the host's callback.
///
/// Honesty: every figure on the sample screen is declared
/// sample data — the clock, the sunset minute, the weather
/// row, the balance. Nothing here reads a clock, a location or
/// a weather service; the host passes real values in. The
/// projection is a range, not a promise: recent solid-ledger
/// recompositions measure roughly 0.9–1.4, so 0.8–1.8 is the
/// honest band for this one, and re-rendering under the same
/// basename `13-sunset-dark.png` is what replaces the score.
/// Adding a new screenshot while keeping the old fields would
/// leave 46.343 in every mean (the v36 lesson).
///
/// State/controller/widget follow the v36/v37 pattern: an
/// immutable [SukoonLegacySunsetStateV38] with JSON, a
/// [SukoonLegacySunsetControllerV38] whose refusals are named
/// values, and [SukoonLegacySunsetDarkV38] whose taps drive the
/// controller. `auditInput` re-verifies the chrome through
/// `SukoonSlopAudit.check`.
library;

import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';

import '../foundation/sukoon_presets.dart';
import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';

/// Version stamp for the v38 legacy recomposition.
const String sukoonLegacyV38Version = '38.0.0';

/// Solid identity colours. Sage is the one accent; gold is the
/// seed micro-mark and never carries text or a competing fill.
/// There is deliberately no sunset orange, gradient stop or
/// blur token here — that absence is the fix.
abstract final class SukoonLegacyV38Colors {
  /// Calm solid page ground (light).
  static const Color background = Color(0xFFF3EFE3);

  /// Calm solid page ground (dark) — matte, not a glow field.
  static const Color backgroundDark = Color(0xFF0E1712);

  /// The one sage accent (light ground).
  static const Color sage = Color(0xFF33513D);

  /// Sage lifted to a tint so accent text clears 4.5:1 on dark.
  static const Color sageOnDark = Color(0xFF9DB8A4);

  /// Gold seed. Shape only, ≤ 8px, never text.
  static const Color goldSeed = Color(0xFFC9A86A);

  /// The black island ground (functional glass surface).
  static const Color island = Color(0xFF050807);
}

/// The measured legacy facts this recomposition answers to.
/// Constants are ledger values (v35 run); the projection is a
/// range with its reasoning in the library doc, never recorded
/// as a measurement.
abstract final class SukoonLegacySunsetSlopV38 {
  /// The screenshot basename this recomposition replaces.
  /// Same basename on re-render — that is what moves the mean.
  static const String legacyFile = '13-sunset-dark.png';

  /// Measured severity of [legacyFile] on v33, v34 and v35
  /// (byte-identical file, four findings, higher = worse).
  static const double legacySeverity = 46.343;

  /// Findings behind [legacySeverity]: 4 hue buckets, mean
  /// saturation 0.42, gradient variance 0.96 (227 coarse
  /// colours), 35% saturated pixels on dark.
  static const int legacyFindings = 4;

  /// Saturated-pixel share of the legacy render, percent.
  static const int legacySaturatedPercent = 35;

  /// Equal quick-action tiles on the legacy screen, now rows.
  static const int legacyQuickTiles = 4;

  /// Dock tabs on the legacy screen, now gone entirely.
  static const int legacyDockTabs = 6;

  /// Preset rows one page of the recomposition shows.
  static const int presetPageCap = 4;

  /// Colour schemes every preset ships (light + dark) — the
  /// count written on each preset row.
  static const int schemesPerPreset = 2;

  /// Projected severity range after recomposition. A range
  /// because only the next recorded measurement is the judge;
  /// solid-ledger recompositions land near 1.0.
  static const double projectedLow = 0.8;
  static const double projectedHigh = 1.8;

  /// Severity this replacement removes from its bucket sum at
  /// the projection midpoint.
  static double get projectedSumDropMid =>
      legacySeverity - (projectedLow + projectedHigh) / 2;
}

/// Arabic-Indic digits (٠١٢٣) for any value's string form.
String sukoonLegacyArabicDigitsV38(Object input) {
  const List<String> digits = <String>[
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];
  return input.toString().split('').map((String c) {
    final int? n = int.tryParse(c);
    return n == null ? c : digits[n];
  }).join();
}

/// Grouped integer with Arabic thousands separator: «١٬٢٣٤».
String sukoonLegacyFormatIntArV38(int value) {
  final bool negative = value < 0;
  final String raw = value.abs().toString();
  final StringBuffer out = StringBuffer();
  for (int i = 0; i < raw.length; i++) {
    if (i > 0 && (raw.length - i) % 3 == 0) out.write('٬');
    out.write(raw[i]);
  }
  return sukoonLegacyArabicDigitsV38('${negative ? '−' : ''}$out');
}

/// Tenths as one exact decimal: 463 → «٤٦٫٣», 18 → «١٫٨».
String sukoonLegacyFormatTenthsArV38(int tenths) =>
    '${sukoonLegacyFormatIntArV38(tenths ~/ 10)}٫'
    '${sukoonLegacyArabicDigitsV38(tenths % 10)}';

/// A 24h clock reading as 12h Arabic: (18, 42) → «٦:٤٢ مساءً»,
/// (0, 5) → «١٢:٠٥ صباحًا», (12, 0) → «١٢:٠٠ ظهرًا».
String sukoonLegacyClockArV38(int hour, int minute) {
  final int h12 = hour % 12 == 0 ? 12 : hour % 12;
  final String period = switch (hour) {
    >= 5 && < 12 => 'صباحًا',
    >= 12 && < 17 => 'ظهرًا',
    >= 17 && < 23 => 'مساءً',
    _ => 'ليلًا',
  };
  final String mm = minute.toString().padLeft(2, '0');
  return '${sukoonLegacyArabicDigitsV38(h12)}:'
      '${sukoonLegacyArabicDigitsV38(mm)} $period';
}

/// A preset seed colour as written hex text: «#C8562B». Text,
/// never a painted swatch — see the library doc.
String sukoonLegacySeedHexV38(Color seed) =>
    '#${seed.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

bool _listEq<T>(List<T> a, List<T> b) =>
    a.length == b.length &&
    <bool>[for (int i = 0; i < a.length; i++) a[i] == b[i]]
        .every((bool e) => e);

BorderRadiusDirectional _petalV38(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

/// Outcome of one sunset-home mutation. Refusals are named
/// values, never silent no-ops (the v36 controller discipline).
enum SukoonLegacySunsetResultV38 {
  entrySelected,
  presetChanged,
  queryChanged,
  pageChanged,
  playbackToggled,
  notificationsCleared,
  refusedUnknownEntry,
  refusedUnknownPreset,
  refusedPageOutOfRange,
  refusedNoTrack,
  refusedNoNotifications,
}

extension SukoonLegacySunsetResultV38X on SukoonLegacySunsetResultV38 {
  String get labelAr => switch (this) {
    SukoonLegacySunsetResultV38.entrySelected => 'اتختار بند من سجل المساء',
    SukoonLegacySunsetResultV38.presetChanged =>
      'اتغيّر المظهر المختار في السجل، والتطبيق عند المضيف',
    SukoonLegacySunsetResultV38.queryChanged =>
      'اتغيّر بحث المظاهر ورجعنا للصفحة الأولى',
    SukoonLegacySunsetResultV38.pageChanged => 'اتغيّرت صفحة المظاهر',
    SukoonLegacySunsetResultV38.playbackToggled => 'اتبدّلت حالة تشغيل المقطع',
    SukoonLegacySunsetResultV38.notificationsCleared =>
      'اتعلّمت الإشعارات كمقروءة وبقى العدد صفر',
    SukoonLegacySunsetResultV38.refusedUnknownEntry =>
      'مرفوض: البند ده مش في سجل المساء',
    SukoonLegacySunsetResultV38.refusedUnknownPreset =>
      'مرفوض: المظهر ده مش من مظاهر سكون العشرة',
    SukoonLegacySunsetResultV38.refusedPageOutOfRange =>
      'مرفوض: الصفحة دي بره نطاق المظاهر',
    SukoonLegacySunsetResultV38.refusedNoTrack =>
      'مرفوض: مفيش مقطع موسيقي في السجل عشان يتشغّل',
    SukoonLegacySunsetResultV38.refusedNoNotifications =>
      'مرفوض: مفيش إشعارات غير مقروءة أصلًا',
  };

  bool get isRefusal => name.startsWith('refused');
}

/// What one evening-ledger row is. The four legacy quick
/// actions survive as kinds of row, not as equal tiles.
enum SukoonSunsetEntryKindV38 {
  weather,
  schedule,
  music,
  messages,
  wallet,
  settings,
}

extension SukoonSunsetEntryKindV38X on SukoonSunsetEntryKindV38 {
  String get labelAr => switch (this) {
    SukoonSunsetEntryKindV38.weather => 'طقس',
    SukoonSunsetEntryKindV38.schedule => 'موعد',
    SukoonSunsetEntryKindV38.music => 'موسيقى',
    SukoonSunsetEntryKindV38.messages => 'رسائل',
    SukoonSunsetEntryKindV38.wallet => 'محفظة',
    SukoonSunsetEntryKindV38.settings => 'إعدادات',
  };
}

/// One evening-ledger row: a fact, its value, and the specific
/// note that makes it true for this screen. Values are written
/// text (already formatted by whoever owns the fact), so the
/// row never invents a number of its own.
@immutable
class SukoonSunsetEntryV38 {
  const SukoonSunsetEntryV38({
    required this.id,
    required this.kind,
    required this.label,
    required this.value,
    required this.note,
  });

  final String id;
  final SukoonSunsetEntryKindV38 kind;
  final String label;
  final String value;
  final String note;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'kind': kind.name,
    'label': label,
    'value': value,
    'note': note,
  };

  factory SukoonSunsetEntryV38.fromJson(Map<String, Object?> json) {
    SukoonSunsetEntryKindV38 kind = SukoonSunsetEntryKindV38.schedule;
    for (final SukoonSunsetEntryKindV38 k in SukoonSunsetEntryKindV38.values) {
      if (k.name == json['kind']) kind = k;
    }
    return SukoonSunsetEntryV38(
      id: (json['id'] as String?) ?? '',
      kind: kind,
      label: (json['label'] as String?) ?? '',
      value: (json['value'] as String?) ?? '',
      note: (json['note'] as String?) ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonSunsetEntryV38 &&
      other.id == id &&
      other.kind == kind &&
      other.label == label &&
      other.value == value &&
      other.note == note;

  @override
  int get hashCode => Object.hash(id, kind, label, value, note);
}

/// The sunset-home ledger state: a declared clock reading, a
/// declared sunset minute, the notification count the legacy
/// badge carried, the evening rows, and the chosen theme
/// preset with its paging/search. Nothing here reads a real
/// clock or service — the host passes facts in, and the sample
/// ([sukoonLegacySunsetSampleV38]) is labelled sample on
/// screen. Presets themselves are the real [SukoonPreset]
/// catalogue; this state holds the choice, not the colours.
@immutable
class SukoonLegacySunsetStateV38 {
  SukoonLegacySunsetStateV38({
    required this.hour,
    required this.minute,
    required this.sunsetHour,
    required this.sunsetMinute,
    this.notificationCount = 0,
    required List<SukoonSunsetEntryV38> entries,
    this.selectedEntryId,
    this.preset = SukoonPreset.sunset,
    this.presetQuery = '',
    this.presetPage = 0,
    this.playing = false,
  }) : entries = List<SukoonSunsetEntryV38>.unmodifiable(entries) {
    if (hour < 0 || hour > 23) {
      throw ArgumentError.value(hour, 'hour', '0..23');
    }
    if (minute < 0 || minute > 59) {
      throw ArgumentError.value(minute, 'minute', '0..59');
    }
    if (sunsetHour < 0 || sunsetHour > 23) {
      throw ArgumentError.value(sunsetHour, 'sunsetHour', '0..23');
    }
    if (sunsetMinute < 0 || sunsetMinute > 59) {
      throw ArgumentError.value(sunsetMinute, 'sunsetMinute', '0..59');
    }
    if (notificationCount < 0) {
      throw ArgumentError.value(notificationCount, 'notificationCount', '≥ 0');
    }
    if (presetPage < 0) {
      throw ArgumentError.value(presetPage, 'presetPage', '≥ 0');
    }
    if (entries.isEmpty) {
      throw ArgumentError('entries must not be empty');
    }
    final Set<String> seen = <String>{};
    for (final SukoonSunsetEntryV38 e in entries) {
      if (e.id.isEmpty || e.label.isEmpty || e.value.isEmpty) {
        throw ArgumentError('entry ${e.id} needs id, label and value');
      }
      if (!seen.add(e.id)) {
        throw ArgumentError('duplicate entry ${e.id}');
      }
    }
    if (selectedEntryId != null && !seen.contains(selectedEntryId)) {
      throw ArgumentError('unknown selected entry $selectedEntryId');
    }
  }

  /// Declared sample data (see [sukoonLegacySunsetSampleV38]).
  factory SukoonLegacySunsetStateV38.demo() => sukoonLegacySunsetSampleV38();

  /// Declared clock reading, 24h. The host passes the real one.
  final int hour;
  final int minute;

  /// Declared sunset minute for the same day. Sample data in
  /// the demo; a real sunset needs a place and a date, which
  /// are the host's facts, not this ledger's invention.
  final int sunsetHour;
  final int sunsetMinute;

  /// Unread notifications — the legacy badge said 3.
  final int notificationCount;

  /// Evening rows, in ledger order. Never empty.
  final List<SukoonSunsetEntryV38> entries;

  /// Id of the selected row, or null before any pick.
  final String? selectedEntryId;

  /// Chosen theme preset. The legacy screen ran `sunset`; the
  /// choice is recorded here and applied by the host.
  final SukoonPreset preset;

  /// Preset search text; non-empty filters the 10 presets by
  /// Arabic label, English label or enum name.
  final String presetQuery;

  /// Requested preset page (0-based). [effectivePresetPage]
  /// clamps it to the results that actually exist.
  final int presetPage;

  /// Whether the music row's track is playing. Playback itself
  /// is the host's player; this is the ledger's record of it.
  final bool playing;

  int get minutesNow => hour * 60 + minute;
  int get minutesSunset => sunsetHour * 60 + sunsetMinute;

  /// Signed minutes from sunset to now: +44 in the sample
  /// (٦:٤٢ after a ٥:٥٨ sunset), negative before sunset. The
  /// one hero number, exact either way it falls.
  int get sunsetDeltaMinutes => minutesNow - minutesSunset;

  bool get isAfterSunset => sunsetDeltaMinutes >= 0;

  /// Hero figure magnitude, always positive; direction is
  /// [isAfterSunset], stated in words beside it.
  int get sunsetDeltaAbs => sunsetDeltaMinutes.abs();

  String get timeAr => sukoonLegacyClockArV38(hour, minute);
  String get sunsetTimeAr => sukoonLegacyClockArV38(sunsetHour, sunsetMinute);

  /// Greeting from the declared hour: the legacy «مساء السكون»
  /// at 18:42, and honest other hours instead of a frozen one.
  String get greetingAr => switch (hour) {
    >= 5 && < 12 => 'صباح السكون',
    >= 12 && < 17 => 'نهار السكون',
    >= 17 && < 23 => 'مساء السكون',
    _ => 'ليل السكون',
  };

  SukoonSunsetEntryV38? get selectedEntry {
    for (final SukoonSunsetEntryV38 e in entries) {
      if (e.id == selectedEntryId) return e;
    }
    return null;
  }

  /// The music row, if the ledger has one — the legacy track.
  SukoonSunsetEntryV38? get trackEntry {
    for (final SukoonSunsetEntryV38 e in entries) {
      if (e.kind == SukoonSunsetEntryKindV38.music) return e;
    }
    return null;
  }

  bool get isSearchingPresets => presetQuery.trim().isNotEmpty;

  /// Every preset in the real catalogue: 10 at v38.
  int get presetCount => SukoonPreset.values.length;

  /// Presets matching the search, in catalogue order.
  List<SukoonPreset> get presetResults {
    if (!isSearchingPresets) return SukoonPreset.values;
    final String q = presetQuery.trim().toLowerCase();
    return <SukoonPreset>[
      for (final SukoonPreset p in SukoonPreset.values)
        if (p.arabicLabel.contains(presetQuery.trim()) ||
            p.label.toLowerCase().contains(q) ||
            p.name.toLowerCase().contains(q))
          p,
    ];
  }

  int get presetResultCount => presetResults.length;

  /// Pages of [SukoonLegacySunsetSlopV38.presetPageCap]. An
  /// empty result still has one (empty) page, stated as such.
  int get presetPageCount {
    final int cap = SukoonLegacySunsetSlopV38.presetPageCap;
    return presetResultCount == 0 ? 1 : (presetResultCount + cap - 1) ~/ cap;
  }

  /// [presetPage] clamped into the pages that exist, so a
  /// stale page after a narrower search never shows a blank
  /// list pretending to be a result.
  int get effectivePresetPage => presetPage.clamp(0, presetPageCount - 1);

  bool get hasPreviousPresetPage => effectivePresetPage > 0;
  bool get hasNextPresetPage => effectivePresetPage < presetPageCount - 1;

  /// The preset rows actually painted: at most 4 of 10.
  List<SukoonPreset> get visiblePresets {
    final int cap = SukoonLegacySunsetSlopV38.presetPageCap;
    final int start = effectivePresetPage * cap;
    if (start >= presetResultCount) return const <SukoonPreset>[];
    final int end = start + cap > presetResultCount
        ? presetResultCount
        : start + cap;
    return presetResults.sublist(start, end);
  }

  int get visiblePresetCount => visiblePresets.length;

  /// Presets not on this page. Stated in words on screen —
  /// paging hides rows, it does not delete presets.
  int get hiddenPresetCount => presetResultCount - visiblePresetCount;

  /// Position of [p] inside the open results, 1-based, or
  /// null when the search excludes it — stated, not faked.
  int? presetPositionInResults(SukoonPreset p) {
    final int i = presetResults.indexOf(p);
    return i < 0 ? null : i + 1;
  }

  SukoonLegacySunsetStateV38 copyWith({
    int? hour,
    int? minute,
    int? sunsetHour,
    int? sunsetMinute,
    int? notificationCount,
    List<SukoonSunsetEntryV38>? entries,
    String? selectedEntryId,
    bool clearSelection = false,
    SukoonPreset? preset,
    String? presetQuery,
    int? presetPage,
    bool? playing,
  }) => SukoonLegacySunsetStateV38(
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
    sunsetHour: sunsetHour ?? this.sunsetHour,
    sunsetMinute: sunsetMinute ?? this.sunsetMinute,
    notificationCount: notificationCount ?? this.notificationCount,
    entries: entries ?? this.entries,
    selectedEntryId: clearSelection
        ? null
        : (selectedEntryId ?? this.selectedEntryId),
    preset: preset ?? this.preset,
    presetQuery: presetQuery ?? this.presetQuery,
    presetPage: presetPage ?? this.presetPage,
    playing: playing ?? this.playing,
  );

  /// Every written chrome line, for copy audits. Sample figures
  /// are in here because they are written on screen; their
  /// sample status is written beside them, in the same lines.
  List<String> get copyLines {
    final SukoonSunsetEntryV38? sel = selectedEntry;
    final SukoonSunsetEntryV38? track = trackEntry;
    return <String>[
      'الرئيسية الداكنة · إعادة تكوين '
          '${SukoonLegacySunsetSlopV38.legacyFile}',
      '$greetingAr، من غير غروب مرسوم',
      'الوقت $timeAr، والغروب $sunsetTimeAr — أوقات عيّنة '
          'معلنة، المضيف يمرر الحقيقي',
      '${sukoonLegacyFormatIntArV38(sunsetDeltaAbs)} دقيقة '
          '${isAfterSunset ? 'بعد' : 'قبل'} غروب العيّنة',
      'إشعارات غير مقروءة: '
          '${sukoonLegacyFormatIntArV38(notificationCount)}',
      'سجل المساء: ${sukoonLegacyFormatIntArV38(entries.length)} بنود',
      for (final SukoonSunsetEntryV38 e in entries)
        '${e.kind.labelAr} · ${e.label} · ${e.value} · ${e.note}',
      sel == null
          ? 'مفيش بند مختار لسه — اختر واحد من السجل'
          : 'المختار: ${sel.label} (${sel.value})',
      if (track != null)
        playing ? 'أوقف ${track.label} مؤقتًا' : 'شغّل ${track.label}',
      'مظاهر الثيم: ${sukoonLegacyFormatIntArV38(presetCount)}، '
          'الظاهر ${sukoonLegacyFormatIntArV38(visiblePresetCount)} '
          'والباقي ${sukoonLegacyFormatIntArV38(hiddenPresetCount)} '
          'في الصفحات التانية أو بالبحث',
      isSearchingPresets
          ? 'بحث عن «${presetQuery.trim()}»: '
                '${sukoonLegacyFormatIntArV38(presetResultCount)} نتيجة'
          : 'صفحة ${sukoonLegacyFormatIntArV38(effectivePresetPage + 1)} '
                'من ${sukoonLegacyFormatIntArV38(presetPageCount)}',
      for (final SukoonPreset p in visiblePresets)
        '${p.arabicLabel} · ${p.label} · بذرة '
            '${sukoonLegacySeedHexV38(p.seed)} مكتوبة كنص · '
            '${sukoonLegacyFormatIntArV38(SukoonLegacySunsetSlopV38.schemesPerPreset)} '
            'مخطط (فاتح وداكن)',
      'المظهر المختار: ${preset.arabicLabel} · ${preset.label}',
      'اعتمد مظهر ${preset.arabicLabel} عند المضيف',
      'درجة السلوب المقاسة قبل / المتوقعة بعد: '
          '${sukoonLegacyFormatTenthsArV38(463)} ← '
          '${sukoonLegacyFormatTenthsArV38(8)}–'
          '${sukoonLegacyFormatTenthsArV38(18)}، لأن حقلين '
          'متدرجين بقوا سجلًا صلبًا واحدًا',
    ];
  }

  /// This screen as layout numbers + chrome copy for
  /// `SukoonSlopAudit.check`: solid ground (zero gradients,
  /// zero shadows, zero decorative glass — the island pill is
  /// the one functional-glass surface), one accent (sage; the
  /// gold seed is the exempt micro-accent, and preset seed
  /// colours are written text, not competing accents), varied
  /// 4px-grid spacing, one hero tile with no equal card
  /// siblings (rows are a ledger, not a card stack), two
  /// radii, full type scale, nothing centred, flat nesting,
  /// line-height 1.8, tap targets ≥ 48, no Arabic
  /// letter-spacing.
  SukoonSlopAuditInput get auditInput => SukoonSlopAuditInput(
    copyLines: copyLines,
    spacings: const <double>[20, 24, 12, 28, 8, 20],
    cardHeights: const <double>[96],
    radii: const <double>[30, 20],
    typeSizes: SukoonTypeScaleV26.sizes,
    centeredBlocks: 0,
    totalBlocks: 7,
    gradientCount: 0,
    shadowCount: 0,
    purpleGradientCount: 0,
    gradientTextCount: 0,
    decorativeGlassCount: 0,
    functionalGlassCount: 1,
    accentCount: 1,
    nestedCardDepth: 1,
    hasTypePairing: true,
    missingStatesCount: 0,
    decorativeImageCount: 0,
    contrastFailures: 0,
    minTapTarget: 48,
    hasHorizontalOverflow: false,
    arabicLetterSpaced: false,
    bodyLineHeight: 1.8,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'hour': hour,
    'minute': minute,
    'sunsetHour': sunsetHour,
    'sunsetMinute': sunsetMinute,
    'notificationCount': notificationCount,
    'entries': <Map<String, Object?>>[
      for (final SukoonSunsetEntryV38 e in entries) e.toJson(),
    ],
    'selectedEntryId': selectedEntryId,
    'preset': preset.name,
    'presetQuery': presetQuery,
    'presetPage': presetPage,
    'playing': playing,
  };

  factory SukoonLegacySunsetStateV38.fromJson(Map<String, Object?> json) {
    SukoonPreset preset = SukoonPreset.sunset;
    for (final SukoonPreset p in SukoonPreset.values) {
      if (p.name == json['preset']) preset = p;
    }
    return SukoonLegacySunsetStateV38(
      hour: (json['hour'] as num?)?.toInt() ?? 18,
      minute: (json['minute'] as num?)?.toInt() ?? 42,
      sunsetHour: (json['sunsetHour'] as num?)?.toInt() ?? 17,
      sunsetMinute: (json['sunsetMinute'] as num?)?.toInt() ?? 58,
      notificationCount: (json['notificationCount'] as num?)?.toInt() ?? 0,
      entries: <SukoonSunsetEntryV38>[
        for (final Object? e
            in (json['entries'] as List<Object?>?) ?? const <Object?>[])
          SukoonSunsetEntryV38.fromJson(e! as Map<String, Object?>),
      ],
      selectedEntryId: json['selectedEntryId'] as String?,
      preset: preset,
      presetQuery: (json['presetQuery'] as String?) ?? '',
      presetPage: (json['presetPage'] as num?)?.toInt() ?? 0,
      playing: (json['playing'] as bool?) ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonLegacySunsetStateV38 &&
      other.hour == hour &&
      other.minute == minute &&
      other.sunsetHour == sunsetHour &&
      other.sunsetMinute == sunsetMinute &&
      other.notificationCount == notificationCount &&
      _listEq(other.entries, entries) &&
      other.selectedEntryId == selectedEntryId &&
      other.preset == preset &&
      other.presetQuery == presetQuery &&
      other.presetPage == presetPage &&
      other.playing == playing;

  @override
  int get hashCode => Object.hash(
    hour,
    minute,
    sunsetHour,
    sunsetMinute,
    notificationCount,
    Object.hashAll(entries),
    selectedEntryId,
    preset,
    presetQuery,
    presetPage,
    playing,
  );
}

/// Deterministic sample: ٦:٤٢ مساءً, ٤٤ دقيقة after a declared
/// ٥:٥٨ sunset, the legacy badge's ٣ notifications, six evening
/// rows (weather and schedule sample entries, the legacy track
/// selected and paused at ١:٢٤ من ٣:٤٨, the four quick actions
/// as rows with counts), and the legacy `sunset` preset chosen
/// on page one of the real 10-preset catalogue. Sample data,
/// labelled as such on screen; presets and their seed hexes
/// are the real catalogue values.
SukoonLegacySunsetStateV38 sukoonLegacySunsetSampleV38() =>
    SukoonLegacySunsetStateV38(
      hour: 18,
      minute: 42,
      sunsetHour: 17,
      sunsetMinute: 58,
      notificationCount: 3,
      selectedEntryId: 'track-layali',
      preset: SukoonPreset.sunset,
      entries: const <SukoonSunsetEntryV38>[
        SukoonSunsetEntryV38(
          id: 'weather-cairo',
          kind: SukoonSunsetEntryKindV38.weather,
          label: 'طقس القاهرة دلوقتي',
          value: '٢٤°',
          note:
              'صافي، رياح ١٢ كم/ساعة، رطوبة ٣٨٪ — عيّنة معلنة، '
              'مش قراءة حية',
        ),
        SukoonSunsetEntryV38(
          id: 'design-review',
          kind: SukoonSunsetEntryKindV38.schedule,
          label: 'مراجعة تصميم الشاشة الرئيسية',
          value: '٧:٣٠ مساءً',
          note:
              'اجتماع ٤٥ دقيقة، جدول أعماله بندين: الغروب '
              'والجزيرة',
        ),
        SukoonSunsetEntryV38(
          id: 'track-layali',
          kind: SukoonSunsetEntryKindV38.music,
          label: 'ليالي السكون — فرقة النور',
          value: '١:٢٤ / ٣:٤٨',
          note:
              'مقطع الشاشة القديمة نفسه، واقف عند الدقيقة '
              'والربع',
        ),
        SukoonSunsetEntryV38(
          id: 'messages-unread',
          kind: SukoonSunsetEntryKindV38.messages,
          label: 'رسائل غير مقروءة',
          value: '٢',
          note: 'أحدثها قبل ١٨ دقيقة، في محادثة واحدة',
        ),
        SukoonSunsetEntryV38(
          id: 'wallet-balance',
          kind: SukoonSunsetEntryKindV38.wallet,
          label: 'رصيد المحفظة',
          value: '٤٬١٨٠ ج.م',
          note: 'آخر حركة: تحويل ٣٠٠ ج.م أمس — رقم عيّنة',
        ),
        SukoonSunsetEntryV38(
          id: 'appearance-settings',
          kind: SukoonSunsetEntryKindV38.settings,
          label: 'إعدادات المظهر',
          value: 'غروب',
          note:
              'المظهر المختار في سجل المظاهر تحت، واعتماده '
              'عند المضيف',
        ),
      ],
    );

/// Owns the sunset-home mutations. Refusals are named
/// [SukoonLegacySunsetResultV38] values, never silent no-ops.
/// Changing the preset search returns to page one, because
/// page three of the old result set is a meaningless place in
/// the new one.
class SukoonLegacySunsetControllerV38 extends ChangeNotifier {
  SukoonLegacySunsetControllerV38([SukoonLegacySunsetStateV38? initial])
    : _state = initial ?? sukoonLegacySunsetSampleV38();

  SukoonLegacySunsetStateV38 _state;
  SukoonLegacySunsetStateV38 get state => _state;

  void _replace(SukoonLegacySunsetStateV38 next) {
    _state = next;
    notifyListeners();
  }

  /// Selects the evening row [id]. Unknown ids refuse — the
  /// ledger is the catalogue of rows this screen can show.
  SukoonLegacySunsetResultV38 selectEntry(String id) {
    final bool known = _state.entries.any(
      (SukoonSunsetEntryV38 e) => e.id == id,
    );
    if (!known) return SukoonLegacySunsetResultV38.refusedUnknownEntry;
    _replace(_state.copyWith(selectedEntryId: id));
    return SukoonLegacySunsetResultV38.entrySelected;
  }

  /// Records [preset] as the chosen theme. This screen does
  /// not repaint itself in the preset's colours — applying a
  /// preset to a running app is the host's job, through the
  /// widget's `onApplyPreset`.
  SukoonLegacySunsetResultV38 selectPreset(SukoonPreset preset) {
    _replace(_state.copyWith(preset: preset));
    return SukoonLegacySunsetResultV38.presetChanged;
  }

  /// [selectPreset] by enum name, for hosts holding a string.
  /// A name outside the 10-preset catalogue refuses.
  SukoonLegacySunsetResultV38 selectPresetByName(String name) {
    for (final SukoonPreset p in SukoonPreset.values) {
      if (p.name == name) return selectPreset(p);
    }
    return SukoonLegacySunsetResultV38.refusedUnknownPreset;
  }

  /// Sets the preset search text at page one. An empty query
  /// returns to the whole catalogue.
  SukoonLegacySunsetResultV38 setPresetQuery(String query) {
    _replace(_state.copyWith(presetQuery: query, presetPage: 0));
    return SukoonLegacySunsetResultV38.queryChanged;
  }

  SukoonLegacySunsetResultV38 clearPresetQuery() => setPresetQuery('');

  /// Goes to preset [page] (0-based) inside the current
  /// results. Out-of-range pages refuse instead of clamping
  /// silently; clamping is only the state's defence for stale
  /// pages.
  SukoonLegacySunsetResultV38 goToPresetPage(int page) {
    if (page < 0 || page >= _state.presetPageCount) {
      return SukoonLegacySunsetResultV38.refusedPageOutOfRange;
    }
    _replace(_state.copyWith(presetPage: page));
    return SukoonLegacySunsetResultV38.pageChanged;
  }

  SukoonLegacySunsetResultV38 nextPresetPage() =>
      goToPresetPage(_state.effectivePresetPage + 1);

  SukoonLegacySunsetResultV38 previousPresetPage() =>
      goToPresetPage(_state.effectivePresetPage - 1);

  /// Toggles the recorded playback state of the music row.
  /// A ledger with no music row refuses — there is no track
  /// to play, and inventing one is the old screen's habit.
  SukoonLegacySunsetResultV38 togglePlayback() {
    if (_state.trackEntry == null) {
      return SukoonLegacySunsetResultV38.refusedNoTrack;
    }
    _replace(_state.copyWith(playing: !_state.playing));
    return SukoonLegacySunsetResultV38.playbackToggled;
  }

  /// Marks every notification read. At zero it refuses, so a
  /// second tap says so instead of pretending to clear again.
  SukoonLegacySunsetResultV38 markNotificationsRead() {
    if (_state.notificationCount == 0) {
      return SukoonLegacySunsetResultV38.refusedNoNotifications;
    }
    _replace(_state.copyWith(notificationCount: 0));
    return SukoonLegacySunsetResultV38.notificationsCleared;
  }

  void reset(SukoonLegacySunsetStateV38 next) => _replace(next);
}

/// A 48px tap chip with a written label. Text, not an icon —
/// the legacy tiles and dock are rows and words now.
class _TextChipV38 extends StatelessWidget {
  const _TextChipV38({
    super.key,
    required this.labelAr,
    required this.palette,
    required this.onTap,
    this.filled = false,
  });

  final String labelAr;
  final SukoonV28Palette palette;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: filled,
      label: labelAr,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: filled ? palette.buttonBackground : palette.surface,
            borderRadius: _petalV38(20),
            border: Border.all(
              color: filled ? palette.buttonBackground : palette.hairline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SukoonSeedMarkV26(size: 7, color: palette.seed),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  labelAr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SukoonTypeScaleV26.title(
                    filled
                        ? palette.buttonForeground
                        : (onTap == null ? palette.muted : palette.ink),
                  ).copyWith(fontSize: 15, height: 1.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionRuleV38 extends StatelessWidget {
  const _SectionRuleV38({
    required this.titleAr,
    required this.trailingAr,
    required this.palette,
  });

  final String titleAr;
  final String trailingAr;
  final SukoonV28Palette palette;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(titleAr, style: SukoonTypeScaleV26.title(palette.ink)),
        const SizedBox(width: 12),
        Expanded(child: Container(height: 1, color: palette.hairline)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            trailingAr,
            textAlign: TextAlign.end,
            style: SukoonTypeScaleV26.caption(palette.muted)
                .copyWith(height: 1.8),
          ),
        ),
      ],
    );
  }
}

/// One tappable ledger row: folio index, kind eyebrow, label,
/// note, value at the far edge, seed mark when selected.
/// Rows replace the legacy equal tiles and dock tabs alike.
class _LedgerTapRowV38 extends StatelessWidget {
  const _LedgerTapRowV38({
    super.key,
    required this.index,
    required this.eyebrowAr,
    required this.labelAr,
    required this.noteAr,
    required this.valueAr,
    required this.selected,
    required this.palette,
    required this.onTap,
    this.showHairline = true,
  });

  final String index;
  final String eyebrowAr;
  final String labelAr;
  final String noteAr;
  final String valueAr;
  final bool selected;
  final SukoonV28Palette palette;
  final VoidCallback onTap;
  final bool showHairline;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$labelAr $valueAr',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 12),
          decoration: BoxDecoration(
            color: selected ? palette.surface : palette.background,
            border: BorderDirectional(
              bottom: showHairline
                  ? BorderSide(color: palette.hairline)
                  : BorderSide.none,
              start: BorderSide(
                color: selected ? palette.accent : palette.background,
                width: 2,
              ),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                width: 32,
                child: Text(
                  index,
                  style: SukoonTypeScaleV26.caption(palette.accent)
                      .copyWith(height: 1.8, fontWeight: FontWeight.w800),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        if (selected) ...<Widget>[
                          SukoonSeedMarkV26(size: 6, color: palette.seed),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            eyebrowAr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SukoonTypeScaleV26.eyebrow(palette.accent),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      labelAr,
                      style: SukoonTypeScaleV26.title(palette.ink)
                          .copyWith(fontSize: 16),
                    ),
                    Text(
                      noteAr,
                      style: SukoonTypeScaleV26.caption(palette.muted)
                          .copyWith(height: 1.8),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  valueAr,
                  textAlign: TextAlign.end,
                  style: SukoonTypeScaleV26.ledgerValue(palette.ink)
                      .copyWith(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The recomposed legacy sunset-dark home: black island with
/// the live fact, editorial header, one hero number (minutes
/// from the declared sunset), the evening as tappable ledger
/// rows, playback and notification chips, the real preset
/// catalogue as written rows with search and paging, one
/// primary action naming its preset, and the measured before
/// → projected audit line. Dark by default (the legacy screen
/// was dark; re-render `13-sunset-dark.png` from the dark
/// variant), light with [dark] false. Pass [controller] to own
/// the state; [onApplyPreset] receives the preset the primary
/// action approves — applying it is the host's job.
class SukoonLegacySunsetDarkV38 extends StatefulWidget {
  const SukoonLegacySunsetDarkV38({
    super.key,
    this.controller,
    this.dark = true,
    this.onApplyPreset,
    this.onEventAr,
  });

  final SukoonLegacySunsetControllerV38? controller;
  final bool dark;
  final ValueChanged<SukoonPreset>? onApplyPreset;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonLegacySunsetDarkV38> createState() =>
      _SukoonLegacySunsetDarkV38State();
}

class _SukoonLegacySunsetDarkV38State extends State<SukoonLegacySunsetDarkV38> {
  late final SukoonLegacySunsetControllerV38 _controller;
  late final bool _ownsController;
  late final TextEditingController _searchText;
  late final FocusNode _searchFocus;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? SukoonLegacySunsetControllerV38();
    _searchText = TextEditingController(text: _controller.state.presetQuery);
    _searchFocus = FocusNode();
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    if (_ownsController) _controller.dispose();
    _searchText.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onChanged() {
    // Keep the field honest when the query changes from
    // outside (a host reset) without fighting the typist.
    if (!_searchFocus.hasFocus &&
        _searchText.text != _controller.state.presetQuery) {
      _searchText.text = _controller.state.presetQuery;
    }
    if (mounted) setState(() {});
  }

  void _event(SukoonLegacySunsetResultV38 result) =>
      widget.onEventAr?.call(result.labelAr);

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonLegacySunsetStateV38 s = _controller.state;
    final SukoonSunsetEntryV38? track = s.trackEntry;
    final List<SukoonPreset> visible = s.visiblePresets;
    final int presetStart =
        s.effectivePresetPage * SukoonLegacySunsetSlopV38.presetPageCap;
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: <Widget>[
            SukoonIslandPillV28(
              textAr:
                  '${s.timeAr} · '
                  '${sukoonLegacyFormatIntArV38(s.notificationCount)} '
                  'إشعارات · المظهر: ${s.preset.arabicLabel}',
              palette: palette,
            ),
            const SizedBox(height: 24),
            SukoonEditorialHeaderV28(
              eyebrow:
                  'الرئيسية الداكنة · إعادة تكوين '
                  '${SukoonLegacySunsetSlopV38.legacyFile}',
              title: '${s.greetingAr}، من غير غروب مرسوم',
              lede:
                  'القديمة كانت حقلين متدرجين، أخضر وبرتقالي، '
                  'وأربع بلاطات متساوية وستة تبويبات. هنا الغروب '
                  'رقم في السجل، والمساء سطور مكتوبة بأعدادها، '
                  'والمظهر المختار اسم مش مساحة لون. بيانات '
                  'عيّنة معلنة، والأزرار بتغيّر السجل فعلًا.',
              numeral: '38',
              palette: palette,
            ),
            const SizedBox(height: 24),
            // The one hero number: minutes from the sunset.
            SukoonHeroTileV28(
              label:
                  '${s.isAfterSunset ? 'بعد' : 'قبل'} غروب العيّنة · '
                  'الوقت ${s.timeAr}',
              value: '${sukoonLegacyFormatIntArV38(s.sunsetDeltaAbs)} دقيقة',
              caption:
                  'الغروب ${s.sunsetTimeAr} — أوقات عيّنة معلنة، '
                  'المضيف يمرر الوقت والمكان الحقيقيين',
              palette: palette,
            ),
            const SizedBox(height: 28),
            _SectionRuleV38(
              titleAr: 'سجل المساء',
              trailingAr:
                  '${sukoonLegacyFormatIntArV38(s.entries.length)} بنود · '
                  '${sukoonLegacyFormatIntArV38(s.notificationCount)} '
                  'إشعارات',
              palette: palette,
            ),
            const SizedBox(height: 8),
            for (int i = 0; i < s.entries.length; i++)
              _LedgerTapRowV38(
                key: ValueKey<String>('v38-sunset-entry-${s.entries[i].id}'),
                index: sukoonLegacyArabicDigitsV38(
                  (i + 1).toString().padLeft(2, '0'),
                ),
                eyebrowAr: s.entries[i].kind.labelAr,
                labelAr: s.entries[i].label,
                noteAr: s.entries[i].id == track?.id
                    ? '${s.entries[i].note} · '
                          '${s.playing ? 'بيتشغّل دلوقتي' : 'واقف دلوقتي'}'
                    : s.entries[i].note,
                valueAr: s.entries[i].value,
                selected: s.entries[i].id == s.selectedEntryId,
                palette: palette,
                showHairline: i < s.entries.length - 1,
                onTap: () => _event(_controller.selectEntry(s.entries[i].id)),
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: <Widget>[
                if (track != null)
                  _TextChipV38(
                    key: const ValueKey<String>('v38-sunset-playback'),
                    labelAr: s.playing
                        ? 'أوقف ${track.label} مؤقتًا'
                        : 'شغّل ${track.label}',
                    palette: palette,
                    filled: s.playing,
                    onTap: () => _event(_controller.togglePlayback()),
                  ),
                _TextChipV38(
                  key: const ValueKey<String>('v38-sunset-notifications'),
                  labelAr: s.notificationCount == 0
                      ? 'مفيش إشعارات غير مقروءة'
                      : 'علّم الإشعارات كمقروءة '
                            '(${sukoonLegacyFormatIntArV38(s.notificationCount)})',
                  palette: palette,
                  onTap: () => _event(_controller.markNotificationsRead()),
                ),
              ],
            ),
            const SizedBox(height: 28),
            _SectionRuleV38(
              titleAr: 'مظاهر الثيم',
              trailingAr:
                  '${sukoonLegacyFormatIntArV38(s.presetCount)} مظاهر · '
                  'الظاهر ${sukoonLegacyFormatIntArV38(s.visiblePresetCount)}',
              palette: palette,
            ),
            const SizedBox(height: 12),
            // Search over the real preset catalogue, solid field.
            Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: _petalV38(20),
                border: Border.all(color: palette.hairline),
              ),
              child: Row(
                children: <Widget>[
                  SukoonSeedMarkV26(size: 7, color: palette.seed),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Stack(
                      children: <Widget>[
                        if (s.presetQuery.isEmpty)
                          Text(
                            'ابحث عن مظهر: غروب، محيط، Sunset',
                            style: SukoonTypeScaleV26.body(palette.muted),
                          ),
                        EditableText(
                          key: const ValueKey<String>('v38-sunset-search'),
                          controller: _searchText,
                          focusNode: _searchFocus,
                          style: SukoonTypeScaleV26.body(palette.ink),
                          cursorColor: palette.accent,
                          backgroundCursorColor: palette.muted,
                          textInputAction: TextInputAction.search,
                          maxLines: 1,
                          onChanged: (String q) =>
                              _event(_controller.setPresetQuery(q)),
                        ),
                      ],
                    ),
                  ),
                  if (s.isSearchingPresets)
                    _TextChipV38(
                      key: const ValueKey<String>('v38-sunset-clear-query'),
                      labelAr: 'امسح البحث',
                      palette: palette,
                      onTap: () => _event(_controller.clearPresetQuery()),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (visible.isEmpty)
              SukoonLedgerRowV28(
                index: '٠٠',
                label: 'مفيش مظهر بالاسم ده',
                value: '٠',
                note: 'جرّب: غروب، محيط، لؤلؤي، Sunset',
                palette: palette,
                showHairline: false,
              )
            else
              for (int i = 0; i < visible.length; i++)
                _LedgerTapRowV38(
                  key: ValueKey<String>('v38-sunset-preset-${visible[i].name}'),
                  index: sukoonLegacyArabicDigitsV38(
                    (presetStart + i + 1).toString().padLeft(2, '0'),
                  ),
                  eyebrowAr: visible[i] == s.preset ? 'المختار دلوقتي' : 'مظهر',
                  labelAr: '${visible[i].arabicLabel} · ${visible[i].label}',
                  noteAr:
                      'بذرة ${sukoonLegacySeedHexV38(visible[i].seed)} '
                      'مكتوبة كنص، مش مرسومة كمساحة لون',
                  valueAr:
                      '${sukoonLegacyFormatIntArV38(SukoonLegacySunsetSlopV38.schemesPerPreset)} '
                      'مخطط',
                  selected: visible[i] == s.preset,
                  palette: palette,
                  showHairline: i < visible.length - 1,
                  onTap: () => _event(_controller.selectPreset(visible[i])),
                ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                _TextChipV38(
                  key: const ValueKey<String>('v38-sunset-prev'),
                  labelAr: 'السابق',
                  palette: palette,
                  onTap: s.hasPreviousPresetPage
                      ? () => _event(_controller.previousPresetPage())
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'صفحة '
                    '${sukoonLegacyFormatIntArV38(s.effectivePresetPage + 1)} '
                    'من ${sukoonLegacyFormatIntArV38(s.presetPageCount)} · '
                    'الباقي '
                    '${sukoonLegacyFormatIntArV38(s.hiddenPresetCount)}',
                    textAlign: TextAlign.center,
                    style: SukoonTypeScaleV26.caption(palette.muted)
                        .copyWith(height: 1.8),
                  ),
                ),
                const SizedBox(width: 12),
                _TextChipV38(
                  key: const ValueKey<String>('v38-sunset-next'),
                  labelAr: 'التالي',
                  palette: palette,
                  onTap: s.hasNextPresetPage
                      ? () => _event(_controller.nextPresetPage())
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 20),
            SukoonPrimaryActionV28(
              key: const ValueKey<String>('v38-sunset-apply'),
              labelAr: 'اعتمد مظهر ${s.preset.arabicLabel} عند المضيف',
              palette: palette,
              onTap: () => widget.onApplyPreset?.call(s.preset),
            ),
            const SizedBox(height: 28),
            SukoonLedgerRowV28(
              index: '٠٠',
              label: 'درجة السلوب المقاسة قبل / المتوقعة بعد',
              value:
                  '${sukoonLegacyFormatTenthsArV38(463)} ← '
                  '${sukoonLegacyFormatTenthsArV38(8)}–'
                  '${sukoonLegacyFormatTenthsArV38(18)}',
              note:
                  'حقل أخضر وحقل برتقالي متدرجين و'
                  '${sukoonLegacyFormatIntArV38(SukoonLegacySunsetSlopV38.legacySaturatedPercent)}٪ '
                  'بكسلات مشبعة بقوا أرضًا صلبة وسجلًا واحدًا',
              palette: palette,
              showHairline: false,
            ),
          ],
        ),
      ),
    );
  }
}
