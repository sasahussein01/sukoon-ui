// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/kits/sukoon_glass_kits_v15.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _host(Widget kit) {
  return MaterialApp(
    theme: SukoonTheme.light(),
    darkTheme: SukoonTheme.dark(),
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(body: kit),
    ),
  );
}

Future<void> _pumpKit(WidgetTester tester, Widget kit) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_host(kit));
  await tester.pump(const Duration(milliseconds: 350));
  expect(tester.takeException(), isNull);
}

/// Scrolls the kit to the bottom, asserting no overflow anywhere.
Future<void> _scrollToBottom(WidgetTester tester) async {
  for (int i = 0; i < 5; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -650));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  }
}

void main() {
  group('SukoonGlassMusicKit', () {
    testWidgets('pumps at 390x844, Arabic title, no overflow', (
      WidgetTester tester,
    ) async {
      bool? playing;
      await _pumpKit(
        tester,
        SukoonGlassMusicKit(onPlayPause: (bool v) => playing = v),
      );
      expect(find.text('الموسيقى'), findsOneWidget);
      expect(find.text('ليل المريمية'), findsWidgets);
      expect(find.text('على زجاج الليل، يهدأ كلُّ شيء…'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.pause_rounded));
      await tester.pump();
      expect(playing, isFalse);
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

      await _scrollToBottom(tester);
      expect(find.text('التالي في القائمة'), findsOneWidget);
      expect(find.text('هدوء الفجر'), findsOneWidget);
    });
  });

  group('SukoonGlassHealthKit', () {
    testWidgets('pumps at 390x844, Arabic title, no overflow', (
      WidgetTester tester,
    ) async {
      int? water;
      await _pumpKit(
        tester,
        SukoonGlassHealthKit(onWaterChanged: (int v) => water = v),
      );
      expect(find.text('صحّتي'), findsOneWidget);
      expect(find.text('حلقات اليوم'), findsOneWidget);
      expect(find.text('نبض القلب'), findsOneWidget);

      await _scrollToBottom(tester);
      expect(find.text('نشاط الأسبوع'), findsOneWidget);
      expect(find.text('5 / 8'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pump();
      expect(water, 6);
      expect(find.text('6 / 8'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('SukoonGlassHomeKit', () {
    testWidgets('pumps at 390x844, Arabic title, no overflow', (
      WidgetTester tester,
    ) async {
      String? scene;
      double? target;
      await _pumpKit(
        tester,
        SukoonGlassHomeKit(
          onSceneTap: (String v) => scene = v,
          onThermostatChanged: (double v) => target = v,
        ),
      );
      expect(find.text('البيت الذكي'), findsOneWidget);
      expect(find.text('غرفة المعيشة'), findsWidgets);

      await tester.tap(find.text('سينما'));
      await tester.pump();
      expect(scene, 'سينما');

      await _scrollToBottom(tester);
      expect(find.text('استهلاك الطاقة اليوم'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.add_rounded).first);
      await tester.pump();
      expect(target, 23.0);
      expect(tester.takeException(), isNull);
    });
  });

  group('SukoonGlassBankingKit', () {
    testWidgets('pumps at 390x844, Arabic title, no overflow', (
      WidgetTester tester,
    ) async {
      int? frontCard;
      String? quickSend;
      await _pumpKit(
        tester,
        SukoonGlassBankingKit(
          onCardTap: (int v) => frontCard = v,
          onQuickSendTap: (String v) => quickSend = v,
        ),
      );
      expect(find.text('محفظتي'), findsOneWidget);
      expect(find.text('الرصيد الإجمالي'), findsOneWidget);
      expect(find.text('48,250.75'), findsOneWidget);

      // Hide the balance.
      await tester.tap(find.byIcon(Icons.visibility_rounded));
      await tester.pump();
      expect(find.text('••••••'), findsOneWidget);

      await _scrollToBottom(tester);
      expect(find.text('أحدث الحركات'), findsOneWidget);
      expect(find.text('راتب شهري'), findsOneWidget);
      expect(frontCard, isNull);
      expect(quickSend, isNull);
    });

    testWidgets('card stack and quick send fire callbacks', (
      WidgetTester tester,
    ) async {
      int? frontCard;
      String? quickSend;
      await _pumpKit(
        tester,
        SukoonGlassBankingKit(
          onCardTap: (int v) => frontCard = v,
          onQuickSendTap: (String v) => quickSend = v,
        ),
      );
      await tester.scrollUntilVisible(
        find.text('البطاقة الرئيسية'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('البطاقة الرئيسية'));
      await tester.pump(const Duration(milliseconds: 450));
      expect(frontCard, 1);

      await tester.scrollUntilVisible(
        find.text('سارة'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('سارة'));
      await tester.pump();
      expect(quickSend, 'سارة');
      expect(tester.takeException(), isNull);
    });

    testWidgets('light preset override still pumps cleanly', (
      WidgetTester tester,
    ) async {
      await _pumpKit(
        tester,
        const SukoonGlassBankingKit(
          preset: SukoonGlassPreset.ivoryGlass,
          islandTopPadding: 0,
        ),
      );
      expect(find.text('محفظتي'), findsOneWidget);
      await _scrollToBottom(tester);
    });
  });

  group('SukoonGlassSocialKit', () {
    testWidgets('pumps at 390x844, Arabic title, no overflow', (
      WidgetTester tester,
    ) async {
      String? published;
      await _pumpKit(
        tester,
        SukoonGlassSocialKit(onPublish: (String v) => published = v),
      );
      expect(find.text('المجتمع'), findsOneWidget);
      expect(find.text('قصتك'), findsOneWidget);
      expect(find.text('سارة النجار'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'لحظة هادئة جديدة');
      await tester.pump();
      await tester.tap(find.text('نشر'));
      await tester.pump();
      expect(published, 'لحظة هادئة جديدة');

      await _scrollToBottom(tester);
      expect(find.text('مريم خليل'), findsOneWidget);
    });
  });

  group('SukoonGlassLearningKit', () {
    testWidgets('pumps at 390x844, Arabic title, no overflow', (
      WidgetTester tester,
    ) async {
      int? picked;
      bool? correct;
      await _pumpKit(
        tester,
        SukoonGlassLearningKit(
          onQuizAnswer: (int option, bool ok) {
            picked = option;
            correct = ok;
          },
        ),
      );
      expect(find.text('تعلّمي'), findsOneWidget);
      expect(find.text('سلسلة 12 يوماً'), findsOneWidget);
      expect(find.text('أساسيات تصميم الواجهات'), findsOneWidget);

      await _scrollToBottom(tester);
      expect(
        find.text('ما الذي يصنع عمق الزجاج المصقول في سكون؟'),
        findsOneWidget,
      );
      await tester.tap(find.text('تمويه الخلفية مع حافة لامعة رقيقة وظل هادئ'));
      await tester.pump();
      expect(picked, 1);
      expect(correct, isTrue);
      expect(find.textContaining('أحسنت'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
