import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/glass/sukoon_glass_motion_v15.dart';

Widget _app(Widget child, {bool reduced = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduced),
  child: Directionality(
    textDirection: TextDirection.rtl,
    child: Center(child: child),
  ),
);

void main() {
  testWidgets('stagger renders all children and settles', (tester) async {
    await tester.pumpWidget(
      _app(
        const SukoonGlassStagger(
          children: [Text('أ'), Text('ب'), Text('ج')],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('أ'), findsOneWidget);
    expect(find.text('ج'), findsOneWidget);
  });

  testWidgets('stagger reduced motion renders instantly', (tester) async {
    await tester.pumpWidget(
      _app(const SukoonGlassStagger(children: [Text('هادئ')]), reduced: true),
    );
    expect(find.text('هادئ'), findsOneWidget);
  });

  testWidgets('pressable fires tap and keeps layout slot', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        SukoonGlassPressable(
          onTap: () => taps++,
          semanticLabel: 'زر',
          child: const SizedBox(width: 120, height: 48, child: Text('اضغط')),
        ),
      ),
    );
    final before = tester.getRect(find.text('اضغط'));
    await tester.tap(find.text('اضغط'));
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(tester.getRect(find.text('اضغط')), before);
  });

  testWidgets('magnify dock renders items', (tester) async {
    await tester.pumpWidget(
      _app(
        const SukoonGlassMagnifyDock(
          children: [Text('١'), Text('٢'), Text('٣')],
        ),
      ),
    );
    expect(find.text('٢'), findsOneWidget);
  });

  testWidgets('shared element renders child', (tester) async {
    await tester.pumpWidget(
      _app(const SukoonGlassShared(tag: 'card', child: Text('بطاقة'))),
    );
    expect(find.text('بطاقة'), findsOneWidget);
  });
}
