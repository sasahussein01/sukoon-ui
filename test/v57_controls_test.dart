import 'dart:convert' show jsonDecode;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
// Public export on purpose: the sheets open through the fork's
// showModalBottomSheet, which needs the fork MaterialApp's
// localizations — exactly how the demo screens host these controls.
import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v57 controls gen 18 — pure eight-room transition
// (balanced ٤+٤ rows, all / some / none together, pending, done,
// midnight wrap, instant, empty, summary helper), seven-file
// self-describing bundle (Arabic README + CHANGELOG +
// CONTRIBUTING + SECURITY + data.csv + report.md + manifest
// agreeing, FNV-1a fingerprints cover SECURITY, integrity-not-
// signature disclosed, shares summing to ١٠٠٠٠, deterministic,
// throws, verify catches tampered/missing SECURITY and every
// other doc), per (room, slot, weekday) merge learner (separate
// confidence/history per triple, another day/slot/room never
// teaches, tie teaches nothing) and per triple learned merge
// (≥٦٠٠‰ in that same room+slot+day decides with a reason naming
// room, slot and day, below it auto rules, manual always wins),
// eight-room island widget (balanced ٤+٤, ≥٤٨px cells, tap names
// the room in full, ٩٢٪, no overflow), bundle sheet (SECURITY
// preview + verify verdict, one host call, confirm/cancel
// draft), merge-learn-per-day sheet (learned reason names room +
// slot + day, chip override records into that triple only on
// confirm, cancel teaches nothing, defaults never teach), undo
// swipe ١–١٠ compact stages with always-visible counter naming
// the current stage + cancel + redo + cap + LTR + keyboard,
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

/// Eight rooms, all inside their ramps at ٧:٤٥ (minute ٤٦٥); the
/// sixth has a long name to exercise abbreviation.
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

/// Learner taught ٣× useSource for (النوم، صباحًا ٧:٠٠، السبت=٦)
/// only — ١٠٠٠‰ in that triple, nothing anywhere else.
SukoonMergeLearnerV57 _taughtLearner() {
  final SukoonMergeLearnerV57 learner = SukoonMergeLearnerV57();
  for (int i = 0; i < 3; i++) {
    learner.recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      weekday: DateTime.saturday,
      resolution: SukoonConflictResolutionV56.useSource,
    );
  }
  return learner;
}

SukoonExportBundleSecurityV57 _bundle() => sukoonCompareBundleSecurityV57(
  title: 'مقارنة الاستهلاك',
  periods: _periods(),
  rangeStart: 20,
  rangeEnd: 80,
  unit: 'واط',
);

