import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v42/sukoon_controls_v42.dart';
import 'package:sukoon_ui/src/sukoon/v43/sukoon_controls_v43.dart';

// Sukoon UI v43 controls gen 4 — gesture tests for the triple climate
// dial (ring chosen by radius, snapped/clamped triple), the range
// slider + exact-entry bottom sheet (draft stepping, confirm applies),
// the quad scene preview (preview follows tap/drag immediately), the
// seed undo (flight to island, undo flies back, reduced motion), and
// the audit gate.

Widget _app(Widget child, {double width = 350, bool reduced = false}) {
  return MaterialApp(
    builder: (BuildContext context, Widget? built) {
      Widget wrapped = Directionality(
        textDirection: TextDirection.rtl,
        child: built!,
      );
      if (reduced) {
        wrapped = MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: wrapped,
        );
      }
      return wrapped;
    },
    home: Scaffold(
      body: Center(
        child: SizedBox(width: width, child: child),
      ),
    ),
  );
}

void main() {
  group('SukoonControlAuditV43', () {
    test('version stamp and audit clears the ship gate', () {
      expect(sukoonControlsV43Version, '43.0.0');
      expect(SukoonControlAuditV43.controlNames, hasLength(4));
      expect(SukoonControlAuditV43.check().passed, isTrue);
      expect(SukoonControlAuditV43.passes, isTrue);
    });
  });

  group('SukoonTripleDialV43', () {
    testWidgets('dragging the outer ring changes temperature only; '
        'dragging the inner ring changes air quality only', (
      WidgetTester tester,
    ) async {
      double temperature = 23;
      double humidity = 50;
      double airQuality = 50;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonTripleDialV43(
                temperature: temperature,
                humidity: humidity,
                airQuality: airQuality,
                onChanged: (double t, double h, double a) => setState(() {
                  temperature = t;
                  humidity = h;
                  airQuality = a;
                }),
              );
            },
          ),
          width: 256,
        ),
      );

      // Centre reads Arabic-Indic temperature + humidity/air line.
      expect(find.text('٢٣°'), findsOneWidget);
      expect(find.textContaining('رطوبة ٥٠٪'), findsOneWidget);
      expect(find.textContaining('هواء ٥٠'), findsOneWidget);

      final Offset center = tester.getCenter(find.byType(SukoonTripleDialV43));

      // Outer ring (radius 108): top is the middle (٢٣°), drag to the
      // right point — fraction 225/270, snapped to ٢٧٫٥°.
      TestGesture gesture = await tester.startGesture(
        center + const Offset(0, -108),
      );
      await gesture.moveTo(center + const Offset(108, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();

      expect(temperature, 27.5);
      expect(humidity, 50);
      expect(airQuality, 50);
      expect(find.text('٢٧٫٥°'), findsOneWidget);

      // Inner ring (radius 56): drag from top to the left point —
      // fraction 45/270, air quality ٥٠ → ١٧, the rest untouched.
      gesture = await tester.startGesture(center + const Offset(0, -56));
      await gesture.moveTo(center + const Offset(-56, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();

      expect(airQuality, 17);
      expect(temperature, 27.5);
      expect(humidity, 50);
      expect(find.textContaining('هواء ١٧'), findsOneWidget);
    });

    testWidgets('middle ring drag clamps humidity to its range', (
      WidgetTester tester,
    ) async {
      double humidity = 50;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonTripleDialV43(
                temperature: 23,
                humidity: humidity,
                airQuality: 50,
                onChanged: (double t, double h, double a) =>
                    setState(() => humidity = h),
              );
            },
          ),
          width: 256,
        ),
      );
      final Offset center = tester.getCenter(find.byType(SukoonTripleDialV43));
      // Middle ring (radius 82) into the bottom dead zone past the
      // maximum end: clamps to ٨٠٪.
      final TestGesture gesture = await tester.startGesture(
        center + const Offset(0, -82),
      );
      await gesture.moveTo(center + const Offset(40, 72));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(humidity, 80);
    });
  });

  group('SukoonRangeSheetV43', () {
    testWidgets('value row opens the sheet; stepper edits the draft; '
        'confirm applies and closes', (WidgetTester tester) async {
      SukoonRangeV42 value = const SukoonRangeV42(20, 80);
      int changes = 0;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRangeSheetV43(
                value: value,
                label: 'السعر',
                unit: 'جنيه',
                onChanged: (SukoonRangeV42 v) => setState(() {
                  value = v;
                  changes++;
                }),
              );
            },
          ),
        ),
      );

      expect(find.byType(SukoonRangeSliderV42), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('range-sheet')), findsNothing);

      await tester.tap(find.byKey(const ValueKey<String>('range-value-row')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey<String>('range-sheet')), findsOneWidget);

      // Step the start bound up once (٢٠ → ٢١): draft only, the parent
      // value has not moved yet.
      await tester.tap(find.bySemanticsLabel('زيادة البداية'));
      await tester.pumpAndSettle();
      expect(value, const SukoonRangeV42(20, 80));
      expect(changes, 0);
      expect(find.textContaining('٢١ – ٨٠ جنيه'), findsWidgets);

      // Step the end bound down once (٨٠ → ٧٩), then confirm.
      await tester.tap(find.bySemanticsLabel('إنقاص النهاية'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-confirm')),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey<String>('range-sheet')), findsNothing);
      expect(value, const SukoonRangeV42(21, 79));
      expect(changes, 1);
    });

    testWidgets('dismissing the sheet discards the draft', (
      WidgetTester tester,
    ) async {
      SukoonRangeV42 value = const SukoonRangeV42(20, 80);
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRangeSheetV43(
                value: value,
                label: 'السعر',
                onChanged: (SukoonRangeV42 v) => setState(() => value = v),
              );
            },
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey<String>('range-value-row')));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('زيادة البداية'));
      await tester.pumpAndSettle();
      // Tap the barrier above the sheet.
      await tester.tapAt(const Offset(400, 60));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey<String>('range-sheet')), findsNothing);
      expect(value, const SukoonRangeV42(20, 80));
    });
  });

  group('SukoonQuadScenePreviewV43', () {
    const List<SukoonSceneV43> scenes = <SukoonSceneV43>[
      SukoonSceneV43(
        name: 'فجر',
        temperature: 22,
        humidity: 55,
        brightness: 40,
      ),
      SukoonSceneV43(
        name: 'صباح',
        temperature: 24.5,
        humidity: 50,
        brightness: 80,
      ),
      SukoonSceneV43(
        name: 'مساء',
        temperature: 26,
        humidity: 45,
        brightness: 60,
      ),
      SukoonSceneV43(
        name: 'ليل',
        temperature: 20,
        humidity: 65,
        brightness: 15,
      ),
    ];

    testWidgets('tap updates the preview immediately, drag follows too', (
      WidgetTester tester,
    ) async {
      int selected = 0;
      final List<int> reported = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonQuadScenePreviewV43(
            scenes: scenes,
            selected: selected,
            onChanged: (int i) {
              selected = i;
              reported.add(i);
            },
          ),
        ),
      );

      final Finder preview = find.byKey(
        const ValueKey<String>('quad-scene-preview'),
      );
      expect(preview, findsOneWidget);
      expect(
        find.descendant(of: preview, matching: find.text('٢٢°')),
        findsWidgets,
      );
      expect(
        find.descendant(of: preview, matching: find.text('٥٥٪')),
        findsOneWidget,
      );

      // Tap «مساء» on the switch. The parent never rebuilds (selected
      // is only recorded), yet the preview already shows the scene.
      await tester.tap(find.text('مساء'));
      await tester.pump();
      expect(reported, <int>[2]);
      expect(
        find.descendant(of: preview, matching: find.text('٢٦°')),
        findsWidgets,
      );
      expect(
        find.descendant(of: preview, matching: find.text('٤٥٪')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: preview, matching: find.text('٦٠٪')),
        findsOneWidget,
      );

      // Drag across the switch to the last segment (left in RTL):
      // «ليل» takes over the preview.
      final Rect switchRect = tester.getRect(find.byType(SukoonQuadSwitchV42));
      final double segW = switchRect.width / 4;
      Offset stopCenter(int i) =>
          Offset(switchRect.right - (i + 0.5) * segW, switchRect.center.dy);
      final TestGesture gesture = await tester.startGesture(stopCenter(0));
      for (int i = 1; i <= 10; i++) {
        await gesture.moveTo(
          Offset.lerp(stopCenter(0), stopCenter(3), i / 10)!,
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pump();
      expect(reported.last, 3);
      expect(
        find.descendant(of: preview, matching: find.text('٢٠°')),
        findsWidgets,
      );
      expect(
        find.descendant(of: preview, matching: find.text('١٥٪')),
        findsOneWidget,
      );
    });
  });

  group('SukoonSeedUndoV43', () {
    testWidgets('tap confirms after the flight and shows the undo row; '
        'undo flies back, fires, and restores the initial state', (
      WidgetTester tester,
    ) async {
      int confirmed = 0;
      int undone = 0;
      await tester.pumpWidget(
        _app(
          SukoonSeedUndoV43(
            label: 'حذف الملفات',
            confirmMessage: 'تم حذف ٣ ملفات',
            onConfirm: () => confirmed++,
            onUndo: () => undone++,
          ),
          width: 320,
        ),
      );

      final Finder undoButton = find.byKey(
        const ValueKey<String>('seed-undo-button'),
      );
      expect(undoButton, findsNothing);

      await tester.tap(find.text('حذف الملفات'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(confirmed, 0); // seed still in flight
      expect(undoButton, findsNothing);

      await tester.pump(const Duration(milliseconds: 700));
      expect(confirmed, 1);
      expect(undoButton, findsOneWidget);
      expect(find.text('تراجع'), findsOneWidget);
      // The message row persists under the button (the island copy is
      // transient), so at least one message is on screen.
      expect(find.text('تم حذف ٣ ملفات'), findsWidgets);

      await tester.tap(undoButton);
      await tester.pump(const Duration(milliseconds: 100));
      expect(undone, 0); // seed on its way back
      await tester.pump(const Duration(milliseconds: 700));
      expect(undone, 1);
      expect(undoButton, findsNothing);
      expect(confirmed, 1);

      // Let the island finish its hold and dismiss itself.
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('تم حذف ٣ ملفات'), findsNothing);
    });

    testWidgets('reduced motion: no flight, confirm and undo land '
        'immediately', (WidgetTester tester) async {
      int confirmed = 0;
      int undone = 0;
      await tester.pumpWidget(
        _app(
          SukoonSeedUndoV43(
            label: 'حذف الملفات',
            confirmMessage: 'تم حذف ٣ ملفات',
            onConfirm: () => confirmed++,
            onUndo: () => undone++,
          ),
          width: 320,
          reduced: true,
        ),
      );

      await tester.tap(find.text('حذف الملفات'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(confirmed, 1);
      final Finder undoButton = find.byKey(
        const ValueKey<String>('seed-undo-button'),
      );
      expect(undoButton, findsOneWidget);

      await tester.tap(undoButton);
      await tester.pump();
      expect(undone, 1);
      expect(undoButton, findsNothing);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });
  });
}
