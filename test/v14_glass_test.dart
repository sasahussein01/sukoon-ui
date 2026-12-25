// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _host(
  Widget child, {
  TextDirection dir = TextDirection.rtl,
  bool dark = false,
  SukoonGlassPreset preset = SukoonGlassPreset.ivoryGlass,
}) {
  return MaterialApp(
    theme: SukoonTheme.light(),
    darkTheme: SukoonTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: Directionality(
      textDirection: dir,
      child: Scaffold(
        body: SukoonBackdrop(
          preset: preset,
          child: SafeArea(
            child: Padding(padding: const EdgeInsets.all(20), child: child),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('glass tokens & presets', () {
    test('presets are calm matte values, no neon', () {
      expect(SukoonGlassTokens.ivory.dark, isFalse);
      expect(SukoonGlassTokens.onyxOlive.dark, isTrue);
      expect(SukoonGlassTokens.sage.blur, inInclusiveRange(12, 30));
      expect(SukoonGlassTokens.midnight.dark, isTrue);
      for (final SukoonGlassTokens t in <SukoonGlassTokens>[
        SukoonGlassTokens.ivory,
        SukoonGlassTokens.onyxOlive,
        SukoonGlassTokens.sage,
        SukoonGlassTokens.midnight,
      ]) {
        expect(t.tintOpacity, inInclusiveRange(0, 0.6));
        expect(t.edgeOpacity, inInclusiveRange(0, 0.7));
        expect(t.depth, inInclusiveRange(0, 1));
      }
    });

    test('copyWith and lerp', () {
      final SukoonGlassTokens a = SukoonGlassTokens.ivory.copyWith(blur: 10);
      expect(a.blur, 10);
      expect(a.radius, SukoonGlassTokens.ivory.radius);
      final SukoonGlassTokens mid = SukoonGlassTokens.lerp(
        SukoonGlassTokens.ivory,
        SukoonGlassTokens.midnight,
        0.5,
      );
      expect(
        mid.blur,
        closeTo(
          (SukoonGlassTokens.ivory.blur + SukoonGlassTokens.midnight.blur) / 2,
          0.001,
        ),
      );
      expect(SukoonGlassTokens.lerp(a, a, 0.3), a);
      expect(a.toDartCode(), contains('SukoonGlassTokens'));
      expect(a.toDartCode(), contains('blur: 10'));
    });

    test('preset enum tokens/backdrop/labels', () {
      expect(SukoonGlassPreset.values, hasLength(4));
      for (final SukoonGlassPreset p in SukoonGlassPreset.values) {
        expect(p.labelAr, isNotEmpty);
        expect(p.backdropColors, hasLength(3));
        expect(p.tokens(true).dark, isTrue);
        expect(p.tokens(false).dark, isFalse);
        expect(p.backdropColorsFor(true), hasLength(3));
        expect(p.backdropColorsFor(false), hasLength(3));
      }
      expect(SukoonGlassPreset.onyxOliveGlass.isDark, isTrue);
      expect(SukoonGlassPreset.ivoryGlass.isDark, isFalse);
    });

    test('petal radius seed corner flips with direction', () {
      final BorderRadius rtl = sukoonGlassPetalRadius(26, TextDirection.rtl);
      final BorderRadius ltr = sukoonGlassPetalRadius(26, TextDirection.ltr);
      expect(rtl.bottomRight.x, lessThan(rtl.bottomLeft.x));
      expect(ltr.bottomLeft.x, lessThan(ltr.bottomRight.x));
    });
  });

  group('accessibility resolve', () {
    test('reduceTransparency makes solid frost', () {
      final SukoonGlassTokens out = const SukoonGlassAccessibility(
        reduceTransparency: true,
      ).resolve(SukoonGlassTokens.ivory);
      expect(out.blur, 0);
      expect(out.tintOpacity, greaterThanOrEqualTo(0.94));
    });

    test('reduceBlur caps sigma, high contrast strengthens frost', () {
      final SukoonGlassTokens out = const SukoonGlassAccessibility(
        reduceBlur: true,
        highContrastOverBlur: true,
      ).resolve(SukoonGlassTokens.midnight);
      expect(out.blur, lessThanOrEqualTo(8));
      expect(out.tintOpacity, greaterThanOrEqualTo(0.72));
      expect(out.edgeOpacity, greaterThanOrEqualTo(0.9));
    });

    test('identity resolve is a no-op', () {
      expect(
        const SukoonGlassAccessibility().resolve(SukoonGlassTokens.sage),
        SukoonGlassTokens.sage,
      );
    });
  });

  group('blur budget', () {
    test('register/unregister/canBlur', () {
      final SukoonBlurBudget budget = SukoonBlurBudget(maxBlurAreas: 2);
      final Object a = Object();
      final Object b = Object();
      final Object c = Object();
      expect(budget.canBlur, isTrue);
      expect(budget.register(a), isTrue);
      expect(budget.register(a), isTrue); // idempotent
      expect(budget.register(b), isTrue);
      expect(budget.canBlur, isFalse);
      expect(budget.register(c), isFalse);
      expect(budget.activeCount, 2);
      budget.unregister(a);
      expect(budget.canBlur, isTrue);
      expect(budget.register(c), isTrue);
      budget.reset();
      expect(budget.activeCount, 0);
    });

    testWidgets('guard falls back when budget is full', (
      WidgetTester tester,
    ) async {
      final SukoonBlurBudget budget = SukoonBlurBudget(maxBlurAreas: 1);
      budget.register(Object());
      await tester.pumpWidget(
        _host(
          SukoonBlurGuard(
            budget: budget,
            fallback: const Text('بديل صلب'),
            child: const SukoonGlassCard(child: Text('زجاج')),
          ),
        ),
      );
      expect(find.text('بديل صلب'), findsOneWidget);
      expect(find.text('زجاج'), findsNothing);
    });
  });

  group('glass surfaces & controls smoke', () {
    testWidgets('surface/card/backdrop render in RTL and LTR', (
      WidgetTester tester,
    ) async {
      for (final TextDirection dir in TextDirection.values) {
        await tester.pumpWidget(
          _host(
            const Column(
              children: <Widget>[
                SukoonGlassSurface(
                  petal: true,
                  seedDot: true,
                  padding: EdgeInsets.all(16),
                  child: Text('سطح'),
                ),
                SizedBox(height: 12),
                SukoonGlassCard(child: Text('بطاقة')),
              ],
            ),
            dir: dir,
          ),
        );
        expect(find.text('سطح'), findsOneWidget);
        expect(find.text('بطاقة'), findsOneWidget);
        expect(find.byType(BackdropFilter), findsWidgets);
      }
    });

    testWidgets('reduceTransparency scope renders solid (no blur)', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const SukoonGlassAccessibilityScope(
            accessibility: SukoonGlassAccessibility(reduceTransparency: true),
            child: SukoonGlassCard(child: Text('صلب')),
          ),
        ),
      );
      expect(find.text('صلب'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNothing);
    });

    testWidgets('button, chip, input, dock callbacks', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      int dockIndex = -1;
      String typed = '';
      await tester.pumpWidget(
        _host(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SukoonGlassButton(
                label: 'ابدأ الآن',
                primary: true,
                onPressed: () => taps++,
              ),
              const SizedBox(height: 12),
              SukoonGlassButton(label: 'استكشف', onPressed: () => taps++),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  SukoonGlassChip(
                    label: 'الكل',
                    selected: true,
                    onTap: () => taps++,
                  ),
                  const SizedBox(width: 8),
                  SukoonGlassChip(label: 'زجاج', onTap: () => taps++),
                ],
              ),
              const SizedBox(height: 12),
              SukoonGlassInput(
                hint: 'ابحث في سكون…',
                label: 'البحث',
                icon: Icons.search_rounded,
                onChanged: (String v) => typed = v,
              ),
              const Spacer(),
              SukoonGlassDock(
                selectedIndex: 0,
                onSelected: (int i) => dockIndex = i,
                items: const <SukoonGlassDockItem>[
                  SukoonGlassDockItem(
                    icon: Icons.home_rounded,
                    label: 'الرئيسية',
                  ),
                  SukoonGlassDockItem(
                    icon: Icons.account_balance_wallet_rounded,
                    label: 'المحفظة',
                  ),
                  SukoonGlassDockItem(
                    icon: Icons.person_rounded,
                    label: 'حسابي',
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('ابدأ الآن'));
      await tester.tap(find.text('زجاج'));
      expect(taps, 2);
      await tester.tap(find.text('المحفظة'));
      expect(dockIndex, 1);
      await tester.enterText(find.byType(EditableText), 'سكون');
      expect(typed, 'سكون');
    });

    testWidgets('toggle and slider callbacks', (WidgetTester tester) async {
      bool toggled = false;
      double slid = -1;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SukoonGlassToggle(
                  value: toggled,
                  label: 'الوضع الهادئ',
                  onChanged: (bool v) => setState(() => toggled = v),
                ),
                const SizedBox(height: 20),
                SukoonGlassSlider(
                  value: slid < 0 ? 0.5 : slid,
                  label: 'الإضاءة',
                  onChanged: (double v) => setState(() => slid = v),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.byType(SukoonGlassToggle));
      await tester.pump();
      expect(toggled, isTrue);
      final Offset centre = tester.getCenter(find.byType(SukoonGlassSlider));
      await tester.tapAt(centre + const Offset(-60, 0));
      await tester.pump();
      expect(slid, inInclusiveRange(0, 1));
      expect(slid, isNot(0.5));
    });

    testWidgets('dialog, sheet and toast present', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (BuildContext context) => Column(
              children: <Widget>[
                SukoonGlassButton(
                  label: 'حوار',
                  onPressed: () => SukoonGlassDialog.show<void>(
                    context,
                    title: 'تأكيد',
                    content: 'هل أنت متأكد؟',
                  ),
                ),
                SukoonGlassButton(
                  label: 'ورقة',
                  onPressed: () => SukoonGlassSheet.show<void>(
                    context,
                    title: 'خيارات',
                    child: const Text('محتوى الورقة'),
                  ),
                ),
                SukoonGlassButton(
                  label: 'تنبيه',
                  onPressed: () => SukoonGlassToast.show(context, 'تم الحفظ'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('حوار'));
      await tester.pumpAndSettle();
      expect(find.text('هل أنت متأكد؟'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ورقة'));
      await tester.pumpAndSettle();
      expect(find.text('محتوى الورقة'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تنبيه'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('تم الحفظ'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });
  });

  group('island v4', () {
    test('controller state transitions', () {
      final SukoonIslandV4Controller c = SukoonIslandV4Controller();
      expect(c.state, SukoonIslandV4State.compact);
      c.show(
        const SukoonIslandV4Data(title: 'طلبك في الطريق'),
        SukoonIslandV4State.liveActivity,
      );
      expect(c.state, SukoonIslandV4State.liveActivity);
      expect(c.data!.title, 'طلبك في الطريق');
      c.split();
      expect(c.state, SukoonIslandV4State.split);
      c.dismiss();
      expect(c.isVisible, isFalse);
      c.dispose();
    });

    testWidgets('all island states render and morph', (
      WidgetTester tester,
    ) async {
      final SukoonIslandV4Controller c = SukoonIslandV4Controller(
        data: const SukoonIslandV4Data(
          title: 'طلبك في الطريق',
          subtitle: 'يصل خلال ١٢ دقيقة',
          icon: Icons.delivery_dining_rounded,
          progress: 0.62,
          trailingText: '١٢ د',
        ),
        notifications: const <SukoonIslandV4Data>[
          SukoonIslandV4Data(
            title: 'بريد جديد',
            subtitle: 'من فريق سكون',
            icon: Icons.mail_rounded,
            trailingText: 'الآن',
          ),
        ],
      );
      await tester.pumpWidget(
        _host(
          Align(
            alignment: Alignment.topCenter,
            child: SukoonIslandV4(controller: c),
          ),
          dark: true,
          preset: SukoonGlassPreset.midnightGlass,
        ),
      );
      expect(find.byType(SukoonGlassSeed), findsWidgets);
      for (final SukoonIslandV4State s in SukoonIslandV4State.values) {
        c.setState(s);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$s');
      }
      c.expand();
      await tester.pumpAndSettle();
      expect(find.text('طلبك في الطريق'), findsOneWidget);
      // Tap toggles expanded -> compact.
      await tester.tap(find.byType(SukoonIslandV4));
      await tester.pumpAndSettle();
      expect(c.state, SukoonIslandV4State.compact);
      c.dispose();
    });

    testWidgets('island overlay show returns controller', (
      WidgetTester tester,
    ) async {
      late SukoonIslandV4Controller c;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (BuildContext context) => SukoonGlassButton(
              label: 'أظهر',
              onPressed: () {
                c = SukoonIslandV4.show(
                  context,
                  const SukoonIslandV4Data(
                    title: 'بريد جديد',
                    subtitle: 'من فريق سكون · الآن',
                    icon: Icons.mail_rounded,
                  ),
                );
              },
            ),
          ),
          dark: true,
          preset: SukoonGlassPreset.midnightGlass,
        ),
      );
      await tester.tap(find.text('أظهر'));
      await tester.pumpAndSettle();
      expect(find.text('بريد جديد'), findsOneWidget);
      c.dismiss();
      await tester.pumpAndSettle();
      expect(find.text('بريد جديد'), findsNothing);
      c.dispose();
    });
  });

  group('studio', () {
    testWidgets('glass studio sliders, preview and export', (
      WidgetTester tester,
    ) async {
      SukoonGlassTokens? changed;
      await tester.pumpWidget(
        _host(
          SukoonGlassStudio(onChanged: (SukoonGlassTokens t) => changed = t),
        ),
      );
      expect(find.text('استوديو الزجاج'), findsOneWidget);
      expect(find.byType(SukoonGlassSlider), findsNWidgets(4));
      expect(find.textContaining('SukoonGlassTokens'), findsWidgets);
      expect(find.text('نسخ الكود'), findsOneWidget);
      final Finder firstSlider = find.byType(SukoonGlassSlider).first;
      await tester.ensureVisible(firstSlider);
      final Offset centre = tester.getCenter(firstSlider);
      await tester.tapAt(centre + const Offset(50, 0));
      await tester.pump();
      expect(changed, isNotNull);
    });

    testWidgets('island studio picker morphs preview', (
      WidgetTester tester,
    ) async {
      SukoonIslandV4State? picked;
      await tester.pumpWidget(
        _host(
          SukoonIslandStudio(onChanged: (SukoonIslandV4State s) => picked = s),
          dark: true,
          preset: SukoonGlassPreset.midnightGlass,
        ),
      );
      expect(find.text('استوديو الجزيرة'), findsOneWidget);
      await tester.tap(find.text('موسّعة'));
      await tester.pumpAndSettle();
      expect(picked, SukoonIslandV4State.expanded);
      expect(find.text('طلبك في الطريق'), findsOneWidget);
    });

    testWidgets('backdrop gallery selects preset', (WidgetTester tester) async {
      SukoonGlassPreset? picked;
      await tester.pumpWidget(
        _host(
          SingleChildScrollView(
            child: SukoonBackdropGallery(
              onSelected: (SukoonGlassPreset p) => picked = p,
            ),
          ),
        ),
      );
      for (final SukoonGlassPreset p in SukoonGlassPreset.values) {
        expect(find.text(p.labelAr), findsOneWidget);
      }
      await tester.ensureVisible(
        find.text(SukoonGlassPreset.sageGlass.labelAr),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(SukoonGlassPreset.sageGlass.labelAr));
      await tester.pump();
      expect(picked, SukoonGlassPreset.sageGlass);
    });
  });

  group('glow demotion defaults', () {
    test('identity aurora is calm sage/gold/olive, edge opt-in', () {
      expect(SukoonIdentityColors.aurora.first, const Color(0xFF3E5C48));
      expect(SukoonIdentityColors.mint, const Color(0xFF9DBE9F));
      const SukoonSigStone stone = SukoonSigStone(child: SizedBox());
      expect(stone.auroraEdge, isFalse);
    });

    testWidgets('liquid glass settings have zero glow', (
      WidgetTester tester,
    ) async {
      late double glow;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (BuildContext context) {
              glow = sukoonGlassSettings(context).glowIntensity;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(glow, 0);
    });
  });
}
