// Gesture regression tests (v6.2): slide-to-confirm really drags,
// press feedback never moves its slot, the glass icon button stays in
// its slot, and magnetic pressables do not block scrolling.
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child, {TextDirection direction = TextDirection.ltr}) {
  return MaterialApp(
    theme: SukoonTheme.light(preset: SukoonPreset.sukoon),
    darkTheme: SukoonTheme.dark(preset: SukoonPreset.sukoon),
    home: Scaffold(
      body: Directionality(
        textDirection: direction,
        child: Center(child: child),
      ),
    ),
  );
}

Widget _slide({
  required VoidCallback onConfirmed,
  SukoonSlideToConfirmController? controller,
}) {
  return SizedBox(
    width: 340,
    child: SukoonSlideToConfirm(
      label: 'Slide to charge',
      confirmedLabel: 'Charged',
      controller: controller,
      onConfirmed: onConfirmed,
    ),
  );
}

void main() {
  group('SukoonSlideToConfirm', () {
    testWidgets('LTR: thumb follows finger and completes', (tester) async {
      int confirmed = 0;
      await tester.pumpWidget(_wrap(_slide(onConfirmed: () => confirmed++)));
      await tester.pump();

      final Finder thumb = find.byKey(SukoonSlideToConfirm.thumbKey);
      final Offset start = tester.getCenter(thumb);
      // Track is 340 wide, centered on an 800-wide surface: thumb
      // starts at the left.
      expect(start.dx, lessThan(400));

      final TestGesture gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(120, 0));
      await tester.pump();
      final Offset mid = tester.getCenter(thumb);
      expect(
        mid.dx,
        greaterThan(start.dx + 80),
        reason: 'thumb must follow the finger 1:1',
      );
      expect(confirmed, 0);

      await gesture.moveBy(const Offset(220, 0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(confirmed, 1);
      expect(find.text('Charged'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      // Thumb settled at the right end of the track.
      expect(tester.getCenter(thumb).dx, greaterThan(500));
    });

    testWidgets('RTL: thumb starts right, drag left completes', (tester) async {
      int confirmed = 0;
      await tester.pumpWidget(
        _wrap(
          _slide(onConfirmed: () => confirmed++),
          direction: TextDirection.rtl,
        ),
      );
      await tester.pump();

      final Finder thumb = find.byKey(SukoonSlideToConfirm.thumbKey);
      final Offset start = tester.getCenter(thumb);
      expect(
        start.dx,
        greaterThan(400),
        reason: 'RTL thumb must start on the right',
      );

      final TestGesture gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(-120, 0));
      await tester.pump();
      expect(tester.getCenter(thumb).dx, lessThan(start.dx - 80));

      await gesture.moveBy(const Offset(-220, 0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(confirmed, 1);
      expect(tester.getCenter(thumb).dx, lessThan(300));
    });

    testWidgets('release below threshold springs back, no confirm', (
      tester,
    ) async {
      int confirmed = 0;
      await tester.pumpWidget(_wrap(_slide(onConfirmed: () => confirmed++)));
      await tester.pump();

      final Finder thumb = find.byKey(SukoonSlideToConfirm.thumbKey);
      final Offset start = tester.getCenter(thumb);

      final TestGesture gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(90, 0));
      await tester.pump();
      expect(tester.getCenter(thumb).dx, greaterThan(start.dx + 50));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(confirmed, 0);
      expect(
        tester.getCenter(thumb).dx,
        closeTo(start.dx, 1.5),
        reason: 'thumb must spring back home',
      );
      expect(find.text('Slide to charge'), findsOneWidget);
    });

    testWidgets('controller reset re-arms after completion', (tester) async {
      int confirmed = 0;
      final SukoonSlideToConfirmController controller =
          SukoonSlideToConfirmController();
      await tester.pumpWidget(
        _wrap(_slide(onConfirmed: () => confirmed++, controller: controller)),
      );
      await tester.pump();

      final Finder thumb = find.byKey(SukoonSlideToConfirm.thumbKey);
      await tester.drag(thumb, const Offset(340, 0));
      await tester.pumpAndSettle();
      expect(confirmed, 1);
      expect(controller.isCompleted, isTrue);

      controller.reset();
      await tester.pumpAndSettle();
      expect(controller.isCompleted, isFalse);
      expect(controller.progress, closeTo(0, 0.01));

      await tester.drag(thumb, const Offset(340, 0));
      await tester.pumpAndSettle();
      expect(confirmed, 2, reason: 'onConfirmed fires once per arming');
    });

    testWidgets('disabled does not drag or confirm', (tester) async {
      int confirmed = 0;
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 340,
            child: SukoonSlideToConfirm(
              label: 'Slide',
              enabled: false,
              onConfirmed: () => confirmed++,
            ),
          ),
        ),
      );
      await tester.pump();
      final Finder thumb = find.byKey(SukoonSlideToConfirm.thumbKey);
      final Offset start = tester.getCenter(thumb);
      await tester.drag(thumb, const Offset(340, 0));
      await tester.pumpAndSettle();
      expect(confirmed, 0);
      expect(tester.getCenter(thumb).dx, closeTo(start.dx, 1.5));
    });
  });

  testWidgets('SukoonPressable press does not move child center', (
    tester,
  ) async {
    const Key childKey = ValueKey<String>('pressable-child');
    int taps = 0;
    await tester.pumpWidget(
      _wrap(
        SukoonPressable(
          onTap: () => taps++,
          child: Container(
            key: childKey,
            width: 160,
            height: 56,
            color: const Color(0xFF0B6552),
          ),
        ),
      ),
    );
    await tester.pump();

    final Offset before = tester.getCenter(find.byKey(childKey));
    final Size sizeBefore = tester.getSize(find.byKey(childKey));
    final TestGesture gesture = await tester.startGesture(before);
    await tester.pump(const Duration(milliseconds: 250));
    expect(
      tester.getCenter(find.byKey(childKey)),
      before,
      reason: 'press scale must be about the center, layout untouched',
    );
    expect(tester.getSize(find.byKey(childKey)), sizeBefore);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(tester.getCenter(find.byKey(childKey)), before);
  });

  testWidgets('SukoonGlassIconButton stays within its slot while pressed', (
    tester,
  ) async {
    int taps = 0;
    await tester.pumpWidget(
      _wrap(
        SukoonGlassIconButton(
          icon: const Icon(Icons.bolt_rounded),
          size: 52,
          label: 'Charge',
          onTap: () => taps++,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final Finder button = find.byType(SukoonGlassIconButton);
    final Rect slot = tester.getRect(button);
    expect(slot.size, const Size(52, 52));

    final TestGesture gesture = await tester.startGesture(slot.center);
    await tester.pump(const Duration(milliseconds: 200));
    // Dragging while pressed must not pull it out of the slot either.
    await gesture.moveBy(const Offset(60, 30));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getRect(button), slot);
    await gesture.moveBy(const Offset(-60, -30));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.getRect(button), slot);
    // A clean tap still registers.
    await tester.tap(button);
    await tester.pump(const Duration(milliseconds: 300));
    expect(taps, 1);
    expect(tester.getRect(button), slot);
  });

  testWidgets('magnetic SukoonPressable does not block vertical scroll', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: SukoonTheme.light(preset: SukoonPreset.sukoon),
        home: Scaffold(
          body: ListView(
            children: <Widget>[
              SukoonPressable(
                magnetic: true,
                onTap: () {},
                child: Container(
                  height: 90,
                  color: const Color(0xFF0B6552),
                  child: const Center(child: Text('magnetic')),
                ),
              ),
              for (int i = 0; i < 30; i++)
                SizedBox(height: 80, child: Text('row $i')),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    final ScrollableState scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable),
    );
    expect(scrollable.position.pixels, 0);

    await tester.drag(find.text('magnetic'), const Offset(0, -320));
    await tester.pumpAndSettle();
    expect(
      scrollable.position.pixels,
      greaterThan(100),
      reason:
          'vertical drag starting on a magnetic pressable must '
          'scroll the list',
    );
  });
}
