import 'dart:convert' show jsonDecode;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
// Public export on purpose: the sheets open through the fork's
// showModalBottomSheet, which needs the fork MaterialApp's
// localizations — exactly how the demo screens host these controls.
import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v59 controls gen 20 — pure ten-room transition
// (٥+٥ rows, all / some / none, pending, done, midnight wrap),
// nine-file bundle (README + CHANGELOG + CONTRIBUTING +
// SECURITY + CODE_OF_CONDUCT + SUPPORT + CSV + report +
// manifest, fingerprints cover SUPPORT, verify catches
// tamper), per (room, slot, weekday, season, weather) learner
// + learned merge (≥٦٠٠‰ same quintuple decides, weather
// isolation), ten-room island widget, bundle sheet, merge
// sheet, undo ١–١٢ compact stages with counter + mini dots,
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

/// Ten rooms, all inside their ramps at ٧:٤٥ (minute ٤٦٥); the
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
  SukoonRoomSceneV56(
    name: 'الحديقة',
    fromScene: 'ظل',
    toScene: 'شمس',
    fromTemp: 21,
    toTemp: 27,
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

/// Learner taught ٣× useSource for (النوم، صباحًا ٧:٠٠، السبت=٦)
/// only — ١٠٠٠‰ in that quintuple, nothing anywhere else.
SukoonMergeLearnerV59 _taughtLearner() {
  final SukoonMergeLearnerV59 learner = SukoonMergeLearnerV59();
  for (int i = 0; i < 3; i++) {
    learner.recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      weekday: DateTime.saturday,
      season: SukoonSeasonV59.summer,
      weather: SukoonWeatherV59.heat,
      resolution: SukoonConflictResolutionV56.useSource,
    );
  }
  return learner;
}

SukoonExportBundleSupportV59 _bundle() => sukoonCompareBundleSupportV59(
  title: 'مقارنة الاستهلاك',
  periods: _periods(),
  rangeStart: 20,
  rangeEnd: 80,
  unit: 'واط',
);

