// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v31 — health / travel / food full project templates,
/// pre-publish check v31, and an APK smoke plan/result model.
///
/// v30 shipped store / education / agent templates; v31 completes
/// the set with the three domains v30 turned into interactive kits,
/// now as complete runnable Flutter projects (~22 files each) built
/// on the same primitives (v26 recipe + file generator, v27 PNG
/// icon renderer, v28 deflate ZIP writer):
///
///  * [SukoonAppTemplateV31.health] — «سكون صحة»: today ledger,
///    doses, week. Progress is integer permille in the generated
///    domain file; averages and streaks are computed, not typed.
///  * [SukoonAppTemplateV31.travel] — «سكون سفر»: itinerary,
///    budget, packing. Money is integer piasters; budget shares
///    are largest-remainder basis points summing to exactly 10000
///    and per-traveller splits sum back to the whole.
///  * [SukoonAppTemplateV31.food] — «سكون أكل»: menu, cart, order
///    tracking. Subtotal + delivery + 14% VAT in exact integer
///    arithmetic, free-delivery threshold included.
///
/// Each template: `pubspec.yaml` pinning Sukoon to `v31.0.0`,
/// `lib/main.dart` booting through `SukoonApp`, three ledger
/// screens, a pure-Dart domain file, widget + domain tests, an
/// Arabic README, Android/iOS manifest snippets, real PNG icons,
/// and the whole set as deterministic deflate ZIP bytes.
///
/// [SukoonPrePublishCheckV31] layers on the v30 check (which layers
/// on v29/v26) and adds v31-specific findings: stale v30 refs left
/// in generated files, a domain file with no exact-integer money or
/// permille math, and sample data that is not labelled as sample.
///
/// [SukoonApkSmokePlanV31] / [SukoonApkSmokeResultV31] model the
/// real-device proof chain with honest per-step status; the model
/// never reports an APK as built unless the build step passed.
///
/// Design: calm solid surfaces, glass functional only, one sage
/// accent + gold seed, Arabic line-height 1.8, no letter-spacing
/// on Arabic, no glow, no hype copy, no fake metrics. Sample data
/// in the generated screens is labelled as sample data.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart' show Divider;
import 'package:flutter/widgets.dart';

import '../v25/sukoon_bundle_studio_v25.dart';
import '../v26/sukoon_project_gen_v26.dart';
import '../v27/sukoon_project_zip_v27.dart';
import '../v28/sukoon_project_deflate_v28.dart';
import '../v30/sukoon_templates_v30.dart';

/// Version stamp for v31 template artifacts.
const String sukoonTemplatesV31Version = '31.0.0';

/// The exact Sukoon git ref generated pubspecs pin.
const String sukoonTemplatesV31GitRef = 'v31.0.0';

// Palette (file-local, mirrors the anti-slop tokens) --------------------------

const Color _ink = Color(0xFF15231A);
const Color _sage = Color(0xFF3E5C48);
const Color _muted = Color(0xFF5A6A5C);
const Color _gold = Color(0xFFC9A86A);
const Color _hairline = Color(0xFFD8D2BE);
const Color _surface = Color(0xFFFBF8EE);
const List<String> _fontFallback = <String>[
  'packages/sukoon_ui/SukoonArabic',
  'SukoonArabic',
];

TextStyle _body(double size, FontWeight w, Color c) => TextStyle(
  fontFamilyFallback: _fontFallback,
  fontSize: size,
  fontWeight: w,
  color: c,
  height: 1.8,
);

// 1. Template catalogue -------------------------------------------------------

/// A full app template: identity, recipe, screens, and the pure
/// Dart domain file whose arithmetic the generated tests verify.
enum SukoonAppTemplateV31 {
  health(
    id: 'health',
    labelAr: 'تطبيق صحة',
    appNameAr: 'سكون صحة',
    appNameEn: 'Sukoon Health',
    packageId: 'com.sukoon.health',
    kit: SukoonProjectKit.health,
    descriptionAr:
        'صحة هادئة بالعربي: سجل يومي وجرعات وأسبوع محسوب '
        'بالألف من غير أرقام تجميلية.',
    screenLabelsAr: <String>['النهارده', 'الجرعات', 'الأسبوع'],
    screenFiles: <String>[
      'lib/screens/today_screen.dart',
      'lib/screens/doses_screen.dart',
      'lib/screens/week_screen.dart',
    ],
    screenClasses: <String>['TodayScreen', 'DosesScreen', 'WeekScreen'],
    domainFile: 'lib/domain/health_domain.dart',
  ),
  travel(
    id: 'travel',
    labelAr: 'تطبيق سفر',
    appNameAr: 'سكون سفر',
    appNameEn: 'Sukoon Travel',
    packageId: 'com.sukoon.travel',
    kit: SukoonProjectKit.travel,
    descriptionAr:
        'سفر هادئ بالعربي: خط سير وميزانية بالقرش وقائمة '
        'تجهيز، وحصص مجموعها مية في المية بالضبط.',
    screenLabelsAr: <String>['الرحلة', 'الميزانية', 'التجهيز'],
    screenFiles: <String>[
      'lib/screens/trip_screen.dart',
      'lib/screens/budget_screen.dart',
      'lib/screens/packing_screen.dart',
    ],
    screenClasses: <String>['TripScreen', 'BudgetScreen', 'PackingScreen'],
    domainFile: 'lib/domain/travel_domain.dart',
  ),
  food(
    id: 'food',
    labelAr: 'تطبيق أكل',
    appNameAr: 'سكون أكل',
    appNameEn: 'Sukoon Food',
    packageId: 'com.sukoon.food',
    kit: SukoonProjectKit.food,
    descriptionAr:
        'أكل هادئ بالعربي: قائمة وسلة وحساب دقيق بالقرش '
        'وتتبع طلب بخطواته.',
    screenLabelsAr: <String>['القائمة', 'السلة', 'الطلب'],
    screenFiles: <String>[
      'lib/screens/menu_screen.dart',
      'lib/screens/cart_screen.dart',
      'lib/screens/order_screen.dart',
    ],
    screenClasses: <String>['MenuScreen', 'CartScreen', 'OrderScreen'],
    domainFile: 'lib/domain/food_domain.dart',
  );

  const SukoonAppTemplateV31({
    required this.id,
    required this.labelAr,
    required this.appNameAr,
    required this.appNameEn,
    required this.packageId,
    required this.kit,
    required this.descriptionAr,
    required this.screenLabelsAr,
    required this.screenFiles,
    required this.screenClasses,
    required this.domainFile,
  });

  /// Stable id used in `sukoon/template.json`.
  final String id;
  final String labelAr;
  final String appNameAr;
  final String appNameEn;
  final String packageId;

  /// The v26 recipe kit this template selects — health, travel and
  /// food all have real matching kits.
  final SukoonProjectKit kit;
  final String descriptionAr;

  /// Bottom-switcher labels, screen files, and screen classes, in
  /// switcher order.
  final List<String> screenLabelsAr;
  final List<String> screenFiles;
  final List<String> screenClasses;

  /// Pure-Dart domain file (permille / exact-piastre math).
  final String domainFile;

  /// The v26 recipe this template is generated from. Callers may
  /// pass their own spec to rename the app; the template still
  /// owns the screens and domain.
  SukoonProjectRecipeSpec get recipe => SukoonProjectRecipeSpec(
    appNameAr: appNameAr,
    appNameEn: appNameEn,
    packageId: packageId,
    kits: <SukoonProjectKit>[kit],
    descriptionAr: descriptionAr,
    island: true,
    notifications: true,
    mediaSession: false,
  );

  static SukoonAppTemplateV31? byId(String id) {
    for (final SukoonAppTemplateV31 t in values) {
      if (t.id == id) return t;
    }
    return null;
  }
}

// 2. Generated template project -----------------------------------------------

/// One generated v31 template: text files, real PNG icons, and
/// the deflate ZIP of the whole set under a root folder.
@immutable
class SukoonTemplateProjectV31 {
  SukoonTemplateProjectV31({
    required this.template,
    required this.spec,
    required Map<String, String> textFiles,
    required Map<String, Uint8List> iconPngs,
    required this.zipResult,
  }) : textFiles = Map<String, String>.unmodifiable(textFiles),
       iconPngs = Map<String, Uint8List>.unmodifiable(iconPngs);

  final SukoonAppTemplateV31 template;
  final SukoonProjectRecipeSpec spec;

  /// Path → text, in apply order (pubspec → code → domain →
  /// screens → tests → platform snippets → spec → docs).
  final Map<String, String> textFiles;

  /// Path → PNG bytes (Android mipmaps + 512 store icon).
  final Map<String, Uint8List> iconPngs;

  /// The whole project packed by the v28 deflate ZIP writer.
  final SukoonDeflateZipResult zipResult;

  Uint8List get zipBytes => zipResult.zipBytes;
  String get zipFileName => '${spec.dartPackageName}-sukoon-v31.zip';
  int get fileCount => textFiles.length + iconPngs.length;

  int get totalTextBytes => textFiles.values.fold<int>(
    0,
    (int sum, String t) => sum + utf8.encode(t).length,
  );

  String get summaryAr =>
      'قالب ${template.labelAr} «${spec.appNameAr}»: $fileCount ملف '
      '(${textFiles.length} نصي و${iconPngs.length} أيقونة PNG)، '
      'ثلاث شاشات دفترية وملف دومين ${template.domainFile}، '
      'وسكون مثبّتة على $sukoonTemplatesV31GitRef. '
      '${zipResult.summaryAr}.';

  /// Runs the v31 pre-publish check over this exact file set.
  SukoonPrePublishReportV31 prePublish() =>
      SukoonPrePublishCheckV31.checkTemplate(this);

  /// The APK smoke plan for this project (commands only; running
  /// them is the caller's step, recorded in a result).
  SukoonApkSmokePlanV31 get smokePlan => SukoonApkSmokePlanV31.forProject(this);
}

