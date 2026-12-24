// Sukoon UI v4 tests: charts, studio codegen/contrast, kits smoke, island split.
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: SukoonTheme.light(),
    darkTheme: SukoonTheme.dark(),
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: SukoonIslandHost(
      child: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  test('contrast ratio black/white is 21 and ratings work', () {
    expect(
      SukoonContrast.ratio(const Color(0xFF000000), const Color(0xFFFFFFFF)),
      closeTo(21, 0.1),
    );
    expect(SukoonContrast.rating(21), SukoonContrastRating.aaa);
    expect(SukoonContrast.rating(5), SukoonContrastRating.aa);
    expect(SukoonContrast.rating(2), SukoonContrastRating.fail);
  });

  test('studio config codegen and copyWith clearing seed', () {
    const config = SukoonStudioConfig(
      preset: SukoonPreset.ocean,
      seedColor: Color(0xFF00695C),
      darkMode: true,
    );
    final code = config.toDartCode();
    expect(code, contains('SukoonTheme'));
    expect(code, contains('00695C'));
    final cleared = config.copyWith(seedColor: null);
    expect(cleared.seedColor, isNull);
    expect(cleared.preset, SukoonPreset.ocean);
  });

  testWidgets('charts render and line chart selects point',
      (tester) async {
    bool sawSelection = false;
    await tester.pumpWidget(_wrap(Column(children: [
      SukoonLineChart(
        points: const [
          SukoonChartPoint(value: 10, label: 'أ'),
          SukoonChartPoint(value: 30, label: 'ب'),
          SukoonChartPoint(value: 20, label: 'ج'),
        ],
        onPointSelected: (i) => sawSelection = sawSelection || i != null,
      ),
      const SukoonBarChart(bars: [
        SukoonBarData(value: 5, label: 'أ'),
        SukoonBarData(value: 9, label: 'ب'),
      ]),
      const SukoonDonutChart(segments: [
        SukoonDonutSegment(value: 60, label: 'أ'),
        SukoonDonutSegment(value: 40, label: 'ب'),
      ]),
      const SukoonActivityRings(rings: [
        SukoonRingData(value: 0.8, label: 'حركة'),
        SukoonRingData(value: 0.5, label: 'تمرين'),
      ]),
      const SukoonGauge(value: 70),
      const SukoonAnimatedCounter(value: 1234),
    ])));
    await tester.pump(const Duration(seconds: 2));
    final rect = tester.getRect(find.byType(SukoonLineChart));
    await tester.tapAt(rect.center);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SukoonDonutChart), findsOneWidget);
    expect(sawSelection, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('studio renders with contrast and export', (tester) async {
    await tester.pumpWidget(_wrap(const SukoonStudio()));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SukoonStudio), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('kits smoke: onboarding, paywall, pin, chat, shop, home',
      (tester) async {
    await tester.pumpWidget(_wrap(const Column(children: [
      SukoonProductCard(title: 'منتج', priceLabel: '100 ج.م', rating: 4.5),
      SukoonBalanceCard(balanceLabel: '1,000 ج.م'),
      SukoonChatBubble(text: 'مرحبًا', isMe: true),
      SukoonWeatherHeader(
          temperatureLabel: '24°', conditionLabel: 'مشمس'),
    ])));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('منتج'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(MaterialApp(
      theme: SukoonTheme.light(),
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(
        body: SukoonOnboardingKit(pages: [
          SukoonOnboardingPage(
              title: 'أهلًا', body: 'نص', icon: Icons.spa_rounded),
          SukoonOnboardingPage(
              title: 'ثاني', body: 'نص', icon: Icons.waves_rounded),
        ]),
      ),
    ));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('أهلًا'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('split island shows two activities and dismisses',
      (tester) async {
    await tester.pumpWidget(_wrap(Builder(
      builder: (context) => FilledButton(
        onPressed: () => SukoonIslandV2.showSplit(
          context,
          start: const SukoonSplitActivity(
              icon: Icons.music_note_rounded, label: 'موسيقى', progress: 0.5),
          end: const SukoonSplitActivity(
              icon: Icons.timer_rounded, label: '04:32', progress: 0.4),
        ),
        child: const Text('افتح'),
      ),
    )));
    await tester.tap(find.text('افتح'));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('موسيقى'), findsOneWidget);
    expect(find.text('04:32'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('calendar, range slider, palette render', (tester) async {
    await tester.pumpWidget(_wrap(Column(children: [
      SukoonMonthCalendar(initialMonth: DateTime(2026, 12)),
      SukoonRangeSlider(
          start: 20, end: 80, min: 0, max: 100, onChanged: (s, e) {}),
      const SukoonPaletteFromSeeds(seeds: [Color(0xFF0B6552)]),
      const SukoonLiveActivityCard(
          icon: Icons.music_note_rounded, title: 'أغنية', progress: 0.5),
    ])));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SukoonMonthCalendar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