void main() {
  group('sukoonTenRoomTransitionV59 pure', () {
    test('balanced row sizes: ١٠ is exactly ٥+٥', () {
      expect(sukoonTenRoomRowSizesV59(10), <int>[5, 5]);
      expect(sukoonTenRoomRowSizesV59(9), <int>[5, 4]);
      expect(sukoonTenRoomRowSizesV59(8), <int>[4, 4]);
      expect(sukoonTenRoomRowSizesV59(7), <int>[4, 3]);
      expect(sukoonTenRoomRowSizesV59(6), <int>[3, 3]);
      expect(sukoonTenRoomRowSizesV59(5), <int>[5]);
      expect(sukoonTenRoomRowSizesV59(4), <int>[4]);
      expect(sukoonTenRoomRowSizesV59(3), <int>[3]);
      expect(sukoonTenRoomRowSizesV59(1), <int>[1]);
      expect(sukoonTenRoomRowSizesV59(0), isEmpty);
      expect(sukoonTenRoomRowSizesV59(11), <int>[5, 5, 1]);
    });

    test('all ten transitioning together at ٧:٤٥, rows ٥+٥', () {
      final SukoonTenRoomTransitionV59 r = sukoonTenRoomTransitionV59(
        rooms: _rooms(),
        nowMinute: 465,
      );
      expect(r.states, hasLength(10));
      expect(r.rowSizes, <int>[5, 5]);
      expect(r.rows, hasLength(2));
      expect(r.rows[0], hasLength(5));
      expect(r.rows[1], hasLength(5));
      expect(r.rows[0].first.room.name, 'المعيشة');
      expect(r.rows[1].first.room.name, 'غرفة الضيوف الكبيرة');
      expect(r.rows[1].last.room.name, 'الحديقة');
      expect(r.transitioningCount, 10);
      expect(r.allTogether, isTrue);
      expect(r.anyTransitioning, isTrue);
      expect(r.summary, 'الغرف العشر تنتقل الآن معًا');
      expect(r.summaryAr, r.summary);
      expect(
        sukoonTenRoomSummaryV59(rooms: _rooms(), nowMinute: 465),
        'الغرف العشر تنتقل الآن معًا',
      );
      // المعيشة: ٤٥/٦٠ through ٢٠→٢٤ = ٢٣٫٠°.
      expect(r.states[0].progress, closeTo(0.75, 1e-9));
      expect(r.states[0].currentTemp, closeTo(23, 1e-9));
      expect(r.states[0].line, 'المعيشة: صباح ← عمل · ٢٣٫٠°');
      expect(r.averageProgress, greaterThan(0));
      expect(r.finishingSoonest, isNotNull);
    });

    test('some transitioning names them; pending and done honest', () {
      final SukoonTenRoomTransitionV59 early = sukoonTenRoomTransitionV59(
        rooms: _rooms(),
        nowMinute: 300,
      );
      expect(early.transitioningCount, 0);
      expect(early.allTogether, isFalse);
      expect(early.summary, contains('لا انتقال الآن'));
      expect(early.summary, contains('المطبخ'));

      final SukoonTenRoomTransitionV59 late = sukoonTenRoomTransitionV59(
        rooms: _rooms(),
        nowMinute: 900,
      );
      expect(late.transitioningCount, 0);
      expect(late.summary, 'اكتمل انتقال كل الغرف');
      expect(late.averageProgress, 1);

      final SukoonTenRoomTransitionV59 some = sukoonTenRoomTransitionV59(
        rooms: _rooms(),
        nowMinute: 445,
      );
      expect(some.anyTransitioning, isTrue);
      expect(some.allTogether, isFalse);
      expect(some.summary, contains('تنتقل'));
      expect(some.summary, contains('من ١٠ غرف الآن'));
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
      final SukoonTenRoomTransitionV59 r = sukoonTenRoomTransitionV59(
        rooms: night,
        nowMinute: 15,
      );
      expect(r.states[0].inTransition, isTrue);
      expect(r.states[0].progress, closeTo(0.75, 1e-9));
      expect(r.states[1].isPending, isTrue);
      final SukoonTenRoomTransitionV59 after = sukoonTenRoomTransitionV59(
        rooms: night,
        nowMinute: 90,
      );
      expect(after.states[1].isDone, isTrue);
      expect(after.states[1].inTransition, isFalse);

      final SukoonTenRoomTransitionV59 empty = sukoonTenRoomTransitionV59(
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

  group('SukoonTenRoomLiveIslandV59 widget', () {
    testWidgets('ten cells balanced ٥+٥ ≥٤٨px; tap names room in full', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> taps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonTenRoomLiveIslandV59(
            rooms: _rooms(),
            nowMinute: 465,
            onRoomTap: taps.add,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('الغرف العشر تنتقل الآن معًا'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('ten-room-cells-row-v59-0')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('ten-room-cells-row-v59-1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('ten-room-cells-row-v59-2')),
        findsNothing,
      );
      for (int i = 0; i < 10; i++) {
        final Finder cell = find.byKey(
          ValueKey<String>('ten-room-cell-v59-$i'),
        );
        expect(cell, findsOneWidget);
        final Size size = tester.getSize(cell);
        expect(size.height, greaterThanOrEqualTo(48), reason: 'cell $i height');
        expect(size.width, greaterThanOrEqualTo(48), reason: 'cell $i width');
        expect(
          find.byKey(ValueKey<String>('ten-room-progress-v59-$i')),
          findsOneWidget,
        );
      }
      // Balanced ٥+٥: cells ٠–٤ share a top, cells ٥–٩ below them.
      double topOf(int i) => tester
          .getTopLeft(find.byKey(ValueKey<String>('ten-room-cell-v59-$i')))
          .dy;
      double widthOf(int i) => tester
          .getSize(find.byKey(ValueKey<String>('ten-room-cell-v59-$i')))
          .width;
      expect(topOf(1), topOf(0));
      expect(topOf(4), topOf(0));
      expect(topOf(5), greaterThan(topOf(0)));
      expect(topOf(9), topOf(5));
      expect(widthOf(4), closeTo(widthOf(0), 0.5));
      // Name + temp + percent on the cell; abbreviated long name.
      expect(find.text('٢٣٫٠°'), findsOneWidget);
      expect(find.text('٧٥٪'), findsOneWidget);
      expect(find.text('الضيوف…'), findsOneWidget);
      expect(find.textContaining('المحددة: المعيشة'), findsOneWidget);
      final Size island = tester.getSize(
        find.byKey(const ValueKey<String>('ten-room-island-v59')),
      );
      expect(island.width, closeTo(350 * 0.92, 0.5));

      await tester.tap(
        find.byKey(const ValueKey<String>('ten-room-cell-v59-5')),
      );
      await tester.pump();
      expect(taps, <int>[5]);
      expect(
        find.textContaining('المحددة: غرفة الضيوف الكبيرة'),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('ten-room-cell-v59-7')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7]);
      expect(find.textContaining('المحددة: الشرفة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('ten-room-cell-v59-9')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9]);
      expect(find.textContaining('المحددة: الحديقة'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('ten-room-cell-v59-7')),
      );
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 7]);
      // Keyboard: Enter re-activates the focused cell.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(taps, <int>[5, 7, 9, 7, 7]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dark + pending rooms render without overflow at ٣٩٠', (
      WidgetTester tester,
    ) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonTenRoomLiveIslandV59(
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
        find.byKey(const ValueKey<String>('ten-room-island-v59')),
      );
      expect(island.width, lessThanOrEqualTo(390));
    });
  });

  group('sukoonCompareBundleSupportV59 pure', () {
    test('nine files in order, SUPPORT included, all agreeing', () {
      final SukoonExportBundleSupportV59 bundle = _bundle();
      expect(bundle.files, hasLength(9));
      expect(bundle.filenames, <String>[
        'README.md',
        'CHANGELOG.md',
        'CONTRIBUTING.md',
        'SECURITY.md',
        'CODE_OF_CONDUCT.md',
        'SUPPORT.md',
        'data.csv',
        'report.md',
        'manifest.json',
      ]);
      expect(bundle.readme.mime, 'text/markdown');
      expect(bundle.security.name, 'SECURITY.md');
      expect(bundle.codeOfConduct.name, 'CODE_OF_CONDUCT.md');
      expect(bundle.support.name, 'SUPPORT.md');
      expect(bundle.support.mime, 'text/markdown');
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
      expect(bundle.changelog.content, contains('٥٩٫٠٫٠'));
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

      final Map<String, Object?> manifest = bundle.manifestMap;
      expect(manifest['schema'], 'sukoon.compare-bundle/59');
      expect(manifest['security'], 'SECURITY.md');
      expect(manifest['codeOfConduct'], 'CODE_OF_CONDUCT.md');
      expect(manifest['support'], 'SUPPORT.md');
      expect(manifest['checksumAlgorithm'], 'fnv1a-32');
      expect(manifest['shareBasisPointsTotal'], 10000);
      expect(manifest['totalInRange'], 6);
      final List<Object?> files = manifest['files']! as List<Object?>;
      expect(files, hasLength(9));
      // Fingerprints cover SUPPORT.md with matching bytes/checksum.
      final Map<dynamic, dynamic> supportEntry = files
          .whereType<Map<dynamic, dynamic>>()
          .firstWhere((Map<dynamic, dynamic> e) => e['name'] == 'SUPPORT.md');
      expect(
        supportEntry['checksum'],
        sukoonBundleChecksumV59(bundle.support.content),
      );
      expect(
        supportEntry['bytes'],
        sukoonBundleBytesV59(bundle.support.content),
      );
      expect(sukoonVerifyBundleManifestV59(bundle), isEmpty);
      // Manifest is valid JSON on its own.
      expect(jsonDecode(bundle.manifestJson), isA<Map<dynamic, dynamic>>());
    });

    test('SECURITY.md: integrity-not-signature + reporting, Arabic', () {
      final SukoonExportBundleSupportV59 bundle = sukoonCompareBundleSupportV59(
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
      expect(sukoonVerifyBundleManifestV59(bundle), isEmpty);

      // Without a contact, reporting goes through the host channel.
      expect(_bundle().security.content, contains('قناة الدعم'));
    });

    test('SUPPORT.md: help + issue reporting + integrity note, Arabic', () {
      final SukoonExportBundleSupportV59 bundle = sukoonCompareBundleSupportV59(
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
      expect(sukoonVerifyBundleManifestV59(bundle), isEmpty);
      // Without a contact, help goes through the host channel.
      expect(_bundle().support.content, contains('قناة دعم التطبيق'));
      expect(_bundle().support.content, contains('SUPPORT.md'));
    });

    test('verify catches tampered/missing SUPPORT and every doc', () {
      final SukoonExportBundleSupportV59 bundle = _bundle();
      SukoonExportBundleSupportV59 rebuild(
        List<SukoonBundleFileV56> files, [
        String? manifestJson,
      ]) => SukoonExportBundleSupportV59(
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
        'data.csv',
        'report.md',
      ]) {
        final List<SukoonBundleFileV56> tampered = <SukoonBundleFileV56>[
          for (final SukoonBundleFileV56 f in bundle.files)
            f.name == doc ? f.copyWith(content: '${f.content}عبث') : f,
        ];
        expect(
          sukoonVerifyBundleManifestV59(rebuild(tampered)),
          contains('بصمة مختلفة: $doc'),
          reason: 'tampered $doc',
        );
        final List<SukoonBundleFileV56> missing = <SukoonBundleFileV56>[
          for (final SukoonBundleFileV56 f in bundle.files)
            if (f.name != doc) f,
        ];
        expect(
          sukoonVerifyBundleManifestV59(rebuild(missing)),
          contains('ملف مفقود: $doc'),
          reason: 'missing $doc',
        );
      }
      // Missing manifest file itself is reported too.
      expect(
        sukoonVerifyBundleManifestV59(
          rebuild(<SukoonBundleFileV56>[
            for (final SukoonBundleFileV56 f in bundle.files)
              if (f.name != 'manifest.json') f,
          ]),
        ),
        contains('ملف مفقود: manifest.json'),
      );
      // Unreadable manifest never throws.
      expect(
        sukoonVerifyBundleManifestV59(rebuild(bundle.files, 'ليس JSON')),
        <String>['البيان غير قابل للقراءة'],
      );
    });

    test('deterministic; zero range gives zero shares; throws', () {
      expect(_bundle(), _bundle());
      expect(_bundle().manifestJson, _bundle().manifestJson);
      expect(_bundle().security.content, _bundle().security.content);

      final SukoonExportBundleSupportV59 empty = sukoonCompareBundleSupportV59(
        title: 'فارغة',
        periods: _periods(),
        rangeStart: 200,
        rangeEnd: 300,
        unit: 'واط',
      );
      expect(empty.manifestMap['shareBasisPointsTotal'], 0);
      expect(sukoonVerifyBundleManifestV59(empty), isEmpty);

      expect(
        () => sukoonCompareBundleSupportV59(
          title: '  ',
          periods: _periods(),
          rangeStart: 0,
          rangeEnd: 1,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        () => sukoonCompareBundleSupportV59(
          title: 'مقارنة',
          periods: _periods(),
          rangeStart: 10,
          rangeEnd: 1,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        SukoonRangeCompareBundleSupportV59.sharesBasisPoints(<int>[1, 1, 1]),
        <int>[3334, 3333, 3333],
      );
    });
  });

  group('SukoonRangeCompareBundleSupportV59 widget', () {
    testWidgets('sheet previews SUPPORT + verify, exports nine files', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<SukoonExportBundleSupportV59> exported =
          <SukoonExportBundleSupportV59>[];
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleSupportV59(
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
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v59')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v59')),
        findsOneWidget,
      );
      expect(find.textContaining('sukoon.compare-bundle/59'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('range-sheet-readme-v59')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-security-v59')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-support-v59')),
        findsOneWidget,
      );
      expect(find.textContaining('SECURITY.md'), findsWidgets);
      expect(find.textContaining('ليست توقيعًا رقميًا'), findsWidgets);
      expect(
        find.byKey(const ValueKey<String>('range-sheet-verify-v59')),
        findsOneWidget,
      );
      expect(find.textContaining('التحقق من البيان: سليم'), findsOneWidget);
      expect(
        find.textContaining(
          'README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md + '
          'CODE_OF_CONDUCT.md + SUPPORT.md + '
          'data.csv + report.md + manifest.json',
        ),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v59')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-export-v59')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-export-v59')),
      );
      await tester.pump();
      expect(exported, hasLength(1));
      expect(exported.single.files, hasLength(9));
      expect(exported.single.filenames[3], 'SECURITY.md');
      expect(exported.single.filenames[4], 'CODE_OF_CONDUCT.md');
      expect(exported.single.filenames[5], 'SUPPORT.md');
      expect(exported.single.filenames, hasLength(9));
      expect(exported.single.filenames[6], 'data.csv');
      expect(exported.single.filenames[7], 'report.md');
      expect(exported.single.filenames[8], 'manifest.json');
      expect(sukoonVerifyBundleManifestV59(exported.single), isEmpty);

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v59')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v59')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v59')),
        findsNothing,
      );
      expect(find.text('٢١ – ٨٠ واط'), findsOneWidget);
      expect(
        find.byKey(
          const ValueKey<String>('range-compare-bundle-filenames-v59'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('cancel discards the draft range', (WidgetTester tester) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleSupportV59(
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
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v59')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v59')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v59')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v59')),
      );
      await tester.pumpAndSettle();
      expect(find.text('٢٠ – ٨٠ واط'), findsOneWidget);
    });
  });

  group('SukoonMergeLearnerV59 pure', () {
    test('weekday names and wrapping', () {
      expect(sukoonWeekdayNameArV59(DateTime.monday), 'الاثنين');
      expect(sukoonWeekdayNameArV59(DateTime.saturday), 'السبت');
      expect(sukoonWeekdayNameArV59(DateTime.sunday), 'الأحد');
      expect(sukoonNormalizeWeekdayV59(8), 1);
      expect(sukoonNormalizeWeekdayV59(0), 7);
      expect(sukoonWeekdayNamesArV59, hasLength(7));
    });

    test('separate confidence and history per (room, slot, day)', () {
      final SukoonMergeLearnerV59 learner = _taughtLearner();
      // The taught quintuple: النوم + صباحًا ٧:٠٠ + السبت.
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        3,
      );
      expect(
        learner.useSourceCountForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        3,
      );
      expect(
        learner.confidencePermilleForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        1000,
      );
      expect(
        learner.preferredResolutionForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        SukoonConflictResolutionV56.useSource,
      );
      // Isolation: other day, other slot, other room — all empty.
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        0,
        reason: 'Sunday never inherits Saturday',
      );
      expect(
        learner.confidencePermilleForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          420,
          5,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        0,
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeather(
          'النوم',
          'مساءً',
          1170,
          6,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        0,
        reason: 'another slot same day',
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          480,
          6,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        0,
        reason: 'same label, another minute',
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeather(
          'المعيشة',
          'صباحًا',
          420,
          6,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        0,
        reason: 'another room',
      );
      expect(
        learner.preferredResolutionForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        isNull,
      );
      // Season isolation: winter never inherits summer.
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV59.winter,
          SukoonWeatherV59.heat,
        ),
        0,
        reason: 'another season same room+slot+day',
      );
      expect(sukoonSeasonForMonthV59(1), SukoonSeasonV59.winter);
      expect(sukoonSeasonForMonthV59(7), SukoonSeasonV59.summer);
      expect(sukoonSeasonNameArV59(SukoonSeasonV59.autumn), 'الخريف');
      expect(sukoonWeatherNameArV59(SukoonWeatherV59.clear), 'صافٍ');
      expect(sukoonWeatherNameArV59(SukoonWeatherV59.cloudy), 'غائم');
      expect(sukoonWeatherNameArV59(SukoonWeatherV59.rain), 'ممطر');
      expect(sukoonWeatherNameArV59(SukoonWeatherV59.heat), 'حار');
      expect(sukoonWeatherNameArV59(SukoonWeatherV59.cold), 'بارد');
      // Weather isolation: rain never inherits heat, same quintuple
      // otherwise (room + slot + day + season identical).
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.rain,
        ),
        0,
        reason: 'another weather same room+slot+day+season',
      );
      expect(
        learner.historyForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.rain,
        ),
        isEmpty,
      );
      expect(
        learner.explanationArForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.rain,
        ),
        contains('بطقس ممطر'),
      );
      expect(
        learner.historyForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        hasLength(3),
      );
      expect(
        learner.historyForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        isEmpty,
      );
      expect(
        learner.historyForRoomDaySeasonWeather(
          'النوم',
          6,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        hasLength(3),
      );
      expect(
        learner.historyForRoomDaySeasonWeather(
          'النوم',
          7,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        isEmpty,
      );
      expect(learner.learnedRooms, <String>['النوم']);
      expect(learner.learnedWeekdaysForRoom('النوم'), <int>[6]);
      expect(
        learner.learnedSlotsForRoomDaySeasonWeather(
          'النوم',
          6,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        <String>['صباحًا@420'],
      );
      expect(
        learner.learnedSlotsForRoomDaySeasonWeather(
          'النوم',
          7,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        isEmpty,
      );
      expect(learner.totalChoices, 3);
      expect(learner.history.first.weekdayName, 'السبت');
      expect(learner.history.first.line, contains('يوم السبت'));
      expect(learner.history.first.line, contains('الصيف'));
      expect(learner.history.first.line, contains('طقس حار'));
      expect(learner.history.first.weather, SukoonWeatherV59.heat);
      expect(learner.history.first.weatherName, 'حار');

      final String explanation = learner
          .explanationArForRoomSlotDaySeasonWeather(
            'النوم',
            'صباحًا',
            420,
            6,
            SukoonSeasonV59.summer,
            SukoonWeatherV59.heat,
          );
      expect(explanation, contains('«النوم»'));
      expect(explanation, contains('«صباحًا ٧:٠٠»'));
      expect(explanation, contains('يوم السبت'));
      expect(explanation, contains('الصيف'));
      expect(explanation, contains('بطقس حار'));
      expect(explanation, contains('١٠٠٠ بالألف'));
      expect(
        learner.explanationArForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        contains('لم يتعلّم'),
      );
      expect(
        learner.explanationArForRoomDaySeasonWeather(
          'النوم',
          7,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        contains('يوم الأحد'),
      );
    });

    test('a tie in one quintuple teaches nothing there', () {
      final SukoonMergeLearnerV59 learner = SukoonMergeLearnerV59();
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV59.summer,
        weather: SukoonWeatherV59.heat,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV59.summer,
        weather: SukoonWeatherV59.heat,
        resolution: SukoonConflictResolutionV56.useSource,
      );
      expect(
        learner.confidencePermilleForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        500,
      );
      expect(
        learner.preferredResolutionForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        isNull,
      );
      expect(
        learner.explanationArForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        contains('تعادل'),
      );
    });

    test('clearRoomSlotDaySeasonWeather / clearRoomDaySeasonWeather forget only their scope', () {
      final SukoonMergeLearnerV59 learner = _taughtLearner();
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 7,
        season: SukoonSeasonV59.summer,
        weather: SukoonWeatherV59.heat,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      learner.clearRoomSlotDaySeasonWeather(
        'النوم',
        'صباحًا',
        420,
        6,
        SukoonSeasonV59.summer,
        SukoonWeatherV59.heat,
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        0,
      );
      expect(
        learner.totalChoicesForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          420,
          7,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        1,
      );
      learner.clearRoomDaySeasonWeather(
        'النوم',
        7,
        SukoonSeasonV59.summer,
        SukoonWeatherV59.heat,
      );
      expect(learner.totalChoices, 0);
      expect(learner.learnedRooms, isEmpty);
    });
  });

  group('sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherV59 pure', () {
    test('≥٦٠٠‰ in same quintuple decides, reason names all five', () {
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherResultV59 r =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherV59(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV59.summer,
            weather: SukoonWeatherV59.heat,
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
      expect(r.decisions.single.reasonAr, contains('١٠٠٠ بالألف'));
      expect(r.season, SukoonSeasonV59.summer);
      expect(r.weather, SukoonWeatherV59.heat);
      expect(r.weatherName, 'حار');
      // useSource won: merged صباحًا is on/٢٢, رياضة added.
      expect(r.result.changedCount, 1);
      expect(r.result.addedCount, 1);
      expect(r.merged.first.enabled, isTrue);
      expect(r.merged.first.temp, 22);
      expect(r.summaryAr, contains('يوم السبت'));
    });

    test('another weather, season, day, slot or room never decides', () {
      // Same room+slot, Sunday: Saturday's learning must not leak.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherResultV59
      sunday = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherV59(
        target: _target(),
        source: _source(),
        learner: _taughtLearner(),
        roomName: 'النوم',
        weekday: DateTime.sunday,
        season: SukoonSeasonV59.summer,
        weather: SukoonWeatherV59.heat,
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
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherResultV59 rainy =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherV59(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV59.summer,
            weather: SukoonWeatherV59.rain,
          );
      expect(rainy.learnedCount, 0);
      expect(
        rainy.decisions.single.rule,
        isNot(SukoonMergeAutoRuleV56.learnedPreference),
      );
      // Same quintuple but winter season: also isolated.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherResultV59
      winter = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherV59(
        target: _target(),
        source: _source(),
        learner: _taughtLearner(),
        roomName: 'النوم',
        weekday: DateTime.saturday,
        season: SukoonSeasonV59.winter,
        weather: SukoonWeatherV59.heat,
      );
      expect(winter.learnedCount, 0);

      // Same day+slot, another room.
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherResultV59
      otherRoom = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherV59(
        target: _target(),
        source: _source(),
        learner: _taughtLearner(),
        roomName: 'المعيشة',
        weekday: DateTime.saturday,
        season: SukoonSeasonV59.summer,
        weather: SukoonWeatherV59.heat,
      );
      expect(otherRoom.learnedCount, 0);

      // Same room+day, taught on a different slot.
      final SukoonMergeLearnerV59 otherSlot = SukoonMergeLearnerV59();
      for (int i = 0; i < 3; i++) {
        otherSlot.recordManualChoice(
          roomName: 'النوم',
          label: 'مساءً',
          minute: 1170,
          weekday: DateTime.saturday,
          season: SukoonSeasonV59.summer,
          weather: SukoonWeatherV59.heat,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherResultV59 r =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherV59(
            target: _target(),
            source: _source(),
            learner: otherSlot,
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV59.summer,
            weather: SukoonWeatherV59.heat,
          );
      expect(r.learnedCount, 0);
    });

    test('below ٦٠٠‰ in that quintuple the suggestion is not applied', () {
      final SukoonMergeLearnerV59 learner = SukoonMergeLearnerV59();
      // ٢ keep vs ٣ use on Saturday = ٦٠٠‰ exactly → decides.
      // ٢ keep vs ٢ use... build ٥٠٠‰ tie and ٥٧١‰ (٤/٧) cases.
      for (int i = 0; i < 4; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV59.summer,
          weather: SukoonWeatherV59.heat,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      for (int i = 0; i < 3; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          weekday: 6,
          season: SukoonSeasonV59.summer,
          weather: SukoonWeatherV59.heat,
          resolution: SukoonConflictResolutionV56.useSource,
        );
      }
      expect(
        learner.confidencePermilleForRoomSlotDaySeasonWeather(
          'النوم',
          'صباحًا',
          420,
          6,
          SukoonSeasonV59.summer,
          SukoonWeatherV59.heat,
        ),
        571,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherResultV59 below =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherV59(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: 6,
            season: SukoonSeasonV59.summer,
            weather: SukoonWeatherV59.heat,
          );
      expect(below.learnedCount, 0);

      // One more keep: ٥/٨ = ٦٢٥‰ ≥ ٦٠٠ → learned decides (keep).
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'صباحًا',
        minute: 420,
        weekday: 6,
        season: SukoonSeasonV59.summer,
        weather: SukoonWeatherV59.heat,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherResultV59 above =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherV59(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            weekday: 6,
            season: SukoonSeasonV59.summer,
            weather: SukoonWeatherV59.heat,
          );
      expect(above.learnedCount, 1);
      expect(above.result.changedCount, 0);
      expect(above.merged.first.enabled, isFalse);
      expect(above.decisions.single.reasonAr, contains('٦٢٥ بالألف'));
    });

    test('explicit manual resolution always beats the learner', () {
      final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherResultV59 r =
          sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherV59(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            weekday: DateTime.saturday,
            season: SukoonSeasonV59.summer,
            weather: SukoonWeatherV59.heat,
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
    'SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherV59 widget',
    () {
      testWidgets(
        'sheet reason names room+slot+day; override teaches quintuple',
        (WidgetTester tester) async {
          _big(tester);
          final SukoonMergeLearnerV59 learner = _taughtLearner();
          final List<
            SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherResultV59
          >
          applied =
              <SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherResultV59>[];
          await tester.pumpWidget(
            _app(
              SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherV59(
                target: _target(),
                source: _source(),
                learner: learner,
                roomName: 'النوم',
                weekday: DateTime.saturday,
                season: SukoonSeasonV59.summer,
                weather: SukoonWeatherV59.heat,
                sourceRoomName: 'المعيشة',
                onApply: applied.add,
              ),
            ),
          );
          expect(tester.takeException(), isNull);
          expect(find.textContaining('يوم السبت'), findsWidgets);
          expect(find.textContaining('سيحسم التعلّم ١'), findsOneWidget);

          await tester.tap(
            find.byKey(const ValueKey<String>('merge-learn-day-open-v59')),
          );
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey<String>('merge-learn-day-sheet-v59')),
            findsOneWidget,
          );
          expect(find.textContaining('تعلّم في غرفة «النوم»'), findsWidgets);
          expect(find.textContaining('خانة «صباحًا ٧:٠٠»'), findsWidgets);
          expect(find.textContaining('يوم السبت'), findsWidgets);
          expect(
            tester
                .getSize(
                  find.byKey(
                    const ValueKey<String>('merge-learn-day-chip-v59-0-keep'),
                  ),
                )
                .height,
            greaterThanOrEqualTo(48),
          );
          await tester.tap(
            find.byKey(
              const ValueKey<String>('merge-learn-day-chip-v59-0-keep'),
            ),
          );
          await tester.pump();
          // Nothing is learned until confirm.
          expect(
            learner.keepTargetCountForRoomSlotDaySeasonWeather(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV59.summer,
              SukoonWeatherV59.heat,
            ),
            0,
          );

          await tester.ensureVisible(
            find.byKey(const ValueKey<String>('merge-learn-day-confirm-v59')),
          );
          await tester.pumpAndSettle();
          await tester.tap(
            find.byKey(const ValueKey<String>('merge-learn-day-confirm-v59')),
          );
          await tester.pumpAndSettle();
          expect(applied, hasLength(1));
          expect(applied.single.roomName, 'النوم');
          expect(applied.single.weekday, DateTime.saturday);
          expect(applied.single.weather, SukoonWeatherV59.heat);
          expect(applied.single.manualCount, 1);
          expect(applied.single.result.changedCount, 0);
          // Recorded into (النوم، صباحًا، السبت) only — not Sunday.
          expect(
            learner.keepTargetCountForRoomSlotDaySeasonWeather(
              'النوم',
              'صباحًا',
              420,
              6,
              SukoonSeasonV59.summer,
              SukoonWeatherV59.heat,
            ),
            1,
          );
          expect(
            learner.totalChoicesForRoomSlotDaySeasonWeather(
              'النوم',
              'صباحًا',
              420,
              7,
              SukoonSeasonV59.summer,
              SukoonWeatherV59.heat,
            ),
            0,
          );
          expect(
            learner.totalChoicesForRoomSlotDaySeasonWeather(
              'النوم',
              'مساءً',
              1170,
              6,
              SukoonSeasonV59.summer,
              SukoonWeatherV59.heat,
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
        final SukoonMergeLearnerV59 learner = _taughtLearner();
        final List<SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherResultV59>
        applied =
            <SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherResultV59>[];
        await tester.pumpWidget(
          _app(
            SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherV59(
              target: _target(),
              source: _source(),
              learner: learner,
              roomName: 'النوم',
              weekday: DateTime.saturday,
              season: SukoonSeasonV59.summer,
              weather: SukoonWeatherV59.heat,
              onApply: applied.add,
            ),
          ),
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('merge-learn-day-open-v59')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('merge-learn-day-chip-v59-0-keep')),
        );
        await tester.pump();
        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('merge-learn-day-cancel-v59')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('merge-learn-day-cancel-v59')),
        );
        await tester.pumpAndSettle();
        expect(applied, isEmpty);
        expect(learner.totalChoices, 3);

        await tester.tap(
          find.byKey(const ValueKey<String>('merge-learn-day-open-v59')),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('merge-learn-day-confirm-v59')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('merge-learn-day-confirm-v59')),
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
            SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherV59(
              target: _target(),
              source: _source(),
              learner: _taughtLearner(),
              roomName: 'النوم',
              weekday: DateTime.sunday,
              season: SukoonSeasonV59.summer,
              weather: SukoonWeatherV59.heat,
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
    },
  );

  group('SukoonUndoSwipePreview12V59 widget', () {
    List<SukoonUndoEntryV49> entries() => const <SukoonUndoEntryV49>[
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

    test('compact thresholds 33…396, counter names, preview steps', () {
      expect(SukoonUndoSwipePreview12V59.commitThreshold, 33);
      expect(SukoonUndoSwipePreview12V59.stageThresholds, hasLength(12));
      expect(SukoonUndoSwipePreview12V59.stageThresholds.first, 33);
      expect(SukoonUndoSwipePreview12V59.stageThresholds.last, 396);
      expect(sukoonUndoStageThresholdsV59, <double>[
        33,
        66,
        99,
        132,
        165,
        198,
        231,
        264,
        297,
        330,
        363,
        396,
      ]);
      expect(SukoonUndoSwipePreview12V59.maxOffsetPx, lessThan(21));
      expect(sukoonUndoPreviewStepsV59(absDx: 0, available: 12), 1);
      expect(sukoonUndoPreviewStepsV59(absDx: 33, available: 12), 1);
      expect(sukoonUndoPreviewStepsV59(absDx: 34, available: 12), 1);
      expect(sukoonUndoPreviewStepsV59(absDx: 67, available: 12), 2);
      expect(sukoonUndoPreviewStepsV59(absDx: 397, available: 12), 12);
      expect(sukoonUndoPreviewStepsV59(absDx: 900, available: 12), 12);
      expect(sukoonUndoPreviewStepsV59(absDx: 900, available: 3), 3);
      expect(sukoonUndoPreviewStepsV59(absDx: 900, available: 0), 0);
      expect(sukoonUndoCounterTextV59(stage: 0), '٠/١٢ · جاهز');
      expect(
        sukoonUndoCounterTextV59(stage: 3, actionLabel: 'حذف ٣ ملفات'),
        '٣/١٢ · حذف',
      );
      expect(sukoonUndoCounterTextV59(stage: 12), '١٢/١٢ · الثانية عشرة');
      expect(sukoonUndoCounterTextV59(stage: 99), '١٢/١٢ · الثانية عشرة');
      expect(sukoonUndoStageNameV59(1), 'الأولى');
      expect(sukoonUndoStageNameV59(12), 'الثانية عشرة');
      expect(sukoonUndoStageOrdinalNamesArV59, hasLength(13));
    });

    testWidgets('counter always visible naming stage; commits exactly twelve', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview12V59(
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
        find.byKey(const ValueKey<String>('undo-swipe12-counter-v59')),
        findsOneWidget,
      );
      expect(find.text('٠/١٢ · جاهز'), findsOneWidget);

      final Offset start =
          tester.getCenter(
            find.byKey(const ValueKey<String>('undo-swipe-preview12-v59')),
          ) +
          const Offset(220, 0);
      final TestGesture gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(-50, 0)); // past ٤٠
      await tester.pump();
      expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
      expect(find.text('١/١٢ · حفظ'), findsOneWidget);
      await gesture.moveBy(const Offset(-34, 0)); // ٩٠ > ٨٠
      await tester.pump();
      expect(find.textContaining('التراجع خطوتين: حفظ، تصدير'), findsOneWidget);
      expect(find.text('٢/١٢ · تصدير'), findsOneWidget);
      await gesture.moveBy(const Offset(-34, 0)); // ١٣٠ > ١٢٠
      await tester.pump();
      expect(find.textContaining('التراجع ٣ خطوات'), findsOneWidget);
      expect(find.text('٣/١٢ · أرشفة'), findsOneWidget);
      await gesture.moveBy(const Offset(-34, 0)); // ١٧٠
      await tester.pump();
      expect(find.text('٤/١٢ · ضغط'), findsOneWidget);
      await gesture.moveBy(const Offset(-34, 0)); // ٢١٠
      await tester.pump();
      expect(find.text('٥/١٢ · تسمية'), findsOneWidget);
      await gesture.moveBy(const Offset(-34, 0)); // ٢٥٠
      await tester.pump();
      expect(find.text('٦/١٢ · حذف'), findsOneWidget);
      await gesture.moveBy(const Offset(-34, 0)); // ٢٩٠
      await tester.pump();
      expect(find.text('٧/١٢ · نقل'), findsOneWidget);
      await gesture.moveBy(const Offset(-34, 0)); // ٣٣٠
      await tester.pump();
      expect(find.text('٨/١٢ · إنشاء'), findsOneWidget);
      await gesture.moveBy(const Offset(-34, 0)); // ٣٧٠
      await tester.pump();
      expect(find.text('٩/١٢ · إعدادات'), findsOneWidget);
      await gesture.moveBy(const Offset(-34, 0)); // ٤١٠ > ٤٠٠
      await tester.pump();
      expect(find.text('١٠/١٢ · حرارة'), findsOneWidget);
      await gesture.moveBy(const Offset(-34, 0)); // ٣٩٠ > ٣٦٣
      await tester.pump();
      expect(find.text('١١/١٢ · فتح'), findsOneWidget);
      await gesture.moveBy(const Offset(-34, 0)); // ٤٢٤ > ٣٩٦
      await tester.pump();
      expect(find.text('١٢/١٢ · بدء'), findsOneWidget);
      final Text preview = tester.widget<Text>(
        find.byKey(const ValueKey<String>('undo-swipe12-preview-text-v59')),
      );
      expect(
        preview.data,
        'التراجع ١٢ خطوات: حفظ، تصدير، أرشفة، ضغط، تسمية، حذف، '
        'نقل، إنشاء، إعدادات، حرارة، فتح، بدء',
      );
      expect(preview.maxLines, lessThanOrEqualTo(3));
      expect(
        find.byKey(const ValueKey<String>('undo-swipe12-mini-dots-v59')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await gesture.up();
      await tester.pump();
      // Commits exactly the previewed count.
      expect(undoSteps, <int>[12]);
      expect(find.text('٠/١٢ · جاهز'), findsOneWidget);
    });

    testWidgets('semantics names the stage: المرحلة X من ١٢', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview12V59(
            entries: entries(),
            onUndoSteps: (_) {},
            onRedoSteps: (_) {},
          ),
          width: 500,
        ),
      );
      expect(
        find.bySemanticsLabel(RegExp('المرحلة ٠ من ١٢: جاهز')),
        findsWidgets,
      );
      final Offset start =
          tester.getCenter(
            find.byKey(const ValueKey<String>('undo-swipe-preview12-v59')),
          ) +
          const Offset(220, 0);
      final TestGesture gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(-130, 0)); // stage ٣
      await tester.pump();
      expect(find.text('٣/١٢ · أرشفة'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('المرحلة ٣ من ١٢: أرشفة')),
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
          SukoonUndoSwipePreview12V59(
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
      expect(find.text('٠/١٢ · جاهز'), findsOneWidget);
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview12-v59')),
      );
      TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-33, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(undoSteps, isEmpty);
      expect(find.text('٠/١٢ · جاهز'), findsOneWidget);

      gesture = await tester.startGesture(center + const Offset(220, 0));
      await gesture.moveBy(const Offset(-460, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوتين: نقل، إنشاء'), findsOneWidget);
      expect(find.text('٢/١٢ · إنشاء'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[2]);
    });

    testWidgets('redo is the reverse swipe, up to twelve, counter named', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> redoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview12V59(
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
      expect(find.text('٠/١٢ · جاهز'), findsOneWidget);
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview12-v59')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(220, 0),
      );
      await gesture.moveBy(const Offset(130, 0)); // stage ٣ redo
      await tester.pump();
      expect(find.textContaining('الإعادة ٣ خطوات'), findsOneWidget);
      expect(find.text('٣/١٢ · أرشفة'), findsOneWidget);
      await gesture.moveBy(const Offset(330, 0)); // ٤٦٠ > ٤٠٠
      await tester.pump();
      expect(find.textContaining('الإعادة ١٢ خطوات'), findsOneWidget);
      expect(find.text('١٢/١٢ · بدء'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(redoSteps, <int>[12]);
      expect(find.text('٠/١٢ · جاهز'), findsOneWidget);
    });

    testWidgets('LTR mirrors; keyboard commits one step each way', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview12V59(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
          width: 500,
          rtl: false,
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview12-v59')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(100, 0),
      );
      await gesture.moveBy(const Offset(50, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
      expect(find.text('١/١٢ · حفظ'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[1]);

      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe-preview12-v59')),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(undoSteps, <int>[1, 1]);

      final List<int> rtlUndo = <int>[];
      final List<int> rtlRedo = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview12V59(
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
        find.byKey(const ValueKey<String>('undo-swipe-preview12-v59')),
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
              find.byKey(const ValueKey<String>('undo-swipe12-undo-v59')),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe12-undo-v59')),
      );
      await tester.pump();
      expect(rtlUndo, <int>[1, 1]);
    });
  });

  group('SukoonControlAuditV59', () {
    test('version stamp and audit clears the ≤٥/٣٠ gate', () {
      expect(sukoonControlsV59Version, '59.0.0');
      expect(SukoonControlAuditV59.controlNames, hasLength(4));
      expect(SukoonControlAuditV59.check().passed, isTrue);
      expect(SukoonControlAuditV59.check().totalPoints, lessThanOrEqualTo(5));
      expect(
        SukoonControlAuditV59.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isTrue,
      );
      expect(
        SukoonControlAuditV59.passes(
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
