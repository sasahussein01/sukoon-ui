import 'dart:convert' show jsonDecode;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
// Public export on purpose: the sheets open through the fork's
// showModalBottomSheet, which needs the fork MaterialApp's
// localizations — exactly how the demo screens host these controls.
import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v58 controls gen 19 — pure nine-room transition
// (٥+٤ rows, all / some / none, pending, done, midnight wrap),
// eight-file bundle (README + CHANGELOG + CONTRIBUTING +
// SECURITY + CODE_OF_CONDUCT + CSV + report + manifest,
// fingerprints cover CODE_OF_CONDUCT, verify catches tamper),
// per (room, slot, weekday, season) learner + learned merge
// (≥٦٠٠‰ same quadruple decides, season isolation), nine-room
// island widget, bundle sheet, merge sheet, undo ١–١١ compact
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

/// Nine rooms, all inside their ramps at ٧:٤٥ (minute ٤٦٥); the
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
  SukoonRoomSceneV56(
    name: 'المدخل',
    fromScene: 'سكون',
    toScene: 'حركة',
    fromTemp: 20,
    toTemp: 23,
    startMinute: 440,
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

/// Learner taught ٣× useSource for (النوم، صباحًا ٧:٠٠، السبت=٦)
/// only — ١٠٠٠‰ in that triple, nothing anywhere else.
SukoonMergeLearnerV58 _taughtLearner() {
  final SukoonMergeLearnerV58 learner = SukoonMergeLearnerV58();
  for (int i = 0; i < 3; i++) {
    learner.recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      weekday: DateTime.saturday,
      season: SukoonSeasonV58.summer,
      resolution: SukoonConflictResolutionV56.useSource,
    );
  }
  return learner;
}

SukoonExportBundleCodeOfConductV58 _bundle() =>
    sukoonCompareBundleCodeOfConductV58(
      title: 'مقارنة الاستهلاك',
      periods: _periods(),
      rangeStart: 20,
      rangeEnd: 80,
      unit: 'واط',
    );

