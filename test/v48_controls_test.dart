import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// The public export on purpose: the compare sheet opens through the
// fork's showModalBottomSheet, which needs the fork MaterialApp's
// localizations — exactly how the demo screens host these controls.
import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v48 controls gen 9 — gesture/logic tests for the scene
// transition curve (exact linear interpolation readout, transition
// duration segmented control, vertical temp drag snapped/clamped,
// horizontal hour drag never crossing neighbours, keyboard), the
// four-period range compare sheet (shares sum to exactly ١٠٠٠٠bp,
// draft edits stay in the sheet, confirm applies, cancel discards,
// surface seeds never cross in RTL), the room climate schedule map
// (per-room schedule chips toggle in isolation, enabled summary,
// light/warmth drag, sound/temp steppers), the undo swipe preview
// (preview while dragging, below-threshold cancel, past-threshold
// commit on release, RTL and LTR, buttons, mini history), and audit.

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

/// Four scene points: نوم ٠/١٨°, صباح ٧/٢٢°, عمل ١٤/٢٤°, سهرة ٢١/٢٦°.
List<SukoonScenePointV48> _scenePoints() => const <SukoonScenePointV48>[
  SukoonScenePointV48(hour: 0, temp: 18, label: 'نوم'),
  SukoonScenePointV48(hour: 7, temp: 22, label: 'صباح'),
  SukoonScenePointV48(hour: 14, temp: 24, label: 'عمل'),
  SukoonScenePointV48(hour: 21, temp: 26, label: 'سهرة'),
];

