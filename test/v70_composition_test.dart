import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child) => MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, built) => Directionality(
        textDirection: TextDirection.rtl,
        child: built!,
      ),
      home: Scaffold(body: child),
    );

void main() {
  test('hue worlds pass AA for ink-on-tint and on-primary', () {
    for (final w in SukoonHueWorld.all) {
      expect(w.inkOnTintAA, isTrue, reason: w.name);
      expect(w.onPrimaryAA, isTrue, reason: w.name);
    }
  });

  test('composition audit passes hero composer, fails slop', () {
    expect(
        SukoonCompositionAudit.audit(const SukoonCompositionInput()).passes,
        isTrue);
    final slop = SukoonCompositionAudit.audit(const SukoonCompositionInput(
      primaryActions: 3,
      heroRatio: 0.1,
      hueFamilies: 4,
      equalCardStack: 3,
      hasGradient: true,
      hasGlow: true,
      emojiIcons: 2,
      questionHeadline: false,
      trustRowRealLogos: false,
    ));
    expect(slop.passes, isFalse);
    expect(slop.score, greaterThan(5));
  });

  testWidgets('hero app renders question and submits once',
      (tester) async {
    String? submitted;
    await tester.pumpWidget(_wrap(SukoonHeroApp(
      world: SukoonHueWorld.sand,
      appName: 'واصل',
      appTagline: 'تتبّع أي شحنة',
      statusPill: 'تم التسليم',
      heroTitle: 'حذاء جديد',
      heroSub: 'تم التسليم اليوم',
      fromLabel: 'القاهرة',
      toLabel: 'شنتشن',
      question: 'فين شحنتي؟',
      questionSub: 'الصق رقمًا أو رابطًا.',
      hint: 'الصق هنا',
      buttonLabel: 'الصق وتتبّع',
      onSubmit: (v) => submitted = v,
    )));
    expect(find.text('فين شحنتي؟'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'ABC123');
    await tester.ensureVisible(find.text('الصق وتتبّع'));
    await tester.tap(find.text('الصق وتتبّع'));
    expect(submitted, 'ABC123');
  });

  testWidgets('logo dialog toggles grid and selects', (tester) async {
    int? picked;
    await tester.pumpWidget(_wrap(Center(
      child: SukoonLogoSheetDialog(
        world: SukoonHueWorld.sand,
        title: 'مساحاتك',
        subtitle: 'بدّل بين مساحات العمل',
        items: const [
          SukoonWorkspaceItem(
              brand: SukoonBrand.google,
              name: 'مساحة العمل',
              subtitle: 'workspace.example'),
          SukoonWorkspaceItem(
              brand: SukoonBrand.github,
              name: 'مشاريع الكود',
              subtitle: 'github.example'),
        ],
        onSelect: (i) => picked = i,
      ),
    )));
    expect(find.text('مساحاتك'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    await tester.tap(find.text('مشاريع الكود'));
    expect(picked, 1);
    await tester.tap(find.byIcon(Icons.grid_view_rounded));
    await tester.pump();
    expect(find.text('مساحة العمل'), findsOneWidget);
  });
}
