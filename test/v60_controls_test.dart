import 'dart:convert' show jsonDecode;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
// Public export on purpose: the sheets open through the fork's
// showModalBottomSheet, which needs the fork MaterialApp's
// localizations — exactly how the demo screens host these controls.
import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v60 controls gen 21 — pure eleven-room transition
// (٦+٥ rows, all / some / none, pending, done, midnight wrap),
// ten-file bundle (README + CHANGELOG + CONTRIBUTING +
// SECURITY + CODE_OF_CONDUCT + SUPPORT + GOVERNANCE + CSV +
// report + manifest, fingerprints cover GOVERNANCE, verify
// catches tamper/missing), per (room, slot, weekday, season,
// weather, time bucket) learner + learned merge (≥٦٠٠‰ same
// sextuple decides, time-bucket isolation), eleven-room island
// widget, bundle sheet, merge sheet, undo ١–١٣ compact stages
// with counter + mini dots, audit.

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

/// Eleven rooms, all inside their ramps at ٧:٤٥ (minute ٤٦٥);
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
/// صيف، حر، فترة الصباح) only — ١٠٠٠‰ in that sextuple,
/// nothing anywhere else.
SukoonMergeLearnerV60 _taughtLearner() {
  final SukoonMergeLearnerV60 learner = SukoonMergeLearnerV60();
  for (int i = 0; i < 3; i++) {
    learner.recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      weekday: DateTime.saturday,
      season: SukoonSeasonV60.summer,
      weather: SukoonWeatherV60.heat,
      timeBucket: SukoonTimeBucketV60.morning,
      resolution: SukoonConflictResolutionV56.useSource,
    );
  }
  return learner;
}

SukoonExportBundleGovernanceV60 _bundle() => sukoonCompareBundleGovernanceV60(
  title: 'مقارنة الاستهلاك',
  periods: _periods(),
  rangeStart: 20,
  rangeEnd: 80,
  unit: 'واط',
);

