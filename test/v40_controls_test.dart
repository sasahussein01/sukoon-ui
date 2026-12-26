import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v40/sukoon_controls_v40.dart';

// Sukoon UI v40 controls — gesture tests for the seven tactile
// controls: clay-dent button, droplet toggle, sculpted seed slider
// (RTL drag), sliding segmented, stepper, circular dial, press card,
// plus disabled/loading silence and the anti-slop audit gate.

Widget _host(Widget child) => Directionality(
  textDirection: TextDirection.rtl,
  child: MediaQuery(
    data: const MediaQueryData(size: Size(390, 844)),
    child: Align(
      alignment: Alignment.topCenter,
      child: SizedBox(width: 350, child: child),
    ),
  ),
);

void main() {
  group('SukoonTactileButtonV40', () {
    testWidgets('tap fires onPressed', (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SukoonTactileButtonV40(label: 'حوّل الآن', onPressed: () => taps++),
        ),
      );
      await tester.tap(find.text('حوّل الآن'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('disabled and loading never fire', (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const SukoonTactileButtonV40(label: 'معطّل', onPressed: null),
              SukoonTactileButtonV40(
                label: 'جارٍ التحويل',
                loading: true,
                onPressed: () => taps++,
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('معطّل'));
      await tester.tap(find.text('جارٍ التحويل'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(taps, 0);
    });

    testWidgets('secondary dark button renders and fires', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SukoonTactileButtonV40(
            label: 'إلغاء',
            primary: false,
            dark: true,
            onPressed: () => taps++,
          ),
        ),
      );
      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });
  });

  group('SukoonSeedToggleV40', () {
    testWidgets('tap flips value both ways', (WidgetTester tester) async {
      bool value = false;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonSeedToggleV40(
                value: value,
                label: 'تنبيهات الفواتير',
                note: '٣ فواتير هذا الشهر',
                onChanged: (bool v) => setState(() => value = v),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('تنبيهات الفواتير'));
      await tester.pumpAndSettle();
      expect(value, isTrue);
      await tester.tap(find.text('تنبيهات الفواتير'));
      await tester.pumpAndSettle();
      expect(value, isFalse);
    });

    testWidgets('disabled toggle does not fire', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SukoonSeedToggleV40(
            value: true,
            label: 'مقفل',
            onChanged: null,
          ),
        ),
      );
      await tester.tap(find.text('مقفل'));
      await tester.pumpAndSettle();
      // No callback exists to fire; rendering without error is the check.
      expect(find.text('مقفل'), findsOneWidget);
    });
  });

  group('SukoonSeedSliderV40', () {
    testWidgets('RTL drag toward the end increases value', (
      WidgetTester tester,
    ) async {
      double value = 0.2;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonSeedSliderV40(
                value: value,
                label: 'درجة الحرارة',
                min: 0,
                max: 100,
                onChanged: (double v) => setState(() => value = v),
              );
            },
          ),
        ),
      );
      final Offset center = tester.getCenter(find.byType(SukoonSeedSliderV40));
      // In RTL the value grows toward the left (reading end).
      await tester.dragFrom(center, const Offset(-120, 0));
      await tester.pumpAndSettle();
      expect(value, greaterThan(50));
    });

    testWidgets('divisions snap and format is honoured', (
      WidgetTester tester,
    ) async {
      double value = 0;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonSeedSliderV40(
                value: value,
                label: 'المستوى',
                min: 0,
                max: 10,
                divisions: 10,
                format: (double v) => 'مستوى ${v.round()}',
                onChanged: (double v) => setState(() => value = v),
              );
            },
          ),
        ),
      );
      expect(find.text('مستوى 0'), findsOneWidget);
      final Offset center = tester.getCenter(find.byType(SukoonSeedSliderV40));
      await tester.dragFrom(center, const Offset(-70, 0));
      await tester.pumpAndSettle();
      expect(value, value.roundToDouble());
      expect(value, greaterThan(0));
    });

    testWidgets('disabled slider does not change', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SukoonSeedSliderV40(value: 0.5, label: 'ثابت', onChanged: null),
        ),
      );
      final Offset center = tester.getCenter(find.byType(SukoonSeedSliderV40));
      await tester.dragFrom(center, const Offset(-120, 0));
      await tester.pumpAndSettle();
      expect(find.text('ثابت'), findsOneWidget);
    });
  });

  group('SukoonSegmentedV40', () {
    testWidgets('tap selects the tapped option', (WidgetTester tester) async {
      int selected = 0;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonSegmentedV40(
                options: const <String>['يومي', 'أسبوعي', 'شهري'],
                selected: selected,
                onChanged: (int i) => setState(() => selected = i),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('شهري'));
      await tester.pumpAndSettle();
      expect(selected, 2);
      await tester.tap(find.text('أسبوعي'));
      await tester.pumpAndSettle();
      expect(selected, 1);
    });
  });

  group('SukoonStepperV40', () {
    testWidgets('plus and minus step within bounds', (
      WidgetTester tester,
    ) async {
      int value = 2;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonStepperV40(
                value: value,
                label: 'عدد الضيوف',
                min: 0,
                max: 3,
                onChanged: (int v) => setState(() => value = v),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('+'));
      await tester.pumpAndSettle();
      expect(value, 3);
      // At max, plus is inert.
      await tester.tap(find.text('+'));
      await tester.pumpAndSettle();
      expect(value, 3);
      await tester.tap(find.text('−'));
      await tester.pumpAndSettle();
      expect(value, 2);
    });
  });

  group('SukoonDialV40', () {
    testWidgets('dragging around the ring changes value', (
      WidgetTester tester,
    ) async {
      double value = 10;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonDialV40(
                value: value,
                label: 'سرعة المروحة',
                unit: '٪',
                onChanged: (double v) => setState(() => value = v),
              );
            },
          ),
        ),
      );
      final Offset center = tester.getCenter(find.byType(SukoonDialV40));
      // The dial centre is offset up by the label below; start on the
      // ring at the right (about ٨٣٪) and sweep to bottom-right (١٠٠٪).
      final Offset ringCenter = center + const Offset(0, -20);
      final TestGesture gesture = await tester.startGesture(
        ringCenter + const Offset(78, 0),
      );
      await gesture.moveTo(ringCenter + const Offset(55, 55));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(value, greaterThan(90));
    });

    testWidgets('dragging to bottom-start clamps near min', (
      WidgetTester tester,
    ) async {
      double value = 80;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonDialV40(
                value: value,
                label: 'الإضاءة',
                onChanged: (double v) => setState(() => value = v),
              );
            },
          ),
        ),
      );
      final Offset center = tester.getCenter(find.byType(SukoonDialV40));
      final Offset ringCenter = center + const Offset(0, -20);
      final TestGesture gesture = await tester.startGesture(
        ringCenter + const Offset(-55, 55),
      );
      await gesture.moveBy(const Offset(-4, 4));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(value, lessThan(5));
    });
  });

  group('SukoonPressCardV40', () {
    testWidgets('tap fires onTap', (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SukoonPressCardV40(
            onTap: () => taps++,
            child: const Text('بطاقة الحساب — ٤٨٬٢٥٠ جنيه'),
          ),
        ),
      );
      await tester.tap(find.text('بطاقة الحساب — ٤٨٬٢٥٠ جنيه'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });
  });

  group('SukoonControlAuditV40', () {
    test('seven controls named, audit passes the ship gate', () {
      expect(SukoonControlAuditV40.controlNames.length, 7);
      expect(SukoonControlAuditV40.passes, isTrue);
      expect(SukoonControlAuditV40.result.totalPoints, lessThanOrEqualTo(5));
    });
  });
}
