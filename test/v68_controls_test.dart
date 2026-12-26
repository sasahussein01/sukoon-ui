import 'dart:convert' show jsonDecode;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
// Public export on purpose: the sheets open through the fork's
// showModalBottomSheet, which needs the fork MaterialApp's
// localizations — exactly how the demo screens host these controls.
import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v68 controls gen 29 — pure nineteen-room
// transition (١٠+٩ rows, all / some / none, pending, done,
// midnight wrap), eighteen-file bundle (README + CHANGELOG
// + CONTRIBUTING + SECURITY + CODE_OF_CONDUCT + SUPPORT +
// GOVERNANCE + FUNDING.yml + CITATION.cff + AUTHORS.md +
// NOTICE.md + THIRD_PARTY.md + ROADMAP.md + ARCHITECTURE.md
// + MIGRATION.md commented templates + CSV + report +
// manifest, fingerprints cover MIGRATION.md, verify catches
// tamper/missing, no invented versions/dates), per (room,
// slot, weekday, season, weather, time bucket, presence,
// lighting, activity, mood, energy, focus, noise, humidity)
// learner + learned merge (≥٦٠٠‰ same fourteen-tuple
// decides, humidity isolation — saturated never inherits
// dry), nineteen-room island widget, bundle sheet, merge
// sheet, undo ١–٢١ compact stages with counter + mini dots,
// audit.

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

/// Nineteen rooms, all inside their ramps at ٧:٤٥ (minute ٤٦٥);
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
  SukoonRoomSceneV56(
    name: 'الجناح',
    fromScene: 'هدوء',
    toScene: 'حضور',
    fromTemp: 20,
    toTemp: 22,
    startMinute: 452,
    durationMinutes: 40,
  ),
  SukoonRoomSceneV56(
    name: 'الضيافة',
    fromScene: 'هدوء',
    toScene: 'استقبال',
    fromTemp: 20,
    toTemp: 22,
    startMinute: 452,
    durationMinutes: 40,
  ),
  SukoonRoomSceneV56(
    name: 'المجلس',
    fromScene: 'سكون',
    toScene: 'حضور',
    fromTemp: 20,
    toTemp: 22,
    startMinute: 446,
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
/// that fourteen-tuple,
/// nothing anywhere else.
SukoonMergeLearnerV68 _taughtLearner() {
  final SukoonMergeLearnerV68 learner = SukoonMergeLearnerV68();
  for (int i = 0; i < 3; i++) {
    learner.recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      weekday: DateTime.saturday,
      season: SukoonSeasonV68.summer,
      weather: SukoonWeatherV68.heat,
      timeBucket: SukoonTimeBucketV68.morning,
      presence: SukoonPresenceV68.guests,
      lighting: SukoonLightingV68.daylight,
      activity: SukoonActivityV68.cooking,
      mood: SukoonMoodV68.calm,
      energy: SukoonEnergyV68.steady,
      focus: SukoonFocusV68.deep,
      noise: SukoonNoiseV68.loud,
      humidity: SukoonHumidityV68.saturated,
      resolution: SukoonConflictResolutionV56.useSource,
    );
  }
  return learner;
}

SukoonExportBundleMigrationV68 _bundle() => sukoonCompareBundleMigrationV68(
  title: 'مقارنة الاستهلاك',
  periods: _periods(),
  rangeStart: 20,
  rangeEnd: 80,
  unit: 'واط',
);

