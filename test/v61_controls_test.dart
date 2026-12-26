import 'dart:convert' show jsonDecode;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
// Public export on purpose: the sheets open through the fork's
// showModalBottomSheet, which needs the fork MaterialApp's
// localizations — exactly how the demo screens host these controls.
import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v61 controls gen 22 — pure twelve-room transition
// (٦+٦ rows, all / some / none, pending, done, midnight wrap),
// eleven-file bundle (README + CHANGELOG + CONTRIBUTING +
// SECURITY + CODE_OF_CONDUCT + SUPPORT + GOVERNANCE +
// FUNDING.yml commented template + CSV + report + manifest,
// fingerprints cover FUNDING.yml, verify catches
// tamper/missing), per (room, slot, weekday, season, weather,
// time bucket, presence) learner + learned merge (≥٦٠٠‰ same
// septuple decides, presence isolation — guests never inherit
// home), twelve-room island widget, bundle sheet, merge sheet,
// undo ١–١٤ compact stages with counter + mini dots, audit.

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

/// Twelve rooms, all inside their ramps at ٧:٤٥ (minute ٤٦٥);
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
/// صيف، حر، فترة الصباح، يوجد ضيوف) only — ١٠٠٠‰ in that septuple,
/// nothing anywhere else.
SukoonMergeLearnerV61 _taughtLearner() {
  final SukoonMergeLearnerV61 learner = SukoonMergeLearnerV61();
  for (int i = 0; i < 3; i++) {
    learner.recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      weekday: DateTime.saturday,
      season: SukoonSeasonV61.summer,
      weather: SukoonWeatherV61.heat,
      timeBucket: SukoonTimeBucketV61.morning,
      presence: SukoonPresenceV61.guests,
      resolution: SukoonConflictResolutionV56.useSource,
    );
  }
  return learner;
}

SukoonExportBundleFundingV61 _bundle() => sukoonCompareBundleFundingV61(
  title: 'مقارنة الاستهلاك',
  periods: _periods(),
  rangeStart: 20,
  rangeEnd: 80,
  unit: 'واط',
);

