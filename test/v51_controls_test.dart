import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
// Public export on purpose: the sheets open through the fork's
// showModalBottomSheet, which needs the fork MaterialApp's
// localizations — exactly how the demo screens host these controls.
import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v51 controls gen 12 — pure dual-room transition (both /
// one / neither transitioning, soonest, midnight wrap, empty
// throws), export bundle (CSV + Markdown in one value, sanitized
// base name), schedule merge (union, OR-enabled, never deletes or
// disables, added-disabled, duplicates, no-op, diff), dual island
// widget (both lines + both progress bars in one island, select +
// temp edit per room, empty room, keyboard), bundle sheet (one
// host call, both filenames/contents), merge preview confirm /
// cancel / explicit disabled, undo swipe ١/٢/٣/٤ stages + cancel +
// redo + cap + LTR, and audit.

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

/// المعيشة: نوم ٠/١٨°، صباح ٧/٢٢°، عمل ١٤/٢٤°، سهرة ٢١/٢٦°.
SukoonRoomSceneV51 _living() => const SukoonRoomSceneV51(
  id: 'living',
  name: 'المعيشة',
  points: <SukoonScenePointV49>[
    SukoonScenePointV49(label: 'نوم', hour: 0, temp: 18),
    SukoonScenePointV49(label: 'صباح', hour: 7, temp: 22),
    SukoonScenePointV49(label: 'عمل', hour: 14, temp: 24),
    SukoonScenePointV49(label: 'سهرة', hour: 21, temp: 26),
  ],
);

/// النوم: نوم ٠/١٩°، صباح ٨/٢١°، قراءة ١٤/٢٣°، سهرة ٢٢/٢٥°.
SukoonRoomSceneV51 _bed() => const SukoonRoomSceneV51(
  id: 'bed',
  name: 'النوم',
  points: <SukoonScenePointV49>[
    SukoonScenePointV49(label: 'نوم', hour: 0, temp: 19),
    SukoonScenePointV49(label: 'صباح', hour: 8, temp: 21),
    SukoonScenePointV49(label: 'قراءة', hour: 14, temp: 23),
    SukoonScenePointV49(label: 'سهرة', hour: 22, temp: 25),
  ],
);

List<SukoonPeriodDataV49> _periods() => const <SukoonPeriodDataV49>[
  SukoonPeriodDataV49(label: 'الحالية', values: <double>[10, 20, 50, 80, 90]),
  SukoonPeriodDataV49(label: 'السابقة', values: <double>[30, 40]),
  SukoonPeriodDataV49(label: 'قبلها', values: <double>[60]),
  SukoonPeriodDataV49(label: 'الأقدم', values: <double>[]),
];

/// living: صباحًا ٧ on, مساءً ١٩:٣٠ off, رياضة ٦ on (source-only),
/// قراءة ٢٢ off (source-only disabled).
/// bed: صباحًا ٧ off, مساءً ١٩:٣٠ on, نوم ٢٣ on (target-only).
/// kitchen: already covers living (merge no-op).
List<SukoonRoomScheduleV49> _rooms() => const <SukoonRoomScheduleV49>[
  SukoonRoomScheduleV49(
    id: 'living',
    name: 'المعيشة',
    light: 0.8,
    warmth: 0.6,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(label: 'صباحًا', hour: 7, minute: 0),
      SukoonScheduleSlotV49(
        label: 'مساءً',
        hour: 19,
        minute: 30,
        enabled: false,
      ),
      SukoonScheduleSlotV49(label: 'رياضة', hour: 6, minute: 0),
      SukoonScheduleSlotV49(
        label: 'قراءة',
        hour: 22,
        minute: 0,
        enabled: false,
      ),
    ],
  ),
  SukoonRoomScheduleV49(
    id: 'bed',
    name: 'النوم',
    light: 0.4,
    warmth: 0.8,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(
        label: 'صباحًا',
        hour: 7,
        minute: 0,
        enabled: false,
      ),
      SukoonScheduleSlotV49(label: 'مساءً', hour: 19, minute: 30),
      SukoonScheduleSlotV49(label: 'نوم', hour: 23, minute: 0),
    ],
  ),
  SukoonRoomScheduleV49(
    id: 'kitchen',
    name: 'المطبخ',
    light: 0.9,
    warmth: 0.3,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(label: 'صباحًا', hour: 7, minute: 0),
      SukoonScheduleSlotV49(label: 'مساءً', hour: 19, minute: 30),
      SukoonScheduleSlotV49(label: 'رياضة', hour: 6, minute: 0),
      SukoonScheduleSlotV49(
        label: 'قراءة',
        hour: 22,
        minute: 0,
        enabled: false,
      ),
    ],
  ),
];

