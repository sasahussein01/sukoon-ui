import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _host(Widget child) {
  return Directionality(
    textDirection: TextDirection.rtl,
    child: MediaQuery(
      data: const MediaQueryData(size: Size(390, 844)),
      child: SizedBox(width: 390, height: 844, child: child),
    ),
  );
}

void main() {
  testWidgets('social kit v5 pumps and like teaches the island', (
    WidgetTester tester,
  ) async {
    final SukoonIslandUsageProfile profile = SukoonIslandUsageProfile(
      now: () => DateTime(2026, 12, 26, 20),
    );
    await tester.pumpWidget(
      _host(
        SukoonSocialKitV20(
          profile: profile,
          animateBackdrop: false,
          now: DateTime(2026, 12, 26, 20),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('الأصدقاء'), findsOneWidget);
    expect(profile.totalInteractions, 0);
    await tester.tap(find.text('١٢٤'));
    await tester.pump();
    expect(profile.totalInteractions, 1);
    expect(
      profile.usageFor(SukoonLiveActivityKind.music).totalInteractions,
      1,
    );
  });

  testWidgets('travel kit v5 check-in teaches flight affinity', (
    WidgetTester tester,
  ) async {
    final SukoonIslandUsageProfile profile = SukoonIslandUsageProfile(
      now: () => DateTime(2026, 12, 26, 7),
    );
    await tester.pumpWidget(
      _host(
        SukoonTravelKitV20(
          profile: profile,
          animateBackdrop: false,
          now: DateTime(2026, 12, 26, 7),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('رحلتك القادمة'), findsOneWidget);
    await tester.tap(find.text('سجّل وصولك الآن'));
    await tester.pump();
    expect(find.text('تم تسجيل الوصول ✓'), findsOneWidget);
    expect(
      profile.usageFor(SukoonLiveActivityKind.flight).totalInteractions,
      1,
    );
  });

  test('kind labels are Arabic for every kind', () {
    for (final SukoonLiveActivityKind kind in SukoonLiveActivityKind.values) {
      expect(sukoonKindLabelAr(kind), isNotEmpty);
    }
  });
}