void main() {
  group('sukoonNineteenRoomTransitionV68 pure', () {
    test('balanced row sizes: ١٩ is exactly ١٠+٩', () {
      expect(sukoonNineteenRoomRowSizesV68(19), <int>[10, 9]);
      expect(sukoonNineteenRoomRowSizesV68(18), <int>[9, 9]);
      expect(sukoonNineteenRoomRowSizesV68(17), <int>[9, 8]);
      expect(sukoonNineteenRoomRowSizesV68(16), <int>[8, 8]);
      expect(sukoonNineteenRoomRowSizesV68(15), <int>[8, 7]);
      expect(sukoonNineteenRoomRowSizesV68(14), <int>[7, 7]);
      expect(sukoonNineteenRoomRowSizesV68(13), <int>[7, 6]);
      expect(sukoonNineteenRoomRowSizesV68(12), <int>[6, 6]);
      expect(sukoonNineteenRoomRowSizesV68(11), <int>[6, 5]);
      expect(sukoonNineteenRoomRowSizesV68(10), <int>[10]);
      expect(sukoonNineteenRoomRowSizesV68(9), <int>[9]);
      expect(sukoonNineteenRoomRowSizesV68(8), <int>[8]);
      expect(sukoonNineteenRoomRowSizesV68(7), <int>[7]);
      expect(sukoonNineteenRoomRowSizesV68(6), <int>[6]);
      expect(sukoonNineteenRoomRowSizesV68(5), <int>[5]);
      expect(sukoonNineteenRoomRowSizesV68(3), <int>[3]);
      expect(sukoonNineteenRoomRowSizesV68(1), <int>[1]);
      expect(sukoonNineteenRoomRowSizesV68(0), isEmpty);
      expect(sukoonNineteenRoomRowSizesV68(20), <int>[10, 10]);
      expect(sukoonNineteenRoomRowSizesV68(21), <int>[7, 7, 7]);
      expect(sukoonNineteenRoomRowSizesV68(30), <int>[10, 10, 10]);
    });

    test('all nineteen transitioning together at ٧:٤٥, rows ١٠+٩', () {
      final SukoonNineteenRoomTransitionV68 r = sukoonNineteenRoomTransitionV68(
        rooms: _rooms(),
        nowMinute: 465,
      );
      expect(r.states, hasLength(19));
      expect(r.rowSizes, <int>[10, 9]);
      expect(r.rows, hasLength(2));
      expect(r.rows[0], hasLength(10));
      expect(r.rows[1], hasLength(9));
      expect(r.rows[0].first.room.name, 'المعيشة');
      expect(r.rows[0].last.room.name, 'الحديقة');
      expect(r.rows[1].first.room.name, 'المكتبة');
      expect(r.rows[1].last.room.name, 'المجلس');
      expect(r.transitioningCount, 19);
      expect(r.allTogether, isTrue);
      expect(r.anyTransitioning, isTrue);
      expect(r.summary, 'الغرف التسع عشرة تنتقل الآن معًا');
      expect(r.summaryAr, r.summary);
      expect(
        sukoonNineteenRoomSummaryV68(rooms: _rooms(), nowMinute: 465),
        'الغرف التسع عشرة تنتقل الآن معًا',
      );
      // المعيشة: ٤٥/٦٠ through ٢٠→٢٤ = ٢٣٫٠°.
      expect(r.states[0].progress, closeTo(0.75, 1e-9));
      expect(r.states[0].currentTemp, closeTo(23, 1e-9));
      expect(r.states[0].line, 'المعيشة: صباح ← عمل · ٢٣٫٠°');
      expect(r.averageProgress, greaterThan(0));
      expect(r.finishingSoonest, isNotNull);
    });

    test('some transitioning names them; pending and done honest', () {
      final SukoonNineteenRoomTransitionV68 early =
          sukoonNineteenRoomTransitionV68(rooms: _rooms(), nowMinute: 300);
      expect(early.transitioningCount, 0);
      expect(early.allTogether, isFalse);
      expect(early.summary, contains('لا انتقال الآن'));
      expect(early.summary, contains('المطبخ'));

      final SukoonNineteenRoomTransitionV68 late =
          sukoonNineteenRoomTransitionV68(rooms: _rooms(), nowMinute: 900);
      expect(late.transitioningCount, 0);
      expect(late.summary, 'اكتمل انتقال كل الغرف');
      expect(late.averageProgress, 1);

      final SukoonNineteenRoomTransitionV68 some =
          sukoonNineteenRoomTransitionV68(rooms: _rooms(), nowMinute: 445);
      expect(some.anyTransitioning, isTrue);
      expect(some.allTogether, isFalse);
      expect(some.summary, contains('تنتقل'));
      expect(some.summary, contains('من ١٩ غرف الآن'));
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
      final SukoonNineteenRoomTransitionV68 r = sukoonNineteenRoomTransitionV68(
        rooms: night,
        nowMinute: 15,
      );
      expect(r.states[0].inTransition, isTrue);
      expect(r.states[0].progress, closeTo(0.75, 1e-9));
      expect(r.states[1].isPending, isTrue);
      final SukoonNineteenRoomTransitionV68 after =
          sukoonNineteenRoomTransitionV68(rooms: night, nowMinute: 90);
      expect(after.states[1].isDone, isTrue);
      expect(after.states[1].inTransition, isFalse);

      final SukoonNineteenRoomTransitionV68 empty =
          sukoonNineteenRoomTransitionV68(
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

  group('SukoonNineteenRoomLiveIslandV68 widget', () {
    testWidgets(
      'nineteen cells balanced ١٠+٩, ٨٢px tall; tap names room in full',
      (WidgetTester tester) async {
        _big(tester);
        final List<int> taps = <int>[];
        await tester.pumpWidget(
          _app(
            SukoonNineteenRoomLiveIslandV68(
              rooms: _rooms(),
              nowMinute: 465,
              onRoomTap: taps.add,
            ),
            width: 390,
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.text('الغرف التسع عشرة تنتقل الآن معًا'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('nineteen-room-cells-row-v68-0')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('nineteen-room-cells-row-v68-1')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('nineteen-room-cells-row-v68-2')),
          findsNothing,
        );
        for (int i = 0; i < 19; i++) {
          final Finder cell = find.byKey(
            ValueKey<String>('nineteen-room-cell-v68-$i'),
          );
          expect(cell, findsOneWidget);
          final Size size = tester.getSize(cell);
          expect(
            size.height,
            greaterThanOrEqualTo(48),
            reason: 'cell $i height',
          );
          expect(
            size.width,
            greaterThanOrEqualTo(35),
            reason: 'cell $i width (ten across at ٣٩٠px, honest exception)',
          );
          expect(
            find.byKey(ValueKey<String>('nineteen-room-progress-v68-$i')),
            findsOneWidget,
          );
        }
        // Balanced ١٠+٩: cells ٠–٩ share a top, cells ١٠–١٨ below them.
        double topOf(int i) => tester
            .getTopLeft(
              find.byKey(ValueKey<String>('nineteen-room-cell-v68-$i')),
            )
            .dy;
        double widthOf(int i) => tester
            .getSize(find.byKey(ValueKey<String>('nineteen-room-cell-v68-$i')))
            .width;
        expect(topOf(1), topOf(0));
        expect(topOf(9), topOf(0));
        expect(topOf(10), greaterThan(topOf(0)));
        expect(topOf(15), topOf(10));
        expect(topOf(16), topOf(10));
        expect(topOf(17), topOf(10));
        expect(topOf(18), topOf(10));
        expect(widthOf(9), closeTo(widthOf(0), 0.5));
        expect(widthOf(15), closeTo(widthOf(10), 0.5));
        expect(widthOf(16), closeTo(widthOf(10), 0.5));
        expect(widthOf(17), closeTo(widthOf(10), 0.5));
        expect(widthOf(18), closeTo(widthOf(10), 0.5));
        // Name + temp + percent on the cell; abbreviated long name.
        expect(find.text('٢٣٫٠°'), findsOneWidget);
        expect(find.text('٧٥٪'), findsOneWidget);
        expect(find.text('ضيو…'), findsOneWidget);
        expect(find.textContaining('المحددة: المعيشة'), findsOneWidget);
        final Size island = tester.getSize(
          find.byKey(const ValueKey<String>('nineteen-room-island-v68')),
        );
        // Ten cells grow the island to the full width at this size.
        expect(island.width, closeTo(390, 0.5));
        expect(island.width, lessThanOrEqualTo(390));

        await tester.tap(
          find.byKey(const ValueKey<String>('nineteen-room-cell-v68-5')),
        );
        await tester.pump();
        expect(taps, <int>[5]);
        expect(
          find.textContaining('المحددة: غرفة الضيوف الكبيرة'),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('nineteen-room-cell-v68-7')),
        );
        await tester.pump();
        expect(taps, <int>[5, 7]);
        expect(find.textContaining('المحددة: الشرفة'), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey<String>('nineteen-room-cell-v68-9')),
        );
        await tester.pump();
        expect(taps, <int>[5, 7, 9]);
        expect(find.textContaining('المحددة: الحديقة'), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey<String>('nineteen-room-cell-v68-10')),
        );
        await tester.pump();
        expect(taps, <int>[5, 7, 9, 10]);
        expect(find.textContaining('المحددة: المكتبة'), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey<String>('nineteen-room-cell-v68-11')),
        );
        await tester.pump();
        expect(taps, <int>[5, 7, 9, 10, 11]);
        expect(find.textContaining('المحددة: الدراسة'), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey<String>('nineteen-room-cell-v68-12')),
        );
        await tester.pump();
        expect(taps, <int>[5, 7, 9, 10, 11, 12]);
        expect(find.textContaining('المحددة: الملابس'), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey<String>('nineteen-room-cell-v68-13')),
        );
        await tester.pump();
        expect(taps, <int>[5, 7, 9, 10, 11, 12, 13]);
        expect(find.textContaining('المحددة: الرياضة'), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey<String>('nineteen-room-cell-v68-14')),
        );
        await tester.pump();
        expect(taps, <int>[5, 7, 9, 10, 11, 12, 13, 14]);
        expect(find.textContaining('المحددة: الموسيقى'), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey<String>('nineteen-room-cell-v68-18')),
        );
        await tester.pump();
        expect(taps, <int>[5, 7, 9, 10, 11, 12, 13, 14, 18]);
        expect(find.textContaining('المحددة: المجلس'), findsOneWidget);
        // Keyboard: Enter re-activates the focused cell.
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(taps, <int>[5, 7, 9, 10, 11, 12, 13, 14, 18, 18]);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('dark + pending rooms render without overflow at ٣٩٠', (
      WidgetTester tester,
    ) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonNineteenRoomLiveIslandV68(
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
        find.byKey(const ValueKey<String>('nineteen-room-island-v68')),
      );
      expect(island.width, lessThanOrEqualTo(390));
    });
  });

  group('sukoonCompareBundleMigrationV68 pure', () {
    test('eighteen files in order, MIGRATION included, all agreeing', () {
      final SukoonExportBundleMigrationV68 bundle = _bundle();
      expect(bundle.files, hasLength(18));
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
        'ROADMAP.md',
        'ARCHITECTURE.md',
        'MIGRATION.md',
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
      expect(bundle.roadmap.name, 'ROADMAP.md');
      expect(bundle.architecture.name, 'ARCHITECTURE.md');
      expect(bundle.architecture.mime, 'text/markdown');
      expect(bundle.migration.name, 'MIGRATION.md');
      expect(bundle.migration.mime, 'text/markdown');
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
      expect(bundle.changelog.content, contains('٦٨٫٠٫٠'));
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
      expect(bundle.readme.content, contains('ROADMAP.md'));
      expect(bundle.readme.content, contains('ARCHITECTURE.md'));
      expect(bundle.readme.content, contains('MIGRATION.md'));
      expect(bundle.governance.content, contains('# الحوكمة'));
      expect(bundle.governance.content, contains('وسم سلامة'));
      expect(bundle.governance.content, contains('ليست توقيعًا رقميًا'));

      final Map<String, Object?> manifest = bundle.manifestMap;
      expect(manifest['schema'], 'sukoon.compare-bundle/68');
      expect(manifest['security'], 'SECURITY.md');
      expect(manifest['codeOfConduct'], 'CODE_OF_CONDUCT.md');
      expect(manifest['support'], 'SUPPORT.md');
      expect(manifest['governance'], 'GOVERNANCE.md');
      expect(manifest['funding'], 'FUNDING.yml');
      expect(manifest['citation'], 'CITATION.cff');
      expect(manifest['authors'], 'AUTHORS.md');
      expect(manifest['notice'], 'NOTICE.md');
      expect(manifest['thirdParty'], 'THIRD_PARTY.md');
      expect(manifest['roadmap'], 'ROADMAP.md');
      expect(manifest['architecture'], 'ARCHITECTURE.md');
      expect(manifest['migration'], 'MIGRATION.md');
      expect(manifest['checksumAlgorithm'], 'fnv1a-32');
      expect(manifest['shareBasisPointsTotal'], 10000);
      expect(manifest['totalInRange'], 6);
      final List<Object?> files = manifest['files']! as List<Object?>;
      expect(files, hasLength(18));
      // Fingerprints cover NOTICE.md with matching bytes/checksum.
      final Map<dynamic, dynamic> noticeEntry = files
          .whereType<Map<dynamic, dynamic>>()
          .firstWhere((Map<dynamic, dynamic> e) => e['name'] == 'NOTICE.md');
      expect(
        noticeEntry['checksum'],
        sukoonBundleChecksumV68(bundle.notice.content),
      );
      expect(noticeEntry['bytes'], sukoonBundleBytesV68(bundle.notice.content));
      final Map<dynamic, dynamic> migrationEntry = files
          .whereType<Map<dynamic, dynamic>>()
          .firstWhere((Map<dynamic, dynamic> e) => e['name'] == 'MIGRATION.md');
      expect(
        migrationEntry['checksum'],
        sukoonBundleChecksumV68(bundle.migration.content),
      );
      expect(
        migrationEntry['bytes'],
        sukoonBundleBytesV68(bundle.migration.content),
      );
      expect(sukoonVerifyBundleManifestV68(bundle), isEmpty);
      // Manifest is valid JSON on its own.
      expect(jsonDecode(bundle.manifestJson), isA<Map<dynamic, dynamic>>());
    });

    test('SECURITY.md: integrity-not-signature + reporting, Arabic', () {
      final SukoonExportBundleMigrationV68 bundle =
          sukoonCompareBundleMigrationV68(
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
      expect(sukoonVerifyBundleManifestV68(bundle), isEmpty);

      // Without a contact, reporting goes through the host channel.
      expect(_bundle().security.content, contains('قناة الدعم'));
    });

    test('SUPPORT.md: help + issue reporting + integrity note, Arabic', () {
      final SukoonExportBundleMigrationV68 bundle =
          sukoonCompareBundleMigrationV68(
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
      expect(sukoonVerifyBundleManifestV68(bundle), isEmpty);
      // Without a contact, help goes through the host channel.
      expect(_bundle().support.content, contains('قناة دعم التطبيق'));
      expect(_bundle().support.content, contains('SUPPORT.md'));
    });

    test('GOVERNANCE.md: decision rights + integrity note, Arabic', () {
      final SukoonExportBundleMigrationV68 bundle =
          sukoonCompareBundleMigrationV68(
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
      expect(sukoonVerifyBundleManifestV68(bundle), isEmpty);
      // Without a contact, decisions go through the host channel.
      expect(_bundle().governance.content, contains('قناة التطبيق المضيف'));
      expect(_bundle().governance.content, contains('GOVERNANCE.md'));
    });

    test('FUNDING.yml: commented template, no invented accounts', () {
      final SukoonExportBundleMigrationV68 bundle =
          sukoonCompareBundleMigrationV68(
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
      expect(sukoonVerifyBundleManifestV68(bundle), isEmpty);
      expect(_bundle().funding.content, contains('Sponsor'));
    });

    test('CITATION.cff: commented template, no invented authors/DOI', () {
      final SukoonExportBundleMigrationV68 bundle =
          sukoonCompareBundleMigrationV68(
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
      expect(sukoonVerifyBundleManifestV68(bundle), isEmpty);
    });

    test('AUTHORS.md: Arabic template, commented placeholders only', () {
      final SukoonExportBundleMigrationV68 bundle =
          sukoonCompareBundleMigrationV68(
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
      expect(sukoonVerifyBundleManifestV68(bundle), isEmpty);
    });

    test('NOTICE.md: Arabic attribution/third-party template, no invented names/licenses', () {
      final SukoonExportBundleMigrationV68 bundle =
          sukoonCompareBundleMigrationV68(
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
      expect(sukoonVerifyBundleManifestV68(bundle), isEmpty);
    });

    test('THIRD_PARTY.md: Arabic components template, no invented components/licenses', () {
      final SukoonExportBundleMigrationV68 bundle =
          sukoonCompareBundleMigrationV68(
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
      expect(sukoonVerifyBundleManifestV68(bundle), isEmpty);
    });

    test('ROADMAP.md: Arabic roadmap template, no invented dates/promises', () {
      final SukoonExportBundleMigrationV68 bundle =
          sukoonCompareBundleMigrationV68(
            title: 'مقارنة الاستهلاك',
            periods: _periods(),
            rangeStart: 20,
            rangeEnd: 80,
            unit: 'واط',
            roadmapEntries: const <String>['بند خارطة إضافي من المضيف'],
          );
      final String roadmap = bundle.roadmap.content;
      expect(bundle.roadmap.name, 'ROADMAP.md');
      expect(roadmap, contains('# خارطة الطريق'));
      expect(roadmap, contains('قالب فقط'));
      expect(roadmap, contains('لا يخترع تواريخ ولا مراحل ولا وعودًا'));
      expect(roadmap, contains('## مخطط'));
      expect(roadmap, contains('## جارٍ الآن'));
      expect(roadmap, contains('## اكتمل'));
      expect(roadmap, contains('ضع-بندًا-مخططًا-حقيقيًا-هنا'));
      expect(roadmap, contains('اتجاه لا عقد'));
      expect(roadmap, contains('وسم سلامة'));
      expect(roadmap, contains('<!-- بند خارطة إضافي من المضيف -->'));
      for (final String line in roadmap.split('\n')) {
        if (line.contains('ضع-')) {
          expect(line.trim().startsWith('<!--'), isTrue, reason: line);
          expect(line.trim().endsWith('-->'), isTrue, reason: line);
        }
      }
      expect(bundle.filenames[12], 'ROADMAP.md');
      expect(sukoonVerifyBundleManifestV68(bundle), isEmpty);
    });

    test('ARCHITECTURE.md: Arabic architecture template, no invented '
        'components/layers/decisions', () {
      final SukoonExportBundleMigrationV68 bundle =
          sukoonCompareBundleMigrationV68(
            title: 'مقارنة الاستهلاك',
            periods: _periods(),
            rangeStart: 20,
            rangeEnd: 80,
            unit: 'واط',
            architectureEntries: const <String>['بند معمارية إضافي من المضيف'],
          );
      final String architecture = bundle.architecture.content;
      expect(bundle.architecture.name, 'ARCHITECTURE.md');
      expect(architecture, contains('# معمارية العمل'));
      expect(architecture, contains('قالب فقط'));
      expect(architecture, contains('لا يخترع مكونات ولا طبقات ولا قرارات'));
      expect(architecture, contains('## المكونات'));
      expect(architecture, contains('## الطبقات'));
      expect(architecture, contains('## قرارات التصميم'));
      expect(architecture, contains('ضع-اسم-المكوّن-الحقيقي-هنا'));
      expect(architecture, contains('ضع-اسم-الطبقة-الحقيقية-هنا'));
      expect(architecture, contains('ضع-قرار-التصميم-الحقيقي-هنا'));
      expect(architecture, contains('وسم سلامة'));
      expect(architecture, contains('ليست توقيعًا رقميًا'));
      expect(architecture, contains('<!-- بند معمارية إضافي من المضيف -->'));
      // Every placeholder line is commented out: nothing invented
      // is presented as real architecture.
      for (final String line in architecture.split('\n')) {
        if (line.contains('ضع-')) {
          expect(line.trim().startsWith('<!--'), isTrue, reason: line);
          expect(line.trim().endsWith('-->'), isTrue, reason: line);
        }
      }
      expect(bundle.filenames[13], 'ARCHITECTURE.md');
      expect(bundle.manifestMap['architecture'], 'ARCHITECTURE.md');
      expect(sukoonVerifyBundleManifestV68(bundle), isEmpty);
      // Fingerprint covers ARCHITECTURE.md: tamper + missing caught.
      SukoonExportBundleMigrationV68 rebuild(List<SukoonBundleFileV56> files) =>
          SukoonExportBundleMigrationV68(
            files: files,
            manifestJson: bundle.manifestJson,
          );
      expect(
        sukoonVerifyBundleManifestV68(
          rebuild(<SukoonBundleFileV56>[
            for (final SukoonBundleFileV56 f in bundle.files)
              f.name == 'ARCHITECTURE.md'
                  ? f.copyWith(content: '${f.content}عبث')
                  : f,
          ]),
        ),
        contains('بصمة مختلفة: ARCHITECTURE.md'),
      );
      expect(
        sukoonVerifyBundleManifestV68(
          rebuild(<SukoonBundleFileV56>[
            for (final SukoonBundleFileV56 f in bundle.files)
              if (f.name != 'ARCHITECTURE.md') f,
          ]),
        ),
        contains('ملف مفقود: ARCHITECTURE.md'),
      );
    });

    test('MIGRATION.md: Arabic migration template, no invented '
        'versions/dates', () {
      final SukoonExportBundleMigrationV68 bundle =
          sukoonCompareBundleMigrationV68(
            title: 'مقارنة الاستهلاك',
            periods: _periods(),
            rangeStart: 20,
            rangeEnd: 80,
            unit: 'واط',
            migrationEntries: const <String>['بند ترحيل إضافي من المضيف'],
          );
      final String migration = bundle.migration.content;
      expect(bundle.migration.name, 'MIGRATION.md');
      expect(migration, contains('الترحيل'));
      expect(migration, contains('قالب فقط'));
      expect(migration, contains('لا يخترع إصدارات ولا تواريخ'));
      expect(migration, contains('وسم سلامة'));
      expect(migration, contains('ليست توقيعًا رقميًا'));
      expect(migration, contains('<!-- بند ترحيل إضافي من المضيف -->'));
      // No invented version (x.y.z) or date (yyyy-mm-dd) anywhere.
      expect(RegExp(r'\d+\.\d+\.\d+').hasMatch(migration), isFalse);
      expect(RegExp(r'\d{4}-\d{2}-\d{2}').hasMatch(migration), isFalse);
      // Every placeholder line is commented out: nothing invented
      // is presented as a real migration step.
      for (final String line in migration.split('\n')) {
        if (line.contains('ضع-')) {
          expect(line.trim().startsWith('<!--'), isTrue, reason: line);
          expect(line.trim().endsWith('-->'), isTrue, reason: line);
        }
      }
      expect(bundle.filenames[14], 'MIGRATION.md');
      expect(bundle.manifestMap['migration'], 'MIGRATION.md');
      expect(sukoonVerifyBundleManifestV68(bundle), isEmpty);
      // Fingerprint covers MIGRATION.md: tamper + missing caught.
      SukoonExportBundleMigrationV68 rebuild(List<SukoonBundleFileV56> files) =>
          SukoonExportBundleMigrationV68(
            files: files,
            manifestJson: bundle.manifestJson,
          );
      expect(
        sukoonVerifyBundleManifestV68(
          rebuild(<SukoonBundleFileV56>[
            for (final SukoonBundleFileV56 f in bundle.files)
              f.name == 'MIGRATION.md'
                  ? f.copyWith(content: '${f.content}عبث')
                  : f,
          ]),
        ),
        contains('بصمة مختلفة: MIGRATION.md'),
      );
      expect(
        sukoonVerifyBundleManifestV68(
          rebuild(<SukoonBundleFileV56>[
            for (final SukoonBundleFileV56 f in bundle.files)
              if (f.name != 'MIGRATION.md') f,
          ]),
        ),
        contains('ملف مفقود: MIGRATION.md'),
      );
    });

    test('verify catches tampered/missing MIGRATION and every doc', () {
      final SukoonExportBundleMigrationV68 bundle = _bundle();
      SukoonExportBundleMigrationV68 rebuild(
        List<SukoonBundleFileV56> files, [
        String? manifestJson,
      ]) => SukoonExportBundleMigrationV68(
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
        'ROADMAP.md',
        'ARCHITECTURE.md',
        'MIGRATION.md',
        'data.csv',
        'report.md',
      ]) {
        final List<SukoonBundleFileV56> tampered = <SukoonBundleFileV56>[
          for (final SukoonBundleFileV56 f in bundle.files)
            f.name == doc ? f.copyWith(content: '${f.content}عبث') : f,
        ];
        expect(
          sukoonVerifyBundleManifestV68(rebuild(tampered)),
          contains('بصمة مختلفة: $doc'),
          reason: 'tampered $doc',
        );
        final List<SukoonBundleFileV56> missing = <SukoonBundleFileV56>[
          for (final SukoonBundleFileV56 f in bundle.files)
            if (f.name != doc) f,
        ];
        expect(
          sukoonVerifyBundleManifestV68(rebuild(missing)),
          contains('ملف مفقود: $doc'),
          reason: 'missing $doc',
        );
      }
      // Missing manifest file itself is reported too.
      expect(
        sukoonVerifyBundleManifestV68(
          rebuild(<SukoonBundleFileV56>[
            for (final SukoonBundleFileV56 f in bundle.files)
              if (f.name != 'manifest.json') f,
          ]),
        ),
        contains('ملف مفقود: manifest.json'),
      );
      // Unreadable manifest never throws.
      expect(
        sukoonVerifyBundleManifestV68(rebuild(bundle.files, 'ليس JSON')),
        <String>['البيان غير قابل للقراءة'],
      );
    });

    test('deterministic; zero range gives zero shares; throws', () {
      expect(_bundle(), _bundle());
      expect(_bundle().manifestJson, _bundle().manifestJson);
      expect(_bundle().security.content, _bundle().security.content);

      final SukoonExportBundleMigrationV68 empty =
          sukoonCompareBundleMigrationV68(
            title: 'فارغة',
            periods: _periods(),
            rangeStart: 200,
            rangeEnd: 300,
            unit: 'واط',
          );
      expect(empty.manifestMap['shareBasisPointsTotal'], 0);
      expect(sukoonVerifyBundleManifestV68(empty), isEmpty);

      expect(
        () => sukoonCompareBundleMigrationV68(
          title: '  ',
          periods: _periods(),
          rangeStart: 0,
          rangeEnd: 1,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        () => sukoonCompareBundleMigrationV68(
          title: 'مقارنة',
          periods: _periods(),
          rangeStart: 10,
          rangeEnd: 1,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        SukoonRangeCompareBundleMigrationV68.sharesBasisPoints(<int>[1, 1, 1]),
        <int>[3334, 3333, 3333],
      );
    });
  });

  group('SukoonRangeCompareBundleMigrationV68 widget', () {
    testWidgets('sheet previews MIGRATION + verify, exports eighteen files', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<SukoonExportBundleMigrationV68> exported =
          <SukoonExportBundleMigrationV68>[];
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleMigrationV68(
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
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v68')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v68')),
        findsOneWidget,
      );
      expect(find.textContaining('sukoon.compare-bundle/68'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('range-sheet-readme-v68')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-security-v68')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-support-v68')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-governance-v68')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-funding-v68')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-citation-v68')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-authors-v68')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-notice-v68')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-third-party-v68')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-roadmap-v68')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-architecture-v68')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-migration-v68')),
        findsOneWidget,
      );
      expect(find.textContaining('SECURITY.md'), findsWidgets);
      expect(find.textContaining('ليست توقيعًا رقميًا'), findsWidgets);
      expect(
        find.byKey(const ValueKey<String>('range-sheet-verify-v68')),
        findsOneWidget,
      );
      expect(find.textContaining('التحقق من البيان: سليم'), findsOneWidget);
      expect(
        find.textContaining(
          'README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md + '
          'CODE_OF_CONDUCT.md + SUPPORT.md + GOVERNANCE.md + '
          'FUNDING.yml + CITATION.cff + AUTHORS.md + NOTICE.md + THIRD_PARTY.md + ROADMAP.md + ARCHITECTURE.md + MIGRATION.md + data.csv + '
          'report.md + '
          'manifest.json',
        ),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v68')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-export-v68')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-export-v68')),
      );
      await tester.pump();
      expect(exported, hasLength(1));
      expect(exported.single.files, hasLength(18));
      expect(exported.single.filenames[3], 'SECURITY.md');
      expect(exported.single.filenames[4], 'CODE_OF_CONDUCT.md');
      expect(exported.single.filenames[5], 'SUPPORT.md');
      expect(exported.single.filenames[6], 'GOVERNANCE.md');
      expect(exported.single.filenames[7], 'FUNDING.yml');
      expect(exported.single.filenames[8], 'CITATION.cff');
      expect(exported.single.filenames[9], 'AUTHORS.md');
      expect(exported.single.filenames[10], 'NOTICE.md');
      expect(exported.single.filenames[11], 'THIRD_PARTY.md');
      expect(exported.single.filenames[12], 'ROADMAP.md');
      expect(exported.single.filenames[13], 'ARCHITECTURE.md');
      expect(exported.single.filenames[14], 'MIGRATION.md');
      expect(exported.single.filenames[15], 'data.csv');
      expect(exported.single.filenames[16], 'report.md');
      expect(exported.single.filenames[17], 'manifest.json');
      expect(exported.single.filenames, hasLength(18));
      expect(sukoonVerifyBundleManifestV68(exported.single), isEmpty);

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v68')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v68')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v68')),
        findsNothing,
      );
      expect(find.text('٢١ – ٨٠ واط'), findsOneWidget);
      expect(
        find.byKey(
          const ValueKey<String>('range-compare-bundle-filenames-v68'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('cancel discards the draft range', (WidgetTester tester) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleMigrationV68(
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
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v68')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v68')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v68')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v68')),
      );
      await tester.pumpAndSettle();
      expect(find.text('٢٠ – ٨٠ واط'), findsOneWidget);
    });
  });

  group('SukoonMergeLearnerV68 pure', () {
    test('weekday names and wrapping', () {
      expect(sukoonWeekdayNameArV68(DateTime.monday), 'الاثنين');
      expect(sukoonWeekdayNameArV68(DateTime.saturday), 'السبت');
      expect(sukoonWeekdayNameArV68(DateTime.sunday), 'الأحد');
      expect(sukoonNormalizeWeekdayV68(8), 1);
      expect(sukoonNormalizeWeekdayV68(0), 7);
      expect(sukoonWeekdayNamesArV68, hasLength(7));
    });

    test('separate confidence/history per (room, slot, day, season, weather, time, presence, lighting)', () {
      final SukoonMergeLearnerV68 learner = _taughtLearner();
      // The taught fourteen-tuple: النوم + صباحًا ٧:٠٠ + السبت + صيف + حر + صباح + ضيوف.
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        3,
      );
      expect(
        learner
            .useSourceCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        3,
      );
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        1000,
      );
      expect(
        learner
            .preferredResolutionForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        SukoonConflictResolutionV56.useSource,
      );
      // Isolation: other day, other slot, other room — all empty.
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              7,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        0,
        reason: 'Sunday never inherits Saturday',
      );
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              5,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        0,
      );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'مساءً',
              1170,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        0,
        reason: 'another slot same day',
      );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              480,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        0,
        reason: 'same label, another minute',
      );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'المعيشة',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        0,
        reason: 'another room',
      );
      expect(
        learner
            .preferredResolutionForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              7,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        isNull,
      );
      // Season isolation: winter never inherits summer.
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.winter,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        0,
        reason: 'another season same room+slot+day',
      );
      expect(sukoonSeasonForMonthV68(1), SukoonSeasonV68.winter);
      expect(sukoonSeasonForMonthV68(7), SukoonSeasonV68.summer);
      expect(sukoonSeasonNameArV68(SukoonSeasonV68.autumn), 'الخريف');
      expect(sukoonWeatherNameArV68(SukoonWeatherV68.clear), 'صافٍ');
      expect(sukoonWeatherNameArV68(SukoonWeatherV68.cloudy), 'غائم');
      expect(sukoonWeatherNameArV68(SukoonWeatherV68.rain), 'ممطر');
      expect(sukoonWeatherNameArV68(SukoonWeatherV68.heat), 'حار');
      expect(sukoonWeatherNameArV68(SukoonWeatherV68.cold), 'بارد');
      // Weather isolation: rain never inherits heat, same fourteen-tuple
      // otherwise (room + slot + day + season identical).
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.rain,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        0,
        reason: 'another weather same room+slot+day+season',
      );
      expect(
        learner
            .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.rain,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        isEmpty,
      );
      expect(
        learner
            .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.rain,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        contains('بطقس ممطر'),
      );
      // Time-bucket isolation: the same fourteen-tuple decided in the
      // evening bucket never inherits the morning bucket.
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.evening,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        0,
        reason: 'another time bucket same room+slot+day+season+weather',
      );
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.night,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        0,
      );
      expect(
        learner
            .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.evening,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        isEmpty,
      );
      expect(
        learner
            .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.evening,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        contains('المساء'),
      );
      expect(sukoonTimeBucketNameArV68(SukoonTimeBucketV68.dawn), 'الفجر');
      expect(sukoonTimeBucketNameArV68(SukoonTimeBucketV68.morning), 'الصباح');
      expect(sukoonTimeBucketNameArV68(SukoonTimeBucketV68.noon), 'الظهيرة');
      expect(sukoonTimeBucketNameArV68(SukoonTimeBucketV68.afternoon), 'العصر');
      expect(sukoonTimeBucketNameArV68(SukoonTimeBucketV68.evening), 'المساء');
      expect(sukoonTimeBucketNameArV68(SukoonTimeBucketV68.night), 'الليل');
      expect(sukoonTimeBucketForMinuteV68(420), SukoonTimeBucketV68.morning);
      expect(sukoonTimeBucketForMinuteV68(1140), SukoonTimeBucketV68.evening);
      expect(sukoonTimeBucketForMinuteV68(1380), SukoonTimeBucketV68.night);
      expect(
        learner
            .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        hasLength(3),
      );
      expect(
        learner
            .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              7,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        isEmpty,
      );
      expect(
        learner
            .historyForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        hasLength(3),
      );
      expect(
        learner
            .historyForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              7,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        isEmpty,
      );
      expect(learner.learnedRooms, <String>['النوم']);
      expect(learner.learnedWeekdaysForRoom('النوم'), <int>[6]);
      expect(
        learner
            .learnedSlotsForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        <String>['صباحًا@420'],
      );
      expect(
        learner
            .learnedSlotsForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              7,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        isEmpty,
      );
      expect(learner.totalChoices, 3);
      expect(learner.history.first.weekdayName, 'السبت');
      expect(learner.history.first.line, contains('يوم السبت'));
      expect(learner.history.first.line, contains('الصيف'));
      expect(learner.history.first.line, contains('طقس حار'));
      expect(learner.history.first.weather, SukoonWeatherV68.heat);
      expect(learner.history.first.weatherName, 'حار');
      expect(learner.history.first.timeBucket, SukoonTimeBucketV68.morning);
      expect(learner.history.first.timeBucketName, 'الصباح');
      expect(learner.history.first.line, contains('الصباح'));
      expect(learner.history.first.presence, SukoonPresenceV68.guests);
      expect(learner.history.first.presenceName, 'يوجد ضيوف');
      expect(learner.history.first.lighting, SukoonLightingV68.daylight);
      expect(learner.history.first.lightingName, 'ضوء النهار');
      expect(learner.history.first.activity, SukoonActivityV68.cooking);
      expect(learner.history.first.activityName, 'طبخ');
      expect(learner.history.first.mood, SukoonMoodV68.calm);
      expect(learner.history.first.moodName, 'هادئ');
      expect(learner.history.first.line, contains('إضاءة ضوء النهار'));
      expect(learner.history.first.line, contains('يوجد ضيوف'));
      expect(sukoonPresenceNameArV68(SukoonPresenceV68.home), 'في المنزل');
      expect(sukoonPresenceNameArV68(SukoonPresenceV68.away), 'خارج المنزل');
      expect(sukoonPresenceNameArV68(SukoonPresenceV68.guests), 'يوجد ضيوف');
      expect(sukoonPresenceNameArV68(SukoonPresenceV68.sleeping), 'نوم');
      expect(sukoonPresenceNamesArV68, hasLength(4));
      // Presence isolation: home / away / sleeping never inherit guests.
      for (final SukoonPresenceV68 other in <SukoonPresenceV68>[
        SukoonPresenceV68.home,
        SukoonPresenceV68.away,
        SukoonPresenceV68.sleeping,
      ]) {
        expect(
          learner
              .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV68.summer,
                SukoonWeatherV68.heat,
                SukoonTimeBucketV68.morning,
                other,
                SukoonLightingV68.daylight,
                SukoonActivityV68.cooking,
                SukoonMoodV68.calm,
                SukoonEnergyV68.steady,
                SukoonFocusV68.deep,
                SukoonNoiseV68.loud,
                SukoonHumidityV68.saturated,
              ),
          0,
          reason: '$other never inherits guests',
        );
        expect(
          learner
              .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV68.summer,
                SukoonWeatherV68.heat,
                SukoonTimeBucketV68.morning,
                other,
                SukoonLightingV68.daylight,
                SukoonActivityV68.cooking,
                SukoonMoodV68.calm,
                SukoonEnergyV68.steady,
                SukoonFocusV68.deep,
                SukoonNoiseV68.loud,
                SukoonHumidityV68.saturated,
              ),
          0,
        );
        expect(
          learner
              .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV68.summer,
                SukoonWeatherV68.heat,
                SukoonTimeBucketV68.morning,
                other,
                SukoonLightingV68.daylight,
                SukoonActivityV68.cooking,
                SukoonMoodV68.calm,
                SukoonEnergyV68.steady,
                SukoonFocusV68.deep,
                SukoonNoiseV68.loud,
                SukoonHumidityV68.saturated,
              ),
          isEmpty,
        );
      }
      expect(
        learner.learnedPresencesForRoomDaySeasonWeatherTime(
          'النوم',
          6,
          SukoonSeasonV68.summer,
          SukoonWeatherV68.heat,
          SukoonTimeBucketV68.morning,
        ),
        <SukoonPresenceV68>[SukoonPresenceV68.guests],
      );
      expect(
        learner
            .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.home,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        contains('في المنزل'),
      );

      final String explanation = learner
          .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
            'النوم',
            'صباحًا',
            420,
            6,
            SukoonSeasonV68.summer,
            SukoonWeatherV68.heat,
            SukoonTimeBucketV68.morning,
            SukoonPresenceV68.guests,
            SukoonLightingV68.daylight,
            SukoonActivityV68.cooking,
            SukoonMoodV68.calm,
            SukoonEnergyV68.steady,
            SukoonFocusV68.deep,
            SukoonNoiseV68.loud,
            SukoonHumidityV68.saturated,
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
            .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              7,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        contains('لم يتعلّم'),
      );
      expect(
        learner
            .explanationArForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              7,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        contains('يوم الأحد'),
      );
    });

    test('lighting names; dim/warm/dark/bright never inherit daylight', () {
      expect(sukoonLightingNameArV68(SukoonLightingV68.daylight), 'ضوء النهار');
      expect(sukoonLightingNameArV68(SukoonLightingV68.warm), 'إضاءة دافئة');
      expect(sukoonLightingNameArV68(SukoonLightingV68.dim), 'إضاءة خافتة');
      expect(sukoonLightingNameArV68(SukoonLightingV68.dark), 'مظلم');
      expect(sukoonLightingNameArV68(SukoonLightingV68.bright), 'إضاءة ساطعة');
      expect(sukoonLightingNamesArV68, hasLength(5));
      final SukoonMergeLearnerV68 learner = _taughtLearner();
      for (final SukoonLightingV68 other in <SukoonLightingV68>[
        SukoonLightingV68.warm,
        SukoonLightingV68.dim,
        SukoonLightingV68.dark,
        SukoonLightingV68.bright,
      ]) {
        expect(
          learner
              .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV68.summer,
                SukoonWeatherV68.heat,
                SukoonTimeBucketV68.morning,
                SukoonPresenceV68.guests,
                other,
                SukoonActivityV68.cooking,
                SukoonMoodV68.calm,
                SukoonEnergyV68.steady,
                SukoonFocusV68.deep,
                SukoonNoiseV68.loud,
                SukoonHumidityV68.saturated,
              ),
          0,
          reason: '$other never inherits daylight',
        );
        expect(
          learner
              .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV68.summer,
                SukoonWeatherV68.heat,
                SukoonTimeBucketV68.morning,
                SukoonPresenceV68.guests,
                other,
                SukoonActivityV68.cooking,
                SukoonMoodV68.calm,
                SukoonEnergyV68.steady,
                SukoonFocusV68.deep,
                SukoonNoiseV68.loud,
                SukoonHumidityV68.saturated,
              ),
          0,
        );
        expect(
          learner
              .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV68.summer,
                SukoonWeatherV68.heat,
                SukoonTimeBucketV68.morning,
                SukoonPresenceV68.guests,
                other,
                SukoonActivityV68.cooking,
                SukoonMoodV68.calm,
                SukoonEnergyV68.steady,
                SukoonFocusV68.deep,
                SukoonNoiseV68.loud,
                SukoonHumidityV68.saturated,
              ),
          isEmpty,
        );
      }
      expect(
        learner.learnedLightingsForRoomDaySeasonWeatherTimePresence(
          'النوم',
          6,
          SukoonSeasonV68.summer,
          SukoonWeatherV68.heat,
          SukoonTimeBucketV68.morning,
          SukoonPresenceV68.guests,
        ),
        <SukoonLightingV68>[SukoonLightingV68.daylight],
      );
      // Merge under dim does not apply the daylight learning.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
      dim =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV68.summer,
            weather: SukoonWeatherV68.heat,
            timeBucket: SukoonTimeBucketV68.morning,
            presence: SukoonPresenceV68.guests,
            lighting: SukoonLightingV68.dim,
            activity: SukoonActivityV68.cooking,
            mood: SukoonMoodV68.calm,
            energy: SukoonEnergyV68.steady,
            focus: SukoonFocusV68.deep,
            noise: SukoonNoiseV68.loud,
            humidity: SukoonHumidityV68.saturated,
          );
      expect(dim.learnedCount, 0);
      expect(dim.lighting, SukoonLightingV68.dim);
      expect(dim.summaryAr, contains('إضاءة خافتة'));
      expect(dim.activity, SukoonActivityV68.cooking);
    });

    test('activity names; rest/work/exercise/reading/gaming never inherit cooking', () {
      expect(sukoonActivityNameArV68(SukoonActivityV68.rest), 'راحة');
      expect(sukoonActivityNameArV68(SukoonActivityV68.work), 'عمل');
      expect(sukoonActivityNameArV68(SukoonActivityV68.exercise), 'رياضة');
      expect(sukoonActivityNameArV68(SukoonActivityV68.cooking), 'طبخ');
      expect(sukoonActivityNameArV68(SukoonActivityV68.reading), 'قراءة');
      expect(sukoonActivityNameArV68(SukoonActivityV68.gaming), 'لعب');
      expect(sukoonActivityNamesArV68, hasLength(6));
      final SukoonMergeLearnerV68 learner = _taughtLearner();
      for (final SukoonActivityV68 other in <SukoonActivityV68>[
        SukoonActivityV68.rest,
        SukoonActivityV68.work,
        SukoonActivityV68.exercise,
        SukoonActivityV68.reading,
        SukoonActivityV68.gaming,
      ]) {
        expect(
          learner
              .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV68.summer,
                SukoonWeatherV68.heat,
                SukoonTimeBucketV68.morning,
                SukoonPresenceV68.guests,
                SukoonLightingV68.daylight,
                other,
                SukoonMoodV68.calm,
                SukoonEnergyV68.steady,
                SukoonFocusV68.deep,
                SukoonNoiseV68.loud,
                SukoonHumidityV68.saturated,
              ),
          0,
          reason: '$other never inherits cooking',
        );
        expect(
          learner
              .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV68.summer,
                SukoonWeatherV68.heat,
                SukoonTimeBucketV68.morning,
                SukoonPresenceV68.guests,
                SukoonLightingV68.daylight,
                other,
                SukoonMoodV68.calm,
                SukoonEnergyV68.steady,
                SukoonFocusV68.deep,
                SukoonNoiseV68.loud,
                SukoonHumidityV68.saturated,
              ),
          isEmpty,
        );
      }
      expect(
        learner.learnedActivitiesForRoomDaySeasonWeatherTimePresenceLighting(
          'النوم',
          6,
          SukoonSeasonV68.summer,
          SukoonWeatherV68.heat,
          SukoonTimeBucketV68.morning,
          SukoonPresenceV68.guests,
          SukoonLightingV68.daylight,
        ),
        <SukoonActivityV68>[SukoonActivityV68.cooking],
      );
      // Merge under rest does not apply the cooking learning.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
      rest =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV68.summer,
            weather: SukoonWeatherV68.heat,
            timeBucket: SukoonTimeBucketV68.morning,
            presence: SukoonPresenceV68.guests,
            lighting: SukoonLightingV68.daylight,
            activity: SukoonActivityV68.rest,
            mood: SukoonMoodV68.calm,
            energy: SukoonEnergyV68.steady,
            focus: SukoonFocusV68.deep,
            noise: SukoonNoiseV68.loud,
            humidity: SukoonHumidityV68.saturated,
          );
      expect(rest.learnedCount, 0);
      expect(rest.activity, SukoonActivityV68.rest);
      expect(rest.summaryAr, contains('بنشاط راحة بمزاج هادئ بطاقة مستقرة'));
      expect(rest.mood, SukoonMoodV68.calm);
      expect(rest.moodName, 'هادئ');
    });

    test('mood names; focused/tired/joyful/stressed never inherit calm', () {
      expect(sukoonMoodNameArV68(SukoonMoodV68.calm), 'هادئ');
      expect(sukoonMoodNameArV68(SukoonMoodV68.focused), 'مركّز');
      expect(sukoonMoodNameArV68(SukoonMoodV68.tired), 'متعب');
      expect(sukoonMoodNameArV68(SukoonMoodV68.joyful), 'مبتهج');
      expect(sukoonMoodNameArV68(SukoonMoodV68.stressed), 'متوتر');
      expect(sukoonMoodNamesArV68, hasLength(5));
      final SukoonMergeLearnerV68 learner = _taughtLearner();
      for (final SukoonMoodV68 other in <SukoonMoodV68>[
        SukoonMoodV68.focused,
        SukoonMoodV68.tired,
        SukoonMoodV68.joyful,
        SukoonMoodV68.stressed,
      ]) {
        expect(
          learner
              .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV68.summer,
                SukoonWeatherV68.heat,
                SukoonTimeBucketV68.morning,
                SukoonPresenceV68.guests,
                SukoonLightingV68.daylight,
                SukoonActivityV68.cooking,
                other,
                SukoonEnergyV68.steady,
                SukoonFocusV68.deep,
                SukoonNoiseV68.loud,
                SukoonHumidityV68.saturated,
              ),
          0,
          reason: '$other never inherits calm',
        );
        expect(
          learner
              .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV68.summer,
                SukoonWeatherV68.heat,
                SukoonTimeBucketV68.morning,
                SukoonPresenceV68.guests,
                SukoonLightingV68.daylight,
                SukoonActivityV68.cooking,
                other,
                SukoonEnergyV68.steady,
                SukoonFocusV68.deep,
                SukoonNoiseV68.loud,
                SukoonHumidityV68.saturated,
              ),
          isEmpty,
        );
        expect(
          learner
              .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV68.summer,
                SukoonWeatherV68.heat,
                SukoonTimeBucketV68.morning,
                SukoonPresenceV68.guests,
                SukoonLightingV68.daylight,
                SukoonActivityV68.cooking,
                other,
                SukoonEnergyV68.steady,
                SukoonFocusV68.deep,
                SukoonNoiseV68.loud,
                SukoonHumidityV68.saturated,
              ),
          0,
        );
      }
      expect(
        learner.learnedMoodsForRoomDaySeasonWeatherTimePresenceLightingActivity(
          'النوم',
          6,
          SukoonSeasonV68.summer,
          SukoonWeatherV68.heat,
          SukoonTimeBucketV68.morning,
          SukoonPresenceV68.guests,
          SukoonLightingV68.daylight,
          SukoonActivityV68.cooking,
        ),
        <SukoonMoodV68>[SukoonMoodV68.calm],
      );
      // Merge under stressed does not apply the calm learning.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
      stressed =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV68.summer,
            weather: SukoonWeatherV68.heat,
            timeBucket: SukoonTimeBucketV68.morning,
            presence: SukoonPresenceV68.guests,
            lighting: SukoonLightingV68.daylight,
            activity: SukoonActivityV68.cooking,
            mood: SukoonMoodV68.stressed,
            energy: SukoonEnergyV68.steady,
            focus: SukoonFocusV68.deep,
            noise: SukoonNoiseV68.loud,
            humidity: SukoonHumidityV68.saturated,
          );
      expect(stressed.learnedCount, 0);
      expect(stressed.mood, SukoonMoodV68.stressed);
      expect(stressed.summaryAr, contains('بمزاج متوتر'));
      // Same fourteen-tuple under calm still decides at ١٠٠٠‰.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
      calm =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV68.summer,
            weather: SukoonWeatherV68.heat,
            timeBucket: SukoonTimeBucketV68.morning,
            presence: SukoonPresenceV68.guests,
            lighting: SukoonLightingV68.daylight,
            activity: SukoonActivityV68.cooking,
            mood: SukoonMoodV68.calm,
            energy: SukoonEnergyV68.steady,
            focus: SukoonFocusV68.deep,
            noise: SukoonNoiseV68.loud,
            humidity: SukoonHumidityV68.saturated,
          );
      expect(calm.learnedCount, 1);
      expect(calm.decisions.single.reasonAr, contains('بنشاط طبخ بمزاج هادئ'));
    });

    test('a tie in one fourteen-tuple teaches nothing there', () {
      final SukoonMergeLearnerV68 learner = SukoonMergeLearnerV68();
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV68.summer,
        weather: SukoonWeatherV68.heat,
        timeBucket: SukoonTimeBucketV68.morning,
        presence: SukoonPresenceV68.guests,
        lighting: SukoonLightingV68.daylight,
        activity: SukoonActivityV68.cooking,
        mood: SukoonMoodV68.calm,
        energy: SukoonEnergyV68.steady,
        focus: SukoonFocusV68.deep,
        noise: SukoonNoiseV68.loud,
        humidity: SukoonHumidityV68.saturated,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV68.summer,
        weather: SukoonWeatherV68.heat,
        timeBucket: SukoonTimeBucketV68.morning,
        presence: SukoonPresenceV68.guests,
        lighting: SukoonLightingV68.daylight,
        activity: SukoonActivityV68.cooking,
        mood: SukoonMoodV68.calm,
        energy: SukoonEnergyV68.steady,
        focus: SukoonFocusV68.deep,
        noise: SukoonNoiseV68.loud,
        humidity: SukoonHumidityV68.saturated,
        resolution: SukoonConflictResolutionV56.useSource,
      );
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        500,
      );
      expect(
        learner
            .preferredResolutionForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        isNull,
      );
      expect(
        learner
            .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        contains('تعادل'),
      );
    });

    test('clear fourteen-tuple / clear room-day-presence forget only their scope', () {
      final SukoonMergeLearnerV68 learner = _taughtLearner();
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 7,
        season: SukoonSeasonV68.summer,
        weather: SukoonWeatherV68.heat,
        timeBucket: SukoonTimeBucketV68.morning,
        presence: SukoonPresenceV68.guests,
        lighting: SukoonLightingV68.daylight,
        activity: SukoonActivityV68.cooking,
        mood: SukoonMoodV68.calm,
        energy: SukoonEnergyV68.steady,
        focus: SukoonFocusV68.deep,
        noise: SukoonNoiseV68.loud,
        humidity: SukoonHumidityV68.saturated,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      learner
          .clearRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
            'النوم',
            'صباحًا',
            420,
            6,
            SukoonSeasonV68.summer,
            SukoonWeatherV68.heat,
            SukoonTimeBucketV68.morning,
            SukoonPresenceV68.guests,
            SukoonLightingV68.daylight,
            SukoonActivityV68.cooking,
            SukoonMoodV68.calm,
            SukoonEnergyV68.steady,
            SukoonFocusV68.deep,
            SukoonNoiseV68.loud,
            SukoonHumidityV68.saturated,
          );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        0,
      );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              7,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        1,
      );
      learner
          .clearRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
            'النوم',
            7,
            SukoonSeasonV68.summer,
            SukoonWeatherV68.heat,
            SukoonTimeBucketV68.morning,
            SukoonPresenceV68.guests,
            SukoonLightingV68.daylight,
            SukoonActivityV68.cooking,
            SukoonMoodV68.calm,
            SukoonEnergyV68.steady,
            SukoonFocusV68.deep,
            SukoonNoiseV68.loud,
            SukoonHumidityV68.saturated,
          );
      expect(learner.totalChoices, 0);
      expect(learner.learnedRooms, isEmpty);
    });
  });

  group('sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68 pure', () {
    test('≥٦٠٠‰ in same fourteen-tuple decides, reason names all fourteen', () {
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
      r = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
        target: _target(),
        source: _source(),
        learner: _taughtLearner(),
        roomName: 'النوم',
        weekday: DateTime.saturday,
        season: SukoonSeasonV68.summer,
        weather: SukoonWeatherV68.heat,
        timeBucket: SukoonTimeBucketV68.morning,
        presence: SukoonPresenceV68.guests,
        lighting: SukoonLightingV68.daylight,
        activity: SukoonActivityV68.cooking,
        mood: SukoonMoodV68.calm,
        energy: SukoonEnergyV68.steady,
        focus: SukoonFocusV68.deep,
        noise: SukoonNoiseV68.loud,
        humidity: SukoonHumidityV68.saturated,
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
      expect(r.decisions.single.reasonAr, contains('بطاقة مستقرة'));
      expect(r.decisions.single.reasonAr, contains('بتركيز عميق'));
      expect(r.decisions.single.reasonAr, contains('بضوضاء صاخب'));
      expect(r.decisions.single.reasonAr, contains('مشبع'));
      expect(r.humidity, SukoonHumidityV68.saturated);
      expect(r.humidityName, 'مشبع');
      expect(r.decisions.single.reasonAr, contains('١٠٠٠ بالألف'));
      expect(r.season, SukoonSeasonV68.summer);
      expect(r.weather, SukoonWeatherV68.heat);
      expect(r.weatherName, 'حار');
      expect(r.timeBucket, SukoonTimeBucketV68.morning);
      expect(r.timeBucketName, 'الصباح');
      expect(r.presence, SukoonPresenceV68.guests);
      expect(r.lighting, SukoonLightingV68.daylight);
      expect(r.lightingName, 'ضوء النهار');
      expect(r.activity, SukoonActivityV68.cooking);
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
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
      sunday =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.sunday,
            season: SukoonSeasonV68.summer,
            weather: SukoonWeatherV68.heat,
            timeBucket: SukoonTimeBucketV68.morning,
            presence: SukoonPresenceV68.guests,
            lighting: SukoonLightingV68.daylight,
            activity: SukoonActivityV68.cooking,
            mood: SukoonMoodV68.calm,
            energy: SukoonEnergyV68.steady,
            focus: SukoonFocusV68.deep,
            noise: SukoonNoiseV68.loud,
            humidity: SukoonHumidityV68.saturated,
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
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
      rainy =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV68.summer,
            weather: SukoonWeatherV68.rain,
            timeBucket: SukoonTimeBucketV68.morning,
            presence: SukoonPresenceV68.guests,
            lighting: SukoonLightingV68.daylight,
            activity: SukoonActivityV68.cooking,
            mood: SukoonMoodV68.calm,
            energy: SukoonEnergyV68.steady,
            focus: SukoonFocusV68.deep,
            noise: SukoonNoiseV68.loud,
            humidity: SukoonHumidityV68.saturated,
          );
      expect(rainy.learnedCount, 0);
      expect(
        rainy.decisions.single.rule,
        isNot(SukoonMergeAutoRuleV56.learnedPreference),
      );
      // Same fourteen-tuple but winter season: also isolated.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
      winter =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV68.winter,
            weather: SukoonWeatherV68.heat,
            timeBucket: SukoonTimeBucketV68.morning,
            presence: SukoonPresenceV68.guests,
            lighting: SukoonLightingV68.daylight,
            activity: SukoonActivityV68.cooking,
            mood: SukoonMoodV68.calm,
            energy: SukoonEnergyV68.steady,
            focus: SukoonFocusV68.deep,
            noise: SukoonNoiseV68.loud,
            humidity: SukoonHumidityV68.saturated,
          );
      expect(winter.learnedCount, 0);

      // Same fourteen-tuple but evening time bucket: morning learning
      // must not leak across time buckets.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
      evening =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV68.summer,
            weather: SukoonWeatherV68.heat,
            timeBucket: SukoonTimeBucketV68.evening,
            presence: SukoonPresenceV68.guests,
            lighting: SukoonLightingV68.daylight,
            activity: SukoonActivityV68.cooking,
            mood: SukoonMoodV68.calm,
            energy: SukoonEnergyV68.steady,
            focus: SukoonFocusV68.deep,
            noise: SukoonNoiseV68.loud,
            humidity: SukoonHumidityV68.saturated,
          );
      expect(evening.learnedCount, 0);
      expect(
        evening.decisions.single.rule,
        isNot(SukoonMergeAutoRuleV56.learnedPreference),
      );
      expect(evening.timeBucket, SukoonTimeBucketV68.evening);
      expect(evening.timeBucketName, 'المساء');

      // Same everything but home presence: guests learning must
      // not leak — home never inherits guests (and vice versa).
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
      home =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV68.summer,
            weather: SukoonWeatherV68.heat,
            timeBucket: SukoonTimeBucketV68.morning,
            presence: SukoonPresenceV68.home,
            lighting: SukoonLightingV68.daylight,
            activity: SukoonActivityV68.cooking,
            mood: SukoonMoodV68.calm,
            energy: SukoonEnergyV68.steady,
            focus: SukoonFocusV68.deep,
            noise: SukoonNoiseV68.loud,
            humidity: SukoonHumidityV68.saturated,
          );
      expect(home.learnedCount, 0);
      expect(
        home.decisions.single.rule,
        isNot(SukoonMergeAutoRuleV56.learnedPreference),
      );
      expect(home.presence, SukoonPresenceV68.home);
      expect(home.presenceName, 'في المنزل');

      // Same day+slot, another room.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
      otherRoom =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'المعيشة',
            weekday: DateTime.saturday,
            season: SukoonSeasonV68.summer,
            weather: SukoonWeatherV68.heat,
            timeBucket: SukoonTimeBucketV68.morning,
            presence: SukoonPresenceV68.guests,
            lighting: SukoonLightingV68.daylight,
            activity: SukoonActivityV68.cooking,
            mood: SukoonMoodV68.calm,
            energy: SukoonEnergyV68.steady,
            focus: SukoonFocusV68.deep,
            noise: SukoonNoiseV68.loud,
            humidity: SukoonHumidityV68.saturated,
          );
      expect(otherRoom.learnedCount, 0);

      // Same room+day, taught on a different slot.
      final SukoonMergeLearnerV68 otherSlot = SukoonMergeLearnerV68();
      for (int i = 0; i < 3; i++) {
        otherSlot.recordManualChoice(
          roomName: 'النوم',
          label: 'مساءً',
          minute: 1170,
          weekday: DateTime.saturday,
          season: SukoonSeasonV68.summer,
          weather: SukoonWeatherV68.heat,
          timeBucket: SukoonTimeBucketV68.morning,
          presence: SukoonPresenceV68.guests,
          lighting: SukoonLightingV68.daylight,
          activity: SukoonActivityV68.cooking,
          mood: SukoonMoodV68.calm,
          energy: SukoonEnergyV68.steady,
          focus: SukoonFocusV68.deep,
          noise: SukoonNoiseV68.loud,
          humidity: SukoonHumidityV68.saturated,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
      r = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
        target: _target(),
        source: _source(),
        learner: otherSlot,
        roomName: 'النوم',
        weekday: DateTime.saturday,
        season: SukoonSeasonV68.summer,
        weather: SukoonWeatherV68.heat,
        timeBucket: SukoonTimeBucketV68.morning,
        presence: SukoonPresenceV68.guests,
        lighting: SukoonLightingV68.daylight,
        activity: SukoonActivityV68.cooking,
        mood: SukoonMoodV68.calm,
        energy: SukoonEnergyV68.steady,
        focus: SukoonFocusV68.deep,
        noise: SukoonNoiseV68.loud,
        humidity: SukoonHumidityV68.saturated,
      );
      expect(r.learnedCount, 0);
    });

    test('below ٦٠٠‰ in that fourteen-tuple the suggestion is not applied', () {
      final SukoonMergeLearnerV68 learner = SukoonMergeLearnerV68();
      // ٢ keep vs ٣ use on Saturday = ٦٠٠‰ exactly → decides.
      // ٢ keep vs ٢ use... build ٥٠٠‰ tie and ٥٧١‰ (٤/٧) cases.
      for (int i = 0; i < 4; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV68.summer,
          weather: SukoonWeatherV68.heat,
          timeBucket: SukoonTimeBucketV68.morning,
          presence: SukoonPresenceV68.guests,
          lighting: SukoonLightingV68.daylight,
          activity: SukoonActivityV68.cooking,
          mood: SukoonMoodV68.calm,
          energy: SukoonEnergyV68.steady,
          focus: SukoonFocusV68.deep,
          noise: SukoonNoiseV68.loud,
          humidity: SukoonHumidityV68.saturated,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      for (int i = 0; i < 3; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV68.summer,
          weather: SukoonWeatherV68.heat,
          timeBucket: SukoonTimeBucketV68.morning,
          presence: SukoonPresenceV68.guests,
          lighting: SukoonLightingV68.daylight,
          activity: SukoonActivityV68.cooking,
          mood: SukoonMoodV68.calm,
          energy: SukoonEnergyV68.steady,
          focus: SukoonFocusV68.deep,
          noise: SukoonNoiseV68.loud,
          humidity: SukoonHumidityV68.saturated,
          resolution: SukoonConflictResolutionV56.useSource,
        );
      }
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        571,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
      below =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: 6,
            season: SukoonSeasonV68.summer,
            weather: SukoonWeatherV68.heat,
            timeBucket: SukoonTimeBucketV68.morning,
            presence: SukoonPresenceV68.guests,
            lighting: SukoonLightingV68.daylight,
            activity: SukoonActivityV68.cooking,
            mood: SukoonMoodV68.calm,
            energy: SukoonEnergyV68.steady,
            focus: SukoonFocusV68.deep,
            noise: SukoonNoiseV68.loud,
            humidity: SukoonHumidityV68.saturated,
          );
      expect(below.learnedCount, 0);

      // One more keep: ٥/٨ = ٦٢٥‰ ≥ ٦٠٠ → learned decides (keep).
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV68.summer,
        weather: SukoonWeatherV68.heat,
        timeBucket: SukoonTimeBucketV68.morning,
        presence: SukoonPresenceV68.guests,
        lighting: SukoonLightingV68.daylight,
        activity: SukoonActivityV68.cooking,
        mood: SukoonMoodV68.calm,
        energy: SukoonEnergyV68.steady,
        focus: SukoonFocusV68.deep,
        noise: SukoonNoiseV68.loud,
        humidity: SukoonHumidityV68.saturated,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
      above =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: 6,
            season: SukoonSeasonV68.summer,
            weather: SukoonWeatherV68.heat,
            timeBucket: SukoonTimeBucketV68.morning,
            presence: SukoonPresenceV68.guests,
            lighting: SukoonLightingV68.daylight,
            activity: SukoonActivityV68.cooking,
            mood: SukoonMoodV68.calm,
            energy: SukoonEnergyV68.steady,
            focus: SukoonFocusV68.deep,
            noise: SukoonNoiseV68.loud,
            humidity: SukoonHumidityV68.saturated,
          );
      expect(above.learnedCount, 1);
      expect(above.result.changedCount, 0);
      expect(above.merged.first.enabled, isFalse);
      expect(above.decisions.single.reasonAr, contains('٦٢٥ بالألف'));
    });

    test('exactly ٦٠٠‰ (٣/٥) in same fourteen-tuple decides; ٥٠٠‰ does not', () {
      final SukoonMergeLearnerV68 learner = SukoonMergeLearnerV68();
      for (int i = 0; i < 3; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV68.summer,
          weather: SukoonWeatherV68.heat,
          timeBucket: SukoonTimeBucketV68.morning,
          presence: SukoonPresenceV68.guests,
          lighting: SukoonLightingV68.daylight,
          activity: SukoonActivityV68.cooking,
          mood: SukoonMoodV68.calm,
          energy: SukoonEnergyV68.steady,
          focus: SukoonFocusV68.deep,
          noise: SukoonNoiseV68.loud,
          humidity: SukoonHumidityV68.saturated,
          resolution: SukoonConflictResolutionV56.useSource,
        );
      }
      for (int i = 0; i < 2; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV68.summer,
          weather: SukoonWeatherV68.heat,
          timeBucket: SukoonTimeBucketV68.morning,
          presence: SukoonPresenceV68.guests,
          lighting: SukoonLightingV68.daylight,
          activity: SukoonActivityV68.cooking,
          mood: SukoonMoodV68.calm,
          energy: SukoonEnergyV68.steady,
          focus: SukoonFocusV68.deep,
          noise: SukoonNoiseV68.loud,
          humidity: SukoonHumidityV68.saturated,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        600,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
      at =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: 6,
            season: SukoonSeasonV68.summer,
            weather: SukoonWeatherV68.heat,
            timeBucket: SukoonTimeBucketV68.morning,
            presence: SukoonPresenceV68.guests,
            lighting: SukoonLightingV68.daylight,
            activity: SukoonActivityV68.cooking,
            mood: SukoonMoodV68.calm,
            energy: SukoonEnergyV68.steady,
            focus: SukoonFocusV68.deep,
            noise: SukoonNoiseV68.loud,
            humidity: SukoonHumidityV68.saturated,
          );
      expect(at.learnedCount, 1);
      expect(at.decisions.single.reasonAr, contains('٦٠٠ بالألف'));
      expect(at.decisions.single.reasonAr, contains('يوجد ضيوف'));
    });

    test('explicit manual resolution always beats the learner', () {
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
      r = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
        target: _target(),
        source: _source(),
        learner: _taughtLearner(),
        roomName: 'النوم',
        weekday: DateTime.saturday,
        season: SukoonSeasonV68.summer,
        weather: SukoonWeatherV68.heat,
        timeBucket: SukoonTimeBucketV68.morning,
        presence: SukoonPresenceV68.guests,
        lighting: SukoonLightingV68.daylight,
        activity: SukoonActivityV68.cooking,
        mood: SukoonMoodV68.calm,
        energy: SukoonEnergyV68.steady,
        focus: SukoonFocusV68.deep,
        noise: SukoonNoiseV68.loud,
        humidity: SukoonHumidityV68.saturated,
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

  group('SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68 widget', () {
    testWidgets('sheet reason names all fourteen; override teaches fourteen-tuple', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SukoonMergeLearnerV68 learner = _taughtLearner();
      final List<
        SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
      >
      applied =
          <
            SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
          >[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV68.summer,
            weather: SukoonWeatherV68.heat,
            timeBucket: SukoonTimeBucketV68.morning,
            presence: SukoonPresenceV68.guests,
            lighting: SukoonLightingV68.daylight,
            activity: SukoonActivityV68.cooking,
            mood: SukoonMoodV68.calm,
            energy: SukoonEnergyV68.steady,
            focus: SukoonFocusV68.deep,
            noise: SukoonNoiseV68.loud,
            humidity: SukoonHumidityV68.saturated,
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
        find.byKey(const ValueKey<String>('merge-learn-day-open-v68')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('merge-learn-day-sheet-v68')),
        findsOneWidget,
      );
      expect(find.textContaining('تعلّم في غرفة «النوم»'), findsWidgets);
      expect(find.textContaining('خانة «صباحًا ٧:٠٠»'), findsWidgets);
      expect(find.textContaining('يوم السبت'), findsWidgets);
      expect(
        tester
            .getSize(
              find.byKey(
                const ValueKey<String>('merge-learn-day-chip-v68-0-keep'),
              ),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-chip-v68-0-keep')),
      );
      await tester.pump();
      // Nothing is learned until confirm.
      expect(
        learner
            .keepTargetCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        0,
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v68')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v68')),
      );
      await tester.pumpAndSettle();
      expect(applied, hasLength(1));
      expect(applied.single.roomName, 'النوم');
      expect(applied.single.weekday, DateTime.saturday);
      expect(applied.single.weather, SukoonWeatherV68.heat);
      expect(applied.single.timeBucket, SukoonTimeBucketV68.morning);
      expect(applied.single.presence, SukoonPresenceV68.guests);
      expect(applied.single.manualCount, 1);
      expect(applied.single.result.changedCount, 0);
      // Recorded into (النوم، صباحًا، السبت) only — not Sunday.
      expect(
        learner
            .keepTargetCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        1,
      );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              7,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        0,
      );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'مساءً',
              1170,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.saturated,
            ),
        0,
      );
      expect(learner.totalChoices, 4);
    });

    testWidgets('cancel teaches nothing; defaults never teach', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SukoonMergeLearnerV68 learner = _taughtLearner();
      final List<
        SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
      >
      applied =
          <
            SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
          >[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV68.summer,
            weather: SukoonWeatherV68.heat,
            timeBucket: SukoonTimeBucketV68.morning,
            presence: SukoonPresenceV68.guests,
            lighting: SukoonLightingV68.daylight,
            activity: SukoonActivityV68.cooking,
            mood: SukoonMoodV68.calm,
            energy: SukoonEnergyV68.steady,
            focus: SukoonFocusV68.deep,
            noise: SukoonNoiseV68.loud,
            humidity: SukoonHumidityV68.saturated,
            onApply: applied.add,
          ),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-open-v68')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-chip-v68-0-keep')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-cancel-v68')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-cancel-v68')),
      );
      await tester.pumpAndSettle();
      expect(applied, isEmpty);
      expect(learner.totalChoices, 3);

      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-open-v68')),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v68')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v68')),
      );
      await tester.pumpAndSettle();
      expect(applied, hasLength(1));
      expect(applied.single.learnedCount, 1);
      expect(learner.totalChoices, 3);
    });

    test('energy names; low/high/peak never inherit steady', () {
      expect(sukoonEnergyNameArV68(SukoonEnergyV68.low), 'منخفضة');
      expect(sukoonEnergyNameArV68(SukoonEnergyV68.steady), 'مستقرة');
      expect(sukoonEnergyNameArV68(SukoonEnergyV68.high), 'عالية');
      expect(sukoonEnergyNameArV68(SukoonEnergyV68.peak), 'قصوى');
      expect(sukoonEnergyNamesArV68, hasLength(4));
      final SukoonMergeLearnerV68 learner = _taughtLearner();
      for (final SukoonEnergyV68 other in <SukoonEnergyV68>[
        SukoonEnergyV68.low,
        SukoonEnergyV68.high,
        SukoonEnergyV68.peak,
      ]) {
        expect(
          learner
              .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV68.summer,
                SukoonWeatherV68.heat,
                SukoonTimeBucketV68.morning,
                SukoonPresenceV68.guests,
                SukoonLightingV68.daylight,
                SukoonActivityV68.cooking,
                SukoonMoodV68.calm,
                other,
                SukoonFocusV68.deep,
                SukoonNoiseV68.loud,
                SukoonHumidityV68.saturated,
              ),
          0,
          reason: '$other never inherits steady',
        );
        expect(
          learner
              .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV68.summer,
                SukoonWeatherV68.heat,
                SukoonTimeBucketV68.morning,
                SukoonPresenceV68.guests,
                SukoonLightingV68.daylight,
                SukoonActivityV68.cooking,
                SukoonMoodV68.calm,
                other,
                SukoonFocusV68.deep,
                SukoonNoiseV68.loud,
                SukoonHumidityV68.saturated,
              ),
          0,
        );
      }
      expect(
        learner
            .learnedEnergiesForRoomDaySeasonWeatherTimePresenceLightingActivityMood(
              'النوم',
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
            ),
        <SukoonEnergyV68>[SukoonEnergyV68.steady],
      );
    });

    test('focus names; scattered/light/total never inherit deep', () {
      expect(sukoonFocusNameArV68(SukoonFocusV68.scattered), 'مشتّت');
      expect(sukoonFocusNameArV68(SukoonFocusV68.light), 'خفيف');
      expect(sukoonFocusNameArV68(SukoonFocusV68.deep), 'عميق');
      expect(sukoonFocusNameArV68(SukoonFocusV68.total), 'كامل');
      expect(sukoonFocusNamesArV68, hasLength(4));
      final SukoonMergeLearnerV68 learner = _taughtLearner();
      for (final SukoonFocusV68 other in <SukoonFocusV68>[
        SukoonFocusV68.scattered,
        SukoonFocusV68.light,
        SukoonFocusV68.total,
      ]) {
        expect(
          learner
              .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV68.summer,
                SukoonWeatherV68.heat,
                SukoonTimeBucketV68.morning,
                SukoonPresenceV68.guests,
                SukoonLightingV68.daylight,
                SukoonActivityV68.cooking,
                SukoonMoodV68.calm,
                SukoonEnergyV68.steady,
                other,
                SukoonNoiseV68.loud,
                SukoonHumidityV68.saturated,
              ),
          0,
          reason: '$other never inherits deep',
        );
        expect(
          learner
              .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV68.summer,
                SukoonWeatherV68.heat,
                SukoonTimeBucketV68.morning,
                SukoonPresenceV68.guests,
                SukoonLightingV68.daylight,
                SukoonActivityV68.cooking,
                SukoonMoodV68.calm,
                SukoonEnergyV68.steady,
                other,
                SukoonNoiseV68.loud,
                SukoonHumidityV68.saturated,
              ),
          0,
        );
      }
      expect(
        learner
            .learnedFocusesForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
              'النوم',
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
            ),
        <SukoonFocusV68>[SukoonFocusV68.deep],
      );
    });

    test('noise names; quiet/soft/moderate never inherit loud', () {
      expect(sukoonNoiseNameArV68(SukoonNoiseV68.quiet), 'هادئ');
      expect(sukoonNoiseNameArV68(SukoonNoiseV68.soft), 'خفيف');
      expect(sukoonNoiseNameArV68(SukoonNoiseV68.moderate), 'متوسط');
      expect(sukoonNoiseNameArV68(SukoonNoiseV68.loud), 'صاخب');
      expect(sukoonNoiseNamesArV68, hasLength(4));
      final SukoonMergeLearnerV68 learner = _taughtLearner();
      // Taught only under loud: the other three noises see nothing,
      // even with every other dimension identical.
      for (final SukoonNoiseV68 other in <SukoonNoiseV68>[
        SukoonNoiseV68.quiet,
        SukoonNoiseV68.soft,
        SukoonNoiseV68.moderate,
      ]) {
        expect(
          learner
              .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV68.summer,
                SukoonWeatherV68.heat,
                SukoonTimeBucketV68.morning,
                SukoonPresenceV68.guests,
                SukoonLightingV68.daylight,
                SukoonActivityV68.cooking,
                SukoonMoodV68.calm,
                SukoonEnergyV68.steady,
                SukoonFocusV68.deep,
                other,
                SukoonHumidityV68.saturated,
              ),
          0,
          reason: '$other never inherits loud',
        );
        expect(
          learner
              .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV68.summer,
                SukoonWeatherV68.heat,
                SukoonTimeBucketV68.morning,
                SukoonPresenceV68.guests,
                SukoonLightingV68.daylight,
                SukoonActivityV68.cooking,
                SukoonMoodV68.calm,
                SukoonEnergyV68.steady,
                SukoonFocusV68.deep,
                other,
                SukoonHumidityV68.saturated,
              ),
          0,
        );
      }
      expect(
        learner
            .learnedNoisesForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocus(
              'النوم',
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
            ),
        <SukoonNoiseV68>[SukoonNoiseV68.loud],
      );
      // History/explanation under quiet are empty/honest too.
      expect(
        learner
            .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.quiet,
              SukoonHumidityV68.saturated,
            ),
        isEmpty,
      );
      expect(
        learner
            .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.quiet,
              SukoonHumidityV68.saturated,
            ),
        contains('بضوضاء هادئ'),
      );
    });

    test('humidity names + percent thresholds; dry/balanced/humid never inherit saturated', () {
      expect(sukoonHumidityNameArV68(SukoonHumidityV68.dry), 'جاف');
      expect(sukoonHumidityNameArV68(SukoonHumidityV68.balanced), 'متوازن');
      expect(sukoonHumidityNameArV68(SukoonHumidityV68.humid), 'رطب');
      expect(sukoonHumidityNameArV68(SukoonHumidityV68.saturated), 'مشبع');
      expect(sukoonHumidityNamesArV68, hasLength(4));
      // Percent thresholds: <٣٥ dry, ٣٥–٥٤ balanced, ٥٥–٧٤ humid,
      // ≥٧٥ saturated; out-of-range clamps to the ends.
      expect(sukoonHumidityForPercentV68(0), SukoonHumidityV68.dry);
      expect(sukoonHumidityForPercentV68(34), SukoonHumidityV68.dry);
      expect(sukoonHumidityForPercentV68(35), SukoonHumidityV68.balanced);
      expect(sukoonHumidityForPercentV68(54), SukoonHumidityV68.balanced);
      expect(sukoonHumidityForPercentV68(55), SukoonHumidityV68.humid);
      expect(sukoonHumidityForPercentV68(74), SukoonHumidityV68.humid);
      expect(sukoonHumidityForPercentV68(75), SukoonHumidityV68.saturated);
      expect(sukoonHumidityForPercentV68(100), SukoonHumidityV68.saturated);
      expect(sukoonHumidityForPercentV68(-5), SukoonHumidityV68.dry);
      expect(sukoonHumidityForPercentV68(140), SukoonHumidityV68.saturated);
      final SukoonMergeLearnerV68 learner = _taughtLearner();
      // Taught only under saturated: the other three humidities see
      // nothing, even with every other dimension identical.
      for (final SukoonHumidityV68 other in <SukoonHumidityV68>[
        SukoonHumidityV68.dry,
        SukoonHumidityV68.balanced,
        SukoonHumidityV68.humid,
      ]) {
        expect(
          learner
              .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV68.summer,
                SukoonWeatherV68.heat,
                SukoonTimeBucketV68.morning,
                SukoonPresenceV68.guests,
                SukoonLightingV68.daylight,
                SukoonActivityV68.cooking,
                SukoonMoodV68.calm,
                SukoonEnergyV68.steady,
                SukoonFocusV68.deep,
                SukoonNoiseV68.loud,
                other,
              ),
          0,
          reason: '$other never inherits saturated',
        );
        expect(
          learner
              .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV68.summer,
                SukoonWeatherV68.heat,
                SukoonTimeBucketV68.morning,
                SukoonPresenceV68.guests,
                SukoonLightingV68.daylight,
                SukoonActivityV68.cooking,
                SukoonMoodV68.calm,
                SukoonEnergyV68.steady,
                SukoonFocusV68.deep,
                SukoonNoiseV68.loud,
                other,
              ),
          0,
        );
        expect(
          learner
              .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV68.summer,
                SukoonWeatherV68.heat,
                SukoonTimeBucketV68.morning,
                SukoonPresenceV68.guests,
                SukoonLightingV68.daylight,
                SukoonActivityV68.cooking,
                SukoonMoodV68.calm,
                SukoonEnergyV68.steady,
                SukoonFocusV68.deep,
                SukoonNoiseV68.loud,
                other,
              ),
          isEmpty,
        );
      }
      expect(
        learner
            .learnedHumiditiesForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoise(
              'النوم',
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
            ),
        <SukoonHumidityV68>[SukoonHumidityV68.saturated],
      );
      // Explanation under dry is honest about the dry scope.
      expect(
        learner
            .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV68.summer,
              SukoonWeatherV68.heat,
              SukoonTimeBucketV68.morning,
              SukoonPresenceV68.guests,
              SukoonLightingV68.daylight,
              SukoonActivityV68.cooking,
              SukoonMoodV68.calm,
              SukoonEnergyV68.steady,
              SukoonFocusV68.deep,
              SukoonNoiseV68.loud,
              SukoonHumidityV68.dry,
            ),
        contains('جاف'),
      );
      // Merge under dry does not apply the saturated learning.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityResultV68
      dry =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV68.summer,
            weather: SukoonWeatherV68.heat,
            timeBucket: SukoonTimeBucketV68.morning,
            presence: SukoonPresenceV68.guests,
            lighting: SukoonLightingV68.daylight,
            activity: SukoonActivityV68.cooking,
            mood: SukoonMoodV68.calm,
            energy: SukoonEnergyV68.steady,
            focus: SukoonFocusV68.deep,
            noise: SukoonNoiseV68.loud,
            humidity: SukoonHumidityV68.dry,
          );
      expect(dry.learnedCount, 0);
      expect(dry.humidity, SukoonHumidityV68.dry);
      expect(dry.humidityName, 'جاف');
      expect(dry.summaryAr, contains('جاف'));
    });

    testWidgets('Sunday / home surface does not inherit Saturday guests', (
      WidgetTester tester,
    ) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.sunday,
            season: SukoonSeasonV68.summer,
            weather: SukoonWeatherV68.heat,
            timeBucket: SukoonTimeBucketV68.morning,
            presence: SukoonPresenceV68.guests,
            lighting: SukoonLightingV68.daylight,
            activity: SukoonActivityV68.cooking,
            mood: SukoonMoodV68.calm,
            energy: SukoonEnergyV68.steady,
            focus: SukoonFocusV68.deep,
            noise: SukoonNoiseV68.loud,
            humidity: SukoonHumidityV68.saturated,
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
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV68.summer,
            weather: SukoonWeatherV68.heat,
            timeBucket: SukoonTimeBucketV68.evening,
            presence: SukoonPresenceV68.guests,
            lighting: SukoonLightingV68.daylight,
            activity: SukoonActivityV68.cooking,
            mood: SukoonMoodV68.calm,
            energy: SukoonEnergyV68.steady,
            focus: SukoonFocusV68.deep,
            noise: SukoonNoiseV68.loud,
            humidity: SukoonHumidityV68.saturated,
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
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV68.summer,
            weather: SukoonWeatherV68.heat,
            timeBucket: SukoonTimeBucketV68.morning,
            presence: SukoonPresenceV68.home,
            lighting: SukoonLightingV68.daylight,
            activity: SukoonActivityV68.cooking,
            mood: SukoonMoodV68.calm,
            energy: SukoonEnergyV68.steady,
            focus: SukoonFocusV68.deep,
            noise: SukoonNoiseV68.loud,
            humidity: SukoonHumidityV68.saturated,
            onApply: (_) {},
          ),
        ),
      );
      expect(find.textContaining('في المنزل'), findsWidgets);
      expect(find.textContaining('سيحسم التعلّم ٠'), findsOneWidget);
    });
  });

  group('SukoonUndoSwipePreview21V68 widget', () {
    List<SukoonUndoEntryV49> entries() => const <SukoonUndoEntryV49>[
      SukoonUndoEntryV49(label: 'انطلاق أولي'),
      SukoonUndoEntryV49(label: 'بداية أولية'),
      SukoonUndoEntryV49(label: 'تهيئة أولية'),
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

    test('compact thresholds 21…441, counter names, preview steps', () {
      expect(SukoonUndoSwipePreview21V68.commitThreshold, 21);
      expect(SukoonUndoSwipePreview21V68.stageThresholds, hasLength(21));
      expect(SukoonUndoSwipePreview21V68.stageThresholds.first, 21);
      expect(SukoonUndoSwipePreview21V68.stageThresholds.last, 441);
      expect(sukoonUndoStageThresholdsV68, <double>[
        21,
        42,
        63,
        84,
        105,
        126,
        147,
        168,
        189,
        210,
        231,
        252,
        273,
        294,
        315,
        336,
        357,
        378,
        399,
        420,
        441,
      ]);
      expect(SukoonUndoSwipePreview21V68.maxOffsetPx, lessThan(21));
      expect(sukoonUndoPreviewStepsV68(absDx: 0, available: 21), 1);
      expect(sukoonUndoPreviewStepsV68(absDx: 21, available: 21), 1);
      expect(sukoonUndoPreviewStepsV68(absDx: 22, available: 21), 1);
      expect(sukoonUndoPreviewStepsV68(absDx: 43, available: 21), 2);
      expect(sukoonUndoPreviewStepsV68(absDx: 295, available: 21), 14);
      expect(sukoonUndoPreviewStepsV68(absDx: 316, available: 21), 15);
      expect(sukoonUndoPreviewStepsV68(absDx: 337, available: 21), 16);
      expect(sukoonUndoPreviewStepsV68(absDx: 358, available: 21), 17);
      expect(sukoonUndoPreviewStepsV68(absDx: 379, available: 21), 18);
      expect(sukoonUndoPreviewStepsV68(absDx: 400, available: 21), 19);
      expect(sukoonUndoPreviewStepsV68(absDx: 421, available: 21), 20);
      expect(sukoonUndoPreviewStepsV68(absDx: 442, available: 21), 21);
      expect(sukoonUndoPreviewStepsV68(absDx: 900, available: 21), 21);
      expect(sukoonUndoPreviewStepsV68(absDx: 900, available: 3), 3);
      expect(sukoonUndoPreviewStepsV68(absDx: 900, available: 0), 0);
      expect(sukoonUndoCounterTextV68(stage: 0), '٠/٢١ · جاهز');
      expect(
        sukoonUndoCounterTextV68(stage: 3, actionLabel: 'حذف ٣ ملفات'),
        '٣/٢١ · حذف',
      );
      expect(sukoonUndoCounterTextV68(stage: 14), '١٤/٢١ · الرابعة عشرة');
      expect(sukoonUndoCounterTextV68(stage: 15), '١٥/٢١ · الخامسة عشرة');
      expect(sukoonUndoCounterTextV68(stage: 16), '١٦/٢١ · السادسة عشرة');
      expect(sukoonUndoCounterTextV68(stage: 17), '١٧/٢١ · السابعة عشرة');
      expect(sukoonUndoCounterTextV68(stage: 18), '١٨/٢١ · الثامنة عشرة');
      expect(sukoonUndoCounterTextV68(stage: 19), '١٩/٢١ · التاسعة عشرة');
      expect(sukoonUndoCounterTextV68(stage: 20), '٢٠/٢١ · العشرون');
      expect(sukoonUndoCounterTextV68(stage: 21), '٢١/٢١ · الحادية والعشرون');
      expect(sukoonUndoCounterTextV68(stage: 99), '٢١/٢١ · الحادية والعشرون');
      expect(sukoonUndoStageNameV68(1), 'الأولى');
      expect(sukoonUndoStageNameV68(15), 'الخامسة عشرة');
      expect(sukoonUndoStageNameV68(16), 'السادسة عشرة');
      expect(sukoonUndoStageNameV68(17), 'السابعة عشرة');
      expect(sukoonUndoStageNameV68(18), 'الثامنة عشرة');
      expect(sukoonUndoStageNameV68(19), 'التاسعة عشرة');
      expect(sukoonUndoStageNameV68(20), 'العشرون');
      expect(sukoonUndoStageNameV68(21), 'الحادية والعشرون');
      expect(sukoonUndoStageOrdinalNamesArV68, hasLength(22));
    });

    testWidgets(
      'counter always visible naming stage; commits exactly twenty-one',
      (WidgetTester tester) async {
        _big(tester);
        final List<int> undoSteps = <int>[];
        await tester.pumpWidget(
          _app(
            SukoonUndoSwipePreview21V68(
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
          find.byKey(const ValueKey<String>('undo-swipe21-counter-v68')),
          findsOneWidget,
        );
        expect(find.text('٠/٢١ · جاهز'), findsOneWidget);

        final Offset start =
            tester.getCenter(
              find.byKey(const ValueKey<String>('undo-swipe-preview21-v68')),
            ) +
            const Offset(220, 0);
        final TestGesture gesture = await tester.startGesture(start);
        await gesture.moveBy(const Offset(-40, 0)); // past ٢٤
        await tester.pump();
        expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
        expect(find.text('١/٢١ · حفظ'), findsOneWidget);
        await gesture.moveBy(const Offset(-21, 0)); // ٩٠ > ٨٠
        await tester.pump();
        expect(
          find.textContaining('التراجع خطوتين: حفظ، تصدير'),
          findsOneWidget,
        );
        expect(find.text('٢/٢١ · تصدير'), findsOneWidget);
        await gesture.moveBy(const Offset(-21, 0)); // ١٣٠ > ١٢٠
        await tester.pump();
        expect(find.textContaining('التراجع ٣ خطوات'), findsOneWidget);
        expect(find.text('٣/٢١ · أرشفة'), findsOneWidget);
        await gesture.moveBy(const Offset(-21, 0)); // ١٧٠
        await tester.pump();
        expect(find.text('٤/٢١ · ضغط'), findsOneWidget);
        await gesture.moveBy(const Offset(-21, 0)); // ٢١٠
        await tester.pump();
        expect(find.text('٥/٢١ · تسمية'), findsOneWidget);
        await gesture.moveBy(const Offset(-21, 0)); // ٢٥٠
        await tester.pump();
        expect(find.text('٦/٢١ · حذف'), findsOneWidget);
        await gesture.moveBy(const Offset(-21, 0)); // ٢٩٠
        await tester.pump();
        expect(find.text('٧/٢١ · نقل'), findsOneWidget);
        await gesture.moveBy(const Offset(-21, 0)); // ٣٣٠
        await tester.pump();
        expect(find.text('٨/٢١ · إنشاء'), findsOneWidget);
        await gesture.moveBy(const Offset(-21, 0)); // ٣٧٠
        await tester.pump();
        expect(find.text('٩/٢١ · إعدادات'), findsOneWidget);
        await gesture.moveBy(const Offset(-21, 0)); // ٤١٠ > ٤٠٠
        await tester.pump();
        expect(find.text('١٠/٢١ · حرارة'), findsOneWidget);
        await gesture.moveBy(const Offset(-21, 0)); // ٣٩٠ > ٣٦٣
        await tester.pump();
        expect(find.text('١١/٢١ · فتح'), findsOneWidget);
        await gesture.moveBy(const Offset(-21, 0)); // ٤٢٤ > ٣٩٦
        await tester.pump();
        expect(find.text('١٢/٢١ · بدء'), findsOneWidget);
        await gesture.moveBy(const Offset(-21, 0)); // ٤٥٨ > ٤٢٩
        await tester.pump();
        expect(find.text('١٣/٢١ · تهيئة'), findsOneWidget);
        await gesture.moveBy(const Offset(-21, 0)); // ٤١٤ > ٣٩٢
        await tester.pump();
        expect(find.text('١٤/٢١ · نسخ'), findsOneWidget);
        await gesture.moveBy(const Offset(-21, 0)); // ٤٤٠ > ٣٩٠
        await tester.pump();
        expect(find.text('١٥/٢١ · مزامنة'), findsOneWidget);
        await gesture.moveBy(const Offset(-21, 0));
        await tester.pump();
        expect(find.text('١٦/٢١ · إعداد'), findsOneWidget);
        await gesture.moveBy(const Offset(-21, 0));
        await tester.pump();
        expect(find.text('١٧/٢١ · تجهيز'), findsOneWidget);
        await gesture.moveBy(const Offset(-21, 0));
        await tester.pump();
        expect(find.text('١٨/٢١ · فتح'), findsOneWidget);
        await gesture.moveBy(const Offset(-21, 0));
        await tester.pump();
        expect(find.text('١٩/٢١ · تهيئة'), findsOneWidget);
        await gesture.moveBy(const Offset(-21, 0));
        await tester.pump();
        expect(find.text('٢٠/٢١ · بداية'), findsOneWidget);
        await gesture.moveBy(const Offset(-21, 0));
        await tester.pump();
        expect(find.text('٢١/٢١ · انطلاق'), findsOneWidget);
        final Text preview = tester.widget<Text>(
          find.byKey(const ValueKey<String>('undo-swipe21-preview-text-v68')),
        );
        expect(
          preview.data,
          'التراجع ٢١ خطوات: حفظ، تصدير، أرشفة، ضغط، تسمية، حذف، '
          'نقل، إنشاء، إعدادات، حرارة، فتح، بدء، تهيئة، نسخ، مزامنة، إعداد، تجهيز، فتح، تهيئة، بداية، انطلاق',
        );
        expect(preview.maxLines, lessThanOrEqualTo(3));
        expect(
          find.byKey(const ValueKey<String>('undo-swipe21-mini-dots-v68')),
          findsOneWidget,
        );
        final Row dots = tester.widget<Row>(
          find.byKey(const ValueKey<String>('undo-swipe21-mini-dots-v68')),
        );
        // Twenty-one seed dots (+ twenty gaps between them).
        expect(dots.children, hasLength(41));
        expect(tester.takeException(), isNull);
        await gesture.up();
        await tester.pump();
        // Commits exactly the previewed count.
        expect(undoSteps, <int>[21]);
        expect(find.text('٠/٢١ · جاهز'), findsOneWidget);
      },
    );

    testWidgets('semantics names the stage: المرحلة X من ٢١', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview21V68(
            entries: entries(),
            onUndoSteps: (_) {},
            onRedoSteps: (_) {},
          ),
          width: 500,
        ),
      );
      expect(
        find.bySemanticsLabel(RegExp('المرحلة ٠ من ٢١: جاهز')),
        findsWidgets,
      );
      final Offset start =
          tester.getCenter(
            find.byKey(const ValueKey<String>('undo-swipe-preview21-v68')),
          ) +
          const Offset(220, 0);
      final TestGesture gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(-80, 0)); // stage ٣
      await tester.pump();
      expect(find.text('٣/٢١ · أرشفة'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('المرحلة ٣ من ٢١: أرشفة')),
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
          SukoonUndoSwipePreview21V68(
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
      expect(find.text('٠/٢١ · جاهز'), findsOneWidget);
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview21-v68')),
      );
      TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-21, 0)); // at threshold: cancels
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(undoSteps, isEmpty);
      expect(find.text('٠/٢١ · جاهز'), findsOneWidget);

      gesture = await tester.startGesture(center + const Offset(220, 0));
      await gesture.moveBy(const Offset(-460, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوتين: نقل، إنشاء'), findsOneWidget);
      expect(find.text('٢/٢١ · إنشاء'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[2]);
    });

    testWidgets('redo is the reverse swipe, up to twenty-one, counter named', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> redoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview21V68(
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
      expect(find.text('٠/٢١ · جاهز'), findsOneWidget);
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview21-v68')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(220, 0),
      );
      await gesture.moveBy(const Offset(80, 0)); // stage ٣ redo
      await tester.pump();
      expect(find.textContaining('الإعادة ٣ خطوات'), findsOneWidget);
      expect(find.text('٣/٢١ · أرشفة'), findsOneWidget);
      await gesture.moveBy(const Offset(390, 0)); // ٤٧٠ > ٤٤١
      await tester.pump();
      expect(find.textContaining('الإعادة ٢١ خطوات'), findsOneWidget);
      expect(find.text('٢١/٢١ · انطلاق'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(redoSteps, <int>[21]);
      expect(find.text('٠/٢١ · جاهز'), findsOneWidget);
    });

    testWidgets('LTR mirrors; keyboard commits one step each way', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview21V68(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
          width: 500,
          rtl: false,
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview21-v68')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(100, 0),
      );
      await gesture.moveBy(const Offset(40, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
      expect(find.text('١/٢١ · حفظ'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[1]);

      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe-preview21-v68')),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(undoSteps, <int>[1, 1]);

      final List<int> rtlUndo = <int>[];
      final List<int> rtlRedo = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview21V68(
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
        find.byKey(const ValueKey<String>('undo-swipe-preview21-v68')),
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
              find.byKey(const ValueKey<String>('undo-swipe21-undo-v68')),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe21-undo-v68')),
      );
      await tester.pump();
      expect(rtlUndo, <int>[1, 1]);
    });
  });

  group('SukoonControlAuditV68', () {
    test('version stamp and audit clears the ≤٥/٣٠ gate', () {
      expect(sukoonControlsV68Version, '68.0.0');
      expect(SukoonControlAuditV68.controlNames, hasLength(4));
      expect(SukoonControlAuditV68.check().passed, isTrue);
      expect(SukoonControlAuditV68.check().totalPoints, lessThanOrEqualTo(5));
      expect(
        SukoonControlAuditV68.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isTrue,
      );
      expect(
        SukoonControlAuditV68.passes(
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
