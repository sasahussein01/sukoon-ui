import 'package:flutter/material.dart' hide RangeValues;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/range_slider_parts.dart' show RangeValues;
import 'package:sukoon_ui/src/sukoon/v47/sukoon_controls_v47.dart';

// Sukoon UI v47 controls gen 8 — gesture tests for the day scene curve
// (vertical drag rewrites temperature snapped/clamped, horizontal drag
// moves the hour without crossing neighbours, chips rename the scene,
// keyboard moves temp and hour), the four-period range compare (seeds
// never cross in RTL, one live in-range count per period), the room
// climate map (tap selects, drags drive light/warmth, sound/temp
// steppers fire), the undo island history (mini history rows, swipe
// undo/redo one step per drag, buttons, empty rests), and the audit.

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

/// Four scene points: نوم ٠/١٨°, صباح ٧/٢٢°, عمل ١٤/٢٤°, سهرة ٢١/٢٦°.
List<SukoonScenePointV47> _scenePoints() => const <SukoonScenePointV47>[
  SukoonScenePointV47(hour: 0, temp: 18, scene: 'نوم'),
  SukoonScenePointV47(hour: 7, temp: 22, scene: 'صباح'),
  SukoonScenePointV47(hour: 14, temp: 24, scene: 'عمل'),
  SukoonScenePointV47(hour: 21, temp: 26, scene: 'سهرة'),
];