void main() {
  group('sukoonNineRoomTransitionV58 pure', () {
    test('balanced row sizes: ٩ is exactly ٥+٤', () {
      expect(sukoonNineRoomRowSizesV58(9), <int>[5, 4]);
      expect(sukoonNineRoomRowSizesV58(8), <int>[4, 4]);
      expect(sukoonNineRoomRowSizesV58(7), <int>[4, 3]);
      expect(sukoonNineRoomRowSizesV58(6), <int>[3, 3]);
      expect(sukoonNineRoomRowSizesV58(5), <int>[5]);
      expect(sukoonNineRoomRowSizesV58(4), <int>[4]);
      expect(sukoonNineRoomRowSizesV58(3), <int>[3]);
      expect(sukoonNineRoomRowSizesV58(1), <int>[1]);
      expect(sukoonNineRoomRowSizesV58(0), isEmpty);
      expect(sukoonNineRoomRowSizesV58(10), <int>[5, 5]);
    });

    test('all nine transitioning together at ٧:٤٥, rows ٥+٤', () {
      final SukoonNineRoomTransitionV58 r = sukoonNineRoomTransitionV58(
        rooms: _rooms(),
        nowMinute: 465,
      );
      expect(r.states, hasLength(9));
      expect(r.rowSizes, <int>[5, 4]);
      expect(r.rows, hasLength(2));
      expect(r.rows[0], hasLength(5));
      expect(r.rows[1], hasLength(4));
      expect(r.rows[0].first.room.name, 'المعيشة');
      expect(r.rows[1].first.room.name, 'غرفة الضيوف الكبيرة');
      expect(r.rows[1].last.room.name, 'المدخل');
      expect(r.transitioningCount, 9);
      expect(r.allTogether, isTrue);
      expect(r.anyTransitioning, isTrue);
      expect(r.summary, 'الغرف التسع تنتقل الآن معًا');
      expect(r.summaryAr, r.summary);
      expect(
        sukoonNineRoomSummaryV58(rooms: _rooms(), nowMinute: 465),
        'الغرف التسع تنتقل الآن معًا',
      );
      // المعيشة: ٤٥/٦٠ through ٢٠→٢٤ = ٢٣٫٠°.
      expect(r.states[0].progress, closeTo(0.75, 1e-9));
      expect(r.states[0].currentTemp, closeTo(23, 1e-9));
      expect(r.states[0].line, 'المعيشة: صباح ← عمل · ٢٣٫٠°');
      expect(r.averageProgress, greaterThan(0));
      expect(r.finishingSoonest, isNotNull);
    });

    test('some transitioning names them; pending and done honest', () {
      final SukoonNineRoomTransitionV58 early = sukoonNineRoomTransitionV58(
        rooms: _rooms(),
        nowMinute: 300,
      );
      expect(early.transitioningCount, 0);
      expect(early.allTogether, isFalse);
      expect(early.summary, contains('لا انتقال الآن'));
      expect(early.summary, contains('المطبخ'));

      final SukoonNineRoomTransitionV58 late = sukoonNineRoomTransitionV58(
        rooms: _rooms(),
        nowMinute: 900,
      );
      expect(late.transitioningCount, 0);
      expect(late.summary, 'اكتمل انتقال كل الغرف');
      expect(late.averageProgress, 1);

      final SukoonNineRoomTransitionV58 some = sukoonNineRoomTransitionV58(
        rooms: _rooms(),
        nowMinute: 445,
      );
      expect(some.anyTransitioning, isTrue);
      expect(some.allTogether, isFalse);
      expect(some.summary, contains('تنتقل'));
      expect(some.summary, contains('من ٩ غرف الآن'));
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
      final SukoonNineRoomTransitionV58 r = sukoonNineRoomTransitionV58(
        rooms: night,
        nowMinute: 15,
      );
      expect(r.states[0].inTransition, isTrue);
      expect(r.states[0].progress, closeTo(0.75, 1e-9));
      expect(r.states[1].isPending, isTrue);
      final SukoonNineRoomTransitionV58 after = sukoonNineRoomTransitionV58(
        rooms: night,
        nowMinute: 90,
      );
      expect(after.states[1].isDone, isTrue);
      expect(after.states[1].inTransition, isFalse);

      final SukoonNineRoomTransitionV58 empty = sukoonNineRoomTransitionV58(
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

  group('SukoonNineRoomLiveIslandV58 widget', () {
    testWidgets('nine cells balanced ٥+٤ ≥٤٨px; tap names room in full', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> taps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonNineRoomLiveIslandV58(
            rooms: _rooms(),
            nowMinute: 465,
            onRoomTap: taps.add,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('الغرف التسع تنتقل الآن معًا'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('nine-room-cells-row-v58-0')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('nine-room-cells-row-v58-1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('nine-room-cells-row-v58-2')),
        findsNothing,
      );
      for (int i = 0; i < 9; i++) {
        final Finder cell = find.byKey(
          ValueKey<String>('nine-room-cell-v58-$i'),
        );
        expect(cell, findsOneWidget);
        final Size size = tester.getSize(cell);
        expect(size.height, greaterThanOrEqualTo(48), reason: 'cell $i height');
        expect(size.width, greaterThanOrEqualTo(48), reason: 'cell $i width');
        expect(
          find.byKey(ValueKey<String>('nine-room-progress-v58-$i')),
          findsOneWidget,
        );
      }
      // Balanced ٥+٤: cells ٠–٤ share a top, cells ٥–٨ below them.
      double topOf(int i) => tester
          .getTopLeft(find.byKey(ValueKey<String>('nine-room-cell-v58-$i')))
          .dy;
      double widthOf(int i) => tester
          .getSize(find.byKey(ValueKey<String>('nine-room-cell-v58-$i')))
          .width;
      expect(topOf(1), topOf(0));
      expect(topOf(4), topOf(0));
      expect(topOf(5), greaterThan(topOf(0)));
      expect(topOf(8), topOf(5));
      expect(widthOf(4), closeTo(widthOf(0), 0.5));
      // Name + temp + percent on the cell; abbreviated long name.
      expect(find.text('٢٣٫٠°'), findsOneWidget);
      expect(find.text('٧٥٪'), findsOneWidget);
      expect(find.text('الضيوف…'), findsOneWidget);
      expect(find.textContaining('المحددة: المعيشة'), findsOneWidget);
      final Size island = tester.getSize(
        find.byKey(const ValueKey<String>('nine-room-island-v58')),
      );
      expect(island.width, closeTo(350 * 0.92, 0.5));

      await tester.tap(
        find.byKey(const ValueKey<String>('nine-room-cell-v58-5')),
      );
      await tester.pump();
      expect(taps, <int>[5]);
      expect(
        find.textContaining('المحددة: غرفة الضيوف الكبيرة'),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('nine-room-cell-v58-7')),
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
          SukoonNineRoomLiveIslandV58(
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
        find.byKey(const ValueKey<String>('nine-room-island-v58')),
      );
      expect(island.width, lessThanOrEqualTo(390));
    });
  });

  group('sukoonCompareBundleCodeOfConductV58 pure', () {
    test('eight files in order, CODE_OF_CONDUCT included, all agreeing', () {
      final SukoonExportBundleCodeOfConductV58 bundle = _bundle();
      expect(bundle.files, hasLength(8));
      expect(bundle.filenames, <String>[
        'README.md',
        'CHANGELOG.md',
        'CONTRIBUTING.md',
        'SECURITY.md',
        'CODE_OF_CONDUCT.md',
        'data.csv',
        'report.md',
        'manifest.json',
      ]);
      expect(bundle.readme.mime, 'text/markdown');
      expect(bundle.security.name, 'SECURITY.md');
      expect(bundle.codeOfConduct.name, 'CODE_OF_CONDUCT.md');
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
      expect(bundle.changelog.content, contains('٥٨٫٠٫٠'));
      expect(bundle.changelog.content, contains('SECURITY.md'));
      expect(bundle.contributing.content, contains('SECURITY.md'));
      expect(bundle.codeOfConduct.content, contains('مدونة السلوك'));
      expect(bundle.codeOfConduct.content, contains('باحترام'));

      final Map<String, Object?> manifest = bundle.manifestMap;
      expect(manifest['schema'], 'sukoon.compare-bundle/57');
      expect(manifest['security'], 'SECURITY.md');
      expect(manifest['codeOfConduct'], 'CODE_OF_CONDUCT.md');
      expect(manifest['checksumAlgorithm'], 'fnv1a-32');
      expect(manifest['shareBasisPointsTotal'], 10000);
      expect(manifest['totalInRange'], 6);
      final List<Object?> files = manifest['files']! as List<Object?>;
      expect(files, hasLength(8));
      // Fingerprints cover SECURITY.md with matching bytes/checksum.
      final Map<dynamic, dynamic> securityEntry = files
          .whereType<Map<dynamic, dynamic>>()
          .firstWhere(
            (Map<dynamic, dynamic> e) => e['name'] == 'CODE_OF_CONDUCT.md',
          );
      expect(
        securityEntry['checksum'],
        sukoonBundleChecksumV58(bundle.codeOfConduct.content),
      );
      expect(
        securityEntry['bytes'],
        sukoonBundleBytesV58(bundle.codeOfConduct.content),
      );
      expect(sukoonVerifyBundleManifestV58(bundle), isEmpty);
      // Manifest is valid JSON on its own.
      expect(jsonDecode(bundle.manifestJson), isA<Map<dynamic, dynamic>>());
    });

    test('SECURITY.md: integrity-not-signature + reporting, Arabic', () {
      final SukoonExportBundleCodeOfConductV58 bundle =
          sukoonCompareBundleCodeOfConductV58(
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
      expect(sukoonVerifyBundleManifestV58(bundle), isEmpty);

      // Without a contact, reporting goes through the host channel.
      expect(_bundle().security.content, contains('قناة الدعم'));
    });

    test('verify catches tampered/missing CODE_OF_CONDUCT and every doc', () {
      final SukoonExportBundleCodeOfConductV58 bundle = _bundle();
      SukoonExportBundleCodeOfConductV58 rebuild(
        List<SukoonBundleFileV56> files, [
        String? manifestJson,
      ]) => SukoonExportBundleCodeOfConductV58(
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
          sukoonVerifyBundleManifestV58(rebuild(tampered)),
          contains('بصمة مختلفة: $doc'),
          reason: 'tampered $doc',
        );
        final List<SukoonBundleFileV56> missing = <SukoonBundleFileV56>[
          for (final SukoonBundleFileV56 f in bundle.files)
            if (f.name != doc) f,
        ];
        expect(
          sukoonVerifyBundleManifestV58(rebuild(missing)),
          contains('ملف مفقود: $doc'),
          reason: 'missing $doc',
        );
      }
      // Missing manifest file itself is reported too.
      expect(
        sukoonVerifyBundleManifestV58(
          rebuild(<SukoonBundleFileV56>[
            for (final SukoonBundleFileV56 f in bundle.files)
              if (f.name != 'manifest.json') f,
          ]),
        ),
        contains('ملف مفقود: manifest.json'),
      );
      // Unreadable manifest never throws.
      expect(
        sukoonVerifyBundleManifestV58(rebuild(bundle.files, 'ليس JSON')),
        <String>['البيان غير قابل للقراءة'],
      );
    });

    test('deterministic; zero range gives zero shares; throws', () {
      expect(_bundle(), _bundle());
      expect(_bundle().manifestJson, _bundle().manifestJson);
      expect(_bundle().security.content, _bundle().security.content);

      final SukoonExportBundleCodeOfConductV58 empty =
          sukoonCompareBundleCodeOfConductV58(
            title: 'فارغة',
            periods: _periods(),
            rangeStart: 200,
            rangeEnd: 300,
            unit: 'واط',
          );
      expect(empty.manifestMap['shareBasisPointsTotal'], 0);
      expect(sukoonVerifyBundleManifestV58(empty), isEmpty);

      expect(
        () => sukoonCompareBundleCodeOfConductV58(
          title: '  ',
          periods: _periods(),
          rangeStart: 0,
          rangeEnd: 1,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        () => sukoonCompareBundleCodeOfConductV58(
          title: 'مقارنة',
          periods: _periods(),
          rangeStart: 10,
          rangeEnd: 1,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        SukoonRangeCompareBundleCodeOfConductV58.sharesBasisPoints(<int>[
          1,
          1,
          1,
        ]),
        <int>[3334, 3333, 3333],
      );
    });
  });

  group('SukoonRangeCompareBundleCodeOfConductV58 widget', () {
    testWidgets(
      'sheet previews CODE_OF_CONDUCT + verify, exports eight files',
      (WidgetTester tester) async {
        _big(tester);
        final List<SukoonExportBundleCodeOfConductV58> exported =
            <SukoonExportBundleCodeOfConductV58>[];
        await tester.pumpWidget(
          _app(
            SukoonRangeCompareBundleCodeOfConductV58(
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
          find.byKey(const ValueKey<String>('range-compare-sheet-button-v58')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('range-compare-sheet-v58')),
          findsOneWidget,
        );
        expect(find.textContaining('sukoon.compare-bundle/57'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('range-sheet-readme-v58')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('range-sheet-security-v58')),
          findsOneWidget,
        );
        expect(find.textContaining('SECURITY.md'), findsWidgets);
        expect(find.textContaining('ليست توقيعًا رقميًا'), findsWidgets);
        expect(
          find.byKey(const ValueKey<String>('range-sheet-verify-v58')),
          findsOneWidget,
        );
        expect(find.textContaining('التحقق من البيان: سليم'), findsOneWidget);
        expect(
          find.textContaining(
            'README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md + '
            'CODE_OF_CONDUCT.md + '
            'data.csv + report.md + manifest.json',
          ),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const ValueKey<String>('range-sheet-seed0-up-v58')),
        );
        await tester.pump();
        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('range-sheet-export-v58')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('range-sheet-export-v58')),
        );
        await tester.pump();
        expect(exported, hasLength(1));
        expect(exported.single.files, hasLength(8));
        expect(exported.single.filenames[3], 'SECURITY.md');
        expect(exported.single.filenames[4], 'CODE_OF_CONDUCT.md');
        expect(exported.single.filenames, hasLength(8));
        expect(exported.single.filenames[5], 'data.csv');
        expect(exported.single.filenames[6], 'report.md');
        expect(sukoonVerifyBundleManifestV58(exported.single), isEmpty);

        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('range-sheet-confirm-v58')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('range-sheet-confirm-v58')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('range-compare-sheet-v58')),
          findsNothing,
        );
        expect(find.text('٢١ – ٨٠ واط'), findsOneWidget);
        expect(
          find.byKey(
            const ValueKey<String>('range-compare-bundle-filenames-v58'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('cancel discards the draft range', (WidgetTester tester) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleCodeOfConductV58(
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
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v58')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v58')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v58')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v58')),
      );
      await tester.pumpAndSettle();
      expect(find.text('٢٠ – ٨٠ واط'), findsOneWidget);
    });
  });

  group('SukoonMergeLearnerV58 pure', () {
    test('weekday names and wrapping', () {
      expect(sukoonWeekdayNameArV58(DateTime.monday), 'الاثنين');
      expect(sukoonWeekdayNameArV58(DateTime.saturday), 'السبت');
      expect(sukoonWeekdayNameArV58(DateTime.sunday), 'الأحد');
      expect(sukoonNormalizeWeekdayV58(8), 1);
      expect(sukoonNormalizeWeekdayV58(0), 7);
      expect(sukoonWeekdayNamesArV58, hasLength(7));
    });

    test('separate confidence and history per (room, slot, day)', () {
      final SukoonMergeLearnerV58 learner = _taughtLearner();
      // The taught triple: النوم + صباحًا ٧:٠٠ + السبت.
      expect(
        learner.totalChoicesForRoomSlotDaySeason(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV58.summer,
        ),
        3,
      );
      expect(
        learner.useSourceCountForRoomSlotDaySeason(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV58.summer,
        ),
        3,
      );
      expect(
        learner.confidencePermilleForRoomSlotDaySeason(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV58.summer,
        ),
        1000,
      );
      expect(
        learner.preferredResolutionForRoomSlotDaySeason(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV58.summer,
        ),
        SukoonConflictResolutionV56.useSource,
      );
      // Isolation: other day, other slot, other room — all empty.
      expect(
        learner.totalChoicesForRoomSlotDaySeason(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV58.summer,
        ),
        0,
        reason: 'Sunday never inherits Saturday',
      );
      expect(
        learner.confidencePermilleForRoomSlotDaySeason(
          'النوم',
          'صباحًا',
          420,
          5,
          SukoonSeasonV58.summer,
        ),
        0,
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeason(
          'النوم',
          'مساءً',
          1170,
          6,
          SukoonSeasonV58.summer,
        ),
        0,
        reason: 'another slot same day',
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeason(
          'النوم',
          'صباحًا',
          480,
          6,
          SukoonSeasonV58.summer,
        ),
        0,
        reason: 'same label, another minute',
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeason(
          'المعيشة',
          'صباحًا',
          420,
          6,
          SukoonSeasonV58.summer,
        ),
        0,
        reason: 'another room',
      );
      expect(
        learner.preferredResolutionForRoomSlotDaySeason(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV58.summer,
        ),
        isNull,
      );
      // Season isolation: winter never inherits summer.
      expect(
        learner.totalChoicesForRoomSlotDaySeason(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV58.winter,
        ),
        0,
        reason: 'another season same room+slot+day',
      );
      expect(sukoonSeasonForMonthV58(1), SukoonSeasonV58.winter);
      expect(sukoonSeasonForMonthV58(7), SukoonSeasonV58.summer);
      expect(sukoonSeasonNameArV58(SukoonSeasonV58.autumn), 'الخريف');
      expect(
        learner.historyForRoomSlotDaySeason(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV58.summer,
        ),
        hasLength(3),
      );
      expect(
        learner.historyForRoomSlotDaySeason(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV58.summer,
        ),
        isEmpty,
      );
      expect(
        learner.historyForRoomDaySeason('النوم', 6, SukoonSeasonV58.summer),
        hasLength(3),
      );
      expect(
        learner.historyForRoomDaySeason('النوم', 7, SukoonSeasonV58.summer),
        isEmpty,
      );
      expect(learner.learnedRooms, <String>['النوم']);
      expect(learner.learnedWeekdaysForRoom('النوم'), <int>[6]);
      expect(
        learner.learnedSlotsForRoomDaySeason(
          'النوم',
          6,
          SukoonSeasonV58.summer,
        ),
        <String>['صباحًا@420'],
      );
      expect(
        learner.learnedSlotsForRoomDaySeason(
          'النوم',
          7,
          SukoonSeasonV58.summer,
        ),
        isEmpty,
      );
      expect(learner.totalChoices, 3);
      expect(learner.history.first.weekdayName, 'السبت');
      expect(learner.history.first.line, contains('يوم السبت'));

      final String explanation = learner.explanationArForRoomSlotDaySeason(
        'النوم',
        'صباحًا',
        420,
        6,
        SukoonSeasonV58.summer,
      );
      expect(explanation, contains('«النوم»'));
      expect(explanation, contains('«صباحًا ٧:٠٠»'));
      expect(explanation, contains('يوم السبت'));
      expect(explanation, contains('١٠٠٠ بالألف'));
      expect(
        learner.explanationArForRoomSlotDaySeason(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV58.summer,
        ),
        contains('لم يتعلّم'),
      );
      expect(
        learner.explanationArForRoomDaySeason(
          'النوم',
          7,
          SukoonSeasonV58.summer,
        ),
        contains('يوم الأحد'),
      );
    });

    test('a tie in one triple teaches nothing there', () {
      final SukoonMergeLearnerV58 learner = SukoonMergeLearnerV58();
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV58.summer,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV58.summer,
        resolution: SukoonConflictResolutionV56.useSource,
      );
      expect(
        learner.confidencePermilleForRoomSlotDaySeason(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV58.summer,
        ),
        500,
      );
      expect(
        learner.preferredResolutionForRoomSlotDaySeason(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV58.summer,
        ),
        isNull,
      );
      expect(
        learner.explanationArForRoomSlotDaySeason(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV58.summer,
        ),
        contains('تعادل'),
      );
    });

    test(
      'clearRoomSlotDaySeason / clearRoomDaySeason forget only their scope',
      () {
        final SukoonMergeLearnerV58 learner = _taughtLearner();
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 7,
          season: SukoonSeasonV58.summer,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
        learner.clearRoomSlotDaySeason(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV58.summer,
        );
        expect(
          learner.totalChoicesForRoomSlotDaySeason(
            'النوم',
            'صباحًا',
            420,
            6,
            SukoonSeasonV58.summer,
          ),
          0,
        );
        expect(
          learner.totalChoicesForRoomSlotDaySeason(
            'النوم',
            'صباحًا',
            420,
            7,
            SukoonSeasonV58.summer,
          ),
          1,
        );
        learner.clearRoomDaySeason('النوم', 7, SukoonSeasonV58.summer);
        expect(learner.totalChoices, 0);
        expect(learner.learnedRooms, isEmpty);
      },
    );
  });

  group('sukoonScheduleMergeLearnPerRoomSlotDaySeasonV58 pure', () {
    test('≥٦٠٠‰ in same room+slot+day decides, reason names all three', () {
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonResultV58 r =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonV58(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV58.summer,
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
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonResultV58 sunday =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonV58(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.sunday,
            season: SukoonSeasonV58.summer,
          );
      expect(sunday.learnedCount, 0);
      expect(
        sunday.decisions.single.rule,
        isNot(SukoonMergeAutoRuleV56.learnedPreference),
      );
      // Auto rule instead: enabled source wins (announced).
      expect(sunday.decisions.single.rule, SukoonMergeAutoRuleV56.enabledWins);

      // Same day+slot, another room.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonResultV58 otherRoom =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonV58(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'المعيشة',
            weekday: DateTime.saturday,
            season: SukoonSeasonV58.summer,
          );
      expect(otherRoom.learnedCount, 0);

      // Same room+day, taught on a different slot.
      final SukoonMergeLearnerV58 otherSlot = SukoonMergeLearnerV58();
      for (int i = 0; i < 3; i++) {
        otherSlot.recordManualChoice(
          roomName: 'النوم',
          label: 'مساءً',
          minute: 1170,
          weekday: DateTime.saturday,
          season: SukoonSeasonV58.summer,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonResultV58 r =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonV58(
            target: _target(),
            source: _source(),
            learner: otherSlot,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV58.summer,
          );
      expect(r.learnedCount, 0);
    });

    test('below ٦٠٠‰ in that triple the suggestion is not applied', () {
      final SukoonMergeLearnerV58 learner = SukoonMergeLearnerV58();
      // ٢ keep vs ٣ use on Saturday = ٦٠٠‰ exactly → decides.
      // ٢ keep vs ٢ use... build ٥٠٠‰ tie and ٥٧١‰ (٤/٧) cases.
      for (int i = 0; i < 4; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV58.summer,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      for (int i = 0; i < 3; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV58.summer,
          resolution: SukoonConflictResolutionV56.useSource,
        );
      }
      expect(
        learner.confidencePermilleForRoomSlotDaySeason(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV58.summer,
        ),
        571,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonResultV58 below =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonV58(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: 6,
            season: SukoonSeasonV58.summer,
          );
      expect(below.learnedCount, 0);

      // One more keep: ٥/٨ = ٦٢٥‰ ≥ ٦٠٠ → learned decides (keep).
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV58.summer,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonResultV58 above =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonV58(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: 6,
            season: SukoonSeasonV58.summer,
          );
      expect(above.learnedCount, 1);
      expect(above.result.changedCount, 0);
      expect(above.merged.first.enabled, isFalse);
      expect(above.decisions.single.reasonAr, contains('٦٢٥ بالألف'));
    });

    test('explicit manual resolution always beats the learner', () {
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonResultV58 r =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonV58(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV58.summer,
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

  group('SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonV58 widget', () {
    testWidgets('sheet reason names room+slot+day; override teaches triple', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SukoonMergeLearnerV58 learner = _taughtLearner();
      final List<SukoonScheduleMergeLearnPerRoomSlotDaySeasonResultV58>
      applied = <SukoonScheduleMergeLearnPerRoomSlotDaySeasonResultV58>[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonV58(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV58.summer,
            sourceRoomName: 'المعيشة',
            onApply: applied.add,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('يوم السبت'), findsWidgets);
      expect(find.textContaining('سيحسم التعلّم ١'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-open-v58')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('merge-learn-day-sheet-v58')),
        findsOneWidget,
      );
      expect(find.textContaining('تعلّم في غرفة «النوم»'), findsWidgets);
      expect(find.textContaining('خانة «صباحًا ٧:٠٠»'), findsWidgets);
      expect(find.textContaining('يوم السبت'), findsWidgets);
      expect(
        tester
            .getSize(
              find.byKey(
                const ValueKey<String>('merge-learn-day-chip-v58-0-keep'),
              ),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-chip-v58-0-keep')),
      );
      await tester.pump();
      // Nothing is learned until confirm.
      expect(
        learner.keepTargetCountForRoomSlotDaySeason(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV58.summer,
        ),
        0,
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v58')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v58')),
      );
      await tester.pumpAndSettle();
      expect(applied, hasLength(1));
      expect(applied.single.roomName, 'النوم');
      expect(applied.single.weekday, DateTime.saturday);
      expect(applied.single.manualCount, 1);
      expect(applied.single.result.changedCount, 0);
      // Recorded into (النوم، صباحًا، السبت) only — not Sunday.
      expect(
        learner.keepTargetCountForRoomSlotDaySeason(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV58.summer,
        ),
        1,
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeason(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV58.summer,
        ),
        0,
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeason(
          'النوم',
          'مساءً',
          1170,
          6,
          SukoonSeasonV58.summer,
        ),
        0,
      );
      expect(learner.totalChoices, 4);
    });

    testWidgets('cancel teaches nothing; defaults never teach', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SukoonMergeLearnerV58 learner = _taughtLearner();
      final List<SukoonScheduleMergeLearnPerRoomSlotDaySeasonResultV58>
      applied = <SukoonScheduleMergeLearnPerRoomSlotDaySeasonResultV58>[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonV58(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV58.summer,
            onApply: applied.add,
          ),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-open-v58')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-chip-v58-0-keep')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-cancel-v58')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-cancel-v58')),
      );
      await tester.pumpAndSettle();
      expect(applied, isEmpty);
      expect(learner.totalChoices, 3);

      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-open-v58')),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v58')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-day-confirm-v58')),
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
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonV58(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.sunday,
            season: SukoonSeasonV58.summer,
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

  group('SukoonUndoSwipePreview11V58 widget', () {
    List<SukoonUndoEntryV49> entries() => const <SukoonUndoEntryV49>[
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

    test('compact thresholds 36…396, counter names, preview steps', () {
      expect(SukoonUndoSwipePreview11V58.commitThreshold, 36);
      expect(SukoonUndoSwipePreview11V58.stageThresholds, hasLength(11));
      expect(SukoonUndoSwipePreview11V58.stageThresholds.first, 36);
      expect(SukoonUndoSwipePreview11V58.stageThresholds.last, 396);
      expect(sukoonUndoStageThresholdsV58, <double>[
        36,
        72,
        108,
        144,
        180,
        216,
        252,
        288,
        324,
        360,
        396,
      ]);
      expect(SukoonUndoSwipePreview11V58.maxOffsetPx, lessThan(21));
      expect(sukoonUndoPreviewStepsV58(absDx: 0, available: 11), 1);
      expect(sukoonUndoPreviewStepsV58(absDx: 36, available: 11), 1);
      expect(sukoonUndoPreviewStepsV58(absDx: 37, available: 11), 1);
      expect(sukoonUndoPreviewStepsV58(absDx: 73, available: 11), 2);
      expect(sukoonUndoPreviewStepsV58(absDx: 397, available: 11), 11);
      expect(sukoonUndoPreviewStepsV58(absDx: 900, available: 11), 11);
      expect(sukoonUndoPreviewStepsV58(absDx: 900, available: 3), 3);
      expect(sukoonUndoPreviewStepsV58(absDx: 900, available: 0), 0);
      expect(sukoonUndoCounterTextV58(stage: 0), '٠/١١ · جاهز');
      expect(
        sukoonUndoCounterTextV58(stage: 3, actionLabel: 'حذف ٣ ملفات'),
        '٣/١١ · حذف',
      );
      expect(sukoonUndoCounterTextV58(stage: 11), '١١/١١ · الحادية عشرة');
      expect(sukoonUndoStageNameV58(1), 'الأولى');
      expect(sukoonUndoStageOrdinalNamesArV58, hasLength(12));
    });

    testWidgets('counter always visible naming stage; commits exactly eleven', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview11V58(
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
        find.byKey(const ValueKey<String>('undo-swipe11-counter-v58')),
        findsOneWidget,
      );
      expect(find.text('٠/١١ · جاهز'), findsOneWidget);

      final Offset start =
          tester.getCenter(
            find.byKey(const ValueKey<String>('undo-swipe-preview11-v58')),
          ) +
          const Offset(220, 0);
      final TestGesture gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(-50, 0)); // past ٤٠
      await tester.pump();
      expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
      expect(find.text('١/١١ · حفظ'), findsOneWidget);
      await gesture.moveBy(const Offset(-37, 0)); // ٩٠ > ٨٠
      await tester.pump();
      expect(find.textContaining('التراجع خطوتين: حفظ، تصدير'), findsOneWidget);
      expect(find.text('٢/١١ · تصدير'), findsOneWidget);
      await gesture.moveBy(const Offset(-37, 0)); // ١٣٠ > ١٢٠
      await tester.pump();
      expect(find.textContaining('التراجع ٣ خطوات'), findsOneWidget);
      expect(find.text('٣/١١ · أرشفة'), findsOneWidget);
      await gesture.moveBy(const Offset(-37, 0)); // ١٧٠
      await tester.pump();
      expect(find.text('٤/١١ · ضغط'), findsOneWidget);
      await gesture.moveBy(const Offset(-37, 0)); // ٢١٠
      await tester.pump();
      expect(find.text('٥/١١ · تسمية'), findsOneWidget);
      await gesture.moveBy(const Offset(-37, 0)); // ٢٥٠
      await tester.pump();
      expect(find.text('٦/١١ · حذف'), findsOneWidget);
      await gesture.moveBy(const Offset(-37, 0)); // ٢٩٠
      await tester.pump();
      expect(find.text('٧/١١ · نقل'), findsOneWidget);
      await gesture.moveBy(const Offset(-37, 0)); // ٣٣٠
      await tester.pump();
      expect(find.text('٨/١١ · إنشاء'), findsOneWidget);
      await gesture.moveBy(const Offset(-37, 0)); // ٣٧٠
      await tester.pump();
      expect(find.text('٩/١١ · إعدادات'), findsOneWidget);
      await gesture.moveBy(const Offset(-37, 0)); // ٤١٠ > ٤٠٠
      await tester.pump();
      expect(find.text('١٠/١١ · حرارة'), findsOneWidget);
      await gesture.moveBy(const Offset(-37, 0)); // ٤٢٠ > ٣٩٦
      await tester.pump();
      expect(find.text('١١/١١ · فتح'), findsOneWidget);
      final Text preview = tester.widget<Text>(
        find.byKey(const ValueKey<String>('undo-swipe11-preview-text-v58')),
      );
      expect(
        preview.data,
        'التراجع ١١ خطوات: حفظ، تصدير، أرشفة، ضغط، تسمية، حذف، '
        'نقل، إنشاء، إعدادات، حرارة، فتح',
      );
      expect(preview.maxLines, lessThanOrEqualTo(3));
      expect(
        find.byKey(const ValueKey<String>('undo-swipe11-mini-dots-v58')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await gesture.up();
      await tester.pump();
      // Commits exactly the previewed count.
      expect(undoSteps, <int>[11]);
      expect(find.text('٠/١١ · جاهز'), findsOneWidget);
    });

    testWidgets('semantics names the stage: المرحلة X من ١١', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview11V58(
            entries: entries(),
            onUndoSteps: (_) {},
            onRedoSteps: (_) {},
          ),
          width: 500,
        ),
      );
      expect(
        find.bySemanticsLabel(RegExp('المرحلة ٠ من ١١: جاهز')),
        findsWidgets,
      );
      final Offset start =
          tester.getCenter(
            find.byKey(const ValueKey<String>('undo-swipe-preview11-v58')),
          ) +
          const Offset(220, 0);
      final TestGesture gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(-130, 0)); // stage ٣
      await tester.pump();
      expect(find.text('٣/١١ · أرشفة'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('المرحلة ٣ من ١١: أرشفة')),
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
          SukoonUndoSwipePreview11V58(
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
      expect(find.text('٠/١١ · جاهز'), findsOneWidget);
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview11-v58')),
      );
      TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-36, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(undoSteps, isEmpty);
      expect(find.text('٠/١١ · جاهز'), findsOneWidget);

      gesture = await tester.startGesture(center + const Offset(220, 0));
      await gesture.moveBy(const Offset(-460, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوتين: نقل، إنشاء'), findsOneWidget);
      expect(find.text('٢/١١ · إنشاء'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[2]);
    });

    testWidgets('redo is the reverse swipe, up to eleven, counter named', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> redoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview11V58(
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
      expect(find.text('٠/١١ · جاهز'), findsOneWidget);
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview11-v58')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(220, 0),
      );
      await gesture.moveBy(const Offset(130, 0)); // stage ٣ redo
      await tester.pump();
      expect(find.textContaining('الإعادة ٣ خطوات'), findsOneWidget);
      expect(find.text('٣/١١ · أرشفة'), findsOneWidget);
      await gesture.moveBy(const Offset(330, 0)); // ٤٦٠ > ٤٠٠
      await tester.pump();
      expect(find.textContaining('الإعادة ١١ خطوات'), findsOneWidget);
      expect(find.text('١١/١١ · فتح'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(redoSteps, <int>[11]);
      expect(find.text('٠/١١ · جاهز'), findsOneWidget);
    });

    testWidgets('LTR mirrors; keyboard commits one step each way', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview11V58(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
          width: 500,
          rtl: false,
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview11-v58')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(100, 0),
      );
      await gesture.moveBy(const Offset(50, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
      expect(find.text('١/١١ · حفظ'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[1]);

      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe-preview11-v58')),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(undoSteps, <int>[1, 1]);

      final List<int> rtlUndo = <int>[];
      final List<int> rtlRedo = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview11V58(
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
        find.byKey(const ValueKey<String>('undo-swipe-preview11-v58')),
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
              find.byKey(const ValueKey<String>('undo-swipe11-undo-v58')),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe11-undo-v58')),
      );
      await tester.pump();
      expect(rtlUndo, <int>[1, 1]);
    });
  });

  group('SukoonControlAuditV58', () {
    test('version stamp and audit clears the ≤٥/٣٠ gate', () {
      expect(sukoonControlsV58Version, '58.0.0');
      expect(SukoonControlAuditV58.controlNames, hasLength(4));
      expect(SukoonControlAuditV58.check().passed, isTrue);
      expect(SukoonControlAuditV58.check().totalPoints, lessThanOrEqualTo(5));
      expect(
        SukoonControlAuditV58.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isTrue,
      );
      expect(
        SukoonControlAuditV58.passes(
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
