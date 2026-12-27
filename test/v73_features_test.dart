// v73: Arabic utilities, validators, zakat/hijri/qibla, widgets.
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

void main() {
  group('Arabic text', () {
    test('digits and money grouping', () {
      expect(SukoonArabicText.digits(1234), '١٢٣٤');
      expect(SukoonArabicText.money(48250), '٤٨٬٢٥٠');
      expect(SukoonArabicText.money(-1500), '−١٬٥٠٠');
    });
    test('plural forms', () {
      String p(int n) => SukoonArabicText.counted(
        n,
        one: 'رسالة واحدة',
        two: 'رسالتان',
        few: 'رسائل',
        many: 'رسالة',
      );
      expect(p(1), 'رسالة واحدة');
      expect(p(2), 'رسالتان');
      expect(p(3), '٣ رسائل');
      expect(p(15), '١٥ رسالة');
    });
    test('relative time', () {
      final now = DateTime(2026, 12, 28, 12);
      expect(
        SukoonArabicText.relativeTime(
          now.subtract(const Duration(minutes: 5)),
          now: now,
        ),
        'قبل ٥ دقائق',
      );
      expect(
        SukoonArabicText.relativeTime(
          now.subtract(const Duration(days: 1)),
          now: now,
        ),
        'أمس',
      );
    });
    test('rtl detection and phone', () {
      expect(SukoonArabicText.isRtl('مرحبا'), isTrue);
      expect(SukoonArabicText.isRtl('hello'), isFalse);
      expect(SukoonArabicText.egyptianPhone('01001234567'), '٠١٠٠ ١٢٣ ٤٥٦٧');
    });
  });

  group('validators', () {
    test('egyptian and saudi mobile', () {
      expect(SukoonValidators.egyptianMobile('01001234567'), isNull);
      expect(SukoonValidators.egyptianMobile('01301234567'), isNotNull);
      expect(SukoonValidators.saudiMobile('0501234567'), isNull);
      expect(SukoonValidators.saudiMobile('+966501234567'), isNull);
    });
    test('iban mod-97', () {
      expect(
        SukoonValidators.isValidIban('GB29 NWBK 6016 1331 9268 19'),
        isTrue,
      );
      expect(
        SukoonValidators.isValidIban('GB29 NWBK 6016 1331 9268 18'),
        isFalse,
      );
    });
    test('card luhn and brand', () {
      expect(SukoonValidators.isValidCard('4242 4242 4242 4242'), isTrue);
      expect(SukoonValidators.isValidCard('4242 4242 4242 4241'), isFalse);
      expect(SukoonValidators.cardBrand('4242424242424242'), 'Visa');
    });
    test('egyptian national id shape', () {
      expect(
        SukoonValidators.isValidEgyptianNationalId('29001011234567'),
        isTrue,
      );
      expect(
        SukoonValidators.isValidEgyptianNationalId('29013011234567'),
        isFalse,
      );
    });
  });

  group('hijri, zakat, qibla, debt', () {
    test('hijri tabular conversion sanity', () {
      // 2026-12-28 is around 18 Rajab 1448 (tabular).
      final h = SukoonHijriDate.fromGregorian(DateTime(2026, 12, 28));
      expect(h.year, 1448);
      expect(h.month, inInclusiveRange(6, 8));
      expect(h.day, inInclusiveRange(1, 30));
    });
    test('zakat nisab and amount', () {
      expect(SukoonZakat.nisab(4200), 357000);
      expect(SukoonZakat.amount(wealth: 400000, goldPricePerGram: 4200), 10000);
      expect(SukoonZakat.amount(wealth: 100000, goldPricePerGram: 4200), 0);
    });
    test('qibla from Cairo points south-east', () {
      final b = sukoonQiblaBearing(30.0444, 31.2357);
      expect(b, inInclusiveRange(130, 145));
    });
    test('debt plan', () {
      final plan = SukoonDebtPlan.compute(balance: 12000, monthlyPayment: 1000);
      expect(plan.months, 12);
      expect(plan.neverPaysOff, isFalse);
      final never = SukoonDebtPlan.compute(
        balance: 100000,
        monthlyPayment: 100,
        annualRatePercent: 24,
      );
      expect(never.neverPaysOff, isTrue);
    });
    test('password and deep link', () {
      final pw = sukoonGeneratePassword(length: 20);
      expect(pw.length, 20);
      final link = SukoonDeepLink.parse('sukoon://product/42?ref=share');
      expect(link?.host, 'product');
      expect(link?.id, '42');
      expect(link?.query['ref'], 'share');
    });
  });

  group('async helpers', () {
    test('result map', () {
      const r = SukoonOk<int>(2);
      expect(r.map((v) => v * 3).valueOrNull, 6);
      const e = SukoonErr<int>('مشكلة');
      expect(e.errorOrNull, 'مشكلة');
    });
    test('ttl cache', () async {
      final cache = SukoonTtlCache<String, int>();
      var loads = 0;
      final a = await cache.fetch('k', () async => ++loads);
      final b = await cache.fetch('k', () async => ++loads);
      expect(a, 1);
      expect(b, 1);
    });
    test('retry succeeds after failures', () async {
      var tries = 0;
      final v = await sukoonRetry(() async {
        tries++;
        if (tries < 3) throw StateError('x');
        return 7;
      }, baseDelay: const Duration(milliseconds: 1));
      expect(v, 7);
    });
  });

  group('v73 widgets', () {
    testWidgets('poll, leaderboard, receipt, zakat render', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: const [
                SukoonPoll(
                  question: 'أفضل وقت للتمرين؟',
                  options: ['الصبح', 'بالليل'],
                  votes: [120, 80],
                ),
                SukoonLeaderboard(entries: [('سارة', 2400), ('أحمد', 3100)]),
                SukoonReceipt(
                  title: 'فاتورة',
                  lines: [('قهوة', 90), ('كيك', 140)],
                ),
                SukoonSavingsGoal(title: 'عربية', saved: 45000, target: 150000),
              ],
            ),
          ),
        ),
      );
      expect(find.text('أفضل وقت للتمرين؟'), findsOneWidget);
      expect(find.text('الإجمالي'), findsOneWidget);
      await tester.tap(find.text('الصبح'));
      await tester.pump();
      expect(find.textContaining('صوت'), findsWidgets);
    });

    testWidgets('copy field and offline badge', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                SukoonCopyField(label: 'كود الدعوة', value: 'SK-4821'),
                SukoonOfflineQueueBadge(pending: 3),
                SukoonOfflineQueueBadge(pending: 0),
              ],
            ),
          ),
        ),
      );
      expect(find.text('SK-4821'), findsOneWidget);
      expect(find.textContaining('في الانتظار'), findsOneWidget);
    });
  });
}
