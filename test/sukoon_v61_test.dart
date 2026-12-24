import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child, {bool dark = true}) {
  return MaterialApp(
    theme: SukoonTheme.light(preset: SukoonPreset.onyxOlive),
    darkTheme: SukoonTheme.dark(preset: SukoonPreset.onyxOlive),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: SukoonIslandHost(child: Scaffold(body: child)),
  );
}

Future<void> _loadFonts() async {
  final FontLoader arabic = FontLoader('SukoonArabic');
  for (final String w in <String>['Light', 'Regular', 'Medium', 'SemiBold', 'Bold']) {
    arabic.addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-$w.ttf'));
  }
  await arabic.load();
  final FontLoader latin = FontLoader('SukoonSans');
  latin.addFont(rootBundle.load('assets/fonts/Inter-Variable.ttf'));
  await latin.load();
}

void main() {
  setUpAll(_loadFonts);
  group('currency', () {
    test('conversion math', () {
      expect(SukoonCurrency.egp.convert(100), closeTo(4850, 0.001));
      expect(SukoonCurrency.egp.toUsd(4850), closeTo(100, 0.001));
      expect(SukoonCurrency.usd.convert(42), 42);
    });
    test('formatter', () {
      expect(SukoonMoneyFormatter.format(2847.16, currency: SukoonCurrency.usd),
          r'$2,847.16');
      expect(SukoonMoneyFormatter.format(100, currency: SukoonCurrency.egp),
          '4,850.00 ج.م');
      expect(
          SukoonMoneyFormatter.format(10, currency: SukoonCurrency.usd, hidden: true),
          '••••••');
      expect(
          SukoonMoneyFormatter.format(10, currency: SukoonCurrency.usd, signed: true),
          r'+$10.00');
      expect(
          SukoonMoneyFormatter.format(1234.5, currency: SukoonCurrency.usd,
              arabicDigits: true),
          contains('١'));
    });
  });

  group('keypad', () {
    test('press logic', () {
      final SukoonKeypadLogic k = SukoonKeypadLogic();
      k.press('5');
      k.press('0');
      k.press('.');
      k.press('2');
      k.press('5');
      k.press('9'); // beyond 2 decimals: ignored
      expect(k.input, '50.25');
      expect(k.value, 50.25);
      k.press('back');
      expect(k.input, '50.2');
      k.press('clear');
      expect(k.input, '0');
      k.setValue(12.5);
      expect(k.value, 12.5);
    });
  });

  group('auto theme', () {
    test('pick rules', () {
      expect(
          SukoonAutoTheme.pick(
              now: DateTime(2026, 12, 24, 23),
              content: SukoonAutoContent.wallet),
          SukoonPreset.onyxOlive);
      expect(SukoonAutoTheme.pick(now: DateTime(2026, 12, 24, 23)),
          SukoonPreset.midnight);
      expect(SukoonAutoTheme.pick(now: DateTime(2026, 12, 24, 12)),
          SukoonPreset.sukoon);
      expect(
          SukoonAutoTheme.pick(
              now: DateTime(2026, 12, 24, 12), batteryPercent: 10),
          SukoonPreset.mono);
      expect(SukoonAutoTheme.modeFor(DateTime(2026, 12, 24, 23)),
          ThemeMode.dark);
      expect(SukoonAutoTheme.modeFor(DateTime(2026, 12, 24, 12)),
          ThemeMode.light);
    });
  });

  group('guard', () {
    test('contrast ratio', () {
      expect(
          SukoonGuard.contrastRatio(
              const Color(0xFF000000), const Color(0xFFFFFFFF)),
          closeTo(21, 0.5));
      expect(
          SukoonGuard.checkTheme(
              SukoonTheme.dark(preset: SukoonPreset.onyxOlive).colorScheme),
          isEmpty);
    });
  });

  testWidgets('wallet screen smoke + hide balance', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_wrap(const SukoonWalletScreen()));
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('محفظة سكون'), findsOneWidget);
    expect(find.text('إرسال'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_rounded));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('••••••'), findsWidgets);
  });

  testWidgets('ai chat greeting + composer morph', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_wrap(
        const SukoonAIChatScreen(userName: 'مصطفى'), dark: false));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('مصطفى'), findsWidgets);
    expect(find.byIcon(Icons.graphic_eq_rounded), findsWidgets);
    await tester.enterText(find.byType(TextField), 'مرحبا');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byIcon(Icons.arrow_upward_rounded), findsOneWidget);
  });

  testWidgets('markdown renders heading list code', (tester) async {
    await tester.pumpWidget(_wrap(const SukoonMarkdownText(
      text: '# عنوان\n- نقطة أولى\nاستخدم `SukoonApp` الآن',
      style: TextStyle(color: Color(0xFFFFFFFF)),
    )));
    await tester.pump();
    expect(find.textContaining('عنوان', findRichText: true), findsWidgets);
    expect(find.textContaining('نقطة أولى', findRichText: true), findsWidgets);
  });

  testWidgets('model picker opens', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_wrap(
        const SukoonAIChatScreen(userName: 'مصطفى'), dark: false));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('سكون تلقائي').first);
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('اختر النموذج'), findsOneWidget);
    expect(find.text('سكون عميق'), findsOneWidget);
  });
}