void main() {
  group('sukoonTwelveRoomTransitionV61 pure', () {
    test('balanced row sizes: ١٢ is exactly ٦+٦', () {
      expect(sukoonTwelveRoomRowSizesV61(12), <int>[6, 6]);
      expect(sukoonTwelveRoomRowSizesV61(11), <int>[6, 5]);
      expect(sukoonTwelveRoomRowSizesV61(10), <int>[5, 5]);
      expect(sukoonTwelveRoomRowSizesV61(9), <int>[5, 4]);
      expect(sukoonTwelveRoomRowSizesV61(8), <int>[4, 4]);
      expect(sukoonTwelveRoomRowSizesV61(7), <int>[4, 3]);
      expect(sukoonTwelveRoomRowSizesV61(6), <int>[6]);
      expect(sukoonTwelveRoomRowSizesV61(5), <int>[5]);
      expect(sukoonTwelveRoomRowSizesV61(3), <int>[3]);
      expect(sukoonTwelveRoomRowSizesV61(1), <int>[1]);
      expect(sukoonTwelveRoomRowSizesV61(0), isEmpty);
      expect(sukoonTwelveRoomRowSizesV61(13), <int>[5, 4, 4]);
    });

    test('all twelve transitioning together at ٧:٤٥, rows ٦+٦', () {
      final SukoonTwelveRoomTransitionV61 r = sukoonTwelveRoomTransitionV61(
        rooms: _rooms(),
        nowMinute: 465,
      );
      expect(r.states, hasLength(12));
      expect(r.rowSizes, <int>[6, 6]);
      expect(r.rows, hasLength(2));
      expect(r.rows[0], hasLength(6));
      expect(r.rows[1], hasLength(6));
      expect(r.rows[0].first.room.name, 'المعيشة');
      expect(r.rows[0].last.room.name, 'غرفة الضيوف الكبيرة');
      expect(r.rows[1].first.room.name, 'المخزن');
      expect(r.rows[1].last.room.name, 'الدراسة');
      expect(r.transitioningCount, 12);
      expect(r.allTogether, isTrue);
      expect(r.anyTransitioning, isTrue);
      expect(r.summary, 'الغرف الاثنتا عشرة تنتقل الآن معًا');
      expect(r.summaryAr, r.summary);
      expect(
        sukoonTwelveRoomSummaryV61(rooms: _rooms(), nowMinute: 465),
        'الغرف الاثنتا عشرة تنتقل الآن معًا',
      );
      // المعيشة: ٤٥/٦٠ through ٢٠→٢٤ = ٢٣٫٠°.
      expect(r.states[0].progress, closeTo(0.75, 1e-9));
      expect(r.states[0].currentTemp, closeTo(23, 1e-9));
      expect(r.states[0].line, 'المعيشة: صباح ← عمل · ٢٣٫٠°');
      expect(r.averageProgress, greaterThan(0));
      expect(r.finishingSoonest, isNotNull);
    });

    test('some transitioning names them; pending and done honest', () {
      final SukoonTwelveRoomTransitionV61 early = sukoonTwelveRoomTransitionV61(
        rooms: _rooms(),
        nowMinute: 300,
      );
      expect(early.transitioningCount, 0);
      expect(early.allTogether, isFalse);
      expect(early.summary, contains('لا انتقال الآن'));
      expect(early.summary, contains('المطبخ'));

      final SukoonTwelveRoomTransitionV61 late = sukoonTwelveRoomTransitionV61(
        rooms: _rooms(),
        nowMinute: 900,
      );
      expect(late.transitioningCount, 0);
      expect(late.summary, 'اكتمل انتقال كل الغرف');
      expect(late.averageProgress, 1);

      final SukoonTwelveRoomTransitionV61 some = sukoonTwelveRoomTransitionV61(
        rooms: _rooms(),
        nowMinute: 445,
      );
      expect(some.anyTransitioning, isTrue);
      expect(some.allTogether, isFalse);
      expect(some.summary, contains('تنتقل'));
      expect(some.summary, contains('من ١٢ غرف الآن'));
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
      final SukoonTwelveRoomTransitionV61 r = sukoonTwelveRoomTransitionV61(
        rooms: night,
        nowMinute: 15,
      );
      expect(r.states[0].inTransition, isTrue);
      expect(r.states[0].progress, closeTo(0.75, 1e-9));
      expect(r.states[1].isPending, isTrue);
      final SukoonTwelveRoomTransitionV61 after = sukoonTwelveRoomTransitionV61(
        rooms: night,
        nowMinute: 90,
      );
      expect(after.states[1].isDone, isTrue);
      expect(after.states[1].inTransition, isFalse);

      final SukoonTwelveRoomTransitionV61 empty = sukoonTwelveRoomTransitionV61(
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

  group('SukoonTwelveRoomLiveIslandV61 widget', () {
    testWidgets('twelve cells balanced ٦+٦ ≥٤٨px; tap names room in full', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> taps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonTwelveRoomLiveIslandV61(
            rooms: _rooms(),
            nowMinute: 465,
            onRoomTap: taps.add,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('الغرف الاثنتا عشرة تنتقل الآن معًا'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('twelve-room-cells-row-v61-0')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('twelve-room-cells-row-v61-1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('twelve-room-cells-row-v61-2')),
        findsNothing,
      );
      for (int i = 0; i < 12; i++) {
        final Finder cell = find.byKey(
          ValueKey<String>('twelve-room-cell-v61-$i'),
        );
        expect(cell, findsOneWidget);
        final Size size = tester.getSize(cell);
        expect(size.height, greaterThanOrEqualTo(48), reason: 'cell $i height');
        expect(size.width, greaterThanOrEqualTo(48), reason: 'cell $i width');
        expect(
          find.byKey(ValueKey<String>('twelve-room-progress-v61-$i')),
          findsOneWidget,
        );
      }
      // Balanced ٦+٦: cells ٠–٥ share a top, cells ٦–١١ below them.
      double topOf(int i) => tester
          .getTopLeft(find.byKey(ValueKey<String>('twelve-room-cell-v61-$i')))
          .dy;
      double widthOf(int i) => tester
          .getSize(find.byKey(ValueKey<String>('twelve-room-cell-v61-$i')))
          .width;
      expect(topOf(1), topOf(0));
      expect(topOf(5), topOf(0));
      expect(topOf(6), greaterThan(topOf(0)));
      expect(topOf(11), topOf(6));
      expect(widthOf(11), closeTo(widthOf(0), 0.5));
      expect(widthOf(5), closeTo(widthOf(0), 0.5));
      // Name + temp + percent on the cell; abbreviated long name.
      expect(find.text('٢٣٫٠°'), findsOneWidget);
      expect(find.text('٧٥٪'), findsOneWidget);
      expect(find.text('الضي…'), findsOneWidget);
      expect(find.textContaining('المحددة: المعيشة'), findsOneWidget);
      final Size island = tester.getSize(
        find.byKey(const ValueKey<String>('twelve-room-island-v61')),
      );
      expect(island.width, closeTo(350 * 0.92, 0.5));

      await tester.tap(
        find.byKey(const ValueKey<String>('twelve-room-cell-v61-5')),
      );
      await tester.pump();
      expect(taps, <int>[5]);
      expect(
        find.textContaining('المحددة: غرفة الضيوف الكبيرة'),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('twelve-room-cell-v61-7')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7]);
      expect(find.textContaining('المحددة: الشرفة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('twelve-room-cell-v61-9')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9]);
      expect(find.textContaining('المحددة: الحديقة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('twelve-room-cell-v61-10')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10]);
      expect(find.textContaining('المحددة: المكتبة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('twelve-room-cell-v61-11')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10, 11]);
      expect(find.textContaining('المحددة: الدراسة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('twelve-room-cell-v61-7')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10, 11, 7]);
      // Keyboard: Enter re-activates the focused cell.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10, 11, 7, 7]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dark + pending rooms render without overflow at ٣٩٠', (
      WidgetTester tester,
    ) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonTwelveRoomLiveIslandV61(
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
        find.byKey(const ValueKey<String>('twelve-room-island-v61')),
      );
      expect(island.width, lessThanOrEqualTo(390));
    });
  });

  group('sukoonCompareBundleFundingV61 pure', () {
    test('eleven files in order, FUNDING included, all agreeing', () {
      final SukoonExportBundleFundingV61 bundle = _bundle();
      expect(bundle.files, hasLength(11));
      expect(bundle.filenames, <String>[
        'README.md',
        'CHANGELOG.md',
        'CONTRIBUTING.md',
        'SECURITY.md',
        'CODE_OF_CONDUCT.md',
        'SUPPORT.md',
        'GOVERNANCE.md',
        'FUNDING.yml',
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
      expect(bundle.changelog.content, contains('٦١٫٠٫٠'));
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
      expect(bundle.governance.content, contains('# الحوكمة'));
      expect(bundle.governance.content, contains('وسم سلامة'));
      expect(bundle.governance.content, contains('ليست توقيعًا رقميًا'));

      final Map<String, Object?> manifest = bundle.manifestMap;
      expect(manifest['schema'], 'sukoon.compare-bundle/61');
      expect(manifest['security'], 'SECURITY.md');
      expect(manifest['codeOfConduct'], 'CODE_OF_CONDUCT.md');
      expect(manifest['support'], 'SUPPORT.md');
      expect(manifest['governance'], 'GOVERNANCE.md');
      expect(manifest['funding'], 'FUNDING.yml');
      expect(manifest['checksumAlgorithm'], 'fnv1a-32');
      expect(manifest['shareBasisPointsTotal'], 10000);
      expect(manifest['totalInRange'], 6);
      final List<Object?> files = manifest['files']! as List<Object?>;
      expect(files, hasLength(11));
      // Fingerprints cover FUNDING.yml with matching bytes/checksum.
      final Map<dynamic, dynamic> fundingEntry = files
          .whereType<Map<dynamic, dynamic>>()
          .firstWhere((Map<dynamic, dynamic> e) => e['name'] == 'FUNDING.yml');
      expect(
        fundingEntry['checksum'],
        sukoonBundleChecksumV61(bundle.funding.content),
      );
      expect(
        fundingEntry['bytes'],
        sukoonBundleBytesV61(bundle.funding.content),
      );
      expect(sukoonVerifyBundleManifestV61(bundle), isEmpty);
      // Manifest is valid JSON on its own.
      expect(jsonDecode(bundle.manifestJson), isA<Map<dynamic, dynamic>>());
    });

    test('SECURITY.md: integrity-not-signature + reporting, Arabic', () {
      final SukoonExportBundleFundingV61 bundle = sukoonCompareBundleFundingV61(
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
      expect(sukoonVerifyBundleManifestV61(bundle), isEmpty);

      // Without a contact, reporting goes through the host channel.
      expect(_bundle().security.content, contains('قناة الدعم'));
    });

    test('SUPPORT.md: help + issue reporting + integrity note, Arabic', () {
      final SukoonExportBundleFundingV61 bundle = sukoonCompareBundleFundingV61(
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
      expect(sukoonVerifyBundleManifestV61(bundle), isEmpty);
      // Without a contact, help goes through the host channel.
      expect(_bundle().support.content, contains('قناة دعم التطبيق'));
      expect(_bundle().support.content, contains('SUPPORT.md'));
    });

    test('GOVERNANCE.md: decision rights + integrity note, Arabic', () {
      final SukoonExportBundleFundingV61 bundle = sukoonCompareBundleFundingV61(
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
      expect(sukoonVerifyBundleManifestV61(bundle), isEmpty);
      // Without a contact, decisions go through the host channel.
      expect(_bundle().governance.content, contains('قناة التطبيق المضيف'));
      expect(_bundle().governance.content, contains('GOVERNANCE.md'));
    });

    test('FUNDING.yml: commented template, no invented accounts', () {
      final SukoonExportBundleFundingV61 bundle = sukoonCompareBundleFundingV61(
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
      expect(sukoonVerifyBundleManifestV61(bundle), isEmpty);
      expect(_bundle().funding.content, contains('Sponsor'));
    });

    test('verify catches tampered/missing FUNDING and every doc', () {
      final SukoonExportBundleFundingV61 bundle = _bundle();
      SukoonExportBundleFundingV61 rebuild(
        List<SukoonBundleFileV56> files, [
        String? manifestJson,
      ]) => SukoonExportBundleFundingV61(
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
        'data.csv',
        'report.md',
      ]) {
        final List<SukoonBundleFileV56> tampered = <SukoonBundleFileV56>[
          for (final SukoonBundleFileV56 f in bundle.files)
            f.name == doc ? f.copyWith(content: '${f.content}عبث') : f,
        ];
        expect(
          sukoonVerifyBundleManifestV61(rebuild(tampered)),
          contains('بصمة مختلفة: $doc'),
          reason: 'tampered $doc',
        );
        final List<SukoonBundleFileV56> missing = <SukoonBundleFileV56>[
          for (final SukoonBundleFileV56 f in bundle.files)
            if (f.name != doc) f,
        ];
        expect(
          sukoonVerifyBundleManifestV61(rebuild(missing)),
          contains('ملف مفقود: $doc'),
          reason: 'missing $doc',
        );
      }
      // Missing manifest file itself is reported too.
      expect(
        sukoonVerifyBundleManifestV61(
          rebuild(<SukoonBundleFileV56>[
            for (final SukoonBundleFileV56 f in bundle.files)
              if (f.name != 'manifest.json') f,
          ]),
        ),
        contains('ملف مفقود: manifest.json'),
      );
      // Unreadable manifest never throws.
      expect(
        sukoonVerifyBundleManifestV61(rebuild(bundle.files, 'ليس JSON')),
        <String>['البيان غير قابل للقراءة'],
      );
    });

    test('deterministic; zero range gives zero shares; throws', () {
      expect(_bundle(), _bundle());
      expect(_bundle().manifestJson, _bundle().manifestJson);
      expect(_bundle().security.content, _bundle().security.content);

      final SukoonExportBundleFundingV61 empty = sukoonCompareBundleFundingV61(
        title: 'فارغة',
        periods: _periods(),
        rangeStart: 200,
        rangeEnd: 300,
        unit: 'واط',
      );
      expect(empty.manifestMap['shareBasisPointsTotal'], 0);
      expect(sukoonVerifyBundleManifestV61(empty), isEmpty);

      expect(
        () => sukoonCompareBundleFundingV61(
          title: '  ',
          periods: _periods(),
          rangeStart: 0,
          rangeEnd: 1,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        () => sukoonCompareBundleFundingV61(
          title: 'مقارنة',
          periods: _periods(),
          rangeStart: 10,
          rangeEnd: 1,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        SukoonRangeCompareBundleFundingV61.sharesBasisPoints(<int>[1, 1, 1]),
        <int>[3334, 3333, 3333],
      );
    });
  });

  group('SukoonRangeCompareBundleFundingV61 widget', () {
    testWidgets('sheet previews FUNDING + verify, exports eleven files', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<SukoonExportBundleFundingV61> exported =
          <SukoonExportBundleFundingV61>[];
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleFundingV61(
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
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v61')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v61')),
        findsOneWidget,
      );
      expect(find.textContaining('sukoon.compare-bundle/61'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('range-sheet-readme-v61')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-security-v61')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-support-v61')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-governance-v61')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-funding-v61')),
        findsOneWidget,
      );
      expect(find.textContaining('SECURITY.md'), findsWidgets);
      expect(find.textContaining('ليست توقيعًا رقميًا'), findsWidgets);
      expect(
        find.byKey(const ValueKey<String>('range-sheet-verify-v61')),
        findsOneWidget,
      );
      expect(find.textContaining('التحقق من البيان: سليم'), findsOneWidget);
      expect(
        find.textContaining(
          'README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md + '
          'CODE_OF_CONDUCT.md + SUPPORT.md + GOVERNANCE.md + '
          'FUNDING.yml + data.csv + report.md + manifest.json',
        ),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v61')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-export-v61')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-export-v61')),
      );
      await tester.pump();
      expect(exported, hasLength(1));
      expect(exported.single.files, hasLength(11));
      expect(exported.single.filenames[3], 'SECURITY.md');
      expect(exported.single.filenames[4], 'CODE_OF_CONDUCT.md');
      expect(exported.single.filenames[5], 'SUPPORT.md');
      expect(exported.single.filenames[6], 'GOVERNANCE.md');
      expect(exported.single.filenames[7], 'FUNDING.yml');
      expect(exported.single.filenames, hasLength(11));
      expect(exported.single.filenames[8], 'data.csv');
      expect(exported.single.filenames[9], 'report.md');
      expect(exported.single.filenames[10], 'manifest.json');
      expect(sukoonVerifyBundleManifestV61(exported.single), isEmpty);

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v61')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v61')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v61')),
        findsNothing,
      );
      expect(find.text('٢١ – ٨٠ واط'), findsOneWidget);
      expect(
        find.byKey(
          const ValueKey<String>('range-compare-bundle-filenames-v61'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('cancel discards the draft range', (WidgetTester tester) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleFundingV61(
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
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v61')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v61')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v61')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v61')),
      );
      await tester.pumpAndSettle();
      expect(find.text('٢٠ – ٨٠ واط'), findsOneWidget);
    });
  });

  group('SukoonMergeLearnerV61 pure', () {
    test('weekday names and wrapping', () {
      expect(sukoonWeekdayNameArV61(DateTime.monday), 'الاثنين');
      expect(sukoonWeekdayNameArV61(DateTime.saturday), 'السبت');
      expect(sukoonWeekdayNameArV61(DateTime.sunday), 'الأحد');
      expect(sukoonNormalizeWeekdayV61(8), 1);
      expect(sukoonNormalizeWeekdayV61(0), 7);
      expect(sukoonWeekdayNamesArV61, hasLength(7));
    });

    test('separate confidence/history per (room, slot, day, season, weather, time, presence)', () {
      final SukoonMergeLearnerV61 learner = _taughtLearner();
      // The taught septuple: النوم + صباحًا ٧:٠٠ + السبت + صيف + حر + صباح + ضيوف.
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        3,
      );
      expect(
        learner.useSourceCountForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        3,
      );
      expect(
        learner.confidencePermilleForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        1000,
      );
      expect(
        learner.preferredResolutionForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        SukoonConflictResolutionV56.useSource,
      );
      // Isolation: other day, other slot, other room — all empty.
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        0,
        reason: 'Sunday never inherits Saturday',
      );
      expect(
        learner.confidencePermilleForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          5,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        0,
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'مساءً',
          1170,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        0,
        reason: 'another slot same day',
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          480,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        0,
        reason: 'same label, another minute',
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresence(
          'المعيشة',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        0,
        reason: 'another room',
      );
      expect(
        learner.preferredResolutionForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        isNull,
      );
      // Season isolation: winter never inherits summer.
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.winter,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        0,
        reason: 'another season same room+slot+day',
      );
      expect(sukoonSeasonForMonthV61(1), SukoonSeasonV61.winter);
      expect(sukoonSeasonForMonthV61(7), SukoonSeasonV61.summer);
      expect(sukoonSeasonNameArV61(SukoonSeasonV61.autumn), 'الخريف');
      expect(sukoonWeatherNameArV61(SukoonWeatherV61.clear), 'صافٍ');
      expect(sukoonWeatherNameArV61(SukoonWeatherV61.cloudy), 'غائم');
      expect(sukoonWeatherNameArV61(SukoonWeatherV61.rain), 'ممطر');
      expect(sukoonWeatherNameArV61(SukoonWeatherV61.heat), 'حار');
      expect(sukoonWeatherNameArV61(SukoonWeatherV61.cold), 'بارد');
      // Weather isolation: rain never inherits heat, same septuple
      // otherwise (room + slot + day + season identical).
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.rain,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        0,
        reason: 'another weather same room+slot+day+season',
      );
      expect(
        learner.historyForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.rain,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        isEmpty,
      );
      expect(
        learner.explanationArForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.rain,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        contains('بطقس ممطر'),
      );
      // Time-bucket isolation: the same septuple decided in the
      // evening bucket never inherits the morning bucket.
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.evening,
          SukoonPresenceV61.guests,
        ),
        0,
        reason: 'another time bucket same room+slot+day+season+weather',
      );
      expect(
        learner.confidencePermilleForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.night,
          SukoonPresenceV61.guests,
        ),
        0,
      );
      expect(
        learner.historyForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.evening,
          SukoonPresenceV61.guests,
        ),
        isEmpty,
      );
      expect(
        learner.explanationArForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.evening,
          SukoonPresenceV61.guests,
        ),
        contains('المساء'),
      );
      expect(sukoonTimeBucketNameArV61(SukoonTimeBucketV61.dawn), 'الفجر');
      expect(sukoonTimeBucketNameArV61(SukoonTimeBucketV61.morning), 'الصباح');
      expect(sukoonTimeBucketNameArV61(SukoonTimeBucketV61.noon), 'الظهيرة');
      expect(sukoonTimeBucketNameArV61(SukoonTimeBucketV61.afternoon), 'العصر');
      expect(sukoonTimeBucketNameArV61(SukoonTimeBucketV61.evening), 'المساء');
      expect(sukoonTimeBucketNameArV61(SukoonTimeBucketV61.night), 'الليل');
      expect(sukoonTimeBucketForMinuteV61(420), SukoonTimeBucketV61.morning);
      expect(sukoonTimeBucketForMinuteV61(1140), SukoonTimeBucketV61.evening);
      expect(sukoonTimeBucketForMinuteV61(1380), SukoonTimeBucketV61.night);
      expect(
        learner.historyForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        hasLength(3),
      );
      expect(
        learner.historyForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        isEmpty,
      );
      expect(
        learner.historyForRoomDaySeasonWeatherTimePresence(
          'النوم',
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        hasLength(3),
      );
      expect(
        learner.historyForRoomDaySeasonWeatherTimePresence(
          'النوم',
          7,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        isEmpty,
      );
      expect(learner.learnedRooms, <String>['النوم']);
      expect(learner.learnedWeekdaysForRoom('النوم'), <int>[6]);
      expect(
        learner.learnedSlotsForRoomDaySeasonWeatherTimePresence(
          'النوم',
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        <String>['صباحًا@420'],
      );
      expect(
        learner.learnedSlotsForRoomDaySeasonWeatherTimePresence(
          'النوم',
          7,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        isEmpty,
      );
      expect(learner.totalChoices, 3);
      expect(learner.history.first.weekdayName, 'السبت');
      expect(learner.history.first.line, contains('يوم السبت'));
      expect(learner.history.first.line, contains('الصيف'));
      expect(learner.history.first.line, contains('طقس حار'));
      expect(learner.history.first.weather, SukoonWeatherV61.heat);
      expect(learner.history.first.weatherName, 'حار');
      expect(learner.history.first.timeBucket, SukoonTimeBucketV61.morning);
      expect(learner.history.first.timeBucketName, 'الصباح');
      expect(learner.history.first.line, contains('الصباح'));
      expect(learner.history.first.presence, SukoonPresenceV61.guests);
      expect(learner.history.first.presenceName, 'يوجد ضيوف');
      expect(learner.history.first.line, contains('يوجد ضيوف'));
      expect(sukoonPresenceNameArV61(SukoonPresenceV61.home), 'في المنزل');
      expect(sukoonPresenceNameArV61(SukoonPresenceV61.away), 'خارج المنزل');
      expect(sukoonPresenceNameArV61(SukoonPresenceV61.guests), 'يوجد ضيوف');
      expect(sukoonPresenceNameArV61(SukoonPresenceV61.sleeping), 'نوم');
      expect(sukoonPresenceNamesArV61, hasLength(4));
      // Presence isolation: home / away / sleeping never inherit guests.
      for (final SukoonPresenceV61 other in <SukoonPresenceV61>[
        SukoonPresenceV61.home,
        SukoonPresenceV61.away,
        SukoonPresenceV61.sleeping,
      ]) {
        expect(
          learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresence(
            'النوم',
            'صباحًا',
            420,
            6,
            SukoonSeasonV61.summer,
            SukoonWeatherV61.heat,
            SukoonTimeBucketV61.morning,
            other,
          ),
          0,
          reason: '$other never inherits guests',
        );
        expect(
          learner.confidencePermilleForRoomSlotDaySeasonWeatherTimePresence(
            'النوم',
            'صباحًا',
            420,
            6,
            SukoonSeasonV61.summer,
            SukoonWeatherV61.heat,
            SukoonTimeBucketV61.morning,
            other,
          ),
          0,
        );
        expect(
          learner.historyForRoomSlotDaySeasonWeatherTimePresence(
            'النوم',
            'صباحًا',
            420,
            6,
            SukoonSeasonV61.summer,
            SukoonWeatherV61.heat,
            SukoonTimeBucketV61.morning,
            other,
          ),
          isEmpty,
        );
      }
      expect(
        learner.learnedPresencesForRoomDaySeasonWeatherTime(
          'النوم',
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
        ),
        <SukoonPresenceV61>[SukoonPresenceV61.guests],
      );
      expect(
        learner.explanationArForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.home,
        ),
        contains('في المنزل'),
      );

      final String explanation = learner
          .explanationArForRoomSlotDaySeasonWeatherTimePresence(
            'النوم',
            'صباحًا',
            420,
            6,
            SukoonSeasonV61.summer,
            SukoonWeatherV61.heat,
            SukoonTimeBucketV61.morning,
            SukoonPresenceV61.guests,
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
        learner.explanationArForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        contains('لم يتعلّم'),
      );
      expect(
        learner.explanationArForRoomDaySeasonWeatherTimePresence(
          'النوم',
          7,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        contains('يوم الأحد'),
      );
    });

    test('a tie in one septuple teaches nothing there', () {
      final SukoonMergeLearnerV61 learner = SukoonMergeLearnerV61();
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV61.summer,
        weather: SukoonWeatherV61.heat,
        timeBucket: SukoonTimeBucketV61.morning,
        presence: SukoonPresenceV61.guests,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV61.summer,
        weather: SukoonWeatherV61.heat,
        timeBucket: SukoonTimeBucketV61.morning,
        presence: SukoonPresenceV61.guests,
        resolution: SukoonConflictResolutionV56.useSource,
      );
      expect(
        learner.confidencePermilleForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        500,
      );
      expect(
        learner.preferredResolutionForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        isNull,
      );
      expect(
        learner.explanationArForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        contains('تعادل'),
      );
    });

    test(
      'clear septuple / clear room-day-presence forget only their scope',
      () {
        final SukoonMergeLearnerV61 learner = _taughtLearner();
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 7,
          season: SukoonSeasonV61.summer,
          weather: SukoonWeatherV61.heat,
          timeBucket: SukoonTimeBucketV61.morning,
          presence: SukoonPresenceV61.guests,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
        learner.clearRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        );
        expect(
          learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresence(
            'النوم',
            'صباحًا',
            420,
            6,
            SukoonSeasonV61.summer,
            SukoonWeatherV61.heat,
            SukoonTimeBucketV61.morning,
            SukoonPresenceV61.guests,
          ),
          0,
        );
        expect(
          learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresence(
            'النوم',
            'صباحًا',
            420,
            7,
            SukoonSeasonV61.summer,
            SukoonWeatherV61.heat,
            SukoonTimeBucketV61.morning,
            SukoonPresenceV61.guests,
          ),
          1,
        );
        learner.clearRoomDaySeasonWeatherTimePresence(
          'النوم',
          7,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        );
        expect(learner.totalChoices, 0);
        expect(learner.learnedRooms, isEmpty);
      },
    );
  });

  group('sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61 pure', () {
    test('≥٦٠٠‰ in same septuple decides, reason names all seven', () {
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceResultV61
      r = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61(
        target: _target(),
        source: _source(),
        learner: _taughtLearner(),
        roomName: 'النوم',
        weekday: DateTime.saturday,
        season: SukoonSeasonV61.summer,
        weather: SukoonWeatherV61.heat,
        timeBucket: SukoonTimeBucketV61.morning,
        presence: SukoonPresenceV61.guests,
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
      expect(r.decisions.single.reasonAr, contains('١٠٠٠ بالألف'));
      expect(r.season, SukoonSeasonV61.summer);
      expect(r.weather, SukoonWeatherV61.heat);
      expect(r.weatherName, 'حار');
      expect(r.timeBucket, SukoonTimeBucketV61.morning);
      expect(r.timeBucketName, 'الصباح');
      expect(r.presence, SukoonPresenceV61.guests);
      expect(r.presenceName, 'يوجد ضيوف');
      // useSource won: merged صباحًا is on/٢٢, رياضة added.
      expect(r.result.changedCount, 1);
      expect(r.result.addedCount, 1);
      expect(r.merged.first.enabled, isTrue);
      expect(r.merged.first.temp, 22);
      expect(r.summaryAr, contains('يوم السبت'));
      expect(r.summaryAr, contains('يوجد ضيوف'));
    });

    test('another presence, time bucket, weather, season, day, slot or room never decides', () {
      // Same room+slot, Sunday: Saturday's learning must not leak.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceResultV61
      sunday =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.sunday,
            season: SukoonSeasonV61.summer,
            weather: SukoonWeatherV61.heat,
            timeBucket: SukoonTimeBucketV61.morning,
            presence: SukoonPresenceV61.guests,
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
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceResultV61
      rainy =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV61.summer,
            weather: SukoonWeatherV61.rain,
            timeBucket: SukoonTimeBucketV61.morning,
            presence: SukoonPresenceV61.guests,
          );
      expect(rainy.learnedCount, 0);
      expect(
        rainy.decisions.single.rule,
        isNot(SukoonMergeAutoRuleV56.learnedPreference),
      );
      // Same septuple but winter season: also isolated.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceResultV61
      winter =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV61.winter,
            weather: SukoonWeatherV61.heat,
            timeBucket: SukoonTimeBucketV61.morning,
            presence: SukoonPresenceV61.guests,
          );
      expect(winter.learnedCount, 0);

      // Same septuple but evening time bucket: morning learning
      // must not leak across time buckets.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceResultV61
      evening =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV61.summer,
            weather: SukoonWeatherV61.heat,
            timeBucket: SukoonTimeBucketV61.evening,
            presence: SukoonPresenceV61.guests,
          );
      expect(evening.learnedCount, 0);
      expect(
        evening.decisions.single.rule,
        isNot(SukoonMergeAutoRuleV56.learnedPreference),
      );
      expect(evening.timeBucket, SukoonTimeBucketV61.evening);
      expect(evening.timeBucketName, 'المساء');

      // Same everything but home presence: guests learning must
      // not leak — home never inherits guests (and vice versa).
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceResultV61
      home = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61(
        target: _target(),
        source: _source(),
        learner: _taughtLearner(),
        roomName: 'النوم',
        weekday: DateTime.saturday,
        season: SukoonSeasonV61.summer,
        weather: SukoonWeatherV61.heat,
        timeBucket: SukoonTimeBucketV61.morning,
        presence: SukoonPresenceV61.home,
      );
      expect(home.learnedCount, 0);
      expect(
        home.decisions.single.rule,
        isNot(SukoonMergeAutoRuleV56.learnedPreference),
      );
      expect(home.presence, SukoonPresenceV61.home);
      expect(home.presenceName, 'في المنزل');

      // Same day+slot, another room.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceResultV61
      otherRoom =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'المعيشة',
            weekday: DateTime.saturday,
            season: SukoonSeasonV61.summer,
            weather: SukoonWeatherV61.heat,
            timeBucket: SukoonTimeBucketV61.morning,
            presence: SukoonPresenceV61.guests,
          );
      expect(otherRoom.learnedCount, 0);

      // Same room+day, taught on a different slot.
      final SukoonMergeLearnerV61 otherSlot = SukoonMergeLearnerV61();
      for (int i = 0; i < 3; i++) {
        otherSlot.recordManualChoice(
          roomName: 'النوم',
          label: 'مساءً',
          minute: 1170,
          weekday: DateTime.saturday,
          season: SukoonSeasonV61.summer,
          weather: SukoonWeatherV61.heat,
          timeBucket: SukoonTimeBucketV61.morning,
          presence: SukoonPresenceV61.guests,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceResultV61
      r = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61(
        target: _target(),
        source: _source(),
        learner: otherSlot,
        roomName: 'النوم',
        weekday: DateTime.saturday,
        season: SukoonSeasonV61.summer,
        weather: SukoonWeatherV61.heat,
        timeBucket: SukoonTimeBucketV61.morning,
        presence: SukoonPresenceV61.guests,
      );
      expect(r.learnedCount, 0);
    });

    test('below ٦٠٠‰ in that septuple the suggestion is not applied', () {
      final SukoonMergeLearnerV61 learner = SukoonMergeLearnerV61();
      // ٢ keep vs ٣ use on Saturday = ٦٠٠‰ exactly → decides.
      // ٢ keep vs ٢ use... build ٥٠٠‰ tie and ٥٧١‰ (٤/٧) cases.
      for (int i = 0; i < 4; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV61.summer,
          weather: SukoonWeatherV61.heat,
          timeBucket: SukoonTimeBucketV61.morning,
          presence: SukoonPresenceV61.guests,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      for (int i = 0; i < 3; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV61.summer,
          weather: SukoonWeatherV61.heat,
          timeBucket: SukoonTimeBucketV61.morning,
          presence: SukoonPresenceV61.guests,
          resolution: SukoonConflictResolutionV56.useSource,
        );
      }
      expect(
        learner.confidencePermilleForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        571,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceResultV61
      below =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: 6,
            season: SukoonSeasonV61.summer,
            weather: SukoonWeatherV61.heat,
            timeBucket: SukoonTimeBucketV61.morning,
            presence: SukoonPresenceV61.guests,
          );
      expect(below.learnedCount, 0);

      // One more keep: ٥/٨ = ٦٢٥‰ ≥ ٦٠٠ → learned decides (keep).
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV61.summer,
        weather: SukoonWeatherV61.heat,
        timeBucket: SukoonTimeBucketV61.morning,
        presence: SukoonPresenceV61.guests,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceResultV61
      above =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: 6,
            season: SukoonSeasonV61.summer,
            weather: SukoonWeatherV61.heat,
            timeBucket: SukoonTimeBucketV61.morning,
            presence: SukoonPresenceV61.guests,
          );
      expect(above.learnedCount, 1);
      expect(above.result.changedCount, 0);
      expect(above.merged.first.enabled, isFalse);
      expect(above.decisions.single.reasonAr, contains('٦٢٥ بالألف'));
    });

    test('exactly ٦٠٠‰ (٣/٥) in same septuple decides; ٥٠٠‰ does not', () {
      final SukoonMergeLearnerV61 learner = SukoonMergeLearnerV61();
      for (int i = 0; i < 3; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV61.summer,
          weather: SukoonWeatherV61.heat,
          timeBucket: SukoonTimeBucketV61.morning,
          presence: SukoonPresenceV61.guests,
          resolution: SukoonConflictResolutionV56.useSource,
        );
      }
      for (int i = 0; i < 2; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV61.summer,
          weather: SukoonWeatherV61.heat,
          timeBucket: SukoonTimeBucketV61.morning,
          presence: SukoonPresenceV61.guests,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      expect(
        learner.confidencePermilleForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        600,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceResultV61
      at = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61(
        target: _target(),
        source: _source(),
        learner: learner,
        roomName: 'النوم',
        weekday: 6,
        season: SukoonSeasonV61.summer,
        weather: SukoonWeatherV61.heat,
        timeBucket: SukoonTimeBucketV61.morning,
        presence: SukoonPresenceV61.guests,
      );
      expect(at.learnedCount, 1);
      expect(at.decisions.single.reasonAr, contains('٦٠٠ بالألف'));
      expect(at.decisions.single.reasonAr, contains('يوجد ضيوف'));
    });

    test('explicit manual resolution always beats the learner', () {
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceResultV61
      r = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61(
        target: _target(),
        source: _source(),
        learner: _taughtLearner(),
        roomName: 'النوم',
        weekday: DateTime.saturday,
        season: SukoonSeasonV61.summer,
        weather: SukoonWeatherV61.heat,
        timeBucket: SukoonTimeBucketV61.morning,
        presence: SukoonPresenceV61.guests,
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

  group('SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61 widget', () {
    testWidgets('sheet reason names all seven; override teaches septuple', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SukoonMergeLearnerV61 learner = _taughtLearner();
      final List<
        SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceResultV61
      >
      applied =
          <
            SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceResultV61
          >[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV61.summer,
            weather: SukoonWeatherV61.heat,
            timeBucket: SukoonTimeBucketV61.morning,
            presence: SukoonPresenceV61.guests,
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
        find.byKey(const ValueKey<String>('merge-learn-day-open-v61')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('merge-learn-day-sheet-v61')),
        findsOneWidget,
      );
      expect(find.textContaining('تعلّم في غرفة «النوم»'), findsWidgets);
      expect(find.textContaining('خانة «صباحًا ٧:٠٠»'), findsWidgets);
      expect(find.textContaining('يوم السبت'), findsWidgets);
      expect(
        tester
            .getSize(
              find.byKey(
                const ValueKey<String>('merge-learn-day-chip-v61-0-keep'),
              ),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-chip-v61-0-keep')),
      );
      await tester.pump();
      // Nothing is learned until confirm.
      expect(
        learner.keepTargetCountForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        0,
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v61')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v61')),
      );
      await tester.pumpAndSettle();
      expect(applied, hasLength(1));
      expect(applied.single.roomName, 'النوم');
      expect(applied.single.weekday, DateTime.saturday);
      expect(applied.single.weather, SukoonWeatherV61.heat);
      expect(applied.single.timeBucket, SukoonTimeBucketV61.morning);
      expect(applied.single.presence, SukoonPresenceV61.guests);
      expect(applied.single.manualCount, 1);
      expect(applied.single.result.changedCount, 0);
      // Recorded into (النوم، صباحًا، السبت) only — not Sunday.
      expect(
        learner.keepTargetCountForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        1,
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        0,
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTimePresence(
          'النوم',
          'مساءً',
          1170,
          6,
          SukoonSeasonV61.summer,
          SukoonWeatherV61.heat,
          SukoonTimeBucketV61.morning,
          SukoonPresenceV61.guests,
        ),
        0,
      );
      expect(learner.totalChoices, 4);
    });

    testWidgets('cancel teaches nothing; defaults never teach', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SukoonMergeLearnerV61 learner = _taughtLearner();
      final List<
        SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceResultV61
      >
      applied =
          <
            SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceResultV61
          >[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV61.summer,
            weather: SukoonWeatherV61.heat,
            timeBucket: SukoonTimeBucketV61.morning,
            presence: SukoonPresenceV61.guests,
            onApply: applied.add,
          ),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-open-v61')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-chip-v61-0-keep')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-cancel-v61')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-cancel-v61')),
      );
      await tester.pumpAndSettle();
      expect(applied, isEmpty);
      expect(learner.totalChoices, 3);

      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-open-v61')),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v61')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v61')),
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
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.sunday,
            season: SukoonSeasonV61.summer,
            weather: SukoonWeatherV61.heat,
            timeBucket: SukoonTimeBucketV61.morning,
            presence: SukoonPresenceV61.guests,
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
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV61.summer,
            weather: SukoonWeatherV61.heat,
            timeBucket: SukoonTimeBucketV61.evening,
            presence: SukoonPresenceV61.guests,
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
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV61.summer,
            weather: SukoonWeatherV61.heat,
            timeBucket: SukoonTimeBucketV61.morning,
            presence: SukoonPresenceV61.home,
            onApply: (_) {},
          ),
        ),
      );
      expect(find.textContaining('في المنزل'), findsWidgets);
      expect(find.textContaining('سيحسم التعلّم ٠'), findsOneWidget);
    });
  });

  group('SukoonUndoSwipePreview14V61 widget', () {
    List<SukoonUndoEntryV49> entries() => const <SukoonUndoEntryV49>[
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

    test('compact thresholds 28…392, counter names, preview steps', () {
      expect(SukoonUndoSwipePreview14V61.commitThreshold, 28);
      expect(SukoonUndoSwipePreview14V61.stageThresholds, hasLength(14));
      expect(SukoonUndoSwipePreview14V61.stageThresholds.first, 28);
      expect(SukoonUndoSwipePreview14V61.stageThresholds.last, 392);
      expect(sukoonUndoStageThresholdsV61, <double>[
        28,
        56,
        84,
        112,
        140,
        168,
        196,
        224,
        252,
        280,
        308,
        336,
        364,
        392,
      ]);
      expect(SukoonUndoSwipePreview14V61.maxOffsetPx, lessThan(21));
      expect(sukoonUndoPreviewStepsV61(absDx: 0, available: 14), 1);
      expect(sukoonUndoPreviewStepsV61(absDx: 28, available: 14), 1);
      expect(sukoonUndoPreviewStepsV61(absDx: 29, available: 14), 1);
      expect(sukoonUndoPreviewStepsV61(absDx: 57, available: 14), 2);
      expect(sukoonUndoPreviewStepsV61(absDx: 365, available: 14), 13);
      expect(sukoonUndoPreviewStepsV61(absDx: 393, available: 14), 14);
      expect(sukoonUndoPreviewStepsV61(absDx: 900, available: 14), 14);
      expect(sukoonUndoPreviewStepsV61(absDx: 900, available: 3), 3);
      expect(sukoonUndoPreviewStepsV61(absDx: 900, available: 0), 0);
      expect(sukoonUndoCounterTextV61(stage: 0), '٠/١٤ · جاهز');
      expect(
        sukoonUndoCounterTextV61(stage: 3, actionLabel: 'حذف ٣ ملفات'),
        '٣/١٤ · حذف',
      );
      expect(sukoonUndoCounterTextV61(stage: 12), '١٢/١٤ · الثانية عشرة');
      expect(sukoonUndoCounterTextV61(stage: 13), '١٣/١٤ · الثالثة عشرة');
      expect(sukoonUndoCounterTextV61(stage: 14), '١٤/١٤ · الرابعة عشرة');
      expect(sukoonUndoCounterTextV61(stage: 99), '١٤/١٤ · الرابعة عشرة');
      expect(sukoonUndoStageNameV61(1), 'الأولى');
      expect(sukoonUndoStageNameV61(13), 'الثالثة عشرة');
      expect(sukoonUndoStageNameV61(14), 'الرابعة عشرة');
      expect(sukoonUndoStageOrdinalNamesArV61, hasLength(15));
    });

    testWidgets(
      'counter always visible naming stage; commits exactly fourteen',
      (WidgetTester tester) async {
        _big(tester);
        final List<int> undoSteps = <int>[];
        await tester.pumpWidget(
          _app(
            SukoonUndoSwipePreview14V61(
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
          find.byKey(const ValueKey<String>('undo-swipe14-counter-v61')),
          findsOneWidget,
        );
        expect(find.text('٠/١٤ · جاهز'), findsOneWidget);

        final Offset start =
            tester.getCenter(
              find.byKey(const ValueKey<String>('undo-swipe-preview14-v61')),
            ) +
            const Offset(220, 0);
        final TestGesture gesture = await tester.startGesture(start);
        await gesture.moveBy(const Offset(-50, 0)); // past ٤٠
        await tester.pump();
        expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
        expect(find.text('١/١٤ · حفظ'), findsOneWidget);
        await gesture.moveBy(const Offset(-28, 0)); // ٩٠ > ٨٠
        await tester.pump();
        expect(
          find.textContaining('التراجع خطوتين: حفظ، تصدير'),
          findsOneWidget,
        );
        expect(find.text('٢/١٤ · تصدير'), findsOneWidget);
        await gesture.moveBy(const Offset(-28, 0)); // ١٣٠ > ١٢٠
        await tester.pump();
        expect(find.textContaining('التراجع ٣ خطوات'), findsOneWidget);
        expect(find.text('٣/١٤ · أرشفة'), findsOneWidget);
        await gesture.moveBy(const Offset(-28, 0)); // ١٧٠
        await tester.pump();
        expect(find.text('٤/١٤ · ضغط'), findsOneWidget);
        await gesture.moveBy(const Offset(-28, 0)); // ٢١٠
        await tester.pump();
        expect(find.text('٥/١٤ · تسمية'), findsOneWidget);
        await gesture.moveBy(const Offset(-28, 0)); // ٢٥٠
        await tester.pump();
        expect(find.text('٦/١٤ · حذف'), findsOneWidget);
        await gesture.moveBy(const Offset(-28, 0)); // ٢٩٠
        await tester.pump();
        expect(find.text('٧/١٤ · نقل'), findsOneWidget);
        await gesture.moveBy(const Offset(-28, 0)); // ٣٣٠
        await tester.pump();
        expect(find.text('٨/١٤ · إنشاء'), findsOneWidget);
        await gesture.moveBy(const Offset(-28, 0)); // ٣٧٠
        await tester.pump();
        expect(find.text('٩/١٤ · إعدادات'), findsOneWidget);
        await gesture.moveBy(const Offset(-28, 0)); // ٤١٠ > ٤٠٠
        await tester.pump();
        expect(find.text('١٠/١٤ · حرارة'), findsOneWidget);
        await gesture.moveBy(const Offset(-28, 0)); // ٣٩٠ > ٣٦٣
        await tester.pump();
        expect(find.text('١١/١٤ · فتح'), findsOneWidget);
        await gesture.moveBy(const Offset(-28, 0)); // ٤٢٤ > ٣٩٦
        await tester.pump();
        expect(find.text('١٢/١٤ · بدء'), findsOneWidget);
        await gesture.moveBy(const Offset(-28, 0)); // ٤٥٨ > ٤٢٩
        await tester.pump();
        expect(find.text('١٣/١٤ · تهيئة'), findsOneWidget);
        await gesture.moveBy(const Offset(-28, 0)); // ٤١٤ > ٣٩٢
        await tester.pump();
        expect(find.text('١٤/١٤ · نسخ'), findsOneWidget);
        final Text preview = tester.widget<Text>(
          find.byKey(const ValueKey<String>('undo-swipe14-preview-text-v61')),
        );
        expect(
          preview.data,
          'التراجع ١٤ خطوات: حفظ، تصدير، أرشفة، ضغط، تسمية، حذف، '
          'نقل، إنشاء، إعدادات، حرارة، فتح، بدء، تهيئة، نسخ',
        );
        expect(preview.maxLines, lessThanOrEqualTo(3));
        expect(
          find.byKey(const ValueKey<String>('undo-swipe14-mini-dots-v61')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await gesture.up();
        await tester.pump();
        // Commits exactly the previewed count.
        expect(undoSteps, <int>[14]);
        expect(find.text('٠/١٤ · جاهز'), findsOneWidget);
      },
    );

    testWidgets('semantics names the stage: المرحلة X من ١٤', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview14V61(
            entries: entries(),
            onUndoSteps: (_) {},
            onRedoSteps: (_) {},
          ),
          width: 500,
        ),
      );
      expect(
        find.bySemanticsLabel(RegExp('المرحلة ٠ من ١٤: جاهز')),
        findsWidgets,
      );
      final Offset start =
          tester.getCenter(
            find.byKey(const ValueKey<String>('undo-swipe-preview14-v61')),
          ) +
          const Offset(220, 0);
      final TestGesture gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(-100, 0)); // stage ٣
      await tester.pump();
      expect(find.text('٣/١٤ · أرشفة'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('المرحلة ٣ من ١٤: أرشفة')),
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
          SukoonUndoSwipePreview14V61(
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
      expect(find.text('٠/١٤ · جاهز'), findsOneWidget);
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview14-v61')),
      );
      TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-28, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(undoSteps, isEmpty);
      expect(find.text('٠/١٤ · جاهز'), findsOneWidget);

      gesture = await tester.startGesture(center + const Offset(220, 0));
      await gesture.moveBy(const Offset(-460, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوتين: نقل، إنشاء'), findsOneWidget);
      expect(find.text('٢/١٤ · إنشاء'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[2]);
    });

    testWidgets('redo is the reverse swipe, up to fourteen, counter named', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> redoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview14V61(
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
      expect(find.text('٠/١٤ · جاهز'), findsOneWidget);
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview14-v61')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(220, 0),
      );
      await gesture.moveBy(const Offset(100, 0)); // stage ٣ redo
      await tester.pump();
      expect(find.textContaining('الإعادة ٣ خطوات'), findsOneWidget);
      expect(find.text('٣/١٤ · أرشفة'), findsOneWidget);
      await gesture.moveBy(const Offset(330, 0)); // ٤٦٠ > ٤٢٩
      await tester.pump();
      expect(find.textContaining('الإعادة ١٤ خطوات'), findsOneWidget);
      expect(find.text('١٤/١٤ · نسخ'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(redoSteps, <int>[14]);
      expect(find.text('٠/١٤ · جاهز'), findsOneWidget);
    });

    testWidgets('LTR mirrors; keyboard commits one step each way', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview14V61(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
          width: 500,
          rtl: false,
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview14-v61')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(100, 0),
      );
      await gesture.moveBy(const Offset(50, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
      expect(find.text('١/١٤ · حفظ'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[1]);

      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe-preview14-v61')),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(undoSteps, <int>[1, 1]);

      final List<int> rtlUndo = <int>[];
      final List<int> rtlRedo = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview14V61(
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
        find.byKey(const ValueKey<String>('undo-swipe-preview14-v61')),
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
              find.byKey(const ValueKey<String>('undo-swipe14-undo-v61')),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe14-undo-v61')),
      );
      await tester.pump();
      expect(rtlUndo, <int>[1, 1]);
    });
  });

  group('SukoonControlAuditV61', () {
    test('version stamp and audit clears the ≤٥/٣٠ gate', () {
      expect(sukoonControlsV61Version, '61.0.0');
      expect(SukoonControlAuditV61.controlNames, hasLength(4));
      expect(SukoonControlAuditV61.check().passed, isTrue);
      expect(SukoonControlAuditV61.check().totalPoints, lessThanOrEqualTo(5));
      expect(
        SukoonControlAuditV61.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isTrue,
      );
      expect(
        SukoonControlAuditV61.passes(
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
