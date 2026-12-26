import 'dart:convert' show jsonDecode;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
// Public export on purpose: the sheets open through the fork's
// showModalBottomSheet, which needs the fork MaterialApp's
// localizations — exactly how the demo screens host these controls.
import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v63 controls gen 24 — pure fourteen-room transition
// (٧+٧ rows, all / some / none, pending, done, midnight wrap),
// thirteen-file bundle (README + CHANGELOG + CONTRIBUTING +
// SECURITY + CODE_OF_CONDUCT + SUPPORT + GOVERNANCE +
// FUNDING.yml + CITATION.cff + AUTHORS.md commented templates
// + CSV + report + manifest, fingerprints cover AUTHORS.md,
// verify catches tamper/missing, no invented authors/emails),
// per (room, slot, weekday, season, weather, time bucket,
// presence, lighting, activity) learner + learned merge
// (≥٦٠٠‰ same nonuple decides, activity isolation — rest never
// inherits cooking), fourteen-room island widget, bundle sheet,
// merge sheet, undo ١–١٦ compact stages with counter + mini
// dots, audit.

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

/// Fourteen rooms, all inside their ramps at ٧:٤٥ (minute ٤٦٥);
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
/// that nonuple,
/// nothing anywhere else.
SukoonMergeLearnerV63 _taughtLearner() {
  final SukoonMergeLearnerV63 learner = SukoonMergeLearnerV63();
  for (int i = 0; i < 3; i++) {
    learner.recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      weekday: DateTime.saturday,
      season: SukoonSeasonV63.summer,
      weather: SukoonWeatherV63.heat,
      timeBucket: SukoonTimeBucketV63.morning,
      presence: SukoonPresenceV63.guests,
      lighting: SukoonLightingV63.daylight,
      activity: SukoonActivityV63.cooking,
      resolution: SukoonConflictResolutionV56.useSource,
    );
  }
  return learner;
}

SukoonExportBundleAuthorsV63 _bundle() => sukoonCompareBundleAuthorsV63(
  title: 'مقارنة الاستهلاك',
  periods: _periods(),
  rangeStart: 20,
  rangeEnd: 80,
  unit: 'واط',
);