void main() {
  group('SukoonControlAuditV48', () {
    test('version stamp and audit clears the identity gate', () {
      expect(sukoonControlsV48Version, '48.0.0');
      expect(SukoonControlAuditV48.controlNames, hasLength(4));
      expect(SukoonControlAuditV48.check().passed, isTrue);
      expect(
        SukoonControlAuditV48.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isTrue,
      );
      for (final bool Function() gate in <bool Function()>[
        () => SukoonControlAuditV48.passes(
          accentCount: 2,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        () => SukoonControlAuditV48.passes(
          accentCount: 1,
          glow: true,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        () => SukoonControlAuditV48.passes(
          accentCount: 1,
          glow: false,
          gradientText: true,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        () => SukoonControlAuditV48.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: true,
          minTouchTarget: 48,
        ),
        () => SukoonControlAuditV48.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 44,
        ),
      ]) {
        expect(gate(), isFalse);
      }
    });

    test('data classes carry fields, copyWith and compare by value', () {
      const SukoonScenePointV48 point = SukoonScenePointV48(
        hour: 14,
        temp: 24.5,
        label: 'عمل',
      );
      expect(point.copyWith(label: 'سهرة').label, 'سهرة');
      expect(point.copyWith(), point);
      expect(point, isNot(point.copyWith(hour: 15)));

      const SukoonPeriodDataV48 period = SukoonPeriodDataV48(
        label: 'الحالية',
        samples: <double>[1, 2, 3],
      );
      expect(
        period,
        const SukoonPeriodDataV48(label: 'الحالية', samples: <double>[1, 2, 3]),
      );

      const SukoonScheduleSlotV48 slot = SukoonScheduleSlotV48(
        id: 'morning',
        hour: 7,
        enabled: true,
      );
      expect(slot.timeLabel, '٧:٠٠');
      expect(slot.copyWith(enabled: false).enabled, isFalse);
      expect(slot.copyWith(), slot);

      const SukoonRoomClimateV48 room = SukoonRoomClimateV48(
        id: 'living',
        name: 'المعيشة',
        light: 0.8,
        warmth: 0.6,
        sound: 0.4,
        temp: 24,
        schedules: <SukoonScheduleSlotV48>[slot],
      );
      expect(room.enabledSchedules, 1);
      expect(room.copyWith(sound: 0.5).sound, 0.5);
      expect(room.copyWith(), room);
      expect(
        room,
        isNot(room.copyWith(schedules: const <SukoonScheduleSlotV48>[])),
      );

      const SukoonUndoEntryV48 entry = SukoonUndoEntryV48(
        id: 'a',
        title: 'حذف ٣ ملفات',
      );
      expect(entry.undone, isFalse);
      expect(entry.copyWith(undone: true), isNot(entry));
    });
  });

  group('SukoonSceneTransitionCurveV48', () {
    test('interpolation is exact linear between scene points', () {
      final List<SukoonScenePointV48> points = _scenePoints();
      double at(double hour) =>
          SukoonSceneTransitionCurveV48.interpolatedTempAt(points, hour);
      expect(at(0), 18);
      expect(at(7), 22);
      // Midway صباح ٧/٢٢° → عمل ١٤/٢٤° is the exact mean.
      expect(at(10.5), 23);
      // Quarter of the way: ٢٢ + ٠٫٢٥ × ٢.
      expect(at(8.75), 22.5);
      // Midway عمل ١٤/٢٤° → سهرة ٢١/٢٦°.
      expect(at(17.5), 25);
      // Outside the span the end temperatures hold.
      expect(at(23), 26);
      expect(at(-2), 18);
      expect(
        SukoonSceneTransitionCurveV48.interpolatedTempAt(
          const <SukoonScenePointV48>[],
          10,
        ),
        0,
      );
      // Unsorted input interpolates the same.
      expect(
        SukoonSceneTransitionCurveV48.interpolatedTempAt(
          points.reversed.toList(),
          10.5,
        ),
        23,
      );
    });

    testWidgets('readout, transition segments, summary', (
      WidgetTester tester,
    ) async {
      final List<int> transitions = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonSceneTransitionCurveV48(
            points: _scenePoints(),
            currentHour: 10.5,
            transitionMinutes: 30,
            onChanged: (_) {},
            onTransitionChanged: transitions.add,
          ),
        ),
      );

      // Interpolated readout at ١٠:٣٠ is exactly ٢٣٫٠°.
      expect(find.text('الآن ١٠:٣٠ — ٢٣٫٠°'), findsOneWidget);
      expect(find.text('المحدد: عمل — الساعة ١٤ — ٢٤٫٠°'), findsOneWidget);
      expect(find.textContaining('انتقال خلال ٣٠ دقيقة'), findsOneWidget);
      expect(find.text('صباح ٧'), findsOneWidget);

      // Segmented control: ٠ / ١٥ / ٣٠ / ٦٠, each a 48px target.
      for (final int minutes in <int>[0, 15, 30, 60]) {
        final Finder segment = find.byKey(
          ValueKey<String>('scene-transition-$minutes-v48'),
        );
        expect(segment, findsOneWidget);
        expect(tester.getRect(segment).height, greaterThanOrEqualTo(48));
      }
      await tester.tap(
        find.byKey(const ValueKey<String>('scene-transition-60-v48')),
      );
      await tester.pump();
      expect(transitions, <int>[60]);
      expect(find.textContaining('انتقال خلال ٦٠ دقيقة'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('scene-transition-0-v48')),
      );
      await tester.pump();
      expect(transitions, <int>[60, 0]);
      expect(find.textContaining('انتقال فوري على الساعة'), findsOneWidget);

      // Re-picking the active duration stays quiet.
      await tester.tap(
        find.byKey(const ValueKey<String>('scene-transition-0-v48')),
      );
      await tester.pump();
      expect(transitions, <int>[60, 0]);
    });

    testWidgets('vertical drag temp snapped/clamped; hour never crosses', (
      WidgetTester tester,
    ) async {
      final List<List<SukoonScenePointV48>> emitted =
          <List<SukoonScenePointV48>>[];
      await tester.pumpWidget(
        _app(
          SukoonSceneTransitionCurveV48(
            points: _scenePoints(),
            currentHour: 14,
            transitionMinutes: 15,
            onChanged: emitted.add,
            onTransitionChanged: (_) {},
          ),
        ),
      );
      final Rect canvas = tester.getRect(
        find.byKey(const ValueKey<String>('scene-transition-canvas-v48')),
      );
      final Offset hour14 = Offset(
        canvas.right - 14 / 23 * canvas.width,
        canvas.center.dy,
      );

      // Drag up ≈٣°: ٢٤ → ٢٧, snapped to the half degree.
      await tester.dragFrom(hour14, const Offset(0, -26));
      await tester.pump();
      expect(emitted.last.firstWhere((p) => p.hour == 14).temp, 27);
      expect(emitted.last.firstWhere((p) => p.hour == 0).temp, 18);
      expect(find.text('المحدد: عمل — الساعة ١٤ — ٢٧٫٠°'), findsOneWidget);

      // Huge drags clamp at ٣٠ / ١٦, never beyond.
      await tester.dragFrom(hour14, const Offset(0, -400));
      await tester.pump();
      expect(emitted.last.firstWhere((p) => p.hour == 14).temp, 30);
      await tester.dragFrom(hour14, const Offset(0, 400));
      await tester.pump();
      expect(emitted.last.firstWhere((p) => p.hour == 14).temp, 16);

      // Horizontal toward the reading end (left in RTL) is later: a
      // huge drag stops one hour before سهرة at ٢١ — no crossing.
      await tester.dragFrom(hour14, const Offset(-300, 0));
      await tester.pump();
      expect(emitted.last.map((p) => p.hour).toList(), <int>[0, 7, 20, 21]);
      expect(emitted.last[2].label, 'عمل');

      // Back toward the reading start stops one hour after صباح.
      final Offset hour20 = Offset(
        canvas.right - 20 / 23 * canvas.width,
        canvas.center.dy,
      );
      await tester.dragFrom(hour20, const Offset(300, 0));
      await tester.pump();
      expect(emitted.last.map((p) => p.hour).toList(), <int>[0, 7, 8, 21]);
    });

    testWidgets('tap selects; keyboard temp and hour', (
      WidgetTester tester,
    ) async {
      final List<List<SukoonScenePointV48>> emitted =
          <List<SukoonScenePointV48>>[];
      await tester.pumpWidget(
        _app(
          SukoonSceneTransitionCurveV48(
            points: _scenePoints(),
            currentHour: 14,
            transitionMinutes: 30,
            onChanged: emitted.add,
            onTransitionChanged: (_) {},
          ),
        ),
      );
      final Rect canvas = tester.getRect(
        find.byKey(const ValueKey<String>('scene-transition-canvas-v48')),
      );
      await tester.tapAt(
        Offset(canvas.right - 7 / 23 * canvas.width, canvas.center.dy),
      );
      await tester.pump();
      expect(find.text('المحدد: صباح — الساعة ٧ — ٢٢٫٠°'), findsOneWidget);
      expect(emitted, isEmpty);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(emitted.last.firstWhere((p) => p.hour == 7).temp, 22.5);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(emitted.last.map((p) => p.hour).toList(), <int>[0, 8, 14, 21]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(emitted.last.map((p) => p.hour).toList(), <int>[0, 7, 14, 21]);
    });
  });

  group('SukoonRangeCompareSheetV48', () {
    List<SukoonPeriodDataV48> periods() => const <SukoonPeriodDataV48>[
      SukoonPeriodDataV48(
        label: 'الحالية',
        samples: <double>[0, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 55],
      ),
      SukoonPeriodDataV48(
        label: 'السابقة',
        samples: <double>[5, 15, 25, 35, 45, 85, 95, 100, 0, 10, 90, 75],
      ),
      SukoonPeriodDataV48(
        label: 'قبلها',
        samples: <double>[50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50],
      ),
      SukoonPeriodDataV48(
        label: 'الأقدم',
        samples: <double>[10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10],
      ),
    ];

    test('shares always sum to exactly 10000bp', () {
      expect(
        SukoonRangeCompareSheetV48.sharesBasisPoints(<int>[8, 4, 12, 0]),
        <int>[3333, 1667, 5000, 0],
      );
      expect(
        SukoonRangeCompareSheetV48.sharesBasisPoints(<int>[1, 1, 1]),
        <int>[3334, 3333, 3333],
      );
      expect(
        SukoonRangeCompareSheetV48.sharesBasisPoints(<int>[2, 3, 5]),
        <int>[2000, 3000, 5000],
      );
      expect(
        SukoonRangeCompareSheetV48.sharesBasisPoints(<int>[0, 0, 0]),
        <int>[0, 0, 0],
      );
      for (final List<int> counts in <List<int>>[
        <int>[7, 13, 29, 1],
        <int>[100, 1, 1, 1],
        <int>[3, 3, 3, 3, 3, 3, 3],
        <int>[1],
      ]) {
        final List<int> shares = SukoonRangeCompareSheetV48.sharesBasisPoints(
          counts,
        );
        expect(shares.fold(0, (int a, int b) => a + b), 10000);
      }
    });

    testWidgets('sheet table exact; draft discard then confirm applies', (
      WidgetTester tester,
    ) async {
      final List<RangeValues> emitted = <RangeValues>[];
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareSheetV48(
            values: const RangeValues(20, 80),
            periods: periods(),
            onChanged: emitted.add,
            min: 0,
            max: 100,
            unitLabel: 'درجة',
          ),
        ),
      );
      expect(find.text('٢٠ – ٨٠ درجة'), findsOneWidget);
      expect(find.text('داخل النطاق ٨ من ١٢'), findsOneWidget);
      expect(find.text('داخل النطاق ٤ من ١٢'), findsOneWidget);
      expect(find.text('داخل النطاق ١٢ من ١٢'), findsOneWidget);
      expect(find.text('داخل النطاق ٠ من ١٢'), findsOneWidget);

      // Open the compare sheet: counts ٨/٤/١٢/٠, shares sum ١٠٠٫٠٠٪.
      final Finder compareButton = find.byKey(
        const ValueKey<String>('range-compare-sheet-button-v48'),
      );
      expect(tester.getRect(compareButton).height, greaterThanOrEqualTo(48));
      await tester.tap(compareButton);
      await tester.pumpAndSettle();
      expect(find.text('مقارنة الفترات'), findsOneWidget);
      expect(find.text('٢٠ – ٨٠ درجة'), findsWidgets);
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey<String>('range-compare-share-v48-0')),
            )
            .data,
        '٣٣٫٣٣٪',
      );
      expect(find.text('١٦٫٦٧٪'), findsOneWidget);
      expect(find.text('٥٠٫٠٠٪'), findsOneWidget);
      expect(find.text('٠٫٠٠٪'), findsOneWidget);
      expect(
        tester
            .widget<Text>(
              find.byKey(
                const ValueKey<String>('range-compare-sheet-total-share-v48'),
              ),
            )
            .data,
        '١٠٠٫٠٠٪',
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(
                const ValueKey<String>('range-compare-sheet-total-count-v48'),
              ),
            )
            .data,
        '٢٤',
      );

      // Move the draft start to ٥٠ inside the sheet: table follows
      // live (٥/١/١٢/٠ → ٢٧٫٧٨٪/٥٫٥٥٪/٦٦٫٦٧٪/٠٫٠٠٪), surface untouched.
      Rect sheetTrack = tester.getRect(
        find.byKey(const ValueKey<String>('range-compare-sheet-track-v48')),
      );
      await tester.tapAt(
        Offset(sheetTrack.right - 0.5 * sheetTrack.width, sheetTrack.center.dy),
      );
      await tester.pump();
      expect(
        tester
            .widget<Text>(
              find.byKey(
                const ValueKey<String>('range-compare-sheet-draft-v48'),
              ),
            )
            .data,
        '٥٠ – ٨٠ درجة',
      );
      expect(find.text('٢٧٫٧٨٪'), findsOneWidget);
      expect(find.text('٥٫٥٥٪'), findsOneWidget);
      expect(find.text('٦٦٫٦٧٪'), findsOneWidget);
      expect(emitted, isEmpty);

      // Cancel discards the draft: nothing emitted, surface unchanged.
      await tester.tap(
        find.byKey(const ValueKey<String>('range-compare-sheet-cancel-v48')),
      );
      await tester.pumpAndSettle();
      expect(find.text('مقارنة الفترات'), findsNothing);
      expect(emitted, isEmpty);
      expect(find.text('٢٠ – ٨٠ درجة'), findsOneWidget);
      expect(find.text('داخل النطاق ٨ من ١٢'), findsOneWidget);

      // Reopen (draft reset to the surface range), redo, confirm.
      await tester.tap(compareButton);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Text>(
              find.byKey(
                const ValueKey<String>('range-compare-sheet-draft-v48'),
              ),
            )
            .data,
        '٢٠ – ٨٠ درجة',
      );
      sheetTrack = tester.getRect(
        find.byKey(const ValueKey<String>('range-compare-sheet-track-v48')),
      );
      await tester.tapAt(
        Offset(sheetTrack.right - 0.5 * sheetTrack.width, sheetTrack.center.dy),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-compare-sheet-confirm-v48')),
      );
      await tester.pumpAndSettle();
      expect(emitted, hasLength(1));
      expect(emitted.last.start, 50);
      expect(emitted.last.end, 80);
      expect(find.text('٥٠ – ٨٠ درجة'), findsOneWidget);
      expect(find.text('داخل النطاق ٥ من ١٢'), findsOneWidget);
      expect(find.text('داخل النطاق ١ من ١٢'), findsOneWidget);
    });

    testWidgets('surface seeds never cross in RTL; keyboard steps', (
      WidgetTester tester,
    ) async {
      final List<RangeValues> emitted = <RangeValues>[];
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareSheetV48(
            values: const RangeValues(20, 80),
            periods: periods(),
            onChanged: emitted.add,
            min: 0,
            max: 100,
          ),
        ),
      );
      final Rect track = tester.getRect(
        find.byKey(const ValueKey<String>('range-compare-track-v48')),
      );
      // Start seed (٢٠) right of end seed (٨٠) in RTL; drag it far
      // past its twin — it stops one step short.
      await tester.dragFrom(
        Offset(track.right - 0.2 * track.width, track.center.dy),
        const Offset(-400, 0),
      );
      await tester.pump();
      expect(emitted.last.start, 79);
      expect(emitted.last.end, 80);

      // Start seed kept focus: right is decrease in RTL.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(emitted.last.start, 78);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(emitted.last.start, 79);
    });
  });

  group('SukoonRoomClimateScheduleV48', () {
    List<SukoonRoomClimateV48> rooms() => const <SukoonRoomClimateV48>[
      SukoonRoomClimateV48(
        id: 'living',
        name: 'المعيشة',
        light: 0.8,
        warmth: 0.6,
        sound: 0.4,
        temp: 24,
        schedules: <SukoonScheduleSlotV48>[
          SukoonScheduleSlotV48(id: 'morning', hour: 7, enabled: true),
          SukoonScheduleSlotV48(id: 'night', hour: 22),
        ],
      ),
      SukoonRoomClimateV48(
        id: 'bed',
        name: 'النوم',
        light: 0.4,
        warmth: 0.3,
        sound: 0.2,
        temp: 21,
        schedules: <SukoonScheduleSlotV48>[
          SukoonScheduleSlotV48(id: 'morning', hour: 7),
          SukoonScheduleSlotV48(id: 'night', hour: 22, enabled: true),
        ],
      ),
      SukoonRoomClimateV48(
        id: 'kitchen',
        name: 'المطبخ',
        light: 0.5,
        warmth: 0.5,
        sound: 0.6,
        temp: 25.5,
        schedules: <SukoonScheduleSlotV48>[
          SukoonScheduleSlotV48(id: 'noon', hour: 12, enabled: true),
        ],
      ),
      SukoonRoomClimateV48(
        id: 'bath',
        name: 'الحمام',
        light: 0.2,
        warmth: 0.8,
        sound: 0.1,
        temp: 26,
      ),
    ];

    testWidgets('schedule chips toggle per room; summary counts enabled', (
      WidgetTester tester,
    ) async {
      final List<String> selected = <String>[];
      final List<(String, SukoonRoomClimateV48)> changes =
          <(String, SukoonRoomClimateV48)>[];
      await tester.pumpWidget(
        _app(
          SukoonRoomClimateScheduleV48(
            rooms: rooms(),
            selectedId: 'living',
            onSelect: selected.add,
            onRoomChanged: (String id, SukoonRoomClimateV48 room) =>
                changes.add((id, room)),
          ),
        ),
      );
      // ٣ enabled of ٥ slots across all rooms.
      expect(find.textContaining('الجداول المفعّلة: ٣ من ٥'), findsOneWidget);
      expect(find.text('جداول المعيشة'), findsOneWidget);
      expect(find.text('٧:٠٠ · مفعّل'), findsOneWidget);
      expect(find.text('٢٢:٠٠ · معطّل'), findsOneWidget);
      final Finder nightChip = find.byKey(
        const ValueKey<String>('room-schedule-chip-v48-living-night'),
      );
      expect(tester.getRect(nightChip).height, greaterThanOrEqualTo(48));

      // Toggle living's night on: only living changes, summary ٤ من ٥.
      await tester.tap(nightChip);
      await tester.pump();
      expect(changes.last.$1, 'living');
      expect(changes.last.$2.schedules.map((s) => s.enabled).toList(), <bool>[
        true,
        true,
      ]);
      expect(find.textContaining('الجداول المفعّلة: ٤ من ٥'), findsOneWidget);
      expect(find.text('٢٢:٠٠ · مفعّل'), findsOneWidget);

      // The bedroom kept its own slots: same times, opposite states.
      await tester.tap(find.byKey(const ValueKey<String>('room-schedule-bed')));
      await tester.pump();
      expect(selected, <String>['bed']);
      expect(find.text('جداول النوم'), findsOneWidget);
      expect(find.text('٧:٠٠ · معطّل'), findsOneWidget);
      expect(find.text('٢٢:٠٠ · مفعّل'), findsOneWidget);

      // Toggle bedroom morning on: summary ٥ من ٥, climate untouched.
      await tester.tap(
        find.byKey(
          const ValueKey<String>('room-schedule-chip-v48-bed-morning'),
        ),
      );
      await tester.pump();
      expect(changes.last.$1, 'bed');
      expect(changes.last.$2.schedules.map((s) => s.enabled).toList(), <bool>[
        true,
        true,
      ]);
      expect(changes.last.$2.light, closeTo(0.4, 0.001));
      expect(changes.last.$2.temp, 21);
      expect(find.textContaining('الجداول المفعّلة: ٥ من ٥'), findsOneWidget);

      // Toggling back off decrements again.
      await tester.tap(
        find.byKey(
          const ValueKey<String>('room-schedule-chip-v48-bed-morning'),
        ),
      );
      await tester.pump();
      expect(find.textContaining('الجداول المفعّلة: ٤ من ٥'), findsOneWidget);
    });

    testWidgets('drag light/warmth, sound/temp steppers keep schedules', (
      WidgetTester tester,
    ) async {
      final List<(String, SukoonRoomClimateV48)> changes =
          <(String, SukoonRoomClimateV48)>[];
      await tester.pumpWidget(
        _app(
          SukoonRoomClimateScheduleV48(
            rooms: rooms(),
            selectedId: 'living',
            onSelect: (_) {},
            onRoomChanged: (String id, SukoonRoomClimateV48 room) =>
                changes.add((id, room)),
          ),
        ),
      );
      expect(find.text('٢٤٫٠° · صوت ٤٠٪ · جداول ١/٢'), findsOneWidget);

      final Offset livingCenter = tester.getCenter(
        find.byKey(const ValueKey<String>('room-schedule-living')),
      );
      // Vertical drag up ٢٤px = +٠٫٢ light, clamped at ١.
      await tester.dragFrom(livingCenter, const Offset(0, -24));
      await tester.pump();
      expect(changes.last.$2.light, closeTo(1, 0.001));
      expect(changes.last.$2.warmth, closeTo(0.6, 0.001));
      expect(changes.last.$2.enabledSchedules, 1);

      // Horizontal toward reading end (left in RTL): +٠٫٢ warmth.
      await tester.dragFrom(livingCenter, const Offset(-24, 0));
      await tester.pump();
      expect(changes.last.$2.warmth, closeTo(0.8, 0.001));
      expect(changes.last.$2.enabledSchedules, 1);

      // Sound/temp steppers step ٠٫٠٥ / ٠٫٥° and are 48px targets.
      final Finder soundPlus = find.byKey(
        const ValueKey<String>('room-schedule-sound-plus-v48'),
      );
      expect(tester.getRect(soundPlus).height, greaterThanOrEqualTo(48));
      await tester.tap(soundPlus);
      await tester.pump();
      expect(changes.last.$2.sound, closeTo(0.45, 0.001));
      await tester.tap(
        find.byKey(const ValueKey<String>('room-schedule-temp-plus-v48')),
      );
      await tester.pump();
      expect(changes.last.$2.temp, 24.5);
      expect(changes.last.$2.enabledSchedules, 1);
      await tester.tap(
        find.byKey(const ValueKey<String>('room-schedule-temp-minus-v48')),
      );
      await tester.pump();
      expect(changes.last.$2.temp, 24);
      await tester.tap(
        find.byKey(const ValueKey<String>('room-schedule-sound-minus-v48')),
      );
      await tester.pump();
      expect(changes.last.$2.sound, closeTo(0.4, 0.001));

      // A room with no schedules says so calmly.
      await tester.tap(
        find.byKey(const ValueKey<String>('room-schedule-bath')),
      );
      await tester.pump();
      expect(find.text('لا جداول لهذه الغرفة بعد'), findsOneWidget);
    });

    testWidgets('empty plan rests calmly, steppers inert', (
      WidgetTester tester,
    ) async {
      final List<(String, SukoonRoomClimateV48)> changes =
          <(String, SukoonRoomClimateV48)>[];
      await tester.pumpWidget(
        _app(
          SukoonRoomClimateScheduleV48(
            rooms: const <SukoonRoomClimateV48>[],
            selectedId: '',
            onSelect: (_) {},
            onRoomChanged: (String id, SukoonRoomClimateV48 room) =>
                changes.add((id, room)),
          ),
        ),
      );
      expect(find.text('لا غرف على الخريطة بعد'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('room-schedule-sound-plus-v48')),
      );
      await tester.pump();
      expect(changes, isEmpty);
    });
  });

  group('SukoonUndoSwipePreviewV48', () {
    List<SukoonUndoEntryV48> entries() => const <SukoonUndoEntryV48>[
      SukoonUndoEntryV48(id: 'a', title: 'حذف ملف'),
      SukoonUndoEntryV48(id: 'b', title: 'نقل صورة', undone: true),
      SukoonUndoEntryV48(id: 'c', title: 'تعديل الاسم'),
      SukoonUndoEntryV48(id: 'd', title: 'أرشفة محادثة', undone: true),
    ];

    testWidgets('preview while dragging, cancel below, commit past (RTL)', (
      WidgetTester tester,
    ) async {
      final List<String> undone = <String>[];
      final List<String> redone = <String>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreviewV48(
            entries: entries(),
            onUndo: undone.add,
            onRedo: redone.add,
          ),
        ),
      );
      expect(find.text('آخر إجراء: تعديل الاسم'), findsOneWidget);
      expect(find.textContaining('المتبقي للتراجع: ٢'), findsOneWidget);
      expect(find.text('اسحب لمعاينة التراجع أو الإعادة'), findsOneWidget);
      final Rect island = tester.getRect(
        find.byKey(const ValueKey<String>('undo-swipe-preview-v48')),
      );
      expect(island.width, closeTo(350 * 0.92, 1));

      // Mini history: last three only, undone struck through.
      expect(find.text('حذف ملف'), findsNothing);
      final Text undoneRow = tester.widget<Text>(
        find.byKey(const ValueKey<String>('undo-swipe-row-v48-d')),
      );
      expect(undoneRow.style!.decoration, TextDecoration.lineThrough);
      final Text activeRow = tester.widget<Text>(
        find.byKey(const ValueKey<String>('undo-swipe-row-v48-c')),
      );
      expect(activeRow.style!.decoration, TextDecoration.none);

      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview-v48')),
      );

      // Drag toward the reading end (left in RTL): preview names the
      // next undo before release; below threshold asks for more.
      TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-30, 0));
      await tester.pump();
      expect(find.text('سيتراجع عن: تعديل الاسم'), findsOneWidget);
      expect(find.text('اسحب أكثر للتأكيد'), findsOneWidget);
      expect(undone, isEmpty);

      // Past the threshold the hint flips, still nothing fired.
      await gesture.moveBy(const Offset(-50, 0));
      await tester.pump();
      expect(find.text('سيتراجع عن: تعديل الاسم'), findsOneWidget);
      expect(find.text('اترك للتأكيد'), findsOneWidget);
      expect(undone, isEmpty);

      // Release commits exactly one undo; preview clears.
      await gesture.up();
      await tester.pump();
      expect(undone, <String>['c']);
      expect(find.text('سيتراجع عن: تعديل الاسم'), findsNothing);
      expect(find.text('اسحب لمعاينة التراجع أو الإعادة'), findsOneWidget);

      // Below-threshold drag previews then cancels: nothing fires.
      gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-30, 0));
      await tester.pump();
      expect(find.text('سيتراجع عن: تعديل الاسم'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undone, <String>['c']);
      expect(find.text('سيتراجع عن: تعديل الاسم'), findsNothing);

      // Toward the reading start (right in RTL) previews redo of the
      // most recent undone entry and commits past the threshold.
      gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(30, 0));
      await tester.pump();
      expect(find.text('سيعيد: أرشفة محادثة'), findsOneWidget);
      expect(find.text('اسحب أكثر للتأكيد'), findsOneWidget);
      await gesture.moveBy(const Offset(50, 0));
      await tester.pump();
      expect(find.text('اترك للتأكيد'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(redone, <String>['d']);
      expect(undone, <String>['c']);

      // Buttons target the same entries.
      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe-undo-v48')),
      );
      await tester.pump();
      expect(undone, <String>['c', 'c']);
      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe-redo-v48')),
      );
      await tester.pump();
      expect(redone, <String>['d', 'd']);
    });

    testWidgets('LTR: right previews undo, left previews redo', (
      WidgetTester tester,
    ) async {
      final List<String> undone = <String>[];
      final List<String> redone = <String>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreviewV48(
            entries: entries(),
            onUndo: undone.add,
            onRedo: redone.add,
          ),
          rtl: false,
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview-v48')),
      );
      TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(80, 0));
      await tester.pump();
      expect(find.text('سيتراجع عن: تعديل الاسم'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undone, <String>['c']);
      expect(redone, isEmpty);

      gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-80, 0));
      await tester.pump();
      expect(find.text('سيعيد: أرشفة محادثة'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(redone, <String>['d']);
    });

    testWidgets('no target previews honestly; empty rests calmly', (
      WidgetTester tester,
    ) async {
      final List<String> undone = <String>[];
      final List<String> redone = <String>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreviewV48(
            entries: const <SukoonUndoEntryV48>[
              SukoonUndoEntryV48(id: 'a', title: 'حذف ملف', undone: true),
              SukoonUndoEntryV48(id: 'c', title: 'تعديل الاسم', undone: true),
            ],
            onUndo: undone.add,
            onRedo: redone.add,
          ),
        ),
      );
      expect(find.text('لا إجراء نشط'), findsOneWidget);
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview-v48')),
      );
      // Undo side has no target: preview says so, release fires none.
      final TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-80, 0));
      await tester.pump();
      expect(find.text('لا إجراء للتراجع'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undone, isEmpty);

      await tester.tap(find.text('تراجع'));
      await tester.pump();
      expect(undone, isEmpty);
      await tester.tap(find.text('إعادة'));
      await tester.pump();
      expect(redone, <String>['c']);

      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreviewV48(
            entries: const <SukoonUndoEntryV48>[],
            onUndo: undone.add,
            onRedo: redone.add,
          ),
        ),
      );
      expect(find.text('لا إجراءات للتراجع'), findsOneWidget);
      await tester.tap(find.text('تراجع'));
      await tester.tap(find.text('إعادة'));
      await tester.pump();
      expect(undone, isEmpty);
      expect(redone, <String>['c']);
    });
  });
}