void main() {
  group('sukoonDualRoomTransitionV51 pure', () {
    test('both rooms transitioning simultaneously at 13:45', () {
      final SukoonDualRoomTransitionV51 dual = sukoonDualRoomTransitionV51(
        first: _living(),
        second: _bed(),
        nowHour: 13.75,
      );
      expect(dual.bothTransitioning, isTrue);
      expect(dual.anyTransitioning, isTrue);
      expect(dual.first.current.label, 'صباح');
      expect(dual.first.next.label, 'عمل');
      expect(dual.first.progress, 0.5);
      expect(dual.first.currentTemp, 23.0); // midway ٢٢ -> ٢٤
      expect(dual.second.current.label, 'صباح');
      expect(dual.second.next.label, 'قراءة');
      expect(dual.second.progress, 0.5);
      expect(dual.second.currentTemp, 22.0); // midway ٢١ -> ٢٣
      expect(dual.soonestMinutes, 15);
      expect(dual.soonestRoom.id, 'living'); // tie: first room
    });

    test('one room transitioning; neither names the soonest', () {
      // ٢١:٤٥ — living already in سهرة, bed ramping into سهرة ٢٢.
      final SukoonDualRoomTransitionV51 one = sukoonDualRoomTransitionV51(
        first: _living(),
        second: _bed(),
        nowHour: 21.75,
      );
      expect(one.bothTransitioning, isFalse);
      expect(one.anyTransitioning, isTrue);
      expect(one.first.transitioning, isFalse);
      expect(one.second.transitioning, isTrue);
      expect(one.second.currentTemp, 24.0); // midway ٢٣ -> ٢٥
      expect(one.soonestRoom.id, 'bed');
      expect(one.soonestMinutes, 15);

      final SukoonDualRoomTransitionV51 none = sukoonDualRoomTransitionV51(
        first: _living(),
        second: _bed(),
        nowHour: 10,
      );
      expect(none.anyTransitioning, isFalse);
      expect(none.first.progress, 0);
      expect(none.second.progress, 0);
      expect(none.soonestMinutes, 240);
    });

    test('midnight wrap for both; zero window; empty room throws', () {
      final SukoonDualRoomTransitionV51 wrap = sukoonDualRoomTransitionV51(
        first: _living(),
        second: _bed(),
        nowHour: 23.75,
      );
      expect(wrap.bothTransitioning, isTrue);
      expect(wrap.first.next.label, 'نوم');
      expect(wrap.first.nextIsTomorrow, isTrue);
      expect(wrap.first.currentTemp, 22.0); // midway ٢٦ -> ١٨
      expect(wrap.second.next.label, 'نوم');
      expect(wrap.second.nextIsTomorrow, isTrue);
      expect(wrap.second.currentTemp, 22.0); // midway ٢٥ -> ١٩

      final SukoonDualRoomTransitionV51 instant = sukoonDualRoomTransitionV51(
        first: _living(),
        second: _bed(),
        nowHour: 13.75,
        transitionMinutes: 0,
      );
      expect(instant.anyTransitioning, isFalse);

      const SukoonRoomSceneV51 empty = SukoonRoomSceneV51(
        id: 'empty',
        name: 'فارغة',
        points: <SukoonScenePointV49>[],
      );
      expect(
        () => sukoonDualRoomTransitionV51(
          first: empty,
          second: _bed(),
          nowHour: 10,
        ),
        throwsArgumentError,
      );
      expect(
        () => sukoonDualRoomTransitionV51(
          first: _living(),
          second: empty,
          nowHour: 10,
        ),
        throwsArgumentError,
      );
      expect(_living(), _living());
      expect(_living().hashCode, _living().hashCode);
      expect(_living() == _bed(), isFalse);
    });
  });

  group('sukoonCompareBundleV51 pure', () {
    test('CSV + Markdown together, agreeing counts and shares', () {
      final SukoonExportBundleV51 bundle = sukoonCompareBundleV51(
        periods: _periods(),
        range: const RangeValues(20, 80),
        unit: 'درجة',
      );
      expect(bundle.files, hasLength(2));
      expect(bundle.filenames, <String>[
        'sukoon-compare.csv',
        'sukoon-compare.md',
      ]);
      expect(bundle.joinedNames, 'sukoon-compare.csv + sukoon-compare.md');
      expect(bundle.csv.mimeType, 'text/csv');
      expect(bundle.markdown.mimeType, 'text/markdown');
      expect(
        bundle.csv,
        sukoonCompareFileV50(
          periods: _periods(),
          range: const RangeValues(20, 80),
          unit: 'درجة',
          format: SukoonCompareExportFormatV49.csv,
        ),
      );
      expect(
        bundle.markdown,
        sukoonCompareFileV50(
          periods: _periods(),
          range: const RangeValues(20, 80),
          unit: 'درجة',
          format: SukoonCompareExportFormatV49.markdown,
        ),
      );
      final List<String> lines = bundle.csv.content.split('\n');
      int sum = 0;
      for (int i = 3; i <= 6; i++) {
        sum += int.parse(lines[i].split(',')[2]);
      }
      expect(sum, 10000);
      expect(bundle.markdown.content, contains('| المجموع | ٦ | ١٠٠٠٠ |'));
      expect(
        bundle.totalChars,
        bundle.csv.content.length + bundle.markdown.content.length,
      );
      expect(bundle, bundle);
    });

    test('base name trimmed, extension stripped, path chars replaced', () {
      final SukoonExportBundleV51 named = sukoonCompareBundleV51(
        periods: _periods(),
        range: const RangeValues(20, 80),
        unit: '',
        baseName: ' تقرير/الأسبوع.csv ',
      );
      expect(named.filenames, <String>[
        'تقرير-الأسبوع.csv',
        'تقرير-الأسبوع.md',
      ]);

      final SukoonExportBundleV51 mdNamed = sukoonCompareBundleV51(
        periods: _periods(),
        range: const RangeValues(20, 80),
        unit: '',
        baseName: 'report.md',
      );
      expect(mdNamed.filenames, <String>['report.csv', 'report.md']);

      expect(
        () => sukoonCompareBundleV51(
          periods: _periods(),
          range: const RangeValues(20, 80),
          unit: '',
          baseName: '  .csv ',
        ),
        throwsArgumentError,
      );
    });
  });

  group('sukoonScheduleMergeV51 pure', () {
    test('union: added + newly enabled + kept, never disables', () {
      final List<SukoonRoomScheduleV49> rooms = _rooms();
      final SukoonScheduleMergeV51 merge = sukoonScheduleMergeV51(
        rooms[0], // living (source)
        rooms[1], // bed (target)
      );
      expect(merge.isNoop, isFalse);
      expect(merge.changedCount, 3);
      // Target order first, then source-only additions.
      expect(
        merge.mergedSchedule.map((SukoonScheduleSlotV49 s) => s.label),
        <String>['صباحًا', 'مساءً', 'نوم', 'رياضة', 'قراءة'],
      );
      final Map<String, bool> enabled = <String, bool>{
        for (final SukoonScheduleSlotV49 s in merge.mergedSchedule)
          s.label: s.enabled,
      };
      expect(enabled['صباحًا'], isTrue); // newly enabled by source
      expect(enabled['مساءً'], isTrue); // source off: NOT disabled
      expect(enabled['نوم'], isTrue); // target-only: kept, not deleted
      expect(enabled['رياضة'], isTrue); // added enabled
      expect(enabled['قراءة'], isFalse); // added disabled, still added
      expect(
        merge.addedSlots.map((SukoonScheduleSlotV49 s) => s.label),
        <String>['رياضة', 'قراءة'],
      );
      expect(merge.newlyEnabledSlots.single.label, 'صباحًا');
      expect(
        merge.keptSlots.map((SukoonScheduleSlotV49 s) => s.label),
        <String>['مساءً', 'نوم'],
      );
      // Diff preview: enabled-state changes only (added disabled out).
      expect(merge.diff, hasLength(2));
      expect(merge.diff[0].description, 'صباحًا ٧:٠٠: معطّل ← مفعّل');
      expect(merge.diff[1].slotLabel, 'رياضة');
      // Merged room is the target's identity/light/warmth.
      expect(merge.mergedRoom.id, 'bed');
      expect(merge.mergedRoom.light, rooms[1].light);
      expect(merge.mergedRoom.warmth, rooms[1].warmth);
    });

    test('no-op when target covers source; empty source; duplicates', () {
      final List<SukoonRoomScheduleV49> rooms = _rooms();
      final SukoonScheduleMergeV51 covered = sukoonScheduleMergeV51(
        rooms[0],
        rooms[2], // kitchen already covers living
      );
      expect(covered.isNoop, isTrue);
      expect(covered.changedCount, 0);
      expect(covered.diff, isEmpty);
      expect(covered.keptSlots, hasLength(4));

      const SukoonRoomScheduleV49 empty = SukoonRoomScheduleV49(
        id: 'empty',
        name: 'فارغة',
        light: 0.5,
        warmth: 0.5,
        schedule: <SukoonScheduleSlotV49>[],
      );
      final SukoonScheduleMergeV51 fromEmpty = sukoonScheduleMergeV51(
        empty,
        rooms[1],
      );
      expect(fromEmpty.isNoop, isTrue);
      expect(fromEmpty.mergedSchedule, rooms[1].schedule);

      // Duplicates collapse: صباحًا off-then-on newly enables once;
      // قراءة off-then-on is added once, enabled.
      const SukoonRoomScheduleV49 dupSource = SukoonRoomScheduleV49(
        id: 'dup',
        name: 'مكررة',
        light: 0.5,
        warmth: 0.5,
        schedule: <SukoonScheduleSlotV49>[
          SukoonScheduleSlotV49(
            label: 'صباحًا',
            hour: 7,
            minute: 0,
            enabled: false,
          ),
          SukoonScheduleSlotV49(label: 'صباحًا', hour: 7, minute: 0),
          SukoonScheduleSlotV49(
            label: 'قراءة',
            hour: 22,
            minute: 0,
            enabled: false,
          ),
          SukoonScheduleSlotV49(label: 'قراءة', hour: 22, minute: 0),
        ],
      );
      final SukoonScheduleMergeV51 dup = sukoonScheduleMergeV51(
        dupSource,
        rooms[1],
      );
      expect(dup.newlyEnabledSlots, hasLength(1));
      expect(dup.addedSlots, hasLength(1));
      expect(dup.addedSlots.single.enabled, isTrue);
      expect(dup.mergedSchedule, hasLength(4));
      expect(dup.diff, hasLength(2));
      // Merging the result again is a no-op (idempotent).
      expect(sukoonScheduleMergeV51(dupSource, dup.mergedRoom).isNoop, isTrue);
    });
  });

  group('SukoonDualRoomLiveIslandV51 widget', () {
    testWidgets('one island, both rooms transitioning, both bars', (
      WidgetTester tester,
    ) async {
      _big(tester);
      SukoonRoomSceneV51 living = _living();
      SukoonRoomSceneV51 bed = _bed();
      final List<String> selected = <String>[];
      final List<(String, List<SukoonScenePointV49>)> emissions =
          <(String, List<SukoonScenePointV49>)>[];
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonDualRoomLiveIslandV51(
                firstRoom: living,
                secondRoom: bed,
                currentHour: 13.75,
                onSelectRoom: selected.add,
                onRoomChanged: (String id, List<SukoonScenePointV49> points) {
                  emissions.add((id, points));
                  setState(() {
                    if (id == 'living') {
                      living = living.copyWith(points: points);
                    } else {
                      bed = bed.copyWith(points: points);
                    }
                  });
                },
              );
            },
          ),
        ),
      );

      expect(find.text('الغرفتان تنتقلان الآن معًا'), findsOneWidget);
      expect(find.text('المعيشة: الآن صباح ← عمل · ٢٣٫٠°'), findsOneWidget);
      expect(find.text('النوم: الآن صباح ← قراءة · ٢٢٫٠°'), findsOneWidget);
      expect(find.text('١٥ دقيقة حتى عمل'), findsOneWidget);
      expect(find.text('١٥ دقيقة حتى قراءة'), findsOneWidget);

      // One island, ٩٢٪ of the card's inner width (350 - 32 padding).
      final Size island = tester.getSize(
        find.byKey(const ValueKey<String>('dual-room-island-v51')),
      );
      final Size card = tester.getSize(
        find.byKey(const ValueKey<String>('dual-room-live-v51')),
      );
      expect(island.width / (card.width - 32), closeTo(0.92, 0.01));

      for (final String id in <String>['living', 'bed']) {
        final FractionallySizedBox bar = tester.widget<FractionallySizedBox>(
          find.descendant(
            of: find.byKey(ValueKey<String>('dual-room-progress-v51-$id')),
            matching: find.byType(FractionallySizedBox),
          ),
        );
        expect(bar.widthFactor, 0.5, reason: id);
      }

      // Select bed, raise its next-scene temp: only bed is emitted.
      await tester.tap(
        find.byKey(const ValueKey<String>('dual-room-row-v51-bed')),
      );
      await tester.pump();
      expect(selected, <String>['bed']);
      final Size upButton = tester.getSize(
        find.byKey(const ValueKey<String>('dual-room-temp-up-v51')),
      );
      expect(upButton.height, greaterThanOrEqualTo(48));
      await tester.tap(
        find.byKey(const ValueKey<String>('dual-room-temp-up-v51')),
      );
      await tester.pump();
      expect(emissions, hasLength(1));
      expect(emissions.single.$1, 'bed');
      expect(
        emissions.single.$2
            .firstWhere((SukoonScenePointV49 p) => p.label == 'قراءة')
            .temp,
        23.5,
      );
      expect(
        living.points
            .firstWhere((SukoonScenePointV49 p) => p.label == 'عمل')
            .temp,
        24,
      );
    });

    testWidgets('neither transitioning; keyboard edits selected room', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<(String, List<SukoonScenePointV49>)> emissions =
          <(String, List<SukoonScenePointV49>)>[];
      await tester.pumpWidget(
        _app(
          SukoonDualRoomLiveIslandV51(
            firstRoom: _living(),
            secondRoom: _bed(),
            currentHour: 10,
            onRoomChanged: (String id, List<SukoonScenePointV49> points) =>
                emissions.add((id, points)),
          ),
        ),
      );
      expect(
        find.textContaining('لا انتقال الآن — الأقرب المعيشة'),
        findsOneWidget,
      );
      expect(find.text('المعيشة: التالي عمل — ١٤:٠٠ · ٢٤٫٠°'), findsOneWidget);
      expect(find.text('النوم: التالي قراءة — ١٤:٠٠ · ٢٣٫٠°'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('dual-room-row-v51-living')),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(emissions, hasLength(1));
      expect(emissions.single.$1, 'living');
      expect(
        emissions.single.$2
            .firstWhere((SukoonScenePointV49 p) => p.label == 'عمل')
            .temp,
        24.5,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(emissions, hasLength(2));
      expect(
        emissions.last.$2
            .firstWhere((SukoonScenePointV49 p) => p.label == 'عمل')
            .temp,
        24,
      );
    });

    testWidgets('empty room is honest; dark island renders', (
      WidgetTester tester,
    ) async {
      _big(tester);
      int emissions = 0;
      await tester.pumpWidget(
        _app(
          SukoonDualRoomLiveIslandV51(
            firstRoom: _living(),
            secondRoom: const SukoonRoomSceneV51(
              id: 'bed',
              name: 'النوم',
              points: <SukoonScenePointV49>[],
            ),
            currentHour: 13.75,
            dark: true,
            onRoomChanged: (String id, List<SukoonScenePointV49> points) =>
                emissions++,
          ),
        ),
      );
      expect(find.text('النوم: لا مشهد في اليوم بعد'), findsOneWidget);
      expect(find.textContaining('غرفة بلا مشاهد'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('dual-room-row-v51-bed')),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('dual-room-temp-up-v51')),
      );
      await tester.pump();
      expect(emissions, 0); // disabled honestly, nothing invented
    });
  });

  group('SukoonRangeCompareBundleV51 widget', () {
    testWidgets('sheet exports bundle in ONE host call, both files', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<SukoonExportBundleV51> bundles = <SukoonExportBundleV51>[];
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleV51(
            periods: _periods(),
            min: 0,
            max: 100,
            unit: 'درجة',
            onExportBundle: bundles.add,
          ),
        ),
      );
      expect(find.text('٢٠ – ٨٠ درجة'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v51')),
      );
      await tester.pumpAndSettle();
      expect(find.text('١٠٠٫٠٠٪'), findsOneWidget); // total share

      await tester.tap(
        find.byKey(const ValueKey<String>('range-export-bundle-v51')),
      );
      await tester.pump();
      // Exactly one adapter call carrying both files.
      expect(bundles, hasLength(1));
      expect(bundles.single.files, hasLength(2));
      expect(bundles.single.csv.filename, 'sukoon-compare.csv');
      expect(bundles.single.csv.mimeType, 'text/csv');
      expect(bundles.single.csv.content, contains('period,count,share_bp'));
      expect(bundles.single.markdown.filename, 'sukoon-compare.md');
      expect(bundles.single.markdown.mimeType, 'text/markdown');
      expect(bundles.single.markdown.content, contains('| المجموع |'));
      // Sheet + surface both show both filenames.
      expect(
        find.text('تم تصدير الحزمة: sukoon-compare.csv + sukoon-compare.md'),
        findsNWidgets(2),
      );
      final SelectableText csvShown = tester.widget<SelectableText>(
        find.byKey(const ValueKey<String>('range-export-csv-content-v51')),
      );
      expect(csvShown.data, bundles.single.csv.content);
      final SelectableText mdShown = tester.widget<SelectableText>(
        find.byKey(const ValueKey<String>('range-export-md-content-v51')),
      );
      expect(mdShown.data, bundles.single.markdown.content);

      await tester.tap(
        find.byKey(const ValueKey<String>('range-compare-sheet-cancel-v51')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(
          const ValueKey<String>('range-compare-bundle-filenames-v51'),
        ),
        findsOneWidget,
      );
      expect(
        find.text('تم تصدير الحزمة: sukoon-compare.csv + sukoon-compare.md'),
        findsOneWidget,
      );
      expect(bundles, hasLength(1)); // cancel exports nothing more
    });
  });

  group('SukoonRoomScheduleMergeV51 widget', () {
    testWidgets('merge preview confirm applies union; disabled w/o target', (
      WidgetTester tester,
    ) async {
      _big(tester);
      List<SukoonRoomScheduleV49> current = _rooms();
      final List<List<SukoonRoomScheduleV49>> emissions =
          <List<SukoonRoomScheduleV49>>[];
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRoomScheduleMergeV51(
                rooms: current,
                onChanged: (List<SukoonRoomScheduleV49> next) {
                  emissions.add(next);
                  setState(() => current = next);
                },
              );
            },
          ),
        ),
      );

      expect(
        find.text('اختر غرفة هدفًا أولًا لتفعيل معاينة الدمج'),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('room-merge-button-v51')),
      );
      await tester.pump();
      expect(emissions, isEmpty);
      expect(
        find.byKey(const ValueKey<String>('room-merge-sheet-body-v51')),
        findsNothing,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('room-merge-target-v51-bed')),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('room-merge-button-v51')),
      );
      await tester.pumpAndSettle();
      expect(find.text('يُضاف إلى النوم: رياضة ٦:٠٠ · مفعّل'), findsOneWidget);
      expect(find.text('يُضاف إلى النوم: قراءة ٢٢:٠٠ · معطّل'), findsOneWidget);
      expect(
        find.text('يُفعَّل في النوم: صباحًا ٧:٠٠: معطّل ← مفعّل'),
        findsOneWidget,
      );
      expect(find.text('يبقى ٢ موعدًا دون تغيير'), findsOneWidget);
      expect(emissions, isEmpty); // nothing applied before confirm

      await tester.tap(
        find.byKey(const ValueKey<String>('room-merge-confirm-v51')),
      );
      await tester.pumpAndSettle();
      expect(emissions, hasLength(1));
      final SukoonRoomScheduleV49 bed = current.firstWhere(
        (SukoonRoomScheduleV49 r) => r.id == 'bed',
      );
      expect(bed.schedule, hasLength(5));
      final Map<String, bool> enabled = <String, bool>{
        for (final SukoonScheduleSlotV49 s in bed.schedule) s.label: s.enabled,
      };
      expect(enabled['صباحًا'], isTrue);
      expect(enabled['مساءً'], isTrue); // merge never disables
      expect(enabled['نوم'], isTrue); // merge never deletes
      expect(enabled['رياضة'], isTrue);
      expect(enabled['قراءة'], isFalse);
      // Source room untouched; bed now covers living: merge disabled.
      final SukoonRoomScheduleV49 living = current.firstWhere(
        (SukoonRoomScheduleV49 r) => r.id == 'living',
      );
      expect(living.schedule, hasLength(4));
      expect(find.textContaining('يغطي جدول'), findsOneWidget);
    });

    testWidgets('cancel discards; covered target disabled explicitly', (
      WidgetTester tester,
    ) async {
      _big(tester);
      List<SukoonRoomScheduleV49> current = _rooms();
      int emissions = 0;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRoomScheduleMergeV51(
                rooms: current,
                onChanged: (List<SukoonRoomScheduleV49> next) {
                  emissions++;
                  setState(() => current = next);
                },
              );
            },
          ),
        ),
      );

      // Kitchen already covers living: explicit no-op disabled.
      await tester.tap(
        find.byKey(const ValueKey<String>('room-merge-target-v51-kitchen')),
      );
      await tester.pump();
      expect(find.textContaining('الدمج غير لازم'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('room-merge-button-v51')),
      );
      await tester.pump();
      expect(
        find.byKey(const ValueKey<String>('room-merge-sheet-body-v51')),
        findsNothing,
      );

      // Bed differs: open preview, cancel, nothing changes.
      await tester.tap(
        find.byKey(const ValueKey<String>('room-merge-target-v51-bed')),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('room-merge-button-v51')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('room-merge-cancel-v51')),
      );
      await tester.pumpAndSettle();
      expect(emissions, 0);
      final SukoonRoomScheduleV49 bed = current.firstWhere(
        (SukoonRoomScheduleV49 r) => r.id == 'bed',
      );
      expect(bed.schedule, hasLength(3));
      expect(bed.schedule[0].enabled, isFalse);
    });
  });

  group('SukoonUndoSwipePreview4V51 widget', () {
    List<SukoonUndoEntryV49> entries() => const <SukoonUndoEntryV49>[
      SukoonUndoEntryV49(label: 'إنشاء ملف'),
      SukoonUndoEntryV49(label: 'نقل مجلد'),
      SukoonUndoEntryV49(label: 'حذف ٣ ملفات'),
      SukoonUndoEntryV49(label: 'إعادة تسمية'),
      SukoonUndoEntryV49(label: 'ضغط أرشيف'),
    ];

    test('thresholds are 64 / 128 / 192 / 256', () {
      expect(SukoonUndoSwipePreview4V51.commitThreshold, 64);
      expect(SukoonUndoSwipePreview4V51.twoStepThreshold, 128);
      expect(SukoonUndoSwipePreview4V51.threeStepThreshold, 192);
      expect(SukoonUndoSwipePreview4V51.fourStepThreshold, 256);
    });

    testWidgets('preview ١ then ٢ then ٣ then ٤; release commits four', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview4V51(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
        ),
      );
      // Mini history shows the last four entries.
      expect(
        find.byKey(const ValueKey<String>('undo-swipe4-row-v51-3')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('undo-swipe4-row-v51-4')),
        findsNothing,
      );

      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview4-v51')),
      );
      // RTL: toward reading end = leftward = undo.
      final TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-80, 0)); // past ٦٤
      await tester.pump();
      expect(find.text('سيتراجع عن: ضغط أرشيف'), findsOneWidget);
      await gesture.moveBy(const Offset(-70, 0)); // total ١٥٠ > ١٢٨
      await tester.pump();
      expect(
        find.text('سيتراجع عن خطوتين: ضغط أرشيف ثم إعادة تسمية'),
        findsOneWidget,
      );
      await gesture.moveBy(const Offset(-70, 0)); // total ٢٢٠ > ١٩٢
      await tester.pump();
      expect(
        find.text(
          'سيتراجع عن ثلاث خطوات: ضغط أرشيف ثم إعادة تسمية ثم حذف ٣ ملفات',
        ),
        findsOneWidget,
      );
      await gesture.moveBy(const Offset(-70, 0)); // total ٢٩٠ > ٢٥٦
      await tester.pump();
      expect(
        find.text(
          'سيتراجع عن أربع خطوات: ضغط أرشيف ثم إعادة تسمية ثم '
          'حذف ٣ ملفات ثم نقل مجلد',
        ),
        findsOneWidget,
      );
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[4]);
    });

    testWidgets('below threshold cancels; three-step release commits ٣', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview4V51(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview4-v51')),
      );

      TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-64, 0)); // exactly at threshold
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(undoSteps, isEmpty); // at ٦٤ cancels, past ٦٤ commits

      gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-220, 0)); // past ١٩٢, below ٢٥٦
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[3]);
    });

    testWidgets('redo previews four; capped by available', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> redoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview4V51(
            entries: const <SukoonUndoEntryV49>[
              SukoonUndoEntryV49(label: 'إنشاء ملف', undone: true),
              SukoonUndoEntryV49(label: 'نقل مجلد', undone: true),
              SukoonUndoEntryV49(label: 'حذف ٣ ملفات', undone: true),
              SukoonUndoEntryV49(label: 'إعادة تسمية', undone: true),
            ],
            onUndoSteps: (_) {},
            onRedoSteps: redoSteps.add,
          ),
        ),
      );
      Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview4-v51')),
      );
      // RTL: toward reading start = rightward = redo.
      TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(290, 0)); // past ٢٥٦
      await tester.pump();
      expect(
        find.text(
          'سيعيد أربع خطوات: إعادة تسمية ثم حذف ٣ ملفات ثم '
          'نقل مجلد ثم إنشاء ملف',
        ),
        findsOneWidget,
      );
      await gesture.up();
      await tester.pump();
      expect(redoSteps, <int>[4]);

      // Capped: only two undone entries exist.
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview4V51(
            entries: const <SukoonUndoEntryV49>[
              SukoonUndoEntryV49(label: 'إنشاء ملف', undone: true),
              SukoonUndoEntryV49(label: 'نقل مجلد', undone: true),
            ],
            onUndoSteps: (_) {},
            onRedoSteps: redoSteps.add,
          ),
        ),
      );
      center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview4-v51')),
      );
      gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(290, 0));
      await tester.pump();
      expect(find.text('سيعيد خطوتين: نقل مجلد ثم إنشاء ملف'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(redoSteps, <int>[4, 2]);
    });

    testWidgets('LTR: rightward undoes four; buttons commit one', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      final List<int> redoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview4V51(
            entries: const <SukoonUndoEntryV49>[
              SukoonUndoEntryV49(label: 'إنشاء ملف', undone: true),
              SukoonUndoEntryV49(label: 'نقل مجلد'),
              SukoonUndoEntryV49(label: 'حذف ٣ ملفات'),
              SukoonUndoEntryV49(label: 'إعادة تسمية'),
              SukoonUndoEntryV49(label: 'ضغط أرشيف'),
            ],
            onUndoSteps: undoSteps.add,
            onRedoSteps: redoSteps.add,
          ),
          rtl: false,
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview4-v51')),
      );
      final TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(290, 0));
      await tester.pump();
      expect(
        find.text(
          'سيتراجع عن أربع خطوات: ضغط أرشيف ثم إعادة تسمية ثم '
          'حذف ٣ ملفات ثم نقل مجلد',
        ),
        findsOneWidget,
      );
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[4]);

      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe4-undo-v51')),
      );
      await tester.pump();
      expect(undoSteps, <int>[4, 1]);
      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe4-redo-v51')),
      );
      await tester.pump();
      expect(redoSteps, <int>[1]);
    });
  });

  group('SukoonControlAuditV51', () {
    test('version stamp and audit clears the identity gate', () {
      expect(sukoonControlsV51Version, '51.0.0');
      expect(SukoonControlAuditV51.controlNames, hasLength(4));
      expect(SukoonControlAuditV51.check().passed, isTrue);
      expect(
        SukoonControlAuditV51.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isTrue,
      );
      expect(
        SukoonControlAuditV51.passes(
          accentCount: 1,
          glow: true,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isFalse,
      );
      expect(
        SukoonControlAuditV51.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 40,
        ),
        isFalse,
      );
    });
  });
}