void main() {
  group('sukoonElevenRoomTransitionV60 pure', () {
    test('balanced row sizes: ١١ is exactly ٦+٥', () {
      expect(sukoonElevenRoomRowSizesV60(11), <int>[6, 5]);
      expect(sukoonElevenRoomRowSizesV60(12), <int>[6, 6]);
      expect(sukoonElevenRoomRowSizesV60(10), <int>[5, 5]);
      expect(sukoonElevenRoomRowSizesV60(9), <int>[5, 4]);
      expect(sukoonElevenRoomRowSizesV60(8), <int>[4, 4]);
      expect(sukoonElevenRoomRowSizesV60(7), <int>[4, 3]);
      expect(sukoonElevenRoomRowSizesV60(6), <int>[6]);
      expect(sukoonElevenRoomRowSizesV60(5), <int>[5]);
      expect(sukoonElevenRoomRowSizesV60(3), <int>[3]);
      expect(sukoonElevenRoomRowSizesV60(1), <int>[1]);
      expect(sukoonElevenRoomRowSizesV60(0), isEmpty);
      expect(sukoonElevenRoomRowSizesV60(13), <int>[5, 4, 4]);
    });

    test('all eleven transitioning together at ٧:٤٥, rows ٦+٥', () {
      final SukoonElevenRoomTransitionV60 r = sukoonElevenRoomTransitionV60(
        rooms: _rooms(),
        nowMinute: 465,
      );
      expect(r.states, hasLength(11));
      expect(r.rowSizes, <int>[6, 5]);
      expect(r.rows, hasLength(2));
      expect(r.rows[0], hasLength(6));
      expect(r.rows[1], hasLength(5));
      expect(r.rows[0].first.room.name, 'المعيشة');
      expect(r.rows[0].last.room.name, 'غرفة الضيوف الكبيرة');
      expect(r.rows[1].first.room.name, 'المخزن');
      expect(r.rows[1].last.room.name, 'المكتبة');
      expect(r.transitioningCount, 11);
      expect(r.allTogether, isTrue);
      expect(r.anyTransitioning, isTrue);
      expect(r.summary, 'الغرف الإحدى عشرة تنتقل الآن معًا');
      expect(r.summaryAr, r.summary);
      expect(
        sukoonElevenRoomSummaryV60(rooms: _rooms(), nowMinute: 465),
        'الغرف الإحدى عشرة تنتقل الآن معًا',
      );
      // المعيشة: ٤٥/٦٠ through ٢٠→٢٤ = ٢٣٫٠°.
      expect(r.states[0].progress, closeTo(0.75, 1e-9));
      expect(r.states[0].currentTemp, closeTo(23, 1e-9));
      expect(r.states[0].line, 'المعيشة: صباح ← عمل · ٢٣٫٠°');
      expect(r.averageProgress, greaterThan(0));
      expect(r.finishingSoonest, isNotNull);
    });

    test('some transitioning names them; pending and done honest', () {
      final SukoonElevenRoomTransitionV60 early = sukoonElevenRoomTransitionV60(
        rooms: _rooms(),
        nowMinute: 300,
      );
      expect(early.transitioningCount, 0);
      expect(early.allTogether, isFalse);
      expect(early.summary, contains('لا انتقال الآن'));
      expect(early.summary, contains('المطبخ'));

      final SukoonElevenRoomTransitionV60 late = sukoonElevenRoomTransitionV60(
        rooms: _rooms(),
        nowMinute: 900,
      );
      expect(late.transitioningCount, 0);
      expect(late.summary, 'اكتمل انتقال كل الغرف');
      expect(late.averageProgress, 1);

      final SukoonElevenRoomTransitionV60 some = sukoonElevenRoomTransitionV60(
        rooms: _rooms(),
        nowMinute: 445,
      );
      expect(some.anyTransitioning, isTrue);
      expect(some.allTogether, isFalse);
      expect(some.summary, contains('تنتقل'));
      expect(some.summary, contains('من ١١ غرف الآن'));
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
      final SukoonElevenRoomTransitionV60 r = sukoonElevenRoomTransitionV60(
        rooms: night,
        nowMinute: 15,
      );
      expect(r.states[0].inTransition, isTrue);
      expect(r.states[0].progress, closeTo(0.75, 1e-9));
      expect(r.states[1].isPending, isTrue);
      final SukoonElevenRoomTransitionV60 after = sukoonElevenRoomTransitionV60(
        rooms: night,
        nowMinute: 90,
      );
      expect(after.states[1].isDone, isTrue);
      expect(after.states[1].inTransition, isFalse);

      final SukoonElevenRoomTransitionV60 empty = sukoonElevenRoomTransitionV60(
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

  group('SukoonElevenRoomLiveIslandV60 widget', () {
    testWidgets('eleven cells balanced ٦+٥ ≥٤٨px; tap names room in full', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> taps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonElevenRoomLiveIslandV60(
            rooms: _rooms(),
            nowMinute: 465,
            onRoomTap: taps.add,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('الغرف الإحدى عشرة تنتقل الآن معًا'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('eleven-room-cells-row-v60-0')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('eleven-room-cells-row-v60-1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('eleven-room-cells-row-v60-2')),
        findsNothing,
      );
      for (int i = 0; i < 11; i++) {
        final Finder cell = find.byKey(
          ValueKey<String>('eleven-room-cell-v60-$i'),
        );
        expect(cell, findsOneWidget);
        final Size size = tester.getSize(cell);
        expect(size.height, greaterThanOrEqualTo(48), reason: 'cell $i height');
        expect(size.width, greaterThanOrEqualTo(48), reason: 'cell $i width');
        expect(
          find.byKey(ValueKey<String>('eleven-room-progress-v60-$i')),
          findsOneWidget,
        );
      }
      // Balanced ٦+٥: cells ٠–٥ share a top, cells ٦–١٠ below them.
      double topOf(int i) => tester
          .getTopLeft(find.byKey(ValueKey<String>('eleven-room-cell-v60-$i')))
          .dy;
      double widthOf(int i) => tester
          .getSize(find.byKey(ValueKey<String>('eleven-room-cell-v60-$i')))
          .width;
      expect(topOf(1), topOf(0));
      expect(topOf(5), topOf(0));
      expect(topOf(6), greaterThan(topOf(0)));
      expect(topOf(10), topOf(6));
      expect(widthOf(5), closeTo(widthOf(0), 0.5));
      // Name + temp + percent on the cell; abbreviated long name.
      expect(find.text('٢٣٫٠°'), findsOneWidget);
      expect(find.text('٧٥٪'), findsOneWidget);
      expect(find.text('الضي…'), findsOneWidget);
      expect(find.textContaining('المحددة: المعيشة'), findsOneWidget);
      final Size island = tester.getSize(
        find.byKey(const ValueKey<String>('eleven-room-island-v60')),
      );
      expect(island.width, closeTo(350 * 0.92, 0.5));

      await tester.tap(
        find.byKey(const ValueKey<String>('eleven-room-cell-v60-5')),
      );
      await tester.pump();
      expect(taps, <int>[5]);
      expect(
        find.textContaining('المحددة: غرفة الضيوف الكبيرة'),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('eleven-room-cell-v60-7')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7]);
      expect(find.textContaining('المحددة: الشرفة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('eleven-room-cell-v60-9')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9]);
      expect(find.textContaining('المحددة: الحديقة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('eleven-room-cell-v60-10')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10]);
      expect(find.textContaining('المحددة: المكتبة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('eleven-room-cell-v60-7')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10, 7]);
      // Keyboard: Enter re-activates the focused cell.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 10, 7, 7]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dark + pending rooms render without overflow at ٣٩٠', (
      WidgetTester tester,
    ) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonElevenRoomLiveIslandV60(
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
        find.byKey(const ValueKey<String>('eleven-room-island-v60')),
      );
      expect(island.width, lessThanOrEqualTo(390));
    });
  });

  group('sukoonCompareBundleGovernanceV60 pure', () {
    test('ten files in order, GOVERNANCE included, all agreeing', () {
      final SukoonExportBundleGovernanceV60 bundle = _bundle();
      expect(bundle.files, hasLength(10));
      expect(bundle.filenames, <String>[
        'README.md',
        'CHANGELOG.md',
        'CONTRIBUTING.md',
        'SECURITY.md',
        'CODE_OF_CONDUCT.md',
        'SUPPORT.md',
        'GOVERNANCE.md',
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
      expect(bundle.changelog.content, contains('٦٠٫٠٫٠'));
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
      expect(bundle.governance.content, contains('# الحوكمة'));
      expect(bundle.governance.content, contains('وسم سلامة'));
      expect(bundle.governance.content, contains('ليست توقيعًا رقميًا'));

      final Map<String, Object?> manifest = bundle.manifestMap;
      expect(manifest['schema'], 'sukoon.compare-bundle/60');
      expect(manifest['security'], 'SECURITY.md');
      expect(manifest['codeOfConduct'], 'CODE_OF_CONDUCT.md');
      expect(manifest['support'], 'SUPPORT.md');
      expect(manifest['governance'], 'GOVERNANCE.md');
      expect(manifest['checksumAlgorithm'], 'fnv1a-32');
      expect(manifest['shareBasisPointsTotal'], 10000);
      expect(manifest['totalInRange'], 6);
      final List<Object?> files = manifest['files']! as List<Object?>;
      expect(files, hasLength(10));
      // Fingerprints cover GOVERNANCE.md with matching bytes/checksum.
      final Map<dynamic, dynamic> governanceEntry = files
          .whereType<Map<dynamic, dynamic>>()
          .firstWhere(
            (Map<dynamic, dynamic> e) => e['name'] == 'GOVERNANCE.md',
          );
      expect(
        governanceEntry['checksum'],
        sukoonBundleChecksumV60(bundle.governance.content),
      );
      expect(
        governanceEntry['bytes'],
        sukoonBundleBytesV60(bundle.governance.content),
      );
      expect(sukoonVerifyBundleManifestV60(bundle), isEmpty);
      // Manifest is valid JSON on its own.
      expect(jsonDecode(bundle.manifestJson), isA<Map<dynamic, dynamic>>());
    });

    test('SECURITY.md: integrity-not-signature + reporting, Arabic', () {
      final SukoonExportBundleGovernanceV60 bundle =
          sukoonCompareBundleGovernanceV60(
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
      expect(sukoonVerifyBundleManifestV60(bundle), isEmpty);

      // Without a contact, reporting goes through the host channel.
      expect(_bundle().security.content, contains('قناة الدعم'));
    });

    test('SUPPORT.md: help + issue reporting + integrity note, Arabic', () {
      final SukoonExportBundleGovernanceV60 bundle =
          sukoonCompareBundleGovernanceV60(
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
      expect(sukoonVerifyBundleManifestV60(bundle), isEmpty);
      // Without a contact, help goes through the host channel.
      expect(_bundle().support.content, contains('قناة دعم التطبيق'));
      expect(_bundle().support.content, contains('SUPPORT.md'));
    });

    test('GOVERNANCE.md: decision rights + integrity note, Arabic', () {
      final SukoonExportBundleGovernanceV60 bundle =
          sukoonCompareBundleGovernanceV60(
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
      expect(sukoonVerifyBundleManifestV60(bundle), isEmpty);
      // Without a contact, decisions go through the host channel.
      expect(_bundle().governance.content, contains('قناة التطبيق المضيف'));
      expect(_bundle().governance.content, contains('GOVERNANCE.md'));
    });

    test('verify catches tampered/missing GOVERNANCE and every doc', () {
      final SukoonExportBundleGovernanceV60 bundle = _bundle();
      SukoonExportBundleGovernanceV60 rebuild(
        List<SukoonBundleFileV56> files, [
        String? manifestJson,
      ]) => SukoonExportBundleGovernanceV60(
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
        'data.csv',
        'report.md',
      ]) {
        final List<SukoonBundleFileV56> tampered = <SukoonBundleFileV56>[
          for (final SukoonBundleFileV56 f in bundle.files)
            f.name == doc ? f.copyWith(content: '${f.content}عبث') : f,
        ];
        expect(
          sukoonVerifyBundleManifestV60(rebuild(tampered)),
          contains('بصمة مختلفة: $doc'),
          reason: 'tampered $doc',
        );
        final List<SukoonBundleFileV56> missing = <SukoonBundleFileV56>[
          for (final SukoonBundleFileV56 f in bundle.files)
            if (f.name != doc) f,
        ];
        expect(
          sukoonVerifyBundleManifestV60(rebuild(missing)),
          contains('ملف مفقود: $doc'),
          reason: 'missing $doc',
        );
      }
      // Missing manifest file itself is reported too.
      expect(
        sukoonVerifyBundleManifestV60(
          rebuild(<SukoonBundleFileV56>[
            for (final SukoonBundleFileV56 f in bundle.files)
              if (f.name != 'manifest.json') f,
          ]),
        ),
        contains('ملف مفقود: manifest.json'),
      );
      // Unreadable manifest never throws.
      expect(
        sukoonVerifyBundleManifestV60(rebuild(bundle.files, 'ليس JSON')),
        <String>['البيان غير قابل للقراءة'],
      );
    });

    test('deterministic; zero range gives zero shares; throws', () {
      expect(_bundle(), _bundle());
      expect(_bundle().manifestJson, _bundle().manifestJson);
      expect(_bundle().security.content, _bundle().security.content);

      final SukoonExportBundleGovernanceV60 empty =
          sukoonCompareBundleGovernanceV60(
            title: 'فارغة',
            periods: _periods(),
            rangeStart: 200,
            rangeEnd: 300,
            unit: 'واط',
          );
      expect(empty.manifestMap['shareBasisPointsTotal'], 0);
      expect(sukoonVerifyBundleManifestV60(empty), isEmpty);

      expect(
        () => sukoonCompareBundleGovernanceV60(
          title: '  ',
          periods: _periods(),
          rangeStart: 0,
          rangeEnd: 1,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        () => sukoonCompareBundleGovernanceV60(
          title: 'مقارنة',
          periods: _periods(),
          rangeStart: 10,
          rangeEnd: 1,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        SukoonRangeCompareBundleGovernanceV60.sharesBasisPoints(<int>[1, 1, 1]),
        <int>[3334, 3333, 3333],
      );
    });
  });

  group('SukoonRangeCompareBundleGovernanceV60 widget', () {
    testWidgets('sheet previews GOVERNANCE + verify, exports ten files', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<SukoonExportBundleGovernanceV60> exported =
          <SukoonExportBundleGovernanceV60>[];
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleGovernanceV60(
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
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v60')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v60')),
        findsOneWidget,
      );
      expect(find.textContaining('sukoon.compare-bundle/60'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('range-sheet-readme-v60')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-security-v60')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-support-v60')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-governance-v60')),
        findsOneWidget,
      );
      expect(find.textContaining('SECURITY.md'), findsWidgets);
      expect(find.textContaining('ليست توقيعًا رقميًا'), findsWidgets);
      expect(
        find.byKey(const ValueKey<String>('range-sheet-verify-v60')),
        findsOneWidget,
      );
      expect(find.textContaining('التحقق من البيان: سليم'), findsOneWidget);
      expect(
        find.textContaining(
          'README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md + '
          'CODE_OF_CONDUCT.md + SUPPORT.md + GOVERNANCE.md + '
          'data.csv + report.md + manifest.json',
        ),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v60')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-export-v60')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-export-v60')),
      );
      await tester.pump();
      expect(exported, hasLength(1));
      expect(exported.single.files, hasLength(10));
      expect(exported.single.filenames[3], 'SECURITY.md');
      expect(exported.single.filenames[4], 'CODE_OF_CONDUCT.md');
      expect(exported.single.filenames[5], 'SUPPORT.md');
      expect(exported.single.filenames[6], 'GOVERNANCE.md');
      expect(exported.single.filenames, hasLength(10));
      expect(exported.single.filenames[7], 'data.csv');
      expect(exported.single.filenames[8], 'report.md');
      expect(exported.single.filenames[9], 'manifest.json');
      expect(sukoonVerifyBundleManifestV60(exported.single), isEmpty);

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v60')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v60')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v60')),
        findsNothing,
      );
      expect(find.text('٢١ – ٨٠ واط'), findsOneWidget);
      expect(
        find.byKey(
          const ValueKey<String>('range-compare-bundle-filenames-v60'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('cancel discards the draft range', (WidgetTester tester) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleGovernanceV60(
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
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v60')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v60')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v60')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v60')),
      );
      await tester.pumpAndSettle();
      expect(find.text('٢٠ – ٨٠ واط'), findsOneWidget);
    });
  });

  group('SukoonMergeLearnerV60 pure', () {
    test('weekday names and wrapping', () {
      expect(sukoonWeekdayNameArV60(DateTime.monday), 'الاثنين');
      expect(sukoonWeekdayNameArV60(DateTime.saturday), 'السبت');
      expect(sukoonWeekdayNameArV60(DateTime.sunday), 'الأحد');
      expect(sukoonNormalizeWeekdayV60(8), 1);
      expect(sukoonNormalizeWeekdayV60(0), 7);
      expect(sukoonWeekdayNamesArV60, hasLength(7));
    });

    test('separate confidence/history per (room, slot, day, season, weather, time)', () {
      final SukoonMergeLearnerV60 learner = _taughtLearner();
      // The taught sextuple: النوم + صباحًا ٧:٠٠ + السبت + صيف + حر + صباح.
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        3,
      );
      expect(
        learner.useSourceCountForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        3,
      );
      expect(
        learner.confidencePermilleForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        1000,
      );
      expect(
        learner.preferredResolutionForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        SukoonConflictResolutionV56.useSource,
      );
      // Isolation: other day, other slot, other room — all empty.
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        0,
        reason: 'Sunday never inherits Saturday',
      );
      expect(
        learner.confidencePermilleForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          5,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        0,
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'مساءً',
          1170,
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        0,
        reason: 'another slot same day',
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          480,
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        0,
        reason: 'same label, another minute',
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTime(
          'المعيشة',
          'صباحًا',
          420,
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        0,
        reason: 'another room',
      );
      expect(
        learner.preferredResolutionForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        isNull,
      );
      // Season isolation: winter never inherits summer.
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV60.winter,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        0,
        reason: 'another season same room+slot+day',
      );
      expect(sukoonSeasonForMonthV60(1), SukoonSeasonV60.winter);
      expect(sukoonSeasonForMonthV60(7), SukoonSeasonV60.summer);
      expect(sukoonSeasonNameArV60(SukoonSeasonV60.autumn), 'الخريف');
      expect(sukoonWeatherNameArV60(SukoonWeatherV60.clear), 'صافٍ');
      expect(sukoonWeatherNameArV60(SukoonWeatherV60.cloudy), 'غائم');
      expect(sukoonWeatherNameArV60(SukoonWeatherV60.rain), 'ممطر');
      expect(sukoonWeatherNameArV60(SukoonWeatherV60.heat), 'حار');
      expect(sukoonWeatherNameArV60(SukoonWeatherV60.cold), 'بارد');
      // Weather isolation: rain never inherits heat, same sextuple
      // otherwise (room + slot + day + season identical).
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.rain,
          SukoonTimeBucketV60.morning,
        ),
        0,
        reason: 'another weather same room+slot+day+season',
      );
      expect(
        learner.historyForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.rain,
          SukoonTimeBucketV60.morning,
        ),
        isEmpty,
      );
      expect(
        learner.explanationArForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.rain,
          SukoonTimeBucketV60.morning,
        ),
        contains('بطقس ممطر'),
      );
      // Time-bucket isolation: the same sextuple decided in the
      // evening bucket never inherits the morning bucket.
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.evening,
        ),
        0,
        reason: 'another time bucket same room+slot+day+season+weather',
      );
      expect(
        learner.confidencePermilleForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.night,
        ),
        0,
      );
      expect(
        learner.historyForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.evening,
        ),
        isEmpty,
      );
      expect(
        learner.explanationArForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.evening,
        ),
        contains('المساء'),
      );
      expect(sukoonTimeBucketNameArV60(SukoonTimeBucketV60.dawn), 'الفجر');
      expect(sukoonTimeBucketNameArV60(SukoonTimeBucketV60.morning), 'الصباح');
      expect(sukoonTimeBucketNameArV60(SukoonTimeBucketV60.noon), 'الظهيرة');
      expect(sukoonTimeBucketNameArV60(SukoonTimeBucketV60.afternoon), 'العصر');
      expect(sukoonTimeBucketNameArV60(SukoonTimeBucketV60.evening), 'المساء');
      expect(sukoonTimeBucketNameArV60(SukoonTimeBucketV60.night), 'الليل');
      expect(sukoonTimeBucketForMinuteV60(420), SukoonTimeBucketV60.morning);
      expect(sukoonTimeBucketForMinuteV60(1140), SukoonTimeBucketV60.evening);
      expect(sukoonTimeBucketForMinuteV60(1380), SukoonTimeBucketV60.night);
      expect(
        learner.historyForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        hasLength(3),
      );
      expect(
        learner.historyForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        isEmpty,
      );
      expect(
        learner.historyForRoomDaySeasonWeatherTime(
          'النوم',
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        hasLength(3),
      );
      expect(
        learner.historyForRoomDaySeasonWeatherTime(
          'النوم',
          7,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        isEmpty,
      );
      expect(learner.learnedRooms, <String>['النوم']);
      expect(learner.learnedWeekdaysForRoom('النوم'), <int>[6]);
      expect(
        learner.learnedSlotsForRoomDaySeasonWeatherTime(
          'النوم',
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        <String>['صباحًا@420'],
      );
      expect(
        learner.learnedSlotsForRoomDaySeasonWeatherTime(
          'النوم',
          7,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        isEmpty,
      );
      expect(learner.totalChoices, 3);
      expect(learner.history.first.weekdayName, 'السبت');
      expect(learner.history.first.line, contains('يوم السبت'));
      expect(learner.history.first.line, contains('الصيف'));
      expect(learner.history.first.line, contains('طقس حار'));
      expect(learner.history.first.weather, SukoonWeatherV60.heat);
      expect(learner.history.first.weatherName, 'حار');
      expect(learner.history.first.timeBucket, SukoonTimeBucketV60.morning);
      expect(learner.history.first.timeBucketName, 'الصباح');
      expect(learner.history.first.line, contains('الصباح'));

      final String explanation = learner
          .explanationArForRoomSlotDaySeasonWeatherTime(
            'النوم',
            'صباحًا',
            420,
            6,
            SukoonSeasonV60.summer,
            SukoonWeatherV60.heat,
            SukoonTimeBucketV60.morning,
          );
      expect(explanation, contains('«النوم»'));
      expect(explanation, contains('«صباحًا ٧:٠٠»'));
      expect(explanation, contains('يوم السبت'));
      expect(explanation, contains('الصيف'));
      expect(explanation, contains('بطقس حار'));
      expect(explanation, contains('الصباح'));
      expect(explanation, contains('١٠٠٠ بالألف'));
      expect(
        learner.explanationArForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        contains('لم يتعلّم'),
      );
      expect(
        learner.explanationArForRoomDaySeasonWeatherTime(
          'النوم',
          7,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        contains('يوم الأحد'),
      );
    });

    test('a tie in one sextuple teaches nothing there', () {
      final SukoonMergeLearnerV60 learner = SukoonMergeLearnerV60();
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV60.summer,
        weather: SukoonWeatherV60.heat,
        timeBucket: SukoonTimeBucketV60.morning,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV60.summer,
        weather: SukoonWeatherV60.heat,
        timeBucket: SukoonTimeBucketV60.morning,
        resolution: SukoonConflictResolutionV56.useSource,
      );
      expect(
        learner.confidencePermilleForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        500,
      );
      expect(
        learner.preferredResolutionForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        isNull,
      );
      expect(
        learner.explanationArForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        contains('تعادل'),
      );
    });

    test('clearRoomSlotDaySeasonWeatherTime / clearRoomDaySeasonWeatherTime forget only their scope', () {
      final SukoonMergeLearnerV60 learner = _taughtLearner();
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 7,
        season: SukoonSeasonV60.summer,
        weather: SukoonWeatherV60.heat,
        timeBucket: SukoonTimeBucketV60.morning,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      learner.clearRoomSlotDaySeasonWeatherTime(
        'النوم',
        'صباحًا',
        420,
        6,
        SukoonSeasonV60.summer,
        SukoonWeatherV60.heat,
        SukoonTimeBucketV60.morning,
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        0,
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        1,
      );
      learner.clearRoomDaySeasonWeatherTime(
        'النوم',
        7,
        SukoonSeasonV60.summer,
        SukoonWeatherV60.heat,
        SukoonTimeBucketV60.morning,
      );
      expect(learner.totalChoices, 0);
      expect(learner.learnedRooms, isEmpty);
    });
  });

  group('sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60 pure', () {
    test('≥٦٠٠‰ in same sextuple decides, reason names all six', () {
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60 r =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV60.summer,
            weather: SukoonWeatherV60.heat,
            timeBucket: SukoonTimeBucketV60.morning,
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
      expect(r.decisions.single.reasonAr, contains('١٠٠٠ بالألف'));
      expect(r.season, SukoonSeasonV60.summer);
      expect(r.weather, SukoonWeatherV60.heat);
      expect(r.weatherName, 'حار');
      expect(r.timeBucket, SukoonTimeBucketV60.morning);
      expect(r.timeBucketName, 'الصباح');
      // useSource won: merged صباحًا is on/٢٢, رياضة added.
      expect(r.result.changedCount, 1);
      expect(r.result.addedCount, 1);
      expect(r.merged.first.enabled, isTrue);
      expect(r.merged.first.temp, 22);
      expect(r.summaryAr, contains('يوم السبت'));
    });

    test(
      'another time bucket, weather, season, day, slot or room never decides',
      () {
        // Same room+slot, Sunday: Saturday's learning must not leak.
        final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60
        sunday = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60(
          target: _target(),
          source: _source(),
          learner: _taughtLearner(),
          roomName: 'النوم',
          weekday: DateTime.sunday,
          season: SukoonSeasonV60.summer,
          weather: SukoonWeatherV60.heat,
          timeBucket: SukoonTimeBucketV60.morning,
        );
        expect(sunday.learnedCount, 0);
        expect(
          sunday.decisions.single.rule,
          isNot(SukoonMergeAutoRuleV56.learnedPreference),
        );
        // Auto rule instead: enabled source wins (announced).
        expect(
          sunday.decisions.single.rule,
          SukoonMergeAutoRuleV56.enabledWins,
        );

        // Same room+slot+day+season, rainy weather: heat learning
        // must not leak across weather.
        final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60
        rainy = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60(
          target: _target(),
          source: _source(),
          learner: _taughtLearner(),
          roomName: 'النوم',
          weekday: DateTime.saturday,
          season: SukoonSeasonV60.summer,
          weather: SukoonWeatherV60.rain,
          timeBucket: SukoonTimeBucketV60.morning,
        );
        expect(rainy.learnedCount, 0);
        expect(
          rainy.decisions.single.rule,
          isNot(SukoonMergeAutoRuleV56.learnedPreference),
        );
        // Same sextuple but winter season: also isolated.
        final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60
        winter = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60(
          target: _target(),
          source: _source(),
          learner: _taughtLearner(),
          roomName: 'النوم',
          weekday: DateTime.saturday,
          season: SukoonSeasonV60.winter,
          weather: SukoonWeatherV60.heat,
          timeBucket: SukoonTimeBucketV60.morning,
        );
        expect(winter.learnedCount, 0);

        // Same sextuple but evening time bucket: morning learning
        // must not leak across time buckets.
        final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60
        evening = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60(
          target: _target(),
          source: _source(),
          learner: _taughtLearner(),
          roomName: 'النوم',
          weekday: DateTime.saturday,
          season: SukoonSeasonV60.summer,
          weather: SukoonWeatherV60.heat,
          timeBucket: SukoonTimeBucketV60.evening,
        );
        expect(evening.learnedCount, 0);
        expect(
          evening.decisions.single.rule,
          isNot(SukoonMergeAutoRuleV56.learnedPreference),
        );
        expect(evening.timeBucket, SukoonTimeBucketV60.evening);
        expect(evening.timeBucketName, 'المساء');

        // Same day+slot, another room.
        final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60
        otherRoom = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60(
          target: _target(),
          source: _source(),
          learner: _taughtLearner(),
          roomName: 'المعيشة',
          weekday: DateTime.saturday,
          season: SukoonSeasonV60.summer,
          weather: SukoonWeatherV60.heat,
          timeBucket: SukoonTimeBucketV60.morning,
        );
        expect(otherRoom.learnedCount, 0);

        // Same room+day, taught on a different slot.
        final SukoonMergeLearnerV60 otherSlot = SukoonMergeLearnerV60();
        for (int i = 0; i < 3; i++) {
          otherSlot.recordManualChoice(
            roomName: 'النوم',
            label: 'مساءً',
            minute: 1170,
            weekday: DateTime.saturday,
            season: SukoonSeasonV60.summer,
            weather: SukoonWeatherV60.heat,
            timeBucket: SukoonTimeBucketV60.morning,
            resolution: SukoonConflictResolutionV56.keepTarget,
          );
        }
        final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60
        r = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60(
          target: _target(),
          source: _source(),
          learner: otherSlot,
          roomName: 'النوم',
          weekday: DateTime.saturday,
          season: SukoonSeasonV60.summer,
          weather: SukoonWeatherV60.heat,
          timeBucket: SukoonTimeBucketV60.morning,
        );
        expect(r.learnedCount, 0);
      },
    );

    test('below ٦٠٠‰ in that sextuple the suggestion is not applied', () {
      final SukoonMergeLearnerV60 learner = SukoonMergeLearnerV60();
      // ٢ keep vs ٣ use on Saturday = ٦٠٠‰ exactly → decides.
      // ٢ keep vs ٢ use... build ٥٠٠‰ tie and ٥٧١‰ (٤/٧) cases.
      for (int i = 0; i < 4; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV60.summer,
          weather: SukoonWeatherV60.heat,
          timeBucket: SukoonTimeBucketV60.morning,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      for (int i = 0; i < 3; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV60.summer,
          weather: SukoonWeatherV60.heat,
          timeBucket: SukoonTimeBucketV60.morning,
          resolution: SukoonConflictResolutionV56.useSource,
        );
      }
      expect(
        learner.confidencePermilleForRoomSlotDaySeasonWeatherTime(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV60.summer,
          SukoonWeatherV60.heat,
          SukoonTimeBucketV60.morning,
        ),
        571,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60
      below = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60(
        target: _target(),
        source: _source(),
        learner: learner,
        roomName: 'النوم',
        weekday: 6,
        season: SukoonSeasonV60.summer,
        weather: SukoonWeatherV60.heat,
        timeBucket: SukoonTimeBucketV60.morning,
      );
      expect(below.learnedCount, 0);

      // One more keep: ٥/٨ = ٦٢٥‰ ≥ ٦٠٠ → learned decides (keep).
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV60.summer,
        weather: SukoonWeatherV60.heat,
        timeBucket: SukoonTimeBucketV60.morning,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60
      above = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60(
        target: _target(),
        source: _source(),
        learner: learner,
        roomName: 'النوم',
        weekday: 6,
        season: SukoonSeasonV60.summer,
        weather: SukoonWeatherV60.heat,
        timeBucket: SukoonTimeBucketV60.morning,
      );
      expect(above.learnedCount, 1);
      expect(above.result.changedCount, 0);
      expect(above.merged.first.enabled, isFalse);
      expect(above.decisions.single.reasonAr, contains('٦٢٥ بالألف'));
    });

    test('explicit manual resolution always beats the learner', () {
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60 r =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV60.summer,
            weather: SukoonWeatherV60.heat,
            timeBucket: SukoonTimeBucketV60.morning,
            resolutions: const <String, SukoonConflictResolutionV56>{
              'صباحًا@420': SukoonConflictResolutionV56.keepTarget,
            },
          );
      expect(r.learnedCount, 0);
      expect(r.manualCount, 1);
      expect(r.decisions.single.rule, SukoonMergeAutoRuleV56.manualChoice);
      expect(r.decisions.single.reasonAr, contains('يوم السبت'));
      expect(r.result.changedCount, 0);
      expect(r.merged.first.enabled, isFalse);
    });
  });

  group(
    'SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60 widget',
    () {
      testWidgets(
        'sheet reason names room+slot+day+time; override teaches sextuple',
        (WidgetTester tester) async {
          _big(tester);
          final SukoonMergeLearnerV60 learner = _taughtLearner();
          final List<
            SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60
          >
          applied =
              <
                SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60
              >[];
          await tester.pumpWidget(
            _app(
              SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60(
                target: _target(),
                source: _source(),
                learner: learner,
                roomName: 'النوم',
                weekday: DateTime.saturday,
                season: SukoonSeasonV60.summer,
                weather: SukoonWeatherV60.heat,
                timeBucket: SukoonTimeBucketV60.morning,
                sourceRoomName: 'المعيشة',
                onApply: applied.add,
              ),
            ),
          );
          expect(tester.takeException(), isNull);
          expect(find.textContaining('يوم السبت'), findsWidgets);
          expect(find.textContaining('سيحسم التعلّم ١'), findsOneWidget);

          await tester.tap(
            find.byKey(const ValueKey<String>('merge-learn-day-open-v60')),
          );
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey<String>('merge-learn-day-sheet-v60')),
            findsOneWidget,
          );
          expect(find.textContaining('تعلّم في غرفة «النوم»'), findsWidgets);
          expect(find.textContaining('خانة «صباحًا ٧:٠٠»'), findsWidgets);
          expect(find.textContaining('يوم السبت'), findsWidgets);
          expect(
            tester
                .getSize(
                  find.byKey(
                    const ValueKey<String>('merge-learn-day-chip-v60-0-keep'),
                  ),
                )
                .height,
            greaterThanOrEqualTo(48),
          );
          await tester.tap(
            find.byKey(
              const ValueKey<String>('merge-learn-day-chip-v60-0-keep'),
            ),
          );
          await tester.pump();
          // Nothing is learned until confirm.
          expect(
            learner.keepTargetCountForRoomSlotDaySeasonWeatherTime(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV60.summer,
              SukoonWeatherV60.heat,
              SukoonTimeBucketV60.morning,
            ),
            0,
          );

          await tester.ensureVisible(
            find.byKey(const ValueKey<String>('merge-learn-day-confirm-v60')),
          );
          await tester.pumpAndSettle();
          await tester.tap(
            find.byKey(const ValueKey<String>('merge-learn-day-confirm-v60')),
          );
          await tester.pumpAndSettle();
          expect(applied, hasLength(1));
          expect(applied.single.roomName, 'النوم');
          expect(applied.single.weekday, DateTime.saturday);
          expect(applied.single.weather, SukoonWeatherV60.heat);
          expect(applied.single.timeBucket, SukoonTimeBucketV60.morning);
          expect(applied.single.manualCount, 1);
          expect(applied.single.result.changedCount, 0);
          // Recorded into (النوم، صباحًا، السبت) only — not Sunday.
          expect(
            learner.keepTargetCountForRoomSlotDaySeasonWeatherTime(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV60.summer,
              SukoonWeatherV60.heat,
              SukoonTimeBucketV60.morning,
            ),
            1,
          );
          expect(
            learner.totalChoicesForRoomSlotDaySeasonWeatherTime(
              'النوم',
              'صباحًا',
              420,
              7,
              SukoonSeasonV60.summer,
              SukoonWeatherV60.heat,
              SukoonTimeBucketV60.morning,
            ),
            0,
          );
          expect(
            learner.totalChoicesForRoomSlotDaySeasonWeatherTime(
              'النوم',
              'مساءً',
              1170,
              6,
              SukoonSeasonV60.summer,
              SukoonWeatherV60.heat,
              SukoonTimeBucketV60.morning,
            ),
            0,
          );
          expect(learner.totalChoices, 4);
        },
      );

      testWidgets('cancel teaches nothing; defaults never teach', (
        WidgetTester tester,
      ) async {
        _big(tester);
        final SukoonMergeLearnerV60 learner = _taughtLearner();
        final List<
          SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60
        >
        applied =
            <
              SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60
            >[];
        await tester.pumpWidget(
          _app(
            SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60(
              target: _target(),
              source: _source(),
              learner: learner,
              roomName: 'النوم',
              weekday: DateTime.saturday,
              season: SukoonSeasonV60.summer,
              weather: SukoonWeatherV60.heat,
              timeBucket: SukoonTimeBucketV60.morning,
              onApply: applied.add,
            ),
          ),
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('merge-learn-day-open-v60')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('merge-learn-day-chip-v60-0-keep')),
        );
        await tester.pump();
        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('merge-learn-day-cancel-v60')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('merge-learn-day-cancel-v60')),
        );
        await tester.pumpAndSettle();
        expect(applied, isEmpty);
        expect(learner.totalChoices, 3);

        await tester.tap(
          find.byKey(const ValueKey<String>('merge-learn-day-open-v60')),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('merge-learn-day-confirm-v60')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('merge-learn-day-confirm-v60')),
        );
        await tester.pumpAndSettle();
        expect(applied, hasLength(1));
        expect(applied.single.learnedCount, 1);
        expect(learner.totalChoices, 3);
      });

      testWidgets('Sunday surface does not inherit Saturday learning', (
        WidgetTester tester,
      ) async {
        _big(tester);
        await tester.pumpWidget(
          _app(
            SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60(
              target: _target(),
              source: _source(),
              learner: _taughtLearner(),
              roomName: 'النوم',
              weekday: DateTime.sunday,
              season: SukoonSeasonV60.summer,
              weather: SukoonWeatherV60.heat,
              timeBucket: SukoonTimeBucketV60.morning,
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
            SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60(
              target: _target(),
              source: _source(),
              learner: _taughtLearner(),
              roomName: 'النوم',
              weekday: DateTime.saturday,
              season: SukoonSeasonV60.summer,
              weather: SukoonWeatherV60.heat,
              timeBucket: SukoonTimeBucketV60.evening,
              onApply: (_) {},
            ),
          ),
        );
        expect(find.textContaining('المساء'), findsWidgets);
        expect(find.textContaining('سيحسم التعلّم ٠'), findsOneWidget);
      });
    },
  );

  group('SukoonUndoSwipePreview13V60 widget', () {
    List<SukoonUndoEntryV49> entries() => const <SukoonUndoEntryV49>[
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

    test('compact thresholds 30…390, counter names, preview steps', () {
      expect(SukoonUndoSwipePreview13V60.commitThreshold, 30);
      expect(SukoonUndoSwipePreview13V60.stageThresholds, hasLength(13));
      expect(SukoonUndoSwipePreview13V60.stageThresholds.first, 30);
      expect(SukoonUndoSwipePreview13V60.stageThresholds.last, 390);
      expect(sukoonUndoStageThresholdsV60, <double>[
        30,
        60,
        90,
        120,
        150,
        180,
        210,
        240,
        270,
        300,
        330,
        360,
        390,
      ]);
      expect(SukoonUndoSwipePreview13V60.maxOffsetPx, lessThan(21));
      expect(sukoonUndoPreviewStepsV60(absDx: 0, available: 13), 1);
      expect(sukoonUndoPreviewStepsV60(absDx: 30, available: 13), 1);
      expect(sukoonUndoPreviewStepsV60(absDx: 31, available: 13), 1);
      expect(sukoonUndoPreviewStepsV60(absDx: 61, available: 13), 2);
      expect(sukoonUndoPreviewStepsV60(absDx: 361, available: 13), 12);
      expect(sukoonUndoPreviewStepsV60(absDx: 391, available: 13), 13);
      expect(sukoonUndoPreviewStepsV60(absDx: 900, available: 13), 13);
      expect(sukoonUndoPreviewStepsV60(absDx: 900, available: 3), 3);
      expect(sukoonUndoPreviewStepsV60(absDx: 900, available: 0), 0);
      expect(sukoonUndoCounterTextV60(stage: 0), '٠/١٣ · جاهز');
      expect(
        sukoonUndoCounterTextV60(stage: 3, actionLabel: 'حذف ٣ ملفات'),
        '٣/١٣ · حذف',
      );
      expect(sukoonUndoCounterTextV60(stage: 12), '١٢/١٣ · الثانية عشرة');
      expect(sukoonUndoCounterTextV60(stage: 13), '١٣/١٣ · الثالثة عشرة');
      expect(sukoonUndoCounterTextV60(stage: 99), '١٣/١٣ · الثالثة عشرة');
      expect(sukoonUndoStageNameV60(1), 'الأولى');
      expect(sukoonUndoStageNameV60(13), 'الثالثة عشرة');
      expect(sukoonUndoStageOrdinalNamesArV60, hasLength(14));
    });

    testWidgets(
      'counter always visible naming stage; commits exactly thirteen',
      (WidgetTester tester) async {
        _big(tester);
        final List<int> undoSteps = <int>[];
        await tester.pumpWidget(
          _app(
            SukoonUndoSwipePreview13V60(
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
          find.byKey(const ValueKey<String>('undo-swipe13-counter-v60')),
          findsOneWidget,
        );
        expect(find.text('٠/١٣ · جاهز'), findsOneWidget);

        final Offset start =
            tester.getCenter(
              find.byKey(const ValueKey<String>('undo-swipe-preview13-v60')),
            ) +
            const Offset(220, 0);
        final TestGesture gesture = await tester.startGesture(start);
        await gesture.moveBy(const Offset(-50, 0)); // past ٤٠
        await tester.pump();
        expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
        expect(find.text('١/١٣ · حفظ'), findsOneWidget);
        await gesture.moveBy(const Offset(-30, 0)); // ٩٠ > ٨٠
        await tester.pump();
        expect(
          find.textContaining('التراجع خطوتين: حفظ، تصدير'),
          findsOneWidget,
        );
        expect(find.text('٢/١٣ · تصدير'), findsOneWidget);
        await gesture.moveBy(const Offset(-30, 0)); // ١٣٠ > ١٢٠
        await tester.pump();
        expect(find.textContaining('التراجع ٣ خطوات'), findsOneWidget);
        expect(find.text('٣/١٣ · أرشفة'), findsOneWidget);
        await gesture.moveBy(const Offset(-30, 0)); // ١٧٠
        await tester.pump();
        expect(find.text('٤/١٣ · ضغط'), findsOneWidget);
        await gesture.moveBy(const Offset(-30, 0)); // ٢١٠
        await tester.pump();
        expect(find.text('٥/١٣ · تسمية'), findsOneWidget);
        await gesture.moveBy(const Offset(-30, 0)); // ٢٥٠
        await tester.pump();
        expect(find.text('٦/١٣ · حذف'), findsOneWidget);
        await gesture.moveBy(const Offset(-30, 0)); // ٢٩٠
        await tester.pump();
        expect(find.text('٧/١٣ · نقل'), findsOneWidget);
        await gesture.moveBy(const Offset(-30, 0)); // ٣٣٠
        await tester.pump();
        expect(find.text('٨/١٣ · إنشاء'), findsOneWidget);
        await gesture.moveBy(const Offset(-30, 0)); // ٣٧٠
        await tester.pump();
        expect(find.text('٩/١٣ · إعدادات'), findsOneWidget);
        await gesture.moveBy(const Offset(-30, 0)); // ٤١٠ > ٤٠٠
        await tester.pump();
        expect(find.text('١٠/١٣ · حرارة'), findsOneWidget);
        await gesture.moveBy(const Offset(-30, 0)); // ٣٩٠ > ٣٦٣
        await tester.pump();
        expect(find.text('١١/١٣ · فتح'), findsOneWidget);
        await gesture.moveBy(const Offset(-30, 0)); // ٤٢٤ > ٣٩٦
        await tester.pump();
        expect(find.text('١٢/١٣ · بدء'), findsOneWidget);
        await gesture.moveBy(const Offset(-30, 0)); // ٤٥٨ > ٤٢٩
        await tester.pump();
        expect(find.text('١٣/١٣ · تهيئة'), findsOneWidget);
        final Text preview = tester.widget<Text>(
          find.byKey(const ValueKey<String>('undo-swipe13-preview-text-v60')),
        );
        expect(
          preview.data,
          'التراجع ١٣ خطوات: حفظ، تصدير، أرشفة، ضغط، تسمية، حذف، '
          'نقل، إنشاء، إعدادات، حرارة، فتح، بدء، تهيئة',
        );
        expect(preview.maxLines, lessThanOrEqualTo(3));
        expect(
          find.byKey(const ValueKey<String>('undo-swipe13-mini-dots-v60')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await gesture.up();
        await tester.pump();
        // Commits exactly the previewed count.
        expect(undoSteps, <int>[13]);
        expect(find.text('٠/١٣ · جاهز'), findsOneWidget);
      },
    );

    testWidgets('semantics names the stage: المرحلة X من ١٣', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview13V60(
            entries: entries(),
            onUndoSteps: (_) {},
            onRedoSteps: (_) {},
          ),
          width: 500,
        ),
      );
      expect(
        find.bySemanticsLabel(RegExp('المرحلة ٠ من ١٣: جاهز')),
        findsWidgets,
      );
      final Offset start =
          tester.getCenter(
            find.byKey(const ValueKey<String>('undo-swipe-preview13-v60')),
          ) +
          const Offset(220, 0);
      final TestGesture gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(-100, 0)); // stage ٣
      await tester.pump();
      expect(find.text('٣/١٣ · أرشفة'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('المرحلة ٣ من ١٣: أرشفة')),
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
          SukoonUndoSwipePreview13V60(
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
      expect(find.text('٠/١٣ · جاهز'), findsOneWidget);
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview13-v60')),
      );
      TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-30, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(undoSteps, isEmpty);
      expect(find.text('٠/١٣ · جاهز'), findsOneWidget);

      gesture = await tester.startGesture(center + const Offset(220, 0));
      await gesture.moveBy(const Offset(-460, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوتين: نقل، إنشاء'), findsOneWidget);
      expect(find.text('٢/١٣ · إنشاء'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[2]);
    });

    testWidgets('redo is the reverse swipe, up to thirteen, counter named', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> redoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview13V60(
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
      expect(find.text('٠/١٣ · جاهز'), findsOneWidget);
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview13-v60')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(220, 0),
      );
      await gesture.moveBy(const Offset(100, 0)); // stage ٣ redo
      await tester.pump();
      expect(find.textContaining('الإعادة ٣ خطوات'), findsOneWidget);
      expect(find.text('٣/١٣ · أرشفة'), findsOneWidget);
      await gesture.moveBy(const Offset(330, 0)); // ٤٦٠ > ٤٢٩
      await tester.pump();
      expect(find.textContaining('الإعادة ١٣ خطوات'), findsOneWidget);
      expect(find.text('١٣/١٣ · تهيئة'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(redoSteps, <int>[13]);
      expect(find.text('٠/١٣ · جاهز'), findsOneWidget);
    });

    testWidgets('LTR mirrors; keyboard commits one step each way', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview13V60(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
          width: 500,
          rtl: false,
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview13-v60')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(100, 0),
      );
      await gesture.moveBy(const Offset(50, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
      expect(find.text('١/١٣ · حفظ'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[1]);

      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe-preview13-v60')),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(undoSteps, <int>[1, 1]);

      final List<int> rtlUndo = <int>[];
      final List<int> rtlRedo = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview13V60(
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
        find.byKey(const ValueKey<String>('undo-swipe-preview13-v60')),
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
              find.byKey(const ValueKey<String>('undo-swipe13-undo-v60')),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe13-undo-v60')),
      );
      await tester.pump();
      expect(rtlUndo, <int>[1, 1]);
    });
  });

  group('SukoonControlAuditV60', () {
    test('version stamp and audit clears the ≤٥/٣٠ gate', () {
      expect(sukoonControlsV60Version, '60.0.0');
      expect(SukoonControlAuditV60.controlNames, hasLength(4));
      expect(SukoonControlAuditV60.check().passed, isTrue);
      expect(SukoonControlAuditV60.check().totalPoints, lessThanOrEqualTo(5));
      expect(
        SukoonControlAuditV60.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isTrue,
      );
      expect(
        SukoonControlAuditV60.passes(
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
