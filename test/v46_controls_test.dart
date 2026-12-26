import 'package:flutter/material.dart' hide RangeValues;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/range_slider_parts.dart' show RangeValues;
import 'package:sukoon_ui/src/sukoon/v46/sukoon_controls_v46.dart';

// Sukoon UI v46 controls gen 7 — gesture tests for the day-curve editor
// (vertical drag rewrites one hour snapped/clamped, horizontal drag and
// tap move the selection, summary follows the data, keyboard arrows),
// the three-period range compare (seeds never cross in RTL, one live
// in-range count per period), the room light map (tap selects, drags
// inside the selected room drive light/warmth snapped, steppers fire),
// the undo island (undo/redo target the right entries, empty rests,
// parent state drives the island), and the audit gate.

Widget _app(Widget child, {double width = 350}) {
  return MaterialApp(
    builder: (BuildContext context, Widget? built) {
      return Directionality(textDirection: TextDirection.rtl, child: built!);
    },
    home: Scaffold(
      body: Center(
        child: SizedBox(width: width, child: child),
      ),
    ),
  );
}

/// ٢٤ points at ٢٢°, except the day low ١٨° at hour ٥ and high ٢٧° at ١٥.
List<SukoonDayPointV46> _dayPoints() => <SukoonDayPointV46>[
  for (int hour = 0; hour < 24; hour++)
    SukoonDayPointV46(
      hour: hour,
      temp: hour == 5 ? 18 : (hour == 15 ? 27 : 22),
    ),
];

