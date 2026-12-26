import 'dart:convert' show jsonDecode;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
// Public export on purpose: the sheets open through the fork's
// showModalBottomSheet, which needs the fork MaterialApp's
// localizations — exactly how the demo screens host these controls.
import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v65 controls gen 26 — pure sixteen-room transition
// (٨+٨ rows, all / some / none, pending, done, midnight wrap),
// fifteen-file bundle (README + CHANGELOG + CONTRIBUTING +
// SECURITY + CODE_OF_CONDUCT + SUPPORT + GOVERNANCE +
// FUNDING.yml + CITATION.cff + AUTHORS.md + NOTICE.md + THIRD_PARTY.md commented
// templates + CSV + report + manifest, fingerprints cover
// THIRD_PARTY.md, verify catches tamper/missing, no invented
// authors/emails/names/licenses), per (room, slot, weekday,
// season, weather, time bucket, presence, lighting, activity,
// mood, energy) learner + learned merge (≥٦٠٠‰ same undecuple decides,
// energy isolation — low never inherits peak), sixteen-room
// island widget, bundle sheet, merge sheet, undo ١–١٨ compact
// stages with counter + mini dots, audit.

Widget _app(Widget child, {double width = 350, bool rtl = true}) {
  return MaterialApp(
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (BuildContext context, Widget? built) {
      return Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: built!,
      );
    },
    home: Scaffold(
      body: Center(
        child: SizedBox(width: width, child: child),
      ),
    ),
  );
}

void _big(WidgetTester tester) {
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Sixteen rooms, all inside their ramps at ٧:٤٥ (minute ٤٦٥);
/// the sixth has a long name to exercise abbreviation.
List<SukoonRoomSceneV56> _rooms() => const <SukoonRoomSceneV56>[
  SukoonRoomSceneV56(
    name: 'المعيشة',
    fromScene: 'صباح',
    toScene: 'عمل',
    fromTemp: 20,
    toTemp: 24,
    startMinute: 420,
    durationMinutes: 60,
  ),
  SukoonRoomSceneV56(
    name: 'النوم',
    fromScene: 'نوم',
    toScene: 'قراءة',
    fromTemp: 19,
    toTemp: 22,
    startMinute: 450,
    durationMinutes: 30,
  ),
  SukoonRoomSceneV56(
    name: 'المكتب',
    fromScene: 'هدوء',
    toScene: 'عمل',
    fromTemp: 20,
    toTemp: 22,
    startMinute: 440,
    durationMinutes: 50,
  ),
  SukoonRoomSceneV56(
    name: 'المطبخ',
    fromScene: 'صباح',
    toScene: 'طبخ',
    fromTemp: 21,
    toTemp: 25,
    startMinute: 400,
    durationMinutes: 120,
  ),
  SukoonRoomSceneV56(
    name: 'الأطفال',
    fromScene: 'لعب',
    toScene: 'مذاكرة',
    fromTemp: 20,
    toTemp: 23,
    startMinute: 435,
    durationMinutes: 60,
  ),
  SukoonRoomSceneV56(
    name: 'غرفة الضيوف الكبيرة',
    fromScene: 'هدوء',
    toScene: 'استقبال',
    fromTemp: 20,
    toTemp: 23,
    startMinute: 430,
    durationMinutes: 70,
  ),
  SukoonRoomSceneV56(
    name: 'المخزن',
    fromScene: 'هدوء',
    toScene: 'ترتيب',
    fromTemp: 18,
    toTemp: 20,
    startMinute: 445,
    durationMinutes: 40,
  ),
  SukoonRoomSceneV56(
    name: 'الشرفة',
    fromScene: 'هدوء',
    toScene: 'قهوة',
    fromTemp: 18,
    toTemp: 21,
    startMinute: 455,
    durationMinutes: 40,
  ),
  SukoonRoomSceneV56(
    name: 'المدخل',
    fromScene: 'سكون',
    toScene: 'حركة',
    fromTemp: 20,
    toTemp: 23,
    startMinute: 440,
    durationMinutes: 50,
  ),
  SukoonRoomSceneV56(
    name: 'الحديقة',
    fromScene: 'ظل',
    toScene: 'شمس',
    fromTemp: 21,
    toTemp: 27,
    startMinute: 445,
    durationMinutes: 40,
  ),
  SukoonRoomSceneV56(
    name: 'المكتبة',
    fromScene: 'سكون',
    toScene: 'قراءة',
    fromTemp: 20,
    toTemp: 22,
    startMinute: 450,
    durationMinutes: 50,
  ),
  SukoonRoomSceneV56(
    name: 'الدراسة',
    fromScene: 'هدوء',
    toScene: 'مذاكرة',
    fromTemp: 20,
    toTemp: 23,
    startMinute: 455,
    durationMinutes: 40,
  ),
  SukoonRoomSceneV56(
    name: 'الملابس',
    fromScene: 'هدوء',
    toScene: 'ترتيب',
    fromTemp: 19,
    toTemp: 21,
    startMinute: 445,
    durationMinutes: 40,
  ),
  SukoonRoomSceneV56(
    name: 'الرياضة',
    fromScene: 'هدوء',
    toScene: 'تمرين',
    fromTemp: 20,
    toTemp: 22,
    startMinute: 445,
    durationMinutes: 40,
  ),
  SukoonRoomSceneV56(
    name: 'الموسيقى',
    fromScene: 'هدوء',
    toScene: 'عزف',
    fromTemp: 20,
    toTemp: 22,
    startMinute: 445,
    durationMinutes: 40,
  ),
  SukoonRoomSceneV56(
    name: 'الملحق',
    fromScene: 'هدوء',
    toScene: 'استعداد',
    fromTemp: 20,
    toTemp: 22,
    startMinute: 448,
    durationMinutes: 40,
  ),
];

List<SukoonPeriodDataV49> _periods() => const <SukoonPeriodDataV49>[
  SukoonPeriodDataV49(label: 'الحالية', values: <double>[10, 20, 50, 80, 90]),
  SukoonPeriodDataV49(label: 'السابقة', values: <double>[30, 40]),
  SukoonPeriodDataV49(label: 'قبلها', values: <double>[60]),
  SukoonPeriodDataV49(label: 'الأقدم', values: <double>[]),
];

/// source: صباحًا ٧ on/٢٢ (conflict), مساءً ١٩:٣٠ off/٢٠
/// (identical), رياضة ٦ on/٢١ (added). target: صباحًا ٧ off/٢٠,
/// مساءً off/٢٠, نوم ٢٣ on/١٩ (kept).
List<SukoonScheduleSlotV56> _source() => const <SukoonScheduleSlotV56>[
  SukoonScheduleSlotV56(label: 'صباحًا', minute: 420, enabled: true, temp: 22),
  SukoonScheduleSlotV56(label: 'مساءً', minute: 1170, enabled: false, temp: 20),
  SukoonScheduleSlotV56(label: 'رياضة', minute: 360, enabled: true, temp: 21),
];

List<SukoonScheduleSlotV56> _target() => const <SukoonScheduleSlotV56>[
  SukoonScheduleSlotV56(label: 'صباحًا', minute: 420, enabled: false, temp: 20),
  SukoonScheduleSlotV56(label: 'مساءً', minute: 1170, enabled: false, temp: 20),
  SukoonScheduleSlotV56(label: 'نوم', minute: 1380, enabled: true, temp: 19),
];

/// Learner taught ٣× useSource for (النوم، صباحًا ٧:٠٠، السبت=٦،
/// صيف، حر، فترة الصباح، يوجد ضيوف، ضوء النهار) only — ١٠٠٠‰ in
/// that undecuple,
/// nothing anywhere else.
SukoonMergeLearnerV65 _taughtLearner() {
  final SukoonMergeLearnerV65 learner = SukoonMergeLearnerV65();
  for (int i = 0; i < 3; i++) {
    learner.recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      weekday: DateTime.saturday,
      season: SukoonSeasonV65.summer,
      weather: SukoonWeatherV65.heat,
      timeBucket: SukoonTimeBucketV65.morning,
      presence: SukoonPresenceV65.guests,
      lighting: SukoonLightingV65.daylight,
      activity: SukoonActivityV65.cooking,
      mood: SukoonMoodV65.calm,
      energy: SukoonEnergyV65.steady,
      resolution: SukoonConflictResolutionV56.useSource,
    );
  }
  return learner;
}

SukoonExportBundleThirdPartyV65 _bundle() => sukoonCompareBundleThirdPartyV65(
  title: 'مقارنة الاستهلاك',
  periods: _periods(),
  rangeStart: 20,
  rangeEnd: 80,
  unit: 'واط',
);

