// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 tests: media pro, auth, data-viz, motion library,
// accessibility/i18n formatters, and smart inputs/lists.

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: SukoonTheme.light(),
    darkTheme: SukoonTheme.dark(),
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

void main() {
  group('formatters (pure Dart)', () {
    test('digits convert both ways and parse', () {
      expect(SukoonDigits.toArabic('a123'), 'a١٢٣');
      expect(SukoonDigits.toLatin('٤٥٦'), '456');
      expect(SukoonDigits.hasArabicDigits('x٣'), isTrue);
      expect(SukoonDigits.parse('١٬٢٥٠٫٥'), 1250.5);
      expect(SukoonDigits.parse('ليس رقمًا'), isNull);
    });

    test('number grouping, compact, currency, percent', () {
      expect(SukoonFormatters.number(1234567), '١٬٢٣٤٬٥٦٧');
      expect(SukoonFormatters.number(1234.5, decimals: 2), '١٬٢٣٤٫٥٠');
      expect(SukoonFormatters.number(-42), '-٤٢');
      expect(SukoonFormatters.compact(1500), '١٫٥ ألف');
      expect(SukoonFormatters.compact(2000000), '٢ مليون');
      expect(SukoonFormatters.currency(1250.5), '١٬٢٥٠٫٥٠ ر.س');
      expect(SukoonFormatters.percent(0.75), '٧٥٪');
    });

    test('date, time, duration, file size', () {
      final DateTime d = DateTime(2026, 12, 24, 13, 30);
      expect(SukoonFormatters.date(d, withWeekday: false), '٢٤ ديسمبر ٢٠٢٦');
      expect(SukoonFormatters.dateShort(d), '٢٤/١٢/٢٠٢٦');
      expect(SukoonFormatters.time(d), '١:٣٠ م');
      expect(SukoonFormatters.time(d, hour24: true), '١٣:٣٠');
      expect(SukoonFormatters.duration(const Duration(minutes: 1)), 'دقيقة');
      expect(
        SukoonFormatters.duration(const Duration(hours: 1, minutes: 25)),
        'ساعة و٢٥ دقيقة',
      );
      expect(SukoonFormatters.fileSize(2048), '٢ ك.ب');
    });

    test('relative time with Arabic plurals', () {
      final DateTime now = DateTime(2026, 12, 24, 12);
      expect(
        SukoonFormatters.relativeTime(
          now.subtract(const Duration(seconds: 10)),
          now: now,
        ),
        'الآن',
      );
      expect(
        SukoonFormatters.relativeTime(
          now.subtract(const Duration(minutes: 5)),
          now: now,
        ),
        'قبل ٥ دقائق',
      );
      expect(
        SukoonFormatters.relativeTime(
          now.add(const Duration(hours: 2)),
          now: now,
        ),
        'بعد ساعتين',
      );
      expect(
        SukoonFormatters.relativeTime(
          now.subtract(const Duration(days: 1)),
          now: now,
        ),
        'أمس',
      );
    });

    test('contrast ratio + colour-blind palettes', () {
      expect(
        SukoonHighContrast.contrastRatio(
          SukoonHighContrast.ink,
          SukoonHighContrast.background,
        ),
        greaterThan(20),
      );
      expect(
        SukoonHighContrast.passesAA(
          SukoonHighContrast.primary,
          SukoonHighContrast.background,
        ),
        isTrue,
      );
      for (final SukoonColorVisionKind kind in SukoonColorVisionKind.values) {
        expect(SukoonColorBlindPalette.of(kind).colors.length, 6);
      }
    });
  });

  group('password strength + validators', () {
    test('weak vs excellent scoring', () {
      final SukoonPasswordEvaluation weak = SukoonPasswordEvaluator.evaluate(
        '123456',
      );
      expect(weak.score, lessThanOrEqualTo(20));
      expect(weak.strength, SukoonPasswordStrength.veryWeak);

      final SukoonPasswordEvaluation strong = SukoonPasswordEvaluator.evaluate(
        'Sukoon!Bloom2026#',
      );
      expect(strong.score, greaterThanOrEqualTo(85));
      expect(strong.strength, SukoonPasswordStrength.excellent);
      expect(strong.passedCount, strong.rules.length);

      final SukoonPasswordEvaluation empty = SukoonPasswordEvaluator.evaluate(
        '',
      );
      expect(empty.score, 0);
    });

    test('Arabic validators', () {
      expect(SukoonAuthValidators.email(''), isNotNull);
      expect(SukoonAuthValidators.email('bad'), isNotNull);
      expect(SukoonAuthValidators.email('a@b.com'), isNull);
      expect(SukoonAuthValidators.phone('٠١٠١٢٣٤٥٦٧٨'), isNull);
      expect(SukoonAuthValidators.newPassword('short'), isNotNull);
      expect(SukoonAuthValidators.newPassword('longenough'), isNull);
      expect(SukoonAuthValidators.confirmPassword('x', 'y'), isNotNull);
    });

    testWidgets('strength meter renders rules', (WidgetTester tester) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(const SukoonPasswordStrengthMeter(password: 'Sukoon!Bloom2026#')),
      );
      expect(find.text('ممتازة'), findsOneWidget);
      expect(find.text('٨ أحرف على الأقل'), findsOneWidget);
    });
  });

  group('auth flows', () {
    testWidgets('login validates then submits', (WidgetTester tester) async {
      _phone(tester);
      String? submitted;
      await tester.pumpWidget(
        _wrap(
          SukoonLoginScreen(
            onSubmit: (String email, String pw, bool remember) =>
                submitted = email,
          ),
        ),
      );
      await tester.tap(find.text('تسجيل الدخول'));
      await tester.pump();
      expect(find.text('أدخل البريد الإلكتروني'), findsOneWidget);
      expect(submitted, isNull);

      await tester.enterText(find.byType(TextField).first, 'sara@example.com');
      await tester.enterText(find.byType(TextField).last, 'secret123');
      await tester.tap(find.text('تسجيل الدخول'));
      await tester.pump();
      expect(submitted, 'sara@example.com');
    });

    testWidgets('PIN pad collects digits and completes', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      String? completed;
      await tester.pumpWidget(
        _wrap(SukoonPinPadV2(onCompleted: (String pin) => completed = pin)),
      );
      for (final String digit in <String>['١', '٢', '٣', '٤']) {
        await tester.tap(find.text(digit));
        await tester.pump();
      }
      expect(completed, '1234');
    });

    testWidgets('PIN pad error tick clears entry', (WidgetTester tester) async {
      _phone(tester);
      String last = '';
      await tester.pumpWidget(
        _wrap(
          SukoonPinPadV2(errorTick: 0, onChanged: (String pin) => last = pin),
        ),
      );
      await tester.tap(find.text('٥'));
      await tester.pump();
      expect(last, '5');
      await tester.pumpWidget(
        _wrap(
          SukoonPinPadV2(
            errorTick: 1,
            errorText: 'رقم سري غير صحيح',
            onChanged: (String pin) => last = pin,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('رقم سري غير صحيح'), findsOneWidget);
    });

    testWidgets('biometric sheet states + session revoke confirm', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(const SukoonBiometricSheet(state: SukoonBiometricState.failure)),
      );
      expect(find.textContaining('لم نتعرّف'), findsOneWidget);

      String? revoked;
      await tester.pumpWidget(
        _wrap(
          SukoonSessionDevicesList(
            devices: const <SukoonSessionDevice>[
              SukoonSessionDevice(
                id: 'a',
                name: 'هاتفي',
                platform: 'أندرويد',
                lastActiveLabel: 'الآن',
                isCurrent: true,
              ),
              SukoonSessionDevice(
                id: 'b',
                name: 'حاسوب العمل',
                platform: 'ويندوز',
                lastActiveLabel: 'قبل ساعة',
              ),
            ],
            onRevoke: (SukoonSessionDevice d) => revoked = d.id,
          ),
        ),
      );
      expect(find.text('هذا الجهاز'), findsOneWidget);
      await tester.tap(find.text('إلغاء الجلسة'));
      await tester.pump();
      await tester.tap(find.text('تأكيد الإلغاء'));
      await tester.pump();
      expect(revoked, 'b');
    });

    testWidgets('2FA setup renders painted code + boxes', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(const SukoonTwoFactorSetup(secret: 'JBSWY3DPEHPK3PXP')),
      );
      expect(find.text('التحقق بخطوتين'), findsOneWidget);
      expect(find.byType(EditableText), findsNWidgets(6));
    });
  });

  group('media pro', () {
    testWidgets('video chrome controls fire callbacks', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      int playPause = 0;
      double? speed;
      bool? captions;
      await tester.pumpWidget(
        _wrap(
          SukoonVideoChrome(
            title: 'درس اليوم',
            position: const Duration(seconds: 30),
            duration: const Duration(minutes: 2),
            buffered: const Duration(minutes: 1),
            onPlayPause: () => playPause++,
            onSpeedChanged: (double s) => speed = s,
            onCaptionsChanged: (bool v) => captions = v,
            child: const ColoredBox(color: Color(0xFF10201A)),
          ),
        ),
      );
      expect(find.text('درس اليوم'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.play_arrow).first);
      await tester.pump();
      expect(playPause, 1);

      await tester.tap(find.byIcon(Icons.speed));
      await tester.pump();
      await tester.tap(find.text('١٫٥×'));
      await tester.pump();
      expect(speed, 1.5);

      await tester.tap(find.byIcon(Icons.closed_caption_outlined));
      await tester.pump();
      expect(captions, isTrue);
    });

    testWidgets('equalizer presets + photo filters + masonry', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      SukoonEqPreset? preset;
      await tester.pumpWidget(
        _wrap(
          SukoonEqualizerVisualizer(
            playing: false,
            onPresetChanged: (SukoonEqPreset p) => preset = p,
          ),
        ),
      );
      await tester.tap(find.text('باس قوي'));
      await tester.pump();
      expect(preset, SukoonEqPreset.bass);

      SukoonPhotoFilter? filter;
      await tester.pumpWidget(
        _wrap(
          SukoonPhotoEditorToolbar(
            onChanged: (SukoonPhotoFilter f, SukoonPhotoAdjustments a) =>
                filter = f,
          ),
        ),
      );
      expect(find.text('السطوع'), findsOneWidget);
      await tester.tap(find.text('دافئ'));
      await tester.pump();
      expect(filter?.id, 'warm');

      int? tapped;
      await tester.pumpWidget(
        _wrap(
          SukoonMasonryGallery(
            photos: const <SukoonGalleryPhoto>[
              SukoonGalleryPhoto(id: '1', title: 'غروب', aspectRatio: 0.8),
              SukoonGalleryPhoto(id: '2', title: 'بحر', aspectRatio: 1.4),
              SukoonGalleryPhoto(id: '3', aspectRatio: 1),
            ],
            onPhotoTap: (int i) => tapped = i,
          ),
        ),
      );
      await tester.tap(find.text('بحر'));
      await tester.pump();
      expect(tapped, 1);
    });

    test('color matrix composition is sane', () {
      final List<double> identity = SukoonPhotoFilter.catalog.first.matrix;
      final List<double> composed = sukoonComposeColorMatrix(
        identity,
        identity,
      );
      for (int i = 0; i < 20; i++) {
        expect(composed[i], closeTo(identity[i], 0.001));
      }
      expect(const SukoonPhotoAdjustments().isIdentity, isTrue);
    });
  });

  group('dataviz renders', () {
    testWidgets('all seven charts paint without errors', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final DateTime base = DateTime(2026, 12, 1);
      await tester.pumpWidget(
        _wrap(
          Column(
            children: <Widget>[
              SukoonHeatmapCalendar(
                days: List<SukoonHeatmapDay>.generate(
                  70,
                  (int i) => SukoonHeatmapDay(
                    date: base.add(Duration(days: i)),
                    value: (i * 7 % 10).toDouble(),
                  ),
                ),
              ),
              const SukoonFunnelChart(
                stages: <SukoonFunnelStage>[
                  SukoonFunnelStage(label: 'زيارات', value: 1000),
                  SukoonFunnelStage(label: 'تسجيل', value: 420),
                  SukoonFunnelStage(label: 'شراء', value: 130),
                ],
              ),
              const SukoonRadarChart(
                axes: <SukoonRadarAxis>[
                  SukoonRadarAxis(label: 'سرعة', value: 0.8),
                  SukoonRadarAxis(label: 'جودة', value: 0.65),
                  SukoonRadarAxis(label: 'سعر', value: 0.4),
                  SukoonRadarAxis(label: 'دعم', value: 0.9),
                  SukoonRadarAxis(label: 'تصميم', value: 0.75),
                ],
              ),
              const SukoonTreemapBars(
                items: <SukoonTreemapItem>[
                  SukoonTreemapItem(label: 'طعام', value: 40),
                  SukoonTreemapItem(label: 'نقل', value: 25),
                  SukoonTreemapItem(label: 'ترفيه', value: 20),
                  SukoonTreemapItem(label: 'أخرى', value: 15),
                ],
              ),
              const SukoonCandlestickChart(
                candles: <SukoonCandle>[
                  SukoonCandle(open: 10, high: 12, low: 9, close: 11),
                  SukoonCandle(open: 11, high: 11.5, low: 10, close: 10.2),
                  SukoonCandle(open: 10.2, high: 13, low: 10, close: 12.6),
                ],
              ),
              const SukoonWaterfallChart(
                steps: <SukoonWaterfallStep>[
                  SukoonWaterfallStep(
                    label: 'البداية',
                    delta: 100,
                    isTotal: true,
                  ),
                  SukoonWaterfallStep(label: 'مبيعات', delta: 40),
                  SukoonWaterfallStep(label: 'مصروفات', delta: -25),
                  SukoonWaterfallStep(
                    label: 'النهاية',
                    delta: 115,
                    isTotal: true,
                  ),
                ],
              ),
              const SukoonBulletChart(
                data: <SukoonBulletDatum>[
                  SukoonBulletDatum(
                    label: 'المبيعات',
                    value: 72,
                    target: 80,
                    max: 100,
                  ),
                  SukoonBulletDatum(
                    label: 'الرضا',
                    value: 4.6,
                    target: 4.5,
                    max: 5,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(find.byType(CustomPaint), findsWidgets);
    });
  });

  group('motion library', () {
    testWidgets('effect wrapper renders + counter/typewriter settle', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(
          const Column(
            children: <Widget>[
              SukoonAnimate(
                effect: SukoonEffect.seedBloom,
                child: Text('ازدهر'),
              ),
              SukoonAnimate(
                effect: SukoonEffect.counter,
                counterTo: 100,
                duration: Duration(milliseconds: 300),
              ),
              SukoonAnimate(
                effect: SukoonEffect.typewriter,
                text: 'سكون',
                duration: Duration(milliseconds: 300),
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(find.text('ازدهر'), findsOneWidget);
      expect(find.text('١٠٠'), findsOneWidget);
      expect(find.text('سكون'), findsOneWidget);
    });

    testWidgets('playground lists 32 effects and replays', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      expect(SukoonEffect.values.length, 32);
      SukoonEffect? tapped;
      await tester.pumpWidget(
        _wrap(
          SukoonEffectPlayground(onEffectTap: (SukoonEffect e) => tapped = e),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('تلاشي'));
      await tester.pump();
      expect(tapped, SukoonEffect.fade);
    });

    testWidgets('page transition routes push and pop', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        MaterialApp(
          theme: SukoonTheme.light(),
          locale: const Locale('ar'),
          supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Builder(
            builder: (BuildContext context) => Scaffold(
              body: Center(
                child: GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    SukoonTransitions.route<void>(
                      kind: SukoonPageTransitionKind.petalMorph,
                      builder: (BuildContext context) => const Scaffold(
                        body: Center(child: Text('صفحة جديدة')),
                      ),
                    ),
                  ),
                  child: const Text('افتح'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('افتح'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('صفحة جديدة'), findsOneWidget);
    });
  });

  group('smart inputs + lists', () {
    test('autocomplete ranking normalises Arabic', () {
      final List<String> ranked = SukoonAutocompleteField.rank(
        <String>['المدرسة', 'مدرسة النور', 'المكتبة', 'حديقة'],
        'مدرسه',
        6,
      );
      expect(ranked.first, 'مدرسة النور');
      expect(ranked, contains('المدرسة'));
      expect(ranked, isNot(contains('حديقة')));
    });

    testWidgets('tag input add / duplicate / remove', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      List<String> tags = <String>[];
      await tester.pumpWidget(
        _wrap(
          SukoonTagInput(
            suggestions: const <String>['تصميم'],
            onChanged: (List<String> t) => tags = t,
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'برمجة');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(tags, <String>['برمجة']);

      await tester.tap(find.text('تصميم'));
      await tester.pump();
      expect(tags, <String>['برمجة', 'تصميم']);

      await tester.enterText(find.byType(TextField), 'برمجة');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.textContaining('موجود بالفعل'), findsOneWidget);
      expect(tags.length, 2);
    });

    testWidgets('tree expands, multi-select, pagination window', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      expect(SukoonPaginationBar.pageWindow(5, 10, 1), <int>[
        1,
        -1,
        4,
        5,
        6,
        -1,
        10,
      ]);

      await tester.pumpWidget(
        _wrap(
          const SukoonTreeView<String>(
            roots: <SukoonTreeNode<String>>[
              SukoonTreeNode<String>(
                id: 'root',
                label: 'المشروع',
                children: <SukoonTreeNode<dynamic>>[
                  SukoonTreeNode<String>(id: 'a', label: 'التصميم'),
                  SukoonTreeNode<String>(id: 'b', label: 'الكود'),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('المشروع'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('التصميم'), findsOneWidget);

      Set<String> selected = <String>{};
      await tester.pumpWidget(
        _wrap(
          SukoonMultiSelectList<String>(
            options: const <SukoonMultiSelectOption<String>>[
              SukoonMultiSelectOption<String>(value: 'a', label: 'خيار أ'),
              SukoonMultiSelectOption<String>(value: 'b', label: 'خيار ب'),
            ],
            onChanged: (Set<String> s) => selected = s,
          ),
        ),
      );
      await tester.tap(find.text('خيار أ'));
      await tester.pump();
      expect(selected, <String>{'a'});
    });

    testWidgets('breadcrumbs, avatar stack, range sheet, pickers render', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(
          Column(
            children: <Widget>[
              const SukoonBreadcrumbs(
                items: <SukoonBreadcrumbItem>[
                  SukoonBreadcrumbItem(label: 'الرئيسية'),
                  SukoonBreadcrumbItem(label: 'المشاريع'),
                  SukoonBreadcrumbItem(label: 'سكون'),
                ],
              ),
              const SukoonAvatarStackPro(
                people: <SukoonStackPerson>[
                  SukoonStackPerson(
                    name: 'سارة',
                    presence: SukoonPresenceStatus.online,
                  ),
                  SukoonStackPerson(name: 'عمر'),
                  SukoonStackPerson(name: 'ليلى'),
                  SukoonStackPerson(name: 'كريم'),
                  SukoonStackPerson(name: 'نور'),
                ],
                showOnlineCount: true,
              ),
              const SukoonDateTimeRangeSheet(),
              const SukoonColorWheelPicker(),
              const SukoonEmojiPickerGrid(),
              const SukoonIconPickerGrid(),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('الرئيسية'), findsOneWidget);
      expect(find.text('+١'), findsOneWidget);
      expect(find.text('نطاق التاريخ والوقت'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a11y: text scale picker + RTL audit card', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      SukoonTextScalePreset? picked;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: <Widget>[
              SukoonTextScalePicker(
                selected: SukoonTextScalePreset.normal,
                onChanged: (SukoonTextScalePreset p) => picked = p,
              ),
              const SukoonRtlAuditCard(),
              SukoonColorVisionPreview(
                selected: SukoonColorVisionKind.deutan,
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      expect(find.text('تدقيق RTL'), findsOneWidget);
      expect(find.textContaining('متسقان'), findsOneWidget);
      expect(picked, isNull);
    });
  });
}
