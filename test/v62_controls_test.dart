import 'dart:convert' show jsonDecode;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
// Public export on purpose: the sheets open through the fork's
// showModalBottomSheet, which needs the fork MaterialApp's
// localizations — exactly how the demo screens host these controls.
import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v62 controls gen 23 — pure thirteen-room transition
// (٧+٦ rows, all / some / none, pending, done, midnight wrap),
// thirteen-file bundle (README + CHANGELOG + CONTRIBUTING +
// SECURITY + CODE_OF_CONDUCT + SUPPORT + GOVERNANCE +
// FUNDING.yml + CITATION.cff commented templates + CSV + report
// + manifest, fingerprints cover CITATION.cff, verify catches
// tamper/missing, no invented authors/DOI/ORCID), per (room,
// slot, weekday, season, weather, time bucket, presence,
// lighting) learner + learned merge (≥٦٠٠‰ same octuple decides,
// lighting isolation — dim never inherits daylight),
// thirteen-room island widget, bundle sheet, merge sheet,
// undo ١–١٥ compact stages with counter + mini dots, audit.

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

/// Thirteen rooms, all inside their ramps at ٧:٤٥ (minute ٤٦٥);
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
/// that octuple,
/// nothing anywhere else.
SukoonMergeLearnerV62 _taughtLearner() {
  final SukoonMergeLearnerV62 learner = SukoonMergeLearnerV62();
  for (int i = 0; i < 3; i++) {
    learner.recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      weekday: DateTime.saturday,
      season: SukoonSeasonV62.summer,
      weather: SukoonWeatherV62.heat,
      timeBucket: SukoonTimeBucketV62.morning,
      presence: SukoonPresenceV62.guests,
      lighting: SukoonLightingV62.daylight,
      resolution: SukoonConflictResolutionV56.useSource,
    );
  }
  return learner;
}

SukoonExportBundleCitationV62 _bundle() => sukoonCompareBundleCitationV62(
  title: 'مقارنة الاستهلاك',
  periods: _periods(),
  rangeStart: 20,
  rangeEnd: 80,
  unit: 'واط',
);

