import 'dart:convert' show jsonDecode;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
// Public export on purpose: the sheets open through the fork's
// showModalBottomSheet, which needs the fork MaterialApp's
// localizations — exactly how the demo screens host these controls.
import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v54 controls gen 15 — pure five-room transition (all /
// some / none together, pending, done, midnight wrap, instant,
// empty), self-describing bundle (Arabic README first + CSV +
// Markdown + manifest agreeing, shares summing to ١٠٠٠٠,
// deterministic, sanitized base name, throws, verify catches a
// tampered or missing README), merge learner (counts, preference,
// permille confidence, Arabic explanation, tie teaches nothing)
// and learned merge (≥٦٠٠‰ decides explained, below it the auto
// rules decide, manual always wins), five-room island widget
// (five rows, tap index, ٩٢٪, no overflow), bundle sheet (README
// preview, one host call, confirm/cancel draft), merge-learn
// sheet (learned reason, chip override records into the learner
// on confirm, cancel teaches nothing, defaults never teach),
// undo swipe ١–٧ compact stages + cancel + redo + cap + LTR +
// keyboard, audit.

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
  tester.view.physicalSize = const Size(900, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// المعيشة ٧:٠٠+٦٠ ٢٠←٢٤، النوم ٧:٣٠+٣٠ ١٩←٢٢، المكتب ٧:٢٠+٥٠،
/// المطبخ ٦:٤٠+١٢٠ ٢١←٢٥، الأطفال ٧:١٥+٦٠ ٢٠←٢٣ — الخمسة
/// داخل انتقالاتهم عند ٧:٤٥ (دقيقة ٤٦٥).
List<SukoonRoomSceneV54> _rooms() => const <SukoonRoomSceneV54>[
  SukoonRoomSceneV54(
    name: 'المعيشة',
    fromScene: 'صباح',
    toScene: 'عمل',
    fromTemp: 20,
    toTemp: 24,
    startMinute: 420,
    durationMinutes: 60,
  ),
  SukoonRoomSceneV54(
    name: 'النوم',
    fromScene: 'نوم',
    toScene: 'قراءة',
    fromTemp: 19,
    toTemp: 22,
    startMinute: 450,
    durationMinutes: 30,
  ),
  SukoonRoomSceneV54(
    name: 'المكتب',
    fromScene: 'هدوء',
    toScene: 'عمل',
    fromTemp: 20,
    toTemp: 22,
    startMinute: 440,
    durationMinutes: 50,
  ),
  SukoonRoomSceneV54(
    name: 'المطبخ',
    fromScene: 'صباح',
    toScene: 'طبخ',
    fromTemp: 21,
    toTemp: 25,
    startMinute: 400,
    durationMinutes: 120,
  ),
  SukoonRoomSceneV54(
    name: 'الأطفال',
    fromScene: 'لعب',
    toScene: 'مذاكرة',
    fromTemp: 20,
    toTemp: 23,
    startMinute: 435,
    durationMinutes: 60,
  ),
];

List<SukoonPeriodDataV49> _periods() => const <SukoonPeriodDataV49>[
  SukoonPeriodDataV49(label: 'الحالية', values: <double>[10, 20, 50, 80, 90]),
  SukoonPeriodDataV49(label: 'السابقة', values: <double>[30, 40]),
  SukoonPeriodDataV49(label: 'قبلها', values: <double>[60]),
  SukoonPeriodDataV49(label: 'الأقدم', values: <double>[]),
];

/// source: صباحًا ٧ on/٢٢ (conflict), مساءً ١٩:٣٠ off/٢٠ (identical),
/// رياضة ٦ on/٢١ (added). target: صباحًا ٧ off/٢٠, مساءً off/٢٠,
/// نوم ٢٣ on/١٩ (kept).
List<SukoonScheduleSlotV54> _source() => const <SukoonScheduleSlotV54>[
  SukoonScheduleSlotV54(label: 'صباحًا', minute: 420, enabled: true, temp: 22),
  SukoonScheduleSlotV54(label: 'مساءً', minute: 1170, enabled: false, temp: 20),
  SukoonScheduleSlotV54(label: 'رياضة', minute: 360, enabled: true, temp: 21),
];

List<SukoonScheduleSlotV54> _target() => const <SukoonScheduleSlotV54>[
  SukoonScheduleSlotV54(label: 'صباحًا', minute: 420, enabled: false, temp: 20),
  SukoonScheduleSlotV54(label: 'مساءً', minute: 1170, enabled: false, temp: 20),
  SukoonScheduleSlotV54(label: 'نوم', minute: 1380, enabled: true, temp: 19),
];

/// A learner taught «استخدام المصدر» for صباحًا three times.
SukoonMergeLearnerV54 _taughtLearner() {
  final SukoonMergeLearnerV54 learner = SukoonMergeLearnerV54();
  for (int i = 0; i < 3; i++) {
    learner.recordManualChoice(
      label: 'صباحًا',
      minute: 420,
      resolution: SukoonConflictResolutionV54.useSource,
    );
  }
  return learner;
}

void main() {
  group('sukoonFiveRoomTransitionV54 pure', () {
    test('all five transitioning together at ٧:٤٥', () {
      final SukoonFiveRoomTransitionV54 r = sukoonFiveRoomTransitionV54(
        rooms: _rooms(),
        nowMinute: 465,
      );
      expect(r.states, hasLength(5));
      expect(r.allTogether, isTrue);
      expect(r.allTransitioning, isTrue);
      expect(r.anyTransitioning, isTrue);
      expect(r.transitioningCount, 5);
      expect(r.summary, 'الغرف الخمس تنتقل الآن معًا');
      // المعيشة: ٤٥/٦٠ = ٠٫٧٥، ٢٠ + ٤×٠٫٧٥ = ٢٣.
      expect(r.states[0].progress, 0.75);
      expect(r.states[0].currentTemp, 23);
      expect(r.states[0].inTransition, isTrue);
      expect(r.states[0].remainingMinutes, 15);
      // النوم: ١٥/٣٠ = ٠٫٥، ١٩ + ٣×٠٫٥ = ٢٠٫٥.
      expect(r.states[1].progress, 0.5);
      expect(r.states[1].currentTemp, 20.5);
      // الأطفال: ٣٠/٦٠ = ٠٫٥، ٢٠ + ٣×٠٫٥ = ٢١٫٥.
      expect(r.states[4].progress, 0.5);
      expect(r.states[4].currentTemp, 21.5);
      // المطبخ: ٦٥/١٢٠.
      expect(r.states[3].progress, closeTo(65 / 120, 1e-9));
      expect(r.averageProgress, greaterThan(0.5));
      expect(r.finishingSoonest, isNotNull);
      expect(r.roomStates, same(r.states));
    });

    test('some transitioning names them; pending and done are honest', () {
      final SukoonFiveRoomTransitionV54 r = sukoonFiveRoomTransitionV54(
        rooms: _rooms(),
        nowMinute: 430, // المعيشة+المطبخ inside, الباقي pending
      );
      expect(r.allTogether, isFalse);
      expect(r.transitioningCount, 2);
      expect(r.summary, contains('المعيشة'));
      expect(r.states[1].isPending, isTrue);
      expect(r.states[1].progress, 0);
      expect(r.states[1].currentTemp, 19);
      expect(r.states[1].minutesToStart, 20);
      expect(r.states[4].minutesToStart, 5);

      final SukoonFiveRoomTransitionV54 done = sukoonFiveRoomTransitionV54(
        rooms: _rooms(),
        nowMinute: 600,
      );
      expect(done.anyTransitioning, isFalse);
      expect(done.summary, 'اكتمل انتقال كل الغرف');
      expect(done.states.every((s) => s.isDone && s.progress == 1), isTrue);
      expect(done.states[0].currentTemp, 24);

      final SukoonFiveRoomTransitionV54 early = sukoonFiveRoomTransitionV54(
        rooms: _rooms(),
        nowMinute: 300,
      );
      expect(early.summary, contains('المطبخ'));
      expect(early.states[3].minutesToStart, 100);
    });

    test('midnight-crossing ramp, instant switch, empty, wrap', () {
      const SukoonRoomSceneV54 night = SukoonRoomSceneV54(
        name: 'النوم',
        fromScene: 'سهرة',
        toScene: 'نوم',
        fromTemp: 24,
        toTemp: 19,
        startMinute: 1410, // ٢٣:٣٠
        durationMinutes: 60,
      );
      final SukoonFiveRoomTransitionV54 r = sukoonFiveRoomTransitionV54(
        rooms: const <SukoonRoomSceneV54>[night],
        nowMinute: 15, // ٠٠:١٥ — ٤٥ دقيقة داخل المنحدر
      );
      expect(r.states.single.inTransition, isTrue);
      expect(r.states.single.progress, 0.75);
      expect(r.states.single.currentTemp, 20.25);
      expect(night.endMinute, 30);

      const SukoonRoomSceneV54 instant = SukoonRoomSceneV54(
        name: 'المطبخ',
        fromScene: 'صباح',
        toScene: 'طبخ',
        fromTemp: 21,
        toTemp: 25,
        startMinute: 420,
        durationMinutes: 0,
      );
      expect(
        sukoonFiveRoomTransitionV54(
          rooms: const <SukoonRoomSceneV54>[instant],
          nowMinute: 419,
        ).states.single.currentTemp,
        21,
      );
      final SukoonRoomTransitionStateV54 at = sukoonFiveRoomTransitionV54(
        rooms: const <SukoonRoomSceneV54>[instant],
        nowMinute: 420,
      ).states.single;
      expect(at.inTransition, isFalse);
      expect(at.progress, 1);
      expect(at.currentTemp, 25);

      final SukoonFiveRoomTransitionV54 empty = sukoonFiveRoomTransitionV54(
        rooms: const <SukoonRoomSceneV54>[],
        nowMinute: 1440 + 465,
      );
      expect(empty.nowMinute, 465);
      expect(empty.allTogether, isFalse);
      expect(empty.summary, 'لا غرف بعد');
    });
  });

  group('SukoonFiveRoomLiveIslandV54 widget', () {
    testWidgets('five rows in one ٩٢٪ island; tap fires index', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> taps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonFiveRoomLiveIslandV54(
            rooms: _rooms(),
            nowMinute: 465,
            onRoomTap: taps.add,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('الغرف الخمس تنتقل الآن معًا'), findsOneWidget);
      for (int i = 0; i < 5; i++) {
        expect(
          find.byKey(ValueKey<String>('five-room-row-v54-$i')),
          findsOneWidget,
        );
        expect(
          find.byKey(ValueKey<String>('five-room-progress-v54-$i')),
          findsOneWidget,
        );
        // Every row is a ≥٤٨px target.
        expect(
          tester
              .getSize(find.byKey(ValueKey<String>('five-room-row-v54-$i')))
              .height,
          greaterThanOrEqualTo(48),
        );
      }
      expect(find.textContaining('المعيشة: صباح ← عمل'), findsOneWidget);
      expect(find.textContaining('الأطفال'), findsWidgets);
      // Island is ٩٢٪ of the ٣٥٠px host, centred, not clipped.
      final Size island = tester.getSize(
        find.byKey(const ValueKey<String>('five-room-island-v54')),
      );
      expect(island.width, closeTo(350 * 0.92, 0.5));

      await tester.tap(
        find.byKey(const ValueKey<String>('five-room-row-v54-4')),
      );
      await tester.pump();
      expect(taps, <int>[4]);
      // Keyboard: focused row + Enter taps again.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(taps, <int>[4, 4]);
    });

    testWidgets('dark + pending rooms render without overflow at ٣٩٠', (
      WidgetTester tester,
    ) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonFiveRoomLiveIslandV54(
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
        find.byKey(const ValueKey<String>('five-room-island-v54')),
      );
      expect(island.width, lessThanOrEqualTo(390));
    });
  });

  group('sukoonCompareBundleReadmeV54 pure', () {
    SukoonExportBundleReadmeV54 bundle() => sukoonCompareBundleReadmeV54(
      title: 'مقارنة الاستهلاك',
      periods: _periods(),
      rangeStart: 20,
      rangeEnd: 80,
      unit: 'واط',
    );

    test('README first, then CSV + Markdown + manifest agree', () {
      final SukoonExportBundleReadmeV54 b = bundle();
      expect(b.files, hasLength(4));
      expect(b.filenames, <String>[
        'README.md',
        'sukoon-compare.csv',
        'sukoon-compare.md',
        'manifest.json',
      ]);
      expect(
        b.joinedNames,
        'README.md + sukoon-compare.csv + sukoon-compare.md + '
        'manifest.json',
      );
      expect(b.readme.name, 'README.md');
      expect(b.readme.mime, 'text/markdown');
      expect(b.csv.mime, 'text/csv');
      // The comparison Markdown is not the README.
      expect(b.markdown.name, 'sukoon-compare.md');
      expect(b.manifest.mime, 'application/json');
      expect(b.manifest.content, b.manifestJson);

      // The README explains the bundle in Arabic, honestly.
      expect(b.readme.content, contains('مقارنة الاستهلاك'));
      expect(b.readme.content, contains('README.md'));
      expect(b.readme.content, contains('manifest.json'));
      expect(b.readme.content, contains('ليست توقيعًا'));
      expect(b.readme.content, contains('skills/design-director-pro/SKILL.md'));

      // Counts in ٢٠–٨٠: ٣ / ٢ / ١ / ٠ → shares ٥٠٠٠/٣٣٣٣/١٦٦٧/٠.
      expect(b.csv.content, contains('الحالية,3,5,5000,50.00,واط,20,80'));
      expect(b.csv.content, contains('قبلها,1,1,1667,16.67,واط,20,80'));
      expect(b.markdown.content, contains('# مقارنة الاستهلاك'));
      expect(b.markdown.content, contains('٥٠٫٠٠٪'));

      final Map<String, dynamic> manifest =
          jsonDecode(b.manifestJson) as Map<String, dynamic>;
      expect(manifest['schema'], 'sukoon.compare-bundle/54');
      expect(manifest['readme'], 'README.md');
      expect(manifest['title'], 'مقارنة الاستهلاك');
      expect(manifest['unit'], 'واط');
      expect(manifest['range'], <String, dynamic>{'start': 20, 'end': 80});
      expect(manifest['periodCount'], 4);
      expect(manifest['totalInRange'], 6);
      expect(manifest['totalValues'], 8);
      expect(manifest['shareBasisPointsTotal'], 10000);
      final List<dynamic> periods = manifest['periods'] as List<dynamic>;
      expect(
        periods.fold<int>(
          0,
          (int s, dynamic p) => s + ((p as Map)['shareBasisPoints'] as int),
        ),
        10000,
      );
      expect((manifest['files'] as List<dynamic>), hasLength(4));
      // Deterministic: no timestamp / random fields anywhere.
      expect(b.manifestJson, isNot(contains('timestamp')));
      expect(b.manifestJson, isNot(contains('generatedAt')));
      expect(b.manifestMap['totalInRange'], 6);
    });

    test('verify passes intact; tampered or missing README is caught', () {
      final SukoonExportBundleReadmeV54 b = bundle();
      expect(sukoonVerifyBundleManifestV54(b), isEmpty);

      final SukoonExportBundleReadmeV54 tamperedReadme =
          SukoonExportBundleReadmeV54(
            files: <SukoonBundleFileV54>[
              b.readme.copyWith(content: '${b.readme.content}عبث'),
              b.csv,
              b.markdown,
              b.manifest,
            ],
            manifestJson: b.manifestJson,
          );
      expect(
        sukoonVerifyBundleManifestV54(tamperedReadme).join(' '),
        contains('README.md'),
      );

      final SukoonExportBundleReadmeV54 tamperedCsv =
          SukoonExportBundleReadmeV54(
            files: <SukoonBundleFileV54>[
              b.readme,
              b.csv.copyWith(content: '${b.csv.content}عبث'),
              b.markdown,
              b.manifest,
            ],
            manifestJson: b.manifestJson,
          );
      expect(sukoonVerifyBundleManifestV54(tamperedCsv), isNotEmpty);

      final SukoonExportBundleReadmeV54 missingReadme =
          SukoonExportBundleReadmeV54(
            files: <SukoonBundleFileV54>[b.csv, b.markdown, b.manifest],
            manifestJson: b.manifestJson,
          );
      expect(
        sukoonVerifyBundleManifestV54(missingReadme).join(' '),
        contains('README.md'),
      );
      expect(sukoonBundleChecksumV54('سكون'), sukoonBundleChecksumV54('سكون'));
      expect(sukoonBundleBytesV54('سكون'), 8);
    });

    test('deterministic byte-for-byte; zero range gives zero shares', () {
      expect(bundle(), bundle());
      expect(bundle().manifestJson, bundle().manifestJson);
      expect(bundle().readme.content, bundle().readme.content);
      final SukoonExportBundleReadmeV54 empty = sukoonCompareBundleReadmeV54(
        title: 'فارغ',
        periods: _periods(),
        rangeStart: 200,
        rangeEnd: 300,
        unit: '',
      );
      expect(empty.manifestMap['totalInRange'], 0);
      expect(empty.manifestMap['shareBasisPointsTotal'], 0);
      expect(sukoonVerifyBundleManifestV54(empty), isEmpty);
    });

    test('base name sanitized; invalid input throws', () {
      final SukoonExportBundleReadmeV54 b = sukoonCompareBundleReadmeV54(
        title: 'عنوان',
        periods: _periods(),
        rangeStart: 0,
        rangeEnd: 100,
        unit: 'واط',
        baseName: ' my/report.csv ',
      );
      expect(b.filenames, <String>[
        'README.md',
        'my-report.csv',
        'my-report.md',
        'manifest.json',
      ]);
      expect(
        () => sukoonCompareBundleReadmeV54(
          title: 'عنوان',
          periods: _periods(),
          rangeStart: 90,
          rangeEnd: 10,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        () => sukoonCompareBundleReadmeV54(
          title: '  ',
          periods: _periods(),
          rangeStart: 0,
          rangeEnd: 10,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        () => sukoonCompareBundleReadmeV54(
          title: 'عنوان',
          periods: _periods(),
          rangeStart: 0,
          rangeEnd: 10,
          unit: '',
          baseName: '.json',
        ),
        throwsArgumentError,
      );
      expect(
        SukoonRangeCompareBundleReadmeV54.sharesBasisPoints(<int>[1, 1, 1]),
        <int>[3334, 3333, 3333],
      );
    });
  });

  group('SukoonRangeCompareBundleReadmeV54 widget', () {
    testWidgets('sheet previews README, exports once; confirm applies', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<SukoonExportBundleReadmeV54> exported =
          <SukoonExportBundleReadmeV54>[];
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleReadmeV54(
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
      expect(
        find.byKey(const ValueKey<String>('range-compare-count-v54-0')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v54')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v54')),
        findsOneWidget,
      );
      expect(find.textContaining('sukoon.compare-bundle/54'), findsOneWidget);
      expect(find.textContaining('README.md'), findsWidgets);
      expect(
        find.byKey(const ValueKey<String>('range-sheet-readme-v54')),
        findsOneWidget,
      );

      // Draft stepper moves the start, then export uses the draft.
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v54')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-export-v54')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-export-v54')),
      );
      await tester.pump();
      expect(exported, hasLength(1));
      expect(exported.single.files, hasLength(4));
      expect(exported.single.filenames.first, 'README.md');
      expect(sukoonVerifyBundleManifestV54(exported.single), isEmpty);
      expect(
        find.byKey(const ValueKey<String>('range-sheet-exported-v54')),
        findsOneWidget,
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v54')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v54')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v54')),
        findsNothing,
      );
      expect(
        find.byKey(
          const ValueKey<String>('range-compare-bundle-filenames-v54'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('cancel discards the draft range', (WidgetTester tester) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleReadmeV54(
            periods: _periods(),
            min: 0,
            max: 100,
            unit: 'واط',
            onExport: (_) {},
          ),
        ),
      );
      // Initial range is the middle three-fifths: ٢٠ – ٨٠.
      expect(find.text('٢٠ – ٨٠ واط'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v54')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v54')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v54')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v54')),
      );
      await tester.pumpAndSettle();
      expect(find.text('٢٠ – ٨٠ واط'), findsOneWidget);
    });
  });

  group('SukoonMergeLearnerV54 pure', () {
    test('empty learner knows nothing; manual choices teach it', () {
      final SukoonMergeLearnerV54 learner = SukoonMergeLearnerV54();
      expect(learner.totalChoices, 0);
      expect(learner.preferredResolution, isNull);
      expect(learner.confidencePermille, 0);
      expect(learner.explanationAr, contains('لم يتعلّم'));

      learner.recordManualChoice(
        label: 'صباحًا',
        minute: 420,
        resolution: SukoonConflictResolutionV54.useSource,
      );
      learner.recordManualChoice(
        label: 'صباحًا',
        minute: 420,
        resolution: SukoonConflictResolutionV54.useSource,
      );
      learner.recordManualChoice(
        label: 'صباحًا',
        minute: 420,
        resolution: SukoonConflictResolutionV54.useSource,
      );
      learner.recordManualChoice(
        label: 'مساءً',
        minute: 1140,
        resolution: SukoonConflictResolutionV54.keepTarget,
      );
      expect(learner.totalChoices, 4);
      expect(learner.useSourceCount, 3);
      expect(learner.keepTargetCount, 1);
      expect(
        learner.preferredResolution,
        SukoonConflictResolutionV54.useSource,
      );
      // ٣ من ٤ = ٧٥٠ بالألف.
      expect(learner.confidencePermille, 750);
      expect(
        learner.preferredResolutionForLabel('صباحًا'),
        SukoonConflictResolutionV54.useSource,
      );
      expect(
        learner.preferredResolutionForLabel('مساءً'),
        SukoonConflictResolutionV54.keepTarget,
      );
      expect(learner.explanationAr, contains('استخدام المصدر'));
      expect(learner.explanationAr, contains('٧٥٠'));
    });

    test('a tie teaches nothing: no preference, ٥٠٠‰', () {
      final SukoonMergeLearnerV54 learner = SukoonMergeLearnerV54()
        ..recordManualChoice(
          label: 'صباحًا',
          minute: 420,
          resolution: SukoonConflictResolutionV54.useSource,
        )
        ..recordManualChoice(
          label: 'صباحًا',
          minute: 420,
          resolution: SukoonConflictResolutionV54.keepTarget,
        );
      expect(learner.preferredResolution, isNull);
      expect(learner.confidencePermille, 500);
      expect(learner.explanationAr, contains('تعادل'));
    });
  });

  group('sukoonScheduleMergeLearnV54 pure', () {
    test('learned preference at ≥٦٠٠‰ decides, explained', () {
      final SukoonScheduleMergeLearnResultV54 r = sukoonScheduleMergeLearnV54(
        target: _target(),
        source: _source(),
        learner: _taughtLearner(),
      );
      expect(r.learnedCount, 1);
      expect(r.decisions, hasLength(1));
      expect(r.decisions.single.rule, SukoonMergeAutoRuleV54.learnedPreference);
      expect(r.decisions.single.reasonAr, contains('تعلّم'));
      expect(r.result.changedCount, 1);
      expect(r.result.addedCount, 1);
      expect(r.merged.first.enabled, isTrue);
      expect(r.merged.first.temp, 22);
      expect(r.summaryAr, contains('تعلّم ١'));
    });

    test('untrained learner: announced auto rules decide', () {
      final SukoonScheduleMergeLearnResultV54 r = sukoonScheduleMergeLearnV54(
        target: _target(),
        source: _source(),
        learner: SukoonMergeLearnerV54(),
      );
      expect(r.learnedCount, 0);
      expect(r.autoCount, 1);
      // صباحًا: source enabled vs target disabled → enabled wins.
      expect(r.decisions.single.rule, SukoonMergeAutoRuleV54.enabledWins);
      expect(r.result.changedCount, 1);
    });

    test('below ٦٠٠‰ the suggestion is not applied', () {
      // Global lean to keepTarget, ٤ مقابل ٣ = ٥٧١‰ — under the
      // gate, so the auto rule (enabled wins) still takes source.
      final SukoonMergeLearnerV54 learner = SukoonMergeLearnerV54();
      for (int i = 0; i < 4; i++) {
        learner.recordManualChoice(
          label: 'شغل',
          minute: 540,
          resolution: SukoonConflictResolutionV54.keepTarget,
        );
      }
      for (int i = 0; i < 3; i++) {
        learner.recordManualChoice(
          label: 'مساءً',
          minute: 1140,
          resolution: SukoonConflictResolutionV54.useSource,
        );
      }
      expect(learner.confidencePermille, 571);
      final SukoonScheduleMergeLearnResultV54 r = sukoonScheduleMergeLearnV54(
        target: _target(),
        source: _source(),
        learner: learner,
      );
      expect(r.learnedCount, 0);
      expect(r.merged.first.temp, 22);
    });

    test('explicit manual resolution always beats the learner', () {
      final SukoonScheduleMergeLearnResultV54 r = sukoonScheduleMergeLearnV54(
        target: _target(),
        source: _source(),
        learner: _taughtLearner(),
        resolutions: const <String, SukoonConflictResolutionV54>{
          'صباحًا': SukoonConflictResolutionV54.keepTarget,
        },
      );
      expect(r.manualCount, 1);
      expect(r.learnedCount, 0);
      expect(r.result.changedCount, 0);
      expect(r.merged.first.temp, 20);
    });
  });

  group('SukoonRoomScheduleMergeLearnV54 widget', () {
    testWidgets('sheet shows learned reason; override teaches on confirm', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SukoonMergeLearnerV54 learner = _taughtLearner();
      final List<SukoonScheduleMergeLearnResultV54> applied =
          <SukoonScheduleMergeLearnResultV54>[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnV54(
            target: _target(),
            source: _source(),
            learner: learner,
            onApply: applied.add,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        find.byKey(
          const ValueKey<String>('merge-learn-surface-explanation-v54'),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('سيحسم التعلّم ١'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-open-v54')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('merge-learn-sheet-v54')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('merge-learn-reason-v54-0')),
        findsOneWidget,
      );
      expect(find.textContaining('تعلّم من اختياراتك'), findsWidgets);
      // Chips are ≥٤٨px targets.
      expect(
        tester
            .getSize(
              find.byKey(
                const ValueKey<String>('merge-learn-conflict-0-keep-v54'),
              ),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      // Override the learned choice by hand.
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-conflict-0-keep-v54')),
      );
      await tester.pump();
      expect(find.textContaining('سيتغيّر ٠'), findsOneWidget);
      // Nothing is learned until confirm.
      expect(learner.keepTargetCount, 0);

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-confirm-v54')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-confirm-v54')),
      );
      await tester.pumpAndSettle();
      expect(applied, hasLength(1));
      expect(applied.single.result.changedCount, 0);
      expect(applied.single.result.addedCount, 1);
      expect(applied.single.manualCount, 1);
      // The manual override was recorded into the learner.
      expect(learner.keepTargetCount, 1);
      expect(learner.totalChoices, 4);
      expect(
        find.byKey(const ValueKey<String>('merge-learn-applied-v54')),
        findsOneWidget,
      );
    });

    testWidgets('cancel teaches nothing; defaults never teach', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SukoonMergeLearnerV54 learner = _taughtLearner();
      final List<SukoonScheduleMergeLearnResultV54> applied =
          <SukoonScheduleMergeLearnResultV54>[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnV54(
            target: _target(),
            source: _source(),
            learner: learner,
            onApply: applied.add,
          ),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-open-v54')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-conflict-0-keep-v54')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-cancel-v54')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-cancel-v54')),
      );
      await tester.pumpAndSettle();
      expect(applied, isEmpty);
      expect(learner.totalChoices, 3);

      // Reopen and confirm untouched: the learned choice applies
      // and the learner is NOT fed its own suggestion back.
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-open-v54')),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-confirm-v54')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-confirm-v54')),
      );
      await tester.pumpAndSettle();
      expect(applied, hasLength(1));
      expect(applied.single.learnedCount, 1);
      expect(applied.single.result.changedCount, 1);
      expect(applied.single.merged.first.temp, 22);
      expect(learner.totalChoices, 3);
    });
  });

  group('SukoonUndoSwipePreview7V54 widget', () {
    List<SukoonUndoEntryV49> entries() => const <SukoonUndoEntryV49>[
      SukoonUndoEntryV49(label: 'إنشاء ملف'),
      SukoonUndoEntryV49(label: 'نقل مجلد'),
      SukoonUndoEntryV49(label: 'حذف ٣ ملفات'),
      SukoonUndoEntryV49(label: 'إعادة تسمية'),
      SukoonUndoEntryV49(label: 'ضغط أرشيف'),
      SukoonUndoEntryV49(label: 'أرشفة صور'),
      SukoonUndoEntryV49(label: 'تصدير نسخة'),
      SukoonUndoEntryV49(label: 'حفظ نسخة'),
    ];

    test('compact thresholds 48…336, offset capped', () {
      expect(SukoonUndoSwipePreview7V54.commitThreshold, 48);
      expect(SukoonUndoSwipePreview7V54.twoStepThreshold, 96);
      expect(SukoonUndoSwipePreview7V54.threeStepThreshold, 144);
      expect(SukoonUndoSwipePreview7V54.fourStepThreshold, 192);
      expect(SukoonUndoSwipePreview7V54.fiveStepThreshold, 240);
      expect(SukoonUndoSwipePreview7V54.sixStepThreshold, 288);
      expect(SukoonUndoSwipePreview7V54.sevenStepThreshold, 336);
      expect(SukoonUndoSwipePreview7V54.maxOffsetPx, lessThan(21));
    });

    testWidgets('compact preview ١→٧ names stages; release commits seven', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview7V54(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
          width: 500,
        ),
      );
      expect(tester.takeException(), isNull);

      // Start right of centre so a ٣٦٠px leftward drag stays on
      // the island. RTL: toward reading end = leftward = undo.
      final Offset start =
          tester.getCenter(
            find.byKey(const ValueKey<String>('undo-swipe-preview7-v54')),
          ) +
          const Offset(200, 0);
      final TestGesture gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(-60, 0)); // past ٤٨
      await tester.pump();
      expect(find.textContaining('التراجع خطوة: حفظ نسخة'), findsOneWidget);
      await gesture.moveBy(const Offset(-50, 0)); // ١١٠ > ٩٦
      await tester.pump();
      expect(find.textContaining('التراجع خطوتين'), findsOneWidget);
      await gesture.moveBy(const Offset(-50, 0)); // ١٦٠ > ١٤٤
      await tester.pump();
      expect(find.textContaining('التراجع ٣ خطوات'), findsOneWidget);
      await gesture.moveBy(const Offset(-50, 0)); // ٢١٠ > ١٩٢
      await tester.pump();
      expect(find.textContaining('التراجع ٤ خطوات'), findsOneWidget);
      await gesture.moveBy(const Offset(-50, 0)); // ٢٦٠ > ٢٤٠
      await tester.pump();
      expect(find.textContaining('التراجع ٥ خطوات'), findsOneWidget);
      await gesture.moveBy(const Offset(-50, 0)); // ٣١٠ > ٢٨٨
      await tester.pump();
      expect(find.textContaining('التراجع ٦ خطوات'), findsOneWidget);
      await gesture.moveBy(const Offset(-50, 0)); // ٣٦٠ > ٣٣٦
      await tester.pump();
      // Compact one-line preview naming the deepest stage.
      final Text preview = tester.widget<Text>(
        find.byKey(const ValueKey<String>('undo-swipe7-preview-text-v54')),
      );
      expect(preview.data, contains('٧ خطوات'));
      expect(preview.data, contains('حفظ نسخة'));
      expect(preview.maxLines, lessThanOrEqualTo(2));
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[7]);
    });

    testWidgets('below/at threshold cancels; capped by what exists', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview7V54(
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
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview7-v54')),
      );
      TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-48, 0)); // exactly at threshold
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(undoSteps, isEmpty);

      // A huge swipe previews/commits only the two real steps.
      gesture = await tester.startGesture(center + const Offset(200, 0));
      await gesture.moveBy(const Offset(-400, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوتين'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[2]);
    });

    testWidgets('redo is the reverse swipe, up to seven', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> redoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview7V54(
            entries: const <SukoonUndoEntryV49>[
              SukoonUndoEntryV49(label: 'إنشاء ملف', undone: true),
              SukoonUndoEntryV49(label: 'نقل مجلد', undone: true),
              SukoonUndoEntryV49(label: 'حذف ملف', undone: true),
            ],
            onUndoSteps: (_) {},
            onRedoSteps: redoSteps.add,
          ),
          width: 500,
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview7-v54')),
      );
      // RTL: toward reading start = rightward = redo.
      TestGesture gesture = await tester.startGesture(
        center - const Offset(200, 0),
      );
      await gesture.moveBy(const Offset(110, 0)); // past ٩٦
      await tester.pump();
      expect(find.textContaining('الإعادة خطوتين'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(redoSteps, <int>[2]);

      // Seven undone entries, deep redo swipe commits all seven.
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview7V54(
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
      final Offset deepCenter = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview7-v54')),
      );
      gesture = await tester.startGesture(deepCenter - const Offset(200, 0));
      await gesture.moveBy(const Offset(360, 0)); // past ٣٣٦
      await tester.pump();
      expect(find.textContaining('الإعادة ٧ خطوات'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(redoSteps, <int>[2, 7]);
    });

    testWidgets('LTR mirrors; keyboard commits one step each way', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview7V54(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
          width: 500,
          rtl: false,
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview7-v54')),
      );
      // LTR: rightward = toward reading end = undo.
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(100, 0),
      );
      await gesture.moveBy(const Offset(60, 0)); // past ٤٨
      await tester.pump();
      expect(find.textContaining('التراجع خطوة: حفظ نسخة'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[1]);

      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe-preview7-v54')),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(undoSteps, <int>[1, 1]);

      // RTL keyboard: left = undo, right = redo.
      final List<int> rtlUndo = <int>[];
      final List<int> rtlRedo = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview7V54(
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
        find.byKey(const ValueKey<String>('undo-swipe-preview7-v54')),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(rtlUndo, <int>[1]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(rtlRedo, <int>[1]);
    });
  });

  group('SukoonControlAuditV54', () {
    test('version stamp and audit clears the ≤٥/٣٠ gate', () {
      expect(sukoonControlsV54Version, '54.0.0');
      expect(SukoonControlAuditV54.controlNames, hasLength(4));
      expect(SukoonControlAuditV54.check().passed, isTrue);
      expect(SukoonControlAuditV54.check().totalPoints, lessThanOrEqualTo(5));
      expect(
        SukoonControlAuditV54.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isTrue,
      );
      expect(
        SukoonControlAuditV54.passes(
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