void main() {
  group('SukoonControlAuditV47', () {
    test('version stamp and audit clears the identity gate', () {
      expect(sukoonControlsV47Version, '47.0.0');
      expect(SukoonControlAuditV47.controlNames, hasLength(4));
      expect(SukoonControlAuditV47.check().passed, isTrue);
      expect(
        SukoonControlAuditV47.passes(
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
        () => SukoonControlAuditV47.passes(
          accentCount: 2,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        () => SukoonControlAuditV47.passes(
          accentCount: 1,
          glow: true,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        () => SukoonControlAuditV47.passes(
          accentCount: 1,
          glow: false,
          gradientText: true,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        () => SukoonControlAuditV47.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: true,
          minTouchTarget: 48,
        ),
        () => SukoonControlAuditV47.passes(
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
      const SukoonScenePointV47 point = SukoonScenePointV47(
        hour: 14,
        temp: 24.5,
        scene: 'عمل',
      );
      expect(point.copyWith(scene: 'سهرة').scene, 'سهرة');
      expect(point.copyWith(), point);
      expect(point, isNot(point.copyWith(hour: 15)));

      const SukoonPeriodDataV47 period = SukoonPeriodDataV47(
        label: 'الحالية',
        samples: <double>[1, 2, 3],
      );
      expect(period.samples, hasLength(3));
      expect(
        period,
        const SukoonPeriodDataV47(label: 'الحالية', samples: <double>[1, 2, 3]),
      );

      const SukoonRoomClimateV47 room = SukoonRoomClimateV47(
        id: 'living',
        name: 'المعيشة',
        light: 0.8,
        warmth: 0.6,
        sound: 0.4,
        temp: 24,
      );
      expect(room.copyWith(sound: 0.5).sound, 0.5);
      expect(room.copyWith(temp: 25).temp, 25);
      expect(room.copyWith(), room);

      const SukoonUndoEntryV47 entry = SukoonUndoEntryV47(
        id: 'a',
        title: 'حذف ٣ ملفات',
      );
      expect(entry.undone, isFalse);
      expect(entry.copyWith(undone: true).undone, isTrue);
      expect(entry.copyWith(undone: true), isNot(entry));
    });
  });

  group('SukoonDaySceneCurveV47', () {
    testWidgets('vertical drag rewrites temp snapped/clamped; summary', (
      WidgetTester tester,
    ) async {
      final List<List<SukoonScenePointV47>> emitted =
          <List<SukoonScenePointV47>>[];
      await tester.pumpWidget(
        _app(
          SukoonDaySceneCurveV47(
            points: _scenePoints(),
            currentHour: 14,
            onChanged: emitted.add,
          ),
        ),
      );

      // Selection starts nearest the current hour; labels ride points.
      expect(find.text('المحدد: عمل — الساعة ١٤ — ٢٤٫٠°'), findsOneWidget);
      expect(find.text('صباح ٧'), findsOneWidget);
      expect(find.text('سهرة ٢١'), findsOneWidget);
      expect(
        find.text('عمل عند الساعة ١٤ — ٢٤٫٠° · الأدنى ١٨٫٠° · الأعلى ٢٦٫٠°'),
        findsOneWidget,
      );

      final Rect canvas = tester.getRect(
        find.byKey(const ValueKey<String>('day-scene-curve-canvas-v47')),
      );
      // Hour ١٤ sits at fraction ١٤/٢٣ from the reading start (right).
      final Offset hour14 = Offset(
        canvas.right - 14 / 23 * canvas.width,
        canvas.center.dy,
      );
      // Drag up ≈٣°: ٢٤ → ٢٧, snapped to the half degree.
      await tester.dragFrom(hour14, const Offset(0, -26));
      await tester.pump();
      expect(emitted, isNotEmpty);
      expect(emitted.last, hasLength(4));
      expect(emitted.last.firstWhere((p) => p.hour == 14).temp, 27);
      // Untouched points keep their values.
      expect(emitted.last.firstWhere((p) => p.hour == 0).temp, 18);
      expect(find.text('المحدد: عمل — الساعة ١٤ — ٢٧٫٠°'), findsOneWidget);

      // A huge drag clamps at ٣٠, never beyond; down clamps at ١٦.
      await tester.dragFrom(hour14, const Offset(0, -400));
      await tester.pump();
      expect(emitted.last.firstWhere((p) => p.hour == 14).temp, 30);
      await tester.dragFrom(hour14, const Offset(0, 400));
      await tester.pump();
      expect(emitted.last.firstWhere((p) => p.hour == 14).temp, 16);
    });

    testWidgets('horizontal drag moves hour, never crosses neighbours', (
      WidgetTester tester,
    ) async {
      final List<List<SukoonScenePointV47>> emitted =
          <List<SukoonScenePointV47>>[];
      await tester.pumpWidget(
        _app(
          SukoonDaySceneCurveV47(
            points: _scenePoints(),
            currentHour: 14,
            onChanged: emitted.add,
          ),
        ),
      );
      final Rect canvas = tester.getRect(
        find.byKey(const ValueKey<String>('day-scene-curve-canvas-v47')),
      );
      final Offset hour14 = Offset(
        canvas.right - 14 / 23 * canvas.width,
        canvas.center.dy,
      );

      // Toward the reading end (left in RTL) is later: a huge drag
      // stops one hour before سهرة at ٢١ — hour ٢٠, no crossing.
      await tester.dragFrom(hour14, const Offset(-300, 0));
      await tester.pump();
      expect(emitted.last.map((p) => p.hour).toList(), <int>[0, 7, 20, 21]);
      expect(emitted.last[2].scene, 'عمل');
      expect(find.text('المحدد: عمل — الساعة ٢٠ — ٢٤٫٠°'), findsOneWidget);

      // Back toward the reading start (right in RTL) is earlier: it
      // stops one hour after صباح at ٧ — hour ٨, still no duplicates.
      final Offset hour20 = Offset(
        canvas.right - 20 / 23 * canvas.width,
        canvas.center.dy,
      );
      await tester.dragFrom(hour20, const Offset(300, 0));
      await tester.pump();
      expect(emitted.last.map((p) => p.hour).toList(), <int>[0, 7, 8, 21]);
    });

    testWidgets('tap selects; chip renames; keyboard temp and hour', (
      WidgetTester tester,
    ) async {
      final List<List<SukoonScenePointV47>> emitted =
          <List<SukoonScenePointV47>>[];
      await tester.pumpWidget(
        _app(
          SukoonDaySceneCurveV47(
            points: _scenePoints(),
            currentHour: 14,
            onChanged: emitted.add,
          ),
        ),
      );
      final Rect canvas = tester.getRect(
        find.byKey(const ValueKey<String>('day-scene-curve-canvas-v47')),
      );

      // Tap صباح at hour ٧: selection moves, nothing is emitted.
      await tester.tapAt(
        Offset(canvas.right - 7 / 23 * canvas.width, canvas.center.dy),
      );
      await tester.pump();
      expect(find.text('المحدد: صباح — الساعة ٧ — ٢٢٫٠°'), findsOneWidget);
      expect(emitted, isEmpty);

      // Keyboard: up/down temp, left is later in RTL, right earlier.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(emitted.last.firstWhere((p) => p.hour == 7).temp, 22.5);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(emitted.last.firstWhere((p) => p.hour == 7).temp, 22);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(emitted.last.map((p) => p.hour).toList(), <int>[0, 8, 14, 21]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(emitted.last.map((p) => p.hour).toList(), <int>[0, 7, 14, 21]);

      // Scene chip renames the selected point and is a 48px target.
      final Finder chip = find.byKey(
        const ValueKey<String>('scene-chip-v47-سهرة'),
      );
      expect(tester.getRect(chip).height, greaterThanOrEqualTo(48));
      await tester.tap(chip);
      await tester.pump();
      expect(emitted.last.firstWhere((p) => p.hour == 7).scene, 'سهرة');
      expect(find.text('المحدد: سهرة — الساعة ٧ — ٢٢٫٠°'), findsOneWidget);
    });
  });

  group('SukoonRangeCompare4V47', () {
    List<SukoonPeriodDataV47> periods() => const <SukoonPeriodDataV47>[
      SukoonPeriodDataV47(
        label: 'الحالية',
        samples: <double>[0, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 55],
      ),
      SukoonPeriodDataV47(
        label: 'السابقة',
        samples: <double>[5, 15, 25, 35, 45, 85, 95, 100, 0, 10, 90, 75],
      ),
      SukoonPeriodDataV47(
        label: 'قبلها',
        samples: <double>[50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50],
      ),
      SukoonPeriodDataV47(
        label: 'الأقدم',
        samples: <double>[10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10],
      ),
    ];

    testWidgets('four live counts; seeds never cross in RTL', (
      WidgetTester tester,
    ) async {
      final List<RangeValues> emitted = <RangeValues>[];
      await tester.pumpWidget(
        _app(
          SukoonRangeCompare4V47(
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
      // One legend row and count per period, computed from samples.
      expect(find.text('الحالية'), findsOneWidget);
      expect(find.text('السابقة'), findsOneWidget);
      expect(find.text('قبلها'), findsOneWidget);
      expect(find.text('الأقدم'), findsOneWidget);
      expect(find.text('داخل النطاق ٨ من ١٢'), findsOneWidget);
      expect(find.text('داخل النطاق ٤ من ١٢'), findsOneWidget);
      expect(find.text('داخل النطاق ١٢ من ١٢'), findsOneWidget);
      expect(find.text('داخل النطاق ٠ من ١٢'), findsOneWidget);

      final Rect track = tester.getRect(
        find.byKey(const ValueKey<String>('range-compare4-track-v47')),
      );
      // Start seed (٢٠) sits right of the end seed (٨٠) in RTL; drag
      // it far past its twin — it stops one step short, never crosses.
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

    testWidgets('end seed stops short; keyboard steps the focused seed', (
      WidgetTester tester,
    ) async {
      final List<RangeValues> emitted = <RangeValues>[];
      await tester.pumpWidget(
        _app(
          SukoonRangeCompare4V47(
            values: const RangeValues(20, 80),
            periods: periods(),
            onChanged: emitted.add,
            min: 0,
            max: 100,
          ),
        ),
      );
      final Rect track = tester.getRect(
        find.byKey(const ValueKey<String>('range-compare4-track-v47')),
      );
      final Offset endSeed = Offset(
        track.right - 0.8 * track.width,
        track.center.dy,
      );
      await tester.dragFrom(endSeed, const Offset(400, 0));
      await tester.pump();
      expect(emitted.last.start, 20);
      expect(emitted.last.end, 21);

      // The end seed kept focus from the drag: left is increase in RTL.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(emitted.last.end, 22);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(emitted.last.end, 21);
    });
  });

  group('SukoonRoomClimateMapV47', () {
    List<SukoonRoomClimateV47> rooms() => const <SukoonRoomClimateV47>[
      SukoonRoomClimateV47(
        id: 'living',
        name: 'المعيشة',
        light: 0.8,
        warmth: 0.6,
        sound: 0.4,
        temp: 24,
      ),
      SukoonRoomClimateV47(
        id: 'bed',
        name: 'النوم',
        light: 0.4,
        warmth: 0.3,
        sound: 0.2,
        temp: 21,
      ),
      SukoonRoomClimateV47(
        id: 'kitchen',
        name: 'المطبخ',
        light: 0.5,
        warmth: 0.5,
        sound: 0.6,
        temp: 25.5,
      ),
      SukoonRoomClimateV47(
        id: 'bath',
        name: 'الحمام',
        light: 0.2,
        warmth: 0.8,
        sound: 0.1,
        temp: 26,
      ),
    ];

    testWidgets('tap selects; drag light/warmth; sound/temp steppers', (
      WidgetTester tester,
    ) async {
      final List<String> selected = <String>[];
      final List<(String, SukoonRoomClimateV47)> changes =
          <(String, SukoonRoomClimateV47)>[];
      await tester.pumpWidget(
        _app(
          SukoonRoomClimateMapV47(
            rooms: rooms(),
            selectedId: 'living',
            onSelect: selected.add,
            onRoomChanged: (String id, SukoonRoomClimateV47 room) =>
                changes.add((id, room)),
          ),
        ),
      );
      expect(
        find.text('المعيشة — نور ٨٠٪ · دفء ٦٠٪ · صوت ٤٠٪ · حرارة ٢٤٫٠°'),
        findsOneWidget,
      );
      // Cell carries name, temperature and sound percent.
      expect(find.text('٢٤٫٠° · صوت ٤٠٪'), findsOneWidget);

      // Tap selects the bedroom by id.
      await tester.tap(find.byKey(const ValueKey<String>('room-climate-bed')));
      await tester.pump();
      expect(selected, <String>['bed']);
      expect(
        find.text('النوم — نور ٤٠٪ · دفء ٣٠٪ · صوت ٢٠٪ · حرارة ٢١٫٠°'),
        findsOneWidget,
      );

      // Vertical drag up inside the selected room: ٦٠px = +٠٫٥ light,
      // sound and temperature ride along untouched.
      final Offset bedCenter = tester.getCenter(
        find.byKey(const ValueKey<String>('room-climate-bed')),
      );
      await tester.dragFrom(bedCenter, const Offset(0, -60));
      await tester.pump();
      expect(changes.last.$1, 'bed');
      expect(changes.last.$2.light, closeTo(0.9, 0.001));
      expect(changes.last.$2.warmth, closeTo(0.3, 0.001));
      expect(changes.last.$2.sound, closeTo(0.2, 0.001));
      expect(changes.last.$2.temp, 21);

      // Horizontal drag toward the reading end (left in RTL): +٠٫٢ warmth.
      await tester.dragFrom(bedCenter, const Offset(-24, 0));
      await tester.pump();
      expect(changes.last.$2.light, closeTo(0.9, 0.001));
      expect(changes.last.$2.warmth, closeTo(0.5, 0.001));

      // Sound and temperature steppers step ٠٫٠٥ / ٠٫٥° and fire whole room.
      await tester.tap(
        find.byKey(const ValueKey<String>('room-sound-plus-v47')),
      );
      await tester.pump();
      expect(changes.last.$2.sound, closeTo(0.25, 0.001));

      await tester.tap(
        find.byKey(const ValueKey<String>('room-temp-plus-v47')),
      );
      await tester.pump();
      expect(changes.last.$2.temp, 21.5);
      expect(
        find.text('النوم — نور ٩٠٪ · دفء ٥٠٪ · صوت ٢٥٪ · حرارة ٢١٫٥°'),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('room-temp-minus-v47')),
      );
      await tester.pump();
      expect(changes.last.$2.temp, 21);

      await tester.tap(
        find.byKey(const ValueKey<String>('room-sound-minus-v47')),
      );
      await tester.pump();
      expect(changes.last.$2.sound, closeTo(0.2, 0.001));

      // Stepper labels are visible and targets at least ٤٨ tall.
      expect(find.text('حرارة +'), findsOneWidget);
      expect(find.text('صوت −'), findsOneWidget);
      final Rect stepper = tester.getRect(
        find.byKey(const ValueKey<String>('room-sound-plus-v47')),
      );
      expect(stepper.height, greaterThanOrEqualTo(48));
    });

    testWidgets('drag clamps at full light; empty plan rests calmly', (
      WidgetTester tester,
    ) async {
      final List<(String, SukoonRoomClimateV47)> changes =
          <(String, SukoonRoomClimateV47)>[];
      await tester.pumpWidget(
        _app(
          SukoonRoomClimateMapV47(
            rooms: rooms(),
            selectedId: 'living',
            onSelect: (_) {},
            onRoomChanged: (String id, SukoonRoomClimateV47 room) =>
                changes.add((id, room)),
          ),
        ),
      );
      final Offset livingCenter = tester.getCenter(
        find.byKey(const ValueKey<String>('room-climate-living')),
      );
      await tester.dragFrom(livingCenter, const Offset(0, -400));
      await tester.pump();
      expect(changes.last.$2.light, 1);
      expect(changes.last.$2.warmth, closeTo(0.6, 0.001));

      await tester.pumpWidget(
        _app(
          SukoonRoomClimateMapV47(
            rooms: const <SukoonRoomClimateV47>[],
            selectedId: '',
            onSelect: (_) {},
            onRoomChanged: (String id, SukoonRoomClimateV47 room) =>
                changes.add((id, room)),
          ),
        ),
      );
      expect(find.text('لا غرف على الخريطة بعد'), findsOneWidget);
      final int before = changes.length;
      await tester.tap(
        find.byKey(const ValueKey<String>('room-sound-plus-v47')),
      );
      await tester.pump();
      expect(changes.length, before);
    });
  });

  group('SukoonUndoIslandHistoryV47', () {
    testWidgets('mini history, swipe undo/redo, buttons target entries', (
      WidgetTester tester,
    ) async {
      final List<String> undone = <String>[];
      final List<String> redone = <String>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoIslandHistoryV47(
            entries: const <SukoonUndoEntryV47>[
              SukoonUndoEntryV47(id: 'a', title: 'حذف ملف'),
              SukoonUndoEntryV47(id: 'b', title: 'نقل صورة', undone: true),
              SukoonUndoEntryV47(id: 'c', title: 'تعديل الاسم'),
              SukoonUndoEntryV47(id: 'd', title: 'أرشفة محادثة', undone: true),
            ],
            onUndo: undone.add,
            onRedo: redone.add,
          ),
        ),
      );

      // Last active is c; two remain undoable; island is ٩٢٪ wide.
      expect(find.text('آخر إجراء: تعديل الاسم'), findsOneWidget);
      expect(find.textContaining('المتبقي للتراجع: ٢'), findsOneWidget);
      expect(find.text('اسحب للتراجع المتسلسل'), findsOneWidget);
      final Rect island = tester.getRect(
        find.byKey(const ValueKey<String>('undo-island-history-v47')),
      );
      expect(island.width, closeTo(350 * 0.92, 1));

      // Mini history shows only the last three entries; undone rows
      // are struck through, active rows are not.
      expect(find.text('حذف ملف'), findsNothing);
      expect(find.text('نقل صورة'), findsOneWidget);
      expect(find.text('أرشفة محادثة'), findsOneWidget);
      final Text undoneRow = tester.widget<Text>(
        find.byKey(const ValueKey<String>('undo-history-row-v47-d')),
      );
      expect(undoneRow.style!.decoration, TextDecoration.lineThrough);
      final Text activeRow = tester.widget<Text>(
        find.byKey(const ValueKey<String>('undo-history-row-v47-c')),
      );
      expect(activeRow.style!.decoration, TextDecoration.none);

      // Swipe toward the reading end (left in RTL) undoes once per
      // drag, however far the drag travels.
      await tester.drag(
        find.byKey(const ValueKey<String>('undo-island-history-v47')),
        const Offset(-200, 0),
      );
      await tester.pump();
      expect(undone, <String>['c']);

      // Swipe toward the reading start (right in RTL) redoes the most
      // recent undone entry.
      await tester.drag(
        find.byKey(const ValueKey<String>('undo-island-history-v47')),
        const Offset(80, 0),
      );
      await tester.pump();
      expect(redone, <String>['d']);

      // Buttons target the same entries.
      await tester.tap(
        find.byKey(const ValueKey<String>('undo-island-undo-v47')),
      );
      await tester.pump();
      expect(undone, <String>['c', 'c']);
      await tester.tap(
        find.byKey(const ValueKey<String>('undo-island-redo-v47')),
      );
      await tester.pump();
      expect(redone, <String>['d', 'd']);
    });

    testWidgets('all undone and empty rest calmly, buttons honest', (
      WidgetTester tester,
    ) async {
      final List<String> undone = <String>[];
      final List<String> redone = <String>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoIslandHistoryV47(
            entries: const <SukoonUndoEntryV47>[
              SukoonUndoEntryV47(id: 'a', title: 'حذف ملف', undone: true),
              SukoonUndoEntryV47(id: 'c', title: 'تعديل الاسم', undone: true),
            ],
            onUndo: undone.add,
            onRedo: redone.add,
          ),
        ),
      );
      expect(find.text('لا إجراء نشط'), findsOneWidget);
      // Undo button and undo swipe are both inert; redo targets c.
      await tester.tap(find.text('تراجع'));
      await tester.drag(
        find.byKey(const ValueKey<String>('undo-island-history-v47')),
        const Offset(-80, 0),
      );
      await tester.pump();
      expect(undone, isEmpty);
      await tester.tap(find.text('إعادة'));
      await tester.pump();
      expect(redone, <String>['c']);

      await tester.pumpWidget(
        _app(
          SukoonUndoIslandHistoryV47(
            entries: const <SukoonUndoEntryV47>[],
            onUndo: undone.add,
            onRedo: redone.add,
          ),
        ),
      );
      expect(find.text('لا إجراءات للتراجع'), findsOneWidget);
      await tester.tap(find.text('تراجع'));
      await tester.tap(find.text('إعادة'));
      await tester.drag(
        find.byKey(const ValueKey<String>('undo-island-history-v47')),
        const Offset(-80, 0),
      );
      await tester.pump();
      expect(undone, isEmpty);
      expect(redone, <String>['c']);
    });
  });
}