void main() {
  group('sukoonThirteenRoomTransitionV62 pure', () {
    test('balanced row sizes: ١٣ is exactly ٧+٦', () {
      expect(sukoonThirteenRoomRowSizesV62(13), <int>[7, 6]);
      expect(sukoonThirteenRoomRowSizesV62(12), <int>[6, 6]);
      expect(sukoonThirteenRoomRowSizesV62(11), <int>[6, 5]);
      expect(sukoonThirteenRoomRowSizesV62(10), <int>[5, 5]);
      expect(sukoonThirteenRoomRowSizesV62(9), <int>[5, 4]);
      expect(sukoonThirteenRoomRowSizesV62(8), <int>[4, 4]);
      expect(sukoonThirteenRoomRowSizesV62(7), <int>[7]);
      expect(sukoonThirteenRoomRowSizesV62(6), <int>[6]);
      expect(sukoonThirteenRoomRowSizesV62(5), <int>[5]);
      expect(sukoonThirteenRoomRowSizesV62(3), <int>[3]);
      expect(sukoonThirteenRoomRowSizesV62(1), <int>[1]);
      expect(sukoonThirteenRoomRowSizesV62(0), isEmpty);
      expect(sukoonThirteenRoomRowSizesV62(14), <int>[7, 7]);
      expect(sukoonThirteenRoomRowSizesV62(21), <int>[7, 7, 7]);
    });

    test('all thirteen transitioning together at ٧:٤٥, rows ٧+٦', () {
      final SukoonThirteenRoomTransitionV62 r = sukoonThirteenRoomTransitionV62(
        rooms: _rooms(),
        nowMinute: 465,
      );
      expect(r.states, hasLength(13));
      expect(r.rowSizes, <int>[7, 6]);
      expect(r.rows, hasLength(2));
      expect(r.rows[0], hasLength(7));
      expect(r.rows[1], hasLength(6));
      expect(r.rows[0].first.room.name, 'المعيشة');
      expect(r.rows[0].last.room.name, 'المخزن');
      expect(r.rows[1].first.room.name, 'الشرفة');
      expect(r.rows[1].last.room.name, 'الملابس');
      expect(r.transitioningCount, 13);
      expect(r.allTogether, isTrue);
      expect(r.anyTransitioning, isTrue);
      expect(r.summary, 'الغرف الثلاث عشرة تنتقل الآن معًا');
      expect(r.summaryAr, r.summary);
      expect(
        sukoonThirteenRoomSummaryV62(rooms: _rooms(), nowMinute: 465),
        'الغرف الثلاث عشرة تنتقل الآن معًا',
      );
      // المعيشة: ٤٥/٦٠ through ٢٠→٢٤ = ٢٣٫٠°.
      expect(r.states[0].progress, closeTo(0.75, 1e-9));
      expect(r.states[0].currentTemp, closeTo(23, 1e-9));
      expect(r.states[0].line, 'المعيشة: صباح ← عمل · ٢٣٫٠°');
      expect(r.averageProgress, greaterThan(0));
      expect(r.finishingSoonest, isNotNull);
    });

    test('some transitioning names them; pending and done honest', () {
      final SukoonThirteenRoomTransitionV62 early =
          sukoonThirteenRoomTransitionV62(rooms: _rooms(), nowMinute: 300);
      expect(early.transitioningCount, 0);
      expect(early.allTogether, isFalse);
      expect(early.summary, contains('لا انتقال الآن'));
      expect(early.summary, contains('المطبخ'));

      final SukoonThirteenRoomTransitionV62 late =
          sukoonThirteenRoomTransitionV62(rooms: _rooms(), nowMinute: 900);
      expect(late.transitioningCount, 0);
      expect(late.summary, 'اكتمل انتقال كل الغرف');
      expect(late.averageProgress, 1);

      final SukoonThirteenRoomTransitionV62 some =
          sukoonThirteenRoomTransitionV62(rooms: _rooms(), nowMinute: 445);
      expect(some.anyTransitioning, isTrue);
      expect(some.allTogether, isFalse);
      expect(some.summary, contains('تنتقل'));
      expect(some.summary, contains('من ١٣ غرف الآن'));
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
      final SukoonThirteenRoomTransitionV62 r = sukoonThirteenRoomTransitionV62(
        rooms: night,
        nowMinute: 15,
      );
      expect(r.states[0].inTransition, isTrue);
      expect(r.states[0].progress, closeTo(0.75, 1e-9));
      expect(r.states[1].isPending, isTrue);
      final SukoonThirteenRoomTransitionV62 after =
          sukoonThirteenRoomTransitionV62(rooms: night, nowMinute: 90);
      expect(after.states[1].isDone, isTrue);
      expect(after.states[1].inTransition, isFalse);

      final SukoonThirteenRoomTransitionV62 empty =
          sukoonThirteenRoomTransitionV62(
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

  group('SukoonThirteenRoomLiveIslandV62 widget', () {
    testWidgets('thirteen cells balanced ٧+٦ ≥٤٨px; tap names room in full', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> taps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonThirteenRoomLiveIslandV62(
            rooms: _rooms(),
            nowMinute: 465,
            onRoomTap: taps.add,
          ),
          width: 390,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('الغرف الثلاث عشرة تنتقل الآن معًا'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('thirteen-room-cells-row-v62-0')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('thirteen-room-cells-row-v62-1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('thirteen-room-cells-row-v62-2')),
        findsNothing,
      );
      for (int i = 0; i < 13; i++) {
        final Finder cell = find.byKey(
          ValueKey<String>('thirteen-room-cell-v62-$i'),
        );
        expect(cell, findsOneWidget);
        final Size size = tester.getSize(cell);
        expect(size.height, greaterThanOrEqualTo(48), reason: 'cell $i height');
        expect(size.width, greaterThanOrEqualTo(48), reason: 'cell $i width');
        expect(
          find.byKey(ValueKey<String>('thirteen-room-progress-v62-$i')),
          findsOneWidget,
        );
      }
      // Balanced ٧+٦: cells ٠–٦ share a top, cells ٧–١٢ below them.
      double topOf(int i) => tester
          .getTopLeft(find.byKey(ValueKey<String>('thirteen-room-cell-v62-$i')))
          .dy;
      double widthOf(int i) => tester
          .getSize(find.byKey(ValueKey<String>('thirteen-room-cell-v62-$i')))
          .width;
      expect(topOf(1), topOf(0));
      expect(topOf(6), topOf(0));
      expect(topOf(7), greaterThan(topOf(0)));
      expect(topOf(12), topOf(7));
      expect(widthOf(6), closeTo(widthOf(0), 0.5));
      expect(widthOf(12), greaterThan(widthOf(0)));
      // Name + temp + percent on the cell; abbreviated long name.
      expect(find.text('٢٣٫٠°'), findsOneWidget);
      expect(find.text('٧٥٪'), findsOneWidget);
      expect(find.text('الض…'), findsOneWidget);
      expect(find.textContaining('المحددة: المعيشة'), findsOneWidget);
      final Size island = tester.getSize(
        find.byKey(const ValueKey<String>('thirteen-room-island-v62')),
      );
      expect(island.width, closeTo(390 * 0.92, 0.5));

      await tester.tap(
        find.byKey(const ValueKey<String>('thirteen-room-cell-v62-5')),
      );
      await tester.pump();
      expect(taps, <int>[5]);
      expect(
        find.textContaining('المحددة: غرفة الضيوف الكبيرة'),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('thirteen-room-cell-v62-7')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7]);
      expect(find.textContaining('المحددة: الشرفة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('thirteen-room-cell-v62-9')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9]);
      expect(find.textContaining('المحددة: الحديقة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('thirteen-room-cell-v62-10')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10]);
      expect(find.textContaining('المحددة: المكتبة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('thirteen-room-cell-v62-11')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10, 11]);
      expect(find.textContaining('المحددة: الدراسة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('thirteen-room-cell-v62-12')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10, 11, 12]);
      expect(find.textContaining('المحددة: الملابس'), findsOneWidget);
      // Keyboard: Enter re-activates the focused cell.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10, 11, 12, 12]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dark + pending rooms render without overflow at ٣٩٠', (
      WidgetTester tester,
    ) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonThirteenRoomLiveIslandV62(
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
        find.byKey(const ValueKey<String>('thirteen-room-island-v62')),
      );
      expect(island.width, lessThanOrEqualTo(390));
    });
  });

  group('sukoonCompareBundleCitationV62 pure', () {
    test('twelve files in order, CITATION included, all agreeing', () {
      final SukoonExportBundleCitationV62 bundle = _bundle();
      expect(bundle.files, hasLength(12));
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
      expect(bundle.changelog.content, contains('٦٢٫٠٫٠'));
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
      expect(bundle.governance.content, contains('# الحوكمة'));
      expect(bundle.governance.content, contains('وسم سلامة'));
      expect(bundle.governance.content, contains('ليست توقيعًا رقميًا'));

      final Map<String, Object?> manifest = bundle.manifestMap;
      expect(manifest['schema'], 'sukoon.compare-bundle/62');
      expect(manifest['security'], 'SECURITY.md');
      expect(manifest['codeOfConduct'], 'CODE_OF_CONDUCT.md');
      expect(manifest['support'], 'SUPPORT.md');
      expect(manifest['governance'], 'GOVERNANCE.md');
      expect(manifest['funding'], 'FUNDING.yml');
      expect(manifest['citation'], 'CITATION.cff');
      expect(manifest['checksumAlgorithm'], 'fnv1a-32');
      expect(manifest['shareBasisPointsTotal'], 10000);
      expect(manifest['totalInRange'], 6);
      final List<Object?> files = manifest['files']! as List<Object?>;
      expect(files, hasLength(12));
      // Fingerprints cover CITATION.cff with matching bytes/checksum.
      final Map<dynamic, dynamic> citationEntry = files
          .whereType<Map<dynamic, dynamic>>()
          .firstWhere((Map<dynamic, dynamic> e) => e['name'] == 'CITATION.cff');
      expect(
        citationEntry['checksum'],
        sukoonBundleChecksumV62(bundle.citation.content),
      );
      expect(
        citationEntry['bytes'],
        sukoonBundleBytesV62(bundle.citation.content),
      );
      expect(sukoonVerifyBundleManifestV62(bundle), isEmpty);
      // Manifest is valid JSON on its own.
      expect(jsonDecode(bundle.manifestJson), isA<Map<dynamic, dynamic>>());
    });

    test('SECURITY.md: integrity-not-signature + reporting, Arabic', () {
      final SukoonExportBundleCitationV62 bundle =
          sukoonCompareBundleCitationV62(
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
      expect(sukoonVerifyBundleManifestV62(bundle), isEmpty);

      // Without a contact, reporting goes through the host channel.
      expect(_bundle().security.content, contains('قناة الدعم'));
    });

    test('SUPPORT.md: help + issue reporting + integrity note, Arabic', () {
      final SukoonExportBundleCitationV62 bundle =
          sukoonCompareBundleCitationV62(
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
      expect(sukoonVerifyBundleManifestV62(bundle), isEmpty);
      // Without a contact, help goes through the host channel.
      expect(_bundle().support.content, contains('قناة دعم التطبيق'));
      expect(_bundle().support.content, contains('SUPPORT.md'));
    });

    test('GOVERNANCE.md: decision rights + integrity note, Arabic', () {
      final SukoonExportBundleCitationV62 bundle =
          sukoonCompareBundleCitationV62(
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
      expect(sukoonVerifyBundleManifestV62(bundle), isEmpty);
      // Without a contact, decisions go through the host channel.
      expect(_bundle().governance.content, contains('قناة التطبيق المضيف'));
      expect(_bundle().governance.content, contains('GOVERNANCE.md'));
    });

    test('FUNDING.yml: commented template, no invented accounts', () {
      final SukoonExportBundleCitationV62 bundle =
          sukoonCompareBundleCitationV62(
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
      expect(sukoonVerifyBundleManifestV62(bundle), isEmpty);
      expect(_bundle().funding.content, contains('Sponsor'));
    });

    test('CITATION.cff: commented template, no invented authors/DOI', () {
      final SukoonExportBundleCitationV62 bundle =
          sukoonCompareBundleCitationV62(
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
      expect(sukoonVerifyBundleManifestV62(bundle), isEmpty);
    });

    test('verify catches tampered/missing CITATION and every doc', () {
      final SukoonExportBundleCitationV62 bundle = _bundle();
      SukoonExportBundleCitationV62 rebuild(
        List<SukoonBundleFileV56> files, [
        String? manifestJson,
      ]) => SukoonExportBundleCitationV62(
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
        'data.csv',
        'report.md',
      ]) {
        final List<SukoonBundleFileV56> tampered = <SukoonBundleFileV56>[
          for (final SukoonBundleFileV56 f in bundle.files)
            f.name == doc ? f.copyWith(content: '${f.content}عبث') : f,
        ];
        expect(
          sukoonVerifyBundleManifestV62(rebuild(tampered)),
          contains('بصمة مختلفة: $doc'),
          reason: 'tampered $doc',
        );
        final List<SukoonBundleFileV56> missing = <SukoonBundleFileV56>[
          for (final SukoonBundleFileV56 f in bundle.files)
            if (f.name != doc) f,
        ];
        expect(
          sukoonVerifyBundleManifestV62(rebuild(missing)),
          contains('ملف مفقود: $doc'),
          reason: 'missing $doc',
        );
      }
      // Missing manifest file itself is reported too.
      expect(
        sukoonVerifyBundleManifestV62(
          rebuild(<SukoonBundleFileV56>[
            for (final SukoonBundleFileV56 f in bundle.files)
              if (f.name != 'manifest.json') f,
          ]),
        ),
        contains('ملف مفقود: manifest.json'),
      );
      // Unreadable manifest never throws.
      expect(
        sukoonVerifyBundleManifestV62(rebuild(bundle.files, 'ليس JSON')),
        <String>['البيان غير قابل للقراءة'],
      );
    });

    test('deterministic; zero range gives zero shares; throws', () {
      expect(_bundle(), _bundle());
      expect(_bundle().manifestJson, _bundle().manifestJson);
      expect(_bundle().security.content, _bundle().security.content);

      final SukoonExportBundleCitationV62 empty =
          sukoonCompareBundleCitationV62(
            title: 'فارغة',
            periods: _periods(),
            rangeStart: 200,
            rangeEnd: 300,
            unit: 'واط',
          );
      expect(empty.manifestMap['shareBasisPointsTotal'], 0);
      expect(sukoonVerifyBundleManifestV62(empty), isEmpty);

      expect(
        () => sukoonCompareBundleCitationV62(
          title: '  ',
          periods: _periods(),
          rangeStart: 0,
          rangeEnd: 1,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        () => sukoonCompareBundleCitationV62(
          title: 'مقارنة',
          periods: _periods(),
          rangeStart: 10,
          rangeEnd: 1,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        SukoonRangeCompareBundleCitationV62.sharesBasisPoints(<int>[1, 1, 1]),
        <int>[3334, 3333, 3333],
      );
    });
  });

  group('SukoonRangeCompareBundleCitationV62 widget', () {
    testWidgets('sheet previews CITATION + verify, exports twelve files', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<SukoonExportBundleCitationV62> exported =
          <SukoonExportBundleCitationV62>[];
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleCitationV62(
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
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v62')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v62')),
        findsOneWidget,
      );
      expect(find.textContaining('sukoon.compare-bundle/62'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('range-sheet-readme-v62')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-security-v62')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-support-v62')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-governance-v62')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-funding-v62')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-citation-v62')),
        findsOneWidget,
      );
      expect(find.textContaining('SECURITY.md'), findsWidgets);
      expect(find.textContaining('ليست توقيعًا رقميًا'), findsWidgets);
      expect(
        find.byKey(const ValueKey<String>('range-sheet-verify-v62')),
        findsOneWidget,
      );
      expect(find.textContaining('التحقق من البيان: سليم'), findsOneWidget);
      expect(
        find.textContaining(
          'README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md + '
          'CODE_OF_CONDUCT.md + SUPPORT.md + GOVERNANCE.md + '
          'FUNDING.yml + CITATION.cff + data.csv + report.md + '
          'manifest.json',
        ),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v62')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-export-v62')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-export-v62')),
      );
      await tester.pump();
      expect(exported, hasLength(1));
      expect(exported.single.files, hasLength(12));
      expect(exported.single.filenames[3], 'SECURITY.md');
      expect(exported.single.filenames[4], 'CODE_OF_CONDUCT.md');
      expect(exported.single.filenames[5], 'SUPPORT.md');
      expect(exported.single.filenames[6], 'GOVERNANCE.md');
      expect(exported.single.filenames[7], 'FUNDING.yml');
      expect(exported.single.filenames[8], 'CITATION.cff');
      expect(exported.single.filenames, hasLength(12));
      expect(exported.single.filenames[9], 'data.csv');
      expect(exported.single.filenames[10], 'report.md');
      expect(exported.single.filenames[11], 'manifest.json');
      expect(sukoonVerifyBundleManifestV62(exported.single), isEmpty);

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v62')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v62')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v62')),
        findsNothing,
      );
      expect(find.text('٢١ – ٨٠ واط'), findsOneWidget);
      expect(
        find.byKey(
          const ValueKey<String>('range-compare-bundle-filenames-v62'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('cancel discards the draft range', (WidgetTester tester) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleCitationV62(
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
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v62')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v62')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v62')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v62')),
      );
      await tester.pumpAndSettle();
      expect(find.text('٢٠ – ٨٠ واط'), findsOneWidget);
    });
  });

  group('SukoonMergeLearnerV62 pure', () {
    test('weekday names and wrapping', () {
      expect(sukoonWeekdayNameArV62(DateTime.monday), 'الاثنين');
      expect(sukoonWeekdayNameArV62(DateTime.saturday), 'السبت');
      expect(sukoonWeekdayNameArV62(DateTime.sunday), 'الأحد');
      expect(sukoonNormalizeWeekdayV62(8), 1);
      expect(sukoonNormalizeWeekdayV62(0), 7);
      expect(sukoonWeekdayNamesArV62, hasLength(7));
    });

    test('separate confidence/history per (room, slot, day, season, weather, time, presence, lighting)', () {
      final SukoonMergeLearnerV62 learner = _taughtLearner();
      // The taught octuple: النوم + صباحًا ٧:٠٠ + السبت + صيف + حر + صباح + ضيوف.
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        3,
      );
      expect(
        learner.useSourceCountForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        3,
      );
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLighting(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV62.summer,
              SukoonWeatherV62.heat,
              SukoonTimeBucketV62.morning,
              SukoonPresenceV62.guests,
              SukoonLightingV62.daylight,
            ),
        1000,
      );
      expect(
        learner
            .preferredResolutionForRoomSlotDaySeasonWeatherTimePresenceLighting(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV62.summer,
              SukoonWeatherV62.heat,
              SukoonTimeBucketV62.morning,
              SukoonPresenceV62.guests,
              SukoonLightingV62.daylight,
            ),
        SukoonConflictResolutionV56.useSource,
      );
      // Isolation: other day, other slot, other room — all empty.
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        0,
        reason: 'Sunday never inherits Saturday',
      );
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLighting(
              'النوم',
              'صباحًا',
              420,
              5,
              SukoonSeasonV62.summer,
              SukoonWeatherV62.heat,
              SukoonTimeBucketV62.morning,
              SukoonPresenceV62.guests,
              SukoonLightingV62.daylight,
            ),
        0,
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'مساءً',
          1170,
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        0,
        reason: 'another slot same day',
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          480,
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        0,
        reason: 'same label, another minute',
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'المعيشة',
          'صباحًا',
          420,
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        0,
        reason: 'another room',
      );
      expect(
        learner
            .preferredResolutionForRoomSlotDaySeasonWeatherTimePresenceLighting(
              'النوم',
              'صباحًا',
              420,
              7,
              SukoonSeasonV62.summer,
              SukoonWeatherV62.heat,
              SukoonTimeBucketV62.morning,
              SukoonPresenceV62.guests,
              SukoonLightingV62.daylight,
            ),
        isNull,
      );
      // Season isolation: winter never inherits summer.
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV62.winter,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        0,
        reason: 'another season same room+slot+day',
      );
      expect(sukoonSeasonForMonthV62(1), SukoonSeasonV62.winter);
      expect(sukoonSeasonForMonthV62(7), SukoonSeasonV62.summer);
      expect(sukoonSeasonNameArV62(SukoonSeasonV62.autumn), 'الخريف');
      expect(sukoonWeatherNameArV62(SukoonWeatherV62.clear), 'صافٍ');
      expect(sukoonWeatherNameArV62(SukoonWeatherV62.cloudy), 'غائم');
      expect(sukoonWeatherNameArV62(SukoonWeatherV62.rain), 'ممطر');
      expect(sukoonWeatherNameArV62(SukoonWeatherV62.heat), 'حار');
      expect(sukoonWeatherNameArV62(SukoonWeatherV62.cold), 'بارد');
      // Weather isolation: rain never inherits heat, same octuple
      // otherwise (room + slot + day + season identical).
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.rain,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        0,
        reason: 'another weather same room+slot+day+season',
      );
      expect(
        learner.historyForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.rain,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        isEmpty,
      );
      expect(
        learner.explanationArForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.rain,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        contains('بطقس ممطر'),
      );
      // Time-bucket isolation: the same octuple decided in the
      // evening bucket never inherits the morning bucket.
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.evening,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        0,
        reason: 'another time bucket same room+slot+day+season+weather',
      );
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLighting(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV62.summer,
              SukoonWeatherV62.heat,
              SukoonTimeBucketV62.night,
              SukoonPresenceV62.guests,
              SukoonLightingV62.daylight,
            ),
        0,
      );
      expect(
        learner.historyForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.evening,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        isEmpty,
      );
      expect(
        learner.explanationArForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.evening,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        contains('المساء'),
      );
      expect(sukoonTimeBucketNameArV62(SukoonTimeBucketV62.dawn), 'الفجر');
      expect(sukoonTimeBucketNameArV62(SukoonTimeBucketV62.morning), 'الصباح');
      expect(sukoonTimeBucketNameArV62(SukoonTimeBucketV62.noon), 'الظهيرة');
      expect(sukoonTimeBucketNameArV62(SukoonTimeBucketV62.afternoon), 'العصر');
      expect(sukoonTimeBucketNameArV62(SukoonTimeBucketV62.evening), 'المساء');
      expect(sukoonTimeBucketNameArV62(SukoonTimeBucketV62.night), 'الليل');
      expect(sukoonTimeBucketForMinuteV62(420), SukoonTimeBucketV62.morning);
      expect(sukoonTimeBucketForMinuteV62(1140), SukoonTimeBucketV62.evening);
      expect(sukoonTimeBucketForMinuteV62(1380), SukoonTimeBucketV62.night);
      expect(
        learner.historyForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        hasLength(3),
      );
      expect(
        learner.historyForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        isEmpty,
      );
      expect(
        learner.historyForRoomDaySeasonWeatherTimePresenceLighting(
          'النوم',
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        hasLength(3),
      );
      expect(
        learner.historyForRoomDaySeasonWeatherTimePresenceLighting(
          'النوم',
          7,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        isEmpty,
      );
      expect(learner.learnedRooms, <String>['النوم']);
      expect(learner.learnedWeekdaysForRoom('النوم'), <int>[6]);
      expect(
        learner.learnedSlotsForRoomDaySeasonWeatherTimePresenceLighting(
          'النوم',
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        <String>['صباحًا@420'],
      );
      expect(
        learner.learnedSlotsForRoomDaySeasonWeatherTimePresenceLighting(
          'النوم',
          7,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        isEmpty,
      );
      expect(learner.totalChoices, 3);
      expect(learner.history.first.weekdayName, 'السبت');
      expect(learner.history.first.line, contains('يوم السبت'));
      expect(learner.history.first.line, contains('الصيف'));
      expect(learner.history.first.line, contains('طقس حار'));
      expect(learner.history.first.weather, SukoonWeatherV62.heat);
      expect(learner.history.first.weatherName, 'حار');
      expect(learner.history.first.timeBucket, SukoonTimeBucketV62.morning);
      expect(learner.history.first.timeBucketName, 'الصباح');
      expect(learner.history.first.line, contains('الصباح'));
      expect(learner.history.first.presence, SukoonPresenceV62.guests);
      expect(learner.history.first.presenceName, 'يوجد ضيوف');
      expect(learner.history.first.lighting, SukoonLightingV62.daylight);
      expect(learner.history.first.lightingName, 'ضوء النهار');
      expect(learner.history.first.line, contains('إضاءة ضوء النهار'));
      expect(learner.history.first.line, contains('يوجد ضيوف'));
      expect(sukoonPresenceNameArV62(SukoonPresenceV62.home), 'في المنزل');
      expect(sukoonPresenceNameArV62(SukoonPresenceV62.away), 'خارج المنزل');
      expect(sukoonPresenceNameArV62(SukoonPresenceV62.guests), 'يوجد ضيوف');
      expect(sukoonPresenceNameArV62(SukoonPresenceV62.sleeping), 'نوم');
      expect(sukoonPresenceNamesArV62, hasLength(4));
      // Presence isolation: home / away / sleeping never inherit guests.
      for (final SukoonPresenceV62 other in <SukoonPresenceV62>[
        SukoonPresenceV62.home,
        SukoonPresenceV62.away,
        SukoonPresenceV62.sleeping,
      ]) {
        expect(
          learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLighting(
            'النوم',
            'صباحًا',
            420,
            6,
            SukoonSeasonV62.summer,
            SukoonWeatherV62.heat,
            SukoonTimeBucketV62.morning,
            other,
            SukoonLightingV62.daylight,
          ),
          0,
          reason: '$other never inherits guests',
        );
        expect(
          learner
              .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLighting(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV62.summer,
                SukoonWeatherV62.heat,
                SukoonTimeBucketV62.morning,
                other,
                SukoonLightingV62.daylight,
              ),
          0,
        );
        expect(
          learner.historyForRoomSlotDaySeasonWeatherTimePresenceLighting(
            'النوم',
            'صباحًا',
            420,
            6,
            SukoonSeasonV62.summer,
            SukoonWeatherV62.heat,
            SukoonTimeBucketV62.morning,
            other,
            SukoonLightingV62.daylight,
          ),
          isEmpty,
        );
      }
      expect(
        learner.learnedPresencesForRoomDaySeasonWeatherTime(
          'النوم',
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
        ),
        <SukoonPresenceV62>[SukoonPresenceV62.guests],
      );
      expect(
        learner.explanationArForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.home,
          SukoonLightingV62.daylight,
        ),
        contains('في المنزل'),
      );

      final String explanation = learner
          .explanationArForRoomSlotDaySeasonWeatherTimePresenceLighting(
            'النوم',
            'صباحًا',
            420,
            6,
            SukoonSeasonV62.summer,
            SukoonWeatherV62.heat,
            SukoonTimeBucketV62.morning,
            SukoonPresenceV62.guests,
            SukoonLightingV62.daylight,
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
        learner.explanationArForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        contains('لم يتعلّم'),
      );
      expect(
        learner.explanationArForRoomDaySeasonWeatherTimePresenceLighting(
          'النوم',
          7,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        contains('يوم الأحد'),
      );
    });

    test('lighting names; dim/warm/dark/bright never inherit daylight', () {
      expect(sukoonLightingNameArV62(SukoonLightingV62.daylight), 'ضوء النهار');
      expect(sukoonLightingNameArV62(SukoonLightingV62.warm), 'إضاءة دافئة');
      expect(sukoonLightingNameArV62(SukoonLightingV62.dim), 'إضاءة خافتة');
      expect(sukoonLightingNameArV62(SukoonLightingV62.dark), 'مظلم');
      expect(sukoonLightingNameArV62(SukoonLightingV62.bright), 'إضاءة ساطعة');
      expect(sukoonLightingNamesArV62, hasLength(5));
      final SukoonMergeLearnerV62 learner = _taughtLearner();
      for (final SukoonLightingV62 other in <SukoonLightingV62>[
        SukoonLightingV62.warm,
        SukoonLightingV62.dim,
        SukoonLightingV62.dark,
        SukoonLightingV62.bright,
      ]) {
        expect(
          learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLighting(
            'النوم',
            'صباحًا',
            420,
            6,
            SukoonSeasonV62.summer,
            SukoonWeatherV62.heat,
            SukoonTimeBucketV62.morning,
            SukoonPresenceV62.guests,
            other,
          ),
          0,
          reason: '$other never inherits daylight',
        );
        expect(
          learner
              .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLighting(
                'النوم',
                'صباحًا',
                420,
                6,
                SukoonSeasonV62.summer,
                SukoonWeatherV62.heat,
                SukoonTimeBucketV62.morning,
                SukoonPresenceV62.guests,
                other,
              ),
          0,
        );
        expect(
          learner.historyForRoomSlotDaySeasonWeatherTimePresenceLighting(
            'النوم',
            'صباحًا',
            420,
            6,
            SukoonSeasonV62.summer,
            SukoonWeatherV62.heat,
            SukoonTimeBucketV62.morning,
            SukoonPresenceV62.guests,
            other,
          ),
          isEmpty,
        );
      }
      expect(
        learner.learnedLightingsForRoomDaySeasonWeatherTimePresence(
          'النوم',
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
        ),
        <SukoonLightingV62>[SukoonLightingV62.daylight],
      );
      // Merge under dim does not apply the daylight learning.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingResultV62
      dim =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV62.summer,
            weather: SukoonWeatherV62.heat,
            timeBucket: SukoonTimeBucketV62.morning,
            presence: SukoonPresenceV62.guests,
            lighting: SukoonLightingV62.dim,
          );
      expect(dim.learnedCount, 0);
      expect(dim.lighting, SukoonLightingV62.dim);
      expect(dim.summaryAr, contains('إضاءة خافتة'));
    });

    test('a tie in one octuple teaches nothing there', () {
      final SukoonMergeLearnerV62 learner = SukoonMergeLearnerV62();
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV62.summer,
        weather: SukoonWeatherV62.heat,
        timeBucket: SukoonTimeBucketV62.morning,
        presence: SukoonPresenceV62.guests,
        lighting: SukoonLightingV62.daylight,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV62.summer,
        weather: SukoonWeatherV62.heat,
        timeBucket: SukoonTimeBucketV62.morning,
        presence: SukoonPresenceV62.guests,
        lighting: SukoonLightingV62.daylight,
        resolution: SukoonConflictResolutionV56.useSource,
      );
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLighting(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV62.summer,
              SukoonWeatherV62.heat,
              SukoonTimeBucketV62.morning,
              SukoonPresenceV62.guests,
              SukoonLightingV62.daylight,
            ),
        500,
      );
      expect(
        learner
            .preferredResolutionForRoomSlotDaySeasonWeatherTimePresenceLighting(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV62.summer,
              SukoonWeatherV62.heat,
              SukoonTimeBucketV62.morning,
              SukoonPresenceV62.guests,
              SukoonLightingV62.daylight,
            ),
        isNull,
      );
      expect(
        learner.explanationArForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        contains('تعادل'),
      );
    });

    test('clear octuple / clear room-day-presence forget only their scope', () {
      final SukoonMergeLearnerV62 learner = _taughtLearner();
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 7,
        season: SukoonSeasonV62.summer,
        weather: SukoonWeatherV62.heat,
        timeBucket: SukoonTimeBucketV62.morning,
        presence: SukoonPresenceV62.guests,
        lighting: SukoonLightingV62.daylight,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      learner.clearRoomSlotDaySeasonWeatherTimePresence(
        'النوم',
        'صباحًا',
        420,
        6,
        SukoonSeasonV62.summer,
        SukoonWeatherV62.heat,
        SukoonTimeBucketV62.morning,
        SukoonPresenceV62.guests,
        SukoonLightingV62.daylight,
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        0,
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        1,
      );
      learner.clearRoomDaySeasonWeatherTimePresence(
        'النوم',
        7,
        SukoonSeasonV62.summer,
        SukoonWeatherV62.heat,
        SukoonTimeBucketV62.morning,
        SukoonPresenceV62.guests,
        SukoonLightingV62.daylight,
      );
      expect(learner.totalChoices, 0);
      expect(learner.learnedRooms, isEmpty);
    });
  });

  group('sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62 pure', () {
    test('≥٦٠٠‰ in same octuple decides, reason names all eight', () {
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingResultV62
      r = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62(
        target: _target(),
        source: _source(),
        learner: _taughtLearner(),
        roomName: 'النوم',
        weekday: DateTime.saturday,
        season: SukoonSeasonV62.summer,
        weather: SukoonWeatherV62.heat,
        timeBucket: SukoonTimeBucketV62.morning,
        presence: SukoonPresenceV62.guests,
        lighting: SukoonLightingV62.daylight,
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
      expect(r.decisions.single.reasonAr, contains('١٠٠٠ بالألف'));
      expect(r.season, SukoonSeasonV62.summer);
      expect(r.weather, SukoonWeatherV62.heat);
      expect(r.weatherName, 'حار');
      expect(r.timeBucket, SukoonTimeBucketV62.morning);
      expect(r.timeBucketName, 'الصباح');
      expect(r.presence, SukoonPresenceV62.guests);
      expect(r.lighting, SukoonLightingV62.daylight);
      expect(r.lightingName, 'ضوء النهار');
      expect(r.presenceName, 'يوجد ضيوف');
      // useSource won: merged صباحًا is on/٢٢, رياضة added.
      expect(r.result.changedCount, 1);
      expect(r.result.addedCount, 1);
      expect(r.merged.first.enabled, isTrue);
      expect(r.merged.first.temp, 22);
      expect(r.summaryAr, contains('يوم السبت'));
      expect(r.summaryAr, contains('يوجد ضيوف'));
      expect(r.summaryAr, contains('ضوء النهار'));
    });

    test('another presence, time bucket, weather, season, day, slot or room never decides', () {
      // Same room+slot, Sunday: Saturday's learning must not leak.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingResultV62
      sunday =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.sunday,
            season: SukoonSeasonV62.summer,
            weather: SukoonWeatherV62.heat,
            timeBucket: SukoonTimeBucketV62.morning,
            presence: SukoonPresenceV62.guests,
            lighting: SukoonLightingV62.daylight,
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
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingResultV62
      rainy =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV62.summer,
            weather: SukoonWeatherV62.rain,
            timeBucket: SukoonTimeBucketV62.morning,
            presence: SukoonPresenceV62.guests,
            lighting: SukoonLightingV62.daylight,
          );
      expect(rainy.learnedCount, 0);
      expect(
        rainy.decisions.single.rule,
        isNot(SukoonMergeAutoRuleV56.learnedPreference),
      );
      // Same octuple but winter season: also isolated.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingResultV62
      winter =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV62.winter,
            weather: SukoonWeatherV62.heat,
            timeBucket: SukoonTimeBucketV62.morning,
            presence: SukoonPresenceV62.guests,
            lighting: SukoonLightingV62.daylight,
          );
      expect(winter.learnedCount, 0);

      // Same octuple but evening time bucket: morning learning
      // must not leak across time buckets.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingResultV62
      evening =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV62.summer,
            weather: SukoonWeatherV62.heat,
            timeBucket: SukoonTimeBucketV62.evening,
            presence: SukoonPresenceV62.guests,
            lighting: SukoonLightingV62.daylight,
          );
      expect(evening.learnedCount, 0);
      expect(
        evening.decisions.single.rule,
        isNot(SukoonMergeAutoRuleV56.learnedPreference),
      );
      expect(evening.timeBucket, SukoonTimeBucketV62.evening);
      expect(evening.timeBucketName, 'المساء');

      // Same everything but home presence: guests learning must
      // not leak — home never inherits guests (and vice versa).
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingResultV62
      home =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV62.summer,
            weather: SukoonWeatherV62.heat,
            timeBucket: SukoonTimeBucketV62.morning,
            presence: SukoonPresenceV62.home,
            lighting: SukoonLightingV62.daylight,
          );
      expect(home.learnedCount, 0);
      expect(
        home.decisions.single.rule,
        isNot(SukoonMergeAutoRuleV56.learnedPreference),
      );
      expect(home.presence, SukoonPresenceV62.home);
      expect(home.presenceName, 'في المنزل');

      // Same day+slot, another room.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingResultV62
      otherRoom =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'المعيشة',
            weekday: DateTime.saturday,
            season: SukoonSeasonV62.summer,
            weather: SukoonWeatherV62.heat,
            timeBucket: SukoonTimeBucketV62.morning,
            presence: SukoonPresenceV62.guests,
            lighting: SukoonLightingV62.daylight,
          );
      expect(otherRoom.learnedCount, 0);

      // Same room+day, taught on a different slot.
      final SukoonMergeLearnerV62 otherSlot = SukoonMergeLearnerV62();
      for (int i = 0; i < 3; i++) {
        otherSlot.recordManualChoice(
          roomName: 'النوم',
          label: 'مساءً',
          minute: 1170,
          weekday: DateTime.saturday,
          season: SukoonSeasonV62.summer,
          weather: SukoonWeatherV62.heat,
          timeBucket: SukoonTimeBucketV62.morning,
          presence: SukoonPresenceV62.guests,
          lighting: SukoonLightingV62.daylight,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingResultV62
      r = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62(
        target: _target(),
        source: _source(),
        learner: otherSlot,
        roomName: 'النوم',
        weekday: DateTime.saturday,
        season: SukoonSeasonV62.summer,
        weather: SukoonWeatherV62.heat,
        timeBucket: SukoonTimeBucketV62.morning,
        presence: SukoonPresenceV62.guests,
        lighting: SukoonLightingV62.daylight,
      );
      expect(r.learnedCount, 0);
    });

    test('below ٦٠٠‰ in that octuple the suggestion is not applied', () {
      final SukoonMergeLearnerV62 learner = SukoonMergeLearnerV62();
      // ٢ keep vs ٣ use on Saturday = ٦٠٠‰ exactly → decides.
      // ٢ keep vs ٢ use... build ٥٠٠‰ tie and ٥٧١‰ (٤/٧) cases.
      for (int i = 0; i < 4; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV62.summer,
          weather: SukoonWeatherV62.heat,
          timeBucket: SukoonTimeBucketV62.morning,
          presence: SukoonPresenceV62.guests,
          lighting: SukoonLightingV62.daylight,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      for (int i = 0; i < 3; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV62.summer,
          weather: SukoonWeatherV62.heat,
          timeBucket: SukoonTimeBucketV62.morning,
          presence: SukoonPresenceV62.guests,
          lighting: SukoonLightingV62.daylight,
          resolution: SukoonConflictResolutionV56.useSource,
        );
      }
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLighting(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV62.summer,
              SukoonWeatherV62.heat,
              SukoonTimeBucketV62.morning,
              SukoonPresenceV62.guests,
              SukoonLightingV62.daylight,
            ),
        571,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingResultV62
      below =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: 6,
            season: SukoonSeasonV62.summer,
            weather: SukoonWeatherV62.heat,
            timeBucket: SukoonTimeBucketV62.morning,
            presence: SukoonPresenceV62.guests,
            lighting: SukoonLightingV62.daylight,
          );
      expect(below.learnedCount, 0);

      // One more keep: ٥/٨ = ٦٢٥‰ ≥ ٦٠٠ → learned decides (keep).
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV62.summer,
        weather: SukoonWeatherV62.heat,
        timeBucket: SukoonTimeBucketV62.morning,
        presence: SukoonPresenceV62.guests,
        lighting: SukoonLightingV62.daylight,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingResultV62
      above =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: 6,
            season: SukoonSeasonV62.summer,
            weather: SukoonWeatherV62.heat,
            timeBucket: SukoonTimeBucketV62.morning,
            presence: SukoonPresenceV62.guests,
            lighting: SukoonLightingV62.daylight,
          );
      expect(above.learnedCount, 1);
      expect(above.result.changedCount, 0);
      expect(above.merged.first.enabled, isFalse);
      expect(above.decisions.single.reasonAr, contains('٦٢٥ بالألف'));
    });

    test('exactly ٦٠٠‰ (٣/٥) in same octuple decides; ٥٠٠‰ does not', () {
      final SukoonMergeLearnerV62 learner = SukoonMergeLearnerV62();
      for (int i = 0; i < 3; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV62.summer,
          weather: SukoonWeatherV62.heat,
          timeBucket: SukoonTimeBucketV62.morning,
          presence: SukoonPresenceV62.guests,
          lighting: SukoonLightingV62.daylight,
          resolution: SukoonConflictResolutionV56.useSource,
        );
      }
      for (int i = 0; i < 2; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV62.summer,
          weather: SukoonWeatherV62.heat,
          timeBucket: SukoonTimeBucketV62.morning,
          presence: SukoonPresenceV62.guests,
          lighting: SukoonLightingV62.daylight,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      expect(
        learner
            .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLighting(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV62.summer,
              SukoonWeatherV62.heat,
              SukoonTimeBucketV62.morning,
              SukoonPresenceV62.guests,
              SukoonLightingV62.daylight,
            ),
        600,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingResultV62
      at =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: 6,
            season: SukoonSeasonV62.summer,
            weather: SukoonWeatherV62.heat,
            timeBucket: SukoonTimeBucketV62.morning,
            presence: SukoonPresenceV62.guests,
            lighting: SukoonLightingV62.daylight,
          );
      expect(at.learnedCount, 1);
      expect(at.decisions.single.reasonAr, contains('٦٠٠ بالألف'));
      expect(at.decisions.single.reasonAr, contains('يوجد ضيوف'));
    });

    test('explicit manual resolution always beats the learner', () {
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingResultV62
      r = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62(
        target: _target(),
        source: _source(),
        learner: _taughtLearner(),
        roomName: 'النوم',
        weekday: DateTime.saturday,
        season: SukoonSeasonV62.summer,
        weather: SukoonWeatherV62.heat,
        timeBucket: SukoonTimeBucketV62.morning,
        presence: SukoonPresenceV62.guests,
        lighting: SukoonLightingV62.daylight,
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

  group('SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62 widget', () {
    testWidgets('sheet reason names all eight; override teaches octuple', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SukoonMergeLearnerV62 learner = _taughtLearner();
      final List<
        SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingResultV62
      >
      applied =
          <
            SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingResultV62
          >[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV62.summer,
            weather: SukoonWeatherV62.heat,
            timeBucket: SukoonTimeBucketV62.morning,
            presence: SukoonPresenceV62.guests,
            lighting: SukoonLightingV62.daylight,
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
        find.byKey(const ValueKey<String>('merge-learn-day-open-v62')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('merge-learn-day-sheet-v62')),
        findsOneWidget,
      );
      expect(find.textContaining('تعلّم في غرفة «النوم»'), findsWidgets);
      expect(find.textContaining('خانة «صباحًا ٧:٠٠»'), findsWidgets);
      expect(find.textContaining('يوم السبت'), findsWidgets);
      expect(
        tester
            .getSize(
              find.byKey(
                const ValueKey<String>('merge-learn-day-chip-v62-0-keep'),
              ),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-chip-v62-0-keep')),
      );
      await tester.pump();
      // Nothing is learned until confirm.
      expect(
        learner.keepTargetCountForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        0,
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v62')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v62')),
      );
      await tester.pumpAndSettle();
      expect(applied, hasLength(1));
      expect(applied.single.roomName, 'النوم');
      expect(applied.single.weekday, DateTime.saturday);
      expect(applied.single.weather, SukoonWeatherV62.heat);
      expect(applied.single.timeBucket, SukoonTimeBucketV62.morning);
      expect(applied.single.presence, SukoonPresenceV62.guests);
      expect(applied.single.manualCount, 1);
      expect(applied.single.result.changedCount, 0);
      // Recorded into (النوم، صباحًا، السبت) only — not Sunday.
      expect(
        learner.keepTargetCountForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        1,
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        0,
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLighting(
          'النوم',
          'مساءً',
          1170,
          6,
          SukoonSeasonV62.summer,
          SukoonWeatherV62.heat,
          SukoonTimeBucketV62.morning,
          SukoonPresenceV62.guests,
          SukoonLightingV62.daylight,
        ),
        0,
      );
      expect(learner.totalChoices, 4);
    });

    testWidgets('cancel teaches nothing; defaults never teach', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SukoonMergeLearnerV62 learner = _taughtLearner();
      final List<
        SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingResultV62
      >
      applied =
          <
            SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingResultV62
          >[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV62.summer,
            weather: SukoonWeatherV62.heat,
            timeBucket: SukoonTimeBucketV62.morning,
            presence: SukoonPresenceV62.guests,
            lighting: SukoonLightingV62.daylight,
            onApply: applied.add,
          ),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-open-v62')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-chip-v62-0-keep')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-cancel-v62')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-cancel-v62')),
      );
      await tester.pumpAndSettle();
      expect(applied, isEmpty);
      expect(learner.totalChoices, 3);

      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-open-v62')),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v62')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v62')),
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
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.sunday,
            season: SukoonSeasonV62.summer,
            weather: SukoonWeatherV62.heat,
            timeBucket: SukoonTimeBucketV62.morning,
            presence: SukoonPresenceV62.guests,
            lighting: SukoonLightingV62.daylight,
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
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV62.summer,
            weather: SukoonWeatherV62.heat,
            timeBucket: SukoonTimeBucketV62.evening,
            presence: SukoonPresenceV62.guests,
            lighting: SukoonLightingV62.daylight,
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
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV62.summer,
            weather: SukoonWeatherV62.heat,
            timeBucket: SukoonTimeBucketV62.morning,
            presence: SukoonPresenceV62.home,
            lighting: SukoonLightingV62.daylight,
            onApply: (_) {},
          ),
        ),
      );
      expect(find.textContaining('في المنزل'), findsWidgets);
      expect(find.textContaining('سيحسم التعلّم ٠'), findsOneWidget);
    });
  });

  group('SukoonUndoSwipePreview15V62 widget', () {
    List<SukoonUndoEntryV49> entries() => const <SukoonUndoEntryV49>[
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

    test('compact thresholds 26…390, counter names, preview steps', () {
      expect(SukoonUndoSwipePreview15V62.commitThreshold, 26);
      expect(SukoonUndoSwipePreview15V62.stageThresholds, hasLength(15));
      expect(SukoonUndoSwipePreview15V62.stageThresholds.first, 26);
      expect(SukoonUndoSwipePreview15V62.stageThresholds.last, 390);
      expect(sukoonUndoStageThresholdsV62, <double>[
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
      ]);
      expect(SukoonUndoSwipePreview15V62.maxOffsetPx, lessThan(21));
      expect(sukoonUndoPreviewStepsV62(absDx: 0, available: 15), 1);
      expect(sukoonUndoPreviewStepsV62(absDx: 26, available: 15), 1);
      expect(sukoonUndoPreviewStepsV62(absDx: 27, available: 15), 1);
      expect(sukoonUndoPreviewStepsV62(absDx: 53, available: 15), 2);
      expect(sukoonUndoPreviewStepsV62(absDx: 365, available: 15), 14);
      expect(sukoonUndoPreviewStepsV62(absDx: 391, available: 15), 15);
      expect(sukoonUndoPreviewStepsV62(absDx: 900, available: 15), 15);
      expect(sukoonUndoPreviewStepsV62(absDx: 900, available: 3), 3);
      expect(sukoonUndoPreviewStepsV62(absDx: 900, available: 0), 0);
      expect(sukoonUndoCounterTextV62(stage: 0), '٠/١٥ · جاهز');
      expect(
        sukoonUndoCounterTextV62(stage: 3, actionLabel: 'حذف ٣ ملفات'),
        '٣/١٥ · حذف',
      );
      expect(sukoonUndoCounterTextV62(stage: 13), '١٣/١٥ · الثالثة عشرة');
      expect(sukoonUndoCounterTextV62(stage: 14), '١٤/١٥ · الرابعة عشرة');
      expect(sukoonUndoCounterTextV62(stage: 15), '١٥/١٥ · الخامسة عشرة');
      expect(sukoonUndoCounterTextV62(stage: 99), '١٥/١٥ · الخامسة عشرة');
      expect(sukoonUndoStageNameV62(1), 'الأولى');
      expect(sukoonUndoStageNameV62(14), 'الرابعة عشرة');
      expect(sukoonUndoStageNameV62(15), 'الخامسة عشرة');
      expect(sukoonUndoStageOrdinalNamesArV62, hasLength(16));
    });

    testWidgets(
      'counter always visible naming stage; commits exactly fifteen',
      (WidgetTester tester) async {
        _big(tester);
        final List<int> undoSteps = <int>[];
        await tester.pumpWidget(
          _app(
            SukoonUndoSwipePreview15V62(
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
          find.byKey(const ValueKey<String>('undo-swipe15-counter-v62')),
          findsOneWidget,
        );
        expect(find.text('٠/١٥ · جاهز'), findsOneWidget);

        final Offset start =
            tester.getCenter(
              find.byKey(const ValueKey<String>('undo-swipe-preview15-v62')),
            ) +
            const Offset(220, 0);
        final TestGesture gesture = await tester.startGesture(start);
        await gesture.moveBy(const Offset(-50, 0)); // past ٤٠
        await tester.pump();
        expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
        expect(find.text('١/١٥ · حفظ'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٩٠ > ٨٠
        await tester.pump();
        expect(
          find.textContaining('التراجع خطوتين: حفظ، تصدير'),
          findsOneWidget,
        );
        expect(find.text('٢/١٥ · تصدير'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ١٣٠ > ١٢٠
        await tester.pump();
        expect(find.textContaining('التراجع ٣ خطوات'), findsOneWidget);
        expect(find.text('٣/١٥ · أرشفة'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ١٧٠
        await tester.pump();
        expect(find.text('٤/١٥ · ضغط'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٢١٠
        await tester.pump();
        expect(find.text('٥/١٥ · تسمية'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٢٥٠
        await tester.pump();
        expect(find.text('٦/١٥ · حذف'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٢٩٠
        await tester.pump();
        expect(find.text('٧/١٥ · نقل'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٣٣٠
        await tester.pump();
        expect(find.text('٨/١٥ · إنشاء'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٣٧٠
        await tester.pump();
        expect(find.text('٩/١٥ · إعدادات'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٤١٠ > ٤٠٠
        await tester.pump();
        expect(find.text('١٠/١٥ · حرارة'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٣٩٠ > ٣٦٣
        await tester.pump();
        expect(find.text('١١/١٥ · فتح'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٤٢٤ > ٣٩٦
        await tester.pump();
        expect(find.text('١٢/١٥ · بدء'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٤٥٨ > ٤٢٩
        await tester.pump();
        expect(find.text('١٣/١٥ · تهيئة'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٤١٤ > ٣٩٢
        await tester.pump();
        expect(find.text('١٤/١٥ · نسخ'), findsOneWidget);
        await gesture.moveBy(const Offset(-26, 0)); // ٤٤٠ > ٣٩٠
        await tester.pump();
        expect(find.text('١٥/١٥ · مزامنة'), findsOneWidget);
        final Text preview = tester.widget<Text>(
          find.byKey(const ValueKey<String>('undo-swipe15-preview-text-v62')),
        );
        expect(
          preview.data,
          'التراجع ١٥ خطوات: حفظ، تصدير، أرشفة، ضغط، تسمية، حذف، '
          'نقل، إنشاء، إعدادات، حرارة، فتح، بدء، تهيئة، نسخ، مزامنة',
        );
        expect(preview.maxLines, lessThanOrEqualTo(3));
        expect(
          find.byKey(const ValueKey<String>('undo-swipe15-mini-dots-v62')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await gesture.up();
        await tester.pump();
        // Commits exactly the previewed count.
        expect(undoSteps, <int>[15]);
        expect(find.text('٠/١٥ · جاهز'), findsOneWidget);
      },
    );

    testWidgets('semantics names the stage: المرحلة X من ١٥', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview15V62(
            entries: entries(),
            onUndoSteps: (_) {},
            onRedoSteps: (_) {},
          ),
          width: 500,
        ),
      );
      expect(
        find.bySemanticsLabel(RegExp('المرحلة ٠ من ١٥: جاهز')),
        findsWidgets,
      );
      final Offset start =
          tester.getCenter(
            find.byKey(const ValueKey<String>('undo-swipe-preview15-v62')),
          ) +
          const Offset(220, 0);
      final TestGesture gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(-100, 0)); // stage ٣
      await tester.pump();
      expect(find.text('٣/١٥ · أرشفة'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('المرحلة ٣ من ١٥: أرشفة')),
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
          SukoonUndoSwipePreview15V62(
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
      expect(find.text('٠/١٥ · جاهز'), findsOneWidget);
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview15-v62')),
      );
      TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-26, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(undoSteps, isEmpty);
      expect(find.text('٠/١٥ · جاهز'), findsOneWidget);

      gesture = await tester.startGesture(center + const Offset(220, 0));
      await gesture.moveBy(const Offset(-460, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوتين: نقل، إنشاء'), findsOneWidget);
      expect(find.text('٢/١٥ · إنشاء'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[2]);
    });

    testWidgets('redo is the reverse swipe, up to fifteen, counter named', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> redoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview15V62(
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
      expect(find.text('٠/١٥ · جاهز'), findsOneWidget);
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview15-v62')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(220, 0),
      );
      await gesture.moveBy(const Offset(100, 0)); // stage ٣ redo
      await tester.pump();
      expect(find.textContaining('الإعادة ٣ خطوات'), findsOneWidget);
      expect(find.text('٣/١٥ · أرشفة'), findsOneWidget);
      await gesture.moveBy(const Offset(330, 0)); // ٤٦٠ > ٤٢٩
      await tester.pump();
      expect(find.textContaining('الإعادة ١٥ خطوات'), findsOneWidget);
      expect(find.text('١٥/١٥ · مزامنة'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(redoSteps, <int>[15]);
      expect(find.text('٠/١٥ · جاهز'), findsOneWidget);
    });

    testWidgets('LTR mirrors; keyboard commits one step each way', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview15V62(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
          width: 500,
          rtl: false,
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview15-v62')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(100, 0),
      );
      await gesture.moveBy(const Offset(50, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
      expect(find.text('١/١٥ · حفظ'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[1]);

      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe-preview15-v62')),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(undoSteps, <int>[1, 1]);

      final List<int> rtlUndo = <int>[];
      final List<int> rtlRedo = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview15V62(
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
        find.byKey(const ValueKey<String>('undo-swipe-preview15-v62')),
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
              find.byKey(const ValueKey<String>('undo-swipe15-undo-v62')),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe15-undo-v62')),
      );
      await tester.pump();
      expect(rtlUndo, <int>[1, 1]);
    });
  });

  group('SukoonControlAuditV62', () {
    test('version stamp and audit clears the ≤٥/٣٠ gate', () {
      expect(sukoonControlsV62Version, '62.0.0');
      expect(SukoonControlAuditV62.controlNames, hasLength(4));
      expect(SukoonControlAuditV62.check().passed, isTrue);
      expect(SukoonControlAuditV62.check().totalPoints, lessThanOrEqualTo(5));
      expect(
        SukoonControlAuditV62.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isTrue,
      );
      expect(
        SukoonControlAuditV62.passes(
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