void main() {
  group('SukoonControlAuditV46', () {
    test('version stamp and audit clears the identity gate', () {
      expect(sukoonControlsV46Version, '46.0.0');
      expect(SukoonControlAuditV46.controlNames, hasLength(4));
      expect(SukoonControlAuditV46.check().passed, isTrue);
      expect(
        SukoonControlAuditV46.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isTrue,
      );
      // Each identity violation fails the gate on its own.
      for (final bool Function() gate in <bool Function()>[
        () => SukoonControlAuditV46.passes(
          accentCount: 2,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        () => SukoonControlAuditV46.passes(
          accentCount: 1,
          glow: true,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        () => SukoonControlAuditV46.passes(
          accentCount: 1,
          glow: false,
          gradientText: true,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        () => SukoonControlAuditV46.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: true,
          minTouchTarget: 48,
        ),
        () => SukoonControlAuditV46.passes(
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
      const SukoonDayPointV46 point = SukoonDayPointV46(hour: 14, temp: 24.5);
      expect(point.copyWith(temp: 25).temp, 25);
      expect(point.copyWith(), point);
      expect(point, isNot(point.copyWith(hour: 15)));

      const SukoonPeriodDataV46 period = SukoonPeriodDataV46(
        label: 'الحالية',
        samples: <double>[1, 2, 3],
      );
      expect(period.samples, hasLength(3));
      expect(
        period,
        const SukoonPeriodDataV46(label: 'الحالية', samples: <double>[1, 2, 3]),
      );

      const SukoonRoomLightV46 room = SukoonRoomLightV46(
        id: 'living',
        name: 'المعيشة',
        light: 0.8,
        warmth: 0.6,
      );
      expect(room.copyWith(light: 0.5).light, 0.5);
      expect(room.copyWith(), room);

      const SukoonUndoEntryV46 entry = SukoonUndoEntryV46(
        id: 'a',
        title: 'حذف ٣ ملفات',
      );
      expect(entry.detail, '');
      expect(entry.undone, isFalse);
      expect(entry.copyWith(undone: true).undone, isTrue);
      expect(entry.copyWith(undone: true), isNot(entry));
    });
  });

  group('SukoonDayCurveEditorV46', () {
    testWidgets('vertical drag rewrites the hour, snapped; summary follows', (
      WidgetTester tester,
    ) async {
      final List<List<SukoonDayPointV46>> emitted = <List<SukoonDayPointV46>>[];
      await tester.pumpWidget(
        _app(
          SukoonDayCurveEditorV46(
            points: _dayPoints(),
            currentHour: 14,
            onChanged: emitted.add,
          ),
        ),
      );

      // Strip is at least ١٦٠ tall; selection starts at the current hour.
      final Rect canvas = tester.getRect(
        find.byKey(const ValueKey<String>('day-curve-editor-canvas-v46')),
      );
      expect(canvas.height, greaterThanOrEqualTo(160));
      expect(find.text('الساعة ١٤ — ٢٢٫٠°'), findsOneWidget);
      expect(
        find.text('الأدنى ١٨٫٠° عند الساعة ٥ · الأعلى ٢٧٫٠° عند الساعة ١٥'),
        findsOneWidget,
      );

      // Hour ١٤ sits at fraction ١٤/٢٣ from the reading start (right).
      final Offset hour14 = Offset(
        canvas.right - 14 / 23 * canvas.width,
        canvas.center.dy,
      );
      // Drag up ≈٥°: ٢٢ → ٢٧, snapped to the half degree.
      await tester.dragFrom(hour14, const Offset(0, -47));
      await tester.pump();
      expect(emitted, isNotEmpty);
      expect(emitted.last, hasLength(24));
      expect(emitted.last.firstWhere((p) => p.hour == 14).temp, 27);
      // Untouched hours keep their values.
      expect(emitted.last.firstWhere((p) => p.hour == 5).temp, 18);
      expect(find.text('الساعة ١٤ — ٢٧٫٠°'), findsOneWidget);
      // The high is now tied at ١٤ and ١٥; the summary derives it live.
      expect(
        find.text('الأدنى ١٨٫٠° عند الساعة ٥ · الأعلى ٢٧٫٠° عند الساعة ١٤'),
        findsOneWidget,
      );

      // A huge drag clamps at ٣٠, never beyond.
      await tester.dragFrom(hour14, const Offset(0, -400));
      await tester.pump();
      expect(emitted.last.firstWhere((p) => p.hour == 14).temp, 30);
      // And a huge drag down clamps at ١٦.
      await tester.dragFrom(hour14, const Offset(0, 400));
      await tester.pump();
      expect(emitted.last.firstWhere((p) => p.hour == 14).temp, 16);
    });

    testWidgets('small vertical drag snaps to the half degree', (
      WidgetTester tester,
    ) async {
      final List<List<SukoonDayPointV46>> emitted = <List<SukoonDayPointV46>>[];
      await tester.pumpWidget(
        _app(
          SukoonDayCurveEditorV46(
            points: _dayPoints(),
            currentHour: 14,
            onChanged: emitted.add,
          ),
        ),
      );
      final Rect canvas = tester.getRect(
        find.byKey(const ValueKey<String>('day-curve-editor-canvas-v46')),
      );
      final Offset hour14 = Offset(
        canvas.right - 14 / 23 * canvas.width,
        canvas.center.dy,
      );
      // ≈٢٫٦° of travel snaps to ٢٫٥: ٢٢ → ٢٤٫٥.
      await tester.dragFrom(hour14, const Offset(0, -25));
      await tester.pump();
      expect(emitted.last.firstWhere((p) => p.hour == 14).temp, 24.5);
      expect(find.text('الساعة ١٤ — ٢٤٫٥°'), findsOneWidget);
    });

    testWidgets('tap selects; horizontal drag walks the hour (RTL)', (
      WidgetTester tester,
    ) async {
      final List<List<SukoonDayPointV46>> emitted = <List<SukoonDayPointV46>>[];
      await tester.pumpWidget(
        _app(
          SukoonDayCurveEditorV46(
            points: _dayPoints(),
            currentHour: 14,
            onChanged: emitted.add,
          ),
        ),
      );
      final Rect canvas = tester.getRect(
        find.byKey(const ValueKey<String>('day-curve-editor-canvas-v46')),
      );

      // Tap hour ٦: selection moves, no temperature is emitted.
      await tester.tapAt(
        Offset(canvas.right - 6 / 23 * canvas.width, canvas.center.dy),
      );
      await tester.pump();
      expect(find.text('الساعة ٦ — ٢٢٫٠°'), findsOneWidget);
      expect(emitted, isEmpty);

      // Horizontal drag toward the reading end (left in RTL) from hour
      // ١٤ walks later: ≈٨٠px ≈ ٦ hours → hour ٢٠, still no emission.
      final Offset hour14 = Offset(
        canvas.right - 14 / 23 * canvas.width,
        canvas.center.dy,
      );
      await tester.dragFrom(hour14, const Offset(-80, 0));
      await tester.pump();
      expect(find.text('الساعة ٢٠ — ٢٢٫٠°'), findsOneWidget);
      expect(emitted, isEmpty);
    });

    testWidgets('keyboard arrows adjust temp and hour when focused', (
      WidgetTester tester,
    ) async {
      final List<List<SukoonDayPointV46>> emitted = <List<SukoonDayPointV46>>[];
      await tester.pumpWidget(
        _app(
          SukoonDayCurveEditorV46(
            points: _dayPoints(),
            currentHour: 14,
            onChanged: emitted.add,
          ),
        ),
      );
      final Rect canvas = tester.getRect(
        find.byKey(const ValueKey<String>('day-curve-editor-canvas-v46')),
      );
      // Tap focuses the strip and selects hour ١٤.
      await tester.tapAt(
        Offset(canvas.right - 14 / 23 * canvas.width, canvas.center.dy),
      );
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(emitted.last.firstWhere((p) => p.hour == 14).temp, 22.5);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(emitted.last.firstWhere((p) => p.hour == 14).temp, 22);

      // Left is later in RTL.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(find.text('الساعة ١٥ — ٢٧٫٠°'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(find.text('الساعة ١٤ — ٢٢٫٠°'), findsOneWidget);
    });
  });

  group('SukoonRangeCompare3V46', () {
    List<SukoonPeriodDataV46> periods() => const <SukoonPeriodDataV46>[
      SukoonPeriodDataV46(
        label: 'الحالية',
        samples: <double>[0, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 55],
      ),
      SukoonPeriodDataV46(
        label: 'السابقة',
        samples: <double>[5, 15, 25, 35, 45, 85, 95, 100, 0, 10, 90, 75],
      ),
      SukoonPeriodDataV46(
        label: 'قبلها',
        samples: <double>[50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50],
      ),
    ];

    testWidgets('three live counts; seeds never cross in RTL', (
      WidgetTester tester,
    ) async {
      final List<RangeValues> emitted = <RangeValues>[];
      await tester.pumpWidget(
        _app(
          SukoonRangeCompare3V46(
            values: const RangeValues(20, 80),
            periods: periods(),
            onChanged: emitted.add,
          ),
        ),
      );

      // Legend rows carry one count per period, computed from samples.
      expect(find.text('الحالية'), findsOneWidget);
      expect(find.text('السابقة'), findsOneWidget);
      expect(find.text('قبلها'), findsOneWidget);
      expect(find.text('داخل النطاق ٨ من ١٢'), findsOneWidget);
      expect(find.text('داخل النطاق ٤ من ١٢'), findsOneWidget);
      expect(find.text('داخل النطاق ١٢ من ١٢'), findsOneWidget);

      final Rect track = tester.getRect(
        find.byKey(const ValueKey<String>('range-compare3-track-v46')),
      );
      // Start seed (٢٠) sits right of the end seed (٨٠) in RTL; drag it
      // far past its twin — it stops one step short, never crosses.
      final Offset startSeed = Offset(
        track.right - 0.2 * track.width,
        track.center.dy,
      );
      await tester.dragFrom(startSeed, const Offset(-400, 0));
      await tester.pump();
      expect(emitted, isNotEmpty);
      expect(emitted.last.start, 79);
      expect(emitted.last.end, 80);
      expect(emitted.last.start, lessThan(emitted.last.end));
      // Counts follow: only ٨٠ of the current period remains inside.
      expect(find.text('داخل النطاق ١ من ١٢'), findsOneWidget);
      expect(find.text('داخل النطاق ٠ من ١٢'), findsWidgets);
    });

    testWidgets('end seed dragged back stops short of the start', (
      WidgetTester tester,
    ) async {
      final List<RangeValues> emitted = <RangeValues>[];
      await tester.pumpWidget(
        _app(
          SukoonRangeCompare3V46(
            values: const RangeValues(20, 80),
            periods: periods(),
            onChanged: emitted.add,
          ),
        ),
      );
      final Rect track = tester.getRect(
        find.byKey(const ValueKey<String>('range-compare3-track-v46')),
      );
      final Offset endSeed = Offset(
        track.right - 0.8 * track.width,
        track.center.dy,
      );
      await tester.dragFrom(endSeed, const Offset(400, 0));
      await tester.pump();
      expect(emitted.last.start, 20);
      expect(emitted.last.end, 21);
    });

    testWidgets('formatValue renders the bounds', (WidgetTester tester) async {
      await tester.pumpWidget(
        _app(
          SukoonRangeCompare3V46(
            values: const RangeValues(20, 80),
            periods: periods(),
            onChanged: (_) {},
            formatValue: (double v) => '${v.round()}٪',
          ),
        ),
      );
      expect(find.text('20٪ – 80٪'), findsOneWidget);
    });
  });

  group('SukoonRoomLightMapV46', () {
    List<SukoonRoomLightV46> rooms() => const <SukoonRoomLightV46>[
      SukoonRoomLightV46(
        id: 'living',
        name: 'المعيشة',
        light: 0.8,
        warmth: 0.6,
      ),
      SukoonRoomLightV46(id: 'bed', name: 'النوم', light: 0.4, warmth: 0.3),
      SukoonRoomLightV46(
        id: 'kitchen',
        name: 'المطبخ',
        light: 0.5,
        warmth: 0.5,
      ),
      SukoonRoomLightV46(id: 'bath', name: 'الحمام', light: 0.2, warmth: 0.8),
    ];

    testWidgets('tap selects; drags drive light/warmth; steppers fire', (
      WidgetTester tester,
    ) async {
      final List<String> selected = <String>[];
      final List<(String, double, double)> changes =
          <(String, double, double)>[];
      await tester.pumpWidget(
        _app(
          SukoonRoomLightMapV46(
            rooms: rooms(),
            selectedId: 'living',
            onSelect: selected.add,
            onRoomChanged: (String id, double light, double warmth) =>
                changes.add((id, light, warmth)),
          ),
        ),
      );
      expect(find.text('المعيشة — النور ٨٠٪ · الدفء ٦٠٪'), findsOneWidget);
      expect(find.text('٨٠٪'), findsWidgets);

      // Tap selects the bedroom by id.
      await tester.tap(find.byKey(const ValueKey<String>('room-light-bed')));
      await tester.pump();
      expect(selected, <String>['bed']);
      expect(find.text('النوم — النور ٤٠٪ · الدفء ٣٠٪'), findsOneWidget);

      // Vertical drag up inside the selected room: ٦٠px = +٠٫٥ light.
      final Offset bedCenter = tester.getCenter(
        find.byKey(const ValueKey<String>('room-light-bed')),
      );
      await tester.dragFrom(bedCenter, const Offset(0, -60));
      await tester.pump();
      expect(changes.last.$1, 'bed');
      expect(changes.last.$2, closeTo(0.9, 0.001));
      expect(changes.last.$3, closeTo(0.3, 0.001));
      expect(find.text('النوم — النور ٩٠٪ · الدفء ٣٠٪'), findsOneWidget);

      // Horizontal drag toward the reading end (left in RTL): +٠٫٢ warmth.
      await tester.dragFrom(bedCenter, const Offset(-24, 0));
      await tester.pump();
      expect(changes.last.$1, 'bed');
      expect(changes.last.$2, closeTo(0.9, 0.001));
      expect(changes.last.$3, closeTo(0.5, 0.001));

      // Steppers step the selected room by ٠٫٠٥ and fire the same callback.
      await tester.tap(find.text('النور +'));
      await tester.pump();
      expect(changes.last.$2, closeTo(0.95, 0.001));
      expect(find.text('النوم — النور ٩٥٪ · الدفء ٥٠٪'), findsOneWidget);

      await tester.tap(find.text('الدفء −'));
      await tester.pump();
      expect(changes.last.$3, closeTo(0.45, 0.001));

      await tester.tap(find.text('النور −'));
      await tester.pump();
      expect(changes.last.$2, closeTo(0.9, 0.001));

      await tester.tap(find.text('الدفء +'));
      await tester.pump();
      expect(changes.last.$3, closeTo(0.5, 0.001));

      // Stepper targets are at least ٤٨ tall.
      final Rect stepper = tester.getRect(
        find.byKey(const ValueKey<String>('room-light-plus-v46')),
      );
      expect(stepper.height, greaterThanOrEqualTo(48));
    });

    testWidgets('drag clamps at full light; empty plan rests calmly', (
      WidgetTester tester,
    ) async {
      final List<(String, double, double)> changes =
          <(String, double, double)>[];
      await tester.pumpWidget(
        _app(
          SukoonRoomLightMapV46(
            rooms: rooms(),
            selectedId: 'living',
            onSelect: (_) {},
            onRoomChanged: (String id, double light, double warmth) =>
                changes.add((id, light, warmth)),
          ),
        ),
      );
      final Offset livingCenter = tester.getCenter(
        find.byKey(const ValueKey<String>('room-light-living')),
      );
      await tester.dragFrom(livingCenter, const Offset(0, -400));
      await tester.pump();
      expect(changes.last.$2, 1);
      expect(changes.last.$3, closeTo(0.6, 0.001));

      await tester.pumpWidget(
        _app(
          SukoonRoomLightMapV46(
            rooms: const <SukoonRoomLightV46>[],
            selectedId: '',
            onSelect: (_) {},
            onRoomChanged: (String id, double light, double warmth) =>
                changes.add((id, light, warmth)),
          ),
        ),
      );
      expect(find.text('لا غرف على الخريطة بعد'), findsOneWidget);
      final int before = changes.length;
      await tester.tap(find.text('النور +'));
      await tester.pump();
      expect(changes.length, before);
    });
  });

  group('SukoonUndoIslandV46', () {
    testWidgets('undo targets last active; redo most recent undone', (
      WidgetTester tester,
    ) async {
      final List<String> undone = <String>[];
      final List<String> redone = <String>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoIslandV46(
            entries: const <SukoonUndoEntryV46>[
              SukoonUndoEntryV46(id: 'a', title: 'حذف ملف', detail: 'قبل ساعة'),
              SukoonUndoEntryV46(id: 'b', title: 'نقل صورة', undone: true),
              SukoonUndoEntryV46(id: 'c', title: 'تعديل الاسم'),
              SukoonUndoEntryV46(id: 'd', title: 'أرشفة محادثة', undone: true),
            ],
            onUndo: undone.add,
            onRedo: redone.add,
          ),
        ),
      );

      // Last active is c; two remain undoable; island is ٩٢٪ wide.
      expect(find.text('آخر إجراء: تعديل الاسم'), findsOneWidget);
      expect(find.textContaining('المتبقي للتراجع: ٢'), findsOneWidget);
      final Rect island = tester.getRect(
        find.byKey(const ValueKey<String>('undo-island-v46')),
      );
      expect(island.width, closeTo(350 * 0.92, 1));

      await tester.tap(find.text('تراجع'));
      await tester.pump();
      expect(undone, <String>['c']);

      // Redo targets d, the most recent undone entry.
      await tester.tap(find.text('إعادة'));
      await tester.pump();
      expect(redone, <String>['d']);

      // The island holds no state: parent entries drive it exactly.
      await tester.pumpWidget(
        _app(
          SukoonUndoIslandV46(
            entries: const <SukoonUndoEntryV46>[
              SukoonUndoEntryV46(id: 'a', title: 'حذف ملف', undone: true),
              SukoonUndoEntryV46(id: 'c', title: 'تعديل الاسم', undone: true),
            ],
            onUndo: undone.add,
            onRedo: redone.add,
          ),
        ),
      );
      expect(find.text('لا إجراء نشط'), findsOneWidget);
      await tester.tap(find.text('تراجع'));
      await tester.pump();
      expect(undone, <String>['c']); // disabled: nothing new
      await tester.tap(find.text('إعادة'));
      await tester.pump();
      expect(redone, <String>['d', 'c']);
    });

    testWidgets('redo disabled with nothing undone; empty rests calmly', (
      WidgetTester tester,
    ) async {
      final List<String> undone = <String>[];
      final List<String> redone = <String>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoIslandV46(
            entries: const <SukoonUndoEntryV46>[
              SukoonUndoEntryV46(id: 'a', title: 'حذف ٣ ملفات'),
            ],
            onUndo: undone.add,
            onRedo: redone.add,
          ),
        ),
      );
      expect(find.text('آخر إجراء: حذف ٣ ملفات'), findsOneWidget);
      expect(find.textContaining('المتبقي للتراجع: ١'), findsOneWidget);
      await tester.tap(find.text('إعادة'));
      await tester.pump();
      expect(redone, isEmpty);
      await tester.tap(find.text('تراجع'));
      await tester.pump();
      expect(undone, <String>['a']);

      await tester.pumpWidget(
        _app(
          SukoonUndoIslandV46(
            entries: const <SukoonUndoEntryV46>[],
            onUndo: undone.add,
            onRedo: redone.add,
          ),
        ),
      );
      expect(find.text('لا إجراءات للتراجع'), findsOneWidget);
      await tester.tap(find.text('تراجع'));
      await tester.tap(find.text('إعادة'));
      await tester.pump();
      expect(undone, <String>['a']);
      expect(redone, isEmpty);
    });
  });
}
