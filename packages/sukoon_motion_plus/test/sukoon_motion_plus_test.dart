// اختبارات sukoon_motion_plus — ويدجت/وحدة فقط، بلا أي نداءات أصلية.
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_motion_plus/sukoon_motion_plus.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _host(Widget child) {
  return MaterialApp(
    theme: SukoonTheme.light(),
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(body: child),
    ),
  );
}

void main() {
  group('SukoonTransitionKind', () {
    test('durations come from SukoonMotion tokens', () {
      expect(SukoonTransitionKind.fadeScale.defaultDuration,
          SukoonMotion.quick);
      expect(SukoonTransitionKind.fadeThrough.defaultDuration,
          SukoonMotion.bloom);
      expect(SukoonTransitionKind.sharedAxisHorizontal.defaultDuration,
          SukoonMotion.travel);
    });

    testWidgets('switcher swaps children with fade through',
        (WidgetTester tester) async {
      Widget build(int tab) => _host(
            SukoonTransitionSwitcher(
              child: KeyedSubtree(
                key: ValueKey<int>(tab),
                child: Text('تبويب $tab'),
              ),
            ),
          );
      await tester.pumpWidget(build(0));
      expect(find.text('تبويب 0'), findsOneWidget);
      await tester.pumpWidget(build(1));
      await tester.pumpAndSettle();
      expect(find.text('تبويب 1'), findsOneWidget);
    });

    testWidgets('page route pushes and pops', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (BuildContext context) => FilledButton(
              onPressed: () => context.pushSukoon(
                const Scaffold(body: Text('الصفحة الثانية')),
                kind: SukoonTransitionKind.sharedAxisScaled,
              ),
              child: const Text('افتح'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('افتح'));
      await tester.pumpAndSettle();
      expect(find.text('الصفحة الثانية'), findsOneWidget);
    });

    testWidgets('container transform opens on tap',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SukoonContainerTransform<void>(
            closedBuilder: (BuildContext context, VoidCallback open) =>
                ListTile(title: const Text('بطاقة'), onTap: open),
            openBuilder: (BuildContext context, VoidCallback close) =>
                const Scaffold(body: Text('مفتوحة')),
          ),
        ),
      );
      await tester.tap(find.text('بطاقة'));
      await tester.pumpAndSettle();
      expect(find.text('مفتوحة'), findsOneWidget);
    });
  });

  group('stagger', () {
    test('config converts to LiveOptions', () {
      final options = SukoonStaggerConfig.swift.toLiveOptions();
      expect(options.showItemInterval, const Duration(milliseconds: 40));
      expect(options.showItemDuration, SukoonMotion.bloom);
    });

    testWidgets('bloom entrance fades in with animation value',
        (WidgetTester tester) async {
      final AnimationController controller = AnimationController(
        vsync: tester,
        duration: const Duration(milliseconds: 300),
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          SukoonBloomEntrance(
            animation: controller,
            child: const Text('بذرة'),
          ),
        ),
      );
      // Scope to the entrance itself: the host app contains other
      // Opacity widgets (opacity 1) earlier in the tree.
      Opacity opacity() => tester.widget<Opacity>(
            find.descendant(
              of: find.byType(SukoonBloomEntrance),
              matching: find.byType(Opacity),
            ),
          );
      expect(opacity().opacity, 0);
      controller.value = 1;
      await tester.pump();
      expect(opacity().opacity, 1);
    });

    testWidgets('staggered list renders items', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SukoonStaggeredList(
            itemCount: 3,
            itemBuilder: (_, int i) => Text('عنصر $i'),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      // VisibilityDetector schedules a 500ms update timer on paint.
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('عنصر 0'), findsOneWidget);
      expect(find.text('عنصر 2'), findsOneWidget);
      // Dispose so VisibilityDetector timers drain before invariants.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 600));
    });

    testWidgets('staggered grid renders cells', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SukoonStaggeredGrid(
            itemCount: 4,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
            ),
            itemBuilder: (_, int i) => Text('خلية $i'),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      // VisibilityDetector schedules a 500ms update timer on paint.
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('خلية 3'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 600));
    });
  });

  group('timeline', () {
    test('seed bloom movie has token duration and sane end values', () {
      final MovieTween movie = SukoonSeedBloomMovie.build();
      expect(movie.duration, SukoonSeedBloomMovie.totalDuration);
      final Movie end = movie.transform(1);
      expect(end.opacity, closeTo(1, 0.001));
      expect(end.scale, closeTo(1, 0.001));
      expect(end.rise, closeTo(0, 0.001));
      expect(end.seedGlow, closeTo(0, 0.001));
      final Movie start = movie.transform(0);
      expect(start.opacity, closeTo(0, 0.001));
    });

    testWidgets('seed bloom completes and shows child',
        (WidgetTester tester) async {
      bool completed = false;
      await tester.pumpWidget(
        _host(
          SukoonSeedBloom(
            onCompleted: () => completed = true,
            child: const Text('تفتّح'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('تفتّح'), findsOneWidget);
      expect(completed, isTrue);
    });

    testWidgets('mirror animates without crashing',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SukoonMirror<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: const Duration(milliseconds: 200),
            builder: (_, double v, Widget? child) =>
                Opacity(opacity: v, child: child),
            child: const Text('نبض'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('نبض'), findsOneWidget);
    });
  });

  group('mesh', () {
    test('data builder makes a 3x3 mesh and cycles colors', () {
      final mesh = SukoonMeshData.build(
        const <Color>[Color(0xFF0B6552), Color(0xFFC98A2E)],
        centerOffset: const Offset(10, -10),
      );
      expect(mesh.width, 3);
      expect(mesh.height, 3);
      expect(mesh.vertices, hasLength(9));
      expect(mesh.colors, hasLength(9));
      // Center vertex is clamped inside the field.
      expect(mesh.vertices[4].x, inInclusiveRange(0.15, 0.85));
      expect(mesh.vertices[4].y, inInclusiveRange(0.15, 0.85));
    });

    test('preset colors produce nine entries', () {
      expect(SukoonMeshData.fromPreset(SukoonPreset.onyxOlive), hasLength(9));
    });

    testWidgets('mesh gradient renders child', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            height: 200,
            child: SukoonMeshGradient(child: Center(child: Text('شبكة'))),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('شبكة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('shader + vector guards', () {
    testWidgets('shader box shows fallback for a missing asset',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const SukoonShaderBox(
            assetKey: 'shaders/does_not_exist.frag',
            fallback: Text('بديل هادئ'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('بديل هادئ'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shader sampler disabled renders child as-is',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SukoonShaderSampler(
            enabled: false,
            builder: (_, _, _) {},
            child: const Text('محتوى'),
          ),
        ),
      );
      expect(find.text('محتوى'), findsOneWidget);
    });

    testWidgets('vector graphic shows placeholder/error, never crashes',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          SukoonVectorGraphic.asset(
            'assets/vec/missing.vec',
            width: 80,
            height: 80,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
    });
  });
}