void main() {
  group('sukoonSixteenRoomTransitionV65 pure', () {
    test('balanced row sizes: ١٦ is exactly ٨+٨', () {
      expect(sukoonSixteenRoomRowSizesV65(16), <int>[8, 8]);
      expect(sukoonSixteenRoomRowSizesV65(15), <int>[8, 7]);
      expect(sukoonSixteenRoomRowSizesV65(14), <int>[7, 7]);
      expect(sukoonSixteenRoomRowSizesV65(13), <int>[7, 6]);
      expect(sukoonSixteenRoomRowSizesV65(12), <int>[6, 6]);
      expect(sukoonSixteenRoomRowSizesV65(11), <int>[6, 5]);
      expect(sukoonSixteenRoomRowSizesV65(10), <int>[5, 5]);
      expect(sukoonSixteenRoomRowSizesV65(9), <int>[5, 4]);
      expect(sukoonSixteenRoomRowSizesV65(8), <int>[8]);
      expect(sukoonSixteenRoomRowSizesV65(7), <int>[7]);
      expect(sukoonSixteenRoomRowSizesV65(6), <int>[6]);
      expect(sukoonSixteenRoomRowSizesV65(5), <int>[5]);
      expect(sukoonSixteenRoomRowSizesV65(3), <int>[3]);
      expect(sukoonSixteenRoomRowSizesV65(1), <int>[1]);
      expect(sukoonSixteenRoomRowSizesV65(0), isEmpty);
      expect(sukoonSixteenRoomRowSizesV65(16), <int>[8, 8]);
      expect(sukoonSixteenRoomRowSizesV65(15), <int>[8, 7]);
      expect(sukoonSixteenRoomRowSizesV65(21), <int>[7, 7, 7]);
      expect(sukoonSixteenRoomRowSizesV65(24), <int>[8, 8, 8]);
    });

    test('all sixteen transitioning together at ٧:٤٥, rows ٨+٨', () {
      final SukoonSixteenRoomTransitionV65 r = sukoonSixteenRoomTransitionV65(
        rooms: _rooms(),
        nowMinute: 465,
      );
      expect(r.states, hasLength(16));
      expect(r.rowSizes, <int>[8, 8]);
      expect(r.rows, hasLength(2));
      expect(r.rows[0], hasLength(8));
      expect(r.rows[1], hasLength(8));
      expect(r.rows[0].first.room.name, 'المعيشة');
      expect(r.rows[0].last.room.name, 'الشرفة');
      expect(r.rows[1].first.room.name, 'المدخل');
      expect(r.rows[1].last.room.name, 'الملحق');
      expect(r.transitioningCount, 16);
      expect(r.allTogether, isTrue);
      expect(r.anyTransitioning, isTrue);
      expect(r.summary, 'الغرف الست عشرة تنتقل الآن معًا');
      expect(r.summaryAr, r.summary);
      expect(
        sukoonSixteenRoomSummaryV65(rooms: _rooms(), nowMinute: 465),
        'الغرف الست عشرة تنتقل الآن معًا',
      );
      // المعيشة: ٤٥/٦٠ through ٢٠→٢٤ = ٢٣٫٠°.
      expect(r.states[0].progress, closeTo(0.75, 1e-9));
      expect(r.states[0].currentTemp, closeTo(23, 1e-9));
      expect(r.states[0].line, 'المعيشة: صباح ← عمل · ٢٣٫٠°');
      expect(r.averageProgress, greaterThan(0));
      expect(r.finishingSoonest, isNotNull);
    });

    test('some transitioning names them; pending and done honest', () {
      final SukoonSixteenRoomTransitionV65 early =
          sukoonSixteenRoomTransitionV65(rooms: _rooms(), nowMinute: 300);
      expect(early.transitioningCount, 0);
      expect(early.allTogether, isFalse);
      expect(early.summary, contains('لا انتقال الآن'));
      expect(early.summary, contains('المطبخ'));

      final SukoonSixteenRoomTransitionV65 late =
          sukoonSixteenRoomTransitionV65(rooms: _rooms(), nowMinute: 900);
      expect(late.transitioningCount, 0);
      expect(late.summary, 'اكتمل انتقال كل الغرف');
      expect(late.averageProgress, 1);

      final SukoonSixteenRoomTransitionV65 some =
          sukoonSixteenRoomTransitionV65(rooms: _rooms(), nowMinute: 445);
      expect(some.anyTransitioning, isTrue);
      expect(some.allTogether, isFalse);
      expect(some.summary, contains('تنتقل'));
      expect(some.summary, contains('من ١٦ غرف الآن'));
    });

    test('midnight wrap, instant switch, empty', () {
      const List<SukoonRoomSceneV56> night = <SukoonRoomSceneV56>[
        SukoonRoomSceneV56(
          name: 'النوم',
          fromScene: 'سهر',
          toScene: 'نوم',
          fromTemp: 22,
          toTemp: 19,
          startMinute: 1410,
          durationMinutes: 60,
        ),
        SukoonRoomSceneV56(
          name: 'المكتب',
          fromScene: 'عمل',
          toScene: 'هدوء',
          fromTemp: 21,
          toTemp: 20,
          startMinute: 60,
          durationMinutes: 0,
        ),
      ];
      final SukoonSixteenRoomTransitionV65 r = sukoonSixteenRoomTransitionV65(
        rooms: night,
        nowMinute: 15,
      );
      expect(r.states[0].inTransition, isTrue);
      expect(r.states[0].progress, closeTo(0.75, 1e-9));
      expect(r.states[1].isPending, isTrue);
      final SukoonSixteenRoomTransitionV65 after =
          sukoonSixteenRoomTransitionV65(rooms: night, nowMinute: 90);
      expect(after.states[1].isDone, isTrue);
      expect(after.states[1].inTransition, isFalse);

      final SukoonSixteenRoomTransitionV65 empty =
          sukoonSixteenRoomTransitionV65(
            rooms: const <SukoonRoomSceneV56>[],
            nowMinute: 465,
          );
      expect(empty.states, isEmpty);
      expect(empty.rowSizes, isEmpty);
      expect(empty.rows, isEmpty);
      expect(empty.summary, 'لا غرف بعد');
      expect(empty.allTogether, isFalse);
    });
  });

  group('SukoonSixteenRoomLiveIslandV65 widget', () {
    testWidgets('sixteen cells balanced ٨+٨ ≥٤٨px; tap names room in full', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> taps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonSixteenRoomLiveIslandV65(
            rooms: _rooms(),
            nowMinute: 465,
            onRoomTap: taps.add,
          ),
          width: 390,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('الغرف الست عشرة تنتقل الآن معًا'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('sixteen-room-cells-row-v65-0')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('sixteen-room-cells-row-v65-1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('sixteen-room-cells-row-v65-2')),
        findsNothing,
      );
      for (int i = 0; i < 16; i++) {
        final Finder cell = find.byKey(
          ValueKey<String>('sixteen-room-cell-v65-$i'),
        );
        expect(cell, findsOneWidget);
        final Size size = tester.getSize(cell);
        expect(size.height, greaterThanOrEqualTo(48), reason: 'cell $i height');
        expect(size.width, greaterThanOrEqualTo(48), reason: 'cell $i width');
        expect(
          find.byKey(ValueKey<String>('sixteen-room-progress-v65-$i')),
          findsOneWidget,
        );
      }
      // Balanced ٨+٨: cells ٠–٧ share a top, cells ٨–١٥ below them.
      double topOf(int i) => tester
          .getTopLeft(find.byKey(ValueKey<String>('sixteen-room-cell-v65-$i')))
          .dy;
      double widthOf(int i) => tester
          .getSize(find.byKey(ValueKey<String>('sixteen-room-cell-v65-$i')))
          .width;
      expect(topOf(1), topOf(0));
      expect(topOf(7), topOf(0));
      expect(topOf(8), greaterThan(topOf(0)));
      expect(topOf(13), topOf(8));
      expect(topOf(14), topOf(8));
      expect(widthOf(7), closeTo(widthOf(0), 0.5));
      expect(widthOf(13), closeTo(widthOf(8), 0.5));
      expect(widthOf(14), closeTo(widthOf(8), 0.5));
      // Name + temp + percent on the cell; abbreviated long name.
      expect(find.text('٢٣٫٠°'), findsOneWidget);
      expect(find.text('٧٥٪'), findsOneWidget);
      expect(find.text('الض…'), findsOneWidget);
      expect(find.textContaining('المحددة: المعيشة'), findsOneWidget);
      final Size island = tester.getSize(
        find.byKey(const ValueKey<String>('sixteen-room-island-v65')),
      );
      // Eight ≥٤٨px cells grow the island past ٩٢٪ at this size.
      expect(island.width, closeTo(388, 0.5));
      expect(island.width, lessThanOrEqualTo(390));

      await tester.tap(
        find.byKey(const ValueKey<String>('sixteen-room-cell-v65-5')),
      );
      await tester.pump();
      expect(taps, <int>[5]);
      expect(
        find.textContaining('المحددة: غرفة الضيوف الكبيرة'),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('sixteen-room-cell-v65-7')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7]);
      expect(find.textContaining('المحددة: الشرفة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('sixteen-room-cell-v65-9')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9]);
      expect(find.textContaining('المحددة: الحديقة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('sixteen-room-cell-v65-10')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10]);
      expect(find.textContaining('المحددة: المكتبة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('sixteen-room-cell-v65-11')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10, 11]);
      expect(find.textContaining('المحددة: الدراسة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('sixteen-room-cell-v65-12')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10, 11, 12]);
      expect(find.textContaining('المحددة: الملابس'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('sixteen-room-cell-v65-13')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10, 11, 12, 13]);
      expect(find.textContaining('المحددة: الرياضة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('sixteen-room-cell-v65-14')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10, 11, 12, 13, 14]);
      expect(find.textContaining('المحددة: الموسيقى'), findsOneWidget);
      // Keyboard: Enter re-activates the focused cell.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10, 11, 12, 13, 14, 14]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dark + pending rooms render without overflow at ٣٩٠', (
      WidgetTester tester,
    ) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonSixteenRoomLiveIslandV65(
            rooms: _rooms(),
            nowMinute: 300,
            dark: true,
          ),
          width: 390,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('يبدأ بعد'), findsWidgets);
      final Size island = tester.getSize(
        find.byKey(const ValueKey<String>('sixteen-room-island-v65')),
      );
      expect(island.width, lessThanOrEqualTo(390));
    });
  });

  group('sukoonCompareBundleThirdPartyV65 pure', () {
    test('fifteen files in order, NOTICE included, all agreeing', () {
      final SukoonExportBundleThirdPartyV65 bundle = _bundle();
      expect(bundle.files, hasLength(15));
      expect(bundle.filenames, <String>[
        'README.md',
        'CHANGELOG.md',
        'CONTRIBUTING.md',
        'SECURITY.md',
        'CODE_OF_CONDUCT.md',
        'SUPPORT.md',
        'GOVERNANCE.md',
        'FUNDING.yml',
        'CITATION.cff',
        'AUTHORS.md',
        'NOTICE.md',
        'THIRD_PARTY.md',
        'data.csv',
        'report.md',
        'manifest.json',
      ]);
      expect(bundle.readme.mime, 'text/markdown');
      expect(bundle.security.name, 'SECURITY.md');
      expect(bundle.codeOfConduct.name, 'CODE_OF_CONDUCT.md');
      expect(bundle.support.name, 'SUPPORT.md');
      expect(bundle.governance.name, 'GOVERNANCE.md');
      expect(bundle.governance.mime, 'text/markdown');
      expect(bundle.funding.name, 'FUNDING.yml');
      expect(bundle.funding.mime, 'text/yaml');
      expect(bundle.citation.name, 'CITATION.cff');
      expect(bundle.citation.mime, 'text/yaml');
      expect(bundle.authors.name, 'AUTHORS.md');
      expect(bundle.authors.mime, 'text/markdown');
      expect(bundle.notice.name, 'NOTICE.md');
      expect(bundle.notice.mime, 'text/markdown');
      expect(bundle.thirdParty.name, 'THIRD_PARTY.md');
      expect(bundle.thirdParty.mime, 'text/markdown');
      expect(bundle.csv.name, 'data.csv');
      expect(bundle.report.name, 'report.md');
      expect(bundle.markdown, bundle.report);
      expect(bundle.manifest.content, bundle.manifestJson);

      // Counts in ٢٠–٨٠: الحالية ٣ (٢٠،٥٠،٨٠)، السابقة ٢، قبلها ١،
      // الأقدم ٠ → shares sum to ١٠٠٠٠.
      expect(bundle.csv.content, contains('الحالية,3,5,'));
      expect(bundle.csv.content, contains('السابقة,2,2,'));
      expect(bundle.csv.content, contains('قبلها,1,1,'));
      expect(bundle.report.content, contains('| الحالية | ٣ | ٥ |'));
      expect(bundle.readme.content, contains('SECURITY.md'));
      expect(bundle.readme.content, contains('data.csv'));
      expect(bundle.readme.content, contains('ليست توقيعًا رقميًا'));
      expect(bundle.changelog.content, contains('٦٥٫٠٫٠'));
      expect(bundle.changelog.content, contains('SECURITY.md'));
      expect(bundle.contributing.content, contains('SECURITY.md'));
      expect(bundle.codeOfConduct.content, contains('مدونة السلوك'));
      expect(bundle.codeOfConduct.content, contains('باحترام'));
      expect(bundle.support.content, contains('# الدعم'));
      expect(bundle.support.content, contains('كيف تحصل على مساعدة'));
      expect(bundle.support.content, contains('كيف تُبلّغ عن مشكلة'));
      expect(bundle.support.content, contains('وسم سلامة'));
      expect(bundle.support.content, contains('ليست توقيعًا رقميًا'));
      expect(bundle.readme.content, contains('SUPPORT.md'));
      expect(bundle.readme.content, contains('GOVERNANCE.md'));
      expect(bundle.readme.content, contains('FUNDING.yml'));
      expect(bundle.readme.content, contains('CITATION.cff'));
      expect(bundle.readme.content, contains('AUTHORS.md'));
      expect(bundle.readme.content, contains('NOTICE.md'));
      expect(bundle.readme.content, contains('THIRD_PARTY.md'));
      expect(bundle.governance.content, contains('# الحوكمة'));
      expect(bundle.governance.content, contains('وسم سلامة'));
      expect(bundle.governance.content, contains('ليست توقيعًا رقميًا'));

      final Map<String, Object?> manifest = bundle.manifestMap;
      expect(manifest['schema'], 'sukoon.compare-bundle/65');
      expect(manifest['security'], 'SECURITY.md');
      expect(manifest['codeOfConduct'], 'CODE_OF_CONDUCT.md');
      expect(manifest['support'], 'SUPPORT.md');
      expect(manifest['governance'], 'GOVERNANCE.md');
      expect(manifest['funding'], 'FUNDING.yml');
      expect(manifest['citation'], 'CITATION.cff');
      expect(manifest['authors'], 'AUTHORS.md');
      expect(manifest['notice'], 'NOTICE.md');
      expect(manifest['thirdParty'], 'THIRD_PARTY.md');
      expect(manifest['checksumAlgorithm'], 'fnv1a-32');
      expect(manifest['shareBasisPointsTotal'], 10000);
      expect(manifest['totalInRange'], 6);
      final List<Object?> files = manifest['files']! as List<Object?>;
      expect(files, hasLength(15));
      // Fingerprints cover NOTICE.md with matching bytes/checksum.
      final Map<dynamic, dynamic> noticeEntry = files
          .whereType<Map<dynamic, dynamic>>()
          .firstWhere((Map<dynamic, dynamic> e) => e['name'] == 'NOTICE.md');
      expect(
        noticeEntry['checksum'],
        sukoonBundleChecksumV65(bundle.notice.content),
      );
      expect(noticeEntry['bytes'], sukoonBundleBytesV65(bundle.notice.content));
      expect(sukoonVerifyBundleManifestV65(bundle), isEmpty);
      // Manifest is valid JSON on its own.
      expect(jsonDecode(bundle.manifestJson), isA<Map<dynamic, dynamic>>());
    });

    test('SECURITY.md: integrity-not-signature + reporting, Arabic', () {
      final SukoonExportBundleThirdPartyV65 bundle =
          sukoonCompareBundleThirdPartyV65(
            title: 'مقارنة الاستهلاك',
            periods: _periods(),
            rangeStart: 20,
            rangeEnd: 80,
            unit: 'واط',
            securityContact: 'security@example.com',
            securityEntries: const <String>['بند أمان إضافي من المضيف'],
          );
      final String security = bundle.security.content;
      expect(security, contains('# سياسة الأمان'));
      expect(security, contains('وسم سلامة'));
      expect(security, contains('ليست توقيعًا رقميًا'));
      expect(security, contains('لا تثبت'));
      expect(security, contains('FNV-1a'));
      expect(security, contains('الإبلاغ عن مشكلة أمان'));
      expect(security, contains('security@example.com'));
      expect(security, contains('بند أمان إضافي من المضيف'));
      expect(security, contains('SECURITY.md'));
      expect(sukoonVerifyBundleManifestV65(bundle), isEmpty);

      // Without a contact, reporting goes through the host channel.
      expect(_bundle().security.content, contains('قناة الدعم'));
    });

    test('SUPPORT.md: help + issue reporting + integrity note, Arabic', () {
      final SukoonExportBundleThirdPartyV65 bundle =
          sukoonCompareBundleThirdPartyV65(
            title: 'مقارنة الاستهلاك',
            periods: _periods(),
            rangeStart: 20,
            rangeEnd: 80,
            unit: 'واط',
            supportContact: 'support@example.com',
            supportEntries: const <String>['بند دعم إضافي من المضيف'],
          );
      final String support = bundle.support.content;
      expect(support, contains('# الدعم'));
      expect(support, contains('كيف تحصل على مساعدة'));
      expect(support, contains('كيف تُبلّغ عن مشكلة'));
      expect(support, contains('support@example.com'));
      expect(support, contains('بند دعم إضافي من المضيف'));
      expect(support, contains('FNV-1a'));
      expect(support, contains('وسم سلامة'));
      expect(support, contains('ليست توقيعًا رقميًا'));
      expect(sukoonVerifyBundleManifestV65(bundle), isEmpty);
      // Without a contact, help goes through the host channel.
      expect(_bundle().support.content, contains('قناة دعم التطبيق'));
      expect(_bundle().support.content, contains('SUPPORT.md'));
    });

    test('GOVERNANCE.md: decision rights + integrity note, Arabic', () {
      final SukoonExportBundleThirdPartyV65 bundle =
          sukoonCompareBundleThirdPartyV65(
            title: 'مقارنة الاستهلاك',
            periods: _periods(),
            rangeStart: 20,
            rangeEnd: 80,
            unit: 'واط',
            governanceContact: 'governance@example.com',
            governanceEntries: const <String>['بند حوكمة إضافي من المضيف'],
          );
      final String governance = bundle.governance.content;
      expect(governance, contains('# الحوكمة'));
      expect(governance, contains('من يقرّر'));
      expect(governance, contains('governance@example.com'));
      expect(governance, contains('بند حوكمة إضافي من المضيف'));
      expect(governance, contains('FNV-1a'));
      expect(governance, contains('وسم سلامة'));
      expect(governance, contains('ليست توقيعًا رقميًا'));
      expect(sukoonVerifyBundleManifestV65(bundle), isEmpty);
      // Without a contact, decisions go through the host channel.
      expect(_bundle().governance.content, contains('قناة التطبيق المضيف'));
      expect(_bundle().governance.content, contains('GOVERNANCE.md'));
    });

    test('FUNDING.yml: commented template, no invented accounts', () {
      final SukoonExportBundleThirdPartyV65 bundle =
          sukoonCompareBundleThirdPartyV65(
            title: 'مقارنة الاستهلاك',
            periods: _periods(),
            rangeStart: 20,
            rangeEnd: 80,
            unit: 'واط',
            fundingEntries: const <String>['بند تمويل إضافي من المضيف'],
          );
      final String funding = bundle.funding.content;
      expect(funding, contains('# قالب تمويل GitHub'));
      expect(funding, contains('.github/FUNDING.yml'));
      expect(funding, contains('قالب فقط'));
      expect(funding, contains('لا يوجد فيه أي حساب'));
      expect(funding, contains('أمثلة مكانية'));
      expect(funding, contains('# github: [اسم-مستخدم-غيت-هب]'));
      expect(funding, contains('# patreon:'));
      expect(funding, contains('# custom:'));
      expect(funding, contains('وسم سلامة'));
      expect(funding, contains('ليست توقيعًا رقميًا'));
      expect(funding, contains('# بند تمويل إضافي من المضيف'));
      // Every non-empty line is a comment: nothing is enabled.
      for (final String line in funding.split('\n')) {
        if (line.trim().isEmpty) continue;
        expect(line.startsWith('#'), isTrue, reason: 'uncommented: $line');
      }
      expect(sukoonVerifyBundleManifestV65(bundle), isEmpty);
      expect(_bundle().funding.content, contains('Sponsor'));
    });

    test('CITATION.cff: commented template, no invented authors/DOI', () {
      final SukoonExportBundleThirdPartyV65 bundle =
          sukoonCompareBundleThirdPartyV65(
            title: 'مقارنة الاستهلاك',
            periods: _periods(),
            rangeStart: 20,
            rangeEnd: 80,
            unit: 'واط',
            citationEntries: const <String>['بند اقتباس إضافي من المضيف'],
          );
      final String citation = bundle.citation.content;
      expect(citation, contains('# قالب اقتباس CITATION.cff'));
      expect(citation, contains('قالب فقط'));
      expect(citation, contains('لا يخترع مؤلفين ولا معرّفات'));
      expect(citation, contains('cff-version: 1.2.0'));
      expect(citation, contains('title: "مقارنة الاستهلاك"'));
      expect(citation, contains('# authors:'));
      expect(citation, contains('أمثلة مكانية فقط'));
      expect(citation, contains('# doi:'));
      expect(citation, contains('ضع-معرّف-DOI-الخاص-بك-هنا'));
      expect(citation, contains('#     orcid:'));
      expect(citation, contains('وسم سلامة'));
      expect(citation, contains('ليست توقيعًا رقميًا'));
      expect(citation, contains('# بند اقتباس إضافي من المضيف'));
      // No invented DOI (10.xxxx/…) or ORCID (dddd-dddd-dddd-dddX).
      expect(RegExp(r'10\.\d{4,}').hasMatch(citation), isFalse);
      expect(
        RegExp(r'\d{4}-\d{4}-\d{4}-\d{3}[\dX]').hasMatch(citation),
        isFalse,
      );
      // Only cff-version / message / title / version are uncommented.
      for (final String line in citation.split('\n')) {
        if (line.trim().isEmpty || line.startsWith('#')) continue;
        expect(
          line.startsWith('cff-version:') ||
              line.startsWith('message:') ||
              line.startsWith('title:') ||
              line.startsWith('version:'),
          isTrue,
          reason: 'uncommented: $line',
        );
      }
      expect(sukoonVerifyBundleManifestV65(bundle), isEmpty);
    });

    test('AUTHORS.md: Arabic template, commented placeholders only', () {
      final SukoonExportBundleThirdPartyV65 bundle =
          sukoonCompareBundleThirdPartyV65(
            title: 'مقارنة الاستهلاك',
            periods: _periods(),
            rangeStart: 20,
            rangeEnd: 80,
            unit: 'واط',
            authorsEntries: const <String>['بند مؤلفين إضافي من المضيف'],
          );
      final String authors = bundle.authors.content;
      expect(authors, contains('# المؤلفون'));
      expect(authors, contains('قالب فقط'));
      expect(authors, contains('لا يخترع مؤلفين ولا عناوين بريد'));
      expect(authors, contains('<!-- - الاسم: ضع-اسم-المؤلف-هنا -->'));
      expect(authors, contains('ضع-بريد-المؤلف-هنا-بإذنه'));
      expect(authors, contains('وسم سلامة'));
      expect(authors, contains('ليست توقيعًا رقميًا'));
      expect(authors, contains('<!-- بند مؤلفين إضافي من المضيف -->'));
      // No invented email address anywhere in the template.
      expect(
        RegExp(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}')
            .hasMatch(authors),
        isFalse,
      );
      // Placeholder author/email lines stay inside HTML comments.
      for (final String line in authors.split('\n')) {
        if (line.contains('ضع-اسم') || line.contains('ضع-بريد')) {
          expect(line.trim().startsWith('<!--'), isTrue, reason: line);
          expect(line.trim().endsWith('-->'), isTrue, reason: line);
        }
      }
      expect(bundle.filenames[9], 'AUTHORS.md');
      expect(sukoonVerifyBundleManifestV65(bundle), isEmpty);
    });

    test('NOTICE.md: Arabic attribution/third-party template, no invented names/licenses', () {
      final SukoonExportBundleThirdPartyV65 bundle =
          sukoonCompareBundleThirdPartyV65(
            title: 'مقارنة الاستهلاك',
            periods: _periods(),
            rangeStart: 20,
            rangeEnd: 80,
            unit: 'واط',
            noticeEntries: const <String>['بند إشعارات إضافي من المضيف'],
          );
      final String notice = bundle.notice.content;
      expect(notice, contains('# الإشعارات والنسبة'));
      expect(notice, contains('قالب فقط'));
      expect(notice, contains('لا يخترع أسماء ولا تراخيص'));
      expect(notice, contains('إشعارات المكونات الخارجية'));
      expect(
        notice,
        contains('<!-- - يُنسب هذا العمل إلى: ضع-اسم-صاحب-العمل-هنا -->'),
      );
      expect(notice, contains('انسخ-اسم-الترخيص-ونص-إشعاره-من-مصدره-هنا'));
      expect(notice, contains('لا يمنح ترخيصًا'));
      expect(notice, contains('وسم سلامة'));
      expect(notice, contains('ليست توقيعًا رقميًا'));
      expect(notice, contains('<!-- بند إشعارات إضافي من المضيف -->'));
      // No invented license name or email anywhere in the template.
      for (final String invented in <String>[
        'MIT',
        'Apache',
        'GPL',
        'BSD',
        'Creative Commons',
      ]) {
        expect(notice.contains(invented), isFalse, reason: invented);
      }
      expect(
        RegExp(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}')
            .hasMatch(notice),
        isFalse,
      );
      // Placeholder attribution/license lines stay in HTML comments.
      for (final String line in notice.split('\n')) {
        if (line.contains('ضع-') || line.contains('انسخ-')) {
          expect(line.trim().startsWith('<!--'), isTrue, reason: line);
          expect(line.trim().endsWith('-->'), isTrue, reason: line);
        }
      }
      expect(bundle.filenames[10], 'NOTICE.md');
      expect(bundle.filenames[11], 'THIRD_PARTY.md');
      expect(sukoonVerifyBundleManifestV65(bundle), isEmpty);
    });

    test('THIRD_PARTY.md: Arabic components template, no invented components/licenses', () {
      final SukoonExportBundleThirdPartyV65 bundle =
          sukoonCompareBundleThirdPartyV65(
            title: 'مقارنة الاستهلاك',
            periods: _periods(),
            rangeStart: 20,
            rangeEnd: 80,
            unit: 'واط',
            thirdPartyEntries: const <String>['بند مكونات إضافي من المضيف'],
          );
      final String thirdParty = bundle.thirdParty.content;
      expect(bundle.thirdParty.name, 'THIRD_PARTY.md');
      expect(thirdParty, contains('# المكونات الخارجية'));
      expect(thirdParty, contains('قالب فقط'));
      expect(thirdParty, contains('لا يخترع مكونات ولا إصدارات ولا تراخيص'));
      expect(thirdParty, contains('سجل المكونات'));
      expect(thirdParty, contains('ضع-اسم-المكوّن-الخارجي-هنا'));
      expect(thirdParty, contains('لا يمنح ترخيصًا'));
      expect(thirdParty, contains('وسم سلامة'));
      expect(thirdParty, contains('<!-- بند مكونات إضافي من المضيف -->'));
      for (final String invented in <String>[
        'MIT',
        'Apache',
        'GPL',
        'BSD',
        'Creative Commons',
      ]) {
        expect(thirdParty.contains(invented), isFalse, reason: invented);
      }
      for (final String line in thirdParty.split('\n')) {
        if (line.contains('ضع-') || line.contains('انسخ-')) {
          expect(line.trim().startsWith('<!--'), isTrue, reason: line);
          expect(line.trim().endsWith('-->'), isTrue, reason: line);
        }
      }
      expect(sukoonVerifyBundleManifestV65(bundle), isEmpty);
    });

    test('verify catches tampered/missing NOTICE and every doc', () {
      final SukoonExportBundleThirdPartyV65 bundle = _bundle();
      SukoonExportBundleThirdPartyV65 rebuild(
        List<SukoonBundleFileV56> files, [
        String? manifestJson,
      ]) => SukoonExportBundleThirdPartyV65(
        files: files,
        manifestJson: manifestJson ?? bundle.manifestJson,
      );

      for (final String doc in <String>[
        'README.md',
        'CHANGELOG.md',
        'CONTRIBUTING.md',
        'SECURITY.md',
        'CODE_OF_CONDUCT.md',
        'SUPPORT.md',
        'GOVERNANCE.md',
        'FUNDING.yml',
        'CITATION.cff',
        'AUTHORS.md',
        'NOTICE.md',
        'THIRD_PARTY.md',
        'data.csv',
        'report.md',
      ]) {
        final List<SukoonBundleFileV56> tampered = <SukoonBundleFileV56>[
          for (final SukoonBundleFileV56 f in bundle.files)
            f.name == doc ? f.copyWith(content: '${f.content}عبث') : f,
        ];
        expect(
          sukoonVerifyBundleManifestV65(rebuild(tampered)),
          contains('بصمة مختلفة: $doc'),
          reason: 'tampered $doc',
        );
        final List<SukoonBundleFileV56> missing = <SukoonBundleFileV56>[
          for (final SukoonBundleFileV56 f in bundle.files)
            if (f.name != doc) f,
        ];
        expect(
          sukoonVerifyBundleManifestV65(rebuild(missing)),
          contains('ملف مفقود: $doc'),
          reason: 'missing $doc',
        );
      }
      // Missing manifest file itself is reported too.
      expect(
        sukoonVerifyBundleManifestV65(
          rebuild(<SukoonBundleFileV56>[
            for (final SukoonBundleFileV56 f in bundle.files)
              if (f.name != 'manifest.json') f,
          ]),
        ),
        contains('ملف مفقود: manifest.json'),
      );
      // Unreadable manifest never throws.
      expect(
        sukoonVerifyBundleManifestV65(rebuild(bundle.files, 'ليس JSON')),
        <String>['البيان غير قابل للقراءة'],
      );
    });

    test('deterministic; zero range gives zero shares; throws', () {
      expect(_bundle(), _bundle());
      expect(_bundle().manifestJson, _bundle().manifestJson);
      expect(_bundle().security.content, _bundle().security.content);

      final SukoonExportBundleThirdPartyV65 empty =
          sukoonCompareBundleThirdPartyV65(
            title: 'فارغة',
            periods: _periods(),
            rangeStart: 200,
            rangeEnd: 300,
            unit: 'واط',
          );
      expect(empty.manifestMap['shareBasisPointsTotal'], 0);
      expect(sukoonVerifyBundleManifestV65(empty), isEmpty);

      expect(
        () => sukoonCompareBundleThirdPartyV65(
          title: '  ',
          periods: _periods(),
          rangeStart: 0,
          rangeEnd: 1,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        () => sukoonCompareBundleThirdPartyV65(
          title: 'مقارنة',
          periods: _periods(),
          rangeStart: 10,
          rangeEnd: 1,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        SukoonRangeCompareBundleThirdPartyV65.sharesBasisPoints(<int>[1, 1, 1]),
        <int>[3334, 3333, 3333],
      );
    });
  });

  group('SukoonRangeCompareBundleThirdPartyV65 widget', () {
    testWidgets('sheet previews NOTICE + verify, exports fifteen files', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<SukoonExportBundleThirdPartyV65> exported =
          <SukoonExportBundleThirdPartyV65>[];
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleThirdPartyV65(
            title: 'مقارنة الاستهلاك',
            periods: _periods(),
            min: 0,
            max: 100,
            unit: 'واط',
            onExport: exported.add,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('٢٠ – ٨٠ واط'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v65')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v65')),
        findsOneWidget,
      );
      expect(find.textContaining('sukoon.compare-bundle/65'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('range-sheet-readme-v65')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-security-v65')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-support-v65')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-governance-v65')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-funding-v65')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-citation-v65')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-authors-v65')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-notice-v65')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-third-party-v65')),
        findsOneWidget,
      );
      expect(find.textContaining('SECURITY.md'), findsWidgets);
      expect(find.textContaining('ليست توقيعًا رقميًا'), findsWidgets);
      expect(
        find.byKey(const ValueKey<String>('range-sheet-verify-v65')),
        findsOneWidget,
      );
      expect(find.textContaining('التحقق من البيان: سليم'), findsOneWidget);
      expect(
        find.textContaining(
          'README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md + '
          'CODE_OF_CONDUCT.md + SUPPORT.md + GOVERNANCE.md + '
          'FUNDING.yml + CITATION.cff + AUTHORS.md + NOTICE.md + THIRD_PARTY.md + data.csv + '
          'report.md + '
          'manifest.json',
        ),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v65')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-export-v65')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-export-v65')),
      );
      await tester.pump();
      expect(exported, hasLength(1));
      expect(exported.single.files, hasLength(15));
      expect(exported.single.filenames[3], 'SECURITY.md');
      expect(exported.single.filenames[4], 'CODE_OF_CONDUCT.md');
      expect(exported.single.filenames[5], 'SUPPORT.md');
      expect(exported.single.filenames[6], 'GOVERNANCE.md');
      expect(exported.single.filenames[7], 'FUNDING.yml');
      expect(exported.single.filenames[8], 'CITATION.cff');
      expect(exported.single.filenames[9], 'AUTHORS.md');
      expect(exported.single.filenames[10], 'NOTICE.md');
      expect(exported.single.filenames[11], 'THIRD_PARTY.md');
      expect(exported.single.filenames[12], 'data.csv');
      expect(exported.single.filenames[13], 'report.md');
      expect(exported.single.filenames[14], 'manifest.json');
      expect(exported.single.filenames, hasLength(15));
      expect(sukoonVerifyBundleManifestV65(exported.single), isEmpty);

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v65')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v65')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v65')),
        findsNothing,
      );
      expect(find.text('٢١ – ٨٠ واط'), findsOneWidget);
      expect(
        find.byKey(
          const ValueKey<String>('range-compare-bundle-filenames-v65'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('cancel discards the draft range', (WidgetTester tester) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleThirdPartyV65(
            periods: _periods(),
            min: 0,
            max: 100,
            unit: 'واط',
            onExport: (_) {},
          ),
        ),
      );
      expect(find.text('٢٠ – ٨٠ واط'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v65')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v65')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v65')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v65')),
      );
      await tester.pumpAndSettle();
      expect(find.text('٢٠ – ٨٠ واط'), findsOneWidget);
    });
  });

  group('SukoonMergeLearnerV65 pure', () {
    test('weekday names and wrapping', () {
      expect(sukoonWeekdayNameArV65(DateTime.monday), 'الاثنين');
      expect(sukoonWeekdayNameArV65(DateTime.saturday), 'السبت');
      expect(sukoonWeekdayNameArV65(DateTime.sunday), 'الأحد');
      expect(sukoonNormalizeWeekdayV65(8), 1);
      expect(sukoonNormalizeWeekdayV65(0), 7);
      expect(sukoonWeekdayNamesArV65, hasLength(7));
    });

    test('separate confidence/history per (room, slot, day, season, weather, time, presence, lighting)', () {
      final SukoonMergeLearnerV65 learner = _taughtLearner();
      // The taught undecuple: النوم + صباحًا ٧:٠٠ + السبت + صيف + حر + صباح + ضيوف.
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        3,
      );
      expect(
        learner
            .useSourceCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        3,
      );
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        1000,
      );
      expect(
        learner
            .preferredResolutionForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        SukoonConflictResolutionV56.useSource,
      );
      // Isolation: other day, other slot, other room — all empty.
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              7,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        0,
        reason: 'Sunday never inherits Saturday',
      );
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              5,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        0,
      );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'مساءً',
              1170,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        0,
        reason: 'another slot same day',
      );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              480,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        0,
        reason: 'same label, another minute',
      );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'المعيشة',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        0,
        reason: 'another room',
      );
      expect(
        learner
            .preferredResolutionForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              7,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        isNull,
      );
      // Season isolation: winter never inherits summer.
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.winter,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        0,
        reason: 'another season same room+slot+day',
      );
      expect(sukoonSeasonForMonthV65(1), SukoonSeasonV65.winter);
      expect(sukoonSeasonForMonthV65(7), SukoonSeasonV65.summer);
      expect(sukoonSeasonNameArV65(SukoonSeasonV65.autumn), 'الخريف');
      expect(sukoonWeatherNameArV65(SukoonWeatherV65.clear), 'صافٍ');
      expect(sukoonWeatherNameArV65(SukoonWeatherV65.cloudy), 'غائم');
      expect(sukoonWeatherNameArV65(SukoonWeatherV65.rain), 'ممطر');
      expect(sukoonWeatherNameArV65(SukoonWeatherV65.heat), 'حار');
      expect(sukoonWeatherNameArV65(SukoonWeatherV65.cold), 'بارد');
      // Weather isolation: rain never inherits heat, same undecuple
      // otherwise (room + slot + day + season identical).
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.rain,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        0,
        reason: 'another weather same room+slot+day+season',
      );
      expect(
        learner
            .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.rain,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        isEmpty,
      );
      expect(
        learner
            .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.rain,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        contains('بطقس ممطر'),
      );
      // Time-bucket isolation: the same undecuple decided in the
      // evening bucket never inherits the morning bucket.
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.evening,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        0,
        reason: 'another time bucket same room+slot+day+season+weather',
      );
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.night,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        0,
      );
      expect(
        learner
            .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.evening,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        isEmpty,
      );
      expect(
        learner
            .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.evening,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        contains('المساء'),
      );
      expect(sukoonTimeBucketNameArV65(SukoonTimeBucketV65.dawn), 'الفجر');
      expect(sukoonTimeBucketNameArV65(SukoonTimeBucketV65.morning), 'الصباح');
      expect(sukoonTimeBucketNameArV65(SukoonTimeBucketV65.noon), 'الظهيرة');
      expect(sukoonTimeBucketNameArV65(SukoonTimeBucketV65.afternoon), 'العصر');
      expect(sukoonTimeBucketNameArV65(SukoonTimeBucketV65.evening), 'المساء');
      expect(sukoonTimeBucketNameArV65(SukoonTimeBucketV65.night), 'الليل');
      expect(sukoonTimeBucketForMinuteV65(420), SukoonTimeBucketV65.morning);
      expect(sukoonTimeBucketForMinuteV65(1140), SukoonTimeBucketV65.evening);
      expect(sukoonTimeBucketForMinuteV65(1380), SukoonTimeBucketV65.night);
      expect(
        learner
            .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        hasLength(3),
      );
      expect(
        learner
            .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              7,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        isEmpty,
      );
      expect(
        learner
            .historyForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        hasLength(3),
      );
      expect(
        learner
            .historyForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              7,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        isEmpty,
      );
      expect(learner.learnedRooms, <String>['النوم']);
      expect(learner.learnedWeekdaysForRoom('النوم'), <int>[6]);
      expect(
        learner
            .learnedSlotsForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        <String>['صباحًا@420'],
      );
      expect(
        learner
            .learnedSlotsForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              7,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        isEmpty,
      );
      expect(learner.totalChoices, 3);
      expect(learner.history.first.weekdayName, 'السبت');
      expect(learner.history.first.line, contains('يوم السبت'));
      expect(learner.history.first.line, contains('الصيف'));
      expect(learner.history.first.line, contains('طقس حار'));
      expect(learner.history.first.weather, SukoonWeatherV65.heat);
      expect(learner.history.first.weatherName, 'حار');
      expect(learner.history.first.timeBucket, SukoonTimeBucketV65.morning);
      expect(learner.history.first.timeBucketName, 'الصباح');
      expect(learner.history.first.line, contains('الصباح'));
      expect(learner.history.first.presence, SukoonPresenceV65.guests);
      expect(learner.history.first.presenceName, 'يوجد ضيوف');
      expect(learner.history.first.lighting, SukoonLightingV65.daylight);
      expect(learner.history.first.lightingName, 'ضوء النهار');
      expect(learner.history.first.activity, SukoonActivityV65.cooking);
      expect(learner.history.first.activityName, 'طبخ');
      expect(learner.history.first.mood, SukoonMoodV65.calm);
      expect(learner.history.first.moodName, 'هادئ');
      expect(learner.history.first.line, contains('إضاءة ضوء النهار'));
      expect(learner.history.first.line, contains('يوجد ضيوف'));
      expect(sukoonPresenceNameArV65(SukoonPresenceV65.home), 'في المنزل');
      expect(sukoonPresenceNameArV65(SukoonPresenceV65.away), 'خارج المنزل');
      expect(sukoonPresenceNameArV65(SukoonPresenceV65.guests), 'يوجد ضيوف');
      expect(sukoonPresenceNameArV65(SukoonPresenceV65.sleeping), 'نوم');
      expect(sukoonPresenceNamesArV65, hasLength(4));
      // Presence isolation: home / away / sleeping never inherit guests.
      for (final SukoonPresenceV65 other in <SukoonPresenceV65>[
        SukoonPresenceV65.home,
        SukoonPresenceV65.away,
        SukoonPresenceV65.sleeping,
      ]) {
        expect(
          learner
              .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV65.summer,
                SukoonWeatherV65.heat,
                SukoonTimeBucketV65.morning,
                other,
                SukoonLightingV65.daylight,
                SukoonActivityV65.cooking,
                SukoonMoodV65.calm,
                SukoonEnergyV65.steady,
              ),
          0,
          reason: '$other never inherits guests',
        );
        expect(
          learner
              .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV65.summer,
                SukoonWeatherV65.heat,
                SukoonTimeBucketV65.morning,
                other,
                SukoonLightingV65.daylight,
                SukoonActivityV65.cooking,
                SukoonMoodV65.calm,
                SukoonEnergyV65.steady,
              ),
          0,
        );
        expect(
          learner
              .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV65.summer,
                SukoonWeatherV65.heat,
                SukoonTimeBucketV65.morning,
                other,
                SukoonLightingV65.daylight,
                SukoonActivityV65.cooking,
                SukoonMoodV65.calm,
                SukoonEnergyV65.steady,
              ),
          isEmpty,
        );
      }
      expect(
        learner.learnedPresencesForRoomDaySeasonWeatherTime(
          'النوم',
          6,
          SukoonSeasonV65.summer,
          SukoonWeatherV65.heat,
          SukoonTimeBucketV65.morning,
        ),
        <SukoonPresenceV65>[SukoonPresenceV65.guests],
      );
      expect(
        learner
            .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.home,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        contains('في المنزل'),
      );

      final String explanation = learner
          .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
            'النوم',
            'صباحًا',
            420,
            6,
            SukoonSeasonV65.summer,
            SukoonWeatherV65.heat,
            SukoonTimeBucketV65.morning,
            SukoonPresenceV65.guests,
            SukoonLightingV65.daylight,
            SukoonActivityV65.cooking,
            SukoonMoodV65.calm,
            SukoonEnergyV65.steady,
          );
      expect(explanation, contains('«النوم»'));
      expect(explanation, contains('«صباحًا ٧:٠٠»'));
      expect(explanation, contains('يوم السبت'));
      expect(explanation, contains('الصيف'));
      expect(explanation, contains('بطقس حار'));
      expect(explanation, contains('الصباح'));
      expect(explanation, contains('يوجد ضيوف'));
      expect(explanation, contains('١٠٠٠ بالألف'));
      expect(
        learner
            .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              7,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        contains('لم يتعلّم'),
      );
      expect(
        learner
            .explanationArForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              7,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        contains('يوم الأحد'),
      );
    });

    test('lighting names; dim/warm/dark/bright never inherit daylight', () {
      expect(sukoonLightingNameArV65(SukoonLightingV65.daylight), 'ضوء النهار');
      expect(sukoonLightingNameArV65(SukoonLightingV65.warm), 'إضاءة دافئة');
      expect(sukoonLightingNameArV65(SukoonLightingV65.dim), 'إضاءة خافتة');
      expect(sukoonLightingNameArV65(SukoonLightingV65.dark), 'مظلم');
      expect(sukoonLightingNameArV65(SukoonLightingV65.bright), 'إضاءة ساطعة');
      expect(sukoonLightingNamesArV65, hasLength(5));
      final SukoonMergeLearnerV65 learner = _taughtLearner();
      for (final SukoonLightingV65 other in <SukoonLightingV65>[
        SukoonLightingV65.warm,
        SukoonLightingV65.dim,
        SukoonLightingV65.dark,
        SukoonLightingV65.bright,
      ]) {
        expect(
          learner
              .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV65.summer,
                SukoonWeatherV65.heat,
                SukoonTimeBucketV65.morning,
                SukoonPresenceV65.guests,
                other,
                SukoonActivityV65.cooking,
                SukoonMoodV65.calm,
                SukoonEnergyV65.steady,
              ),
          0,
          reason: '$other never inherits daylight',
        );
        expect(
          learner
              .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV65.summer,
                SukoonWeatherV65.heat,
                SukoonTimeBucketV65.morning,
                SukoonPresenceV65.guests,
                other,
                SukoonActivityV65.cooking,
                SukoonMoodV65.calm,
                SukoonEnergyV65.steady,
              ),
          0,
        );
        expect(
          learner
              .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV65.summer,
                SukoonWeatherV65.heat,
                SukoonTimeBucketV65.morning,
                SukoonPresenceV65.guests,
                other,
                SukoonActivityV65.cooking,
                SukoonMoodV65.calm,
                SukoonEnergyV65.steady,
              ),
          isEmpty,
        );
      }
      expect(
        learner.learnedLightingsForRoomDaySeasonWeatherTimePresence(
          'النوم',
          6,
          SukoonSeasonV65.summer,
          SukoonWeatherV65.heat,
          SukoonTimeBucketV65.morning,
          SukoonPresenceV65.guests,
        ),
        <SukoonLightingV65>[SukoonLightingV65.daylight],
      );
      // Merge under dim does not apply the daylight learning.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
      dim =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV65.summer,
            weather: SukoonWeatherV65.heat,
            timeBucket: SukoonTimeBucketV65.morning,
            presence: SukoonPresenceV65.guests,
            lighting: SukoonLightingV65.dim,
            activity: SukoonActivityV65.cooking,
            mood: SukoonMoodV65.calm,
            energy: SukoonEnergyV65.steady,
          );
      expect(dim.learnedCount, 0);
      expect(dim.lighting, SukoonLightingV65.dim);
      expect(dim.summaryAr, contains('إضاءة خافتة'));
      expect(dim.activity, SukoonActivityV65.cooking);
    });

    test('activity names; rest/work/exercise/reading/gaming never inherit cooking', () {
      expect(sukoonActivityNameArV65(SukoonActivityV65.rest), 'راحة');
      expect(sukoonActivityNameArV65(SukoonActivityV65.work), 'عمل');
      expect(sukoonActivityNameArV65(SukoonActivityV65.exercise), 'رياضة');
      expect(sukoonActivityNameArV65(SukoonActivityV65.cooking), 'طبخ');
      expect(sukoonActivityNameArV65(SukoonActivityV65.reading), 'قراءة');
      expect(sukoonActivityNameArV65(SukoonActivityV65.gaming), 'لعب');
      expect(sukoonActivityNamesArV65, hasLength(6));
      final SukoonMergeLearnerV65 learner = _taughtLearner();
      for (final SukoonActivityV65 other in <SukoonActivityV65>[
        SukoonActivityV65.rest,
        SukoonActivityV65.work,
        SukoonActivityV65.exercise,
        SukoonActivityV65.reading,
        SukoonActivityV65.gaming,
      ]) {
        expect(
          learner
              .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV65.summer,
                SukoonWeatherV65.heat,
                SukoonTimeBucketV65.morning,
                SukoonPresenceV65.guests,
                SukoonLightingV65.daylight,
                other,
                SukoonMoodV65.calm,
                SukoonEnergyV65.steady,
              ),
          0,
          reason: '$other never inherits cooking',
        );
        expect(
          learner
              .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV65.summer,
                SukoonWeatherV65.heat,
                SukoonTimeBucketV65.morning,
                SukoonPresenceV65.guests,
                SukoonLightingV65.daylight,
                other,
                SukoonMoodV65.calm,
                SukoonEnergyV65.steady,
              ),
          isEmpty,
        );
      }
      expect(
        learner.learnedActivitiesForRoomDaySeasonWeatherTimePresenceLighting(
          'النوم',
          6,
          SukoonSeasonV65.summer,
          SukoonWeatherV65.heat,
          SukoonTimeBucketV65.morning,
          SukoonPresenceV65.guests,
          SukoonLightingV65.daylight,
        ),
        <SukoonActivityV65>[SukoonActivityV65.cooking],
      );
      // Merge under rest does not apply the cooking learning.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
      rest =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV65.summer,
            weather: SukoonWeatherV65.heat,
            timeBucket: SukoonTimeBucketV65.morning,
            presence: SukoonPresenceV65.guests,
            lighting: SukoonLightingV65.daylight,
            activity: SukoonActivityV65.rest,
            mood: SukoonMoodV65.calm,
            energy: SukoonEnergyV65.steady,
          );
      expect(rest.learnedCount, 0);
      expect(rest.activity, SukoonActivityV65.rest);
      expect(rest.summaryAr, contains('بنشاط راحة بمزاج هادئ بطاقة مستقرة'));
      expect(rest.mood, SukoonMoodV65.calm);
      expect(rest.moodName, 'هادئ');
    });

    test('mood names; focused/tired/joyful/stressed never inherit calm', () {
      expect(sukoonMoodNameArV65(SukoonMoodV65.calm), 'هادئ');
      expect(sukoonMoodNameArV65(SukoonMoodV65.focused), 'مركّز');
      expect(sukoonMoodNameArV65(SukoonMoodV65.tired), 'متعب');
      expect(sukoonMoodNameArV65(SukoonMoodV65.joyful), 'مبتهج');
      expect(sukoonMoodNameArV65(SukoonMoodV65.stressed), 'متوتر');
      expect(sukoonMoodNamesArV65, hasLength(5));
      final SukoonMergeLearnerV65 learner = _taughtLearner();
      for (final SukoonMoodV65 other in <SukoonMoodV65>[
        SukoonMoodV65.focused,
        SukoonMoodV65.tired,
        SukoonMoodV65.joyful,
        SukoonMoodV65.stressed,
      ]) {
        expect(
          learner
              .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV65.summer,
                SukoonWeatherV65.heat,
                SukoonTimeBucketV65.morning,
                SukoonPresenceV65.guests,
                SukoonLightingV65.daylight,
                SukoonActivityV65.cooking,
                other,
                SukoonEnergyV65.steady,
              ),
          0,
          reason: '$other never inherits calm',
        );
        expect(
          learner
              .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV65.summer,
                SukoonWeatherV65.heat,
                SukoonTimeBucketV65.morning,
                SukoonPresenceV65.guests,
                SukoonLightingV65.daylight,
                SukoonActivityV65.cooking,
                other,
                SukoonEnergyV65.steady,
              ),
          isEmpty,
        );
        expect(
          learner
              .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV65.summer,
                SukoonWeatherV65.heat,
                SukoonTimeBucketV65.morning,
                SukoonPresenceV65.guests,
                SukoonLightingV65.daylight,
                SukoonActivityV65.cooking,
                other,
                SukoonEnergyV65.steady,
              ),
          0,
        );
      }
      expect(
        learner.learnedMoodsForRoomDaySeasonWeatherTimePresenceLightingActivity(
          'النوم',
          6,
          SukoonSeasonV65.summer,
          SukoonWeatherV65.heat,
          SukoonTimeBucketV65.morning,
          SukoonPresenceV65.guests,
          SukoonLightingV65.daylight,
          SukoonActivityV65.cooking,
        ),
        <SukoonMoodV65>[SukoonMoodV65.calm],
      );
      // Merge under stressed does not apply the calm learning.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
      stressed =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV65.summer,
            weather: SukoonWeatherV65.heat,
            timeBucket: SukoonTimeBucketV65.morning,
            presence: SukoonPresenceV65.guests,
            lighting: SukoonLightingV65.daylight,
            activity: SukoonActivityV65.cooking,
            mood: SukoonMoodV65.stressed,
            energy: SukoonEnergyV65.steady,
          );
      expect(stressed.learnedCount, 0);
      expect(stressed.mood, SukoonMoodV65.stressed);
      expect(stressed.summaryAr, contains('بمزاج متوتر'));
      // Same undecuple under calm still decides at ١٠٠٠‰.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
      calm =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV65.summer,
            weather: SukoonWeatherV65.heat,
            timeBucket: SukoonTimeBucketV65.morning,
            presence: SukoonPresenceV65.guests,
            lighting: SukoonLightingV65.daylight,
            activity: SukoonActivityV65.cooking,
            mood: SukoonMoodV65.calm,
            energy: SukoonEnergyV65.steady,
          );
      expect(calm.learnedCount, 1);
      expect(calm.decisions.single.reasonAr, contains('بنشاط طبخ بمزاج هادئ'));
    });

    test('a tie in one undecuple teaches nothing there', () {
      final SukoonMergeLearnerV65 learner = SukoonMergeLearnerV65();
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV65.summer,
        weather: SukoonWeatherV65.heat,
        timeBucket: SukoonTimeBucketV65.morning,
        presence: SukoonPresenceV65.guests,
        lighting: SukoonLightingV65.daylight,
        activity: SukoonActivityV65.cooking,
        mood: SukoonMoodV65.calm,
        energy: SukoonEnergyV65.steady,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV65.summer,
        weather: SukoonWeatherV65.heat,
        timeBucket: SukoonTimeBucketV65.morning,
        presence: SukoonPresenceV65.guests,
        lighting: SukoonLightingV65.daylight,
        activity: SukoonActivityV65.cooking,
        mood: SukoonMoodV65.calm,
        energy: SukoonEnergyV65.steady,
        resolution: SukoonConflictResolutionV56.useSource,
      );
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        500,
      );
      expect(
        learner
            .preferredResolutionForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        isNull,
      );
      expect(
        learner
            .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        contains('تعادل'),
      );
    });

    test('clear undecuple / clear room-day-presence forget only their scope', () {
      final SukoonMergeLearnerV65 learner = _taughtLearner();
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 7,
        season: SukoonSeasonV65.summer,
        weather: SukoonWeatherV65.heat,
        timeBucket: SukoonTimeBucketV65.morning,
        presence: SukoonPresenceV65.guests,
        lighting: SukoonLightingV65.daylight,
        activity: SukoonActivityV65.cooking,
        mood: SukoonMoodV65.calm,
        energy: SukoonEnergyV65.steady,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      learner
          .clearRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
            'النوم',
            'صباحًا',
            420,
            6,
            SukoonSeasonV65.summer,
            SukoonWeatherV65.heat,
            SukoonTimeBucketV65.morning,
            SukoonPresenceV65.guests,
            SukoonLightingV65.daylight,
            SukoonActivityV65.cooking,
            SukoonMoodV65.calm,
            SukoonEnergyV65.steady,
          );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        0,
      );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              7,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        1,
      );
      learner.clearRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
        'النوم',
        7,
        SukoonSeasonV65.summer,
        SukoonWeatherV65.heat,
        SukoonTimeBucketV65.morning,
        SukoonPresenceV65.guests,
        SukoonLightingV65.daylight,
        SukoonActivityV65.cooking,
        SukoonMoodV65.calm,
        SukoonEnergyV65.steady,
      );
      expect(learner.totalChoices, 0);
      expect(learner.learnedRooms, isEmpty);
    });
  });

  group('sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65 pure', () {
    test('≥٦٠٠‰ in same undecuple decides, reason names all ten', () {
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
      r = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
        target: _target(),
        source: _source(),
        learner: _taughtLearner(),
        roomName: 'النوم',
        weekday: DateTime.saturday,
        season: SukoonSeasonV65.summer,
        weather: SukoonWeatherV65.heat,
        timeBucket: SukoonTimeBucketV65.morning,
        presence: SukoonPresenceV65.guests,
        lighting: SukoonLightingV65.daylight,
        activity: SukoonActivityV65.cooking,
        mood: SukoonMoodV65.calm,
        energy: SukoonEnergyV65.steady,
      );
      expect(r.weekday, DateTime.saturday);
      expect(r.weekdayName, 'السبت');
      expect(r.learnedCount, 1);
      expect(r.decisions, hasLength(1));
      expect(r.decisions.single.rule, SukoonMergeAutoRuleV56.learnedPreference);
      expect(r.decisions.single.reasonAr, contains('غرفة «النوم»'));
      expect(r.decisions.single.reasonAr, contains('خانة «صباحًا ٧:٠٠»'));
      expect(r.decisions.single.reasonAr, contains('يوم السبت'));
      expect(r.decisions.single.reasonAr, contains('الصيف'));
      expect(r.decisions.single.reasonAr, contains('بطقس حار'));
      expect(r.decisions.single.reasonAr, contains('الصباح'));
      expect(r.decisions.single.reasonAr, contains('يوجد ضيوف'));
      expect(r.decisions.single.reasonAr, contains('بإضاءة ضوء النهار'));
      expect(r.decisions.single.reasonAr, contains('بنشاط طبخ بمزاج هادئ'));
      expect(r.decisions.single.reasonAr, contains('١٠٠٠ بالألف'));
      expect(r.season, SukoonSeasonV65.summer);
      expect(r.weather, SukoonWeatherV65.heat);
      expect(r.weatherName, 'حار');
      expect(r.timeBucket, SukoonTimeBucketV65.morning);
      expect(r.timeBucketName, 'الصباح');
      expect(r.presence, SukoonPresenceV65.guests);
      expect(r.lighting, SukoonLightingV65.daylight);
      expect(r.lightingName, 'ضوء النهار');
      expect(r.activity, SukoonActivityV65.cooking);
      expect(r.activityName, 'طبخ');
      expect(r.presenceName, 'يوجد ضيوف');
      // useSource won: merged صباحًا is on/٢٢, رياضة added.
      expect(r.result.changedCount, 1);
      expect(r.result.addedCount, 1);
      expect(r.merged.first.enabled, isTrue);
      expect(r.merged.first.temp, 22);
      expect(r.summaryAr, contains('يوم السبت'));
      expect(r.summaryAr, contains('يوجد ضيوف'));
      expect(r.summaryAr, contains('ضوء النهار'));
      expect(r.summaryAr, contains('بنشاط طبخ بمزاج هادئ'));
    });

    test('another presence, time bucket, weather, season, day, slot or room never decides', () {
      // Same room+slot, Sunday: Saturday's learning must not leak.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
      sunday =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.sunday,
            season: SukoonSeasonV65.summer,
            weather: SukoonWeatherV65.heat,
            timeBucket: SukoonTimeBucketV65.morning,
            presence: SukoonPresenceV65.guests,
            lighting: SukoonLightingV65.daylight,
            activity: SukoonActivityV65.cooking,
            mood: SukoonMoodV65.calm,
            energy: SukoonEnergyV65.steady,
          );
      expect(sunday.learnedCount, 0);
      expect(
        sunday.decisions.single.rule,
        isNot(SukoonMergeAutoRuleV56.learnedPreference),
      );
      // Auto rule instead: enabled source wins (announced).
      expect(sunday.decisions.single.rule, SukoonMergeAutoRuleV56.enabledWins);

      // Same room+slot+day+season, rainy weather: heat learning
      // must not leak across weather.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
      rainy =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV65.summer,
            weather: SukoonWeatherV65.rain,
            timeBucket: SukoonTimeBucketV65.morning,
            presence: SukoonPresenceV65.guests,
            lighting: SukoonLightingV65.daylight,
            activity: SukoonActivityV65.cooking,
            mood: SukoonMoodV65.calm,
            energy: SukoonEnergyV65.steady,
          );
      expect(rainy.learnedCount, 0);
      expect(
        rainy.decisions.single.rule,
        isNot(SukoonMergeAutoRuleV56.learnedPreference),
      );
      // Same undecuple but winter season: also isolated.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
      winter =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV65.winter,
            weather: SukoonWeatherV65.heat,
            timeBucket: SukoonTimeBucketV65.morning,
            presence: SukoonPresenceV65.guests,
            lighting: SukoonLightingV65.daylight,
            activity: SukoonActivityV65.cooking,
            mood: SukoonMoodV65.calm,
            energy: SukoonEnergyV65.steady,
          );
      expect(winter.learnedCount, 0);

      // Same undecuple but evening time bucket: morning learning
      // must not leak across time buckets.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
      evening =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV65.summer,
            weather: SukoonWeatherV65.heat,
            timeBucket: SukoonTimeBucketV65.evening,
            presence: SukoonPresenceV65.guests,
            lighting: SukoonLightingV65.daylight,
            activity: SukoonActivityV65.cooking,
            mood: SukoonMoodV65.calm,
            energy: SukoonEnergyV65.steady,
          );
      expect(evening.learnedCount, 0);
      expect(
        evening.decisions.single.rule,
        isNot(SukoonMergeAutoRuleV56.learnedPreference),
      );
      expect(evening.timeBucket, SukoonTimeBucketV65.evening);
      expect(evening.timeBucketName, 'المساء');

      // Same everything but home presence: guests learning must
      // not leak — home never inherits guests (and vice versa).
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
      home =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV65.summer,
            weather: SukoonWeatherV65.heat,
            timeBucket: SukoonTimeBucketV65.morning,
            presence: SukoonPresenceV65.home,
            lighting: SukoonLightingV65.daylight,
            activity: SukoonActivityV65.cooking,
            mood: SukoonMoodV65.calm,
            energy: SukoonEnergyV65.steady,
          );
      expect(home.learnedCount, 0);
      expect(
        home.decisions.single.rule,
        isNot(SukoonMergeAutoRuleV56.learnedPreference),
      );
      expect(home.presence, SukoonPresenceV65.home);
      expect(home.presenceName, 'في المنزل');

      // Same day+slot, another room.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
      otherRoom =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'المعيشة',
            weekday: DateTime.saturday,
            season: SukoonSeasonV65.summer,
            weather: SukoonWeatherV65.heat,
            timeBucket: SukoonTimeBucketV65.morning,
            presence: SukoonPresenceV65.guests,
            lighting: SukoonLightingV65.daylight,
            activity: SukoonActivityV65.cooking,
            mood: SukoonMoodV65.calm,
            energy: SukoonEnergyV65.steady,
          );
      expect(otherRoom.learnedCount, 0);

      // Same room+day, taught on a different slot.
      final SukoonMergeLearnerV65 otherSlot = SukoonMergeLearnerV65();
      for (int i = 0; i < 3; i++) {
        otherSlot.recordManualChoice(
          roomName: 'النوم',
          label: 'مساءً',
          minute: 1170,
          weekday: DateTime.saturday,
          season: SukoonSeasonV65.summer,
          weather: SukoonWeatherV65.heat,
          timeBucket: SukoonTimeBucketV65.morning,
          presence: SukoonPresenceV65.guests,
          lighting: SukoonLightingV65.daylight,
          activity: SukoonActivityV65.cooking,
          mood: SukoonMoodV65.calm,
          energy: SukoonEnergyV65.steady,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
      r = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
        target: _target(),
        source: _source(),
        learner: otherSlot,
        roomName: 'النوم',
        weekday: DateTime.saturday,
        season: SukoonSeasonV65.summer,
        weather: SukoonWeatherV65.heat,
        timeBucket: SukoonTimeBucketV65.morning,
        presence: SukoonPresenceV65.guests,
        lighting: SukoonLightingV65.daylight,
        activity: SukoonActivityV65.cooking,
        mood: SukoonMoodV65.calm,
        energy: SukoonEnergyV65.steady,
      );
      expect(r.learnedCount, 0);
    });

    test('below ٦٠٠‰ in that undecuple the suggestion is not applied', () {
      final SukoonMergeLearnerV65 learner = SukoonMergeLearnerV65();
      // ٢ keep vs ٣ use on Saturday = ٦٠٠‰ exactly → decides.
      // ٢ keep vs ٢ use... build ٥٠٠‰ tie and ٥٧١‰ (٤/٧) cases.
      for (int i = 0; i < 4; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV65.summer,
          weather: SukoonWeatherV65.heat,
          timeBucket: SukoonTimeBucketV65.morning,
          presence: SukoonPresenceV65.guests,
          lighting: SukoonLightingV65.daylight,
          activity: SukoonActivityV65.cooking,
          mood: SukoonMoodV65.calm,
          energy: SukoonEnergyV65.steady,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      for (int i = 0; i < 3; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV65.summer,
          weather: SukoonWeatherV65.heat,
          timeBucket: SukoonTimeBucketV65.morning,
          presence: SukoonPresenceV65.guests,
          lighting: SukoonLightingV65.daylight,
          activity: SukoonActivityV65.cooking,
          mood: SukoonMoodV65.calm,
          energy: SukoonEnergyV65.steady,
          resolution: SukoonConflictResolutionV56.useSource,
        );
      }
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        571,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
      below =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: 6,
            season: SukoonSeasonV65.summer,
            weather: SukoonWeatherV65.heat,
            timeBucket: SukoonTimeBucketV65.morning,
            presence: SukoonPresenceV65.guests,
            lighting: SukoonLightingV65.daylight,
            activity: SukoonActivityV65.cooking,
            mood: SukoonMoodV65.calm,
            energy: SukoonEnergyV65.steady,
          );
      expect(below.learnedCount, 0);

      // One more keep: ٥/٨ = ٦٢٥‰ ≥ ٦٠٠ → learned decides (keep).
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV65.summer,
        weather: SukoonWeatherV65.heat,
        timeBucket: SukoonTimeBucketV65.morning,
        presence: SukoonPresenceV65.guests,
        lighting: SukoonLightingV65.daylight,
        activity: SukoonActivityV65.cooking,
        mood: SukoonMoodV65.calm,
        energy: SukoonEnergyV65.steady,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
      above =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: 6,
            season: SukoonSeasonV65.summer,
            weather: SukoonWeatherV65.heat,
            timeBucket: SukoonTimeBucketV65.morning,
            presence: SukoonPresenceV65.guests,
            lighting: SukoonLightingV65.daylight,
            activity: SukoonActivityV65.cooking,
            mood: SukoonMoodV65.calm,
            energy: SukoonEnergyV65.steady,
          );
      expect(above.learnedCount, 1);
      expect(above.result.changedCount, 0);
      expect(above.merged.first.enabled, isFalse);
      expect(above.decisions.single.reasonAr, contains('٦٢٥ بالألف'));
    });

    test('exactly ٦٠٠‰ (٣/٥) in same undecuple decides; ٥٠٠‰ does not', () {
      final SukoonMergeLearnerV65 learner = SukoonMergeLearnerV65();
      for (int i = 0; i < 3; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV65.summer,
          weather: SukoonWeatherV65.heat,
          timeBucket: SukoonTimeBucketV65.morning,
          presence: SukoonPresenceV65.guests,
          lighting: SukoonLightingV65.daylight,
          activity: SukoonActivityV65.cooking,
          mood: SukoonMoodV65.calm,
          energy: SukoonEnergyV65.steady,
          resolution: SukoonConflictResolutionV56.useSource,
        );
      }
      for (int i = 0; i < 2; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV65.summer,
          weather: SukoonWeatherV65.heat,
          timeBucket: SukoonTimeBucketV65.morning,
          presence: SukoonPresenceV65.guests,
          lighting: SukoonLightingV65.daylight,
          activity: SukoonActivityV65.cooking,
          mood: SukoonMoodV65.calm,
          energy: SukoonEnergyV65.steady,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        600,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
      at =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: 6,
            season: SukoonSeasonV65.summer,
            weather: SukoonWeatherV65.heat,
            timeBucket: SukoonTimeBucketV65.morning,
            presence: SukoonPresenceV65.guests,
            lighting: SukoonLightingV65.daylight,
            activity: SukoonActivityV65.cooking,
            mood: SukoonMoodV65.calm,
            energy: SukoonEnergyV65.steady,
          );
      expect(at.learnedCount, 1);
      expect(at.decisions.single.reasonAr, contains('٦٠٠ بالألف'));
      expect(at.decisions.single.reasonAr, contains('يوجد ضيوف'));
    });

    test('explicit manual resolution always beats the learner', () {
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
      r = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
        target: _target(),
        source: _source(),
        learner: _taughtLearner(),
        roomName: 'النوم',
        weekday: DateTime.saturday,
        season: SukoonSeasonV65.summer,
        weather: SukoonWeatherV65.heat,
        timeBucket: SukoonTimeBucketV65.morning,
        presence: SukoonPresenceV65.guests,
        lighting: SukoonLightingV65.daylight,
        activity: SukoonActivityV65.cooking,
        mood: SukoonMoodV65.calm,
        energy: SukoonEnergyV65.steady,
        resolutions: const <String, SukoonConflictResolutionV56>{
          'صباحًا@420': SukoonConflictResolutionV56.keepTarget,
        },
      );
      expect(r.learnedCount, 0);
      expect(r.manualCount, 1);
      expect(r.decisions.single.rule, SukoonMergeAutoRuleV56.manualChoice);
      expect(r.decisions.single.reasonAr, contains('يوم السبت'));
      expect(r.decisions.single.reasonAr, contains('يوجد ضيوف'));
      expect(r.result.changedCount, 0);
      expect(r.merged.first.enabled, isFalse);
    });
  });

  group('SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65 widget', () {
    testWidgets('sheet reason names all ten; override teaches undecuple', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SukoonMergeLearnerV65 learner = _taughtLearner();
      final List<
        SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
      >
      applied =
          <
            SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
          >[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV65.summer,
            weather: SukoonWeatherV65.heat,
            timeBucket: SukoonTimeBucketV65.morning,
            presence: SukoonPresenceV65.guests,
            lighting: SukoonLightingV65.daylight,
            activity: SukoonActivityV65.cooking,
            mood: SukoonMoodV65.calm,
            energy: SukoonEnergyV65.steady,
            sourceRoomName: 'المعيشة',
            onApply: applied.add,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('يوم السبت'), findsWidgets);
      expect(find.textContaining('يوجد ضيوف'), findsWidgets);
      expect(find.textContaining('سيحسم التعلّم ١'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-open-v65')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('merge-learn-day-sheet-v65')),
        findsOneWidget,
      );
      expect(find.textContaining('تعلّم في غرفة «النوم»'), findsWidgets);
      expect(find.textContaining('خانة «صباحًا ٧:٠٠»'), findsWidgets);
      expect(find.textContaining('يوم السبت'), findsWidgets);
      expect(
        tester
            .getSize(
              find.byKey(
                const ValueKey<String>('merge-learn-day-chip-v65-0-keep'),
              ),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-chip-v65-0-keep')),
      );
      await tester.pump();
      // Nothing is learned until confirm.
      expect(
        learner
            .keepTargetCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        0,
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v65')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v65')),
      );
      await tester.pumpAndSettle();
      expect(applied, hasLength(1));
      expect(applied.single.roomName, 'النوم');
      expect(applied.single.weekday, DateTime.saturday);
      expect(applied.single.weather, SukoonWeatherV65.heat);
      expect(applied.single.timeBucket, SukoonTimeBucketV65.morning);
      expect(applied.single.presence, SukoonPresenceV65.guests);
      expect(applied.single.manualCount, 1);
      expect(applied.single.result.changedCount, 0);
      // Recorded into (النوم، صباحًا، السبت) only — not Sunday.
      expect(
        learner
            .keepTargetCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        1,
      );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'صباحًا',
              420,
              7,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        0,
      );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              'مساءً',
              1170,
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
              SukoonEnergyV65.steady,
            ),
        0,
      );
      expect(learner.totalChoices, 4);
    });

    testWidgets('cancel teaches nothing; defaults never teach', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SukoonMergeLearnerV65 learner = _taughtLearner();
      final List<
        SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
      >
      applied =
          <
            SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
          >[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV65.summer,
            weather: SukoonWeatherV65.heat,
            timeBucket: SukoonTimeBucketV65.morning,
            presence: SukoonPresenceV65.guests,
            lighting: SukoonLightingV65.daylight,
            activity: SukoonActivityV65.cooking,
            mood: SukoonMoodV65.calm,
            energy: SukoonEnergyV65.steady,
            onApply: applied.add,
          ),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-open-v65')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-chip-v65-0-keep')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-cancel-v65')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-cancel-v65')),
      );
      await tester.pumpAndSettle();
      expect(applied, isEmpty);
      expect(learner.totalChoices, 3);

      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-open-v65')),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v65')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v65')),
      );
      await tester.pumpAndSettle();
      expect(applied, hasLength(1));
      expect(applied.single.learnedCount, 1);
      expect(learner.totalChoices, 3);
    });

    test('energy names; low/high/peak never inherit steady', () {
      expect(sukoonEnergyNameArV65(SukoonEnergyV65.low), 'منخفضة');
      expect(sukoonEnergyNameArV65(SukoonEnergyV65.steady), 'مستقرة');
      expect(sukoonEnergyNameArV65(SukoonEnergyV65.high), 'عالية');
      expect(sukoonEnergyNameArV65(SukoonEnergyV65.peak), 'قصوى');
      expect(sukoonEnergyNamesArV65, hasLength(4));
      final SukoonMergeLearnerV65 learner = _taughtLearner();
      for (final SukoonEnergyV65 other in <SukoonEnergyV65>[
        SukoonEnergyV65.low,
        SukoonEnergyV65.high,
        SukoonEnergyV65.peak,
      ]) {
        expect(
          learner
              .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV65.summer,
                SukoonWeatherV65.heat,
                SukoonTimeBucketV65.morning,
                SukoonPresenceV65.guests,
                SukoonLightingV65.daylight,
                SukoonActivityV65.cooking,
                SukoonMoodV65.calm,
                other,
              ),
          0,
          reason: '$other never inherits steady',
        );
        expect(
          learner
              .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV65.summer,
                SukoonWeatherV65.heat,
                SukoonTimeBucketV65.morning,
                SukoonPresenceV65.guests,
                SukoonLightingV65.daylight,
                SukoonActivityV65.cooking,
                SukoonMoodV65.calm,
                other,
              ),
          0,
        );
      }
      expect(
        learner
            .learnedEnergiesForRoomDaySeasonWeatherTimePresenceLightingActivityMood(
              'النوم',
              6,
              SukoonSeasonV65.summer,
              SukoonWeatherV65.heat,
              SukoonTimeBucketV65.morning,
              SukoonPresenceV65.guests,
              SukoonLightingV65.daylight,
              SukoonActivityV65.cooking,
              SukoonMoodV65.calm,
            ),
        <SukoonEnergyV65>[SukoonEnergyV65.steady],
      );
    });

    testWidgets('Sunday / home surface does not inherit Saturday guests', (
      WidgetTester tester,
    ) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.sunday,
            season: SukoonSeasonV65.summer,
            weather: SukoonWeatherV65.heat,
            timeBucket: SukoonTimeBucketV65.morning,
            presence: SukoonPresenceV65.guests,
            lighting: SukoonLightingV65.daylight,
            activity: SukoonActivityV65.cooking,
            mood: SukoonMoodV65.calm,
            energy: SukoonEnergyV65.steady,
            onApply: (_) {},
          ),
        ),
      );
      expect(find.textContaining('يوم الأحد'), findsWidgets);
      expect(find.textContaining('سيحسم التعلّم ٠'), findsOneWidget);
      expect(
        find.textContaining('لم يتعلّم دمج غرفة «النوم» يوم الأحد'),
        findsOneWidget,
      );
      // Evening-bucket surface on Saturday does not inherit the
      // morning bucket's learning either.
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV65.summer,
            weather: SukoonWeatherV65.heat,
            timeBucket: SukoonTimeBucketV65.evening,
            presence: SukoonPresenceV65.guests,
            lighting: SukoonLightingV65.daylight,
            activity: SukoonActivityV65.cooking,
            mood: SukoonMoodV65.calm,
            energy: SukoonEnergyV65.steady,
            onApply: (_) {},
          ),
        ),
      );
      expect(find.textContaining('المساء'), findsWidgets);
      expect(find.textContaining('سيحسم التعلّم ٠'), findsOneWidget);
      // Home-presence surface on Saturday morning does not
      // inherit the guests learning either.
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV65.summer,
            weather: SukoonWeatherV65.heat,
            timeBucket: SukoonTimeBucketV65.morning,
            presence: SukoonPresenceV65.home,
            lighting: SukoonLightingV65.daylight,
            activity: SukoonActivityV65.cooking,
            mood: SukoonMoodV65.calm,
            energy: SukoonEnergyV65.steady,
            onApply: (_) {},
          ),
        ),
      );
      expect(find.textContaining('في المنزل'), findsWidgets);
      expect(find.textContaining('سيحسم التعلّم ٠'), findsOneWidget);
    });
  });

  group('SukoonUndoSwipePreview18V65 widget', () {
    List<SukoonUndoEntryV49> entries() => const <SukoonUndoEntryV49>[
      SukoonUndoEntryV49(label: 'فتح أولي'),
      SukoonUndoEntryV49(label: 'تجهيز أولي'),
      SukoonUndoEntryV49(label: 'إعداد أولي'),
      SukoonUndoEntryV49(label: 'مزامنة ملفات'),
      SukoonUndoEntryV49(label: 'نسخ احتياطي'),
      SukoonUndoEntryV49(label: 'تهيئة اليوم'),
      SukoonUndoEntryV49(label: 'بدء اليوم'),
      SukoonUndoEntryV49(label: 'فتح اليوم'),
      SukoonUndoEntryV49(label: 'تغيير درجة الحرارة'),
      SukoonUndoEntryV49(label: 'تعديل إعدادات'),
      SukoonUndoEntryV49(label: 'إنشاء ملف'),
      SukoonUndoEntryV49(label: 'نقل مجلد'),
      SukoonUndoEntryV49(label: 'حذف ٣ ملفات'),
      SukoonUndoEntryV49(label: 'إعادة تسمية'),
      SukoonUndoEntryV49(label: 'ضغط أرشيف'),
      SukoonUndoEntryV49(label: 'أرشفة صور'),
      SukoonUndoEntryV49(label: 'تصدير نسخة'),
      SukoonUndoEntryV49(label: 'حفظ نسخة'),
    ];

    test('compact thresholds 24…432, counter names, preview steps', () {
      expect(SukoonUndoSwipePreview18V65.commitThreshold, 24);
      expect(SukoonUndoSwipePreview18V65.stageThresholds, hasLength(18));
      expect(SukoonUndoSwipePreview18V65.stageThresholds.first, 24);
      expect(SukoonUndoSwipePreview18V65.stageThresholds.last, 432);
      expect(sukoonUndoStageThresholdsV65, <double>[
        24,
        48,
        72,
        96,
        120,
        144,
        168,
        192,
        216,
        240,
        264,
        288,
        312,
        336,
        360,
        384,
        408,
        432,
      ]);
      expect(SukoonUndoSwipePreview18V65.maxOffsetPx, lessThan(21));
      expect(sukoonUndoPreviewStepsV65(absDx: 0, available: 18), 1);
      expect(sukoonUndoPreviewStepsV65(absDx: 24, available: 18), 1);
      expect(sukoonUndoPreviewStepsV65(absDx: 25, available: 18), 1);
      expect(sukoonUndoPreviewStepsV65(absDx: 49, available: 18), 2);
      expect(sukoonUndoPreviewStepsV65(absDx: 337, available: 18), 14);
      expect(sukoonUndoPreviewStepsV65(absDx: 361, available: 18), 15);
      expect(sukoonUndoPreviewStepsV65(absDx: 385, available: 18), 16);
      expect(sukoonUndoPreviewStepsV65(absDx: 409, available: 18), 17);
      expect(sukoonUndoPreviewStepsV65(absDx: 433, available: 18), 18);
      expect(sukoonUndoPreviewStepsV65(absDx: 900, available: 18), 18);
      expect(sukoonUndoPreviewStepsV65(absDx: 900, available: 3), 3);
      expect(sukoonUndoPreviewStepsV65(absDx: 900, available: 0), 0);
      expect(sukoonUndoCounterTextV65(stage: 0), '٠/١٨ · جاهز');
      expect(
        sukoonUndoCounterTextV65(stage: 3, actionLabel: 'حذف ٣ ملفات'),
        '٣/١٨ · حذف',
      );
      expect(sukoonUndoCounterTextV65(stage: 14), '١٤/١٨ · الرابعة عشرة');
      expect(sukoonUndoCounterTextV65(stage: 15), '١٥/١٨ · الخامسة عشرة');
      expect(sukoonUndoCounterTextV65(stage: 16), '١٦/١٨ · السادسة عشرة');
      expect(sukoonUndoCounterTextV65(stage: 17), '١٧/١٨ · السابعة عشرة');
      expect(sukoonUndoCounterTextV65(stage: 18), '١٨/١٨ · الثامنة عشرة');
      expect(sukoonUndoCounterTextV65(stage: 99), '١٨/١٨ · الثامنة عشرة');
      expect(sukoonUndoStageNameV65(1), 'الأولى');
      expect(sukoonUndoStageNameV65(15), 'الخامسة عشرة');
      expect(sukoonUndoStageNameV65(16), 'السادسة عشرة');
      expect(sukoonUndoStageNameV65(17), 'السابعة عشرة');
      expect(sukoonUndoStageNameV65(18), 'الثامنة عشرة');
      expect(sukoonUndoStageOrdinalNamesArV65, hasLength(19));
    });

    testWidgets(
      'counter always visible naming stage; commits exactly eighteen',
      (WidgetTester tester) async {
        _big(tester);
        final List<int> undoSteps = <int>[];
        await tester.pumpWidget(
          _app(
            SukoonUndoSwipePreview18V65(
              entries: entries(),
              onUndoSteps: undoSteps.add,
              onRedoSteps: (_) {},
            ),
            width: 500,
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.textContaining('آخر إجراء: حفظ نسخة'), findsOneWidget);
        // Counter chip visible at rest, naming stage zero.
        expect(
          find.byKey(const ValueKey<String>('undo-swipe18-counter-v65')),
          findsOneWidget,
        );
        expect(find.text('٠/١٨ · جاهز'), findsOneWidget);

        final Offset start =
            tester.getCenter(
              find.byKey(const ValueKey<String>('undo-swipe-preview18-v65')),
            ) +
            const Offset(220, 0);
        final TestGesture gesture = await tester.startGesture(start);
        await gesture.moveBy(const Offset(-40, 0)); // past ٢٤
        await tester.pump();
        expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
        expect(find.text('١/١٨ · حفظ'), findsOneWidget);
        await gesture.moveBy(const Offset(-24, 0)); // ٩٠ > ٨٠
        await tester.pump();
        expect(
          find.textContaining('التراجع خطوتين: حفظ، تصدير'),
          findsOneWidget,
        );
        expect(find.text('٢/١٨ · تصدير'), findsOneWidget);
        await gesture.moveBy(const Offset(-24, 0)); // ١٣٠ > ١٢٠
        await tester.pump();
        expect(find.textContaining('التراجع ٣ خطوات'), findsOneWidget);
        expect(find.text('٣/١٨ · أرشفة'), findsOneWidget);
        await gesture.moveBy(const Offset(-24, 0)); // ١٧٠
        await tester.pump();
        expect(find.text('٤/١٨ · ضغط'), findsOneWidget);
        await gesture.moveBy(const Offset(-24, 0)); // ٢١٠
        await tester.pump();
        expect(find.text('٥/١٨ · تسمية'), findsOneWidget);
        await gesture.moveBy(const Offset(-24, 0)); // ٢٥٠
        await tester.pump();
        expect(find.text('٦/١٨ · حذف'), findsOneWidget);
        await gesture.moveBy(const Offset(-24, 0)); // ٢٩٠
        await tester.pump();
        expect(find.text('٧/١٨ · نقل'), findsOneWidget);
        await gesture.moveBy(const Offset(-24, 0)); // ٣٣٠
        await tester.pump();
        expect(find.text('٨/١٨ · إنشاء'), findsOneWidget);
        await gesture.moveBy(const Offset(-24, 0)); // ٣٧٠
        await tester.pump();
        expect(find.text('٩/١٨ · إعدادات'), findsOneWidget);
        await gesture.moveBy(const Offset(-24, 0)); // ٤١٠ > ٤٠٠
        await tester.pump();
        expect(find.text('١٠/١٨ · حرارة'), findsOneWidget);
        await gesture.moveBy(const Offset(-24, 0)); // ٣٩٠ > ٣٦٣
        await tester.pump();
        expect(find.text('١١/١٨ · فتح'), findsOneWidget);
        await gesture.moveBy(const Offset(-24, 0)); // ٤٢٤ > ٣٩٦
        await tester.pump();
        expect(find.text('١٢/١٨ · بدء'), findsOneWidget);
        await gesture.moveBy(const Offset(-24, 0)); // ٤٥٨ > ٤٢٩
        await tester.pump();
        expect(find.text('١٣/١٨ · تهيئة'), findsOneWidget);
        await gesture.moveBy(const Offset(-24, 0)); // ٤١٤ > ٣٩٢
        await tester.pump();
        expect(find.text('١٤/١٨ · نسخ'), findsOneWidget);
        await gesture.moveBy(const Offset(-24, 0)); // ٤٤٠ > ٣٩٠
        await tester.pump();
        expect(find.text('١٥/١٨ · مزامنة'), findsOneWidget);
        await gesture.moveBy(const Offset(-24, 0));
        await tester.pump();
        expect(find.text('١٦/١٨ · إعداد'), findsOneWidget);
        await gesture.moveBy(const Offset(-24, 0));
        await tester.pump();
        expect(find.text('١٧/١٨ · تجهيز'), findsOneWidget);
        await gesture.moveBy(const Offset(-24, 0));
        await tester.pump();
        expect(find.text('١٨/١٨ · فتح'), findsOneWidget);
        final Text preview = tester.widget<Text>(
          find.byKey(const ValueKey<String>('undo-swipe18-preview-text-v65')),
        );
        expect(
          preview.data,
          'التراجع ١٨ خطوات: حفظ، تصدير، أرشفة، ضغط، تسمية، حذف، '
          'نقل، إنشاء، إعدادات، حرارة، فتح، بدء، تهيئة، نسخ، مزامنة، إعداد، تجهيز، فتح',
        );
        expect(preview.maxLines, lessThanOrEqualTo(3));
        expect(
          find.byKey(const ValueKey<String>('undo-swipe18-mini-dots-v65')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await gesture.up();
        await tester.pump();
        // Commits exactly the previewed count.
        expect(undoSteps, <int>[18]);
        expect(find.text('٠/١٨ · جاهز'), findsOneWidget);
      },
    );

    testWidgets('semantics names the stage: المرحلة X من ١٨', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview18V65(
            entries: entries(),
            onUndoSteps: (_) {},
            onRedoSteps: (_) {},
          ),
          width: 500,
        ),
      );
      expect(
        find.bySemanticsLabel(RegExp('المرحلة ٠ من ١٨: جاهز')),
        findsWidgets,
      );
      final Offset start =
          tester.getCenter(
            find.byKey(const ValueKey<String>('undo-swipe-preview18-v65')),
          ) +
          const Offset(220, 0);
      final TestGesture gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(-80, 0)); // stage ٣
      await tester.pump();
      expect(find.text('٣/١٨ · أرشفة'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('المرحلة ٣ من ١٨: أرشفة')),
        findsWidgets,
      );
      await gesture.up();
      await tester.pump();
      handle.dispose();
    });

    testWidgets('below/at threshold cancels; capped by what exists', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview18V65(
            entries: const <SukoonUndoEntryV49>[
              SukoonUndoEntryV49(label: 'إنشاء ملف'),
              SukoonUndoEntryV49(label: 'نقل مجلد'),
            ],
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
          width: 500,
        ),
      );
      expect(find.text('٠/١٨ · جاهز'), findsOneWidget);
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview18-v65')),
      );
      TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-24, 0)); // at threshold: cancels
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(undoSteps, isEmpty);
      expect(find.text('٠/١٨ · جاهز'), findsOneWidget);

      gesture = await tester.startGesture(center + const Offset(220, 0));
      await gesture.moveBy(const Offset(-460, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوتين: نقل، إنشاء'), findsOneWidget);
      expect(find.text('٢/١٨ · إنشاء'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[2]);
    });

    testWidgets('redo is the reverse swipe, up to eighteen, counter named', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> redoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview18V65(
            entries: <SukoonUndoEntryV49>[
              for (final SukoonUndoEntryV49 e in entries())
                SukoonUndoEntryV49(label: e.label, undone: true),
            ],
            onUndoSteps: (_) {},
            onRedoSteps: redoSteps.add,
          ),
          width: 500,
        ),
      );
      expect(find.text('٠/١٨ · جاهز'), findsOneWidget);
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview18-v65')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(220, 0),
      );
      await gesture.moveBy(const Offset(80, 0)); // stage ٣ redo
      await tester.pump();
      expect(find.textContaining('الإعادة ٣ خطوات'), findsOneWidget);
      expect(find.text('٣/١٨ · أرشفة'), findsOneWidget);
      await gesture.moveBy(const Offset(360, 0)); // ٤٤٠ > ٤٠٨
      await tester.pump();
      expect(find.textContaining('الإعادة ١٨ خطوات'), findsOneWidget);
      expect(find.text('١٨/١٨ · فتح'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(redoSteps, <int>[18]);
      expect(find.text('٠/١٨ · جاهز'), findsOneWidget);
    });

    testWidgets('LTR mirrors; keyboard commits one step each way', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview18V65(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
          width: 500,
          rtl: false,
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview18-v65')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(100, 0),
      );
      await gesture.moveBy(const Offset(40, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
      expect(find.text('١/١٨ · حفظ'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[1]);

      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe-preview18-v65')),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(undoSteps, <int>[1, 1]);

      final List<int> rtlUndo = <int>[];
      final List<int> rtlRedo = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview18V65(
            entries: const <SukoonUndoEntryV49>[
              SukoonUndoEntryV49(label: 'إنشاء ملف', undone: true),
              SukoonUndoEntryV49(label: 'نقل مجلد'),
            ],
            onUndoSteps: rtlUndo.add,
            onRedoSteps: rtlRedo.add,
          ),
          width: 500,
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe-preview18-v65')),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(rtlUndo, <int>[1]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(rtlRedo, <int>[1]);
      // Buttons are ≥٤٨px and commit one step.
      expect(
        tester
            .getSize(
              find.byKey(const ValueKey<String>('undo-swipe18-undo-v65')),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe18-undo-v65')),
      );
      await tester.pump();
      expect(rtlUndo, <int>[1, 1]);
    });
  });

  group('SukoonControlAuditV65', () {
    test('version stamp and audit clears the ≤٥/٣٠ gate', () {
      expect(sukoonControlsV65Version, '65.0.0');
      expect(SukoonControlAuditV65.controlNames, hasLength(4));
      expect(SukoonControlAuditV65.check().passed, isTrue);
      expect(SukoonControlAuditV65.check().totalPoints, lessThanOrEqualTo(5));
      expect(
        SukoonControlAuditV65.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isTrue,
      );
      expect(
        SukoonControlAuditV65.passes(
          accentCount: 1,
          glow: true,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isFalse,
      );
    });
  });
}
