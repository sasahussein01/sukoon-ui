// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// v15 Phase 1 Part A: glass refraction, Island v5, glass completeness.
/// Imports the new files directly (coordinator wires the exports).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/glass/sukoon_glass_components_v15.dart';
import 'package:sukoon_ui/src/sukoon/glass/sukoon_glass_refraction.dart';
import 'package:sukoon_ui/src/sukoon/glass/sukoon_island_v5.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _host(
  Widget child, {
  TextDirection dir = TextDirection.rtl,
  bool dark = false,
}) {
  return MaterialApp(
    theme: SukoonTheme.light(),
    darkTheme: SukoonTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: Directionality(
      textDirection: dir,
      child: Scaffold(
        body: SukoonBackdrop(
          preset: dark
              ? SukoonGlassPreset.onyxOliveGlass
              : SukoonGlassPreset.ivoryGlass,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Align(alignment: Alignment.topCenter, child: child),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('refraction tokens & contrast', () {
    test('saturation/contrast matrix is identity at 1/1', () {
      final List<double> m = sukoonGlassSaturationContrastMatrix(1, 1);
      expect(m.length, 20);
      expect(m[0], closeTo(1, 1e-9));
      expect(m[6], closeTo(1, 1e-9));
      expect(m[12], closeTo(1, 1e-9));
      expect(m[4], closeTo(0, 1e-9));
      expect(m[18], 1);
    });

    test('boost matrix raises saturation off-diagonals negative', () {
      final List<double> m = sukoonGlassSaturationContrastMatrix(1.24, 1.08);
      expect(m[1], lessThan(0)); // green bleeds out of red channel
      expect(m[0], greaterThan(1));
      expect(m[4], lessThan(0)); // contrast offset around mid-grey
    });

    test('reduce transparency kills boost + sweep, keeps edge', () {
      final SukoonGlassRefractionTokens r = SukoonGlassRefractionTokens.dark
          .resolve(
            const SukoonGlassAccessibility(
              reduceTransparency: true,
              highContrastOverBlur: true,
            ),
          );
      expect(r.saturation, 1);
      expect(r.contrast, 1);
      expect(r.specular, 0);
      expect(r.edgeLight, greaterThanOrEqualTo(0.9));
    });

    test('contrast tokens are stronger than v14 and layers separate', () {
      expect(
        SukoonGlassContrast.tokensLight.tintOpacity,
        greaterThan(SukoonGlassTokens.ivory.tintOpacity),
      );
      expect(
        SukoonGlassContrast.tokensLight.edgeOpacity,
        greaterThan(SukoonGlassTokens.ivory.edgeOpacity),
      );
      expect(
        SukoonGlassContrast.tokensDark.edgeOpacity,
        greaterThan(SukoonGlassTokens.onyxOlive.edgeOpacity),
      );
      expect(SukoonGlassContrast.darkLayers.toSet().length, 4);
      expect(
        SukoonGlassContrast.layer(true, 99),
        SukoonGlassContrast.darkLayers.last,
      );
      expect(sukoonGlassStrongInk(false), SukoonGlassContrast.inkStrong);
      expect(sukoonGlassStrongInk(true), SukoonGlassContrast.inkStrongDark);
    });

    testWidgets('refraction renders light, dark, petal, press sweep', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          SukoonGlassRefraction(
            petal: true,
            seedDot: true,
            padding: const EdgeInsets.all(20),
            onTap: () => taps++,
            child: const Text('زجاج انكساري'),
          ),
        ),
      );
      expect(find.text('زجاج انكساري'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsOneWidget);
      await tester.tap(find.byType(SukoonGlassRefraction));
      await tester.pump(const Duration(milliseconds: 200));
      expect(taps, 1);
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _host(
          const SukoonGlassRefraction(
            depthLevel: 2,
            padding: EdgeInsets.all(20),
            child: Text('محفظة داكنة'),
          ),
          dark: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('محفظة داكنة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reduce transparency renders solid (no backdrop filter)', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const SukoonGlassAccessibilityScope(
            accessibility: SukoonGlassAccessibility(reduceTransparency: true),
            child: SukoonGlassRefraction(
              padding: EdgeInsets.all(16),
              child: Text('صلب'),
            ),
          ),
        ),
      );
      expect(find.text('صلب'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNothing);
    });
  });

  group('island v5 recipes', () {
    test('every recipe carries its kind and content', () {
      expect(SukoonIslandRecipes.compact().kind, SukoonIslandV5Kind.compact);
      final SukoonIslandV5Data call = SukoonIslandRecipes.call(name: 'سارة');
      expect(call.kind, SukoonIslandV5Kind.call);
      expect(call.avatarLabel, 'س');
      expect(
        SukoonIslandRecipes.timer(remaining: '05:00', progress: 0.5).valueText,
        '05:00',
      );
      expect(SukoonIslandRecipes.charging(percent: 72).valueText, '72٪');
      expect(
        SukoonIslandRecipes.faceUnlock().kind,
        SukoonIslandV5Kind.faceUnlock,
      );
      expect(
        SukoonIslandRecipes.share(device: 'آيفون', progress: 0.4).valueText,
        '40٪',
      );
      expect(SukoonIslandRecipes.recording().waveform.length, greaterThan(4));
      expect(
        SukoonIslandRecipes.navigation(
          instruction: 'انعطف يمينًا',
          distance: '٢٥٠ م',
        ).valueText,
        '٢٥٠ م',
      );
      expect(
        SukoonIslandRecipes.sports(
          home: 'الأهلي',
          away: 'الزمالك',
          homeScore: 2,
          awayScore: 1,
        ).valueText,
        '2-1',
      );
      final SukoonIslandV5Data crypto = SukoonIslandRecipes.crypto(
        symbol: 'BTC',
        price: '\$67,240',
        changePercent: -1.25,
      );
      expect(crypto.changePercent, -1.25);
      expect(
        SukoonIslandRecipes.agentWorking(step: 'يكتب الكود').subtitle,
        'يكتب الكود',
      );
      expect(
        SukoonIslandRecipes.music(title: 'أغنية', artist: 'فنان').title,
        'أغنية',
      );
    });

    test('spring curve overshoots slightly then settles at 1', () {
      const SukoonIslandSpringCurve curve = SukoonIslandSpringCurve();
      expect(curve.transform(0), 0);
      expect(curve.transform(1), 1);
      expect(curve.transform(0.55), greaterThan(1)); // spring overshoot
      expect(curve.transform(0.95), closeTo(1, 0.05));
    });
  });

  group('island v5 states render + controller', () {
    final Map<String, SukoonIslandV5Data> states = <String, SukoonIslandV5Data>{
      'call': SukoonIslandRecipes.call(name: 'سارة', timerText: '01:23'),
      'timer': SukoonIslandRecipes.timer(remaining: '05:00', progress: 0.6),
      'charging': SukoonIslandRecipes.charging(percent: 72),
      'faceUnlock': SukoonIslandRecipes.faceUnlock(),
      'share': SukoonIslandRecipes.share(device: 'آيفون', progress: 0.4),
      'recording': SukoonIslandRecipes.recording(durationText: '00:42'),
      'navigation': SukoonIslandRecipes.navigation(
        instruction: 'انعطف يمينًا',
        distance: '٢٥٠ م',
      ),
      'sports': SukoonIslandRecipes.sports(
        home: 'الأهلي',
        away: 'الزمالك',
        homeScore: 2,
        awayScore: 1,
        clock: "78'",
      ),
      'crypto': SukoonIslandRecipes.crypto(
        symbol: 'BTC',
        price: '\$67,240',
        changePercent: 2.5,
      ),
      'agentWorking': SukoonIslandRecipes.agentWorking(
        step: 'يراجع الملفات',
        progress: 0.3,
      ),
      'music': SukoonIslandRecipes.music(
        title: 'ليلة هادئة',
        artist: 'فنان',
        progress: 0.5,
      ),
    };

    for (final MapEntry<String, SukoonIslandV5Data> e in states.entries) {
      testWidgets('expanded ${e.key} renders in RTL', (
        WidgetTester tester,
      ) async {
        final SukoonIslandV5Controller c = SukoonIslandV5Controller()
          ..show(e.value);
        await tester.pumpWidget(_host(SukoonIslandV5(controller: c)));
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.text(e.value.title), findsWidgets);
        expect(tester.takeException(), isNull);
        c.dispose();
      });
    }

    testWidgets('compact → tap expand → tap compact → swipe dismiss', (
      WidgetTester tester,
    ) async {
      final SukoonIslandV5Controller c = SukoonIslandV5Controller()
        ..show(SukoonIslandRecipes.charging(percent: 72), expanded: false);
      await tester.pumpWidget(_host(SukoonIslandV5(controller: c)));
      await tester.pumpAndSettle();
      expect(find.text('72٪'), findsOneWidget); // compact value
      expect(find.text('جارٍ الشحن'), findsNothing);

      await tester.tap(find.byType(SukoonIslandV5));
      await tester.pumpAndSettle();
      expect(c.expanded, isTrue);
      expect(find.text('جارٍ الشحن'), findsOneWidget);

      await tester.tap(find.byType(SukoonIslandV5));
      await tester.pumpAndSettle();
      expect(c.expanded, isFalse);

      await tester.fling(
        find.byType(SukoonIslandV5),
        const Offset(0, -120),
        900,
      );
      await tester.pumpAndSettle();
      expect(c.isVisible, isFalse);
      c.dispose();
    });

    testWidgets('controller transitions update content in place', (
      WidgetTester tester,
    ) async {
      final SukoonIslandV5Controller c = SukoonIslandV5Controller()
        ..show(SukoonIslandRecipes.timer(remaining: '05:00', progress: 0.5));
      await tester.pumpWidget(_host(SukoonIslandV5(controller: c)));
      await tester.pumpAndSettle();
      expect(find.text('05:00'), findsOneWidget);

      c.update(SukoonIslandRecipes.timer(remaining: '04:59', progress: 0.49));
      await tester.pumpAndSettle();
      expect(find.text('04:59'), findsOneWidget);

      c.show(SukoonIslandRecipes.faceUnlock());
      await tester.pumpAndSettle();
      expect(find.text('تم الفتح'), findsOneWidget);

      c.dismiss();
      await tester.pumpAndSettle();
      expect(find.text('تم الفتح'), findsNothing);
      c.dispose();
    });

    testWidgets('call accept/decline and recording stop fire', (
      WidgetTester tester,
    ) async {
      int accepted = 0, declined = 0, stopped = 0;
      final SukoonIslandV5Controller c = SukoonIslandV5Controller()
        ..show(
          SukoonIslandRecipes.call(
            name: 'سارة',
            onAccept: () => accepted++,
            onDecline: () => declined++,
          ),
        );
      await tester.pumpWidget(_host(SukoonIslandV5(controller: c)));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('قبول المكالمة'));
      await tester.tap(find.bySemanticsLabel('رفض المكالمة'));
      expect(accepted, 1);
      expect(declined, 1);
      expect(c.expanded, isTrue); // buttons don't toggle the island

      c.show(SukoonIslandRecipes.recording(onStop: () => stopped++));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('إيقاف التسجيل'));
      expect(stopped, 1);
      c.dispose();
    });

    testWidgets('island renders LTR too', (WidgetTester tester) async {
      final SukoonIslandV5Controller c = SukoonIslandV5Controller()
        ..show(
          SukoonIslandRecipes.navigation(
            instruction: 'Turn right',
            distance: '250 m',
          ),
        );
      await tester.pumpWidget(
        _host(SukoonIslandV5(controller: c), dir: TextDirection.ltr),
      );
      await tester.pumpAndSettle();
      expect(find.text('Turn right'), findsOneWidget);
      expect(tester.takeException(), isNull);
      c.dispose();
    });
  });

  group('glass completeness components', () {
    testWidgets('search field: hint, typing, clear', (
      WidgetTester tester,
    ) async {
      String query = '';
      await tester.pumpWidget(
        _host(
          SukoonGlassSearchField(
            hint: 'ابحث في المكتبة…',
            onChanged: (String v) => query = v,
          ),
        ),
      );
      expect(find.text('ابحث في المكتبة…'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'زجاج');
      await tester.pump();
      expect(query, 'زجاج');
      await tester.tap(find.bySemanticsLabel('مسح البحث'));
      await tester.pump();
      expect(query, '');
      expect(find.text('ابحث في المكتبة…'), findsOneWidget);
    });

    testWidgets('segmented switches selection', (WidgetTester tester) async {
      int selected = 0;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                SukoonGlassSegmented<int>(
                  segments: const <SukoonGlassSegment<int>>[
                    SukoonGlassSegment<int>(value: 0, label: 'الكل'),
                    SukoonGlassSegment<int>(value: 1, label: 'المفضلة'),
                    SukoonGlassSegment<int>(value: 2, label: 'الأخيرة'),
                  ],
                  selected: selected,
                  onChanged: (int v) => setState(() => selected = v),
                ),
          ),
        ),
      );
      await tester.tap(find.text('المفضلة'));
      await tester.pumpAndSettle();
      expect(selected, 1);
    });

    testWidgets('progress linear + ring + indeterminate', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SukoonGlassProgress(value: 0.65),
              SizedBox(height: 16),
              SukoonGlassProgress.ring(value: 0.65, label: '65٪'),
              SizedBox(height: 16),
              SukoonGlassProgress(),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('65٪'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('avatar, badge, divider, date chip', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const SukoonGlassAvatar(
                label: 'س',
                presence: SukoonGlassColors.sage,
              ),
              const SukoonGlassBadge(
                count: 128,
                child: SukoonGlassAvatar(icon: Icons.mail_rounded),
              ),
              const SukoonGlassDivider(label: 'اليوم'),
              SukoonGlassDateChip.fromDate(
                DateTime(2026, 12, 25),
                selected: true,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('س'), findsOneWidget);
      expect(find.text('99+'), findsOneWidget);
      expect(find.text('اليوم'), findsOneWidget);
      expect(find.text('25'), findsOneWidget);
      expect(find.text('الجمعة'), findsOneWidget); // 2026-12-25 is Friday
      expect(tester.takeException(), isNull);
    });

    testWidgets('list tile tap + chevron, fab extended', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SukoonGlassListTile(
                icon: Icons.settings_rounded,
                title: 'الإعدادات',
                subtitle: 'المظهر واللغة',
                trailingText: 'عربي',
                onTap: () => taps++,
              ),
              const SizedBox(height: 14),
              SukoonGlassFab(
                icon: Icons.add_rounded,
                label: 'جديد',
                onPressed: () => taps += 10,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('الإعدادات'));
      await tester.tap(find.text('جديد'));
      await tester.pumpAndSettle();
      expect(taps, 11);
    });

    testWidgets('stepper bounds', (WidgetTester tester) async {
      int value = 1;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                SukoonGlassStepper(
                  value: value,
                  min: 0,
                  max: 2,
                  onChanged: (int v) => setState(() => value = v),
                ),
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('زيادة'));
      await tester.pump();
      expect(value, 2);
      await tester.tap(find.bySemanticsLabel('زيادة'));
      await tester.pump();
      expect(value, 2); // capped
      await tester.tap(find.bySemanticsLabel('إنقاص'));
      await tester.pump();
      expect(value, 1);
    });

    testWidgets('bottom sheet + alert dialog content and show()', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (BuildContext context) => Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SukoonGlassFab(
                  icon: Icons.add_rounded,
                  label: 'ورقة',
                  onPressed: () => SukoonGlassBottomSheetContent.show<void>(
                    context,
                    title: 'اختر إجراءً',
                    child: const Text('محتوى الورقة'),
                  ),
                ),
                const SizedBox(height: 12),
                SukoonGlassFab(
                  icon: Icons.delete_rounded,
                  label: 'حذف',
                  primary: false,
                  onPressed: () => SukoonGlassAlertDialogContent.show(
                    context,
                    title: 'حذف العنصر؟',
                    message: 'لا يمكن التراجع.',
                    destructive: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('ورقة'));
      await tester.pumpAndSettle();
      expect(find.text('اختر إجراءً'), findsOneWidget);
      expect(find.text('محتوى الورقة'), findsOneWidget);
      await tester.tapAt(const Offset(400, 60)); // barrier
      await tester.pumpAndSettle();
      expect(find.text('محتوى الورقة'), findsNothing);

      await tester.tap(find.text('حذف'));
      await tester.pumpAndSettle();
      expect(find.text('حذف العنصر؟'), findsOneWidget);
      expect(find.text('تأكيد'), findsOneWidget);
      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();
      expect(find.text('حذف العنصر؟'), findsNothing);
    });

    testWidgets('components render dark + LTR without overflow', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const SukoonGlassSearchField(hint: 'Search…'),
              const SizedBox(height: 12),
              const SukoonGlassListTile(
                icon: Icons.wallet_rounded,
                title: 'Wallet',
                subtitle: 'Balance',
                trailingText: '\$1,240',
              ),
              const SizedBox(height: 12),
              SukoonGlassStepper(value: 3, onChanged: (_) {}),
            ],
          ),
          dark: true,
          dir: TextDirection.ltr,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Wallet'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
