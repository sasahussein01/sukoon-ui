import 'package:flutter_test/flutter_test.dart';
// Public export on purpose: the sheet opens through the fork's
// showModalBottomSheet, which needs the fork MaterialApp's
// localizations — exactly how the demo screens host these controls.
import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v49 controls gen 10 — pure next-scene (strictly-after,
// tomorrow wrap, exact wrap interpolation), deterministic export
// (csv/markdown/text, shares sum ١٠٠٠٠), curve drag + live island,
// range non-crossing RTL + sheet export/cancel/confirm, room copy
// callback + chip toggle isolation, undo preview ١ vs ٢ steps,
// commit counts, below-threshold cancel, redo, and audit.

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

/// نوم ٠/١٨°، صباح ٧/٢٢°، عمل ١٤/٢٤°، سهرة ٢١/٢٦°.
List<SukoonScenePointV49> _points() => const <SukoonScenePointV49>[
  SukoonScenePointV49(label: 'نوم', hour: 0, temp: 18),
  SukoonScenePointV49(label: 'صباح', hour: 7, temp: 22),
  SukoonScenePointV49(label: 'عمل', hour: 14, temp: 24),
  SukoonScenePointV49(label: 'سهرة', hour: 21, temp: 26),
];

List<SukoonPeriodDataV49> _periods() => const <SukoonPeriodDataV49>[
  SukoonPeriodDataV49(label: 'الحالية', values: <double>[10, 20, 50, 80, 90]),
  SukoonPeriodDataV49(label: 'السابقة', values: <double>[30, 40]),
  SukoonPeriodDataV49(label: 'قبلها', values: <double>[60]),
  SukoonPeriodDataV49(label: 'الأقدم', values: <double>[]),
];

void main() {
  group('sukoonNextSceneV49 pure', () {
    test('next strictly after, exact interpolation', () {
      final SukoonNextScenePreviewV49 p = sukoonNextSceneV49(_points(), 10.5);
      expect(p.point.label, 'عمل');
      expect(p.minutesUntil, 210);
      expect(p.isTomorrow, isFalse);
      expect(p.currentTemp, 23.0); // midway ٢٢ -> ٢٤
    });

    test('exactly on a point moves to the following scene', () {
      final SukoonNextScenePreviewV49 p = sukoonNextSceneV49(_points(), 14);
      expect(p.point.label, 'سهرة');
      expect(p.minutesUntil, 420);
      expect(p.currentTemp, 24.0);
    });

    test('after last point wraps to tomorrow first, wrap interpolation', () {
      final SukoonNextScenePreviewV49 p = sukoonNextSceneV49(_points(), 22);
      expect(p.point.label, 'نوم');
      expect(p.isTomorrow, isTrue);
      expect(p.minutesUntil, 120);
      // Segment ٢١/٢٦ -> ٢٤/١٨ at ٢٢: 26 - 8/3.
      expect(p.currentTemp, closeTo(26 - 8 / 3, 1e-9));
      final SukoonNextScenePreviewV49 q = sukoonNextSceneV49(_points(), 23.5);
      expect(q.minutesUntil, 30);
      expect(q.currentTemp, closeTo(26 - 8 * 2.5 / 3, 1e-9));
    });

    test('before first point interpolates from last point yesterday', () {
      const List<SukoonScenePointV49> pts = <SukoonScenePointV49>[
        SukoonScenePointV49(label: 'صباح', hour: 7, temp: 22),
        SukoonScenePointV49(label: 'سهرة', hour: 21, temp: 26),
      ];
      final SukoonNextScenePreviewV49 p = sukoonNextSceneV49(pts, 3);
      expect(p.point.label, 'صباح');
      expect(p.isTomorrow, isFalse);
      expect(p.minutesUntil, 240);
      // Segment -٣/٢٦ -> ٧/٢٢ at ٣: t=0.6, 26 - 4*0.6 = 23.6.
      expect(p.currentTemp, closeTo(23.6, 1e-9));
    });

    test('unsorted input, single point, empty throws', () {
      final List<SukoonScenePointV49> shuffled = _points().reversed.toList();
      expect(sukoonNextSceneV49(shuffled, 10.5).point.label, 'عمل');
      const List<SukoonScenePointV49> one = <SukoonScenePointV49>[
        SukoonScenePointV49(label: 'نوم', hour: 23, temp: 19),
      ];
      final SukoonNextScenePreviewV49 p = sukoonNextSceneV49(one, 23.5);
      expect(p.isTomorrow, isTrue);
      expect(p.minutesUntil, 1410);
      expect(p.currentTemp, 19);
      expect(
        () => sukoonNextSceneV49(const <SukoonScenePointV49>[], 1),
        throwsArgumentError,
      );
    });
  });

  group('sukoonCompareExportV49 pure', () {
    test('csv: English headers, range line, shares sum 10000', () {
      final String csv = sukoonCompareExportV49(
        values: const RangeValues(20, 80),
        periods: _periods(),
        format: SukoonCompareExportFormatV49.csv,
        unitLabel: 'درجة',
      );
      final List<String> lines = csv.split('\n');
      expect(lines[0], 'range_start,range_end,unit');
      expect(lines[1], '20,80,درجة');
      expect(lines[2], 'period,count,share_bp,share_percent');
      expect(lines[3], 'الحالية,3,5000,50.00');
      expect(lines[4], 'السابقة,2,3333,33.33');
      expect(lines[5], 'قبلها,1,1667,16.67');
      expect(lines[6], 'الأقدم,0,0,0.00');
      expect(lines[7], 'total,6,10000,100.00');
      int sum = 0;
      for (int i = 3; i <= 6; i++) {
        sum += int.parse(lines[i].split(',')[2]);
      }
      expect(sum, 10000);
    });

    test('markdown and text carry range, counts, exact shares', () {
      final String md = sukoonCompareExportV49(
        values: const RangeValues(20, 80),
        periods: _periods(),
        format: SukoonCompareExportFormatV49.markdown,
        unitLabel: 'درجة',
      );
      expect(md, contains('النطاق: ٢٠ – ٨٠ درجة'));
      expect(md, contains('| الفترة | داخل النطاق |'));
      expect(md, contains('| الحالية | ٣ | ٥٠٠٠ | ٥٠٫٠٠٪ |'));
      expect(md, contains('| المجموع | ٦ | ١٠٠٠٠ | ١٠٠٫٠٠٪ |'));

      final String text = sukoonCompareExportV49(
        values: const RangeValues(20, 80),
        periods: _periods(),
        format: SukoonCompareExportFormatV49.text,
        unitLabel: 'درجة',
      );
      expect(text, contains('النطاق: ٢٠ – ٨٠ درجة'));
      expect(text, contains('الحالية: داخل النطاق ٣، الحصة ٥٠٠٠ نقطة أساس'));
      expect(text, contains('المجموع: ٦، ١٠٠٠٠ نقطة أساس (١٠٠٫٠٠٪)'));
    });

    test('largest remainder tie, zero total, deterministic', () {
      const List<SukoonPeriodDataV49> tied = <SukoonPeriodDataV49>[
        SukoonPeriodDataV49(label: 'أ', values: <double>[1]),
        SukoonPeriodDataV49(label: 'ب', values: <double>[1]),
        SukoonPeriodDataV49(label: 'ج', values: <double>[1]),
      ];
      String run() => sukoonCompareExportV49(
        values: const RangeValues(0, 10),
        periods: tied,
        format: SukoonCompareExportFormatV49.csv,
      );
      expect(run(), run());
      expect(run(), contains('أ,1,3334,33.34'));
      expect(run(), contains('ب,1,3333,33.33'));
      expect(run(), contains('total,3,10000,100.00'));

      final String zero = sukoonCompareExportV49(
        values: const RangeValues(200, 300),
        periods: _periods(),
        format: SukoonCompareExportFormatV49.csv,
      );
      expect(zero, contains('total,0,0,0.00'));
    });
  });

  group('SukoonNextSceneCurveV49 widget', () {
    testWidgets('island names next scene live; vertical drag updates it', (
      WidgetTester tester,
    ) async {
      _big(tester);
      List<SukoonScenePointV49> points = _points();
      int? transition;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonNextSceneCurveV49(
                points: points,
                onChanged: (List<SukoonScenePointV49> next) =>
                    setState(() => points = next),
                transitionMinutes: 15,
                onTransitionChanged: (int m) => transition = m,
                currentHour: 10.5,
              );
            },
          ),
        ),
      );

      expect(find.text('المشهد التالي: عمل — ١٤:٠٠ · ٢٤٫٠°'), findsOneWidget);
      expect(find.text('بعد ٢١٠ دقيقة · الآن ٢٣٫٠°'), findsOneWidget);

      // Island is ٩٢٪ of the inner width (350 - 32 padding).
      final Size island = tester.getSize(
        find.byKey(const ValueKey<String>('next-scene-island-v49')),
      );
      final Size curve = tester.getSize(
        find.byKey(const ValueKey<String>('next-scene-curve-v49')),
      );
      expect(island.width / (curve.width - 32), closeTo(0.92, 0.01));

      // Vertical drag up on صباح (hour ٧, RTL x from the right).
      final Rect strip = tester.getRect(
        find.byKey(const ValueKey<String>('next-scene-strip-v49')),
      );
      final Offset sabah = Offset(
        strip.right - (7 / 24) * strip.width,
        strip.center.dy,
      );
      final TestGesture gesture = await tester.startGesture(sabah);
      await gesture.moveBy(const Offset(0, -30));
      await tester.pump();
      await gesture.moveBy(const Offset(0, -30));
      await tester.pump();
      await gesture.up();
      await tester.pump();

      final SukoonScenePointV49 edited = points.firstWhere(
        (SukoonScenePointV49 p) => p.label == 'صباح',
      );
      expect(edited.temp, greaterThan(22));
      expect(edited.temp * 2, (edited.temp * 2).roundToDouble()); // snap ٠٫٥
      // Island current temp moved with the edit (interp صباح->عمل).
      expect(find.textContaining('الآن ٢٣٫٠°'), findsNothing);

      await tester.tap(
        find.byKey(const ValueKey<String>('next-scene-transition-30-v49')),
      );
      await tester.pump();
      expect(transition, 30);
    });

    testWidgets('horizontal drag never crosses neighbours; tomorrow text', (
      WidgetTester tester,
    ) async {
      _big(tester);
      List<SukoonScenePointV49> points = _points();
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonNextSceneCurveV49(
                points: points,
                onChanged: (List<SukoonScenePointV49> next) =>
                    setState(() => points = next),
                transitionMinutes: 0,
                onTransitionChanged: (_) {},
                currentHour: 22,
              );
            },
          ),
        ),
      );
      expect(find.text('المشهد التالي: نوم — ٠:٠٠ · ١٨٫٠°'), findsOneWidget);
      expect(find.textContaining('غدًا بعد ١٢٠ دقيقة'), findsOneWidget);

      // Drag عمل far left (later in RTL): stops before سهرة (٢١).
      final Rect strip = tester.getRect(
        find.byKey(const ValueKey<String>('next-scene-strip-v49')),
      );
      final Offset amal = Offset(
        strip.right - (14 / 24) * strip.width,
        strip.center.dy,
      );
      final TestGesture gesture = await tester.startGesture(amal);
      await gesture.moveBy(const Offset(-60, 0));
      await tester.pump();
      await gesture.moveBy(const Offset(-160, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();

      final SukoonScenePointV49 edited = points.firstWhere(
        (SukoonScenePointV49 p) => p.label == 'عمل',
      );
      expect(edited.hour, 20.5);
      expect(points.map((SukoonScenePointV49 p) => p.label).toList(), <String>[
        'نوم',
        'صباح',
        'عمل',
        'سهرة',
      ]);
    });
  });

  group('SukoonRangeCompareExportV49 widget', () {
    testWidgets('seeds never cross in RTL', (WidgetTester tester) async {
      _big(tester);
      RangeValues values = const RangeValues(40, 60);
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRangeCompareExportV49(
                values: values,
                periods: _periods(),
                onChanged: (RangeValues next) => setState(() => values = next),
                min: 0,
                max: 100,
              );
            },
          ),
        ),
      );
      final Rect track = tester.getRect(
        find.byKey(const ValueKey<String>('range-compare-track-v49')),
      );
      // Start seed in RTL sits at fraction ٠٫٤ from the right.
      final Offset startSeed = Offset(
        track.right - 0.4 * track.width,
        track.center.dy,
      );
      final TestGesture gesture = await tester.startGesture(startSeed);
      await gesture.moveBy(const Offset(-120, 0));
      await tester.pump();
      await gesture.moveBy(const Offset(-160, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();

      expect(values.end, 60); // stationary twin never dragged
      expect(values.start, lessThan(values.end));
      expect(values.start, 59); // one step of daylight
    });

    testWidgets('sheet export shows content + onExport; cancel discards', (
      WidgetTester tester,
    ) async {
      _big(tester);
      RangeValues values = const RangeValues(20, 80);
      final List<RangeValues> emitted = <RangeValues>[];
      final List<(SukoonCompareExportFormatV49, String)> exports =
          <(SukoonCompareExportFormatV49, String)>[];
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRangeCompareExportV49(
                values: values,
                periods: _periods(),
                onChanged: (RangeValues next) {
                  emitted.add(next);
                  setState(() => values = next);
                },
                min: 0,
                max: 100,
                unitLabel: 'درجة',
                onExport: (SukoonCompareExportFormatV49 f, String c) =>
                    exports.add((f, c)),
              );
            },
          ),
        ),
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v49')),
      );
      await tester.pumpAndSettle();
      expect(find.text('١٠٠٫٠٠٪'), findsOneWidget); // total share

      await tester.tap(
        find.byKey(const ValueKey<String>('range-export-csv-v49')),
      );
      await tester.pump();
      expect(exports, hasLength(1));
      expect(exports.single.$1, SukoonCompareExportFormatV49.csv);
      expect(exports.single.$2, contains('period,count,share_bp'));
      final SelectableText shown = tester.widget<SelectableText>(
        find.byKey(const ValueKey<String>('range-export-content-v49')),
      );
      expect(shown.data, exports.single.$2);

      await tester.tap(
        find.byKey(const ValueKey<String>('range-export-text-v49')),
      );
      await tester.pump();
      expect(exports, hasLength(2));
      expect(exports.last.$1, SukoonCompareExportFormatV49.text);
      expect(exports.last.$2, contains('المجموع: ٦، ١٠٠٠٠'));

      // Move the draft (tap far left = end seed in RTL), then cancel.
      final Rect sheetTrack = tester.getRect(
        find.byKey(const ValueKey<String>('range-compare-sheet-track-v49')),
      );
      await tester.tapAt(Offset(sheetTrack.left + 4, sheetTrack.center.dy));
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-compare-sheet-cancel-v49')),
      );
      await tester.pumpAndSettle();
      expect(emitted, isEmpty);
      expect(values, const RangeValues(20, 80));
    });

    testWidgets('sheet confirm applies the draft', (WidgetTester tester) async {
      _big(tester);
      RangeValues values = const RangeValues(20, 80);
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRangeCompareExportV49(
                values: values,
                periods: _periods(),
                onChanged: (RangeValues next) => setState(() => values = next),
                min: 0,
                max: 100,
              );
            },
          ),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v49')),
      );
      await tester.pumpAndSettle();
      final Rect sheetTrack = tester.getRect(
        find.byKey(const ValueKey<String>('range-compare-sheet-track-v49')),
      );
      await tester.tapAt(Offset(sheetTrack.left + 4, sheetTrack.center.dy));
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-compare-sheet-confirm-v49')),
      );
      await tester.pumpAndSettle();
      expect(values.start, 20);
      expect(values.end, greaterThan(90));
    });
  });

  group('SukoonRoomScheduleCopyV49 widget', () {
    List<SukoonRoomScheduleV49> rooms() => const <SukoonRoomScheduleV49>[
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
        ],
      ),
      SukoonRoomScheduleV49(
        id: 'bed',
        name: 'النوم',
        light: 0.4,
        warmth: 0.8,
        schedule: <SukoonScheduleSlotV49>[
          SukoonScheduleSlotV49(label: 'نوم', hour: 22, minute: 0),
        ],
      ),
      SukoonRoomScheduleV49(
        id: 'kitchen',
        name: 'المطبخ',
        light: 0.9,
        warmth: 0.3,
        schedule: <SukoonScheduleSlotV49>[],
      ),
    ];

    testWidgets('chip toggle isolation, copy callback, disabled first', (
      WidgetTester tester,
    ) async {
      _big(tester);
      List<SukoonRoomScheduleV49> current = rooms();
      String selected = 'living';
      final List<SukoonRoomScheduleV49> changed = <SukoonRoomScheduleV49>[];
      final List<(String, String)> copies = <(String, String)>[];
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRoomScheduleCopyV49(
                rooms: current,
                selectedId: selected,
                onSelect: (String id) => setState(() => selected = id),
                onRoomChanged: (SukoonRoomScheduleV49 room) {
                  changed.add(room);
                  setState(() {
                    current = <SukoonRoomScheduleV49>[
                      for (final SukoonRoomScheduleV49 r in current)
                        r.id == room.id ? room : r,
                    ];
                  });
                },
                onCopySchedule: (String source, String target) {
                  copies.add((source, target));
                  setState(() {
                    final SukoonRoomScheduleV49 src = current.firstWhere(
                      (SukoonRoomScheduleV49 r) => r.id == source,
                    );
                    current = <SukoonRoomScheduleV49>[
                      for (final SukoonRoomScheduleV49 r in current)
                        r.id == target ? r.copyWith(schedule: src.schedule) : r,
                    ];
                  });
                },
              );
            },
          ),
        ),
      );

      expect(find.textContaining('الجداول المفعّلة: ٢ من ٣'), findsOneWidget);

      // Copy disabled until a target is chosen.
      await tester.tap(
        find.byKey(const ValueKey<String>('room-copy-button-v49')),
      );
      await tester.pump();
      expect(copies, isEmpty);
      expect(
        find.byKey(const ValueKey<String>('room-copy-hint-v49')),
        findsOneWidget,
      );

      // Toggle living's first chip off; bed's slot untouched.
      await tester.tap(
        find.byKey(const ValueKey<String>('room-schedule-chip-v49-living-0')),
      );
      await tester.pump();
      expect(changed, hasLength(1));
      expect(changed.single.id, 'living');
      expect(changed.single.schedule[0].enabled, isFalse);
      expect(
        current
            .firstWhere((SukoonRoomScheduleV49 r) => r.id == 'bed')
            .schedule[0]
            .enabled,
        isTrue,
      );
      expect(find.textContaining('الجداول المفعّلة: ١ من ٣'), findsOneWidget);

      // Choose kitchen as target and copy living's schedule there.
      await tester.tap(
        find.byKey(const ValueKey<String>('room-copy-target-v49-kitchen')),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('room-copy-button-v49')),
      );
      await tester.pump();
      expect(copies, <(String, String)>[('living', 'kitchen')]);
      expect(
        current
            .firstWhere((SukoonRoomScheduleV49 r) => r.id == 'kitchen')
            .schedule,
        hasLength(2),
      );

      // Selecting bed shows its own chips only.
      await tester.tap(
        find.byKey(const ValueKey<String>('room-schedule-cell-v49-bed')),
      );
      await tester.pump();
      expect(selected, 'bed');
      expect(
        find.byKey(const ValueKey<String>('room-schedule-chip-v49-bed-0')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('room-schedule-chip-v49-living-0')),
        findsNothing,
      );
    });

    testWidgets('drag light in selected room; single room no target', (
      WidgetTester tester,
    ) async {
      _big(tester);
      List<SukoonRoomScheduleV49> current = rooms();
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRoomScheduleCopyV49(
                rooms: current,
                selectedId: 'living',
                onSelect: (_) {},
                onRoomChanged: (SukoonRoomScheduleV49 room) {
                  setState(() {
                    current = <SukoonRoomScheduleV49>[
                      for (final SukoonRoomScheduleV49 r in current)
                        r.id == room.id ? room : r,
                    ];
                  });
                },
                onCopySchedule: (_, _) {},
              );
            },
          ),
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('room-schedule-cell-v49-living')),
      );
      final TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(0, -30));
      await tester.pump();
      await gesture.moveBy(const Offset(0, -30));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      final SukoonRoomScheduleV49 living = current.firstWhere(
        (SukoonRoomScheduleV49 r) => r.id == 'living',
      );
      expect(living.light, greaterThan(0.8));
      expect(living.light, lessThanOrEqualTo(1));

      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleCopyV49(
            rooms: rooms().sublist(0, 1),
            selectedId: 'living',
            onSelect: (_) {},
            onRoomChanged: (_) {},
            onCopySchedule: (_, _) {},
          ),
        ),
      );
      expect(find.text('لا غرفة أخرى لنسخ الجدول إليها'), findsOneWidget);
    });
  });

  group('SukoonUndoSwipePreview2V49 widget', () {
    List<SukoonUndoEntryV49> entries() => const <SukoonUndoEntryV49>[
      SukoonUndoEntryV49(label: 'إنشاء ملف'),
      SukoonUndoEntryV49(label: 'نقل مجلد'),
      SukoonUndoEntryV49(label: 'حذف ٣ ملفات'),
    ];

    testWidgets('preview ١ then ٢ steps; release commits two via steps', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      int undoCount = 0;
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview2V49(
            entries: entries(),
            onUndo: () => undoCount++,
            onRedo: () {},
            onUndoSteps: undoSteps.add,
          ),
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview2-v49')),
      );
      // RTL: toward reading end = leftward = undo.
      final TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-80, 0));
      await tester.pump();
      expect(find.text('سيتراجع عن: حذف ٣ ملفات'), findsOneWidget);
      await gesture.moveBy(const Offset(-70, 0)); // total ١٥٠ > ١٢٨
      await tester.pump();
      expect(
        find.text('سيتراجع عن خطوتين: حذف ٣ ملفات ثم نقل مجلد'),
        findsOneWidget,
      );
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[2]);
      expect(undoCount, 0);
    });

    testWidgets('one-step commit counts onUndo; below threshold cancels', (
      WidgetTester tester,
    ) async {
      _big(tester);
      int undoCount = 0;
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview2V49(
            entries: entries(),
            onUndo: () => undoCount++,
            onRedo: () {},
          ),
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview2-v49')),
      );

      TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-40, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(undoCount, 0); // cancelled below ٦٤

      gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-80, 0));
      await tester.pump();
      expect(find.text('سيتراجع عن: حذف ٣ ملفات'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoCount, 1);

      // Two-step drag without onUndoSteps calls onUndo twice.
      gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-150, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(undoCount, 3);
    });

    testWidgets('redo opposite direction previews and commits two', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> redoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview2V49(
            entries: const <SukoonUndoEntryV49>[
              SukoonUndoEntryV49(label: 'إنشاء ملف'),
              SukoonUndoEntryV49(label: 'نقل مجلد', undone: true),
              SukoonUndoEntryV49(label: 'حذف ٣ ملفات', undone: true),
            ],
            onUndo: () {},
            onRedo: () {},
            onRedoSteps: redoSteps.add,
          ),
        ),
      );
      // Mini history strikes undone entries.
      final Text row = tester.widget<Text>(
        find.byKey(const ValueKey<String>('undo-swipe2-row-v49-0')),
      );
      expect(row.style?.decoration, TextDecoration.lineThrough);

      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview2-v49')),
      );
      // RTL: toward reading start = rightward = redo.
      final TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(80, 0));
      await tester.pump();
      expect(find.text('سيعيد: حذف ٣ ملفات'), findsOneWidget);
      await gesture.moveBy(const Offset(70, 0));
      await tester.pump();
      expect(
        find.text('سيعيد خطوتين: حذف ٣ ملفات ثم نقل مجلد'),
        findsOneWidget,
      );
      await gesture.up();
      await tester.pump();
      expect(redoSteps, <int>[2]);
    });

    testWidgets('only one available past ١٢٨ previews and commits one', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview2V49(
            entries: const <SukoonUndoEntryV49>[
              SukoonUndoEntryV49(label: 'إجراء وحيد'),
            ],
            onUndo: () {},
            onRedo: () {},
            onUndoSteps: undoSteps.add,
          ),
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview2-v49')),
      );
      final TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-160, 0));
      await tester.pump();
      expect(find.text('سيتراجع عن: إجراء وحيد'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[1]);
    });

    testWidgets('LTR: rightward undoes', (WidgetTester tester) async {
      _big(tester);
      int undoCount = 0;
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview2V49(
            entries: entries(),
            onUndo: () => undoCount++,
            onRedo: () {},
          ),
          rtl: false,
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview2-v49')),
      );
      final TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(80, 0));
      await tester.pump();
      expect(find.text('سيتراجع عن: حذف ٣ ملفات'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoCount, 1);
    });
  });

  group('SukoonControlAuditV49', () {
    test('version stamp and audit clears the identity gate', () {
      expect(sukoonControlsV49Version, '49.0.0');
      expect(SukoonControlAuditV49.controlNames, hasLength(4));
      expect(SukoonControlAuditV49.check().passed, isTrue);
      expect(
        SukoonControlAuditV49.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isTrue,
      );
      expect(
        SukoonControlAuditV49.passes(
          accentCount: 2,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isFalse,
      );
    });
  });
}
