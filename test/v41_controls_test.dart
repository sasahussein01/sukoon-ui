import 'package:flutter/semantics.dart' show SemanticsAction, SemanticsNode;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v41/sukoon_controls_v41.dart';

// Sukoon UI v41 controls gen 2 — gesture tests for the dual seed range
// slider (RTL, no-cross), triple switch, temperature dial (half-degree
// detents), press-and-hold button (complete once / early cancel), seed
// island expansion at 390px, unified seed motion, and the audit gate.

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
  group('SukoonRangeV41', () {
    test('equality, hashCode, copyWith, toString', () {
      const SukoonRangeV41 a = SukoonRangeV41(20, 80);
      expect(a, const SukoonRangeV41(20, 80));
      expect(a.hashCode, const SukoonRangeV41(20, 80).hashCode);
      expect(a, isNot(const SukoonRangeV41(20, 81)));
      expect(a.copyWith(start: 30), const SukoonRangeV41(30, 80));
      expect(a.copyWith(end: 90), const SukoonRangeV41(20, 90));
      expect(a.toString(), contains('20'));
    });
  });

  group('SukoonRangeSliderV41', () {
    // Track centre y inside the widget; x for a value fraction in RTL
    // (fraction 0 at the right edge, 1 at the left).
    Offset at(WidgetTester tester, double fraction) {
      final Rect r = tester.getRect(find.byType(SukoonRangeSliderV41));
      return Offset(r.left + (1 - fraction) * r.width, r.bottom - 17);
    }

    testWidgets('RTL drag on the start thumb moves it toward the end', (
      WidgetTester tester,
    ) async {
      SukoonRangeV41 value = const SukoonRangeV41(20, 80);
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRangeSliderV41(
                value: value,
                label: 'السعر',
                divisions: 10,
                onChanged: (SukoonRangeV41 v) => setState(() => value = v),
              );
            },
          ),
        ),
      );
      // Grab the start thumb (right side in RTL) and drag left.
      final TestGesture g = await tester.startGesture(at(tester, 0.2));
      await g.moveTo(at(tester, 0.4));
      await tester.pump();
      await g.up();
      await tester.pumpAndSettle();
      expect(value.start, 40);
      expect(value.end, 80);
    });

    testWidgets('thumbs cannot cross — minimum gap holds both ways', (
      WidgetTester tester,
    ) async {
      SukoonRangeV41 value = const SukoonRangeV41(20, 80);
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRangeSliderV41(
                value: value,
                label: 'السعر',
                divisions: 10, // one division = 10 = minimum gap
                onChanged: (SukoonRangeV41 v) => setState(() => value = v),
              );
            },
          ),
        ),
      );
      // Drag start thumb far past the end thumb.
      TestGesture g = await tester.startGesture(at(tester, 0.2));
      await g.moveTo(at(tester, 0.99));
      await tester.pump();
      await g.up();
      await tester.pumpAndSettle();
      expect(value.start, 70); // held one division below end=80
      expect(value.end, 80);

      // Drag end thumb back past the start thumb.
      g = await tester.startGesture(at(tester, 0.8));
      await g.moveTo(at(tester, 0.01));
      await tester.pump();
      await g.up();
      await tester.pumpAndSettle();
      expect(value.end, 80); // already at start+gap, cannot go lower
      expect(value.start, lessThan(value.end));
    });

    testWidgets('nearest thumb is grabbed; format receives whole range', (
      WidgetTester tester,
    ) async {
      SukoonRangeV41 value = const SukoonRangeV41(20, 80);
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRangeSliderV41(
                value: value,
                label: 'السعر',
                divisions: 10,
                format: (SukoonRangeV41 r) =>
                    'من ${r.start.round()} إلى ${r.end.round()} جنيه',
                onChanged: (SukoonRangeV41 v) => setState(() => value = v),
              );
            },
          ),
        ),
      );
      expect(find.text('من 20 إلى 80 جنيه'), findsOneWidget);
      // Tap nearer the end thumb: only the end moves.
      await tester.tapAt(at(tester, 0.6));
      await tester.pumpAndSettle();
      expect(value.start, 20);
      expect(value.end, 60);
      expect(find.text('من 20 إلى 60 جنيه'), findsOneWidget);
    });

    testWidgets('semantics increase/decrease act per thumb', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      SukoonRangeV41 value = const SukoonRangeV41(20, 80);
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRangeSliderV41(
                value: value,
                label: 'السعر',
                divisions: 10,
                onChanged: (SukoonRangeV41 v) => setState(() => value = v),
              );
            },
          ),
        ),
      );
      SemanticsNode node = tester.getSemantics(
        find.bySemanticsLabel('السعر — البداية'),
      );
      node.owner!.performAction(node.id, SemanticsAction.increase);
      await tester.pumpAndSettle();
      expect(value.start, 30);

      node = tester.getSemantics(find.bySemanticsLabel('السعر — النهاية'));
      node.owner!.performAction(node.id, SemanticsAction.decrease);
      await tester.pumpAndSettle();
      expect(value.end, 70);
      handle.dispose();
    });

    testWidgets('arrow keys adjust the focused thumb (RTL-aware)', (
      WidgetTester tester,
    ) async {
      SukoonRangeV41 value = const SukoonRangeV41(20, 80);
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonRangeSliderV41(
                value: value,
                label: 'السعر',
                divisions: 10,
                onChanged: (SukoonRangeV41 v) => setState(() => value = v),
              );
            },
          ),
        ),
      );
      // Tap exactly on the start thumb to focus it without moving it.
      await tester.tapAt(at(tester, 0.2));
      await tester.pumpAndSettle();
      expect(value.start, 20);
      // In RTL, ArrowLeft is "increase" (toward the reading end).
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(value.start, 30);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(value.start, 20);
    });

    testWidgets('disabled slider never fires', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SukoonRangeSliderV41(
            value: SukoonRangeV41(20, 80),
            label: 'ثابت',
            onChanged: null,
          ),
        ),
      );
      final TestGesture g = await tester.startGesture(at(tester, 0.2));
      await g.moveTo(at(tester, 0.6));
      await tester.pump();
      await g.up();
      await tester.pumpAndSettle();
      expect(find.text('ثابت'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('SukoonTripleSwitchV41', () {
    testWidgets('tap selects each of the three stops', (
      WidgetTester tester,
    ) async {
      int index = 0;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonTripleSwitchV41(
                options: const <String>['صباحي', 'مسائي', 'ليلي'],
                index: index,
                label: 'الوضع',
                onChanged: (int i) => setState(() => index = i),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('ليلي'));
      await tester.pumpAndSettle();
      expect(index, 2);
      await tester.tap(find.text('مسائي'));
      await tester.pumpAndSettle();
      expect(index, 1);
      await tester.tap(find.text('صباحي'));
      await tester.pumpAndSettle();
      expect(index, 0);
    });

    testWidgets('selected semantics follow the index', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          SukoonTripleSwitchV41(
            options: const <String>['صباحي', 'مسائي', 'ليلي'],
            index: 2,
            onChanged: (int i) {},
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('ليلي')),
        matchesSemantics(
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('صباحي')),
        matchesSemantics(
          isButton: true,
          isSelected: false,
          hasSelectedState: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('disabled switch never fires; two options assert', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const SukoonTripleSwitchV41(
            options: <String>['أ', 'ب', 'ج'],
            index: 1,
            onChanged: null,
          ),
        ),
      );
      await tester.tap(find.text('ج'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        _host(
          SukoonTripleSwitchV41(
            options: const <String>['أ', 'ب'],
            index: 0,
            onChanged: (int i) {},
          ),
        ),
      );
      expect(tester.takeException(), isAssertionError);
    });
  });

  group('SukoonTemperatureDialV41', () {
    testWidgets('renders Arabic-Indic value with degree mark', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(SukoonTemperatureDialV41(value: 24.5, onChanged: (double v) {})),
      );
      expect(find.text('٢٤٫٥°'), findsOneWidget);
      expect(find.text('الحرارة'), findsOneWidget);
    });

    testWidgets('drag on the ring snaps to half-degree detents', (
      WidgetTester tester,
    ) async {
      double value = 20;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonTemperatureDialV41(
                value: value,
                onChanged: (double v) => setState(() => value = v),
              );
            },
          ),
        ),
      );
      final Rect r = tester.getRect(find.byType(SukoonTemperatureDialV41));
      final Offset ringCenter = Offset(r.center.dx, r.top + 98);
      // Right side of the ring is ~83% of the sweep: 16 + 0.83*14 ≈ 27.7
      // → detent 27.5.
      final TestGesture g = await tester.startGesture(
        ringCenter + const Offset(82, 0),
      );
      await g.moveBy(const Offset(2, 2));
      await tester.pump();
      await g.up();
      await tester.pumpAndSettle();
      expect(value, 27.5);
      expect(value * 2, (value * 2).roundToDouble());
    });

    testWidgets('semantics increase/decrease step half a degree', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      double value = 24;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SukoonTemperatureDialV41(
                value: value,
                onChanged: (double v) => setState(() => value = v),
              );
            },
          ),
        ),
      );
      SemanticsNode node = tester.getSemantics(
        find.bySemanticsLabel('الحرارة'),
      );
      node.owner!.performAction(node.id, SemanticsAction.increase);
      await tester.pumpAndSettle();
      expect(value, 24.5);
      node = tester.getSemantics(find.bySemanticsLabel('الحرارة'));
      node.owner!.performAction(node.id, SemanticsAction.decrease);
      await tester.pumpAndSettle();
      expect(value, 24);
      handle.dispose();
    });

    testWidgets('disabled dial never fires', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SukoonTemperatureDialV41(value: 22, onChanged: null)),
      );
      final Rect r = tester.getRect(find.byType(SukoonTemperatureDialV41));
      final Offset ringCenter = Offset(r.center.dx, r.top + 98);
      final TestGesture g = await tester.startGesture(
        ringCenter + const Offset(82, 0),
      );
      await g.moveBy(const Offset(2, 2));
      await tester.pump();
      await g.up();
      await tester.pumpAndSettle();
      expect(find.text('٢٢°'), findsOneWidget);
    });
  });

  group('SukoonLongPressButtonV41', () {
    testWidgets('full hold fires exactly once, even held longer', (
      WidgetTester tester,
    ) async {
      int fired = 0;
      await tester.pumpWidget(
        _host(
          SukoonLongPressButtonV41(
            label: 'حذف الحساب',
            hint: 'اضغط مطولًا ١٫٢ ثانية',
            onCompleted: () => fired++,
          ),
        ),
      );
      expect(find.text('اضغط مطولًا ١٫٢ ثانية'), findsOneWidget);
      final TestGesture g = await tester.startGesture(
        tester.getCenter(find.text('حذف الحساب')),
      );
      await tester.pump(); // first frame starts the hold clock
      await tester.pump(const Duration(milliseconds: 1300));
      expect(fired, 1);
      await tester.pump(const Duration(milliseconds: 1500));
      expect(fired, 1); // still once
      await g.up();
      await tester.pumpAndSettle();
      expect(fired, 1);
    });

    testWidgets('early release cancels; a later full hold still fires', (
      WidgetTester tester,
    ) async {
      int fired = 0;
      await tester.pumpWidget(
        _host(
          SukoonLongPressButtonV41(
            label: 'تأكيد التحويل',
            duration: const Duration(milliseconds: 800),
            onCompleted: () => fired++,
          ),
        ),
      );
      final Offset center = tester.getCenter(find.text('تأكيد التحويل'));
      TestGesture g = await tester.startGesture(center);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await g.up();
      await tester.pumpAndSettle();
      expect(fired, 0);

      g = await tester.startGesture(center);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      expect(fired, 1);
      await g.up();
      await tester.pumpAndSettle();
    });

    testWidgets('sliding away cancels the hold', (WidgetTester tester) async {
      int fired = 0;
      await tester.pumpWidget(
        _host(
          SukoonLongPressButtonV41(
            label: 'إلغاء الاشتراك',
            duration: const Duration(milliseconds: 800),
            onCompleted: () => fired++,
          ),
        ),
      );
      final Offset center = tester.getCenter(find.text('إلغاء الاشتراك'));
      final TestGesture g = await tester.startGesture(center);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await g.moveBy(const Offset(0, 60)); // slide off
      await tester.pump(const Duration(milliseconds: 900));
      await g.up();
      await tester.pumpAndSettle();
      expect(fired, 0);
    });

    testWidgets('disabled button never fires', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const SukoonLongPressButtonV41(label: 'مقفل', onCompleted: null)),
      );
      final TestGesture g = await tester.startGesture(
        tester.getCenter(find.text('مقفل')),
      );
      await tester.pump(const Duration(milliseconds: 2000));
      await g.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('SukoonSeedIslandV41', () {
    testWidgets('collapsed is a compact 92% pill; tap fires', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SukoonSeedIslandV41(
            expanded: false,
            title: 'أغنية تعمل الآن',
            subtitle: 'لا يظهر وهو مطوي',
            value: '٢:٤١',
            onTap: () => taps++,
          ),
          width: 390,
        ),
      );
      await tester.pumpAndSettle();
      final Size size = tester.getSize(
        find.descendant(
          of: find.byType(SukoonSeedIslandV41),
          matching: find.byType(AnimatedContainer),
        ),
      );
      expect(size.width, closeTo(390 * 0.92, 0.5));
      expect(size.height, lessThanOrEqualTo(64));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(find.text('أغنية تعمل الآن'), findsOneWidget);
      expect(find.text('٢:٤١'), findsOneWidget);
      expect(find.text('لا يظهر وهو مطوي'), findsNothing);
      await tester.tap(find.text('أغنية تعمل الآن'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('expanded two-line card does not overflow at 390', (
      WidgetTester tester,
    ) async {
      const String longTitle =
          'فاتورة الكهرباء لشهر ديسمبر وصلت وتحتاج إلى السداد قبل نهاية الأسبوع';
      const String longSubtitle =
          'المبلغ ٣٤٠ جنيهًا، والاستحقاق يوم الخميس، وبعدها تُضاف غرامة تأخير قدرها خمسة عشر جنيهًا عن كل أسبوع';
      Widget island(bool expanded) => _host(
        SukoonSeedIslandV41(
          expanded: expanded,
          title: longTitle,
          subtitle: longSubtitle,
          value: '٣٤٠ ج.م',
          icon: const IconData(0xe000, fontFamily: 'MaterialIcons'),
          onTap: () {},
        ),
        width: 390,
      );
      await tester.pumpWidget(island(false));
      await tester.pumpAndSettle();
      final double collapsedH = tester
          .getSize(
            find.descendant(
              of: find.byType(SukoonSeedIslandV41),
              matching: find.byType(AnimatedContainer),
            ),
          )
          .height;

      await tester.pumpWidget(island(true));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final Size size = tester.getSize(
        find.descendant(
          of: find.byType(SukoonSeedIslandV41),
          matching: find.byType(AnimatedContainer),
        ),
      );
      expect(size.width, closeTo(390 * 0.92, 0.5));
      expect(size.height, greaterThan(collapsedH));
      expect(find.text(longSubtitle), findsOneWidget);
    });
  });

  group('SukoonSeedMotionV41', () {
    test('one physics: durations, curves, seed scale at rest/mid/rest', () {
      expect(
        SukoonSeedMotionV41.sinkDuration,
        const Duration(milliseconds: 90),
      );
      expect(
        SukoonSeedMotionV41.travelDuration,
        const Duration(milliseconds: 280),
      );
      expect(
        SukoonSeedMotionV41.islandDuration,
        const Duration(milliseconds: 360),
      );
      expect(SukoonSeedMotionV41.settleCurve, Curves.easeOutCubic);
      expect(SukoonSeedMotionV41.sinkCurve, Curves.easeOut);
      expect(SukoonSeedMotionV41.seedScale(0), 1);
      expect(SukoonSeedMotionV41.seedScale(0.5), closeTo(1.18, 0.001));
      expect(SukoonSeedMotionV41.seedScale(1), closeTo(1, 0.001));
      expect(SukoonSeedMotionV41.seedSink(1), 2.5);
    });
  });

  group('SukoonControlAuditV41', () {
    test('six controls named, check() passes the ship gate', () {
      expect(sukoonControlsV41Version, '41.0.0');
      expect(SukoonControlAuditV41.controlNames.length, 6);
      expect(SukoonControlAuditV41.check().passed, isTrue);
      expect(SukoonControlAuditV41.passes, isTrue);
      expect(SukoonControlAuditV41.check().totalPoints, lessThanOrEqualTo(5));
    });
  });
}