void main() {
  group('sukoonEightRoomTransitionV57 pure', () {
    test('balanced row sizes: ٨ is exactly ٤+٤', () {
      expect(sukoonEightRoomRowSizesV57(8), <int>[4, 4]);
      expect(sukoonEightRoomRowSizesV57(7), <int>[4, 3]);
      expect(sukoonEightRoomRowSizesV57(6), <int>[3, 3]);
      expect(sukoonEightRoomRowSizesV57(5), <int>[3, 2]);
      expect(sukoonEightRoomRowSizesV57(4), <int>[4]);
      expect(sukoonEightRoomRowSizesV57(3), <int>[3]);
      expect(sukoonEightRoomRowSizesV57(1), <int>[1]);
      expect(sukoonEightRoomRowSizesV57(0), isEmpty);
      expect(sukoonEightRoomRowSizesV57(9), <int>[4, 4, 1]);
    });

    test('all eight transitioning together at ٧:٤٥, rows ٤+٤', () {
      final SukoonEightRoomTransitionV57 r = sukoonEightRoomTransitionV57(
        rooms: _rooms(),
        nowMinute: 465,
      );
      expect(r.states, hasLength(8));
      expect(r.rowSizes, <int>[4, 4]);
      expect(r.rows, hasLength(2));
      expect(r.rows[0], hasLength(4));
      expect(r.rows[1], hasLength(4));
      expect(r.rows[0].first.room.name, 'المعيشة');
      expect(r.rows[1].first.room.name, 'الأطفال');
      expect(r.rows[1].last.room.name, 'الشرفة');
      expect(r.transitioningCount, 8);
      expect(r.allTogether, isTrue);
      expect(r.anyTransitioning, isTrue);
      expect(r.summary, 'الغرف الثماني تنتقل الآن معًا');
      expect(r.summaryAr, r.summary);
      expect(
        sukoonEightRoomSummaryV57(rooms: _rooms(), nowMinute: 465),
        'الغرف الثماني تنتقل الآن معًا',
      );
      // المعيشة: ٤٥/٦٠ through ٢٠→٢٤ = ٢٣٫٠°.
      expect(r.states[0].progress, closeTo(0.75, 1e-9));
      expect(r.states[0].currentTemp, closeTo(23, 1e-9));
      expect(r.states[0].line, 'المعيشة: صباح ← عمل · ٢٣٫٠°');
      expect(r.averageProgress, greaterThan(0));
      expect(r.finishingSoonest, isNotNull);
    });

    test('some transitioning names them; pending and done honest', () {
      final SukoonEightRoomTransitionV57 early = sukoonEightRoomTransitionV57(
        rooms: _rooms(),
        nowMinute: 300,
      );
      expect(early.transitioningCount, 0);
      expect(early.allTogether, isFalse);
      expect(early.summary, contains('لا انتقال الآن'));
      expect(early.summary, contains('المطبخ'));

      final SukoonEightRoomTransitionV57 late = sukoonEightRoomTransitionV57(
        rooms: _rooms(),
        nowMinute: 900,
      );
      expect(late.transitioningCount, 0);
      expect(late.summary, 'اكتمل انتقال كل الغرف');
      expect(late.averageProgress, 1);

      final SukoonEightRoomTransitionV57 some = sukoonEightRoomTransitionV57(
        rooms: _rooms(),
        nowMinute: 445,
      );
      expect(some.anyTransitioning, isTrue);
      expect(some.allTogether, isFalse);
      expect(some.summary, contains('تنتقل'));
      expect(some.summary, contains('من ٨ غرف الآن'));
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
      final SukoonEightRoomTransitionV57 r = sukoonEightRoomTransitionV57(
        rooms: night,
        nowMinute: 15,
      );
      expect(r.states[0].inTransition, isTrue);
      expect(r.states[0].progress, closeTo(0.75, 1e-9));
      expect(r.states[1].isPending, isTrue);
      final SukoonEightRoomTransitionV57 after = sukoonEightRoomTransitionV57(
        rooms: night,
        nowMinute: 90,
      );
      expect(after.states[1].isDone, isTrue);
      expect(after.states[1].inTransition, isFalse);

      final SukoonEightRoomTransitionV57 empty = sukoonEightRoomTransitionV57(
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

  group('SukoonEightRoomLiveIslandV57 widget', () {
    testWidgets('eight cells balanced ٤+٤ ≥٤٨px; tap names room in full', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> taps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonEightRoomLiveIslandV57(
            rooms: _rooms(),
            nowMinute: 465,
            onRoomTap: taps.add,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('الغرف الثماني تنتقل الآن معًا'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('eight-room-cells-row-v57-0')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('eight-room-cells-row-v57-1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('eight-room-cells-row-v57-2')),
        findsNothing,
      );
      for (int i = 0; i < 8; i++) {
        final Finder cell = find.byKey(
          ValueKey<String>('eight-room-cell-v57-$i'),
        );
        expect(cell, findsOneWidget);
        final Size size = tester.getSize(cell);
        expect(size.height, greaterThanOrEqualTo(48), reason: 'cell $i height');
        expect(size.width, greaterThanOrEqualTo(48), reason: 'cell $i width');
        expect(
          find.byKey(ValueKey<String>('eight-room-progress-v57-$i')),
          findsOneWidget,
        );
      }
      // Balanced ٤+٤: cells ٠–٣ share a top, cells ٤–٧ below them,
      // and both rows hold four cells of equal width.
      double topOf(int i) => tester
          .getTopLeft(find.byKey(ValueKey<String>('eight-room-cell-v57-$i')))
          .dy;
      double widthOf(int i) => tester
          .getSize(find.byKey(ValueKey<String>('eight-room-cell-v57-$i')))
          .width;
      expect(topOf(1), topOf(0));
      expect(topOf(3), topOf(0));
      expect(topOf(4), greaterThan(topOf(0)));
      expect(topOf(7), topOf(4));
      expect(widthOf(7), closeTo(widthOf(0), 0.5));
      // Name + temp + percent on the cell; abbreviated long name.
      expect(find.textContaining('٢٣٫٠° ٧٥٪'), findsOneWidget);
      expect(find.text('الضيوف…'), findsOneWidget);
      expect(find.textContaining('المحددة: المعيشة'), findsOneWidget);
      final Size island = tester.getSize(
        find.byKey(const ValueKey<String>('eight-room-island-v57')),
      );
      expect(island.width, closeTo(350 * 0.92, 0.5));

      await tester.tap(
        find.byKey(const ValueKey<String>('eight-room-cell-v57-5')),
      );
      await tester.pump();
      expect(taps, <int>[5]);
      expect(
        find.textContaining('المحددة: غرفة الضيوف الكبيرة'),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('eight-room-cell-v57-7')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7]);
      expect(find.textContaining('المحددة: الشرفة'), findsOneWidget);
      // Keyboard: Enter re-activates the focused cell.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(taps, <int>[5, 7, 7]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dark + pending rooms render without overflow at ٣٩٠', (
      WidgetTester tester,
    ) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonEightRoomLiveIslandV57(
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
        find.byKey(const ValueKey<String>('eight-room-island-v57')),
      );
      expect(island.width, lessThanOrEqualTo(390));
    });
  });

  group('sukoonCompareBundleSecurityV57 pure', () {
    test('seven files in order, SECURITY included, all agreeing', () {
      final SukoonExportBundleSecurityV57 bundle = _bundle();
      expect(bundle.files, hasLength(7));
      expect(bundle.filenames, <String>[
        'README.md',
        'CHANGELOG.md',
        'CONTRIBUTING.md',
        'SECURITY.md',
        'data.csv',
        'report.md',
        'manifest.json',
      ]);
      expect(bundle.readme.mime, 'text/markdown');
      expect(bundle.security.name, 'SECURITY.md');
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
      expect(bundle.changelog.content, contains('٥٧٫٠٫٠'));
      expect(bundle.changelog.content, contains('SECURITY.md'));
      expect(bundle.contributing.content, contains('SECURITY.md'));
      expect(bundle.contributing.content, contains('الملفات السبعة'));

      final Map<String, Object?> manifest = bundle.manifestMap;
      expect(manifest['schema'], 'sukoon.compare-bundle/57');
      expect(manifest['security'], 'SECURITY.md');
      expect(manifest['checksumAlgorithm'], 'fnv1a-32');
      expect(manifest['shareBasisPointsTotal'], 10000);
      expect(manifest['totalInRange'], 6);
      final List<Object?> files = manifest['files']! as List<Object?>;
      expect(files, hasLength(7));
      // Fingerprints cover SECURITY.md with matching bytes/checksum.
      final Map<dynamic, dynamic> securityEntry = files
          .whereType<Map<dynamic, dynamic>>()
          .firstWhere((Map<dynamic, dynamic> e) => e['name'] == 'SECURITY.md');
      expect(
        securityEntry['checksum'],
        sukoonBundleChecksumV57(bundle.security.content),
      );
      expect(
        securityEntry['bytes'],
        sukoonBundleBytesV57(bundle.security.content),
      );
      expect(sukoonVerifyBundleManifestV57(bundle), isEmpty);
      // Manifest is valid JSON on its own.
      expect(jsonDecode(bundle.manifestJson), isA<Map<dynamic, dynamic>>());
    });

    test('SECURITY.md: integrity-not-signature + reporting, Arabic', () {
      final SukoonExportBundleSecurityV57 bundle =
          sukoonCompareBundleSecurityV57(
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
      expect(sukoonVerifyBundleManifestV57(bundle), isEmpty);

      // Without a contact, reporting goes through the host channel.
      expect(_bundle().security.content, contains('قناة الدعم'));
    });

    test('verify catches tampered/missing SECURITY and every doc', () {
      final SukoonExportBundleSecurityV57 bundle = _bundle();
      SukoonExportBundleSecurityV57 rebuild(
        List<SukoonBundleFileV56> files, [
        String? manifestJson,
      ]) => SukoonExportBundleSecurityV57(
        files: files,
        manifestJson: manifestJson ?? bundle.manifestJson,
      );

      for (final String doc in <String>[
        'README.md',
        'CHANGELOG.md',
        'CONTRIBUTING.md',
        'SECURITY.md',
        'data.csv',
        'report.md',
      ]) {
        final List<SukoonBundleFileV56> tampered = <SukoonBundleFileV56>[
          for (final SukoonBundleFileV56 f in bundle.files)
            f.name == doc ? f.copyWith(content: '${f.content}عبث') : f,
        ];
        expect(
          sukoonVerifyBundleManifestV57(rebuild(tampered)),
          contains('بصمة مختلفة: $doc'),
          reason: 'tampered $doc',
        );
        final List<SukoonBundleFileV56> missing = <SukoonBundleFileV56>[
          for (final SukoonBundleFileV56 f in bundle.files)
            if (f.name != doc) f,
        ];
        expect(
          sukoonVerifyBundleManifestV57(rebuild(missing)),
          contains('ملف مفقود: $doc'),
          reason: 'missing $doc',
        );
      }
      // Missing manifest file itself is reported too.
      expect(
        sukoonVerifyBundleManifestV57(
          rebuild(<SukoonBundleFileV56>[
            for (final SukoonBundleFileV56 f in bundle.files)
              if (f.name != 'manifest.json') f,
          ]),
        ),
        contains('ملف مفقود: manifest.json'),
      );
      // Unreadable manifest never throws.
      expect(
        sukoonVerifyBundleManifestV57(rebuild(bundle.files, 'ليس JSON')),
        <String>['البيان غير قابل للقراءة'],
      );
    });

    test('deterministic; zero range gives zero shares; throws', () {
      expect(_bundle(), _bundle());
      expect(_bundle().manifestJson, _bundle().manifestJson);
      expect(_bundle().security.content, _bundle().security.content);

      final SukoonExportBundleSecurityV57 empty =
          sukoonCompareBundleSecurityV57(
            title: 'فارغة',
            periods: _periods(),
            rangeStart: 200,
            rangeEnd: 300,
            unit: 'واط',
          );
      expect(empty.manifestMap['shareBasisPointsTotal'], 0);
      expect(sukoonVerifyBundleManifestV57(empty), isEmpty);

      expect(
        () => sukoonCompareBundleSecurityV57(
          title: '  ',
          periods: _periods(),
          rangeStart: 0,
          rangeEnd: 1,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        () => sukoonCompareBundleSecurityV57(
          title: 'مقارنة',
          periods: _periods(),
          rangeStart: 10,
          rangeEnd: 1,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        SukoonRangeCompareBundleSecurityV57.sharesBasisPoints(<int>[1, 1, 1]),
        <int>[3334, 3333, 3333],
      );
    });
  });

  group('SukoonRangeCompareBundleSecurityV57 widget', () {
    testWidgets('sheet previews SECURITY + verify, exports seven files', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<SukoonExportBundleSecurityV57> exported =
          <SukoonExportBundleSecurityV57>[];
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleSecurityV57(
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
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v57')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v57')),
        findsOneWidget,
      );
      expect(find.textContaining('sukoon.compare-bundle/57'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('range-sheet-readme-v57')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-security-v57')),
        findsOneWidget,
      );
      expect(find.textContaining('SECURITY.md'), findsWidgets);
      expect(find.textContaining('ليست توقيعًا رقميًا'), findsWidgets);
      expect(
        find.byKey(const ValueKey<String>('range-sheet-verify-v57')),
        findsOneWidget,
      );
      expect(find.textContaining('التحقق من البيان: سليم'), findsOneWidget);
      expect(
        find.textContaining(
          'README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md + '
          'data.csv + report.md + manifest.json',
        ),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v57')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-export-v57')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-export-v57')),
      );
      await tester.pump();
      expect(exported, hasLength(1));
      expect(exported.single.files, hasLength(7));
      expect(exported.single.filenames[3], 'SECURITY.md');
      expect(exported.single.filenames[4], 'data.csv');
      expect(exported.single.filenames[5], 'report.md');
      expect(sukoonVerifyBundleManifestV57(exported.single), isEmpty);

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v57')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v57')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v57')),
        findsNothing,
      );
      expect(find.text('٢١ – ٨٠ واط'), findsOneWidget);
      expect(
        find.byKey(
          const ValueKey<String>('range-compare-bundle-filenames-v57'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('cancel discards the draft range', (WidgetTester tester) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleSecurityV57(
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
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v57')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v57')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v57')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v57')),
      );
      await tester.pumpAndSettle();
      expect(find.text('٢٠ – ٨٠ واط'), findsOneWidget);
    });
  });

  group('SukoonMergeLearnerV57 pure', () {
    test('weekday names and wrapping', () {
      expect(sukoonWeekdayNameArV57(DateTime.monday), 'الاثنين');
      expect(sukoonWeekdayNameArV57(DateTime.saturday), 'السبت');
      expect(sukoonWeekdayNameArV57(DateTime.sunday), 'الأحد');
      expect(sukoonNormalizeWeekdayV57(8), 1);
      expect(sukoonNormalizeWeekdayV57(0), 7);
      expect(sukoonWeekdayNamesArV57, hasLength(7));
    });

    test('separate confidence and history per (room, slot, day)', () {
      final SukoonMergeLearnerV57 learner = _taughtLearner();
      // The taught triple: النوم + صباحًا ٧:٠٠ + السبت.
      expect(learner.totalChoicesForRoomSlotDay('النوم', 'صباحًا', 420, 6), 3);
      expect(
        learner.useSourceCountForRoomSlotDay('النوم', 'صباحًا', 420, 6),
        3,
      );
      expect(
        learner.confidencePermilleForRoomSlotDay('النوم', 'صباحًا', 420, 6),
        1000,
      );
      expect(
        learner.preferredResolutionForRoomSlotDay('النوم', 'صباحًا', 420, 6),
        SukoonConflictResolutionV56.useSource,
      );
      // Isolation: other day, other slot, other room — all empty.
      expect(
        learner.totalChoicesForRoomSlotDay('النوم', 'صباحًا', 420, 7),
        0,
        reason: 'Sunday never inherits Saturday',
      );
      expect(
        learner.confidencePermilleForRoomSlotDay('النوم', 'صباحًا', 420, 5),
        0,
      );
      expect(
        learner.totalChoicesForRoomSlotDay('النوم', 'مساءً', 1170, 6),
        0,
        reason: 'another slot same day',
      );
      expect(
        learner.totalChoicesForRoomSlotDay('النوم', 'صباحًا', 480, 6),
        0,
        reason: 'same label, another minute',
      );
      expect(
        learner.totalChoicesForRoomSlotDay('المعيشة', 'صباحًا', 420, 6),
        0,
        reason: 'another room',
      );
      expect(
        learner.preferredResolutionForRoomSlotDay('النوم', 'صباحًا', 420, 7),
        isNull,
      );
      expect(
        learner.historyForRoomSlotDay('النوم', 'صباحًا', 420, 6),
        hasLength(3),
      );
      expect(learner.historyForRoomSlotDay('النوم', 'صباحًا', 420, 7), isEmpty);
      expect(learner.historyForRoomDay('النوم', 6), hasLength(3));
      expect(learner.historyForRoomDay('النوم', 7), isEmpty);
      expect(learner.learnedRooms, <String>['النوم']);
      expect(learner.learnedWeekdaysForRoom('النوم'), <int>[6]);
      expect(learner.learnedSlotsForRoomDay('النوم', 6), <String>[
        'صباحًا@420',
      ]);
      expect(learner.learnedSlotsForRoomDay('النوم', 7), isEmpty);
      expect(learner.totalChoices, 3);
      expect(learner.history.first.weekdayName, 'السبت');
      expect(learner.history.first.line, contains('يوم السبت'));

      final String explanation = learner.explanationArForRoomSlotDay(
        'النوم',
        'صباحًا',
        420,
        6,
      );
      expect(explanation, contains('«النوم»'));
      expect(explanation, contains('«صباحًا ٧:٠٠»'));
      expect(explanation, contains('يوم السبت'));
      expect(explanation, contains('١٠٠٠ بالألف'));
      expect(
        learner.explanationArForRoomSlotDay('النوم', 'صباحًا', 420, 7),
        contains('لم يتعلّم'),
      );
      expect(
        learner.explanationArForRoomDay('النوم', 7),
        contains('يوم الأحد'),
      );
    });

    test('a tie in one triple teaches nothing there', () {
      final SukoonMergeLearnerV57 learner = SukoonMergeLearnerV57();
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        resolution: SukoonConflictResolutionV56.useSource,
      );
      expect(
        learner.confidencePermilleForRoomSlotDay('النوم', 'صباحًا', 420, 6),
        500,
      );
      expect(
        learner.preferredResolutionForRoomSlotDay('النوم', 'صباحًا', 420, 6),
        isNull,
      );
      expect(
        learner.explanationArForRoomSlotDay('النوم', 'صباحًا', 420, 6),
        contains('تعادل'),
      );
    });

    test('clearRoomSlotDay / clearRoomDay forget only their scope', () {
      final SukoonMergeLearnerV57 learner = _taughtLearner();
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 7,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      learner.clearRoomSlotDay('النوم', 'صباحًا', 420, 6);
      expect(learner.totalChoicesForRoomSlotDay('النوم', 'صباحًا', 420, 6), 0);
      expect(learner.totalChoicesForRoomSlotDay('النوم', 'صباحًا', 420, 7), 1);
      learner.clearRoomDay('النوم', 7);
      expect(learner.totalChoices, 0);
      expect(learner.learnedRooms, isEmpty);
    });
  });

  group('sukoonScheduleMergeLearnPerRoomSlotDayV57 pure', () {
    test('≥٦٠٠‰ in same room+slot+day decides, reason names all three', () {
      final SukoonScheduleMergeLearnPerRoomSlotDayResultV57 r =
          sukoonScheduleMergeLearnPerRoomSlotDayV57(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
          );
      expect(r.weekday, DateTime.saturday);
      expect(r.weekdayName, 'السبت');
      expect(r.learnedCount, 1);
      expect(r.decisions, hasLength(1));
      expect(r.decisions.single.rule, SukoonMergeAutoRuleV56.learnedPreference);
      expect(r.decisions.single.reasonAr, contains('غرفة «النوم»'));
      expect(r.decisions.single.reasonAr, contains('خانة «صباحًا ٧:٠٠»'));
      expect(r.decisions.single.reasonAr, contains('يوم السبت'));
      expect(r.decisions.single.reasonAr, contains('١٠٠٠ بالألف'));
      // useSource won: merged صباحًا is on/٢٢, رياضة added.
      expect(r.result.changedCount, 1);
      expect(r.result.addedCount, 1);
      expect(r.merged.first.enabled, isTrue);
      expect(r.merged.first.temp, 22);
      expect(r.summaryAr, contains('يوم السبت'));
    });

    test('another day, slot or room never decides here', () {
      // Same room+slot, Sunday: Saturday's learning must not leak.
      final SukoonScheduleMergeLearnPerRoomSlotDayResultV57 sunday =
          sukoonScheduleMergeLearnPerRoomSlotDayV57(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.sunday,
          );
      expect(sunday.learnedCount, 0);
      expect(
        sunday.decisions.single.rule,
        isNot(SukoonMergeAutoRuleV56.learnedPreference),
      );
      // Auto rule instead: enabled source wins (announced).
      expect(sunday.decisions.single.rule, SukoonMergeAutoRuleV56.enabledWins);

      // Same day+slot, another room.
      final SukoonScheduleMergeLearnPerRoomSlotDayResultV57 otherRoom =
          sukoonScheduleMergeLearnPerRoomSlotDayV57(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'المعيشة',
            weekday: DateTime.saturday,
          );
      expect(otherRoom.learnedCount, 0);

      // Same room+day, taught on a different slot.
      final SukoonMergeLearnerV57 otherSlot = SukoonMergeLearnerV57();
      for (int i = 0; i < 3; i++) {
        otherSlot.recordManualChoice(
          roomName: 'النوم',
          label: 'مساءً',
          minute: 1170,
          weekday: DateTime.saturday,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      final SukoonScheduleMergeLearnPerRoomSlotDayResultV57 r =
          sukoonScheduleMergeLearnPerRoomSlotDayV57(
            target: _target(),
            source: _source(),
            learner: otherSlot,
            roomName: 'النوم',
            weekday: DateTime.saturday,
          );
      expect(r.learnedCount, 0);
    });

    test('below ٦٠٠‰ in that triple the suggestion is not applied', () {
      final SukoonMergeLearnerV57 learner = SukoonMergeLearnerV57();
      // ٢ keep vs ٣ use on Saturday = ٦٠٠‰ exactly → decides.
      // ٢ keep vs ٢ use... build ٥٠٠‰ tie and ٥٧١‰ (٤/٧) cases.
      for (int i = 0; i < 4; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      for (int i = 0; i < 3; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          resolution: SukoonConflictResolutionV56.useSource,
        );
      }
      expect(
        learner.confidencePermilleForRoomSlotDay('النوم', 'صباحًا', 420, 6),
        571,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDayResultV57 below =
          sukoonScheduleMergeLearnPerRoomSlotDayV57(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: 6,
          );
      expect(below.learnedCount, 0);

      // One more keep: ٥/٨ = ٦٢٥‰ ≥ ٦٠٠ → learned decides (keep).
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDayResultV57 above =
          sukoonScheduleMergeLearnPerRoomSlotDayV57(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: 6,
          );
      expect(above.learnedCount, 1);
      expect(above.result.changedCount, 0);
      expect(above.merged.first.enabled, isFalse);
      expect(above.decisions.single.reasonAr, contains('٦٢٥ بالألف'));
    });

    test('explicit manual resolution always beats the learner', () {
      final SukoonScheduleMergeLearnPerRoomSlotDayResultV57 r =
          sukoonScheduleMergeLearnPerRoomSlotDayV57(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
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

  group('SukoonRoomScheduleMergeLearnPerRoomSlotDayV57 widget', () {
    testWidgets('sheet reason names room+slot+day; override teaches triple', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SukoonMergeLearnerV57 learner = _taughtLearner();
      final List<SukoonScheduleMergeLearnPerRoomSlotDayResultV57> applied =
          <SukoonScheduleMergeLearnPerRoomSlotDayResultV57>[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotDayV57(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            sourceRoomName: 'المعيشة',
            onApply: applied.add,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('يوم السبت'), findsWidgets);
      expect(find.textContaining('سيحسم التعلّم ١'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-open-v57')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('merge-learn-day-sheet-v57')),
        findsOneWidget,
      );
      expect(find.textContaining('تعلّم في غرفة «النوم»'), findsWidgets);
      expect(find.textContaining('خانة «صباحًا ٧:٠٠»'), findsWidgets);
      expect(find.textContaining('يوم السبت'), findsWidgets);
      expect(
        tester
            .getSize(
              find.byKey(
                const ValueKey<String>('merge-learn-day-chip-v57-0-keep'),
              ),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-chip-v57-0-keep')),
      );
      await tester.pump();
      // Nothing is learned until confirm.
      expect(
        learner.keepTargetCountForRoomSlotDay('النوم', 'صباحًا', 420, 6),
        0,
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v57')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v57')),
      );
      await tester.pumpAndSettle();
      expect(applied, hasLength(1));
      expect(applied.single.roomName, 'النوم');
      expect(applied.single.weekday, DateTime.saturday);
      expect(applied.single.manualCount, 1);
      expect(applied.single.result.changedCount, 0);
      // Recorded into (النوم، صباحًا، السبت) only — not Sunday.
      expect(
        learner.keepTargetCountForRoomSlotDay('النوم', 'صباحًا', 420, 6),
        1,
      );
      expect(learner.totalChoicesForRoomSlotDay('النوم', 'صباحًا', 420, 7), 0);
      expect(learner.totalChoicesForRoomSlotDay('النوم', 'مساءً', 1170, 6), 0);
      expect(learner.totalChoices, 4);
    });

    testWidgets('cancel teaches nothing; defaults never teach', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SukoonMergeLearnerV57 learner = _taughtLearner();
      final List<SukoonScheduleMergeLearnPerRoomSlotDayResultV57> applied =
          <SukoonScheduleMergeLearnPerRoomSlotDayResultV57>[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotDayV57(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            onApply: applied.add,
          ),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-open-v57')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-chip-v57-0-keep')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-cancel-v57')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-cancel-v57')),
      );
      await tester.pumpAndSettle();
      expect(applied, isEmpty);
      expect(learner.totalChoices, 3);

      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-open-v57')),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v57')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v57')),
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
          SukoonRoomScheduleMergeLearnPerRoomSlotDayV57(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.sunday,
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
    });
  });

  group('SukoonUndoSwipePreview10V57 widget', () {
    List<SukoonUndoEntryV49> entries() => const <SukoonUndoEntryV49>[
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

    test('compact thresholds 40…400, counter names, preview steps', () {
      expect(SukoonUndoSwipePreview10V57.commitThreshold, 40);
      expect(SukoonUndoSwipePreview10V57.stageThresholds, hasLength(10));
      expect(SukoonUndoSwipePreview10V57.stageThresholds.first, 40);
      expect(SukoonUndoSwipePreview10V57.stageThresholds.last, 400);
      expect(sukoonUndoStageThresholdsV57, <double>[
        40,
        80,
        120,
        160,
        200,
        240,
        280,
        320,
        360,
        400,
      ]);
      expect(SukoonUndoSwipePreview10V57.maxOffsetPx, lessThan(21));
      expect(sukoonUndoPreviewStepsV57(absDx: 0, available: 10), 1);
      expect(sukoonUndoPreviewStepsV57(absDx: 40, available: 10), 1);
      expect(sukoonUndoPreviewStepsV57(absDx: 41, available: 10), 1);
      expect(sukoonUndoPreviewStepsV57(absDx: 81, available: 10), 2);
      expect(sukoonUndoPreviewStepsV57(absDx: 401, available: 10), 10);
      expect(sukoonUndoPreviewStepsV57(absDx: 900, available: 10), 10);
      expect(sukoonUndoPreviewStepsV57(absDx: 900, available: 3), 3);
      expect(sukoonUndoPreviewStepsV57(absDx: 900, available: 0), 0);
      expect(sukoonUndoCounterTextV57(stage: 0), '٠/١٠ · جاهز');
      expect(
        sukoonUndoCounterTextV57(stage: 3, actionLabel: 'حذف ٣ ملفات'),
        '٣/١٠ · حذف',
      );
      expect(sukoonUndoCounterTextV57(stage: 10), '١٠/١٠ · العاشرة');
      expect(sukoonUndoStageNameV57(1), 'الأولى');
      expect(sukoonUndoStageOrdinalNamesArV57, hasLength(11));
    });

    testWidgets('counter always visible naming stage; commits exactly ten', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview10V57(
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
        find.byKey(const ValueKey<String>('undo-swipe10-counter-v57')),
        findsOneWidget,
      );
      expect(find.text('٠/١٠ · جاهز'), findsOneWidget);

      final Offset start =
          tester.getCenter(
            find.byKey(const ValueKey<String>('undo-swipe-preview10-v57')),
          ) +
          const Offset(220, 0);
      final TestGesture gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(-50, 0)); // past ٤٠
      await tester.pump();
      expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
      expect(find.text('١/١٠ · حفظ'), findsOneWidget);
      await gesture.moveBy(const Offset(-40, 0)); // ٩٠ > ٨٠
      await tester.pump();
      expect(find.textContaining('التراجع خطوتين: حفظ، تصدير'), findsOneWidget);
      expect(find.text('٢/١٠ · تصدير'), findsOneWidget);
      await gesture.moveBy(const Offset(-40, 0)); // ١٣٠ > ١٢٠
      await tester.pump();
      expect(find.textContaining('التراجع ٣ خطوات'), findsOneWidget);
      expect(find.text('٣/١٠ · أرشفة'), findsOneWidget);
      await gesture.moveBy(const Offset(-40, 0)); // ١٧٠
      await tester.pump();
      expect(find.text('٤/١٠ · ضغط'), findsOneWidget);
      await gesture.moveBy(const Offset(-40, 0)); // ٢١٠
      await tester.pump();
      expect(find.text('٥/١٠ · تسمية'), findsOneWidget);
      await gesture.moveBy(const Offset(-40, 0)); // ٢٥٠
      await tester.pump();
      expect(find.text('٦/١٠ · حذف'), findsOneWidget);
      await gesture.moveBy(const Offset(-40, 0)); // ٢٩٠
      await tester.pump();
      expect(find.text('٧/١٠ · نقل'), findsOneWidget);
      await gesture.moveBy(const Offset(-40, 0)); // ٣٣٠
      await tester.pump();
      expect(find.text('٨/١٠ · إنشاء'), findsOneWidget);
      await gesture.moveBy(const Offset(-40, 0)); // ٣٧٠
      await tester.pump();
      expect(find.text('٩/١٠ · إعدادات'), findsOneWidget);
      await gesture.moveBy(const Offset(-40, 0)); // ٤١٠ > ٤٠٠
      await tester.pump();
      final Text preview = tester.widget<Text>(
        find.byKey(const ValueKey<String>('undo-swipe10-preview-text-v57')),
      );
      expect(
        preview.data,
        'التراجع ١٠ خطوات: حفظ، تصدير، أرشفة، ضغط، تسمية، حذف، '
        'نقل، إنشاء، إعدادات، حرارة',
      );
      expect(preview.maxLines, lessThanOrEqualTo(2));
      expect(find.text('١٠/١٠ · حرارة'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await gesture.up();
      await tester.pump();
      // Commits exactly the previewed count.
      expect(undoSteps, <int>[10]);
      expect(find.text('٠/١٠ · جاهز'), findsOneWidget);
    });

    testWidgets('semantics names the stage: المرحلة X من ١٠', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview10V57(
            entries: entries(),
            onUndoSteps: (_) {},
            onRedoSteps: (_) {},
          ),
          width: 500,
        ),
      );
      expect(
        find.bySemanticsLabel(RegExp('المرحلة ٠ من ١٠: جاهز')),
        findsWidgets,
      );
      final Offset start =
          tester.getCenter(
            find.byKey(const ValueKey<String>('undo-swipe-preview10-v57')),
          ) +
          const Offset(220, 0);
      final TestGesture gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(-130, 0)); // stage ٣
      await tester.pump();
      expect(find.text('٣/١٠ · أرشفة'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('المرحلة ٣ من ١٠: أرشفة')),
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
          SukoonUndoSwipePreview10V57(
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
      expect(find.text('٠/١٠ · جاهز'), findsOneWidget);
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview10-v57')),
      );
      TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-40, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(undoSteps, isEmpty);
      expect(find.text('٠/١٠ · جاهز'), findsOneWidget);

      gesture = await tester.startGesture(center + const Offset(220, 0));
      await gesture.moveBy(const Offset(-460, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوتين: نقل، إنشاء'), findsOneWidget);
      expect(find.text('٢/١٠ · إنشاء'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[2]);
    });

    testWidgets('redo is the reverse swipe, up to ten, counter named', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> redoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview10V57(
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
      expect(find.text('٠/١٠ · جاهز'), findsOneWidget);
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview10-v57')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(220, 0),
      );
      await gesture.moveBy(const Offset(130, 0)); // stage ٣ redo
      await tester.pump();
      expect(find.textContaining('الإعادة ٣ خطوات'), findsOneWidget);
      expect(find.text('٣/١٠ · أرشفة'), findsOneWidget);
      await gesture.moveBy(const Offset(330, 0)); // ٤٦٠ > ٤٠٠
      await tester.pump();
      expect(find.textContaining('الإعادة ١٠ خطوات'), findsOneWidget);
      expect(find.text('١٠/١٠ · حرارة'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(redoSteps, <int>[10]);
      expect(find.text('٠/١٠ · جاهز'), findsOneWidget);
    });

    testWidgets('LTR mirrors; keyboard commits one step each way', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview10V57(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
          width: 500,
          rtl: false,
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview10-v57')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(100, 0),
      );
      await gesture.moveBy(const Offset(50, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
      expect(find.text('١/١٠ · حفظ'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[1]);

      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe-preview10-v57')),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(undoSteps, <int>[1, 1]);

      final List<int> rtlUndo = <int>[];
      final List<int> rtlRedo = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview10V57(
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
        find.byKey(const ValueKey<String>('undo-swipe-preview10-v57')),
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
              find.byKey(const ValueKey<String>('undo-swipe10-undo-v57')),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe10-undo-v57')),
      );
      await tester.pump();
      expect(rtlUndo, <int>[1, 1]);
    });
  });

  group('SukoonControlAuditV57', () {
    test('version stamp and audit clears the ≤٥/٣٠ gate', () {
      expect(sukoonControlsV57Version, '57.0.0');
      expect(SukoonControlAuditV57.controlNames, hasLength(4));
      expect(SukoonControlAuditV57.check().passed, isTrue);
      expect(SukoonControlAuditV57.check().totalPoints, lessThanOrEqualTo(5));
      expect(
        SukoonControlAuditV57.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isTrue,
      );
      expect(
        SukoonControlAuditV57.passes(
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
