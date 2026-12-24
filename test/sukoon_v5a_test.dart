// Sukoon UI v5 part A tests: adaptive intelligence, studio exports,
// schema forms, shader fallback.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child, {bool disableAnimations = false}) {
  return MaterialApp(
    theme: SukoonTheme.light(),
    darkTheme: SukoonTheme.dark(),
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (BuildContext context, Widget? appChild) {
      final MediaQueryData media = MediaQuery.of(context);
      return MediaQuery(
        data: media.copyWith(disableAnimations: disableAnimations),
        child: appChild ?? const SizedBox.shrink(),
      );
    },
    home: SukoonIslandHost(
      child: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('circadian', () {
    test('phase boundaries', () {
      SukoonCircadianPhase at(int hour, [int minute = 0]) =>
          SukoonCircadianPhase.of(DateTime(2026, 6, 1, hour, minute));
      expect(at(4, 59), SukoonCircadianPhase.night);
      expect(at(5), SukoonCircadianPhase.dawn);
      expect(at(6, 59), SukoonCircadianPhase.dawn);
      expect(at(7), SukoonCircadianPhase.morning);
      expect(at(10, 59), SukoonCircadianPhase.morning);
      expect(at(11), SukoonCircadianPhase.noon);
      expect(at(15, 59), SukoonCircadianPhase.noon);
      expect(at(16), SukoonCircadianPhase.golden);
      expect(at(18, 59), SukoonCircadianPhase.golden);
      expect(at(19), SukoonCircadianPhase.evening);
      expect(at(21, 59), SukoonCircadianPhase.evening);
      expect(at(22), SukoonCircadianPhase.night);
      expect(at(0), SukoonCircadianPhase.night);
    });

    test('warmth and brightness follow the day', () {
      final SukoonCircadian golden = SukoonCircadian.at(
        DateTime(2026, 6, 1, 17),
      );
      final SukoonCircadian noon = SukoonCircadian.at(DateTime(2026, 6, 1, 12));
      final SukoonCircadian night = SukoonCircadian.at(
        DateTime(2026, 6, 1, 23),
      );
      expect(golden.warmth, greaterThan(noon.warmth));
      expect(noon.warmth, lessThan(0));
      expect(noon.brightnessFactor, greaterThan(night.brightnessFactor));
      expect(night.brightnessFactor, lessThan(1));
    });

    test('applyTo shifts colors, strength 0 is identity', () {
      final ColorScheme scheme = SukoonTheme.light().colorScheme;
      final ColorScheme shifted = SukoonCircadian.at(DateTime(2026, 6, 1, 17))
          .applyTo(scheme);
      expect(shifted.surface, isNot(scheme.surface));
      expect(shifted.primary, isNot(scheme.primary));
      // Warm shift: surface gains red relative to blue.
      expect(
        shifted.surface.r - shifted.surface.b,
        greaterThan(scheme.surface.r - scheme.surface.b),
      );
      final ColorScheme identity = SukoonCircadian.at(
        DateTime(2026, 6, 1, 17),
        strength: 0,
      ).applyTo(scheme);
      expect(identity.surface, scheme.surface);
      // Injectable clock is read live.
      DateTime fakeNow = DateTime(2026, 6, 1, 9);
      final SukoonCircadian live = SukoonCircadian(clock: () => fakeNow);
      expect(live.phase, SukoonCircadianPhase.morning);
      fakeNow = DateTime(2026, 6, 1, 20);
      expect(live.phase, SukoonCircadianPhase.evening);
    });

    testWidgets('circadian theme applies shifted scheme', (tester) async {
      ColorScheme? seen;
      await tester.pumpWidget(
        _wrap(
          SukoonCircadianTheme(
            interval: Duration.zero,
            clock: () => DateTime(2026, 6, 1, 17),
            builder: (context, circadian, scheme) {
              seen = scheme;
              return Text(circadian.phase.arabicLabel);
            },
          ),
        ),
      );
      expect(find.text('الساعة الذهبية'), findsOneWidget);
      expect(seen, isNotNull);
      expect(seen!.surface, isNot(SukoonTheme.light().colorScheme.surface));
    });
  });

  group('battery awareness', () {
    test('budget thresholds', () {
      expect(
        SukoonBatteryAwareness.budgetForLevel(null),
        SukoonEffectBudget.full,
      );
      expect(
        SukoonBatteryAwareness.budgetForLevel(100),
        SukoonEffectBudget.full,
      );
      expect(
        SukoonBatteryAwareness.budgetForLevel(35),
        SukoonEffectBudget.full,
      );
      expect(
        SukoonBatteryAwareness.budgetForLevel(34),
        SukoonEffectBudget.reduced,
      );
      expect(
        SukoonBatteryAwareness.budgetForLevel(15),
        SukoonEffectBudget.reduced,
      );
      expect(
        SukoonBatteryAwareness.budgetForLevel(14),
        SukoonEffectBudget.minimal,
      );
      expect(
        SukoonBatteryAwareness.budgetForLevel(0),
        SukoonEffectBudget.minimal,
      );
    });

    test('override wins and drives reduce flags', () {
      final SukoonBatteryAwareness battery = SukoonBatteryAwareness();
      expect(battery.level, isNull);
      expect(battery.shouldReduceGlass, isFalse);
      battery.setOverride(20);
      expect(battery.level, 20);
      expect(battery.shouldReduceGlass, isTrue);
      expect(battery.shouldReduceMotion, isFalse);
      expect(battery.effectIntensity, lessThan(1));
      battery.setOverride(5);
      expect(battery.shouldReduceMotion, isTrue);
      battery.setOverride(null);
      expect(battery.level, isNull);
      battery.dispose();
    });

    test('missing platform channel falls back gracefully', () async {
      final SukoonBatteryAwareness battery = SukoonBatteryAwareness();
      final int? level = await battery.refresh();
      expect(level, isNull);
      expect(battery.effectBudget, SukoonEffectBudget.full);
      battery.dispose();
    });

    test('controller bundles switches and intensity', () {
      final SukoonAdaptiveController controller = SukoonAdaptiveController();
      expect(controller.effectIntensity, 1);
      expect(controller.islandDockOffset, 0);
      controller.oneHandMode = true;
      expect(controller.islandDockOffset, greaterThan(0));
      controller.batteryOverride = 10;
      expect(controller.effectBudget, SukoonEffectBudget.minimal);
      expect(controller.effectIntensity, lessThan(0.35));
      controller.dispose();
    });
  });

  group('quick actions learner', () {
    test('frequency and recency order actions', () {
      final DateTime now = DateTime(2026, 6, 15, 12);
      final SukoonQuickActionsLearner learner = SukoonQuickActionsLearner(
        clock: () => now,
      );
      // Cold start keeps designer order.
      expect(learner.sortedActions(<String>['a', 'b', 'c']), <String>[
        'a',
        'b',
        'c',
      ]);
      // 'c' used recently three times, 'a' once long ago.
      learner.record('a', now.subtract(const Duration(days: 30)));
      for (int i = 0; i < 3; i++) {
        learner.record('c', now.subtract(Duration(hours: i + 1)));
      }
      learner.record('b', now.subtract(const Duration(days: 1)));
      expect(learner.sortedActions(<String>['a', 'b', 'c']), <String>[
        'c',
        'b',
        'a',
      ]);
      expect(learner.score('c'), greaterThan(learner.score('b')));
      expect(learner.countOf('c'), 3);
      learner.reset();
      expect(learner.score('c'), 0);
      learner.dispose();
    });

    test('json roundtrip preserves history and order', () {
      final DateTime now = DateTime(2026, 6, 15, 12);
      final SukoonQuickActionsLearner learner = SukoonQuickActionsLearner(
        clock: () => now,
      );
      learner.record('pay', now.subtract(const Duration(hours: 2)));
      learner.record('pay', now.subtract(const Duration(hours: 1)));
      learner.record('chat', now.subtract(const Duration(days: 3)));
      final String encoded = jsonEncode(learner.toJson());
      final SukoonQuickActionsLearner restored =
          SukoonQuickActionsLearner.fromJson(
            jsonDecode(encoded) as Map<String, dynamic>,
            clock: () => now,
          );
      expect(restored.countOf('pay'), 2);
      expect(restored.sortedActions(<String>['chat', 'pay']), <String>[
        'pay',
        'chat',
      ]);
      expect(jsonEncode(restored.toJson()), encoded);
      learner.dispose();
      restored.dispose();
    });

    testWidgets('learned quick actions render and record taps', (tester) async {
      final SukoonQuickActionsLearner learner = SukoonQuickActionsLearner();
      String? selected;
      await tester.pumpWidget(
        _wrap(
          SukoonLearnedQuickActions(
            learner: learner,
            onSelected: (String id) => selected = id,
            actions: const <SukoonQuickAction>[
              SukoonQuickAction(id: 'pay', label: 'ادفع'),
              SukoonQuickAction(id: 'chat', label: 'محادثة'),
            ],
          ),
        ),
      );
      await tester.tap(find.text('محادثة'));
      await tester.pump();
      expect(selected, 'chat');
      expect(learner.countOf('chat'), 1);
      learner.dispose();
    });
  });

  group('precision touch and one-hand', () {
    testWidgets('rapid clustered taps grow touch scale', (tester) async {
      double? scale;
      await tester.pumpWidget(
        _wrap(
          SukoonPrecisionTouch(
            child: Builder(
              builder: (BuildContext context) {
                scale = SukoonTouchScale.of(context);
                return const SizedBox(width: 200, height: 200);
              },
            ),
          ),
        ),
      );
      expect(scale, 1.0);
      final Offset center = tester.getCenter(find.byType(SizedBox).first);
      for (int i = 0; i < 3; i++) {
        await tester.tapAt(center);
        await tester.pump(const Duration(milliseconds: 60));
      }
      expect(scale, greaterThan(1.0));
    });

    testWidgets('one-hand handle toggles and reports', (tester) async {
      bool? reported;
      await tester.pumpWidget(
        _wrap(
          SukoonOneHandMode(
            onChanged: (bool value) => reported = value,
            child: const Text('محتوى'),
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('وضع اليد الواحدة'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(reported, isTrue);
      expect(SukoonOneHandMode.islandDockOffset(true), greaterThan(0));
      expect(SukoonOneHandMode.islandDockOffset(false), 0);
    });
  });

  group('studio exports', () {
    const SukoonStudioConfig config = SukoonStudioConfig();

    test('every exporter carries primary hex and key names', () {
      // Flagship primary #0B6552, golden seed tertiary #B57E24.
      final String figma = config.toFigmaTokensJson();
      expect(figma, contains('#0B6552'));
      expect(figma, contains('"primary"'));
      expect(figma, contains('Generated by Sukoon Studio'));
      final Map<String, dynamic> decoded =
          jsonDecode(figma) as Map<String, dynamic>;
      final Map<String, dynamic> colors =
          (decoded['sukoon'] as Map<String, dynamic>)['color']
              as Map<String, dynamic>;
      expect((colors['primary'] as Map<String, dynamic>)[r'$value'], '#0B6552');
      expect((colors['seed'] as Map<String, dynamic>)[r'$value'], isNotNull);

      final String css = config.toCssVariables();
      expect(css, contains('--sukoon-color-primary: #0B6552;'));
      expect(css, contains('--sukoon-color-on-surface:'));
      expect(css, contains('--sukoon-radius-md: 20px;'));
      expect(css, contains('--sukoon-font-scale: 1.00;'));

      final String kotlin = config.toComposeKotlin();
      expect(kotlin, contains('val Primary = Color(0xFF0B6552)'));
      expect(kotlin, contains('#0B6552'));
      expect(kotlin, contains('val RadiusMD = 20.dp'));
      expect(kotlin, contains('object SukoonTokens'));

      final String swift = config.toSwiftUI();
      expect(swift, contains('static let primary'));
      expect(swift, contains('#0B6552'));
      expect(swift, contains('static let radiusMD: CGFloat = 20'));

      final String ts = config.toReactNativeTs();
      expect(ts, contains("primary: '#0B6552'"));
      expect(ts, contains('export const sukoonTokens'));
      expect(ts, contains('fontScale: 1.00'));
    });

    test('exports are deterministic and honor knobs', () {
      const SukoonStudioConfig tuned = SukoonStudioConfig(
        seedColor: Color(0xFF5E3FA8),
        radiusScale: 1.5,
        fontScale: 1.2,
        darkMode: true,
      );
      expect(tuned.toCssVariables(), tuned.toCssVariables());
      expect(tuned.toCssVariables(), contains('--sukoon-radius-md: 30px;'));
      expect(tuned.toCssVariables(), contains('--sukoon-font-scale: 1.20;'));
      expect(tuned.toFigmaTokensJson(), contains('#5E3FA8')); // seed token
      expect(tuned.toReactNativeTs(), contains('dark'));
    });
  });

  group('schema forms', () {
    test('schema json roundtrip and step grouping', () {
      final SukoonFormSchema schema = SukoonFormSchema.fromJson(
        <String, dynamic>{
          'title': 'إنشاء حساب',
          'fields': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 'name',
              'label': 'الاسم',
              'type': 'text',
              'required': true,
              'step': 1,
            },
            <String, dynamic>{
              'id': 'email',
              'label': 'البريد',
              'type': 'email',
              'required': true,
              'step': 1,
            },
            <String, dynamic>{
              'id': 'plan',
              'label': 'الباقة',
              'type': 'chips',
              'step': 2,
              'options': <String>['الأساسية', 'الاحترافية'],
            },
          ],
        },
      );
      expect(schema.title, 'إنشاء حساب');
      expect(schema.fields.length, 3);
      expect(schema.fields[1].type, SukoonFieldType.email);
      expect(schema.steps().length, 2);
      expect(schema.steps().first.length, 2);
      final SukoonFormSchema restored = SukoonFormSchema.fromJson(
        jsonDecode(jsonEncode(schema.toJson())) as Map<String, dynamic>,
      );
      expect(restored.fields, schema.fields);
      expect(restored.fields[2].options, <String>['الأساسية', 'الاحترافية']);
      // Unknown types degrade to text instead of crashing.
      expect(SukoonFieldType.fromName('hologram'), SukoonFieldType.text);
    });

    test('arabic validation messages', () {
      const SukoonFormField email = SukoonFormField(
        id: 'email',
        label: 'البريد',
        type: SukoonFieldType.email,
        required: true,
      );
      expect(SukoonFormValidators.validate(email, ''), 'هذا الحقل مطلوب');
      expect(
        SukoonFormValidators.validate(email, 'not-an-email'),
        contains('بريدًا إلكترونيًا'),
      );
      expect(SukoonFormValidators.validate(email, 'a@b.co'), isNull);

      const SukoonFormField phone = SukoonFormField(
        id: 'phone',
        label: 'الهاتف',
        type: SukoonFieldType.phone,
        required: true,
      );
      expect(SukoonFormValidators.validate(phone, '123'), contains('هاتف'));
      expect(SukoonFormValidators.validate(phone, '+201012345678'), isNull);

      const SukoonFormField password = SukoonFormField(
        id: 'password',
        label: 'كلمة المرور',
        type: SukoonFieldType.password,
        required: true,
      );
      expect(
        SukoonFormValidators.validate(password, 'short'),
        contains('8 أحرف'),
      );
      expect(SukoonFormValidators.validate(password, 'longenough'), isNull);

      const SukoonFormField otp = SukoonFormField(
        id: 'otp',
        label: 'الرمز',
        type: SukoonFieldType.otp,
        required: true,
        max: 6,
      );
      expect(SukoonFormValidators.validate(otp, '123'), contains('رمز التحقق'));
      expect(SukoonFormValidators.validate(otp, '123456'), isNull);

      // Optional empty passes; custom validator runs last.
      const SukoonFormField optional = SukoonFormField(
        id: 'note',
        label: 'ملاحظة',
      );
      expect(SukoonFormValidators.validate(optional, ''), isNull);
      final SukoonFormField custom = SukoonFormField(
        id: 'code',
        label: 'الكود',
        required: true,
        validator: (Object? v) => v == 'سكون' ? null : 'الكود غير صحيح',
      );
      expect(SukoonFormValidators.validate(custom, 'x'), 'الكود غير صحيح');
      expect(SukoonFormValidators.validate(custom, 'سكون'), isNull);
    });

    testWidgets('multi-step form validates email then submits', (tester) async {
      Map<String, Object?>? submitted;
      final SukoonFormSchema schema = SukoonFormSchema.fromJson(
        <String, dynamic>{
          'title': 'إنشاء حساب',
          'fields': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 'email',
              'label': 'البريد الإلكتروني',
              'type': 'email',
              'required': true,
              'step': 1,
            },
            <String, dynamic>{
              'id': 'name',
              'label': 'الاسم',
              'type': 'text',
              'required': true,
              'step': 2,
            },
          ],
        },
      );
      await tester.pumpWidget(
        _wrap(
          SukoonSchemaForm(
            schema: schema,
            onSubmit: (Map<String, Object?> values) => submitted = values,
          ),
        ),
      );
      expect(find.text('الخطوة 1 من 2'), findsOneWidget);

      // Invalid email blocks the step with an Arabic message.
      await tester.enterText(find.byType(TextField), 'not-an-email');
      await tester.tap(find.text('التالي'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.textContaining('بريدًا إلكترونيًا'), findsOneWidget);
      expect(find.text('الخطوة 1 من 2'), findsOneWidget);

      // Valid email advances; value is preserved going back and forth.
      await tester.enterText(find.byType(TextField), 'sara@example.com');
      await tester.tap(find.text('التالي'));
      // Let the AnimatedSwitcher fully retire the outgoing step.
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('الخطوة 2 من 2'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'سارة');
      await tester.tap(find.text('إرسال'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(submitted, isNotNull);
      expect(submitted!['email'], 'sara@example.com');
      expect(submitted!['name'], 'سارة');
    });

    testWidgets('all field types render in one step', (tester) async {
      await tester.pumpWidget(
        _wrap(
          SukoonSchemaForm(
            fieldsPerStep: 20,
            schema: const SukoonFormSchema(
              fields: <SukoonFormField>[
                SukoonFormField(id: 'a', label: 'نص'),
                SukoonFormField(
                  id: 'b',
                  label: 'اختيار',
                  type: SukoonFieldType.dropdown,
                  options: <String>['واحد', 'اثنان'],
                ),
                SukoonFormField(
                  id: 'c',
                  label: 'شرائح',
                  type: SukoonFieldType.chips,
                  options: <String>['أ', 'ب'],
                ),
                SukoonFormField(
                  id: 'd',
                  label: 'منزلق',
                  type: SukoonFieldType.slider,
                  min: 0,
                  max: 10,
                ),
                SukoonFormField(
                  id: 'e',
                  label: 'مفتاح',
                  type: SukoonFieldType.toggle,
                ),
                SukoonFormField(
                  id: 'f',
                  label: 'تاريخ',
                  type: SukoonFieldType.date,
                ),
                SukoonFormField(
                  id: 'g',
                  label: 'تقييم',
                  type: SukoonFieldType.rating,
                ),
              ],
            ),
            onSubmit: (_) {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('شرائح'), findsOneWidget);
      expect(find.text('تقييم'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('shaders', () {
    test('asset paths follow the package contract', () {
      expect(
        SukoonShaderKind.auroraSilk.assetPath,
        'packages/sukoon_ui/shaders/aurora_silk.frag',
      );
      expect(SukoonShaderKind.values.length, 4);
    });

    testWidgets('reduced motion renders static fallback', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            height: 220,
            child: SukoonShaderBackground(
              kind: SukoonShaderKind.seedConstellation,
              child: Center(child: Text('خلفية هادئة')),
            ),
          ),
          disableAnimations: true,
        ),
      );
      await tester.pump();
      expect(
        find.byKey(const ValueKey<String>('sukoonShaderFallback')),
        findsOneWidget,
      );
      expect(find.text('خلفية هادئة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('low effect intensity renders static fallback', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            height: 220,
            child: SukoonShaderBackground(
              kind: SukoonShaderKind.liquidMetal,
              effectIntensity: 0.2, // battery-minimal budget
              child: Center(child: Text('توفير البطارية')),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        find.byKey(const ValueKey<String>('sukoonShaderFallback')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
