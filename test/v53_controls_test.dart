import 'dart:convert' show jsonDecode;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
// Public export on purpose: the sheets open through the fork's
// showModalBottomSheet, which needs the fork MaterialApp's
// localizations — exactly how the demo screens host these controls.
import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v53 controls gen 13 — pure quad-room transition (all /
// some / none together, pending, done, midnight wrap, instant,
// empty), JSON-manifest bundle (CSV + Markdown + manifest agreeing,
// shares summing to ١٠٠٠٠, deterministic, sanitized base name,
// throws), schedule merge conflicts (default keep-target, explicit
// use-source by exact + bare key, added, duplicates), quad island
// widget (three rows, tap index, ٩٢٪, no overflow), bundle sheet
// (one host call, manifest preview, confirm/cancel draft), conflict
// sheet (choice chips, confirm applies, cancel discards), undo
// swipe ١–٥ stages + cancel + redo + cap + LTR + keyboard, audit.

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

/// المعيشة ٧:٠٠+٦٠ ٢٠←٢٤، النوم ٧:٣٠+٣٠ ١٩←٢٢، المطبخ ٦:٤٠+١٢٠ ٢١←٢٥.
List<SukoonRoomSceneV53> _rooms() => const <SukoonRoomSceneV53>[
  SukoonRoomSceneV53(
    name: 'المعيشة',
    fromScene: 'صباح',
    toScene: 'عمل',
    fromTemp: 20,
    toTemp: 24,
    startMinute: 420,
    durationMinutes: 60,
  ),
  SukoonRoomSceneV53(
    name: 'النوم',
    fromScene: 'نوم',
    toScene: 'قراءة',
    fromTemp: 19,
    toTemp: 22,
    startMinute: 450,
    durationMinutes: 30,
  ),
  SukoonRoomSceneV53(
    name: 'المكتب',
    fromScene: 'هدوء',
    toScene: 'عمل',
    fromTemp: 20,
    toTemp: 22,
    startMinute: 440,
    durationMinutes: 50,
  ),
  SukoonRoomSceneV53(
    name: 'المطبخ',
    fromScene: 'صباح',
    toScene: 'طبخ',
    fromTemp: 21,
    toTemp: 25,
    startMinute: 400,
    durationMinutes: 120,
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
List<SukoonScheduleSlotV53> _source() => const <SukoonScheduleSlotV53>[
  SukoonScheduleSlotV53(label: 'صباحًا', minute: 420, enabled: true, temp: 22),
  SukoonScheduleSlotV53(label: 'مساءً', minute: 1170, enabled: false, temp: 20),
  SukoonScheduleSlotV53(label: 'رياضة', minute: 360, enabled: true, temp: 21),
];

List<SukoonScheduleSlotV53> _target() => const <SukoonScheduleSlotV53>[
  SukoonScheduleSlotV53(label: 'صباحًا', minute: 420, enabled: false, temp: 20),
  SukoonScheduleSlotV53(label: 'مساءً', minute: 1170, enabled: false, temp: 20),
  SukoonScheduleSlotV53(label: 'نوم', minute: 1380, enabled: true, temp: 19),
];

void main() {
  group('sukoonQuadRoomTransitionV53 pure', () {
    test('all four transitioning together at ٧:٤٥', () {
      final SukoonQuadRoomTransitionV53 r = sukoonQuadRoomTransitionV53(
        rooms: _rooms(),
        nowMinute: 465,
      );
      expect(r.states, hasLength(4));
      expect(r.allTogether, isTrue);
      expect(r.allTransitioning, isTrue);
      expect(r.anyTransitioning, isTrue);
      expect(r.transitioningCount, 4);
      expect(r.summary, 'الغرف الأربع تنتقل الآن معًا');
      // المعيشة: ٤٥/٦٠ = ٠٫٧٥، ٢٠ + ٤×٠٫٧٥ = ٢٣.
      expect(r.states[0].progress, 0.75);
      expect(r.states[0].currentTemp, 23);
      expect(r.states[0].inTransition, isTrue);
      expect(r.states[0].remainingMinutes, 15);
      // النوم: ١٥/٣٠ = ٠٫٥، ١٩ + ٣×٠٫٥ = ٢٠٫٥.
      expect(r.states[1].progress, 0.5);
      expect(r.states[1].currentTemp, 20.5);
      // المطبخ: ٦٥/١٢٠.
      expect(r.states[3].progress, closeTo(65 / 120, 1e-9));
      expect(r.averageProgress, greaterThan(0.5));
      expect(r.finishingSoonest, isNotNull);
      expect(r.roomStates, same(r.states));
    });

    test('some transitioning names them; pending and done are honest', () {
      final SukoonQuadRoomTransitionV53 r = sukoonQuadRoomTransitionV53(
        rooms: _rooms(),
        nowMinute: 430, // المعيشة+المطبخ inside, النوم pending
      );
      expect(r.allTogether, isFalse);
      expect(r.transitioningCount, 2);
      expect(r.summary, contains('المعيشة'));
      expect(r.states[1].isPending, isTrue);
      expect(r.states[1].progress, 0);
      expect(r.states[1].currentTemp, 19);
      expect(r.states[1].minutesToStart, 20);

      final SukoonQuadRoomTransitionV53 done = sukoonQuadRoomTransitionV53(
        rooms: _rooms(),
        nowMinute: 600,
      );
      expect(done.anyTransitioning, isFalse);
      expect(done.summary, 'اكتمل انتقال كل الغرف');
      expect(done.states.every((s) => s.isDone && s.progress == 1), isTrue);
      expect(done.states[0].currentTemp, 24);

      final SukoonQuadRoomTransitionV53 early = sukoonQuadRoomTransitionV53(
        rooms: _rooms(),
        nowMinute: 300,
      );
      expect(early.summary, contains('المطبخ'));
      expect(early.states[3].minutesToStart, 100);
    });

    test('midnight-crossing ramp, instant switch, empty, wrap', () {
      const SukoonRoomSceneV53 night = SukoonRoomSceneV53(
        name: 'النوم',
        fromScene: 'سهرة',
        toScene: 'نوم',
        fromTemp: 24,
        toTemp: 19,
        startMinute: 1410, // ٢٣:٣٠
        durationMinutes: 60,
      );
      final SukoonQuadRoomTransitionV53 r = sukoonQuadRoomTransitionV53(
        rooms: const <SukoonRoomSceneV53>[night],
        nowMinute: 15, // ٠٠:١٥ — ٤٥ دقيقة داخل المنحدر
      );
      expect(r.states.single.inTransition, isTrue);
      expect(r.states.single.progress, 0.75);
      expect(r.states.single.currentTemp, 20.25);
      expect(night.endMinute, 30);

      const SukoonRoomSceneV53 instant = SukoonRoomSceneV53(
        name: 'المطبخ',
        fromScene: 'صباح',
        toScene: 'طبخ',
        fromTemp: 21,
        toTemp: 25,
        startMinute: 420,
        durationMinutes: 0,
      );
      expect(
        sukoonQuadRoomTransitionV53(
          rooms: const <SukoonRoomSceneV53>[instant],
          nowMinute: 419,
        ).states.single.currentTemp,
        21,
      );
      final SukoonRoomTransitionStateV53 at = sukoonQuadRoomTransitionV53(
        rooms: const <SukoonRoomSceneV53>[instant],
        nowMinute: 420,
      ).states.single;
      expect(at.inTransition, isFalse);
      expect(at.progress, 1);
      expect(at.currentTemp, 25);

      final SukoonQuadRoomTransitionV53 empty = sukoonQuadRoomTransitionV53(
        rooms: const <SukoonRoomSceneV53>[],
        nowMinute: 1440 + 465,
      );
      expect(empty.nowMinute, 465);
      expect(empty.allTogether, isFalse);
      expect(empty.summary, 'لا غرف بعد');
    });
  });

  group('SukoonQuadRoomLiveIslandV53 widget', () {
    testWidgets('four rows in one ٩٢٪ island; tap fires index', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> taps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonQuadRoomLiveIslandV53(
            rooms: _rooms(),
            nowMinute: 465,
            onRoomTap: taps.add,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('الغرف الأربع تنتقل الآن معًا'), findsOneWidget);
      for (int i = 0; i < 3; i++) {
        expect(
          find.byKey(ValueKey<String>('quad-room-row-v53-$i')),
          findsOneWidget,
        );
        expect(
          find.byKey(ValueKey<String>('quad-room-progress-v53-$i')),
          findsOneWidget,
        );
        // Every row is a ≥٤٨px target.
        expect(
          tester
              .getSize(find.byKey(ValueKey<String>('quad-room-row-v53-$i')))
              .height,
          greaterThanOrEqualTo(48),
        );
      }
      expect(find.textContaining('المعيشة: صباح ← عمل'), findsOneWidget);
      // Island is ٩٢٪ of the ٣٥٠px host, centred, not clipped.
      final Size island = tester.getSize(
        find.byKey(const ValueKey<String>('quad-room-island-v53')),
      );
      expect(island.width, closeTo(350 * 0.92, 0.5));

      await tester.tap(
        find.byKey(const ValueKey<String>('quad-room-row-v53-2')),
      );
      await tester.pump();
      expect(taps, <int>[2]);
      // Keyboard: focused row + Enter taps again.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(taps, <int>[2, 2]);
    });

    testWidgets('dark + pending room renders without overflow', (
      WidgetTester tester,
    ) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonQuadRoomLiveIslandV53(
            rooms: _rooms(),
            nowMinute: 300,
            dark: true,
          ),
          width: 320,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('يبدأ بعد'), findsWidgets);
    });
  });

  group('sukoonCompareBundleJsonV53 pure', () {
    SukoonExportBundleJsonV53 bundle() => sukoonCompareBundleJsonV53(
      title: 'مقارنة الاستهلاك',
      periods: _periods(),
      rangeStart: 20,
      rangeEnd: 80,
      unit: 'واط',
    );

    test('CSV + Markdown + manifest agree; shares sum to ١٠٠٠٠', () {
      final SukoonExportBundleJsonV53 b = bundle();
      expect(b.files, hasLength(3));
      expect(b.filenames, <String>[
        'sukoon-compare.csv',
        'sukoon-compare.md',
        'manifest.json',
      ]);
      expect(b.csv.mime, 'text/csv');
      expect(b.markdown.mime, 'text/markdown');
      expect(b.manifest.mime, 'application/json');
      expect(b.manifest.content, b.manifestJson);
      expect(b.csv.filename, 'sukoon-compare.csv');
      expect(b.csv.mimeType, 'text/csv');

      // Counts in ٢٠–٨٠: ٣ / ٢ / ١ / ٠ → shares ٥٠٠٠/٣٣٣٣/١٦٦٧/٠.
      expect(b.csv.content, contains('الحالية,3,5,5000,50.00,واط,20,80'));
      expect(b.csv.content, contains('قبلها,1,1,1667,16.67,واط,20,80'));
      expect(b.markdown.content, contains('# مقارنة الاستهلاك'));
      expect(b.markdown.content, contains('٥٠٫٠٠٪'));

      final Map<String, dynamic> manifest =
          jsonDecode(b.manifestJson) as Map<String, dynamic>;
      expect(manifest['schema'], 'sukoon.compare-bundle/53');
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
      expect((manifest['files'] as List<dynamic>), hasLength(3));
      // Deterministic: no timestamp / random fields anywhere.
      expect(b.manifestJson, isNot(contains('timestamp')));
      expect(b.manifestJson, isNot(contains('generatedAt')));
      expect(b.manifestMap['totalInRange'], 6);
    });

    test('deterministic byte-for-byte; zero range gives zero shares', () {
      expect(bundle(), bundle());
      expect(bundle().manifestJson, bundle().manifestJson);
      final SukoonExportBundleJsonV53 empty = sukoonCompareBundleJsonV53(
        title: 'فارغ',
        periods: _periods(),
        rangeStart: 200,
        rangeEnd: 300,
        unit: '',
      );
      expect(empty.manifestMap['totalInRange'], 0);
      expect(empty.manifestMap['shareBasisPointsTotal'], 0);
    });

    test('base name sanitized; invalid input throws', () {
      final SukoonExportBundleJsonV53 b = sukoonCompareBundleJsonV53(
        title: 'عنوان',
        periods: _periods(),
        rangeStart: 0,
        rangeEnd: 100,
        unit: 'واط',
        baseName: ' my/report.csv ',
      );
      expect(b.filenames.first, 'my-report.csv');
      expect(
        () => sukoonCompareBundleJsonV53(
          title: 'عنوان',
          periods: _periods(),
          rangeStart: 90,
          rangeEnd: 10,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        () => sukoonCompareBundleJsonV53(
          title: '  ',
          periods: _periods(),
          rangeStart: 0,
          rangeEnd: 10,
          unit: '',
        ),
        throwsArgumentError,
      );
      expect(
        () => sukoonCompareBundleJsonV53(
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
        SukoonRangeCompareBundleJsonV53.sharesBasisPoints(<int>[1, 1, 1]),
        <int>[3334, 3333, 3333],
      );
    });
  });

  group('SukoonRangeCompareBundleJsonV53 widget', () {
    testWidgets('sheet exports bundle via onExport once; confirm applies', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<SukoonExportBundleJsonV53> exported =
          <SukoonExportBundleJsonV53>[];
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleJsonV53(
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
        find.byKey(const ValueKey<String>('range-compare-count-v53-0')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v53')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v53')),
        findsOneWidget,
      );
      expect(find.textContaining('sukoon.compare-bundle/53'), findsOneWidget);
      expect(find.textContaining('manifest.json'), findsWidgets);

      // Draft stepper moves the start, then export uses the draft.
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v53')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-export-v53')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-export-v53')),
      );
      await tester.pump();
      expect(exported, hasLength(1));
      expect(exported.single.files, hasLength(3));
      expect(exported.single.manifestMap['title'], 'مقارنة الاستهلاك');
      expect(
        find.byKey(const ValueKey<String>('range-sheet-exported-v53')),
        findsOneWidget,
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v53')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v53')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v53')),
        findsNothing,
      );
      expect(
        find.byKey(
          const ValueKey<String>('range-compare-bundle-filenames-v53'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('cancel discards the draft range', (WidgetTester tester) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleJsonV53(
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
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v53')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v53')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v53')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v53')),
      );
      await tester.pumpAndSettle();
      expect(find.text('٢٠ – ٨٠ واط'), findsOneWidget);
    });
  });

  group('sukoonScheduleMergeConflictsV53 pure', () {
    test('default keeps target; added + conflict counts honest', () {
      final SukoonScheduleMergeConflictsResultV53 r =
          sukoonScheduleMergeConflictsV53(source: _source(), target: _target());
      expect(r.conflictCount, 1);
      expect(r.conflicts.single.label, 'صباحًا');
      expect(r.conflicts.single.key, 'صباحًا@420');
      expect(
        r.conflicts.single.resolution,
        SukoonConflictResolutionV53.keepTarget,
      );
      expect(r.addedCount, 1);
      expect(r.addedSlots.single.label, 'رياضة');
      expect(r.changedCount, 0);
      expect(r.totalChangedCount, 1);
      expect(r.isNoop, isFalse);
      // Target order first, addition appended; conflict kept target.
      expect(
        r.merged.map((SukoonScheduleSlotV53 s) => s.label).toList(),
        <String>['صباحًا', 'مساءً', 'نوم', 'رياضة'],
      );
      expect(r.merged.first.enabled, isFalse);
      expect(r.merged.first.temp, 20);
      expect(r.mergedSlots, same(r.merged));
    });

    test('explicit useSource by exact key and by bare label', () {
      final SukoonScheduleMergeConflictsResultV53 exact =
          sukoonScheduleMergeConflictsV53(
            source: _source(),
            target: _target(),
            resolutions: const <String, SukoonConflictResolutionV53>{
              'صباحًا@420': SukoonConflictResolutionV53.useSource,
            },
          );
      expect(exact.changedCount, 1);
      expect(exact.merged.first.enabled, isTrue);
      expect(exact.merged.first.temp, 22);
      expect(
        exact.conflicts.single.resolution,
        SukoonConflictResolutionV53.useSource,
      );

      final SukoonScheduleMergeConflictsResultV53 bare =
          sukoonScheduleMergeConflictsV53(
            source: _source(),
            target: _target(),
            resolutions: const <String, SukoonConflictResolutionV53>{
              'صباحًا': SukoonConflictResolutionV53.useSource,
            },
          );
      expect(bare.changedCount, 1);
      expect(bare, exact);
    });

    test('identical merge is a no-op; duplicates collapse to first', () {
      final SukoonScheduleMergeConflictsResultV53 noop =
          sukoonScheduleMergeConflictsV53(source: _target(), target: _target());
      expect(noop.isNoop, isTrue);
      expect(noop.conflictCount, 0);

      final SukoonScheduleMergeConflictsResultV53 dup =
          sukoonScheduleMergeConflictsV53(
            source: const <SukoonScheduleSlotV53>[
              SukoonScheduleSlotV53(
                label: 'رياضة',
                minute: 360,
                enabled: true,
                temp: 21,
              ),
              SukoonScheduleSlotV53(
                label: 'رياضة',
                minute: 360,
                enabled: false,
                temp: 18,
              ),
            ],
            target: _target(),
          );
      expect(dup.addedCount, 1);
      expect(dup.addedSlots.single.temp, 21);
      // Same label, different minute is NOT a conflict — it is added.
      final SukoonScheduleMergeConflictsResultV53 otherMinute =
          sukoonScheduleMergeConflictsV53(
            source: const <SukoonScheduleSlotV53>[
              SukoonScheduleSlotV53(
                label: 'صباحًا',
                minute: 480,
                enabled: true,
                temp: 22,
              ),
            ],
            target: _target(),
          );
      expect(otherMinute.conflictCount, 0);
      expect(otherMinute.addedCount, 1);
    });
  });

  group('SukoonRoomScheduleMergeConflictsV53 widget', () {
    testWidgets('sheet choice chips: useSource then confirm applies', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<SukoonScheduleMergeConflictsResultV53> applied =
          <SukoonScheduleMergeConflictsResultV53>[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeConflictsV53(
            sourceName: 'المعيشة',
            targetName: 'النوم',
            source: _source(),
            target: _target(),
            onMerged: applied.add,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('تعارضات ١'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('merge-conflicts-open-v53')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('merge-conflicts-sheet-v53')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('merge-conflict-title-v53-0')),
        findsOneWidget,
      );
      // Chips are ≥٤٨px targets.
      expect(
        tester
            .getSize(
              find.byKey(const ValueKey<String>('merge-conflict-0-source-v53')),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-conflict-0-source-v53')),
      );
      await tester.pump();
      expect(find.textContaining('سيتغيّر ١'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-conflicts-confirm-v53')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-conflicts-confirm-v53')),
      );
      await tester.pumpAndSettle();
      expect(applied, hasLength(1));
      expect(applied.single.changedCount, 1);
      expect(applied.single.addedCount, 1);
      expect(applied.single.merged.first.temp, 22);
      expect(
        find.byKey(const ValueKey<String>('merge-conflicts-applied-v53')),
        findsOneWidget,
      );
    });

    testWidgets('cancel discards; default confirm keeps target', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<SukoonScheduleMergeConflictsResultV53> applied =
          <SukoonScheduleMergeConflictsResultV53>[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeConflictsV53(
            sourceName: 'المعيشة',
            targetName: 'النوم',
            source: _source(),
            target: _target(),
            onMerged: applied.add,
          ),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-conflicts-open-v53')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-conflict-0-source-v53')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-conflicts-cancel-v53')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-conflicts-cancel-v53')),
      );
      await tester.pumpAndSettle();
      expect(applied, isEmpty);

      // Reopen and confirm with the default: target kept.
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-conflicts-open-v53')),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-conflicts-confirm-v53')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-conflicts-confirm-v53')),
      );
      await tester.pumpAndSettle();
      expect(applied, hasLength(1));
      expect(applied.single.changedCount, 0);
      expect(applied.single.merged.first.temp, 20);
    });
  });

  group('SukoonUndoSwipePreview6V53 widget', () {
    List<SukoonUndoEntryV49> entries() => const <SukoonUndoEntryV49>[
      SukoonUndoEntryV49(label: 'إنشاء ملف'),
      SukoonUndoEntryV49(label: 'نقل مجلد'),
      SukoonUndoEntryV49(label: 'حذف ٣ ملفات'),
      SukoonUndoEntryV49(label: 'إعادة تسمية'),
      SukoonUndoEntryV49(label: 'ضغط أرشيف'),
      SukoonUndoEntryV49(label: 'أرشفة صور'),
      SukoonUndoEntryV49(label: 'تصدير نسخة'),
    ];

    test('thresholds are 64 / 128 / 192 / 256 / 320 / 384, offset capped', () {
      expect(SukoonUndoSwipePreview6V53.commitThreshold, 64);
      expect(SukoonUndoSwipePreview6V53.twoStepThreshold, 128);
      expect(SukoonUndoSwipePreview6V53.threeStepThreshold, 192);
      expect(SukoonUndoSwipePreview6V53.fourStepThreshold, 256);
      expect(SukoonUndoSwipePreview6V53.fiveStepThreshold, 320);
      expect(SukoonUndoSwipePreview6V53.sixStepThreshold, 384);
      expect(SukoonUndoSwipePreview6V53.maxOffsetPx, lessThan(21));
    });

    testWidgets('preview ١→٦ names steps; release commits six', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview6V53(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
          width: 500,
        ),
      );
      // Mini history shows the last six entries.
      expect(
        find.byKey(const ValueKey<String>('undo-swipe6-row-v53-5')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('undo-swipe6-row-v53-6')),
        findsNothing,
      );

      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview6-v53')),
      );
      // RTL: toward reading end = leftward = undo.
      final TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-80, 0)); // past ٦٤
      await tester.pump();
      expect(find.text('سيتراجع عن: تصدير نسخة'), findsOneWidget);
      await gesture.moveBy(const Offset(-70, 0)); // ١٥٠ > ١٢٨
      await tester.pump();
      expect(
        find.text('سيتراجع عن خطوتين: تصدير نسخة ثم أرشفة صور'),
        findsOneWidget,
      );
      await gesture.moveBy(const Offset(-70, 0)); // ٢٢٠ > ١٩٢
      await tester.pump();
      expect(find.textContaining('سيتراجع عن ثلاث خطوات'), findsOneWidget);
      await gesture.moveBy(const Offset(-70, 0)); // ٢٩٠ > ٢٥٦
      await tester.pump();
      expect(find.textContaining('سيتراجع عن أربع خطوات'), findsOneWidget);
      await gesture.moveBy(const Offset(-70, 0)); // ٣٦٠ > ٣٢٠
      await tester.pump();
      expect(find.textContaining('سيتراجع عن خمس خطوات'), findsOneWidget);
      await gesture.moveBy(const Offset(-70, 0)); // ٤٣٠ > ٣٨٤
      await tester.pump();
      expect(
        find.text(
          'سيتراجع عن ست خطوات: تصدير نسخة ثم أرشفة صور ثم '
          'ضغط أرشيف ثم إعادة تسمية ثم حذف ٣ ملفات ثم نقل مجلد',
        ),
        findsOneWidget,
      );
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[6]);
    });

    testWidgets('below/at threshold cancels; capped by what exists', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview6V53(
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
        find.byKey(const ValueKey<String>('undo-swipe-preview6-v53')),
      );
      TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-64, 0)); // exactly at threshold
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(undoSteps, isEmpty);

      // A huge swipe previews/commits only the two real steps.
      gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-400, 0));
      await tester.pump();
      expect(
        find.text('سيتراجع عن خطوتين: نقل مجلد ثم إنشاء ملف'),
        findsOneWidget,
      );
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[2]);
    });

    testWidgets('redo is the reverse swipe; LTR mirrors; keyboard commits', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> redoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview6V53(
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
        find.byKey(const ValueKey<String>('undo-swipe-preview6-v53')),
      );
      // RTL: toward reading start = rightward = redo.
      final TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(150, 0));
      await tester.pump();
      expect(find.text('سيعيد خطوتين: حذف ملف ثم نقل مجلد'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(redoSteps, <int>[2]);

      // LTR: rightward = undo; arrow keys commit one step.
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview6V53(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
          width: 500,
          rtl: false,
        ),
      );
      final Offset ltrCenter = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview6-v53')),
      );
      final TestGesture ltr = await tester.startGesture(ltrCenter);
      await ltr.moveBy(const Offset(80, 0));
      await tester.pump();
      expect(find.text('سيتراجع عن: تصدير نسخة'), findsOneWidget);
      await ltr.up();
      await tester.pump();
      expect(undoSteps, <int>[1]);

      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe-preview6-v53')),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(undoSteps, <int>[1, 1]);
    });
  });

  group('v53 manifest checksums + auto merge rules', () {
    test('manifest carries bytes+checksum; verify catches tampering', () {
      final bundle = sukoonCompareBundleJsonV53(
        title: 'مقارنة',
        periods: _periods(),
        rangeStart: 0,
        rangeEnd: 70,
        unit: 'قيمة',
      );
      expect(bundle.manifestMap['schema'], 'sukoon.compare-bundle/53');
      expect(sukoonVerifyBundleManifestV53(bundle), isEmpty);
      final tampered = SukoonExportBundleJsonV53(
        files: <SukoonBundleFileV53>[
          bundle.csv.copyWith(content: '${bundle.csv.content}عبث'),
          bundle.markdown,
          bundle.manifest,
        ],
        manifestJson: bundle.manifestJson,
      );
      expect(sukoonVerifyBundleManifestV53(tampered), isNotEmpty);
      expect(sukoonBundleChecksumV53('سكون'), sukoonBundleChecksumV53('سكون'));
      expect(sukoonBundleBytesV53('سكون'), 8);
    });

    test('auto rules: enabled wins, cooler wins, manual wins', () {
      final auto = sukoonScheduleMergeAutoV53(
        source: _source(),
        target: _target(),
      );
      // صباحًا: source enabled vs target disabled -> enabled wins.
      expect(auto.decisions, hasLength(1));
      expect(auto.decisions.single.rule, SukoonMergeAutoRuleV53.enabledWins);
      expect(auto.result.changedCount, 1);
      final manual = sukoonScheduleMergeAutoV53(
        source: _source(),
        target: _target(),
        resolutions: const <String, SukoonConflictResolutionV53>{
          'صباحًا': SukoonConflictResolutionV53.keepTarget,
        },
      );
      expect(manual.decisions, isEmpty);
      expect(manual.result.changedCount, 0);
      // Both enabled, temps differ: cooler (source ٢٠٫٥) wins.
      final cooler = sukoonScheduleMergeAutoV53(
        source: const <SukoonScheduleSlotV53>[
          SukoonScheduleSlotV53(
            label: 'شغل',
            minute: 540,
            enabled: true,
            temp: 20.5,
          ),
        ],
        target: const <SukoonScheduleSlotV53>[
          SukoonScheduleSlotV53(
            label: 'شغل',
            minute: 540,
            enabled: true,
            temp: 22,
          ),
        ],
      );
      expect(
        cooler.decisions.single.rule,
        SukoonMergeAutoRuleV53.temperaturePreference,
      );
      expect(cooler.result.merged.single.temp, 20.5);
    });
  });

  group('SukoonControlAuditV53', () {
    test('version stamp and audit clears the ≤٥/٣٠ gate', () {
      expect(sukoonControlsV53Version, '53.0.0');
      expect(SukoonControlAuditV53.controlNames, hasLength(4));
      expect(SukoonControlAuditV53.check().passed, isTrue);
      expect(SukoonControlAuditV53.check().totalPoints, lessThanOrEqualTo(5));
      expect(
        SukoonControlAuditV53.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isTrue,
      );
      expect(
        SukoonControlAuditV53.passes(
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
