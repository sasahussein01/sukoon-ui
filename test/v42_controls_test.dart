import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v42/sukoon_controls_v42.dart';

// Sukoon UI v42 controls gen 3 — gesture tests for the unified-bubble
// dual range slider (RTL, no-cross, one bubble mid-drag), the dual
// temperature/humidity dial (ring chosen by radius), the quad switch
// (tap + drag), the two-stage long press (early cancel / stage one
// only / full hold / slide-off), the seed-flight confirm (island
// message + callback, reduced motion), and the audit gate.

Widget _host(Widget child, {double width = 350}) => Directionality(
  textDirection: TextDirection.rtl,
  child: MediaQuery(
    data: const MediaQueryData(size: Size(390, 844)),
    child: Align(
      alignment: Alignment.topCenter,
      child: SizedBox(width: width, child: child),
    ),
  ),
);

void main() {
  group('SukoonRangeV42', () {
    test('equality, hashCode, copyWith, toString', () {
      const SukoonRangeV42 a = SukoonRangeV42(20, 80);
      expect(a, const SukoonRangeV42(20, 80));
      expect(a.hashCode, const SukoonRangeV42(20, 80).hashCode);
      expect(a, isNot(const SukoonRangeV42(20, 81)));
      expect(a.copyWith(start: 30), const SukoonRangeV42(30, 80));
      expect(a.copyWith(end: 90), const SukoonRangeV42(20, 90));
      expect(a.toString(), contains('20'));
    });
  });

  group('SukoonRangeSliderV42', () {
    // Track centre y inside the widget; x for a value fraction in RTL
    // (fraction 0 at the right edge, 1 at the left).
    Offset at(WidgetTester tester, double fraction) {
      final Rect r = tester.getRect(find.byType(SukoonRangeSliderV42));
      return Offset(r.left + (1 - fraction) * r.width, r.top + 54);
    }

    testWidgets('RTL drag moves start thumb; ONE unified bubble shows '
        'both values mid-drag, centred between the thumbs', (
      WidgetTester tester,
    ) async {
      SukoonRangeV42 values = const SukoonRangeV42(20, 80);
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRangeSliderV42(
                values: values,
                divisions: 10,
                onChanged: (SukoonRangeV42 v) => setState(() => values = v),
              );
            },
          ),
        ),
      );
      final Finder bubble = find.byKey(
        const ValueKey<String>('sukoon-range-unified-bubble'),
      );
      expect(bubble, findsNothing);

      // Grab the start thumb (right side in RTL) and drag left.
      final TestGesture g = await tester.startGesture(at(tester, 0.2));
      await g.moveTo(at(tester, 0.4));
      await tester.pump();

      expect(values, const SukoonRangeV42(40, 80));
      expect(bubble, findsOneWidget);
      final Text bubbleText = tester.widget<Text>(
        find.descendant(of: bubble, matching: find.byType(Text)),
      );
      expect(bubbleText.data, contains('٤٠'));
      expect(bubbleText.data, contains('٨٠'));
      // Centred between the thumbs: midpoint fraction 0.6, which in
      // RTL sits at 40% of the width from the left edge.
      final Rect track = tester.getRect(find.byType(SukoonRangeSliderV42));
      final Rect bubbleRect = tester.getRect(bubble);
      expect(
        (bubbleRect.center.dx - (track.left + 0.4 * track.width)).abs(),
        lessThan(2),
      );

      await g.up();
      await tester.pumpAndSettle();
      expect(values, const SukoonRangeV42(40, 80));
    });

    testWidgets('thumbs cannot cross — minimum gap holds both ways', (
      WidgetTester tester,
    ) async {
      SukoonRangeV42 values = const SukoonRangeV42(20, 80);
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRangeSliderV42(
                values: values,
                divisions: 10,
                onChanged: (SukoonRangeV42 v) => setState(() => values = v),
              );
            },
          ),
        ),
      );
      // Drag the start thumb far past the end thumb.
      TestGesture g = await tester.startGesture(at(tester, 0.2));
      await g.moveTo(at(tester, 0.95));
      await tester.pump();
      await g.up();
      await tester.pumpAndSettle();
      expect(values.start, 70); // end 80 minus one-division gap
      expect(values.end, 80);

      // Fresh range: drag the end thumb far past the start thumb.
      values = const SukoonRangeV42(20, 80);
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRangeSliderV42(
                values: values,
                divisions: 10,
                onChanged: (SukoonRangeV42 v) => setState(() => values = v),
              );
            },
          ),
        ),
      );
      g = await tester.startGesture(at(tester, 0.8));
      await g.moveTo(at(tester, 0.05));
      await tester.pump();
      await g.up();
      await tester.pumpAndSettle();
      expect(values.start, 20);
      expect(values.end, 30); // start 20 plus one-division gap
    });

    testWidgets('keyboard arrows adjust the focused seed (RTL) and '
        'each seed is a semantics slider', (WidgetTester tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      SukoonRangeV42 values = const SukoonRangeV42(20, 80);
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRangeSliderV42(
                values: values,
                divisions: 10,
                onChanged: (SukoonRangeV42 v) => setState(() => values = v),
              );
            },
          ),
        ),
      );
      expect(find.bySemanticsLabel('النطاق — البداية'), findsOneWidget);
      expect(find.bySemanticsLabel('النطاق — النهاية'), findsOneWidget);

      // Tap the start thumb to focus it without moving it.
      await tester.tapAt(at(tester, 0.2));
      await tester.pumpAndSettle();
      expect(values, const SukoonRangeV42(20, 80));

      // In RTL, arrow-left increases.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(values, const SukoonRangeV42(30, 80));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(values, const SukoonRangeV42(20, 80));
      semantics.dispose();
    });
  });

  group('SukoonDualDialV42', () {
    Future<void> pumpDial(
      WidgetTester tester, {
      required void Function(double temp, double humidity) onValues,
      double temperature = 24,
      double humidity = 40,
    }) async {
      double temp = temperature;
      double hum = humidity;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonDualDialV42(
                temperature: temp,
                humidity: hum,
                onTemperatureChanged: (double v) {
                  setState(() => temp = v);
                  onValues(temp, hum);
                },
                onHumidityChanged: (double v) {
                  setState(() => hum = v);
                  onValues(temp, hum);
                },
              );
            },
          ),
          width: 232,
        ),
      );
    }

    testWidgets('outer ring drag sets temperature in half degrees, '
        'humidity untouched; centre shows both values', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      double temp = 24;
      double hum = 40;
      await pumpDial(
        tester,
        onValues: (double t, double h) {
          temp = t;
          hum = h;
        },
      );
      expect(find.bySemanticsLabel('حرارة'), findsOneWidget);
      expect(find.bySemanticsLabel('رطوبة'), findsOneWidget);
      expect(find.text('٢٤°'), findsOneWidget);
      expect(find.textContaining('رطوبة ٤٠٪'), findsOneWidget);

      final Offset center = tester.getCenter(find.byType(SukoonDualDialV42));
      // Land on the outer (temperature) ring at the top, drag to the
      // right point: fraction 225/270 → 27.67 → snaps to 27.5.
      final TestGesture g = await tester.startGesture(
        center + const Offset(0, -100),
      );
      await g.moveTo(center + const Offset(100, 0));
      await tester.pump();
      await g.up();
      await tester.pumpAndSettle();
      expect(temp, 27.5);
      expect(hum, 40);
      semantics.dispose();
    });

    testWidgets('inner ring drag sets humidity in whole percent, '
        'temperature untouched', (WidgetTester tester) async {
      double temp = 24;
      double hum = 40;
      await pumpDial(
        tester,
        onValues: (double t, double h) {
          temp = t;
          hum = h;
        },
      );
      final Offset center = tester.getCenter(find.byType(SukoonDualDialV42));
      // Land on the inner (humidity) ring at the top, drag to the
      // left point: fraction 45/270 → humidity 30.
      final TestGesture g = await tester.startGesture(
        center + const Offset(0, -72),
      );
      await g.moveTo(center + const Offset(-72, 0));
      await tester.pump();
      await g.up();
      await tester.pumpAndSettle();
      expect(hum, 30);
      expect(temp, 24);
    });
  });

  group('SukoonQuadSwitchV42', () {
    testWidgets('tap selects a stop; drag across the tray follows '
        'the finger (RTL)', (WidgetTester tester) async {
      int index = 0;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonQuadSwitchV42(
                index: index,
                labels: const <String>['فجر', 'صباح', 'مساء', 'ليل'],
                onChanged: (int i) => setState(() => index = i),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('مساء'));
      await tester.pumpAndSettle();
      expect(index, 2);

      // Drag from stop 0 (rightmost in RTL) to stop 3 (leftmost).
      final Rect tray = tester.getRect(find.byType(SukoonQuadSwitchV42));
      final double segW = tray.width / 4;
      Offset stopCenter(int i) =>
          Offset(tray.right - (i + 0.5) * segW, tray.center.dy);
      final TestGesture g = await tester.startGesture(stopCenter(0));
      for (int i = 1; i <= 10; i++) {
        await g.moveTo(Offset.lerp(stopCenter(0), stopCenter(3), i / 10)!);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await tester.pumpAndSettle();
      expect(index, 3);
    });
  });

  group('SukoonTwoStageLongPressV42', () {
    Future<void> pumpButton(
      WidgetTester tester, {
      required VoidCallback onStage1,
      required VoidCallback onStage2,
    }) {
      return tester.pumpWidget(
        _host(
          SukoonTwoStageLongPressV42(
            label: 'أرشفة الحساب',
            stage1Label: 'جارٍ الأرشفة…',
            stage2Label: 'استمر للحذف النهائي',
            onStage1: onStage1,
            onStage2: onStage2,
          ),
        ),
      );
    }

    testWidgets('early release before stage one cancels silently', (
      WidgetTester tester,
    ) async {
      int stage1 = 0;
      int stage2 = 0;
      await pumpButton(
        tester,
        onStage1: () => stage1++,
        onStage2: () => stage2++,
      );
      final TestGesture g = await tester.startGesture(
        tester.getCenter(find.text('أرشفة الحساب')),
      );
      await tester.pump(const Duration(milliseconds: 400));
      await g.up();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(stage1, 0);
      expect(stage2, 0);
    });

    testWidgets('release between stages keeps stage one only', (
      WidgetTester tester,
    ) async {
      int stage1 = 0;
      int stage2 = 0;
      await pumpButton(
        tester,
        onStage1: () => stage1++,
        onStage2: () => stage2++,
      );
      final TestGesture g = await tester.startGesture(
        tester.getCenter(find.text('أرشفة الحساب')),
      );
      for (int i = 0; i < 10; i++) { await tester.pump(const Duration(milliseconds: 100)); }
      expect(stage1, 1);
      expect(stage2, 0);
      await g.up();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(stage1, 1);
      expect(stage2, 0);
    });

    testWidgets('full hold fires stage one then stage two, once each', (
      WidgetTester tester,
    ) async {
      int stage1 = 0;
      int stage2 = 0;
      await pumpButton(
        tester,
        onStage1: () => stage1++,
        onStage2: () => stage2++,
      );
      final TestGesture g = await tester.startGesture(
        tester.getCenter(find.text('أرشفة الحساب')),
      );
      for (int i = 0; i < 10; i++) { await tester.pump(const Duration(milliseconds: 100)); }
      expect(stage1, 1);
      expect(stage2, 0);
      for (int i = 0; i < 10; i++) { await tester.pump(const Duration(milliseconds: 100)); }
      expect(stage1, 1);
      expect(stage2, 1);
      await g.up();
      await tester.pumpAndSettle();
      expect(stage1, 1);
      expect(stage2, 1);
    });

    testWidgets('slide-off after stage one cancels stage two', (
      WidgetTester tester,
    ) async {
      int stage1 = 0;
      int stage2 = 0;
      await pumpButton(
        tester,
        onStage1: () => stage1++,
        onStage2: () => stage2++,
      );
      final Offset start = tester.getCenter(find.text('أرشفة الحساب'));
      final TestGesture g = await tester.startGesture(start);
      for (int i = 0; i < 10; i++) { await tester.pump(const Duration(milliseconds: 100)); }
      expect(stage1, 1);
      await g.moveTo(start + const Offset(0, 80));
      await tester.pump(const Duration(seconds: 2));
      await g.up();
      await tester.pumpAndSettle();
      expect(stage1, 1);
      expect(stage2, 0);
    });
  });

  group('SukoonSeedConfirmV42', () {
    Widget app({required VoidCallback onConfirmed, bool reduced = false}) {
      return MaterialApp(
        builder: (BuildContext context, Widget? child) {
          Widget wrapped = Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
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
            child: SizedBox(
              width: 300,
              child: SukoonSeedConfirmV42(
                label: 'تأكيد الحفظ',
                islandMessage: 'تم حفظ الفاتورة ٣٤٠ جنيهًا',
                onConfirmed: onConfirmed,
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('tap flies the seed to the island, message shows, '
        'callback fires after landing, island auto-dismisses', (
      WidgetTester tester,
    ) async {
      int confirmed = 0;
      await tester.pumpWidget(app(onConfirmed: () => confirmed++));
      await tester.tap(find.text('تأكيد الحفظ'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(confirmed, 0); // seed still in flight
      await tester.pump(const Duration(milliseconds: 700));
      expect(confirmed, 1);
      expect(find.text('تم حفظ الفاتورة ٣٤٠ جنيهًا'), findsOneWidget);
      // Island stays within 92% of the 800px test screen.
      final Rect message = tester.getRect(
        find.text('تم حفظ الفاتورة ٣٤٠ جنيهًا'),
      );
      expect(message.width, lessThanOrEqualTo(800 * 0.92));

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('تم حفظ الفاتورة ٣٤٠ جنيهًا'), findsNothing);
      expect(confirmed, 1);
    });

    testWidgets('reduced motion: no flight, island still shows, '
        'callback fires immediately', (WidgetTester tester) async {
      int confirmed = 0;
      await tester.pumpWidget(
        app(onConfirmed: () => confirmed++, reduced: true),
      );
      await tester.tap(find.text('تأكيد الحفظ'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(confirmed, 1);
      expect(find.text('تم حفظ الفاتورة ٣٤٠ جنيهًا'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('تم حفظ الفاتورة ٣٤٠ جنيهًا'), findsNothing);
    });
  });

  group('SukoonControlAuditV42', () {
    test('gen-3 composition clears the anti-slop ship gate', () {
      expect(SukoonControlAuditV42.controlNames, hasLength(5));
      expect(SukoonControlAuditV42.passes, isTrue);
      expect(SukoonControlAuditV42.check().passed, isTrue);
      expect(SukoonControlAuditV42.result.totalPoints, lessThanOrEqualTo(5));
      expect(sukoonControlsV42Version, '42.0.0');
    });
  });
}