/// Generates [SukoonTemplateProjectV31]s. Deterministic and
/// side-effect free, exactly like the v29/v30 generators: writing
/// files, `flutter create`, and compiling are the caller's steps.
class SukoonTemplatesV31 {
  const SukoonTemplatesV31._();

  static SukoonTemplateProjectV31 generateHealth({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV31.health, spec: spec);

  static SukoonTemplateProjectV31 generateTravel({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV31.travel, spec: spec);

  static SukoonTemplateProjectV31 generateFood({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV31.food, spec: spec);

  static List<SukoonTemplateProjectV31> generateAll() =>
      <SukoonTemplateProjectV31>[
        for (final SukoonAppTemplateV31 t in SukoonAppTemplateV31.values)
          generate(t),
      ];

  static SukoonTemplateProjectV31 generate(
    SukoonAppTemplateV31 template, {
    SukoonProjectRecipeSpec? spec,
  }) {
    final SukoonProjectRecipeSpec effective = spec ?? template.recipe;
    effective.validate();

    // Base file set from the v26 generator, re-pinned to v31.0.0
    // the same way v29/v30 re-pinned to their own refs. main.dart,
    // the widget test and the README are replaced below; domain,
    // screens and the domain test are added.
    final SukoonGeneratedProject base =
        SukoonFlutterProjectGenerator.generateFrom(effective);
    final Map<String, String> files = <String, String>{
      for (final MapEntry<String, String> e in base.files.entries)
        e.key: e.value
            .replaceAll('v26.0.0', sukoonTemplatesV31GitRef)
            .replaceAll('26.0.0', sukoonTemplatesV31Version),
    };
    files['lib/main.dart'] = _fill(_mainTemplate, template, effective);
    files[template.domainFile] = _fill(
      _domainTemplates[template]!,
      template,
      effective,
    );
    for (int i = 0; i < template.screenFiles.length; i++) {
      files[template.screenFiles[i]] = _fill(
        _screenTemplates[template]![i],
        template,
        effective,
      );
    }
    files['test/widget_test.dart'] = _fill(
      _widgetTestTemplate,
      template,
      effective,
    );
    files['test/domain_test.dart'] = _fill(
      _domainTestTemplates[template]!,
      template,
      effective,
    );
    files['README.md'] = _readmeAr(template, effective);
    files['sukoon/template.json'] =
        '${const JsonEncoder.withIndent('  ').convert(<String, Object?>{'template': template.id, 'labelAr': template.labelAr, 'sukoonVersion': sukoonTemplatesV31Version, 'sukoonGitRef': sukoonTemplatesV31GitRef, 'domainFile': template.domainFile, 'screens': template.screenFiles, 'appNameAr': effective.appNameAr, 'packageId': effective.packageId})}\n';

    final Map<String, Uint8List> icons = <String, Uint8List>{
      for (final int size in SukoonPngIcon.sizes)
        if (size < 512)
          'android/app/src/main/res/${SukoonPngIcon.mipmapFolder(size)}'
              '/ic_launcher.png': SukoonPngIcon.render(
            size,
          ),
      'store/icon-512.png': SukoonPngIcon.render(512),
    };

    final String root = effective.dartPackageName;
    final SukoonDeflateZipResult zip = SukoonDeflateZipWriter.write(
      <SukoonZipEntryV27>[
        for (final MapEntry<String, String> e in files.entries)
          SukoonZipEntryV27.text('$root/${e.key}', e.value),
        for (final MapEntry<String, Uint8List> e in icons.entries)
          SukoonZipEntryV27(path: '$root/${e.key}', bytes: e.value),
      ],
    );
    return SukoonTemplateProjectV31(
      template: template,
      spec: effective,
      textFiles: files,
      iconPngs: icons,
      zipResult: zip,
    );
  }

  static String _fill(
    String source,
    SukoonAppTemplateV31 template,
    SukoonProjectRecipeSpec spec,
  ) => source
      .replaceAll('__APP_AR__', spec.appNameAr)
      .replaceAll('__APP_EN__', spec.appNameEn)
      .replaceAll('__TYPE__', spec.typePrefix)
      .replaceAll('__PACKAGE__', spec.dartPackageName)
      .replaceAll('__PACKAGE_ID__', spec.packageId)
      .replaceAll('__LABEL1__', template.screenLabelsAr[0])
      .replaceAll('__LABEL2__', template.screenLabelsAr[1])
      .replaceAll('__LABEL3__', template.screenLabelsAr[2])
      .replaceAll('__SCREEN1_FILE__', template.screenFiles[0].split('/').last)
      .replaceAll('__SCREEN2_FILE__', template.screenFiles[1].split('/').last)
      .replaceAll('__SCREEN3_FILE__', template.screenFiles[2].split('/').last)
      .replaceAll('__SCREEN1__', template.screenClasses[0])
      .replaceAll('__SCREEN2__', template.screenClasses[1])
      .replaceAll('__SCREEN3__', template.screenClasses[2])
      .replaceAll('__DOMAIN_FILE__', template.domainFile)
      .replaceAll('__DESCRIPTION_AR__', spec.descriptionAr);

  static String _readmeAr(
    SukoonAppTemplateV31 template,
    SukoonProjectRecipeSpec spec,
  ) {
    final List<String> permissions = SukoonManifestPatcher.androidPermissions(
      spec.bundleConfig,
    );
    final String permissionLines = permissions.isEmpty
        ? '- مفيش أذونات أندرويد إضافية مطلوبة من القالب ده.'
        : permissions
              .map(
                (String p) =>
                    '- `$p` — '
                    '${SukoonPrePublishCheck.knownJustifications[p] ?? 'مبرر في إعدادات القالب'}',
              )
              .join('\n');
    return _fill(
      _readmeTemplate,
      template,
      spec,
    ).replaceAll('__PERMISSIONS__', permissionLines);
  }
}

// 3. Generated sources ---------------------------------------------------------
// Raw templates with __TOKEN__ placeholders. The generated code is
// ledger editorial: SukoonEditorialHeader + SukoonSpecimenRow,
// solid surfaces, sample data labelled as sample data, exact
// integer arithmetic in the domain files. No letter-spacing on
// Arabic, no gradient text, no emoji icons, no hype copy — the
// pre-publish check scans for exactly those and must pass clean.

const String _mainTemplate = r'''
// __APP_AR__ — تطبيق مولّد من قالب سكون UI v31.0.0.
// عدّل بحرية: ده كودك من أول سطر، والقالب مش هيكتب فوقه.
import 'package:sukoon_ui/sukoon_ui.dart';

import 'screens/__SCREEN1_FILE__';
import 'screens/__SCREEN2_FILE__';
import 'screens/__SCREEN3_FILE__';

void main() => runApp(const __TYPE__App());

/// جذر التطبيق: سكون بالعربي أولًا (RTL)، بريست سكون،
/// وجزيرة الإشعارات مفعّلة.
class __TYPE__App extends StatelessWidget {
  const __TYPE__App({super.key});

  @override
  Widget build(BuildContext context) {
    return const SukoonApp(
      title: '__APP_AR__',
      preset: SukoonPreset.sukoon,
      island: true,
      home: _ShellPage(),
    );
  }
}

/// هيكل التطبيق: ثلاث شاشات بمبدّل سفلي هادئ.
class _ShellPage extends StatefulWidget {
  const _ShellPage();

  @override
  State<_ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<_ShellPage> {
  int _index = 0;

  static const List<String> _labels = <String>[
    '__LABEL1__',
    '__LABEL2__',
    '__LABEL3__',
  ];

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const <Widget>[
          __SCREEN1__(),
          __SCREEN2__(),
          __SCREEN3__(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
          child: Row(
            children: <Widget>[
              for (int i = 0; i < _labels.length; i++)
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _index = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: i == _index
                            ? scheme.primaryContainer
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        _labels[i],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: i == _index
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: i == _index
                              ? scheme.onPrimaryContainer
                              : scheme.onSurfaceVariant,
                          height: 1.8,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
''';

const Map<SukoonAppTemplateV31, String> _domainTemplates =
    <SukoonAppTemplateV31, String>{
      SukoonAppTemplateV31.health: _healthDomainTemplate,
      SukoonAppTemplateV31.travel: _travelDomainTemplate,
      SukoonAppTemplateV31.food: _foodDomainTemplate,
    };

const String _healthDomainTemplate = r'''
// دومين الصحة: التقدم بالألف (permille) بأعداد صحيحة —
// 734 يعني 73.4٪. المتوسطات والسلسلة محسوبة من أيام مسجلة،
// والجرعة اللي لسه ما اتاخدتش بتفضل ظاهرة كده، ما بتتوسطش.

/// يوم مسجل: خطوات ونوم بالدقيقة وماء بالملليلتر.
class DayRecord {
  const DayRecord({
    required this.weekdayAr,
    required this.steps,
    required this.sleepMinutes,
    required this.waterMl,
  });

  final String weekdayAr;
  final int steps;
  final int sleepMinutes;
  final int waterMl;
}

/// جرعة دواء مجدولة في سجل النهارده.
class Dose {
  const Dose({
    required this.nameAr,
    required this.doseAr,
    required this.timeLabelAr,
    required this.taken,
  });

  final String nameAr;
  final String doseAr;
  final String timeLabelAr;
  final bool taken;
}

/// أهداف اليوم وحساباته، كلها أعداد صحيحة.
abstract final class HealthMath {
  static const int stepsGoal = 10000;
  static const int sleepGoalMinutes = 480;
  static const int waterGoalMl = 2500;

  /// بالألف: الجزء × ١٠٠٠ ÷ الكل (قسمة صحيحة لأسفل).
  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  static int stepsPermille(DayRecord day) => permille(day.steps, stepsGoal);
  static int sleepPermille(DayRecord day) =>
      permille(day.sleepMinutes, sleepGoalMinutes);
  static int waterPermille(DayRecord day) =>
      permille(day.waterMl, waterGoalMl);

  static int stepsRemaining(DayRecord day) =>
      day.steps >= stepsGoal ? 0 : stepsGoal - day.steps;
  static int waterRemainingMl(DayRecord day) =>
      day.waterMl >= waterGoalMl ? 0 : waterGoalMl - day.waterMl;

  static int averageSteps(List<DayRecord> week) => week.isEmpty
      ? 0
      : week.fold(0, (int s, DayRecord d) => s + d.steps) ~/ week.length;

  static int totalWaterMl(List<DayRecord> week) =>
      week.fold(0, (int s, DayRecord d) => s + d.waterMl);

  /// سلسلة أيام تحقيق هدف الخطوات منتهية بالنهارده، أو بأمس
  /// لو النهارده لسه ما اكتملش — اليوم الجاري ما بيكسرش
  /// السلسلة قبل ما يخلص، وما بيتحسبش قبل ما يحقق.
  static int stepsStreak(List<DayRecord> week) {
    int i = week.length - 1;
    if (i >= 0 && week[i].steps < stepsGoal) i -= 1;
    int streak = 0;
    for (; i >= 0; i--) {
      if (week[i].steps >= stepsGoal) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  static int dosesTaken(List<Dose> doses) =>
      doses.where((Dose d) => d.taken).length;

  static Dose? nextDose(List<Dose> doses) {
    for (final Dose d in doses) {
      if (!d.taken) return d;
    }
    return null;
  }

  /// دقائق بصيغة مقروءة: 440 تبقى "7 س 20 د".
  static String formatMinutes(int minutes) {
    final int h = minutes ~/ 60;
    final int m = minutes % 60;
    if (h == 0) return '$m د';
    if (m == 0) return '$h س';
    return '$h س $m د';
  }

  /// بالألف كنسبة بعشرية واحدة: 734 تبقى "73.4٪".
  static String formatPermille(int permille) =>
      '${permille ~/ 10}.${permille % 10}٪';
}

/// بيانات تجريبية للعرض — بدّلها بسجلاتك الحقيقية.
abstract final class HealthSample {
  static const List<DayRecord> week = <DayRecord>[
    DayRecord(weekdayAr: 'الأحد', steps: 8420, sleepMinutes: 425, waterMl: 2100),
    DayRecord(weekdayAr: 'الاثنين', steps: 10240, sleepMinutes: 462, waterMl: 2500),
    DayRecord(weekdayAr: 'الثلاثاء', steps: 6910, sleepMinutes: 398, waterMl: 1750),
    DayRecord(weekdayAr: 'الأربعاء', steps: 11830, sleepMinutes: 495, waterMl: 2750),
    DayRecord(weekdayAr: 'الخميس', steps: 10480, sleepMinutes: 470, waterMl: 2400),
    DayRecord(weekdayAr: 'الجمعة', steps: 11260, sleepMinutes: 512, waterMl: 2600),
    DayRecord(weekdayAr: 'السبت', steps: 7340, sleepMinutes: 440, waterMl: 1500),
  ];

  static DayRecord get today => week.last;

  static const List<Dose> doses = <Dose>[
    Dose(nameAr: 'دواء الضغط', doseAr: 'قرص واحد ٥ مجم، بعد الفطار', timeLabelAr: '٨ صباحًا', taken: true),
    Dose(nameAr: 'فيتامين د', doseAr: 'كبسولة واحدة ١٠٠٠ وحدة، مع الغدا', timeLabelAr: '٢ ظهرًا', taken: false),
    Dose(nameAr: 'دواء الضغط', doseAr: 'قرص واحد ٥ مجم، قبل النوم بساعة', timeLabelAr: '١٠ مساءً', taken: false),
  ];
}
''';

const String _travelDomainTemplate = r'''
// دومين السفر: الفلوس بالقرش (عدد صحيح) من أول سطر لآخر سطر.
// حصص الميزانية بنقاط الأساس وبأكبر باقي، مجموعها 10000
// بالضبط (١٠٠٪)، وتقسيم المسافرين بيرجع مجموعه للكل قرشًا
// بقرش. الاختبارات في test/domain_test.dart بتثبت الأرقام.

/// مرحلة في خط السير: طيران أو إقامة أو انتقال أو نشاط.
class TripLeg {
  const TripLeg({
    required this.kindAr,
    required this.titleAr,
    required this.detailAr,
    required this.pricePiasters,
    required this.done,
  });

  final String kindAr;
  final String titleAr;
  final String detailAr;
  final int pricePiasters;
  final bool done;
}

/// سطر ميزانية: مخطط ومصروف، الاتنين بالقرش.
class BudgetLine {
  const BudgetLine({
    required this.labelAr,
    required this.plannedPiasters,
    required this.spentPiasters,
  });

  final String labelAr;
  final int plannedPiasters;
  final int spentPiasters;

  int get remainingPiasters => plannedPiasters - spentPiasters;
  bool get overspent => spentPiasters > plannedPiasters;
}

/// بند في قائمة التجهيز.
class PackingItem {
  const PackingItem({required this.labelAr, required this.done});

  final String labelAr;
  final bool done;
}

/// حسابات الرحلة، كلها أعداد صحيحة.
abstract final class TravelMath {
  static int plannedTotal(List<BudgetLine> lines) =>
      lines.fold(0, (int s, BudgetLine l) => s + l.plannedPiasters);

  static int spentTotal(List<BudgetLine> lines) =>
      lines.fold(0, (int s, BudgetLine l) => s + l.spentPiasters);

  static int remainingTotal(List<BudgetLine> lines) =>
      plannedTotal(lines) - spentTotal(lines);

  /// حصص بنقاط الأساس بأكبر باقي: مجموعها 10000 بالضبط
  /// طالما فيه مخطط، فالنسب بتجمع ١٠٠٪ مش ٩٩٫٩٪.
  static List<int> basisPointShares(List<int> weights) {
    final int total = weights.fold(0, (int a, int b) => a + b);
    if (total <= 0) return List<int>.filled(weights.length, 0);
    final List<int> shares = <int>[
      for (final int w in weights) w * 10000 ~/ total,
    ];
    int leftover = 10000 - shares.fold(0, (int a, int b) => a + b);
    final List<int> order = List<int>.generate(weights.length, (int i) => i)
      ..sort((int a, int b) {
        final int ra = weights[a] * 10000 % total;
        final int rb = weights[b] * 10000 % total;
        return rb.compareTo(ra);
      });
    for (final int i in order) {
      if (leftover <= 0) break;
      shares[i] += 1;
      leftover -= 1;
    }
    return shares;
  }

  /// تقسيم مبلغ على مسافرين: البواقي قرشًا قرشًا للأوائل،
  /// فمجموع الحصص هو المبلغ نفسه بالضبط.
  static List<int> splitExact(int piasters, int parts) {
    if (parts <= 0) {
      throw ArgumentError.value(parts, 'parts', 'must be at least 1');
    }
    final int base = piasters ~/ parts;
    final int leftover = piasters % parts;
    return <int>[
      for (int i = 0; i < parts; i++) base + (i < leftover ? 1 : 0),
    ];
  }

  static int packingDone(List<PackingItem> items) =>
      items.where((PackingItem i) => i.done).length;

  /// تقدم التجهيز بالألف: منجز × ١٠٠٠ ÷ كلي.
  static int packingPermille(List<PackingItem> items) =>
      items.isEmpty ? 0 : packingDone(items) * 1000 ~/ items.length;

  /// أيام متبقية على السفر من رقمي يوم (epoch day) — الفرق
  /// بس، من غير ما الدومين يقرأ ساعة الجهاز.
  static int daysUntil(int departureEpochDay, int todayEpochDay) =>
      departureEpochDay - todayEpochDay;
}

/// تنسيق مبلغ بالقرش: 2375050 تبقى "23750.50 ج.م".
String formatEgp(int piasters) {
  final String sign = piasters < 0 ? '-' : '';
  final int abs = piasters.abs();
  final String pounds = '${abs ~/ 100}';
  final String rest = '${abs % 100}'.padLeft(2, '0');
  return '$sign$pounds.$rest ج.م';
}

/// بيانات تجريبية للعرض — بدّلها برحلتك الحقيقية.
abstract final class TravelSample {
  static const String destinationAr = 'الأقصر وأسوان';
  static const int travellers = 3;

  static const List<TripLeg> legs = <TripLeg>[
    TripLeg(kindAr: 'طيران', titleAr: 'القاهرة إلى الأقصر', detailAr: 'رحلة صباحية، حجز مؤكد', pricePiasters: 1850000, done: true),
    TripLeg(kindAr: 'إقامة', titleAr: 'فندق على الكورنيش، ٣ ليالٍ', detailAr: 'عربون مدفوع والباقي عند الوصول', pricePiasters: 1200000, done: false),
    TripLeg(kindAr: 'انتقال', titleAr: 'قطار الأقصر إلى أسوان', detailAr: 'درجة أولى مكيفة', pricePiasters: 350000, done: false),
    TripLeg(kindAr: 'نشاط', titleAr: 'جولة معابد الضفة الغربية', detailAr: 'مرشد خاص ليوم كامل', pricePiasters: 600000, done: false),
  ];

  static const List<BudgetLine> budget = <BudgetLine>[
    BudgetLine(labelAr: 'الطيران', plannedPiasters: 1850000, spentPiasters: 1850000),
    BudgetLine(labelAr: 'الإقامة', plannedPiasters: 1200000, spentPiasters: 400000),
    BudgetLine(labelAr: 'الانتقالات', plannedPiasters: 350000, spentPiasters: 0),
    BudgetLine(labelAr: 'الأنشطة والأكل', plannedPiasters: 600000, spentPiasters: 125050),
  ];

  static const List<PackingItem> packing = <PackingItem>[
    PackingItem(labelAr: 'جوازات السفر والبطاقات', done: true),
    PackingItem(labelAr: 'أدوية الضغط وفيتامين د', done: true),
    PackingItem(labelAr: 'شاحن الهاتف والباور بانك', done: true),
    PackingItem(labelAr: 'ملابس خفيفة لثلاثة أيام', done: true),
    PackingItem(labelAr: 'حذاء مشي مريح للمعابد', done: false),
    PackingItem(labelAr: 'نظارة شمس وقبعة', done: false),
  ];
}
''';

const String _foodDomainTemplate = r'''
// دومين الأكل: الفلوس بالقرش (عدد صحيح) من أول سطر لآخر سطر.
// المجموع الفرعي والتوصيل وضريبة القيمة المضافة (١٤٪) حسابات
// صحيحة بتقريب نصف لأعلى، والاختبارات بتثبت الإجمالي بالقرش.

/// صنف في القائمة. السعر بالقرش: 14500 يعني 145.00 جنيه.
class MenuItem {
  const MenuItem({
    required this.id,
    required this.nameAr,
    required this.noteAr,
    required this.pricePiasters,
    required this.available,
  });

  final String id;
  final String nameAr;
  final String noteAr;
  final int pricePiasters;
  final bool available;
}

/// سطر في السلة: صنف وكمية.
class CartLine {
  const CartLine({required this.item, required this.quantity});

  final MenuItem item;
  final int quantity;

  int get lineTotalPiasters => item.pricePiasters * quantity;
}

/// إجماليات السلة، كلها بالقرش وكلها أعداد صحيحة.
class CartTotals {
  const CartTotals({
    required this.subtotalPiasters,
    required this.deliveryPiasters,
    required this.vatPiasters,
    required this.totalPiasters,
    required this.itemCount,
  });

  final int subtotalPiasters;
  final int deliveryPiasters;
  final int vatPiasters;
  final int totalPiasters;
  final int itemCount;

  bool get freeDelivery => deliveryPiasters == 0 && subtotalPiasters > 0;
}

/// خطوات الطلب من الاستلام للتسليم.
enum OrderStep { placed, preparing, onWay, delivered }

extension OrderStepAr on OrderStep {
  String get labelAr => switch (this) {
        OrderStep.placed => 'اتستلم الطلب',
        OrderStep.preparing => 'بيتجهز في المطبخ',
        OrderStep.onWay => 'في الطريق إليك',
        OrderStep.delivered => 'اتسلّم',
      };

  /// تقدم التتبع بالألف: الخطوة الحالية من أربع خطوات.
  int get progressPermille => (index + 1) * 1000 ~/ OrderStep.values.length;
}

/// قواعد التسعير في مكان واحد عشان تتغير من غير ما تدوّر.
abstract final class FoodPricing {
  /// التوصيل 35.00 جنيه، ومجاني من مجموع فرعي 400.00 أو أكتر.
  static const int deliveryPiasters = 3500;
  static const int freeDeliveryThresholdPiasters = 40000;

  /// ضريبة القيمة المضافة ١٤٪ على المجموع الفرعي.
  static const int vatPercent = 14;

  /// نسبة مئوية من مبلغ بالقرش، تقريب نصف لأعلى، بأعداد
  /// صحيحة بس: (المبلغ × النسبة + ٥٠) ÷ ١٠٠.
  static int percentOf(int piasters, int percent) =>
      (piasters * percent + 50) ~/ 100;

  static CartTotals totals(List<CartLine> lines) {
    int subtotal = 0;
    int items = 0;
    for (final CartLine line in lines) {
      subtotal += line.lineTotalPiasters;
      items += line.quantity;
    }
    final int delivery =
        subtotal == 0 || subtotal >= freeDeliveryThresholdPiasters
            ? 0
            : deliveryPiasters;
    final int vat = percentOf(subtotal, vatPercent);
    return CartTotals(
      subtotalPiasters: subtotal,
      deliveryPiasters: delivery,
      vatPiasters: vat,
      totalPiasters: subtotal + delivery + vat,
      itemCount: items,
    );
  }

  /// السلة جاهزة للطلب لما فيها حاجة وكل صنف متاح.
  static bool canOrder(List<CartLine> lines) =>
      lines.isNotEmpty &&
      lines.every((CartLine l) => l.quantity > 0 && l.item.available);
}

/// تنسيق مبلغ بالقرش: 50160 تبقى "501.60 ج.م".
String formatEgp(int piasters) {
  final String sign = piasters < 0 ? '-' : '';
  final int abs = piasters.abs();
  final String pounds = '${abs ~/ 100}';
  final String rest = '${abs % 100}'.padLeft(2, '0');
  return '$sign$pounds.$rest ج.م';
}

/// بيانات تجريبية للعرض — بدّلها بقائمتك الحقيقية.
abstract final class FoodSample {
  static const List<MenuItem> menu = <MenuItem>[
    MenuItem(id: 'bashamel', nameAr: 'مكرونة بشاميل', noteAr: 'لحمة مفرومة وبشاميل خفيف', pricePiasters: 14500, available: true),
    MenuItem(id: 'salad', nameAr: 'سلطة بلدي', noteAr: 'طماطم وخيار وبقدونس وليمون', pricePiasters: 4500, available: true),
    MenuItem(id: 'juice', nameAr: 'عصير برتقال فريش', noteAr: 'من غير سكر مضاف', pricePiasters: 6000, available: true),
    MenuItem(id: 'soup', nameAr: 'شوربة عدس', noteAr: 'بتتقدم مع ليمون وعيش محمص', pricePiasters: 5500, available: true),
    MenuItem(id: 'grill', nameAr: 'فراخ مشوية على الفحم', noteAr: 'نص فرخة مع أرز وسلطة', pricePiasters: 22000, available: true),
    MenuItem(id: 'kunafa', nameAr: 'كنافة نابلسية', noteAr: 'خلصت النهارده، راجعة بكره', pricePiasters: 8500, available: false),
  ];

  /// سلة تجريبية: بشاميل ×٢ وسلطة ×٢ وعصير — إجماليها محسوب
  /// في الاختبارات بالقرش.
  static const List<CartLine> cart = <CartLine>[
    CartLine(item: MenuItem(id: 'bashamel', nameAr: 'مكرونة بشاميل', noteAr: 'لحمة مفرومة وبشاميل خفيف', pricePiasters: 14500, available: true), quantity: 2),
    CartLine(item: MenuItem(id: 'salad', nameAr: 'سلطة بلدي', noteAr: 'طماطم وخيار وبقدونس وليمون', pricePiasters: 4500, available: true), quantity: 2),
    CartLine(item: MenuItem(id: 'juice', nameAr: 'عصير برتقال فريش', noteAr: 'من غير سكر مضاف', pricePiasters: 6000, available: true), quantity: 1),
  ];

  static const OrderStep currentStep = OrderStep.preparing;
  static const String orderNumberAr = 'طلب ١٢٤٨';
}
''';

const Map<SukoonAppTemplateV31, List<String>> _screenTemplates =
    <SukoonAppTemplateV31, List<String>>{
      SukoonAppTemplateV31.health: <String>[
        _healthTodayTemplate,
        _healthDosesTemplate,
        _healthWeekTemplate,
      ],
      SukoonAppTemplateV31.travel: <String>[
        _travelTripTemplate,
        _travelBudgetTemplate,
        _travelPackingTemplate,
      ],
      SukoonAppTemplateV31.food: <String>[
        _foodMenuTemplate,
        _foodCartTemplate,
        _foodOrderTemplate,
      ],
    };

const String _healthTodayTemplate = r'''
// سجل النهارده: دفتر هادئ — خطوات ونوم وماء بنسبها المحسوبة
// بالألف من ملف الدومين. البيانات تجريبية (HealthSample) لحد
// ما تربط سجلاتك الحقيقية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/health_domain.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DayRecord today = HealthSample.today;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · النهارده',
              title: '${today.steps} خطوة يوم ${today.weekdayAr} '
                  'من هدف ${HealthMath.stepsGoal}',
              lede: 'باقي ${HealthMath.stepsRemaining(today)} خطوة '
                  'على الهدف. بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            SukoonSpecimenRow(
              index: '٠١',
              label: 'الخطوات',
              value: HealthMath.formatPermille(HealthMath.stepsPermille(today)),
              note: '${today.steps} من ${HealthMath.stepsGoal} خطوة',
            ),
            SukoonSpecimenRow(
              index: '٠٢',
              label: 'النوم',
              value: HealthMath.formatMinutes(today.sleepMinutes),
              note: 'الهدف ${HealthMath.formatMinutes(HealthMath.sleepGoalMinutes)} '
                  '(${HealthMath.formatPermille(HealthMath.sleepPermille(today))})',
            ),
            SukoonSpecimenRow(
              index: '٠٣',
              label: 'الماء',
              value: '${today.waterMl} مل',
              note: 'باقي ${HealthMath.waterRemainingMl(today)} مل '
                  'من ${HealthMath.waterGoalMl} مل',
              showHairline: false,
            ),
          ],
        ),
      ),
    );
  }
}
''';

const String _healthDosesTemplate = r'''
// جرعات النهارده: كل جرعة سطر بموعدها وحالتها، والجرعة
// الجاية مكتوبة في العنوان. البيانات تجريبية (HealthSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/health_domain.dart';

class DosesScreen extends StatelessWidget {
  const DosesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<Dose> doses = HealthSample.doses;
    final Dose? next = HealthMath.nextDose(doses);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الجرعات',
              title: next == null
                  ? 'جرعات النهارده كلها اتاخدت'
                  : 'الجرعة الجاية: ${next.nameAr} ${next.timeLabelAr}',
              lede: 'اتاخدت ${HealthMath.dosesTaken(doses)} من '
                  '${doses.length} جرعات. بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < doses.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: '${doses[i].nameAr} — ${doses[i].timeLabelAr}',
                value: doses[i].taken ? 'اتاخدت' : 'لسه',
                note: doses[i].doseAr,
                showHairline: i + 1 < doses.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _healthWeekTemplate = r'''
// أسبوع الصحة: سبعة أيام بسطورها، والمتوسط والسلسلة محسوبين
// من الأيام نفسها. البيانات تجريبية (HealthSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/health_domain.dart';

class WeekScreen extends StatelessWidget {
  const WeekScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<DayRecord> week = HealthSample.week;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الأسبوع',
              title: 'متوسط الخطوات ${HealthMath.averageSteps(week)} '
                  'في اليوم',
              lede: 'سلسلة هدف الخطوات ${HealthMath.stepsStreak(week)} '
                  'أيام، ومجموع الماء ${HealthMath.totalWaterMl(week)} مل. '
                  'بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < week.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: week[i].weekdayAr,
                value: '${week[i].steps} خطوة',
                note: 'نوم ${HealthMath.formatMinutes(week[i].sleepMinutes)} '
                    'وماء ${week[i].waterMl} مل',
                showHairline: i + 1 < week.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _travelTripTemplate = r'''
// خط سير الرحلة: دفتر هادئ — كل مرحلة سطر بسعرها بالجنيه
// والقرش وحالتها. البيانات تجريبية (TravelSample) لحد ما
// تربط حجوزاتك الحقيقية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/travel_domain.dart';

class TripScreen extends StatelessWidget {
  const TripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<TripLeg> legs = TravelSample.legs;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الرحلة',
              title: '${TravelSample.destinationAr} في '
                  '${legs.length} مراحل',
              lede: 'الطيران مؤكد، وباقي المراحل بأسعارها '
                  'المخططة. بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < legs.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: '${legs[i].kindAr} — ${legs[i].titleAr}',
                value: formatEgp(legs[i].pricePiasters),
                note: '${legs[i].detailAr} · '
                    '${legs[i].done ? 'اتأكدت' : 'لسه'}',
                showHairline: i + 1 < legs.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _travelBudgetTemplate = r'''
// ميزانية الرحلة: سطور المخطط والمصروف وحصة كل سطر من
// المخطط، ونصيب كل مسافر. كل رقم بالقرش من TravelMath،
// والحصص مجموعها مية في المية بالضبط. بيانات تجريبية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/travel_domain.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<BudgetLine> lines = TravelSample.budget;
    final List<int> shares = TravelMath.basisPointShares(
      <int>[for (final BudgetLine l in lines) l.plannedPiasters],
    );
    final List<int> perTraveller = TravelMath.splitExact(
      TravelMath.plannedTotal(lines),
      TravelSample.travellers,
    );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الميزانية',
              title: 'مخطط ${formatEgp(TravelMath.plannedTotal(lines))}، '
                  'اتصرف ${formatEgp(TravelMath.spentTotal(lines))}',
              lede: 'باقي ${formatEgp(TravelMath.remainingTotal(lines))}، '
                  'ونصيب المسافر الأول ${formatEgp(perTraveller.first)} '
                  'من ${TravelSample.travellers} مسافرين. بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < lines.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: lines[i].labelAr,
                value: formatEgp(lines[i].spentPiasters),
                note: 'من مخطط ${formatEgp(lines[i].plannedPiasters)} '
                    '(${(shares[i] / 100).toStringAsFixed(shares[i] % 100 == 0 ? 0 : 2)}٪ من المخطط) '
                    '— باقي ${formatEgp(lines[i].remainingPiasters)}',
                showHairline: i + 1 < lines.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _travelPackingTemplate = r'''
// قائمة التجهيز: بنود بحالتها ونسبة اكتمالها المحسوبة
// بالألف. البيانات تجريبية (TravelSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/travel_domain.dart';

class PackingScreen extends StatelessWidget {
  const PackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<PackingItem> items = TravelSample.packing;
    final int permille = TravelMath.packingPermille(items);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · التجهيز',
              title: 'اتجهز ${TravelMath.packingDone(items)} من '
                  '${items.length} بنود',
              lede: 'الاكتمال ${permille ~/ 10}.${permille % 10}٪، '
                  'والباقي مكتوب تحت باسمه. بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < items.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: items[i].labelAr,
                value: items[i].done ? 'في الشنطة' : 'لسه',
                showHairline: i + 1 < items.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _foodMenuTemplate = r'''
// قائمة الأكل: دفتر هادئ — كل صنف سطر بسعره بالجنيه والقرش،
// والصنف اللي خلص مكتوب إنه خلص. البيانات تجريبية
// (FoodSample) لحد ما تربط قائمتك الحقيقية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/food_domain.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<MenuItem> menu = FoodSample.menu;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · القائمة',
              title: '${menu.length} أصناف، أغلاها الفراخ المشوية',
              lede: 'الأسعار بالجنيه والقرش من ملف الدومين، '
                  'والكنافة خلصت النهارده. بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < menu.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: menu[i].nameAr,
                value: menu[i].available
                    ? formatEgp(menu[i].pricePiasters)
                    : 'خلصت',
                note: menu[i].noteAr,
                showHairline: i + 1 < menu.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _foodCartTemplate = r'''
// سلة الأكل: سطور الكميات وبعدها دفتر الإجماليات — مجموع
// فرعي، توصيل، ضريبة، إجمالي. كل رقم جاي من FoodPricing
// بالقرش، فاللي شايفه هو اللي هيتدفع. بيانات تجريبية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/food_domain.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<CartLine> lines = FoodSample.cart;
    final CartTotals totals = FoodPricing.totals(lines);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · السلة',
              title: '${totals.itemCount} أصناف بإجمالي '
                  '${formatEgp(totals.totalPiasters)}',
              lede: totals.freeDelivery
                  ? 'التوصيل مجاني لأن المجموع الفرعي عدى '
                        '${formatEgp(FoodPricing.freeDeliveryThresholdPiasters)}. '
                        'بيانات تجريبية.'
                  : 'التوصيل ${formatEgp(totals.deliveryPiasters)}، '
                        'ومجاني من ${formatEgp(FoodPricing.freeDeliveryThresholdPiasters)}. '
                        'بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < lines.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: lines[i].item.nameAr,
                value: formatEgp(lines[i].lineTotalPiasters),
                note: '${lines[i].quantity} × '
                    '${formatEgp(lines[i].item.pricePiasters)}',
              ),
            const SizedBox(height: 16),
            SukoonSpecimenRow(
              index: '—',
              label: 'المجموع الفرعي',
              value: formatEgp(totals.subtotalPiasters),
            ),
            SukoonSpecimenRow(
              index: '—',
              label: 'التوصيل',
              value: totals.freeDelivery
                  ? 'مجاني'
                  : formatEgp(totals.deliveryPiasters),
            ),
            SukoonSpecimenRow(
              index: '—',
              label: 'ضريبة القيمة المضافة ١٤٪',
              value: formatEgp(totals.vatPiasters),
            ),
            SukoonSpecimenRow(
              index: '—',
              label: 'الإجمالي المستحق',
              value: formatEgp(totals.totalPiasters),
              showHairline: false,
            ),
          ],
        ),
      ),
    );
  }
}
''';

const String _foodOrderTemplate = r'''
// تتبع الطلب: الخطوات الأربع بحالتها، والإجمالي نفسه من
// السلة. اربط الخطوة بحالة مطبخك الحقيقية؛ القالب ما
// بيخترعش موعد وصول. بيانات تجريبية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/food_domain.dart';

class OrderScreen extends StatelessWidget {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CartTotals totals = FoodPricing.totals(FoodSample.cart);
    const OrderStep current = FoodSample.currentStep;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الطلب',
              title: '${FoodSample.orderNumberAr}: ${current.labelAr}',
              lede: 'المستحق ${formatEgp(totals.totalPiasters)} '
                  'عند الاستلام، والتقدم '
                  '${current.progressPermille ~/ 10}.${current.progressPermille % 10}٪. '
                  'بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < OrderStep.values.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: OrderStep.values[i].labelAr,
                value: i < current.index
                    ? 'خلصت'
                    : i == current.index
                    ? 'دلوقتي'
                    : 'لسه',
                showHairline: i + 1 < OrderStep.values.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _widgetTestTemplate = r'''
// اختبار دخان مولّد مع القالب: التطبيق بيفتح والمبدّل ظاهر.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/main.dart';

void main() {
  testWidgets('__APP_AR__ بيفتح على الشاشة الرئيسية',
      (WidgetTester tester) async {
    await tester.pumpWidget(const __TYPE__App());
    await tester.pump();
    expect(find.text('__LABEL1__'), findsWidgets);
    expect(find.text('__LABEL2__'), findsWidgets);
    expect(find.text('__LABEL3__'), findsWidgets);
  });
}
''';

const Map<SukoonAppTemplateV31, String> _domainTestTemplates =
    <SukoonAppTemplateV31, String>{
      SukoonAppTemplateV31.health: _healthDomainTestTemplate,
      SukoonAppTemplateV31.travel: _travelDomainTestTemplate,
      SukoonAppTemplateV31.food: _foodDomainTestTemplate,
    };

const String _healthDomainTestTemplate = r'''
// اختبارات دومين الصحة: نسب بالألف ومتوسطات وسلسلة محسوبة
// من الأسبوع التجريبي، وجرعات بحالتها.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/health_domain.dart';

void main() {
  test('نهارده: خطوات ونوم وماء بالألف المضبوط', () {
    final DayRecord today = HealthSample.today;
    expect(today.steps, 7340);
    expect(HealthMath.stepsPermille(today), 734);
    expect(HealthMath.formatPermille(734), '73.4٪');
    // 440 × 1000 ÷ 480 = 916 بالألف (لأسفل، مش تقريب لفوق).
    expect(HealthMath.sleepPermille(today), 916);
    expect(HealthMath.waterPermille(today), 600);
    expect(HealthMath.stepsRemaining(today), 2660);
    expect(HealthMath.waterRemainingMl(today), 1000);
    expect(HealthMath.formatMinutes(440), '7 س 20 د');
  });

  test('الأسبوع: متوسط وسلسلة ومجموع ماء من الأيام نفسها', () {
    const List<DayRecord> week = HealthSample.week;
    // مجموع الخطوات 66480 على 7 أيام = 9497 (قسمة صحيحة).
    expect(HealthMath.averageSteps(week), 9497);
    expect(HealthMath.totalWaterMl(week), 15600);
    // النهارده لسه تحت الهدف، فالسلسلة منتهية بأمس: ٣ أيام.
    expect(HealthMath.stepsStreak(week), 3);
    expect(HealthMath.averageSteps(const <DayRecord>[]), 0);
  });

  test('الجرعات: اللي اتاخدت واللي جاية', () {
    const List<Dose> doses = HealthSample.doses;
    expect(HealthMath.dosesTaken(doses), 1);
    expect(HealthMath.nextDose(doses)?.nameAr, 'فيتامين د');
    expect(HealthMath.nextDose(const <Dose>[]), isNull);
  });
}
''';

const String _travelDomainTestTemplate = r'''
// اختبارات دومين السفر: ميزانية بالقرش، حصص مجموعها 10000
// نقطة أساس بالضبط، وتقسيم مسافرين بيرجع للكل.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/travel_domain.dart';

void main() {
  test('الميزانية التجريبية بالقرش', () {
    const List<BudgetLine> lines = TravelSample.budget;
    expect(TravelMath.plannedTotal(lines), 4000000);
    expect(TravelMath.spentTotal(lines), 2375050);
    expect(TravelMath.remainingTotal(lines), 1624950);
    expect(formatEgp(TravelMath.spentTotal(lines)), '23750.50 ج.م');
    expect(lines.any((BudgetLine l) => l.overspent), isFalse);
  });

  test('الحصص بنقاط الأساس مجموعها مية في المية بالضبط', () {
    final List<int> shares = TravelMath.basisPointShares(
      <int>[for (final BudgetLine l in TravelSample.budget) l.plannedPiasters],
    );
    expect(shares, <int>[4625, 3000, 875, 1500]);
    expect(shares.fold(0, (int a, int b) => a + b), 10000);
    // أوزان مش متساوية القسمة: أكبر باقي بيكمل الناقص.
    final List<int> thirds = TravelMath.basisPointShares(<int>[1, 1, 1]);
    expect(thirds.fold(0, (int a, int b) => a + b), 10000);
    expect(TravelMath.basisPointShares(<int>[0, 0]), <int>[0, 0]);
  });

  test('تقسيم المسافرين بيرجع مجموعه للمخطط قرشًا بقرش', () {
    final List<int> parts = TravelMath.splitExact(4000000, 3);
    expect(parts, <int>[1333334, 1333333, 1333333]);
    expect(parts.fold(0, (int a, int b) => a + b), 4000000);
    expect(() => TravelMath.splitExact(100, 0), throwsArgumentError);
  });

  test('التجهيز والعد التنازلي', () {
    expect(TravelMath.packingDone(TravelSample.packing), 4);
    expect(TravelMath.packingPermille(TravelSample.packing), 666);
    expect(TravelMath.daysUntil(21000, 20993), 7);
  });
}
''';

const String _foodDomainTestTemplate = r'''
// اختبارات دومين الأكل: إجماليات دقيقة بالقرش.
// السلة التجريبية: بشاميل 2×145.00 + سلطة 2×45.00 + عصير
// 60.00 = فرعي 440.00، توصيل مجاني فوق 400.00، ضريبة 14٪
// = 61.60، إجمالي 501.60 جنيه.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/food_domain.dart';

void main() {
  test('إجماليات السلة التجريبية بالقرش', () {
    final CartTotals t = FoodPricing.totals(FoodSample.cart);
    expect(t.subtotalPiasters, 44000);
    expect(t.deliveryPiasters, 0);
    expect(t.freeDelivery, isTrue);
    expect(t.vatPiasters, 6160);
    expect(t.totalPiasters, 50160);
    expect(t.itemCount, 5);
    expect(formatEgp(t.totalPiasters), '501.60 ج.م');
    expect(FoodPricing.canOrder(FoodSample.cart), isTrue);
  });

  test('تحت حد التوصيل المجاني التوصيل بيتحسب', () {
    const MenuItem soup = MenuItem(
      id: 'soup',
      nameAr: 'شوربة عدس',
      noteAr: 'مع ليمون',
      pricePiasters: 5500,
      available: true,
    );
    final CartTotals small = FoodPricing.totals(
      const <CartLine>[CartLine(item: soup, quantity: 1)],
    );
    expect(small.subtotalPiasters, 5500);
    expect(small.deliveryPiasters, 3500);
    expect(small.vatPiasters, 770);
    expect(small.totalPiasters, 9770);
  });

  test('صنف خلص أو سلة فاضية ما يتطلبوش، وخطوات التتبع', () {
    expect(FoodPricing.totals(const <CartLine>[]).totalPiasters, 0);
    expect(FoodPricing.canOrder(const <CartLine>[]), isFalse);
    final MenuItem kunafa = FoodSample.menu.last;
    expect(kunafa.available, isFalse);
    expect(
      FoodPricing.canOrder(<CartLine>[CartLine(item: kunafa, quantity: 1)]),
      isFalse,
    );
    expect(OrderStep.placed.progressPermille, 250);
    expect(FoodSample.currentStep, OrderStep.preparing);
    expect(FoodSample.currentStep.progressPermille, 500);
    expect(OrderStep.delivered.progressPermille, 1000);
  });
}
''';

const String _readmeTemplate = r'''
# __APP_AR__ (__APP_EN__)

__DESCRIPTION_AR__

مشروع Flutter مولّد من قالب سكون UI v31.0.0: ثلاث شاشات دفترية
(__LABEL1__، __LABEL2__، __LABEL3__) وملف دومين نقي
`__DOMAIN_FILE__` حساباته بأعداد صحيحة ومتغطية باختبارات.
الحزمة `__PACKAGE_ID__`، وسكون مثبّتة على إصدار `v31.0.0`
من الريبو الرسمي. البيانات اللي في الشاشات تجريبية ومكتوب
عليها كده — بدّلها ببياناتك الحقيقية.

## التشغيل من الصفر

1. فك الـZIP في مجلد فاضي.
2. ولّد مجلدات المنصة من غير ما تكتب فوق كودك:

   ```bash
   flutter create --project-name __PACKAGE__ --platforms=android,ios .
   ```

   لو سألك عن الكتابة فوق `lib/main.dart` أو `pubspec.yaml`
   ارفض — النسخ المولّدة هي المقصودة.
3. ادمج مقتطف `android/AndroidManifest.sukoon-patch.xml` في
   `android/app/src/main/AndroidManifest.xml`، ومقتطف
   `ios/Info.plist.sukoon-patch.xml` في `ios/Runner/Info.plist`.
4. الأيقونات PNG جاهزة في `android/app/src/main/res/mipmap-*/`
   وأيقونة المتجر في `store/icon-512.png`.
5. شغّل:

   ```bash
   flutter pub get
   flutter analyze
   flutter test
   flutter run
   ```

6. بناء APK للتجربة:

   ```bash
   flutter build apk --debug
   ```

   لو البناء وقع بسبب شبكة أو Gradle، ده مش نجاح متخفي:
   سجّل نص الخطأ زي ما هو وعالج سببه قبل ما تعتبر القالب
   جاهزًا.

## الشاشات والدومين

- `lib/main.dart` — جذر التطبيق بسطر `SukoonApp` والمبدّل السفلي.
- `lib/screens/` — الشاشات الثلاث، دفترية بأرقام محددة.
- `__DOMAIN_FILE__` — الحسابات النقية (تقدّم بالألف / فلوس
  بالقرش وحصص بنقاط الأساس / إجماليات سلة وخطوات طلب)
  من غير أي ويدجت.
- `test/domain_test.dart` — اختبارات الحسابات بالأرقام الدقيقة.
- `test/widget_test.dart` — اختبار دخان: التطبيق بيفتح.

## الأذونات وليه

__PERMISSIONS__

كل إذن فوق مربوط بميزة مفعّلة في القالب (`sukoon/template.json`
و`sukoon/recipe.json`). لو قفلت ميزة، شيل إذنها من المانيفست —
المتاجر بتراجع الأذونات الزايدة وبتطلب تبريرها.

## الخصوصية والأسرار

- سياسة الخصوصية: انشر صفحة سياسة خصوصية وحط رابطها هنا وفي
  بيانات المتجر وشاشة «عن التطبيق» قبل الإرسال للمراجعة.
- أي إذن حساس (كاميرا، ميكروفون، موقع) لازم يقابله نص توضيحي
  للمستخدم في iOS وشرح داخل التطبيق قبل طلب الإذن في أندرويد.
  بيانات الصحة والموقع بالذات ما تتجمعش من غير موافقة صريحة
  وسبب مكتوب للمستخدم.
- الأسرار (مفاتيح API، كلمات سر، ملفات توقيع) عمرها ما تدخل
  الكود أو الريبو؛ مرّرها وقت التشغيل بـ `--dart-define`
  أو من خزنة أسرار، و`.gitignore` المولّد بيحجب الأنواع
  الشائعة. فحص ما قبل النشر v31 بيدوّر على أشكالها الشائعة.

## قبل النشر

شغّل فحص ما قبل النشر v31 على ملفات المشروع: أسرار، أيقونات،
تثبيت مرجع سكون على `v31.0.0`، اكتمال القالب (دومين واختباره
وثلاث شاشات)، حسابات دومين بأعداد صحيحة، بيانات تجريبية
مُعلنة كتجريبية، تبرير الأذونات، نصوص الخصوصية، وتلميحات
ضد السلوب — وبيديك درجة من ١٠٠ وملاحظات عربية بإصلاحات
محددة. الفحص نصي؛ البناء والتجربة على جهاز لسه شرط قبل
الإرسال، وخطة دخان الـAPK (توليد، إنشاء، جلب، تحليل،
اختبار، بناء) لازم تعدي خطواتها كلها قبل ما تقول إن فيه APK.

## ملحوظات صادقة

- القالب مولّد كنصوص وأيقونات؛ محدش كمّله أو جرّبه على جهاز
  نيابة عنك. `flutter analyze` و`flutter test` و`flutter run`
  هم إثباتك الأول.
- سكون UI لسه مش على pub.dev؛ الاعتمادية من GitHub بـ ref
  مثبّت `v31.0.0`، فالبناء قابل للتكرار طالما الريبو متاح.
- خدمات النظام والدفع والخرائط محتاجة حساباتك ومفاتيحك
  وإعداد المنصة؛ القالب بيجهّز الشاشات والحسابات بس.
''';

// 4. Pre-publish check v31 -----------------------------------------------------

/// The verdict of [SukoonPrePublishCheckV31]: the v30 report
/// (which contains the v29/v26 reports) plus the v31 findings,
/// scored together (100 − 15/error − 5/warning − 1/info, clamped
/// — same arithmetic as v26–v30 so scores compare across versions).
@immutable
class SukoonPrePublishReportV31 {
  SukoonPrePublishReportV31({
    required this.baseReport,
    required List<SukoonPublishFinding> extraFindings,
  }) : extraFindings = List<SukoonPublishFinding>.unmodifiable(extraFindings);

  /// What the v30 check (v26 + v29 + v30 layers) found.
  final SukoonPrePublishReportV30 baseReport;

  /// Findings only the v31 layer adds.
  final List<SukoonPublishFinding> extraFindings;

  /// All findings, errors first (stable within a severity).
  List<SukoonPublishFinding> get findings {
    final List<SukoonPublishFinding> all = <SukoonPublishFinding>[
      ...baseReport.findings,
      ...extraFindings,
    ];
    all.sort(
      (SukoonPublishFinding a, SukoonPublishFinding b) =>
          a.severity.index.compareTo(b.severity.index),
    );
    return List<SukoonPublishFinding>.unmodifiable(all);
  }

  int countOf(SukoonPublishSeverity s) =>
      findings.where((SukoonPublishFinding f) => f.severity == s).length;

  int get errors => countOf(SukoonPublishSeverity.error);
  int get warnings => countOf(SukoonPublishSeverity.warning);
  int get infos => countOf(SukoonPublishSeverity.info);

  /// Template score out of 100.
  int get score {
    final int raw = 100 - errors * 15 - warnings * 5 - infos;
    return raw < 0 ? 0 : (raw > 100 ? 100 : raw);
  }

  bool get readyToPublish => errors == 0;

  /// Anti-slop code hints only (ids starting `anti-slop-`).
  List<SukoonPublishFinding> get antiSlopFindings => findings
      .where((SukoonPublishFinding f) => f.id.startsWith('anti-slop-'))
      .toList();

  String get summaryAr => readyToPublish
      ? 'جاهز للنشر من ناحية فحص v31 النصي: الدرجة $score/100، '
            'من غير أخطاء مانعة، و$warnings تنبيه و$infos ملحوظة. '
            'لسه لازم بناء وتجربة حقيقية على جهاز قبل الإرسال.'
      : 'مش جاهز للنشر: الدرجة $score/100، وفيه $errors خطأ مانع '
            'و$warnings تنبيه. صلّح الأخطاء الأول وبعدين أعد الفحص.';

  Map<String, Object?> toJson() => <String, Object?>{
    'checkVersion': sukoonTemplatesV31Version,
    'score': score,
    'readyToPublish': readyToPublish,
    'errors': errors,
    'warnings': warnings,
    'infos': infos,
    'summaryAr': summaryAr,
    'findings': findings.map((SukoonPublishFinding f) => f.toJson()).toList(),
  };
}

typedef _AddFindingV31 = void Function(
  String id,
  SukoonPublishSeverity sev,
  String titleAr,
  String detailAr,
  String fixAr, {
  String? file,
  int? line,
});

/// Pre-publish check v31: the v30 scan plus a fourth layer.
///
/// Inherited (v26 + v29 + v30): required files, Sukoon ref pinned
/// to an exact release, version consistency, placeholders, icons,
/// permission justification, privacy strings, secret shapes
/// including literal API keys, moving git refs, template
/// completeness, float-money and fake-metric hints, anti-slop
/// code hints.
///
/// Added in v31:
///  * stale v30 refs (`v30.0.0`) left in generated files after a
///    re-pin — a template that says two versions ships neither;
///  * a domain file with no exact-integer math at all (no
///    `Piasters` money and no `permille` progress) — the domain
///    is where exactness lives, so its absence is a finding;
///  * sample data not labelled as sample (no «تجريبية» anywhere
///    in domain/screens) — unlabelled sample numbers read as
///    real user data.
///
/// Pure text analysis over the maps handed in. Regex shapes catch
/// common leaks; they cannot prove a tree is clean, and no score
/// here proves the app builds — that is the APK smoke chain.
class SukoonPrePublishCheckV31 {
  const SukoonPrePublishCheckV31({
    this.expectedSukoonRef = sukoonTemplatesV31GitRef,
    this.justifiedPermissions = const <String>{},
  });

  final String expectedSukoonRef;
  final Set<String> justifiedPermissions;

  static SukoonPrePublishReportV31 checkFiles(
    Map<String, String> files, {
    String expectedSukoonRef = sukoonTemplatesV31GitRef,
    Set<String> justifiedPermissions = const <String>{},
    Iterable<String> binaryPaths = const <String>[],
  }) => SukoonPrePublishCheckV31(
    expectedSukoonRef: expectedSukoonRef,
    justifiedPermissions: justifiedPermissions,
  ).run(files, binaryPaths: binaryPaths);

  static SukoonPrePublishReportV31 checkTemplate(
    SukoonTemplateProjectV31 project,
  ) => checkFiles(project.textFiles, binaryPaths: project.iconPngs.keys);

  SukoonPrePublishReportV31 run(
    Map<String, String> files, {
    Iterable<String> binaryPaths = const <String>[],
  }) {
    final SukoonPrePublishReportV30 base = SukoonPrePublishCheckV30.checkFiles(
      files,
      expectedSukoonRef: expectedSukoonRef,
      justifiedPermissions: justifiedPermissions,
      binaryPaths: binaryPaths,
    );
    final List<SukoonPublishFinding> out = <SukoonPublishFinding>[];
    void add(
      String id,
      SukoonPublishSeverity sev,
      String titleAr,
      String detailAr,
      String fixAr, {
      String? file,
      int? line,
    }) => out.add(
      SukoonPublishFinding(
        id: id,
        severity: sev,
        titleAr: titleAr,
        detailAr: detailAr,
        fixAr: fixAr,
        file: file,
        line: line,
      ),
    );

    _checkStaleRefs(files, add);
    _checkDomainExactness(files, add);
    _checkSampleLabelling(files, add);
    return SukoonPrePublishReportV31(baseReport: base, extraFindings: out);
  }

  void _checkStaleRefs(Map<String, String> files, _AddFindingV31 add) {
    // Split literal so this file does not flag its own documentation
    // when a generated tree happens to include it.
    const String stale =
        'v30'
        '.0.0';
    for (final MapEntry<String, String> e in files.entries) {
      if (!e.key.endsWith('.dart') &&
          !e.key.endsWith('.md') &&
          !e.key.endsWith('.yaml') &&
          !e.key.endsWith('.json')) {
        continue;
      }
      final List<String> lines = e.value.split('\n');
      for (int i = 0; i < lines.length; i++) {
        if (lines[i].contains(stale)) {
          add(
            'stale-ref-v31',
            SukoonPublishSeverity.warning,
            'مرجع إصدار قديم متساب: $stale',
            'السطر ${i + 1} في ${e.key} لسه بيقول $stale '
                'والمفروض $expectedSukoonRef — نسختان في مشروع '
                'واحد يعني واحدة منهم كذب.',
            'حدّث المرجع لـ$expectedSukoonRef أو ولّد القالب من جديد.',
            file: e.key,
            line: i + 1,
          );
        }
      }
    }
  }

  void _checkDomainExactness(Map<String, String> files, _AddFindingV31 add) {
    final List<MapEntry<String, String>> domains = files.entries
        .where(
          (MapEntry<String, String> e) =>
              e.key.startsWith('lib/domain/') && e.key.endsWith('_domain.dart'),
        )
        .toList();
    for (final MapEntry<String, String> domain in domains) {
      final bool exactMoney = domain.value.contains('Piasters');
      final bool exactProgress =
          domain.value.contains('permille') ||
          domain.value.contains('Permille');
      if (!exactMoney && !exactProgress) {
        add(
          'domain-exact-v31',
          SukoonPublishSeverity.warning,
          'ملف الدومين من غير حسابات دقيقة بأعداد صحيحة',
          '${domain.key} ما فيهوش فلوس بالقرش (Piasters) ولا '
              'تقدم بالألف (permille) — الحسابات الدقيقة هي '
              'شغلانة الدومين أصلًا.',
          'انقل الفلوس لقرش صحيح والتقدم لألف صحيح، وغطيهم '
              'باختبارات أرقام صريحة.',
          file: domain.key,
        );
      }
    }
  }

  void _checkSampleLabelling(Map<String, String> files, _AddFindingV31 add) {
    final StringBuffer code = StringBuffer();
    for (final MapEntry<String, String> e in files.entries) {
      if (e.key.startsWith('lib/domain/') || e.key.startsWith('lib/screens/')) {
        code.writeln(e.value);
      }
    }
    if (code.isNotEmpty && !code.toString().contains('تجريبية')) {
      add(
        'sample-labelled-v31',
        SukoonPublishSeverity.warning,
        'بيانات العينة مش مُعلنة كتجريبية',
        'الدومين والشاشات ما فيهمش كلمة «تجريبية» — أرقام '
            'العينة هتتقرأ كأنها بيانات مستخدم حقيقية.',
        'اكتب على بيانات العينة إنها تجريبية في الدومين '
            'والشاشات، وبدّلها ببياناتك قبل النشر.',
      );
    }
  }
}

// 5. APK smoke plan / result ---------------------------------------------------

/// One stage of the real proof chain for a generated template.
enum SukoonApkSmokeStageV31 {
  generate('التوليد'),
  flutterCreate('إنشاء مجلدات المنصة'),
  pubGet('جلب الاعتماديات'),
  analyze('التحليل'),
  test('الاختبارات'),
  buildApk('بناء APK');

  const SukoonApkSmokeStageV31(this.labelAr);
  final String labelAr;
}

/// Honest per-step outcome. `blocked` means the environment
/// stopped the step (for example Java/Gradle networking refused
/// in a sandbox) — recorded with its exact failure, never a pass.
enum SukoonApkSmokeStatusV31 {
  passed('عدّت'),
  failed('وقعت'),
  blocked('اتحجبت'),
  notRun('لسه ما اشتغلتش');

  const SukoonApkSmokeStatusV31(this.labelAr);
  final String labelAr;
}

/// One recorded smoke step: stage, status, the exact command,
/// exit code when there is one, and a detail line.
@immutable
class SukoonApkSmokeStepV31 {
  const SukoonApkSmokeStepV31({
    required this.stage,
    required this.status,
    required this.command,
    this.exitCode,
    this.detailAr = '',
  });

  final SukoonApkSmokeStageV31 stage;
  final SukoonApkSmokeStatusV31 status;
  final String command;
  final int? exitCode;
  final String detailAr;

  SukoonApkSmokeStepV31 copyWith({
    SukoonApkSmokeStatusV31? status,
    int? exitCode,
    String? detailAr,
  }) => SukoonApkSmokeStepV31(
    stage: stage,
    status: status ?? this.status,
    command: command,
    exitCode: exitCode ?? this.exitCode,
    detailAr: detailAr ?? this.detailAr,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'stage': stage.name,
    'status': status.name,
    'command': command,
    'exitCode': exitCode,
    'detailAr': detailAr,
  };
}

/// The smoke plan for one template: the exact commands, in order.
/// A plan proves nothing by itself; only a result does.
@immutable
class SukoonApkSmokePlanV31 {
  const SukoonApkSmokePlanV31({
    required this.templateId,
    required this.packageName,
    required this.steps,
  });

  factory SukoonApkSmokePlanV31.forProject(SukoonTemplateProjectV31 project) {
    final String pkg = project.spec.dartPackageName;
    final String org = project.spec.packageId.split('.').take(2).join('.');
    SukoonApkSmokeStepV31 step(SukoonApkSmokeStageV31 stage, String command) =>
        SukoonApkSmokeStepV31(
          stage: stage,
          status: SukoonApkSmokeStatusV31.notRun,
          command: command,
        );
    return SukoonApkSmokePlanV31(
      templateId: project.template.id,
      packageName: pkg,
      steps: List<SukoonApkSmokeStepV31>.unmodifiable(<SukoonApkSmokeStepV31>[
        step(
          SukoonApkSmokeStageV31.generate,
          'SukoonTemplatesV31.generate(${project.template.id}) '
          '→ ${project.zipFileName}',
        ),
        step(
          SukoonApkSmokeStageV31.flutterCreate,
          'flutter create --project-name $pkg --org $org '
          '--platforms=android .',
        ),
        step(SukoonApkSmokeStageV31.pubGet, 'flutter pub get'),
        step(SukoonApkSmokeStageV31.analyze, 'flutter analyze'),
        step(SukoonApkSmokeStageV31.test, 'flutter test'),
        step(SukoonApkSmokeStageV31.buildApk, 'flutter build apk --debug'),
      ]),
    );
  }

  final String templateId;
  final String packageName;
  final List<SukoonApkSmokeStepV31> steps;

  String get summaryAr =>
      'خطة دخان APK لقالب $templateId: ${steps.length} خطوات — '
      '${steps.map((SukoonApkSmokeStepV31 s) => s.stage.labelAr).join('، ')}. '
      'الخطة لوحدها مش إثبات؛ النتيجة المسجلة هي الإثبات.';
}

/// A recorded smoke run. [apkBuilt] is true only when the build
/// step itself passed — a blocked or failed build is reported
/// as exactly that, with its failure text.
@immutable
class SukoonApkSmokeResultV31 {
  SukoonApkSmokeResultV31({
    required this.templateId,
    required List<SukoonApkSmokeStepV31> steps,
  }) : steps = List<SukoonApkSmokeStepV31>.unmodifiable(steps);

  /// A plan that has not been run at all.
  factory SukoonApkSmokeResultV31.notRun(SukoonApkSmokePlanV31 plan) =>
      SukoonApkSmokeResultV31(templateId: plan.templateId, steps: plan.steps);

  final String templateId;
  final List<SukoonApkSmokeStepV31> steps;

  SukoonApkSmokeStepV31? stepOf(SukoonApkSmokeStageV31 stage) {
    for (final SukoonApkSmokeStepV31 s in steps) {
      if (s.stage == stage) return s;
    }
    return null;
  }

  int countOf(SukoonApkSmokeStatusV31 status) =>
      steps.where((SukoonApkSmokeStepV31 s) => s.status == status).length;

  /// True only when `flutter build apk` itself passed.
  bool get apkBuilt =>
      stepOf(SukoonApkSmokeStageV31.buildApk)?.status ==
      SukoonApkSmokeStatusV31.passed;

  bool get analyzePassed =>
      stepOf(SukoonApkSmokeStageV31.analyze)?.status ==
      SukoonApkSmokeStatusV31.passed;

  bool get testsPassed =>
      stepOf(SukoonApkSmokeStageV31.test)?.status ==
      SukoonApkSmokeStatusV31.passed;

  String get summaryAr {
    final SukoonApkSmokeStepV31? build = stepOf(
      SukoonApkSmokeStageV31.buildApk,
    );
    if (apkBuilt) {
      return 'دخان APK لقالب $templateId: البناء عدّى وAPK اتبنى فعلًا '
          '(${countOf(SukoonApkSmokeStatusV31.passed)} من '
          '${steps.length} خطوات عدّت).';
    }
    final String buildState = switch (build?.status) {
      SukoonApkSmokeStatusV31.blocked => 'بناء APK اتحجب: ${build!.detailAr}',
      SukoonApkSmokeStatusV31.failed => 'بناء APK وقع: ${build!.detailAr}',
      _ => 'بناء APK لسه ما اشتغلش',
    };
    return 'دخان APK لقالب $templateId: مفيش APK مبني. $buildState '
        '(${countOf(SukoonApkSmokeStatusV31.passed)} عدّت، '
        '${countOf(SukoonApkSmokeStatusV31.failed)} وقعت، '
        '${countOf(SukoonApkSmokeStatusV31.blocked)} اتحجبت، '
        '${countOf(SukoonApkSmokeStatusV31.notRun)} لسه).';
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'templateId': templateId,
    'apkBuilt': apkBuilt,
    'summaryAr': summaryAr,
    'steps': steps.map((SukoonApkSmokeStepV31 s) => s.toJson()).toList(),
  };
}

// 6. Ledger card -----------------------------------------------------------------

/// Template ledger: the three v31 templates with file counts,
/// ZIP sizes and pre-publish scores. Solid surface, ledger rows,
/// gold seed micro only. Projects are generated by the caller.
class SukoonTemplatesCardV31 extends StatelessWidget {
  const SukoonTemplatesCardV31({
    super.key,
    required this.projects,
    this.onTemplateTap,
  });

  final List<SukoonTemplateProjectV31> projects;
  final ValueChanged<SukoonAppTemplateV31>? onTemplateTap;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'قوالب تطبيقات كاملة — v31',
                    style: _body(16, FontWeight.w800, _ink),
                  ),
                ),
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: _gold,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            Text(
              'صحة وسفر وأكل: كل قالب مشروع Flutter كامل '
              'مثبّت على $sukoonTemplatesV31GitRef، دومين بحسابات '
              'صحيحة واختبارات، أيقونات PNG، وZIP مضغوط DEFLATE.',
              style: _body(13, FontWeight.w600, _muted),
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < projects.length; i++) ...<Widget>[
              if (i > 0) const Divider(height: 1, color: _hairline),
              _TemplateRowV31(
                project: projects[i],
                onTap: onTemplateTap == null
                    ? null
                    : () => onTemplateTap!(projects[i].template),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TemplateRowV31 extends StatelessWidget {
  const _TemplateRowV31({required this.project, this.onTap});

  final SukoonTemplateProjectV31 project;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SukoonPrePublishReportV31 report = project.prePublish();
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${project.template.labelAr} — '
                    '${project.spec.appNameAr}',
                    style: _body(14.5, FontWeight.w800, _ink),
                  ),
                  Text(
                    '${project.fileCount} ملف · '
                    '${project.template.screenLabelsAr.join('، ')} · '
                    'ZIP ${(project.zipBytes.length / 1024).toStringAsFixed(0)} كيلوبايت',
                    style: _body(12.5, FontWeight.w600, _muted),
                  ),
                ],
              ),
            ),
            Text(
              '${report.score}/100',
              style: _body(
                14.5,
                FontWeight.w800,
                report.readyToPublish ? _sage : _ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
