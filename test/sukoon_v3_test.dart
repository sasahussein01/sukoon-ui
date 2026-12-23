// Sukoon UI v3 widget tests: presets, new components, island, effects.
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child, {SukoonPreset preset = SukoonPreset.sukoon}) {
  return MaterialApp(
    theme: SukoonTheme.light(preset: preset),
    darkTheme: SukoonTheme.dark(preset: preset),
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: SukoonIslandHost(
      child: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  test('all presets produce light and dark schemes', () {
    for (final SukoonPreset preset in SukoonPreset.values) {
      expect(preset.colorScheme(Brightness.light).brightness, Brightness.light);
      expect(preset.colorScheme(Brightness.dark).brightness, Brightness.dark);
      expect(SukoonTheme.light(preset: preset).useMaterial3, isTrue);
      expect(SukoonTheme.dark(preset: preset).brightness, Brightness.dark);
    }
    expect(
      SukoonTheme.fromSeed(const Color(0xFF7C4DFF)).colorScheme.primary,
      isNotNull,
    );
  });

  testWidgets('OTP input completes', (WidgetTester tester) async {
    String? completed;
    await tester.pumpWidget(
      _wrap(
        SukoonOtpInput(
          length: 4,
          onCompleted: (String code) => completed = code,
        ),
      ),
    );
    await tester.enterText(find.byType(TextField).first, '1234');
    await tester.pump();
    expect(completed, '1234');
  });

  testWidgets('rating stars, stepper, chip group respond', (
    WidgetTester tester,
  ) async {
    double rating = 0;
    int qty = 1;
    Set<int> chips = <int>{0};
    await tester.pumpWidget(
      _wrap(
        Column(
          children: <Widget>[
            SukoonRatingStars(
              value: rating,
              onChanged: (double v) => rating = v,
            ),
            SukoonStepper(value: qty, onChanged: (int v) => qty = v),
            SukoonChipGroup(
              labels: const <String>['أ', 'ب'],
              selected: chips,
              onChanged: (Set<int> s) => chips = s,
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.star_outline_rounded).at(2));
    expect(rating, 3);
    await tester.tap(find.byIcon(Icons.add_rounded));
    expect(qty, 2);
    await tester.tap(find.text('ب'));
    expect(chips, <int>{1});
  });

  testWidgets('preset picker and grouped list render', (
    WidgetTester tester,
  ) async {
    SukoonPreset picked = SukoonPreset.sukoon;
    await tester.pumpWidget(
      _wrap(
        Column(
          children: <Widget>[
            SukoonPresetPicker(
              selected: picked,
              onChanged: (SukoonPreset p) => picked = p,
            ),
            const SukoonGroupedList(
              header: 'عام',
              children: <Widget>[
                SukoonSettingsTile(
                  icon: Icons.language_rounded,
                  title: 'اللغة',
                ),
              ],
            ),
          ],
        ),
      ),
    );
    expect(find.text('محيط'), findsOneWidget);
    await tester.tap(find.text('محيط'));
    expect(picked, SukoonPreset.ocean);
    expect(find.text('اللغة'), findsOneWidget);
  });

  testWidgets('island shows, expands and dismisses', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (BuildContext context) => FilledButton(
            onPressed: () => SukoonIsland.success(context, 'تم الحفظ'),
            child: const Text('أظهر'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('أظهر'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('تم الحفظ'), findsWidgets);
    await tester.tap(find.text('تم الحفظ').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('اكتمل بنجاح'), findsOneWidget);
    SukoonIsland.dismiss();
    await tester.pump(const Duration(milliseconds: 700));
  });

  testWidgets('empty state, skeleton, stat card, timeline render', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const Column(
          children: <Widget>[
            SukoonEmptyState(title: 'لا شيء هنا', message: 'جرّب لاحقًا'),
            SukoonSkeletonList(count: 2),
            SukoonStatCard(label: 'خطوات', value: 100, delta: '+5%'),
            SukoonTimeline(
              items: <({String title, String? subtitle, bool done})>[
                (title: 'بدأ', subtitle: null, done: true),
              ],
            ),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('لا شيء هنا'), findsOneWidget);
    expect(find.text('خطوات'), findsOneWidget);
    expect(find.text('بدأ'), findsOneWidget);
  });

  testWidgets('sounds are off by default and safe to call', (
    WidgetTester tester,
  ) async {
    expect(SukoonSounds.instance.enabled, isFalse);
    await SukoonSounds.instance.success(); // no-op, must not throw
  });
}
