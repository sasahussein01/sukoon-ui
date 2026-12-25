// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file. Sukoon UI is a modified fork of the Flutter
// Material UI library (material_ui 1.14.0); see UPSTREAM.md.

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _host(
  Widget child, {
  TextDirection dir = TextDirection.rtl,
  bool dark = true,
}) {
  return MaterialApp(
    theme: SukoonTheme.light(preset: SukoonPreset.onyxOlive),
    darkTheme: SukoonTheme.dark(preset: SukoonPreset.onyxOlive),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: Directionality(
      textDirection: dir,
      child: Scaffold(body: Center(child: child)),
    ),
  );
}

void main() {
  group('petal asymmetry system', () {
    test('three big corners, one small seed corner (LTR)', () {
      final r = SukoonPetal.resolved(TextDirection.ltr);
      expect(r.topLeft.x, SukoonPetal.big);
      expect(r.topRight.x, SukoonPetal.big);
      expect(r.bottomRight.x, SukoonPetal.big);
      expect(r.bottomLeft.x, SukoonPetal.seed);
      expect(SukoonPetal.big, 34);
      expect(SukoonPetal.seed, 8);
    });

    test('seed corner flips to bottom-right in RTL', () {
      final r = SukoonPetal.resolved(TextDirection.rtl);
      expect(r.bottomRight.x, SukoonPetal.seed);
      expect(r.bottomLeft.x, SukoonPetal.big);
      expect(r.topLeft.x, SukoonPetal.big);
      expect(r.topRight.x, SukoonPetal.big);
    });

    test('notch bite removes area from the petal path', () {
      const rect = Rect.fromLTWH(0, 0, 300, 160);
      final plain = SukoonPetal.path(rect, TextDirection.rtl);
      final notched = SukoonPetal.path(rect, TextDirection.rtl, notch: 12);
      expect(plain.getBounds(), rect);
      // The bite centre on the top edge is outside the notched path.
      final c = SukoonPetal.notchCenter(rect, TextDirection.rtl, 12);
      expect(notched.contains(Offset(c.dx, c.dy + 4)), isFalse);
      expect(plain.contains(Offset(c.dx, c.dy + 4)), isTrue);
      // RTL notch sits near the left (end) side; LTR near the right.
      expect(c.dx, lessThan(rect.width / 2));
      expect(
        SukoonPetal.notchCenter(rect, TextDirection.ltr, 12).dx,
        greaterThan(rect.width / 2),
      );
    });

    test('grain is deterministic for a fixed seed', () {
      // Same painter parameters must never repaint differently.
      const a = SukoonSigGrainPainter(seedValue: 11);
      const b = SukoonSigGrainPainter(seedValue: 11);
      expect(a.shouldRepaint(b), isFalse);
    });
  });

  group('signature widgets build', () {
    testWidgets('all controls render in RTL dark', (tester) async {
      await tester.pumpWidget(
        _host(
          ListView(
            children: [
              SukoonSigButton(label: 'ابدأ', onPressed: () {}),
              SukoonSigToggle(value: true, label: 'هدوء', onChanged: (_) {}),
              SukoonSigSlider(value: 0.5, label: 'توهج', onChanged: (_) {}),
              const SukoonSigChip(label: 'الكل', selected: true),
              const SukoonSigInput(label: 'الاسم', hint: 'اكتب'),
              SukoonSigCheckbox(value: true, label: 'تذكير', onChanged: (_) {}),
              SukoonSigRadio<int>(
                value: 0,
                groupValue: 0,
                label: 'هادئ',
                onChanged: (_) {},
              ),
              const SukoonSigProgress(value: 0.7, label: 'نمو'),
              const SukoonSigLoader(size: 48),
              SukoonSigFab(icon: SukoonSigIconKind.plus, onPressed: () {}),
              for (final kind in SukoonSigIconKind.values)
                SukoonSigIcon(kind, size: 24),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('ابدأ'), findsOneWidget);
      expect(find.byType(SukoonSigSeed), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('stone card, tile, segmented, dock render in RTL light', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          dark: false,
          Column(
            children: [
              const SukoonSigCard(hero: true, child: Text('بطاقة بطل')),
              const SukoonSigTile(
                title: 'صف على ساق البذرة',
                subtitle: 'وصف',
                icon: SukoonSigIconKind.wallet,
                selected: true,
              ),
              SukoonSigSegmented(
                labels: const ['يوم', 'أسبوع'],
                selectedIndex: 0,
                onChanged: (_) {},
              ),
              SukoonSigDock(
                items: const [
                  SukoonSigDockItem(
                    icon: SukoonSigIconKind.home,
                    label: 'الرئيسية',
                  ),
                  SukoonSigDockItem(
                    icon: SukoonSigIconKind.wallet,
                    label: 'المحفظة',
                  ),
                ],
                selectedIndex: 0,
                onSelected: (_) {},
              ),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('بطاقة بطل'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('interaction', () {
    testWidgets('dock selection reports the tapped tab', (tester) async {
      int? picked;
      await tester.pumpWidget(
        _host(
          SukoonSigDock(
            items: const [
              SukoonSigDockItem(
                icon: SukoonSigIconKind.home,
                label: 'الرئيسية',
              ),
              SukoonSigDockItem(
                icon: SukoonSigIconKind.wallet,
                label: 'المحفظة',
              ),
              SukoonSigDockItem(icon: SukoonSigIconKind.agent, label: 'الوكيل'),
            ],
            selectedIndex: 0,
            onSelected: (i) => picked = i,
          ),
        ),
      );
      await tester.tap(find.text('الوكيل'));
      await tester.pump(const Duration(milliseconds: 600));
      expect(picked, 2);
    });

    testWidgets('toggle flips and slider reports drag value', (tester) async {
      bool? toggled;
      double? slid;
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SukoonSigToggle(
                value: false,
                label: 'هدوء',
                onChanged: (v) => toggled = v,
              ),
              SizedBox(
                width: 300,
                child: SukoonSigSlider(value: 0.2, onChanged: (v) => slid = v),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(SukoonSigToggle));
      await tester.pump(const Duration(milliseconds: 500));
      expect(toggled, isTrue);

      // RTL: dragging toward the left increases the value.
      final slider = find.byType(SukoonSigSlider);
      await tester.drag(slider, const Offset(-120, 0));
      await tester.pump();
      expect(slid, isNotNull);
      expect(slid!, greaterThan(0.2));
    });

    testWidgets('button press fires and blooms without error', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        _host(SukoonSigButton(label: 'ازرع', onPressed: () => presses++)),
      );
      await tester.tap(find.text('ازرع'));
      await tester.pump(const Duration(milliseconds: 700));
      expect(presses, 1);
      expect(tester.takeException(), isNull);
    });
  });
}
