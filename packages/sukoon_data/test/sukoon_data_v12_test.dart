// v12 additions: Bloc calm states/observer, i18n sample parity,
// Arabic relative time, money/number formatting, timezones.
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_data/sukoon_data.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

class _OrdersCubit extends SukoonCubit<List<String>> {}

Widget _host(Widget child) => MaterialApp(
  theme: SukoonTheme.light(),
  home: Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(body: child),
  ),
);

void main() {
  group('sukoonRelativeTime (Arabic plurals)', () {
    final DateTime now = DateTime(2026, 12, 24, 18, 0);
    String ago(Duration d) => sukoonRelativeTime(now.subtract(d), now: now);

    test('now / minutes', () {
      expect(ago(const Duration(seconds: 10)), 'الآن');
      expect(ago(const Duration(minutes: 1)), 'منذ دقيقة');
      expect(ago(const Duration(minutes: 2)), 'منذ دقيقتين');
      expect(ago(const Duration(minutes: 5)), 'منذ ٥ دقائق');
      expect(ago(const Duration(minutes: 11)), 'منذ ١١ دقيقة');
      expect(ago(const Duration(minutes: 45)), 'منذ ٤٥ دقيقة');
    });

    test('hours / days / weeks / months / years', () {
      expect(ago(const Duration(hours: 1)), 'منذ ساعة');
      expect(ago(const Duration(hours: 2)), 'منذ ساعتين');
      expect(ago(const Duration(hours: 3)), 'منذ ٣ ساعات');
      expect(ago(const Duration(days: 1)), 'منذ يوم');
      expect(ago(const Duration(days: 2)), 'منذ يومين');
      expect(ago(const Duration(days: 5)), 'منذ ٥ أيام');
      expect(ago(const Duration(days: 14)), 'منذ أسبوعين');
      expect(ago(const Duration(days: 60)), 'منذ شهرين');
      expect(ago(const Duration(days: 400)), 'منذ سنة');
    });

    test('future + latin digits + english', () {
      expect(
        sukoonRelativeTime(now.add(const Duration(hours: 1)), now: now),
        'بعد ساعة',
      );
      expect(
        sukoonRelativeTime(
          now.subtract(const Duration(minutes: 5)),
          now: now,
          arabicDigits: false,
        ),
        'منذ 5 دقائق',
      );
      expect(
        sukoonRelativeTime(
          now.subtract(const Duration(minutes: 5)),
          now: now,
          locale: 'en',
        ),
        '5 minutes ago',
      );
    });
  });

  group('digits + money + numbers', () {
    test('digit conversion round-trips', () {
      expect(sukoonArabicDigits('0123456789'), '٠١٢٣٤٥٦٧٨٩');
      expect(sukoonLatinDigits('٠١٢٣٤٥'), '012345');
      expect(sukoonLatinDigits('۰۱۲۳'), '0123');
    });

    test('EGP/SAR/USD formatting', () {
      final String egp = SukoonMoney.format(1250.5, 'EGP');
      expect(egp, contains('ج.م'));
      expect(egp, contains('١'));
      expect(SukoonMoney.format(99, 'SAR'), contains('ر.س'));
      final String usd = SukoonMoney.format(10, 'USD');
      expect(usd, contains(r'$'));
      expect(
        SukoonMoney.format(1250, 'EGP', arabicDigits: false),
        contains('1'),
      );
      expect(SukoonMoney.compact(12000, 'EGP'), contains('ج.م'));
    });

    test('number/compact/percent do not throw and localize', () {
      expect(sukoonFormatNumber(1234567), contains('١'));
      expect(sukoonFormatNumber(1234, arabicDigits: false), contains('1'));
      expect(sukoonFormatCompact(1500000), isNotEmpty);
      expect(sukoonFormatPercent(0.42), contains('٤٢'));
    });
  });

  group('SukoonTimeZones', () {
    test('Cairo winter offset is +02, Riyadh +03', () {
      final DateTime jan = DateTime.utc(2026, 1, 15, 12);
      expect(
        SukoonTimeZones.offsetAt(jan, SukoonTimeZones.cairo),
        const Duration(hours: 2),
      );
      expect(
        SukoonTimeZones.offsetAt(jan, SukoonTimeZones.riyadh),
        const Duration(hours: 3),
      );
      expect(SukoonTimeZones.inZone(jan, SukoonTimeZones.cairo).hour, 14);
    });

    test('unknown zone falls back to UTC, never throws', () {
      final DateTime instant = DateTime.utc(2026, 6, 1, 9, 30);
      expect(SukoonTimeZones.inZone(instant, 'Mars/Olympus').hour, 9);
      expect(
        SukoonTimeZones.formatInZone(instant, SukoonTimeZones.cairo),
        isNotEmpty,
      );
    });
  });

  group('SukoonI18n sample', () {
    test('ar/en key parity + valid JSON', () {
      final Set<String> ar = SukoonI18n.flattenedKeys(
        SukoonI18n.sampleTranslations['ar']!,
      );
      final Set<String> en = SukoonI18n.flattenedKeys(
        SukoonI18n.sampleTranslations['en']!,
      );
      expect(ar, en);
      expect(ar, contains('wallet.balance'));
      final Object? decoded = jsonDecode(
        SukoonI18n.sampleTranslationsJson('ar'),
      );
      expect(decoded, isA<Map<String, dynamic>>());
      expect(SukoonI18n.supportedLocales.first, const Locale('ar'));
    });

    testWidgets('locale toggle renders guarded without easy_localization', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_host(const SukoonLocaleToggle()));
      expect(find.text('عربي'), findsOneWidget);
      expect(find.text('EN'), findsOneWidget);
    });
  });

  group('Bloc integration', () {
    test('SukoonCubit.run: success, empty, failure (guarded)', () async {
      final _OrdersCubit cubit = _OrdersCubit();
      await cubit.run(() async => <String>['a']);
      expect(cubit.state.phase, SukoonBlocPhase.success);
      await cubit.run(() async => <String>[]);
      expect(cubit.state.phase, SukoonBlocPhase.empty);
      await cubit.run(() async => throw StateError('boom'));
      expect(cubit.state.phase, SukoonBlocPhase.failure);
      expect(cubit.state.errorMessage, contains('حاول'));
      await cubit.close();
    });

    test('observer logs in Sukoon style via sink', () async {
      final List<String> lines = <String>[];
      final BlocObserver previous = Bloc.observer;
      SukoonBlocObserver.install(enabled: true, sink: lines.add);
      final _OrdersCubit cubit = _OrdersCubit();
      await cubit.run(() async => <String>['x']);
      await cubit.close();
      Bloc.observer = previous;
      expect(lines.any((String l) => l.contains('🌿')), isTrue);
      expect(lines.any((String l) => l.contains('_OrdersCubit')), isTrue);
    });

    testWidgets('async builder: loading → empty → data → error+retry', (
      WidgetTester tester,
    ) async {
      final _OrdersCubit cubit = _OrdersCubit();
      addTearDown(cubit.close);
      await tester.pumpWidget(
        _host(
          BlocProvider<_OrdersCubit>.value(
            value: cubit,
            child: SukoonAsyncBlocBuilder<_OrdersCubit, List<String>>(
              onRetry: () {},
              builder: (BuildContext c, List<String> data) =>
                  Text('items:${data.length}'),
            ),
          ),
        ),
      );
      // initial = loading skeleton
      expect(find.byType(SukoonSkeletonList), findsOneWidget);

      await cubit.run(() async => <String>[]);
      await tester.pump();
      expect(find.text('لا شيء هنا بعد'), findsOneWidget);

      await cubit.run(() async => <String>['a', 'b']);
      await tester.pump();
      expect(find.text('items:2'), findsOneWidget);

      await cubit.run(() async => throw StateError('x'));
      await tester.pump();
      expect(find.text('تعذّر التحميل بهدوء'), findsOneWidget);
      expect(find.text('حاول مرة أخرى'), findsOneWidget);
    });
  });
}
