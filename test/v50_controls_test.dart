import 'package:flutter_test/flutter_test.dart';
// Public export on purpose: the sheets open through the fork's
// showModalBottomSheet, which needs the fork MaterialApp's
// localizations — exactly how the demo screens host these controls.
import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v50 controls gen 11 — pure live transition (mid-window,
// outside, midnight wrap, boundary), named export file (filename /
// MIME / shares sum), schedule diff (only differing slots), curve
// island live text + progress + drag, range sheet export adapter +
// filename, copy diff preview confirm/cancel + explicit disabled,
// undo swipe ١/٢/٣ stages + cancel + redo + cap, and audit.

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
    ],
  ),
  SukoonRoomScheduleV49(
    id: 'kitchen',
    name: 'المطبخ',
    light: 0.9,
    warmth: 0.3,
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
];

void main() {
  group('sukoonSceneTransitionV50 pure', () {
    test('mid-transition: progress and interpolated temperature', () {
      final SukoonSceneTransitionV50 t = sukoonSceneTransitionV50(
        _points(),
        13.75,
      );
      expect(t.current.label, 'صباح');
      expect(t.next.label, 'عمل');
      expect(t.minutesToNext, 15);
      expect(t.transitioning, isTrue);
      expect(t.progress, 0.5);
      expect(t.currentTemp, 23.0); // midway ٢٢ -> ٢٤
      expect(t.nextIsTomorrow, isFalse);
    });

    test('outside the window: holds current temperature, progress 0', () {
      final SukoonSceneTransitionV50 t = sukoonSceneTransitionV50(
        _points(),
        10.5,
      );
      expect(t.current.label, 'صباح');
      expect(t.next.label, 'عمل');
      expect(t.minutesToNext, 210);
      expect(t.transitioning, isFalse);
      expect(t.progress, 0);
      expect(t.currentTemp, 22.0);
    });

    test('wrap past midnight: tomorrow first, ramp into it', () {
      final SukoonSceneTransitionV50 t = sukoonSceneTransitionV50(
        _points(),
        23.75,
      );
      expect(t.current.label, 'سهرة');
      expect(t.next.label, 'نوم');
      expect(t.nextIsTomorrow, isTrue);
      expect(t.minutesToNext, 15);
      expect(t.transitioning, isTrue);
      expect(t.progress, 0.5);
      expect(t.currentTemp, 22.0); // midway ٢٦ -> ١٨

      final SukoonSceneTransitionV50 early = sukoonSceneTransitionV50(
        _points(),
        22,
      );
      expect(early.current.label, 'سهرة');
      expect(early.next.label, 'نوم');
      expect(early.minutesToNext, 120);
      expect(early.transitioning, isFalse);
      expect(early.currentTemp, 26.0);
    });

    test('before first point current wraps to last; boundary inclusive', () {
      const List<SukoonScenePointV49> pts = <SukoonScenePointV49>[
        SukoonScenePointV49(label: 'صباح', hour: 7, temp: 22),
        SukoonScenePointV49(label: 'سهرة', hour: 21, temp: 26),
      ];
      final SukoonSceneTransitionV50 t = sukoonSceneTransitionV50(pts, 3);
      expect(t.current.label, 'سهرة');
      expect(t.next.label, 'صباح');
      expect(t.minutesToNext, 240);
      expect(t.transitioning, isFalse);
      expect(t.currentTemp, 26.0);

      // Exactly window-length away: transitioning at progress ٠.
      final SukoonSceneTransitionV50 edge = sukoonSceneTransitionV50(
        _points(),
        13.5,
      );
      expect(edge.minutesToNext, 30);
      expect(edge.transitioning, isTrue);
      expect(edge.progress, 0);
      expect(edge.currentTemp, 22.0);

      // Exactly on a point: it becomes current.
      final SukoonSceneTransitionV50 on = sukoonSceneTransitionV50(
        _points(),
        14,
      );
      expect(on.current.label, 'عمل');
      expect(on.next.label, 'سهرة');
      expect(on.currentTemp, 24.0);
    });

    test('zero window, custom window, single point, empty throws', () {
      final SukoonSceneTransitionV50 instant = sukoonSceneTransitionV50(
        _points(),
        13.75,
        transitionMinutes: 0,
      );
      expect(instant.transitioning, isFalse);
      expect(instant.progress, 0);
      expect(instant.currentTemp, 22.0);

      final SukoonSceneTransitionV50 wide = sukoonSceneTransitionV50(
        _points(),
        13,
        transitionMinutes: 60,
      );
      expect(wide.minutesToNext, 60);
      expect(wide.transitioning, isTrue);
      expect(wide.progress, 0);

      const List<SukoonScenePointV49> one = <SukoonScenePointV49>[
        SukoonScenePointV49(label: 'نوم', hour: 23, temp: 19),
      ];
      final SukoonSceneTransitionV50 single = sukoonSceneTransitionV50(one, 10);
      expect(single.current.label, 'نوم');
      expect(single.next.label, 'نوم');
      expect(single.currentTemp, 19);

      expect(
        sukoonSceneTransitionV50(_points().reversed.toList(), 13.75).next.label,
        'عمل',
      );
      expect(
        () => sukoonSceneTransitionV50(const <SukoonScenePointV49>[], 1),
        throwsArgumentError,
      );
    });
  });

  group('sukoonCompareFileV50 pure', () {
    test('csv filename, mime, content, shares sum 10000', () {
      final SukoonExportFileV50 file = sukoonCompareFileV50(
        periods: _periods(),
        range: const RangeValues(20, 80),
        unit: 'درجة',
        format: SukoonCompareExportFormatV49.csv,
      );
      expect(file.filename, 'sukoon-compare.csv');
      expect(file.mimeType, 'text/csv');
      expect(
        file.content,
        sukoonCompareExportV49(
          values: const RangeValues(20, 80),
          periods: _periods(),
          format: SukoonCompareExportFormatV49.csv,
          unitLabel: 'درجة',
        ),
      );
      final List<String> lines = file.content.split('\n');
      int sum = 0;
      for (int i = 3; i <= 6; i++) {
        sum += int.parse(lines[i].split(',')[2]);
      }
      expect(sum, 10000);
      expect(lines[7], 'total,6,10000,100.00');
    });

    test('markdown and text extensions, mimes, custom base name', () {
      final SukoonExportFileV50 md = sukoonCompareFileV50(
        periods: _periods(),
        range: const RangeValues(20, 80),
        unit: 'درجة',
        format: SukoonCompareExportFormatV49.markdown,
      );
      expect(md.filename, 'sukoon-compare.md');
      expect(md.mimeType, 'text/markdown');
      expect(md.content, contains('| المجموع | ٦ | ١٠٠٠٠ | ١٠٠٫٠٠٪ |'));

      final SukoonExportFileV50 txt = sukoonCompareFileV50(
        periods: _periods(),
        range: const RangeValues(20, 80),
        unit: '',
        format: SukoonCompareExportFormatV49.text,
        baseName: 'تقرير-الأسبوع',
      );
      expect(txt.filename, 'تقرير-الأسبوع.txt');
      expect(txt.mimeType, 'text/plain');
      expect(txt.content, contains('المجموع: ٦، ١٠٠٠٠ نقطة أساس'));
    });
  });

  group('sukoonScheduleDiffV50 pure', () {
    test('only differing slots, with direction and time', () {
      final List<SukoonRoomScheduleV49> rooms = _rooms();
      final List<SukoonScheduleDiffV50> diff = sukoonScheduleDiffV50(
        rooms[1], // bed: صباحًا off, مساءً on
        rooms[0], // living: صباحًا on, مساءً off
      );
      expect(diff, hasLength(2));
      expect(diff[0].slotLabel, 'صباحًا');
      expect(diff[0].fromEnabled, isFalse);
      expect(diff[0].toEnabled, isTrue);
      expect(diff[0].timeLabel, '٧:٠٠');
      expect(diff[0].description, 'صباحًا ٧:٠٠: معطّل ← مفعّل');
      expect(diff[1].slotLabel, 'مساءً');
      expect(diff[1].fromEnabled, isTrue);
      expect(diff[1].toEnabled, isFalse);
    });

    test('identical schedules diff empty; added slot counts', () {
      final List<SukoonRoomScheduleV49> rooms = _rooms();
      expect(sukoonScheduleDiffV50(rooms[0], rooms[2]), isEmpty);
      expect(sukoonScheduleDiffV50(rooms[0], rooms[0]), isEmpty);

      const SukoonRoomScheduleV49 empty = SukoonRoomScheduleV49(
        id: 'empty',
        name: 'فارغة',
        light: 0.5,
        warmth: 0.5,
        schedule: <SukoonScheduleSlotV49>[],
      );
      // Only the enabled slot of living appears against empty.
      final List<SukoonScheduleDiffV50> diff = sukoonScheduleDiffV50(
        empty,
        rooms[0],
      );
      expect(diff, hasLength(1));
      expect(diff.single.slotLabel, 'صباحًا');
      expect(diff.single.fromEnabled, isFalse);
      expect(diff.single.toEnabled, isTrue);
      // And removing it reads the other way.
      final List<SukoonScheduleDiffV50> back = sukoonScheduleDiffV50(
        rooms[0],
        empty,
      );
      expect(back, hasLength(1));
      expect(back.single.fromEnabled, isTrue);
      expect(back.single.toEnabled, isFalse);
    });
  });

  group('SukoonLiveSceneIslandCurveV50 widget', () {
    testWidgets('island shows live transition with progress; drag edits', (
      WidgetTester tester,
    ) async {
      _big(tester);
      List<SukoonScenePointV49> points = _points();
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonLiveSceneIslandCurveV50(
                points: points,
                currentHour: 13.75,
                onChanged: (List<SukoonScenePointV49> next) =>
                    setState(() => points = next),
              );
            },
          ),
        ),
      );

      expect(find.text('الآن: صباح ← عمل · ٢٣٫٠°'), findsOneWidget);
      expect(find.text('١٥ دقيقة حتى عمل'), findsOneWidget);

      // Island is ٩٢٪ of the inner width (350 - 32 padding).
      final Size island = tester.getSize(
        find.byKey(const ValueKey<String>('live-scene-island-v50')),
      );
      final Size curve = tester.getSize(
        find.byKey(const ValueKey<String>('live-scene-curve-v50')),
      );
      expect(island.width / (curve.width - 32), closeTo(0.92, 0.01));

      final FractionallySizedBox bar = tester.widget<FractionallySizedBox>(
        find.descendant(
          of: find.byKey(const ValueKey<String>('live-scene-progress-v50')),
          matching: find.byType(FractionallySizedBox),
        ),
      );
      expect(bar.widthFactor, 0.5);

      // Vertical drag up on صباح (hour ٧, RTL x from the right).
      final Rect strip = tester.getRect(
        find.byKey(const ValueKey<String>('live-scene-strip-v50')),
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
    });

    testWidgets('not transitioning names next scene; hour never crosses', (
      WidgetTester tester,
    ) async {
      _big(tester);
      List<SukoonScenePointV49> points = _points();
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonLiveSceneIslandCurveV50(
                points: points,
                currentHour: 22,
                onChanged: (List<SukoonScenePointV49> next) =>
                    setState(() => points = next),
              );
            },
          ),
        ),
      );
      expect(find.text('المشهد التالي: نوم — ٠:٠٠ · ١٨٫٠°'), findsOneWidget);
      expect(find.text('غدًا بعد ١٢٠ دقيقة'), findsOneWidget);

      // Drag عمل far left (later in RTL): stops before سهرة (٢١).
      final Rect strip = tester.getRect(
        find.byKey(const ValueKey<String>('live-scene-strip-v50')),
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
    });
  });

  group('SukoonRangeCompareFileV50 widget', () {
    testWidgets('sheet export calls host adapter and shows filename', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<SukoonExportFileV50> files = <SukoonExportFileV50>[];
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareFileV50(
            periods: _periods(),
            min: 0,
            max: 100,
            unit: 'درجة',
            onExportFile: files.add,
          ),
        ),
      );
      // Default range is the middle three-fifths: ٢٠ – ٨٠.
      expect(find.text('٢٠ – ٨٠ درجة'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v50')),
      );
      await tester.pumpAndSettle();
      expect(find.text('١٠٠٫٠٠٪'), findsOneWidget); // total share

      await tester.tap(
        find.byKey(const ValueKey<String>('range-export-csv-v50')),
      );
      await tester.pump();
      expect(files, hasLength(1));
      expect(files.single.filename, 'sukoon-compare.csv');
      expect(files.single.mimeType, 'text/csv');
      expect(files.single.content, contains('period,count,share_bp'));
      // Sheet + surface both show the filename.
      expect(find.text('تم التصدير: sukoon-compare.csv'), findsNWidgets(2));
      final SelectableText shown = tester.widget<SelectableText>(
        find.byKey(const ValueKey<String>('range-export-content-v50')),
      );
      expect(shown.data, files.single.content);

      await tester.tap(
        find.byKey(const ValueKey<String>('range-export-markdown-v50')),
      );
      await tester.pump();
      expect(files, hasLength(2));
      expect(files.last.filename, 'sukoon-compare.md');
      expect(files.last.mimeType, 'text/markdown');
      expect(find.text('تم التصدير: sukoon-compare.md'), findsNWidgets(2));

      // Cancel: filename still shown on the surface after closing.
      await tester.tap(
        find.byKey(const ValueKey<String>('range-compare-sheet-cancel-v50')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-filename-v50')),
        findsOneWidget,
      );
      expect(find.text('تم التصدير: sukoon-compare.md'), findsOneWidget);
    });
  });

  group('SukoonRoomScheduleCopyDiffV50 widget', () {
    testWidgets('diff preview confirm applies; disabled without target', (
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
              return SukoonRoomScheduleCopyDiffV50(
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

      // Disabled explicitly until a target is chosen.
      expect(
        find.text('اختر غرفة هدفًا أولًا لتفعيل معاينة النسخ'),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('room-diff-copy-button-v50')),
      );
      await tester.pump();
      expect(emissions, isEmpty);
      expect(
        find.byKey(const ValueKey<String>('room-diff-sheet-body-v50')),
        findsNothing,
      );

      // Target bed: preview lists both changed slots, confirm applies.
      await tester.tap(
        find.byKey(const ValueKey<String>('room-diff-target-v50-bed')),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('room-diff-copy-button-v50')),
      );
      await tester.pumpAndSettle();
      expect(find.text('صباحًا ٧:٠٠: معطّل ← مفعّل'), findsOneWidget);
      expect(find.text('مساءً ١٩:٣٠: مفعّل ← معطّل'), findsOneWidget);
      expect(emissions, isEmpty); // nothing applied before confirm

      await tester.tap(
        find.byKey(const ValueKey<String>('room-diff-confirm-v50')),
      );
      await tester.pumpAndSettle();
      expect(emissions, hasLength(1));
      final SukoonRoomScheduleV49 bed = current.firstWhere(
        (SukoonRoomScheduleV49 r) => r.id == 'bed',
      );
      expect(bed.schedule[0].enabled, isTrue);
      expect(bed.schedule[1].enabled, isFalse);
      // Now identical to living: copy disabled with the no-diff reason.
      expect(find.textContaining('لا فروق بين جدولَي'), findsOneWidget);
    });

    testWidgets('cancel discards; identical target disabled explicitly', (
      WidgetTester tester,
    ) async {
      _big(tester);
      List<SukoonRoomScheduleV49> current = _rooms();
      int emissions = 0;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRoomScheduleCopyDiffV50(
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

      // Kitchen already matches living: explicit no-diff disabled.
      await tester.tap(
        find.byKey(const ValueKey<String>('room-diff-target-v50-kitchen')),
      );
      await tester.pump();
      expect(find.textContaining('لا فروق بين جدولَي'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('room-diff-copy-button-v50')),
      );
      await tester.pump();
      expect(
        find.byKey(const ValueKey<String>('room-diff-sheet-body-v50')),
        findsNothing,
      );

      // Bed differs: open preview, cancel, nothing changes.
      await tester.tap(
        find.byKey(const ValueKey<String>('room-diff-target-v50-bed')),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('room-diff-copy-button-v50')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('room-diff-cancel-v50')),
      );
      await tester.pumpAndSettle();
      expect(emissions, 0);
      final SukoonRoomScheduleV49 bed = current.firstWhere(
        (SukoonRoomScheduleV49 r) => r.id == 'bed',
      );
      expect(bed.schedule[0].enabled, isFalse);
      expect(bed.schedule[1].enabled, isTrue);
    });
  });

  group('SukoonUndoSwipePreview3V50 widget', () {
    List<SukoonUndoEntryV49> entries() => const <SukoonUndoEntryV49>[
      SukoonUndoEntryV49(label: 'إنشاء ملف'),
      SukoonUndoEntryV49(label: 'نقل مجلد'),
      SukoonUndoEntryV49(label: 'حذف ٣ ملفات'),
      SukoonUndoEntryV49(label: 'إعادة تسمية'),
    ];

    testWidgets('preview ١ then ٢ then ٣ steps; release commits three', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview3V50(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview3-v50')),
      );
      // RTL: toward reading end = leftward = undo.
      final TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-80, 0)); // past ٦٤
      await tester.pump();
      expect(find.text('سيتراجع عن: إعادة تسمية'), findsOneWidget);
      await gesture.moveBy(const Offset(-70, 0)); // total ١٥٠ > ١٢٨
      await tester.pump();
      expect(
        find.text('سيتراجع عن خطوتين: إعادة تسمية ثم حذف ٣ ملفات'),
        findsOneWidget,
      );
      await gesture.moveBy(const Offset(-70, 0)); // total ٢٢٠ > ١٩٢
      await tester.pump();
      expect(
        find.text(
          'سيتراجع عن ثلاث خطوات: إعادة تسمية ثم حذف ٣ ملفات ثم نقل مجلد',
        ),
        findsOneWidget,
      );
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[3]);
    });

    testWidgets('below threshold cancels; two-step release commits two', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview3V50(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview3-v50')),
      );

      TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-40, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(undoSteps, isEmpty); // cancelled below ٦٤

      gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-150, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[2]);
    });

    testWidgets('redo reverse previews three; capped by available', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> redoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview3V50(
            entries: const <SukoonUndoEntryV49>[
              SukoonUndoEntryV49(label: 'إنشاء ملف', undone: true),
              SukoonUndoEntryV49(label: 'نقل مجلد', undone: true),
            ],
            onUndoSteps: (_) {},
            onRedoSteps: redoSteps.add,
          ),
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview3-v50')),
      );
      // RTL: toward reading start = rightward = redo. Past ١٩٢ but
      // only two undone entries exist: preview caps at two.
      final TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(220, 0));
      await tester.pump();
      expect(find.text('سيعيد خطوتين: نقل مجلد ثم إنشاء ملف'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(redoSteps, <int>[2]);
    });

    testWidgets('LTR: rightward undoes three; buttons commit one', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview3V50(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
          rtl: false,
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview3-v50')),
      );
      final TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(220, 0));
      await tester.pump();
      expect(
        find.text(
          'سيتراجع عن ثلاث خطوات: إعادة تسمية ثم حذف ٣ ملفات ثم نقل مجلد',
        ),
        findsOneWidget,
      );
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[3]);

      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe3-undo-v50')),
      );
      await tester.pump();
      expect(undoSteps, <int>[3, 1]);
    });
  });

  group('SukoonControlAuditV50', () {
    test('version stamp and audit clears the identity gate', () {
      expect(sukoonControlsV50Version, '50.0.0');
      expect(SukoonControlAuditV50.controlNames, hasLength(4));
      expect(SukoonControlAuditV50.check().passed, isTrue);
      expect(
        SukoonControlAuditV50.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isTrue,
      );
      expect(
        SukoonControlAuditV50.passes(
          accentCount: 1,
          glow: true,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isFalse,
      );
      expect(
        SukoonControlAuditV50.passes(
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
