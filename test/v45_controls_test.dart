import 'package:flutter/material.dart' hide RangeValues;
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/range_slider_parts.dart' show RangeValues;
import 'package:sukoon_ui/src/sukoon/v43/sukoon_controls_v43.dart';
import 'package:sukoon_ui/src/sukoon/v45/sukoon_controls_v45.dart';

// Sukoon UI v45 controls gen 6 — gesture tests for the day-curve dial
// (one ring drag fires only that ring's callback, 24h strip below),
// the range compare (seeds never cross in RTL, in-range counts for
// both periods recomputed from data, legend, custom format), the
// multi-room map (tap selects by id, re-tap is quiet), the undo
// history sheet (selective undo fires one id, row settles undone),
// and the audit gate.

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

void main() {
  group('SukoonControlAuditV45', () {
    test('version stamp and audit clears the identity gate', () {
      expect(sukoonControlsV45Version, '45.0.0');
      expect(SukoonControlAuditV45.controlNames, hasLength(4));
      expect(SukoonControlAuditV45.check().passed, isTrue);
      expect(
        SukoonControlAuditV45.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isTrue,
      );
      // Each identity violation fails the gate on its own.
      expect(
        SukoonControlAuditV45.passes(
          accentCount: 2,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isFalse,
      );
      expect(
        SukoonControlAuditV45.passes(
          accentCount: 1,
          glow: true,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isFalse,
      );
      expect(
        SukoonControlAuditV45.passes(
          accentCount: 1,
          glow: false,
          gradientText: true,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isFalse,
      );
      expect(
        SukoonControlAuditV45.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: true,
          minTouchTarget: 48,
        ),
        isFalse,
      );
      expect(
        SukoonControlAuditV45.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 44,
        ),
        isFalse,
      );
    });

    test('data classes carry their fields and compare by value', () {
      const SukoonDayPointV45 point = SukoonDayPointV45(hour: 14, temp: 31);
      expect(point.hour, 14);
      expect(point.temp, 31);
      expect(point, const SukoonDayPointV45(hour: 14, temp: 31));

      const SukoonRoomV45 room = SukoonRoomV45(
        id: 'living',
        name: 'المعيشة',
        light: 0.8,
        warmth: 0.6,
      );
      expect(room.light, 0.8);
      expect(room.warmth, 0.6);

      const SukoonUndoEntryV45 entry = SukoonUndoEntryV45(
        id: 'a',
        title: 'حذف ٣ ملفات',
        detail: 'قبل ساعة',
      );
      expect(entry.undone, isFalse);
      expect(entry.copyWith(undone: true).undone, isTrue);
      expect(entry.copyWith(undone: true), isNot(entry));
    });
  });

  group('SukoonDayCurveDialV45', () {
    const List<SukoonDayPointV45> dayCurve = <SukoonDayPointV45>[
      SukoonDayPointV45(hour: 0, temp: 19),
      SukoonDayPointV45(hour: 6, temp: 18),
      SukoonDayPointV45(hour: 12, temp: 29),
      SukoonDayPointV45(hour: 14, temp: 31),
      SukoonDayPointV45(hour: 18, temp: 26),
      SukoonDayPointV45(hour: 23, temp: 20),
    ];

    testWidgets('ring drag changes only that value; strip below', (
      WidgetTester tester,
    ) async {
      double temp = 23;
      double humidity = 50;
      double air = 50;
      final List<String> fired = <String>[];
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonDayCurveDialV45(
                temp: temp,
                humidity: humidity,
                air: air,
                onTemp: (double v) => setState(() {
                  temp = v;
                  fired.add('temp');
                }),
                onHumidity: (double v) => setState(() {
                  humidity = v;
                  fired.add('humidity');
                }),
                onAir: (double v) => setState(() {
                  air = v;
                  fired.add('air');
                }),
                dayCurve: dayCurve,
              );
            },
          ),
        ),
      );

      expect(find.byType(SukoonTripleDialV43), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('day-curve-strip')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('day-curve-canvas')),
        findsOneWidget,
      );
      expect(find.text('حرارة اليوم'), findsOneWidget);
      expect(find.text('٠'), findsOneWidget);
      expect(find.text('٢٣'), findsOneWidget);

      // Drag the temperature ring (outer, radius 108) from the top to
      // the right point: ٢٣° → ٢٧٫٥°, the other rings untouched.
      final Offset center = tester.getCenter(find.byType(SukoonTripleDialV43));
      TestGesture gesture = await tester.startGesture(
        center + const Offset(0, -108),
      );
      await gesture.moveTo(center + const Offset(108, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(temp, 27.5);
      expect(humidity, 50);
      expect(air, 50);
      expect(fired, <String>['temp']);

      // Drag the humidity ring (middle, radius 82) the same way:
      // ٥٠٪ → ٧٠٪, temperature and air untouched.
      fired.clear();
      gesture = await tester.startGesture(center + const Offset(0, -82));
      await gesture.moveTo(center + const Offset(82, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(humidity, 70);
      expect(temp, 27.5);
      expect(air, 50);
      expect(fired, <String>['humidity']);
    });

    testWidgets('empty day curve rests calmly under the dial', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _app(
          SukoonDayCurveDialV45(
            temp: 23,
            humidity: 50,
            air: 50,
            onTemp: (_) {},
            onHumidity: (_) {},
            onAir: (_) {},
            dayCurve: const <SukoonDayPointV45>[],
          ),
        ),
      );
      expect(
        find.byKey(const ValueKey<String>('day-curve-strip')),
        findsOneWidget,
      );
      expect(find.text('حرارة اليوم'), findsOneWidget);
    });
  });

  group('SukoonRangeCompareV45', () {
    const List<double> current = <double>[
      5,
      15,
      25,
      35,
      45,
      55,
      65,
      75,
      85,
      95,
    ];
    const List<double> previous = <double>[
      10,
      20,
      30,
      40,
      50,
      60,
      70,
      80,
      90,
      100,
    ];

    testWidgets('seeds never cross; counts follow the data (RTL)', (
      WidgetTester tester,
    ) async {
      RangeValues values = const RangeValues(20, 80);
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRangeCompareV45(
                min: 0,
                max: 100,
                values: values,
                onChanged: (RangeValues v) => setState(() => values = v),
                current: current,
                previous: previous,
              );
            },
          ),
        ),
      );

      expect(
        find.byKey(const ValueKey<String>('range-compare-curve')),
        findsOneWidget,
      );
      expect(find.text('٢٠ – ٨٠'), findsOneWidget);
      expect(find.text('الحالية'), findsOneWidget);
      expect(find.text('السابقة'), findsOneWidget);
      // ٢٠–٨٠ holds ٢٥..٧٥ of current (٦) and ٢٠..٨٠ of previous (٧).
      expect(
        find.text('الحالية: ٦ من ١٠ داخل النطاق · السابقة: ٧ من ١٠'),
        findsOneWidget,
      );

      // RTL: start (٢٠) sits right of centre, end (٨٠) left of it.
      // Drag start all the way to the left edge, past end.
      final Rect track = tester.getRect(
        find.byKey(const ValueKey<String>('range-compare-track')),
      );
      final Offset startAt = Offset(
        track.right - 0.2 * track.width,
        track.center.dy,
      );
      TestGesture gesture = await tester.startGesture(startAt);
      for (int i = 1; i <= 10; i++) {
        await gesture.moveTo(
          Offset.lerp(
            startAt,
            Offset(track.left + 4, track.center.dy),
            i / 10,
          )!,
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pump();

      expect(values.end, 80);
      expect(values.start, 79); // one step of daylight, never crossed
      expect(values.start, lessThan(values.end));
      // ٧٩–٨٠ holds none of current and only ٨٠ of previous.
      expect(
        find.text('الحالية: ٠ من ١٠ داخل النطاق · السابقة: ١ من ١٠'),
        findsOneWidget,
      );

      // Drag end back toward the right edge, past start: it clamps at
      // start + one step, so the pair stays ordered.
      final Offset endAt = Offset(
        track.right - 0.8 * track.width,
        track.center.dy,
      );
      gesture = await tester.startGesture(endAt);
      for (int i = 1; i <= 10; i++) {
        await gesture.moveTo(
          Offset.lerp(endAt, Offset(track.right - 4, track.center.dy), i / 10)!,
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pump();
      expect(values.start, 79);
      expect(values.end, 80);
      expect(values.start, lessThan(values.end));
    });

    testWidgets('custom labels and format render', (WidgetTester tester) async {
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareV45(
            min: 0,
            max: 100,
            values: const RangeValues(20, 80),
            onChanged: (_) {},
            current: current,
            previous: previous,
            currentLabel: 'هذا الشهر',
            previousLabel: 'الشهر الماضي',
            format: (double v) => '${v.round()} جنيه',
          ),
        ),
      );
      expect(find.text('20 جنيه – 80 جنيه'), findsOneWidget);
      expect(find.text('هذا الشهر'), findsOneWidget);
      expect(find.text('الشهر الماضي'), findsOneWidget);
      expect(
        find.text('هذا الشهر: ٦ من ١٠ داخل النطاق · الشهر الماضي: ٧ من ١٠'),
        findsOneWidget,
      );
    });
  });

  group('SukoonMultiRoomMapV45', () {
    const List<SukoonRoomV45> rooms = <SukoonRoomV45>[
      SukoonRoomV45(id: 'living', name: 'المعيشة', light: 0.8, warmth: 0.6),
      SukoonRoomV45(id: 'kitchen', name: 'المطبخ', light: 0.9, warmth: 0.4),
      SukoonRoomV45(id: 'bedroom', name: 'النوم', light: 0.2, warmth: 0.85),
      SukoonRoomV45(id: 'office', name: 'المكتب', light: 0.65, warmth: 0.3),
    ];

    testWidgets('tap selects the room by id; re-tap stays quiet', (
      WidgetTester tester,
    ) async {
      String selectedId = 'living';
      final List<String> reported = <String>[];
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonMultiRoomMapV45(
                rooms: rooms,
                selectedId: selectedId,
                onSelected: (String id) => setState(() {
                  selectedId = id;
                  reported.add(id);
                }),
              );
            },
          ),
        ),
      );

      expect(
        find.byKey(const ValueKey<String>('multi-room-map')),
        findsOneWidget,
      );
      for (final SukoonRoomV45 room in rooms) {
        expect(find.text(room.name), findsOneWidget);
      }
      expect(
        find.bySemanticsLabel('غرفة المطبخ، إضاءة ٩٠٪، دفء ٤٠٪'),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('multi-room-kitchen')),
      );
      await tester.pump();
      expect(selectedId, 'kitchen');
      expect(reported, <String>['kitchen']);

      // Tapping the already-selected room reports nothing new.
      await tester.tap(
        find.byKey(const ValueKey<String>('multi-room-kitchen')),
      );
      await tester.pump();
      expect(reported, <String>['kitchen']);

      await tester.tap(
        find.byKey(const ValueKey<String>('multi-room-bedroom')),
      );
      await tester.pump();
      expect(selectedId, 'bedroom');
      expect(reported, <String>['kitchen', 'bedroom']);
    });

    testWidgets('empty plan rests calmly', (WidgetTester tester) async {
      await tester.pumpWidget(
        _app(
          SukoonMultiRoomMapV45(
            rooms: const <SukoonRoomV45>[],
            selectedId: '',
            onSelected: (_) {},
          ),
        ),
      );
      expect(find.text('لا غرف على الخريطة بعد'), findsOneWidget);
    });
  });

  group('SukoonUndoHistorySheetV45', () {
    const List<SukoonUndoEntryV45> entries = <SukoonUndoEntryV45>[
      SukoonUndoEntryV45(id: 'a', title: 'حذف ٣ ملفات', detail: 'قبل ساعة'),
      SukoonUndoEntryV45(
        id: 'b',
        title: 'نقل صورة إلى الألبوم',
        detail: 'قبل ساعتين',
      ),
      SukoonUndoEntryV45(
        id: 'c',
        title: 'أرشفة محادثة',
        detail: 'أمس',
        undone: true,
      ),
    ];

    testWidgets('selective undo fires one id and settles that row', (
      WidgetTester tester,
    ) async {
      final List<String> undone = <String>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoHistorySheetV45(entries: entries, onUndoEntry: undone.add),
        ),
      );

      expect(
        find.byKey(const ValueKey<String>('undo-history-sheet')),
        findsOneWidget,
      );
      expect(find.text('سجل التراجع'), findsOneWidget);
      expect(find.text('٢ قابلة للتراجع'), findsOneWidget);
      // The already-undone entry rests struck with «تم التراجع» and
      // offers no button.
      expect(find.text('تم التراجع'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('undo-history-undo-c')),
        findsNothing,
      );

      // Undo the middle entry only: its id fires, its row settles,
      // the first entry keeps its button.
      await tester.tap(
        find.byKey(const ValueKey<String>('undo-history-undo-b')),
      );
      await tester.pump();
      expect(undone, <String>['b']);
      expect(find.text('تم التراجع'), findsNWidgets(2));
      expect(find.text('١ قابلة للتراجع'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('undo-history-undo-b')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey<String>('undo-history-undo-a')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('undo-history-undo-a')),
      );
      await tester.pump();
      expect(undone, <String>['b', 'a']);
      expect(find.text('٠ قابلة للتراجع'), findsOneWidget);
    });

    testWidgets('empty history rests calmly', (WidgetTester tester) async {
      await tester.pumpWidget(
        _app(
          SukoonUndoHistorySheetV45(
            entries: const <SukoonUndoEntryV45>[],
            onUndoEntry: (_) {},
          ),
        ),
      );
      expect(find.text('لا إجراءات في السجل بعد'), findsOneWidget);
    });
  });
}
