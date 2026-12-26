import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v43/sukoon_controls_v43.dart';
import 'package:sukoon_ui/src/sukoon/v44/sukoon_controls_v44.dart';

// Sukoon UI v44 controls gen 5 — gesture tests for the scheduled dial
// (ledger rows toggle their slot, dial reports the record), the range
// distribution (seeds never cross in RTL, sheet draft confirm/discard),
// the quad scene room (map preview follows the switch same frame), the
// seed undo stack (last action + count, undo order, optimistic pop,
// empty state, redo), and the audit gate.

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
  group('SukoonControlAuditV44', () {
    test('version stamp and audit clears the identity gate', () {
      expect(sukoonControlsV44Version, '44.0.0');
      expect(SukoonControlAuditV44.controlNames, hasLength(4));
      expect(SukoonControlAuditV44.check().passed, isTrue);
      expect(
        SukoonControlAuditV44.passes(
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
        SukoonControlAuditV44.passes(
          accentCount: 2,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isFalse,
      );
      expect(
        SukoonControlAuditV44.passes(
          accentCount: 1,
          glow: true,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isFalse,
      );
      expect(
        SukoonControlAuditV44.passes(
          accentCount: 1,
          glow: false,
          gradientText: true,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isFalse,
      );
      expect(
        SukoonControlAuditV44.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: true,
          minTouchTarget: 48,
        ),
        isFalse,
      );
      expect(
        SukoonControlAuditV44.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 44,
        ),
        isFalse,
      );
    });

    test('schedule slot time label and copyWith', () {
      const SukoonScheduleSlotV44 slot = SukoonScheduleSlotV44(
        hour: 6,
        minute: 30,
        scene: 'فجر',
        label: 'إيقاظ',
      );
      expect(slot.timeLabel, '٠٦:٣٠');
      expect(slot.enabled, isTrue);
      final SukoonScheduleSlotV44 off = slot.copyWith(enabled: false);
      expect(off.enabled, isFalse);
      expect(off.timeLabel, '٠٦:٣٠');
      expect(off, isNot(slot));
    });
  });

  group('SukoonScheduledDialV44', () {
    testWidgets('ledger row toggles its slot; dial reports the record', (
      WidgetTester tester,
    ) async {
      List<SukoonScheduleSlotV44> schedule = const <SukoonScheduleSlotV44>[
        SukoonScheduleSlotV44(
          hour: 6,
          minute: 30,
          scene: 'فجر',
          label: 'إيقاظ',
        ),
        SukoonScheduleSlotV44(
          hour: 18,
          minute: 0,
          scene: 'مساء',
          label: 'عودة',
        ),
        SukoonScheduleSlotV44(
          hour: 23,
          minute: 15,
          scene: 'ليل',
          label: 'نوم',
          enabled: false,
        ),
      ];
      (double, double, double)? dial;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonScheduledDialV44(
                temperature: 23,
                humidity: 50,
                airQuality: 50,
                schedule: schedule,
                onDialChanged: ((double, double, double) v) =>
                    setState(() => dial = v),
                onScheduleChanged: (List<SukoonScheduleSlotV44> v) =>
                    setState(() => schedule = v),
              );
            },
          ),
        ),
      );

      expect(find.byType(SukoonTripleDialV43), findsOneWidget);
      expect(find.text('٠٦:٣٠'), findsOneWidget);
      expect(find.text('٢ من ٣ مفعّلة'), findsOneWidget);

      // Disarm the first slot.
      await tester.tap(
        find.byKey(const ValueKey<String>('scheduled-dial-row-0')),
      );
      await tester.pump();
      expect(schedule[0].enabled, isFalse);
      expect(schedule[1].enabled, isTrue);
      expect(schedule[2].enabled, isFalse);
      expect(find.text('١ من ٣ مفعّلة'), findsOneWidget);

      // Arm the night slot.
      await tester.tap(
        find.byKey(const ValueKey<String>('scheduled-dial-row-2')),
      );
      await tester.pump();
      expect(schedule[2].enabled, isTrue);
      expect(find.text('٢ من ٣ مفعّلة'), findsOneWidget);

      // Drag the temperature ring (outer, radius 108) from the top to
      // the right point: ٢٣° → ٢٧٫٥°, the rest untouched.
      final Offset center = tester.getCenter(find.byType(SukoonTripleDialV43));
      final TestGesture gesture = await tester.startGesture(
        center + const Offset(0, -108),
      );
      await gesture.moveTo(center + const Offset(108, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(dial, (27.5, 50.0, 50.0));
    });

    testWidgets('empty schedule rests calmly under the dial', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _app(
          SukoonScheduledDialV44(
            temperature: 23,
            humidity: 50,
            airQuality: 50,
            schedule: const <SukoonScheduleSlotV44>[],
            onDialChanged: (_) {},
            onScheduleChanged: (_) {},
          ),
        ),
      );
      expect(find.textContaining('لا مواعيد مجدولة'), findsOneWidget);
    });
  });

  group('SukoonRangeDistributionV44', () {
    const List<int> distribution = <int>[2, 5, 9, 14, 20, 16, 11, 7, 4, 2];

    testWidgets('seeds never cross: dragging low past high clamps one '
        'step short (RTL)', (WidgetTester tester) async {
      double low = 20;
      double high = 80;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRangeDistributionV44(
                min: 0,
                max: 100,
                low: low,
                high: high,
                distribution: distribution,
                unit: 'جنيه',
                onChanged: ((double, double) v) => setState(() {
                  low = v.$1;
                  high = v.$2;
                }),
              );
            },
          ),
        ),
      );

      expect(
        find.byKey(const ValueKey<String>('range-distribution-curve')),
        findsOneWidget,
      );
      expect(find.text('٢٠ – ٨٠ جنيه'), findsOneWidget);

      // RTL: low (٢٠) sits right of centre, high (٨٠) left of it.
      // Drag low all the way to the left edge, past high.
      final Rect track = tester.getRect(
        find.byKey(const ValueKey<String>('range-distribution-track')),
      );
      final Offset lowAt = Offset(
        track.right - 0.2 * track.width,
        track.center.dy,
      );
      TestGesture gesture = await tester.startGesture(lowAt);
      for (int i = 1; i <= 10; i++) {
        await gesture.moveTo(
          Offset.lerp(lowAt, Offset(track.left + 4, track.center.dy), i / 10)!,
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pump();

      expect(high, 80);
      expect(low, 79); // one step of daylight, never crossed
      expect(low, lessThan(high));
      expect(find.text('٧٩ – ٨٠ جنيه'), findsOneWidget);

      // Drag high back toward the right edge, past low: it clamps at
      // low + one step, so the pair stays ordered.
      final Offset highAt = Offset(
        track.right - 0.8 * track.width,
        track.center.dy,
      );
      gesture = await tester.startGesture(highAt);
      for (int i = 1; i <= 10; i++) {
        await gesture.moveTo(
          Offset.lerp(
            highAt,
            Offset(track.right - 4, track.center.dy),
            i / 10,
          )!,
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pump();
      expect(low, 79);
      expect(high, 80);
      expect(low, lessThan(high));
    });

    testWidgets('sheet edits a draft: discard leaves the range, '
        'confirm applies it', (WidgetTester tester) async {
      double low = 20;
      double high = 80;
      int changes = 0;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRangeDistributionV44(
                min: 0,
                max: 100,
                low: low,
                high: high,
                distribution: distribution,
                unit: 'جنيه',
                onChanged: ((double, double) v) => setState(() {
                  low = v.$1;
                  high = v.$2;
                  changes++;
                }),
              );
            },
          ),
        ),
      );

      // Open, step the draft low up once, discard: nothing moves.
      await tester.tap(
        find.byKey(const ValueKey<String>('range-distribution-edit')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-distribution-sheet')),
        findsOneWidget,
      );
      await tester.tap(find.bySemanticsLabel('زيادة البداية'));
      await tester.pumpAndSettle();
      expect(low, 20);
      expect(changes, 0);
      expect(find.textContaining('٢١ – ٨٠ جنيه'), findsWidgets);

      await tester.tap(
        find.byKey(const ValueKey<String>('range-distribution-discard')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-distribution-sheet')),
        findsNothing,
      );
      expect(low, 20);
      expect(high, 80);
      expect(changes, 0);

      // Reopen, step the draft high down once, confirm: applied once.
      await tester.tap(
        find.byKey(const ValueKey<String>('range-distribution-edit')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('إنقاص النهاية'));
      await tester.pumpAndSettle();
      expect(high, 80); // still a draft
      await tester.tap(
        find.byKey(const ValueKey<String>('range-distribution-confirm')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-distribution-sheet')),
        findsNothing,
      );
      expect(low, 20);
      expect(high, 79);
      expect(changes, 1);
      expect(find.text('٢٠ – ٧٩ جنيه'), findsOneWidget);
    });
  });

  group('SukoonQuadSceneRoomV44', () {
    const List<SukoonRoomSceneV44> scenes = <SukoonRoomSceneV44>[
      SukoonRoomSceneV44(
        id: 'fajr',
        label: 'فجر',
        brightness: 400,
        warmth: 300,
      ),
      SukoonRoomSceneV44(
        id: 'morning',
        label: 'صباح',
        brightness: 850,
        warmth: 450,
      ),
      SukoonRoomSceneV44(
        id: 'evening',
        label: 'مساء',
        brightness: 600,
        warmth: 750,
      ),
      SukoonRoomSceneV44(
        id: 'night',
        label: 'ليل',
        brightness: 150,
        warmth: 850,
      ),
    ];

    testWidgets('tap updates the room preview immediately; drag too', (
      WidgetTester tester,
    ) async {
      final List<int> reported = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonQuadSceneRoomV44(
            scenes: scenes,
            selected: 0,
            onChanged: reported.add,
          ),
        ),
      );

      final Finder preview = find.byKey(
        const ValueKey<String>('quad-room-preview'),
      );
      expect(preview, findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('quad-room-map')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: preview,
          matching: find.textContaining('إضاءة ٤٠٪'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: preview, matching: find.textContaining('دفء ٣٠٪')),
        findsOneWidget,
      );

      // Tap «مساء». The parent never rebuilds (selected stays 0 in the
      // constructor), yet the room map already shows the scene.
      await tester.tap(find.text('مساء'));
      await tester.pump();
      expect(reported, <int>[2]);
      expect(
        find.descendant(
          of: preview,
          matching: find.textContaining('إضاءة ٦٠٪'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: preview, matching: find.textContaining('دفء ٧٥٪')),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('مشهد مساء: إضاءة ٦٠٪، دفء ٧٥٪'),
        findsOneWidget,
      );

      // Drag across the switch to the last segment (left in RTL).
      final Rect previewRect = tester.getRect(preview);
      final Finder switchFinder = find.text('فجر');
      final Rect firstSeg = tester.getRect(switchFinder);
      final double segW = previewRect.width / 4;
      Offset stopCenter(int i) =>
          Offset(previewRect.right - (i + 0.5) * segW, firstSeg.center.dy);
      final TestGesture gesture = await tester.startGesture(stopCenter(2));
      for (int i = 1; i <= 10; i++) {
        await gesture.moveTo(
          Offset.lerp(stopCenter(2), stopCenter(3), i / 10)!,
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pump();
      expect(reported.last, 3);
      expect(
        find.descendant(
          of: preview,
          matching: find.textContaining('إضاءة ١٥٪'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: preview, matching: find.textContaining('دفء ٨٥٪')),
        findsOneWidget,
      );
    });
  });

  group('SukoonSeedUndoStackV44', () {
    const List<SukoonUndoActionV44> seedActions = <SukoonUndoActionV44>[
      SukoonUndoActionV44(id: 'a', label: 'أرشفة الرسائل', detail: 'من البريد'),
      SukoonUndoActionV44(id: 'b', label: 'نقل الصور', detail: 'إلى الألبوم'),
      SukoonUndoActionV44(
        id: 'c',
        label: 'حذف الملفات',
        detail: 'من التنزيلات',
      ),
    ];

    testWidgets('shows the last action with its count; undo walks the '
        'stack in order to the empty state; redo brings one back', (
      WidgetTester tester,
    ) async {
      List<SukoonUndoActionV44> actions = List<SukoonUndoActionV44>.of(
        seedActions,
      );
      final List<String> undone = <String>[];
      final List<SukoonUndoActionV44> redoStack = <SukoonUndoActionV44>[];
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonSeedUndoStackV44(
                actions: actions,
                canRedo: redoStack.isNotEmpty,
                onUndo: (SukoonUndoActionV44 a) => setState(() {
                  undone.add(a.id);
                  redoStack.add(a);
                  actions = actions
                      .where((SukoonUndoActionV44 x) => x.id != a.id)
                      .toList();
                }),
                onRedo: () => setState(() {
                  actions = <SukoonUndoActionV44>[
                    ...actions,
                    redoStack.removeLast(),
                  ];
                }),
              );
            },
          ),
        ),
      );

      // Last action only, with the count badge.
      expect(find.text('حذف الملفات'), findsOneWidget);
      expect(find.textContaining('من التنزيلات'), findsOneWidget);
      expect(find.text('٣'), findsOneWidget);
      expect(find.text('أرشفة الرسائل'), findsNothing);
      expect(find.text('نقل الصور'), findsNothing);

      final Finder undoButton = find.byKey(
        const ValueKey<String>('seed-undo-stack-button'),
      );
      await tester.tap(undoButton);
      await tester.pumpAndSettle();
      expect(undone, <String>['c']);
      expect(find.text('نقل الصور'), findsOneWidget);
      expect(find.text('٢'), findsOneWidget);

      await tester.tap(undoButton);
      await tester.pumpAndSettle();
      expect(undone, <String>['c', 'b']);
      expect(find.text('أرشفة الرسائل'), findsOneWidget);
      expect(find.text('١'), findsOneWidget);

      await tester.tap(undoButton);
      await tester.pumpAndSettle();
      expect(undone, <String>['c', 'b', 'a']);
      expect(find.text('لا إجراءات للتراجع عنها'), findsOneWidget);
      expect(undoButton, findsNothing);

      // Redo from the empty state restores the most recent action.
      await tester.tap(
        find.byKey(const ValueKey<String>('seed-undo-stack-redo')),
      );
      await tester.pumpAndSettle();
      expect(find.text('أرشفة الرسائل'), findsOneWidget);
      expect(find.text('١'), findsOneWidget);
    });

    testWidgets('undo pops visually even when the parent does not '
        'rebuild (reduced motion: no transition)', (WidgetTester tester) async {
      final List<String> undone = <String>[];
      await tester.pumpWidget(
        _app(
          SukoonSeedUndoStackV44(
            actions: seedActions,
            onUndo: (SukoonUndoActionV44 a) => undone.add(a.id),
          ),
          reduced: true,
        ),
      );

      final Finder undoButton = find.byKey(
        const ValueKey<String>('seed-undo-stack-button'),
      );
      await tester.tap(undoButton);
      await tester.pump();
      expect(undone, <String>['c']);
      expect(find.text('نقل الصور'), findsOneWidget);
      expect(find.text('حذف الملفات'), findsNothing);

      await tester.tap(undoButton);
      await tester.pump();
      expect(undone, <String>['c', 'b']);
      expect(find.text('أرشفة الرسائل'), findsOneWidget);

      await tester.tap(undoButton);
      await tester.pump();
      expect(undone, <String>['c', 'b', 'a']);
      expect(find.text('لا إجراءات للتراجع عنها'), findsOneWidget);
    });
  });
}