void main() {
  group('sukoonFourteenRoomTransitionV63 pure', () {
    test('balanced row sizes: ١٤ is exactly ٧+٧', () {
      expect(sukoonFourteenRoomRowSizesV63(14), <int>[7, 7]);
      expect(sukoonFourteenRoomRowSizesV63(13), <int>[7, 6]);
      expect(sukoonFourteenRoomRowSizesV63(12), <int>[6, 6]);
      expect(sukoonFourteenRoomRowSizesV63(11), <int>[6, 5]);
      expect(sukoonFourteenRoomRowSizesV63(10), <int>[5, 5]);
      expect(sukoonFourteenRoomRowSizesV63(9), <int>[5, 4]);
      expect(sukoonFourteenRoomRowSizesV63(8), <int>[4, 4]);
      expect(sukoonFourteenRoomRowSizesV63(7), <int>[7]);
      expect(sukoonFourteenRoomRowSizesV63(6), <int>[6]);
      expect(sukoonFourteenRoomRowSizesV63(5), <int>[5]);
      expect(sukoonFourteenRoomRowSizesV63(3), <int>[3]);
      expect(sukoonFourteenRoomRowSizesV63(1), <int>[1]);
      expect(sukoonFourteenRoomRowSizesV63(0), isEmpty);
      expect(sukoonFourteenRoomRowSizesV63(14), <int>[7, 7]);
      expect(sukoonFourteenRoomRowSizesV63(21), <int>[7, 7, 7]);
    });

    test('all fourteen transitioning together at ٧:٤٥, rows ٧+٧', () {
      final SukoonFourteenRoomTransitionV63 r = sukoonFourteenRoomTransitionV63(
        rooms: _rooms(),
        nowMinute: 465,
      );
      expect(r.states, hasLength(14));
      expect(r.rowSizes, <int>[7, 7]);
      expect(r.rows, hasLength(2));
      expect(r.rows[0], hasLength(7));
      expect(r.rows[1], hasLength(7));
      expect(r.rows[0].first.room.name, 'المعيشة');
      expect(r.rows[0].last.room.name, 'المخزن');
      expect(r.rows[1].first.room.name, 'الشرفة');
      expect(r.rows[1].last.room.name, 'الرياضة');
      expect(r.transitioningCount, 14);
      expect(r.allTogether, isTrue);
      expect(r.anyTransitioning, isTrue);
      expect(r.summary, 'الغرف الأربع عشرة تنتقل الآن معًا');
      expect(r.summaryAr, r.summary);
      expect(
        sukoonFourteenRoomSummaryV63(rooms: _rooms(), nowMinute: 465),
        'الغرف الأربع عشرة تنتقل الآن معًا',
      );
      // المعيشة: ٤٥/٦٠ through ٢٠→٢٤ = ٢٣٫٠°.
      expect(r.states[0].progress, closeTo(0.75, 1e-9));
      expect(r.states[0].currentTemp, closeTo(23, 1e-9));
      expect(r.states[0].line, 'المعيشة: صباح ← عمل · ٢٣٫٠°');
      expect(r.averageProgress, greaterThan(0));
      expect(r.finishingSoonest, isNotNull);
    });

    test('some transitioning names them; pending and done honest', () {
      final SukoonFourteenRoomTransitionV63 early =
          sukoonFourteenRoomTransitionV63(rooms: _rooms(), nowMinute: 300);
      expect(early.transitioningCount, 0);
      expect(early.allTogether, isFalse);
      expect(early.summary, contains('لا انتقال الآن'));
      expect(early.summary, contains('المطبخ'));

      final SukoonFourteenRoomTransitionV63 late =
          sukoonFourteenRoomTransitionV63(rooms: _rooms(), nowMinute: 900);
      expect(late.transitioningCount, 0);
      expect(late.summary, 'اكتمل انتقال كل الغرف');
      expect(late.averageProgress, 1);

      final SukoonFourteenRoomTransitionV63 some =
          sukoonFourteenRoomTransitionV63(rooms: _rooms(), nowMinute: 445);
      expect(some.anyTransitioning, isTrue);
      expect(some.allTogether, isFalse);
      expect(some.summary, contains('تنتقل'));
      expect(some.summary, contains('من ١٤ غرف الآن'));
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
      final SukoonFourteenRoomTransitionV63 r = sukoonFourteenRoomTransitionV63(
        rooms: night,
        nowMinute: 15,
      );
      expect(r.states[0].inTransition, isTrue);
      expect(r.states[0].progress, closeTo(0.75, 1e-9));
      expect(r.states[1].isPending, isTrue);
      final SukoonFourteenRoomTransitionV63 after =
          sukoonFourteenRoomTransitionV63(rooms: night, nowMinute: 90);
      expect(after.states[1].isDone, isTrue);
      expect(after.states[1].inTransition, isFalse);

      final SukoonFourteenRoomTransitionV63 empty =
          sukoonFourteenRoomTransitionV63(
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

  group('SukoonFourteenRoomLiveIslandV63 widget', () {
    testWidgets('fourteen cells balanced ٧+٧ ≥٤٨px; tap names room in full', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> taps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonFourteenRoomLiveIslandV63(
            rooms: _rooms(),
            nowMinute: 465,
            onRoomTap: taps.add,
          ),
          width: 390,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('الغرف الأربع عشرة تنتقل الآن معًا'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('fourteen-room-cells-row-v63-0')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('fourteen-room-cells-row-v63-1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('fourteen-room-cells-row-v63-2')),
        findsNothing,
      );
      for (int i = 0; i < 14; i++) {
        final Finder cell = find.byKey(
          ValueKey<String>('fourteen-room-cell-v63-$i'),
        );
        expect(cell, findsOneWidget);
        final Size size = tester.getSize(cell);
        expect(size.height, greaterThanOrEqualTo(48), reason: 'cell $i height');
        expect(size.width, greaterThanOrEqualTo(48), reason: 'cell $i width');
        expect(
          find.byKey(ValueKey<String>('fourteen-room-progress-v63-$i')),
          findsOneWidget,
        );
      }
      // Balanced ٧+٧: cells ٠–٦ share a top, cells ٧–١٣ below them.
      double topOf(int i) => tester
          .getTopLeft(find.byKey(ValueKey<String>('fourteen-room-cell-v63-$i')))
          .dy;
      double widthOf(int i) => tester
          .getSize(find.byKey(ValueKey<String>('fourteen-room-cell-v63-$i')))
          .width;
      expect(topOf(1), topOf(0));
      expect(topOf(6), topOf(0));
      expect(topOf(7), greaterThan(topOf(0)));
      expect(topOf(12), topOf(7));
      expect(topOf(13), topOf(7));
      expect(widthOf(6), closeTo(widthOf(0), 0.5));
      expect(widthOf(12), closeTo(widthOf(0), 0.5));
      expect(widthOf(13), closeTo(widthOf(0), 0.5));
      // Name + temp + percent on the cell; abbreviated long name.
      expect(find.text('٢٣٫٠°'), findsOneWidget);
      expect(find.text('٧٥٪'), findsOneWidget);
      expect(find.text('الض…'), findsOneWidget);
      expect(find.textContaining('المحددة: المعيشة'), findsOneWidget);
      final Size island = tester.getSize(
        find.byKey(const ValueKey<String>('fourteen-room-island-v63')),
      );
      expect(island.width, closeTo(390 * 0.92, 0.5));

      await tester.tap(
        find.byKey(const ValueKey<String>('fourteen-room-cell-v63-5')),
      );
      await tester.pump();
      expect(taps, <int>[5]);
      expect(
        find.textContaining('المحددة: غرفة الضيوف الكبيرة'),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('fourteen-room-cell-v63-7')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7]);
      expect(find.textContaining('المحددة: الشرفة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('fourteen-room-cell-v63-9')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9]);
      expect(find.textContaining('المحددة: الحديقة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('fourteen-room-cell-v63-10')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10]);
      expect(find.textContaining('المحددة: المكتبة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('fourteen-room-cell-v63-11')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10, 11]);
      expect(find.textContaining('المحددة: الدراسة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('fourteen-room-cell-v63-12')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10, 11, 12]);
      expect(find.textContaining('المحددة: الملابس'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('fourteen-room-cell-v63-13')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10, 11, 12, 13]);
      expect(find.textContaining('المحددة: الرياضة'), findsOneWidget);
      // Keyboard: Enter re-activates the focused cell.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10, 11, 12, 13, 13]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dark + pending rooms render without overflow at ٣٩٠', (
      WidgetTester tester,
    ) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonFourteenRoomLiveIslandV63(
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
        find.byKey(const ValueKey<String>('fourteen-room-island-v63')),
      );
      expect(island.width, lessThanOrEqualTo(390));
    });
  });

  group('sukoonCompareBundleAuthorsV63 pure', () {
    test('thirteen files in order, AUTHORS included, all agreeing', () {
      final SukoonExportBundleAuthorsV63 bundle = _bundle();
      expect(bundle.files, hasLength(13));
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
      expect(bundle.changelog.content, contains('٦٣٫٠٫٠'));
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
      expect(bundle.governance.content, contains('# الحوكمة'));
      expect(bundle.governance.content, contains('وسم سلامة'));
      expect(bundle.governance.content, contains('ليست توقيعًا رقميًا'));

      final Map<String, Object?> manifest = bundle.manifestMap;
      expect(manifest['schema'], 'sukoon.compare-bundle/63');
      expect(manifest['security'], 'SECURITY.md');
      expect(manifest['codeOfConduct'], 'CODE_OF_CONDUCT.md');
      expect(manifest['support'], 'SUPPORT.md');
      expect(manifest['governance'], 'GOVERNANCE.md');
      expect(manifest['funding'], 'FUNDING.yml');
      expect(manifest['citation'], 'CITATION.cff');
      expect(manifest['authors'], 'AUTHORS.md');
      expect(manifest['checksumAlgorithm'], 'fnv1a-32');
      expect(manifest['shareBasisPointsTotal'], 10000);
      expect(manifest['totalInRange'], 6);
      final List<Object?> files = manifest['files']! as List<Object?>;
      expect(files, hasLength(13));
      // Fingerprints cover AUTHORS.md with matching bytes/checksum.
      final Map<dynamic, dynamic> citationEntry = files
          .whereType<Map<dynamic, dynamic>>()
          .firstWhere((Map<dynamic, dynamic> e) => e['name'] == 'AUTHORS.md');
      expect(
        citationEntry['checksum'],
        sukoonBundleChecksumV63(bundle.authors.content),
      );
      expect(
        citationEntry['bytes'],
        sukoonBundleBytesV63(bundle.authors.content),
      );
      expect(sukoonVerifyBundleManifestV63(bundle), isEmpty);
      // Manifest is valid JSON on its own.
      expect(jsonDecode(bundle.manifestJson), isA<Map<dynamic, dynamic>>());
    });

    test('SECURITY.md: integrity-not-signature + reporting, Arabic', () {
      final SukoonExportBundleAuthorsV63 bundle = sukoonCompareBundleAuthorsV63(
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
      expect(sukoonVerifyBundleManifestV63(bundle), isEmpty);

      // Without a contact, reporting goes through the host channel.
      expect(_bundle().security.content, contains('قناة الدعم'));
    });

    test('SUPPORT.md: help + issue reporting + integrity note, Arabic', () {
      final SukoonExportBundleAuthorsV63 bundle = sukoonCompareBundleAuthorsV63(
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
      expect(sukoonVerifyBundleManifestV63(bundle), isEmpty);
      // Without a contact, help goes through the host channel.
      expect(_bundle().support.content, contains('قناة دعم التطبيق'));
      expect(_bundle().support.content, contains('SUPPORT.md'));
    });

    test('GOVERNANCE.md: decision rights + integrity note, Arabic', () {
      final SukoonExportBundleAuthorsV63 bundle = sukoonCompareBundleAuthorsV63(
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
      expect(sukoonVerifyBundleManifestV63(bundle), isEmpty);
      // Without a contact, decisions go through the host channel.
      expect(_bundle().governance.content, contains('قناة التطبيق المضيف'));
      expect(_bundle().governance.content, contains('GOVERNANCE.md'));
    });

    test('FUNDING.yml: commented template, no invented accounts', () {
      final SukoonExportBundleAuthorsV63 bundle = sukoonCompareBundleAuthorsV63(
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
      expect(sukoonVerifyBundleManifestV63(bundle), isEmpty);
      expect(_bundle().funding.content, contains('Sponsor'));
    });

    test('CITATION.cff: commented template, no invented authors/DOI', () {
      final SukoonExportBundleAuthorsV63 bundle = sukoonCompareBundleAuthorsV63(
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
      expect(sukoonVerifyBundleManifestV63(bundle), isEmpty);
    });

    test('AUTHORS.md: Arabic template, commented placeholders only', () {
      final SukoonExportBundleAuthorsV63 bundle = sukoonCompareBundleAuthorsV63(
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
      expect(sukoonVerifyBundleManifestV63(bundle), isEmpty);
    });

    test('verify catches tampered/missing AUTHORS and every doc', () {
      final SukoonExportBundleAuthorsV63 bundle = _bundle();
      SukoonExportBundleAuthorsV63 rebuild(
        List<SukoonBundleFileV56> files, [
        String? manifestJson,
      ]) => SukoonExportBundleAuthorsV63(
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
        'data.csv',
        'report.md',
      ]) {
        final List<SukoonBundleFileV56> tampered = <SukoonBundleFileV56>[
          for (final SukoonBundleFileV56 f in bundle.files)
            f.name == doc ? f.copyWith(content: '${f.content}عبث') : f,
        ];
        expect(
          sukoonVerifyBundleManifestV63(rebuild(tampered)),
          contains('بصمة مختلفة: $doc'),
          reason: 'tampered $doc',
        );
        final List<SukoonBundleFileV56> missing = <SukoonBundleFileV56>[
          for (final SukoonBundleFileV56 f in bundle.files)
            if (f.name != doc) f,
        ];
        expect(
          sukoonVerifyBundleManifestV63(rebuild(missing)),
          contains('ملف مفقود: $doc'),
          reason: 'missing $doc',
        );
      }
      // Missing manifest file itself is reported too.
      expect(
        sukoonVerifyBundleManifestV63(
          rebuild(<SukoonBundleFileV56>[
            for (final SukoonBundleFileV56 f in bundle.files)
              if (f.name != 'manifest.json') f,
          ]),
        ),
        contains('ملف مفقود: manifest.json'),
      );
      // Unreadable manifest never throws.
      expect(
        sukoonVerifyBundleManifestV63(rebuild(bundle.files, 'ليس JSON')),
        <String>['البيان غير قابل للقراءة'],
      );
    });

    test('deterministic; zero range gives zero shares; throws', () {
      expect(_bundle(), _bundle());
      expect(_bundle().manifestJson, _bundle().manifestJson);
      expect(_bundle().security.content, _bundle().security.content);

      final SukoonExportBundleAuthorsV63 empty = sukoonCompareBundleAuthorsV63(
        title: 'فارغة',
        periods: _periods(),
        rangeStart: 200,
        rangeEnd: 300,
        unit: 'واط',
      );
      expect(empty.manifestMap['shareBasisPointsTotal'], 0);
      expect(sukoonVerifyBundleManifestV63(empty), isEmpty);

      expect(
        () => sukoonCompareBundleAuthorsV63(
          title: '  ',
          periods: _periods(),
          rangeStart: 0,
          rangeEnd: 1,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        () => sukoonCompareBundleAuthorsV63(
          title: 'مقارنة',
          periods: _periods(),
          rangeStart: 10,
          rangeEnd: 1,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        SukoonRangeCompareBundleAuthorsV63.sharesBasisPoints(<int>[1, 1, 1]),
        <int>[3334, 3333, 3333],
      );
    });
  });

  group('SukoonRangeCompareBundleAuthorsV63 widget', () {
    testWidgets('sheet previews AUTHORS + verify, exports thirteen files', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<SukoonExportBundleAuthorsV63> exported =
          <SukoonExportBundleAuthorsV63>[];
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleAuthorsV63(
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
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v63')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v63')),
        findsOneWidget,
      );
      expect(find.textContaining('sukoon.compare-bundle/63'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('range-sheet-readme-v63')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-security-v63')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-support-v63')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-governance-v63')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-funding-v63')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-citation-v63')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-authors-v63')),
        findsOneWidget,
      );
      expect(find.textContaining('SECURITY.md'), findsWidgets);
      expect(find.textContaining('ليست توقيعًا رقميًا'), findsWidgets);
      expect(
        find.byKey(const ValueKey<String>('range-sheet-verify-v63')),
        findsOneWidget,
      );
      expect(find.textContaining('التحقق من البيان: سليم'), findsOneWidget);
      expect(
        find.textContaining(
          'README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md + '
          'CODE_OF_CONDUCT.md + SUPPORT.md + GOVERNANCE.md + '
          'FUNDING.yml + CITATION.cff + AUTHORS.md + data.csv + report.md + '
          'manifest.json',
        ),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v63')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-export-v63')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-export-v63')),
      );
      await tester.pump();
      expect(exported, hasLength(1));
      expect(exported.single.files, hasLength(13));
      expect(exported.single.filenames[3], 'SECURITY.md');
      expect(exported.single.filenames[4], 'CODE_OF_CONDUCT.md');
      expect(exported.single.filenames[5], 'SUPPORT.md');
      expect(exported.single.filenames[6], 'GOVERNANCE.md');
      expect(exported.single.filenames[7], 'FUNDING.yml');
      expect(exported.single.filenames[8], 'CITATION.cff');
      expect(exported.single.filenames[9], 'AUTHORS.md');
      expect(exported.single.filenames[10], 'data.csv');
      expect(exported.single.filenames[11], 'report.md');
      expect(exported.single.filenames[12], 'manifest.json');
      expect(exported.single.filenames, hasLength(13));
      expect(sukoonVerifyBundleManifestV63(exported.single), isEmpty);

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v63')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v63')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v63')),
        findsNothing,
      );
      expect(find.text('٢١ – ٨٠ واط'), findsOneWidget);
      expect(
        find.byKey(
          const ValueKey<String>('range-compare-bundle-filenames-v63'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('cancel discards the draft range', (WidgetTester tester) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleAuthorsV63(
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
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v63')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v63')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v63')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v63')),
      );
      await tester.pumpAndSettle();
      expect(find.text('٢٠ – ٨٠ واط'), findsOneWidget);
    });
  });

  group('SukoonMergeLearnerV63 pure', () {
    test('weekday names and wrapping', () {
      expect(sukoonWeekdayNameArV63(DateTime.monday), 'الاثنين');
      expect(sukoonWeekdayNameArV63(DateTime.saturday), 'السبت');
      expect(sukoonWeekdayNameArV63(DateTime.sunday), 'الأحد');
      expect(sukoonNormalizeWeekdayV63(8), 1);
      expect(sukoonNormalizeWeekdayV63(0), 7);
      expect(sukoonWeekdayNamesArV63, hasLength(7));
    });

    test('separate confidence/history per (room, slot, day, season, weather, time, presence, lighting)', () {
      final SukoonMergeLearnerV63 learner = _taughtLearner();
      // The taught nonuple: النوم + صباحًا ٧:٠٠ + السبت + صيف + حر + صباح + ضيوف.
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        3,
      );
      expect(
        learner
            .useSourceCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        3,
      );
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        1000,
      );
      expect(
        learner
            .preferredResolutionForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        SukoonConflictResolutionV56.useSource,
      );
      // Isolation: other day, other slot, other room — all empty.
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              7,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        0,
        reason: 'Sunday never inherits Saturday',
      );
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              5,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        0,
      );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'مساءً',
              1170,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        0,
        reason: 'another slot same day',
      );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              480,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        0,
        reason: 'same label, another minute',
      );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'المعيشة',
              'صباحًا',
              420,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        0,
        reason: 'another room',
      );
      expect(
        learner
            .preferredResolutionForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              7,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        isNull,
      );
      // Season isolation: winter never inherits summer.
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV63.winter,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        0,
        reason: 'another season same room+slot+day',
      );
      expect(sukoonSeasonForMonthV63(1), SukoonSeasonV63.winter);
      expect(sukoonSeasonForMonthV63(7), SukoonSeasonV63.summer);
      expect(sukoonSeasonNameArV63(SukoonSeasonV63.autumn), 'الخريف');
      expect(sukoonWeatherNameArV63(SukoonWeatherV63.clear), 'صافٍ');
      expect(sukoonWeatherNameArV63(SukoonWeatherV63.cloudy), 'غائم');
      expect(sukoonWeatherNameArV63(SukoonWeatherV63.rain), 'ممطر');
      expect(sukoonWeatherNameArV63(SukoonWeatherV63.heat), 'حار');
      expect(sukoonWeatherNameArV63(SukoonWeatherV63.cold), 'بارد');
      // Weather isolation: rain never inherits heat, same nonuple
      // otherwise (room + slot + day + season identical).
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.rain,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        0,
        reason: 'another weather same room+slot+day+season',
      );
      expect(
        learner.historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV63.summer,
          SukoonWeatherV63.rain,
          SukoonTimeBucketV63.morning,
          SukoonPresenceV63.guests,
          SukoonLightingV63.daylight,
          SukoonActivityV63.cooking,
        ),
        isEmpty,
      );
      expect(
        learner
            .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.rain,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        contains('بطقس ممطر'),
      );
      // Time-bucket isolation: the same nonuple decided in the
      // evening bucket never inherits the morning bucket.
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.evening,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        0,
        reason: 'another time bucket same room+slot+day+season+weather',
      );
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.night,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        0,
      );
      expect(
        learner.historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV63.summer,
          SukoonWeatherV63.heat,
          SukoonTimeBucketV63.evening,
          SukoonPresenceV63.guests,
          SukoonLightingV63.daylight,
          SukoonActivityV63.cooking,
        ),
        isEmpty,
      );
      expect(
        learner
            .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.evening,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        contains('المساء'),
      );
      expect(sukoonTimeBucketNameArV63(SukoonTimeBucketV63.dawn), 'الفجر');
      expect(sukoonTimeBucketNameArV63(SukoonTimeBucketV63.morning), 'الصباح');
      expect(sukoonTimeBucketNameArV63(SukoonTimeBucketV63.noon), 'الظهيرة');
      expect(sukoonTimeBucketNameArV63(SukoonTimeBucketV63.afternoon), 'العصر');
      expect(sukoonTimeBucketNameArV63(SukoonTimeBucketV63.evening), 'المساء');
      expect(sukoonTimeBucketNameArV63(SukoonTimeBucketV63.night), 'الليل');
      expect(sukoonTimeBucketForMinuteV63(420), SukoonTimeBucketV63.morning);
      expect(sukoonTimeBucketForMinuteV63(1140), SukoonTimeBucketV63.evening);
      expect(sukoonTimeBucketForMinuteV63(1380), SukoonTimeBucketV63.night);
      expect(
        learner.historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV63.summer,
          SukoonWeatherV63.heat,
          SukoonTimeBucketV63.morning,
          SukoonPresenceV63.guests,
          SukoonLightingV63.daylight,
          SukoonActivityV63.cooking,
        ),
        hasLength(3),
      );
      expect(
        learner.historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV63.summer,
          SukoonWeatherV63.heat,
          SukoonTimeBucketV63.morning,
          SukoonPresenceV63.guests,
          SukoonLightingV63.daylight,
          SukoonActivityV63.cooking,
        ),
        isEmpty,
      );
      expect(
        learner.historyForRoomDaySeasonWeatherTimePresenceLightingActivity(
          'النوم',
          6,
          SukoonSeasonV63.summer,
          SukoonWeatherV63.heat,
          SukoonTimeBucketV63.morning,
          SukoonPresenceV63.guests,
          SukoonLightingV63.daylight,
          SukoonActivityV63.cooking,
        ),
        hasLength(3),
      );
      expect(
        learner.historyForRoomDaySeasonWeatherTimePresenceLightingActivity(
          'النوم',
          7,
          SukoonSeasonV63.summer,
          SukoonWeatherV63.heat,
          SukoonTimeBucketV63.morning,
          SukoonPresenceV63.guests,
          SukoonLightingV63.daylight,
          SukoonActivityV63.cooking,
        ),
        isEmpty,
      );
      expect(learner.learnedRooms, <String>['النوم']);
      expect(learner.learnedWeekdaysForRoom('النوم'), <int>[6]);
      expect(
        learner.learnedSlotsForRoomDaySeasonWeatherTimePresenceLightingActivity(
          'النوم',
          6,
          SukoonSeasonV63.summer,
          SukoonWeatherV63.heat,
          SukoonTimeBucketV63.morning,
          SukoonPresenceV63.guests,
          SukoonLightingV63.daylight,
          SukoonActivityV63.cooking,
        ),
        <String>['صباحًا@420'],
      );
      expect(
        learner.learnedSlotsForRoomDaySeasonWeatherTimePresenceLightingActivity(
          'النوم',
          7,
          SukoonSeasonV63.summer,
          SukoonWeatherV63.heat,
          SukoonTimeBucketV63.morning,
          SukoonPresenceV63.guests,
          SukoonLightingV63.daylight,
          SukoonActivityV63.cooking,
        ),
        isEmpty,
      );
      expect(learner.totalChoices, 3);
      expect(learner.history.first.weekdayName, 'السبت');
      expect(learner.history.first.line, contains('يوم السبت'));
      expect(learner.history.first.line, contains('الصيف'));
      expect(learner.history.first.line, contains('طقس حار'));
      expect(learner.history.first.weather, SukoonWeatherV63.heat);
      expect(learner.history.first.weatherName, 'حار');
      expect(learner.history.first.timeBucket, SukoonTimeBucketV63.morning);
      expect(learner.history.first.timeBucketName, 'الصباح');
      expect(learner.history.first.line, contains('الصباح'));
      expect(learner.history.first.presence, SukoonPresenceV63.guests);
      expect(learner.history.first.presenceName, 'يوجد ضيوف');
      expect(learner.history.first.lighting, SukoonLightingV63.daylight);
      expect(learner.history.first.lightingName, 'ضوء النهار');
      expect(learner.history.first.activity, SukoonActivityV63.cooking);
      expect(learner.history.first.activityName, 'طبخ');
      expect(learner.history.first.line, contains('إضاءة ضوء النهار'));
      expect(learner.history.first.line, contains('يوجد ضيوف'));
      expect(sukoonPresenceNameArV63(SukoonPresenceV63.home), 'في المنزل');
      expect(sukoonPresenceNameArV63(SukoonPresenceV63.away), 'خارج المنزل');
      expect(sukoonPresenceNameArV63(SukoonPresenceV63.guests), 'يوجد ضيوف');
      expect(sukoonPresenceNameArV63(SukoonPresenceV63.sleeping), 'نوم');
      expect(sukoonPresenceNamesArV63, hasLength(4));
      // Presence isolation: home / away / sleeping never inherit guests.
      for (final SukoonPresenceV63 other in <SukoonPresenceV63>[
        SukoonPresenceV63.home,
        SukoonPresenceV63.away,
        SukoonPresenceV63.sleeping,
      ]) {
        expect(
          learner
              .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV63.summer,
                SukoonWeatherV63.heat,
                SukoonTimeBucketV63.morning,
                other,
                SukoonLightingV63.daylight,
                SukoonActivityV63.cooking,
              ),
          0,
          reason: '$other never inherits guests',
        );
        expect(
          learner
              .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV63.summer,
                SukoonWeatherV63.heat,
                SukoonTimeBucketV63.morning,
                other,
                SukoonLightingV63.daylight,
                SukoonActivityV63.cooking,
              ),
          0,
        );
        expect(
          learner
              .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV63.summer,
                SukoonWeatherV63.heat,
                SukoonTimeBucketV63.morning,
                other,
                SukoonLightingV63.daylight,
                SukoonActivityV63.cooking,
              ),
          isEmpty,
        );
      }
      expect(
        learner.learnedPresencesForRoomDaySeasonWeatherTime(
          'النوم',
          6,
          SukoonSeasonV63.summer,
          SukoonWeatherV63.heat,
          SukoonTimeBucketV63.morning,
        ),
        <SukoonPresenceV63>[SukoonPresenceV63.guests],
      );
      expect(
        learner
            .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.home,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        contains('في المنزل'),
      );

      final String explanation = learner
          .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
            'النوم',
            'صباحًا',
            420,
            6,
            SukoonSeasonV63.summer,
            SukoonWeatherV63.heat,
            SukoonTimeBucketV63.morning,
            SukoonPresenceV63.guests,
            SukoonLightingV63.daylight,
            SukoonActivityV63.cooking,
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
            .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              7,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        contains('لم يتعلّم'),
      );
      expect(
        learner
            .explanationArForRoomDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              7,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        contains('يوم الأحد'),
      );
    });

    test('lighting names; dim/warm/dark/bright never inherit daylight', () {
      expect(sukoonLightingNameArV63(SukoonLightingV63.daylight), 'ضوء النهار');
      expect(sukoonLightingNameArV63(SukoonLightingV63.warm), 'إضاءة دافئة');
      expect(sukoonLightingNameArV63(SukoonLightingV63.dim), 'إضاءة خافتة');
      expect(sukoonLightingNameArV63(SukoonLightingV63.dark), 'مظلم');
      expect(sukoonLightingNameArV63(SukoonLightingV63.bright), 'إضاءة ساطعة');
      expect(sukoonLightingNamesArV63, hasLength(5));
      final SukoonMergeLearnerV63 learner = _taughtLearner();
      for (final SukoonLightingV63 other in <SukoonLightingV63>[
        SukoonLightingV63.warm,
        SukoonLightingV63.dim,
        SukoonLightingV63.dark,
        SukoonLightingV63.bright,
      ]) {
        expect(
          learner
              .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV63.summer,
                SukoonWeatherV63.heat,
                SukoonTimeBucketV63.morning,
                SukoonPresenceV63.guests,
                other,
                SukoonActivityV63.cooking,
              ),
          0,
          reason: '$other never inherits daylight',
        );
        expect(
          learner
              .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV63.summer,
                SukoonWeatherV63.heat,
                SukoonTimeBucketV63.morning,
                SukoonPresenceV63.guests,
                other,
                SukoonActivityV63.cooking,
              ),
          0,
        );
        expect(
          learner
              .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV63.summer,
                SukoonWeatherV63.heat,
                SukoonTimeBucketV63.morning,
                SukoonPresenceV63.guests,
                other,
                SukoonActivityV63.cooking,
              ),
          isEmpty,
        );
      }
      expect(
        learner.learnedLightingsForRoomDaySeasonWeatherTimePresence(
          'النوم',
          6,
          SukoonSeasonV63.summer,
          SukoonWeatherV63.heat,
          SukoonTimeBucketV63.morning,
          SukoonPresenceV63.guests,
        ),
        <SukoonLightingV63>[SukoonLightingV63.daylight],
      );
      // Merge under dim does not apply the daylight learning.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityResultV63
      dim =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV63.summer,
            weather: SukoonWeatherV63.heat,
            timeBucket: SukoonTimeBucketV63.morning,
            presence: SukoonPresenceV63.guests,
            lighting: SukoonLightingV63.dim,
            activity: SukoonActivityV63.cooking,
          );
      expect(dim.learnedCount, 0);
      expect(dim.lighting, SukoonLightingV63.dim);
      expect(dim.summaryAr, contains('إضاءة خافتة'));
      expect(dim.activity, SukoonActivityV63.cooking);
    });

    test('activity names; rest/work/exercise/reading/gaming never inherit cooking', () {
      expect(sukoonActivityNameArV63(SukoonActivityV63.rest), 'راحة');
      expect(sukoonActivityNameArV63(SukoonActivityV63.work), 'عمل');
      expect(sukoonActivityNameArV63(SukoonActivityV63.exercise), 'رياضة');
      expect(sukoonActivityNameArV63(SukoonActivityV63.cooking), 'طبخ');
      expect(sukoonActivityNameArV63(SukoonActivityV63.reading), 'قراءة');
      expect(sukoonActivityNameArV63(SukoonActivityV63.gaming), 'لعب');
      expect(sukoonActivityNamesArV63, hasLength(6));
      final SukoonMergeLearnerV63 learner = _taughtLearner();
      for (final SukoonActivityV63 other in <SukoonActivityV63>[
        SukoonActivityV63.rest,
        SukoonActivityV63.work,
        SukoonActivityV63.exercise,
        SukoonActivityV63.reading,
        SukoonActivityV63.gaming,
      ]) {
        expect(
          learner
              .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV63.summer,
                SukoonWeatherV63.heat,
                SukoonTimeBucketV63.morning,
                SukoonPresenceV63.guests,
                SukoonLightingV63.daylight,
                other,
              ),
          0,
          reason: '$other never inherits cooking',
        );
        expect(
          learner
              .historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV63.summer,
                SukoonWeatherV63.heat,
                SukoonTimeBucketV63.morning,
                SukoonPresenceV63.guests,
                SukoonLightingV63.daylight,
                other,
              ),
          isEmpty,
        );
      }
      expect(
        learner.learnedActivitiesForRoomDaySeasonWeatherTimePresenceLighting(
          'النوم',
          6,
          SukoonSeasonV63.summer,
          SukoonWeatherV63.heat,
          SukoonTimeBucketV63.morning,
          SukoonPresenceV63.guests,
          SukoonLightingV63.daylight,
        ),
        <SukoonActivityV63>[SukoonActivityV63.cooking],
      );
      // Merge under rest does not apply the cooking learning.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityResultV63
      rest =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV63.summer,
            weather: SukoonWeatherV63.heat,
            timeBucket: SukoonTimeBucketV63.morning,
            presence: SukoonPresenceV63.guests,
            lighting: SukoonLightingV63.daylight,
            activity: SukoonActivityV63.rest,
          );
      expect(rest.learnedCount, 0);
      expect(rest.activity, SukoonActivityV63.rest);
      expect(rest.summaryAr, contains('بنشاط راحة'));
    });

    test('a tie in one nonuple teaches nothing there', () {
      final SukoonMergeLearnerV63 learner = SukoonMergeLearnerV63();
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV63.summer,
        weather: SukoonWeatherV63.heat,
        timeBucket: SukoonTimeBucketV63.morning,
        presence: SukoonPresenceV63.guests,
        lighting: SukoonLightingV63.daylight,
        activity: SukoonActivityV63.cooking,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV63.summer,
        weather: SukoonWeatherV63.heat,
        timeBucket: SukoonTimeBucketV63.morning,
        presence: SukoonPresenceV63.guests,
        lighting: SukoonLightingV63.daylight,
        activity: SukoonActivityV63.cooking,
        resolution: SukoonConflictResolutionV56.useSource,
      );
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        500,
      );
      expect(
        learner
            .preferredResolutionForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        isNull,
      );
      expect(
        learner
            .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        contains('تعادل'),
      );
    });

    test('clear nonuple / clear room-day-presence forget only their scope', () {
      final SukoonMergeLearnerV63 learner = _taughtLearner();
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 7,
        season: SukoonSeasonV63.summer,
        weather: SukoonWeatherV63.heat,
        timeBucket: SukoonTimeBucketV63.morning,
        presence: SukoonPresenceV63.guests,
        lighting: SukoonLightingV63.daylight,
        activity: SukoonActivityV63.cooking,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      learner.clearRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
        'النوم',
        'صباحًا',
        420,
        6,
        SukoonSeasonV63.summer,
        SukoonWeatherV63.heat,
        SukoonTimeBucketV63.morning,
        SukoonPresenceV63.guests,
        SukoonLightingV63.daylight,
        SukoonActivityV63.cooking,
      );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        0,
      );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              7,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        1,
      );
      learner.clearRoomDaySeasonWeatherTimePresenceLightingActivity(
        'النوم',
        7,
        SukoonSeasonV63.summer,
        SukoonWeatherV63.heat,
        SukoonTimeBucketV63.morning,
        SukoonPresenceV63.guests,
        SukoonLightingV63.daylight,
        SukoonActivityV63.cooking,
      );
      expect(learner.totalChoices, 0);
      expect(learner.learnedRooms, isEmpty);
    });
  });

  group('sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63 pure', () {
    test('≥٦٠٠‰ in same nonuple decides, reason names all nine', () {
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityResultV63
      r = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63(
        target: _target(),
        source: _source(),
        learner: _taughtLearner(),
        roomName: 'النوم',
        weekday: DateTime.saturday,
        season: SukoonSeasonV63.summer,
        weather: SukoonWeatherV63.heat,
        timeBucket: SukoonTimeBucketV63.morning,
        presence: SukoonPresenceV63.guests,
        lighting: SukoonLightingV63.daylight,
        activity: SukoonActivityV63.cooking,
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
      expect(r.decisions.single.reasonAr, contains('بنشاط طبخ'));
      expect(r.decisions.single.reasonAr, contains('١٠٠٠ بالألف'));
      expect(r.season, SukoonSeasonV63.summer);
      expect(r.weather, SukoonWeatherV63.heat);
      expect(r.weatherName, 'حار');
      expect(r.timeBucket, SukoonTimeBucketV63.morning);
      expect(r.timeBucketName, 'الصباح');
      expect(r.presence, SukoonPresenceV63.guests);
      expect(r.lighting, SukoonLightingV63.daylight);
      expect(r.lightingName, 'ضوء النهار');
      expect(r.activity, SukoonActivityV63.cooking);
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
      expect(r.summaryAr, contains('بنشاط طبخ'));
    });

    test('another presence, time bucket, weather, season, day, slot or room never decides', () {
      // Same room+slot, Sunday: Saturday's learning must not leak.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityResultV63
      sunday =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.sunday,
            season: SukoonSeasonV63.summer,
            weather: SukoonWeatherV63.heat,
            timeBucket: SukoonTimeBucketV63.morning,
            presence: SukoonPresenceV63.guests,
            lighting: SukoonLightingV63.daylight,
            activity: SukoonActivityV63.cooking,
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
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityResultV63
      rainy =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV63.summer,
            weather: SukoonWeatherV63.rain,
            timeBucket: SukoonTimeBucketV63.morning,
            presence: SukoonPresenceV63.guests,
            lighting: SukoonLightingV63.daylight,
            activity: SukoonActivityV63.cooking,
          );
      expect(rainy.learnedCount, 0);
      expect(
        rainy.decisions.single.rule,
        isNot(SukoonMergeAutoRuleV56.learnedPreference),
      );
      // Same nonuple but winter season: also isolated.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityResultV63
      winter =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV63.winter,
            weather: SukoonWeatherV63.heat,
            timeBucket: SukoonTimeBucketV63.morning,
            presence: SukoonPresenceV63.guests,
            lighting: SukoonLightingV63.daylight,
            activity: SukoonActivityV63.cooking,
          );
      expect(winter.learnedCount, 0);

      // Same nonuple but evening time bucket: morning learning
      // must not leak across time buckets.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityResultV63
      evening =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV63.summer,
            weather: SukoonWeatherV63.heat,
            timeBucket: SukoonTimeBucketV63.evening,
            presence: SukoonPresenceV63.guests,
            lighting: SukoonLightingV63.daylight,
            activity: SukoonActivityV63.cooking,
          );
      expect(evening.learnedCount, 0);
      expect(
        evening.decisions.single.rule,
        isNot(SukoonMergeAutoRuleV56.learnedPreference),
      );
      expect(evening.timeBucket, SukoonTimeBucketV63.evening);
      expect(evening.timeBucketName, 'المساء');

      // Same everything but home presence: guests learning must
      // not leak — home never inherits guests (and vice versa).
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityResultV63
      home =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV63.summer,
            weather: SukoonWeatherV63.heat,
            timeBucket: SukoonTimeBucketV63.morning,
            presence: SukoonPresenceV63.home,
            lighting: SukoonLightingV63.daylight,
            activity: SukoonActivityV63.cooking,
          );
      expect(home.learnedCount, 0);
      expect(
        home.decisions.single.rule,
        isNot(SukoonMergeAutoRuleV56.learnedPreference),
      );
      expect(home.presence, SukoonPresenceV63.home);
      expect(home.presenceName, 'في المنزل');

      // Same day+slot, another room.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityResultV63
      otherRoom =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'المعيشة',
            weekday: DateTime.saturday,
            season: SukoonSeasonV63.summer,
            weather: SukoonWeatherV63.heat,
            timeBucket: SukoonTimeBucketV63.morning,
            presence: SukoonPresenceV63.guests,
            lighting: SukoonLightingV63.daylight,
            activity: SukoonActivityV63.cooking,
          );
      expect(otherRoom.learnedCount, 0);

      // Same room+day, taught on a different slot.
      final SukoonMergeLearnerV63 otherSlot = SukoonMergeLearnerV63();
      for (int i = 0; i < 3; i++) {
        otherSlot.recordManualChoice(
          roomName: 'النوم',
          label: 'مساءً',
          minute: 1170,
          weekday: DateTime.saturday,
          season: SukoonSeasonV63.summer,
          weather: SukoonWeatherV63.heat,
          timeBucket: SukoonTimeBucketV63.morning,
          presence: SukoonPresenceV63.guests,
          lighting: SukoonLightingV63.daylight,
          activity: SukoonActivityV63.cooking,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityResultV63
      r = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63(
        target: _target(),
        source: _source(),
        learner: otherSlot,
        roomName: 'النوم',
        weekday: DateTime.saturday,
        season: SukoonSeasonV63.summer,
        weather: SukoonWeatherV63.heat,
        timeBucket: SukoonTimeBucketV63.morning,
        presence: SukoonPresenceV63.guests,
        lighting: SukoonLightingV63.daylight,
        activity: SukoonActivityV63.cooking,
      );
      expect(r.learnedCount, 0);
    });

    test('below ٦٠٠‰ in that nonuple the suggestion is not applied', () {
      final SukoonMergeLearnerV63 learner = SukoonMergeLearnerV63();
      // ٢ keep vs ٣ use on Saturday = ٦٠٠‰ exactly → decides.
      // ٢ keep vs ٢ use... build ٥٠٠‰ tie and ٥٧١‰ (٤/٧) cases.
      for (int i = 0; i < 4; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV63.summer,
          weather: SukoonWeatherV63.heat,
          timeBucket: SukoonTimeBucketV63.morning,
          presence: SukoonPresenceV63.guests,
          lighting: SukoonLightingV63.daylight,
          activity: SukoonActivityV63.cooking,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      for (int i = 0; i < 3; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV63.summer,
          weather: SukoonWeatherV63.heat,
          timeBucket: SukoonTimeBucketV63.morning,
          presence: SukoonPresenceV63.guests,
          lighting: SukoonLightingV63.daylight,
          activity: SukoonActivityV63.cooking,
          resolution: SukoonConflictResolutionV56.useSource,
        );
      }
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        571,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityResultV63
      below =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: 6,
            season: SukoonSeasonV63.summer,
            weather: SukoonWeatherV63.heat,
            timeBucket: SukoonTimeBucketV63.morning,
            presence: SukoonPresenceV63.guests,
            lighting: SukoonLightingV63.daylight,
            activity: SukoonActivityV63.cooking,
          );
      expect(below.learnedCount, 0);

      // One more keep: ٥/٨ = ٦٢٥‰ ≥ ٦٠٠ → learned decides (keep).
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV63.summer,
        weather: SukoonWeatherV63.heat,
        timeBucket: SukoonTimeBucketV63.morning,
        presence: SukoonPresenceV63.guests,
        lighting: SukoonLightingV63.daylight,
        activity: SukoonActivityV63.cooking,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityResultV63
      above =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: 6,
            season: SukoonSeasonV63.summer,
            weather: SukoonWeatherV63.heat,
            timeBucket: SukoonTimeBucketV63.morning,
            presence: SukoonPresenceV63.guests,
            lighting: SukoonLightingV63.daylight,
            activity: SukoonActivityV63.cooking,
          );
      expect(above.learnedCount, 1);
      expect(above.result.changedCount, 0);
      expect(above.merged.first.enabled, isFalse);
      expect(above.decisions.single.reasonAr, contains('٦٢٥ بالألف'));
    });

    test('exactly ٦٠٠‰ (٣/٥) in same nonuple decides; ٥٠٠‰ does not', () {
      final SukoonMergeLearnerV63 learner = SukoonMergeLearnerV63();
      for (int i = 0; i < 3; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV63.summer,
          weather: SukoonWeatherV63.heat,
          timeBucket: SukoonTimeBucketV63.morning,
          presence: SukoonPresenceV63.guests,
          lighting: SukoonLightingV63.daylight,
          activity: SukoonActivityV63.cooking,
          resolution: SukoonConflictResolutionV56.useSource,
        );
      }
      for (int i = 0; i < 2; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV63.summer,
          weather: SukoonWeatherV63.heat,
          timeBucket: SukoonTimeBucketV63.morning,
          presence: SukoonPresenceV63.guests,
          lighting: SukoonLightingV63.daylight,
          activity: SukoonActivityV63.cooking,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        600,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityResultV63
      at =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: 6,
            season: SukoonSeasonV63.summer,
            weather: SukoonWeatherV63.heat,
            timeBucket: SukoonTimeBucketV63.morning,
            presence: SukoonPresenceV63.guests,
            lighting: SukoonLightingV63.daylight,
            activity: SukoonActivityV63.cooking,
          );
      expect(at.learnedCount, 1);
      expect(at.decisions.single.reasonAr, contains('٦٠٠ بالألف'));
      expect(at.decisions.single.reasonAr, contains('يوجد ضيوف'));
    });

    test('explicit manual resolution always beats the learner', () {
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityResultV63
      r = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63(
        target: _target(),
        source: _source(),
        learner: _taughtLearner(),
        roomName: 'النوم',
        weekday: DateTime.saturday,
        season: SukoonSeasonV63.summer,
        weather: SukoonWeatherV63.heat,
        timeBucket: SukoonTimeBucketV63.morning,
        presence: SukoonPresenceV63.guests,
        lighting: SukoonLightingV63.daylight,
        activity: SukoonActivityV63.cooking,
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

  group('SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63 widget', () {
    testWidgets('sheet reason names all nine; override teaches nonuple', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SukoonMergeLearnerV63 learner = _taughtLearner();
      final List<
        SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityResultV63
      >
      applied =
          <
            SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityResultV63
          >[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV63.summer,
            weather: SukoonWeatherV63.heat,
            timeBucket: SukoonTimeBucketV63.morning,
            presence: SukoonPresenceV63.guests,
            lighting: SukoonLightingV63.daylight,
            activity: SukoonActivityV63.cooking,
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
        find.byKey(const ValueKey<String>('merge-learn-day-open-v63')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('merge-learn-day-sheet-v63')),
        findsOneWidget,
      );
      expect(find.textContaining('تعلّم في غرفة «النوم»'), findsWidgets);
      expect(find.textContaining('خانة «صباحًا ٧:٠٠»'), findsWidgets);
      expect(find.textContaining('يوم السبت'), findsWidgets);
      expect(
        tester
            .getSize(
              find.byKey(
                const ValueKey<String>('merge-learn-day-chip-v63-0-keep'),
              ),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-chip-v63-0-keep')),
      );
      await tester.pump();
      // Nothing is learned until confirm.
      expect(
        learner
            .keepTargetCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        0,
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v63')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v63')),
      );
      await tester.pumpAndSettle();
      expect(applied, hasLength(1));
      expect(applied.single.roomName, 'النوم');
      expect(applied.single.weekday, DateTime.saturday);
      expect(applied.single.weather, SukoonWeatherV63.heat);
      expect(applied.single.timeBucket, SukoonTimeBucketV63.morning);
      expect(applied.single.presence, SukoonPresenceV63.guests);
      expect(applied.single.manualCount, 1);
      expect(applied.single.result.changedCount, 0);
      // Recorded into (النوم، صباحًا، السبت) only — not Sunday.
      expect(
        learner
            .keepTargetCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        1,
      );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'صباحًا',
              420,
              7,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        0,
      );
      expect(
        learner
            .totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivity(
              'النوم',
              'مساءً',
              1170,
              6,
              SukoonSeasonV63.summer,
              SukoonWeatherV63.heat,
              SukoonTimeBucketV63.morning,
              SukoonPresenceV63.guests,
              SukoonLightingV63.daylight,
              SukoonActivityV63.cooking,
            ),
        0,
      );
      expect(learner.totalChoices, 4);
    });

    testWidgets('cancel teaches nothing; defaults never teach', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SukoonMergeLearnerV63 learner = _taughtLearner();
      final List<
        SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityResultV63
      >
      applied =
          <
            SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityResultV63
          >[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV63.summer,
            weather: SukoonWeatherV63.heat,
            timeBucket: SukoonTimeBucketV63.morning,
            presence: SukoonPresenceV63.guests,
            lighting: SukoonLightingV63.daylight,
            activity: SukoonActivityV63.cooking,
            onApply: applied.add,
          ),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-open-v63')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-chip-v63-0-keep')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-cancel-v63')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-cancel-v63')),
      );
      await tester.pumpAndSettle();
      expect(applied, isEmpty);
      expect(learner.totalChoices, 3);

      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-open-v63')),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v63')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v63')),
      );
      await tester.pumpAndSettle();
      expect(applied, hasLength(1));
      expect(applied.single.learnedCount, 1);
      expect(learner.totalChoices, 3);
    });

    testWidgets('Sunday / home surface does not inherit Saturday guests', (
      WidgetTester tester,
    ) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.sunday,
            season: SukoonSeasonV63.summer,
            weather: SukoonWeatherV63.heat,
            timeBucket: SukoonTimeBucketV63.morning,
            presence: SukoonPresenceV63.guests,
            lighting: SukoonLightingV63.daylight,
            activity: SukoonActivityV63.cooking,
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
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV63.summer,
            weather: SukoonWeatherV63.heat,
            timeBucket: SukoonTimeBucketV63.evening,
            presence: SukoonPresenceV63.guests,
            lighting: SukoonLightingV63.daylight,
            activity: SukoonActivityV63.cooking,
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
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityV63(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV63.summer,
            weather: SukoonWeatherV63.heat,
            timeBucket: SukoonTimeBucketV63.morning,
            presence: SukoonPresenceV63.home,
            lighting: SukoonLightingV63.daylight,
            activity: SukoonActivityV63.cooking,
            onApply: (_) {},
          ),
        ),
      );
      expect(find.textContaining('في المنزل'), findsWidgets);
      expect(find.textContaining('سيحسم التعلّم ٠'), findsOneWidget);
    });
  });

  group('SukoonUndoSwipePreview16V63 widget', () {
    List<SukoonUndoEntryV49> entries() => const <SukoonUndoEntryV49>[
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

    test('compact thresholds 26…416, counter names, preview steps', () {
      expect(SukoonUndoSwipePreview16V63.commitThreshold, 26);
      expect(SukoonUndoSwipePreview16V63.stageThresholds, hasLength(16));
      expect(SukoonUndoSwipePreview16V63.stageThresholds.first, 26);
      expect(SukoonUndoSwipePreview16V63.stageThresholds.last, 416);
      expect(sukoonUndoStageThresholdsV63, <double>[
        26,
        52,
        78,
        104,
        130,
        156,
        182,
        208,
        234,
        260,
        286,
        312,
        338,
        364,
        390,
        416,
      ]);
      expect(SukoonUndoSwipePreview16V63.maxOffsetPx, lessThan(21));
      expect(sukoonUndoPreviewStepsV63(absDx: 0, available: 16), 1);
      expect(sukoonUndoPreviewStepsV63(absDx: 26, available: 16), 1);
      expect(sukoonUndoPreviewStepsV63(absDx: 27, available: 16), 1);
      expect(sukoonUndoPreviewStepsV63(absDx: 53, available: 16), 2);
      expect(sukoonUndoPreviewStepsV63(absDx: 365, available: 16), 14);
      expect(sukoonUndoPreviewStepsV63(absDx: 391, available: 16), 15);
      expect(sukoonUndoPreviewStepsV63(absDx: 417, available: 16), 16);
      expect(sukoonUndoPreviewStepsV63(absDx: 900, available: 16), 16);
      expect(sukoonUndoPreviewStepsV63(absDx: 900, available: 3), 3);
      expect(sukoonUndoPreviewStepsV63(absDx: 900, available: 0), 0);
      expect(sukoonUndoCounterTextV63(stage: 0), '٠/١٦ · جاهز');
      expect(
        sukoonUndoCounterTextV63(stage: 3, actionLabel: 'حذف ٣ ملفات'),
        '٣/١٦ · حذف',
      );
      expect(sukoonUndoCounterTextV63(stage: 13), '١٣/١٦ · الثالثة عشرة');
      expect(sukoonUndoCounterTextV63(stage: 14), '١٤/١٦ · الرابعة عشرة');
      expect(sukoonUndoCounterTextV63(stage: 15), '١٥/١٦ · الخامسة عشرة');
      expect(sukoonUndoCounterTextV63(stage: 16), '١٦/١٦ · السادسة عشرة');
      expect(sukoonUndoCounterTextV63(stage: 99), '١٦/١٦ · السادسة عشرة');
      expect(sukoonUndoStageNameV63(1), 'الأولى');
      expect(sukoonUndoStageNameV63(14), 'الرابعة عشرة');
      expect(sukoonUndoStageNameV63(15), 'الخامسة عشرة');
      expect(sukoonUndoStageNameV63(16), 'السادسة عشرة');
      expect(sukoonUndoStageOrdinalNamesArV63, hasLength(17));
    });

    testWidgets(
      'counter always visible naming stage; commits exactly sixteen',
      (WidgetTester tester) async {
        _big(tester);
        final List<int> undoSteps = <int>[];
        await tester.pumpWidget(
          _app(
            SukoonUndoSwipePreview16V63(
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
          find.byKey(const ValueKey<String>('undo-swipe16-counter-v63')),
          findsOneWidget,
        );
        expect(find.text('٠/١٦ · جاهز'), findsOneWidget);

        final Offset start =
            tester.getCenter(
              find.byKey(const ValueKey<String>('undo-swipe-preview16-v63')),
            ) +
            const Offset(220, 0);
        final TestGesture gesture = await tester.startGesture(start);
        await gesture.moveBy(const Offset(-50, 0)); // past ٤٠
        await tester.pump();
        expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
        expect(find.text('١/١٦ · حفظ'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٩٠ > ٨٠
        await tester.pump();
        expect(
          find.textContaining('التراجع خطوتين: حفظ، تصدير'),
          findsOneWidget,
        );
        expect(find.text('٢/١٦ · تصدير'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ١٣٠ > ١٢٠
        await tester.pump();
        expect(find.textContaining('التراجع ٣ خطوات'), findsOneWidget);
        expect(find.text('٣/١٦ · أرشفة'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ١٧٠
        await tester.pump();
        expect(find.text('٤/١٦ · ضغط'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٢١٠
        await tester.pump();
        expect(find.text('٥/١٦ · تسمية'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٢٥٠
        await tester.pump();
        expect(find.text('٦/١٦ · حذف'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٢٩٠
        await tester.pump();
        expect(find.text('٧/١٦ · نقل'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٣٣٠
        await tester.pump();
        expect(find.text('٨/١٦ · إنشاء'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٣٧٠
        await tester.pump();
        expect(find.text('٩/١٦ · إعدادات'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٤١٠ > ٤٠٠
        await tester.pump();
        expect(find.text('١٠/١٦ · حرارة'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٣٩٠ > ٣٦٣
        await tester.pump();
        expect(find.text('١١/١٦ · فتح'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٤٢٤ > ٣٩٦
        await tester.pump();
        expect(find.text('١٢/١٦ · بدء'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٤٥٨ > ٤٢٩
        await tester.pump();
        expect(find.text('١٣/١٦ · تهيئة'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٤١٤ > ٣٩٢
        await tester.pump();
        expect(find.text('١٤/١٦ · نسخ'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٤٤٠ > ٣٩٠
        await tester.pump();
        expect(find.text('١٥/١٦ · مزامنة'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0));
        await tester.pump();
        expect(find.text('١٦/١٦ · إعداد'), findsOneWidget);
        final Text preview = tester.widget<Text>(
          find.byKey(const ValueKey<String>('undo-swipe16-preview-text-v63')),
        );
        expect(
          preview.data,
          'التراجع ١٦ خطوات: حفظ، تصدير، أرشفة، ضغط، تسمية، حذف، '
          'نقل، إنشاء، إعدادات، حرارة، فتح، بدء، تهيئة، نسخ، مزامنة، إعداد',
        );
        expect(preview.maxLines, lessThanOrEqualTo(3));
        expect(
          find.byKey(const ValueKey<String>('undo-swipe16-mini-dots-v63')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await gesture.up();
        await tester.pump();
        // Commits exactly the previewed count.
        expect(undoSteps, <int>[16]);
        expect(find.text('٠/١٦ · جاهز'), findsOneWidget);
      },
    );

    testWidgets('semantics names the stage: المرحلة X من ١٦', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview16V63(
            entries: entries(),
            onUndoSteps: (_) {},
            onRedoSteps: (_) {},
          ),
          width: 500,
        ),
      );
      expect(
        find.bySemanticsLabel(RegExp('المرحلة ٠ من ١٦: جاهز')),
        findsWidgets,
      );
      final Offset start =
          tester.getCenter(
            find.byKey(const ValueKey<String>('undo-swipe-preview16-v63')),
          ) +
          const Offset(220, 0);
      final TestGesture gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(-100, 0)); // stage ٣
      await tester.pump();
      expect(find.text('٣/١٦ · أرشفة'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('المرحلة ٣ من ١٦: أرشفة')),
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
          SukoonUndoSwipePreview16V63(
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
      expect(find.text('٠/١٦ · جاهز'), findsOneWidget);
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview16-v63')),
      );
      TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-26, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(undoSteps, isEmpty);
      expect(find.text('٠/١٦ · جاهز'), findsOneWidget);

      gesture = await tester.startGesture(center + const Offset(220, 0));
      await gesture.moveBy(const Offset(-460, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوتين: نقل، إنشاء'), findsOneWidget);
      expect(find.text('٢/١٦ · إنشاء'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[2]);
    });

    testWidgets('redo is the reverse swipe, up to sixteen, counter named', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> redoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview16V63(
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
      expect(find.text('٠/١٦ · جاهز'), findsOneWidget);
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview16-v63')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(220, 0),
      );
      await gesture.moveBy(const Offset(100, 0)); // stage ٣ redo
      await tester.pump();
      expect(find.textContaining('الإعادة ٣ خطوات'), findsOneWidget);
      expect(find.text('٣/١٦ · أرشفة'), findsOneWidget);
      await gesture.moveBy(const Offset(330, 0)); // ٤٦٠ > ٤٢٩
      await tester.pump();
      expect(find.textContaining('الإعادة ١٦ خطوات'), findsOneWidget);
      expect(find.text('١٦/١٦ · إعداد'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(redoSteps, <int>[16]);
      expect(find.text('٠/١٦ · جاهز'), findsOneWidget);
    });

    testWidgets('LTR mirrors; keyboard commits one step each way', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview16V63(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
          width: 500,
          rtl: false,
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview16-v63')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(100, 0),
      );
      await gesture.moveBy(const Offset(50, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
      expect(find.text('١/١٦ · حفظ'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[1]);

      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe-preview16-v63')),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(undoSteps, <int>[1, 1]);

      final List<int> rtlUndo = <int>[];
      final List<int> rtlRedo = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview16V63(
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
        find.byKey(const ValueKey<String>('undo-swipe-preview16-v63')),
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
              find.byKey(const ValueKey<String>('undo-swipe16-undo-v63')),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe16-undo-v63')),
      );
      await tester.pump();
      expect(rtlUndo, <int>[1, 1]);
    });
  });

  group('SukoonControlAuditV63', () {
    test('version stamp and audit clears the ≤٥/٣٠ gate', () {
      expect(sukoonControlsV63Version, '63.0.0');
      expect(SukoonControlAuditV63.controlNames, hasLength(4));
      expect(SukoonControlAuditV63.check().passed, isTrue);
      expect(SukoonControlAuditV63.check().totalPoints, lessThanOrEqualTo(5));
      expect(
        SukoonControlAuditV63.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isTrue,
      );
      expect(
        SukoonControlAuditV63.passes(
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
