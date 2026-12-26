// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v34 — finance / productivity full project
/// templates, the twelve-kit map registry, pre-publish check
/// v34, and an APK smoke plan/result model.
///
/// The twelve interactive kits shipped across v30–v33
/// (health/travel/food, education/finance/productivity,
/// social/commerce/media, news/sports/real-estate). Ten of
/// them already had a complete runnable project template
/// (education in v30, health/travel/food in v31,
/// social/commerce/media in v32, news/sports/real-estate in
/// v33). Finance and productivity were the two missing, so
/// v34 completes the map — [SukoonKitMapV34] lists all
/// twelve kits with their template status, 12/12:
///
///  * [SukoonAppTemplateV34.finance] — «سكون مالية»: budget,
///    ledger, savings. Money is integer piastres end to end,
///    spending is derived from the transaction ledger, budget
///    shares are largest-remainder basis points summing to
///    exactly 10000, and an overspent category is reported
///    with its exact excess.
///  * [SukoonAppTemplateV34.productivity] — «سكون إنتاجية»:
///    tasks, focus, completion. Completion is exact permille
///    both by task count and by priority weight (the weighted
///    figure is the headline), focus is logged minutes over
///    the daily goal, and overdue work is named, not hidden.
///
/// Each template: `pubspec.yaml` pinning Sukoon to `v34.0.0`,
/// `lib/main.dart` booting through `SukoonApp`, three ledger
/// screens, a pure-Dart domain file, widget + domain tests, an
/// Arabic README, Android/iOS manifest snippets, real PNG
/// icons, and the whole set as deterministic deflate ZIP bytes
/// (v26 recipe + file generator, v27 PNG icon renderer, v28
/// deflate ZIP writer — the same primitives as v29–v33).
///
/// [SukoonPrePublishCheckV34] layers on the v33 check (which
/// layers on v32/v31/v30/v29/v26) and adds v34-specific
/// findings: stale v33 refs left in generated files, a finance
/// domain whose budget shares do not state the exact-10000
/// basis-point rule, a productivity domain with no weighted
/// completion permille, and template metadata that does not
/// declare the completed 12/12 kit map.
///
/// [SukoonApkSmokePlanV34] / [SukoonApkSmokeResultV34] model the
/// real-device proof chain with honest per-step status; the
/// model never reports an APK as built unless the build step
/// passed.
///
/// Design: calm solid surfaces, glass functional only, one sage
/// accent + gold seed, Arabic line-height 1.8, no letter-spacing
/// on Arabic, no glow, no gradient text, no emoji icons, no
/// hype copy, no fake metrics. Sample data in the generated
/// screens is labelled as sample data.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart' show Divider;
import 'package:flutter/widgets.dart';

import '../v25/sukoon_bundle_studio_v25.dart';
import '../v26/sukoon_project_gen_v26.dart';
import '../v27/sukoon_project_zip_v27.dart';
import '../v28/sukoon_project_deflate_v28.dart';
import '../v33/sukoon_templates_v33.dart';

/// Version stamp for v34 template artifacts.
const String sukoonTemplatesV34Version = '34.0.0';

/// The exact Sukoon git ref generated pubspecs pin.
const String sukoonTemplatesV34GitRef = 'v34.0.0';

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
enum SukoonAppTemplateV34 {
  finance(
    id: 'finance',
    labelAr: 'تطبيق مالية',
    appNameAr: 'سكون مالية',
    appNameEn: 'Sukoon Finance',
    packageId: 'com.sukoon.finance',
    kit: SukoonProjectKit.banking,
    mediaSession: false,
    descriptionAr:
        'مالية هادية بالعربي: ميزانية ومعاملات وادخار، والفلوس '
        'بالقرش وحصص الميزانية بنقاط أساس مجموعها مية في المية '
        'بالضبط، والمصروف محسوب من سجله مش مكتوب مرتين.',
    screenLabelsAr: <String>['الميزانية', 'المعاملات', 'الادخار'],
    screenFiles: <String>[
      'lib/screens/budget_screen.dart',
      'lib/screens/ledger_screen.dart',
      'lib/screens/savings_screen.dart',
    ],
    screenClasses: <String>['BudgetScreen', 'LedgerScreen', 'SavingsScreen'],
    domainFile: 'lib/domain/finance_domain.dart',
  ),
  productivity(
    id: 'productivity',
    labelAr: 'تطبيق إنتاجية',
    appNameAr: 'سكون إنتاجية',
    appNameEn: 'Sukoon Productivity',
    packageId: 'com.sukoon.productivity',
    kit: null,
    mediaSession: false,
    descriptionAr:
        'إنتاجية هادية بالعربي: مهام وتركيز وإنجاز، والإنجاز '
        'مرجّح بوزن الأولوية وبالألف المضبوط، والمتأخر مكتوب '
        'باسمه مش مستخبي.',
    screenLabelsAr: <String>['المهام', 'التركيز', 'الإنجاز'],
    screenFiles: <String>[
      'lib/screens/tasks_screen.dart',
      'lib/screens/focus_screen.dart',
      'lib/screens/completion_screen.dart',
    ],
    screenClasses: <String>['TasksScreen', 'FocusScreen', 'CompletionScreen'],
    domainFile: 'lib/domain/productivity_domain.dart',
  );

  const SukoonAppTemplateV34({
    required this.id,
    required this.labelAr,
    required this.appNameAr,
    required this.appNameEn,
    required this.packageId,
    required this.kit,
    required this.mediaSession,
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

  /// The v26 recipe kit this template selects, when a real kit
  /// matches the domain. Finance selects the banking kit (the
  /// same honest match the v29 wallet template made);
  /// productivity has no v26 glass kit, so it ships ledger
  /// screens only — no kit under a false name.
  final SukoonProjectKit? kit;

  /// Whether the recipe enables the media-session bundle
  /// (playback controls / background audio permissions).
  final bool mediaSession;
  final String descriptionAr;

  /// Bottom-switcher labels, screen files, and screen classes,
  /// in switcher order.
  final List<String> screenLabelsAr;
  final List<String> screenFiles;
  final List<String> screenClasses;

  /// Pure-Dart domain file (exact-piastre / permille math).
  final String domainFile;

  /// The v26 recipe this template is generated from. Callers
  /// may pass their own spec to rename the app; the template
  /// still owns the screens and domain.
  SukoonProjectRecipeSpec get recipe => SukoonProjectRecipeSpec(
    appNameAr: appNameAr,
    appNameEn: appNameEn,
    packageId: packageId,
    kits: <SukoonProjectKit>[if (kit != null) kit!],
    descriptionAr: descriptionAr,
    island: true,
    notifications: true,
    mediaSession: mediaSession,
  );

  static SukoonAppTemplateV34? byId(String id) {
    for (final SukoonAppTemplateV34 t in values) {
      if (t.id == id) return t;
    }
    return null;
  }
}

// 2. The twelve-kit map -------------------------------------------------------

/// One row of the kit map: an interactive kit, the release
/// that shipped it, and the full project template that
/// completes it (id + the release that shipped the template).
@immutable
class SukoonKitMapEntryV34 {
  const SukoonKitMapEntryV34({
    required this.kitId,
    required this.labelAr,
    required this.kitVersion,
    required this.templateId,
    required this.templateVersion,
  });

  /// Stable kit id (`health`, `finance`, `real-estate`, …).
  final String kitId;
  final String labelAr;

  /// Release that shipped the interactive kit (`30.0.0` …).
  final String kitVersion;

  /// Template id in its catalogue, or null while a kit has no
  /// full project template yet. In v34 no entry is null.
  final String? templateId;

  /// Release that shipped the template, or null with
  /// [templateId].
  final String? templateVersion;

  bool get hasTemplate => templateId != null;

  /// True when this template is one of the two v34 additions
  /// that completed the map.
  bool get completedInV34 => templateVersion == sukoonTemplatesV34Version;

  String get statusAr =>
      hasTemplate ? 'قالب كامل من v$templateVersion' : 'لسه من غير قالب كامل';

  Map<String, Object?> toJson() => <String, Object?>{
    'kitId': kitId,
    'labelAr': labelAr,
    'kitVersion': kitVersion,
    'templateId': templateId,
    'templateVersion': templateVersion,
    'hasTemplate': hasTemplate,
  };
}

/// The registry of all twelve interactive kits and their full
/// project templates. Before v34 this map stood at 10/12 —
/// finance and productivity had kits (v31) but no template.
/// With the two v34 templates it is complete: 12/12, stated
/// as counts and exact permille, never as a rounded compliment.
abstract final class SukoonKitMapV34 {
  /// All twelve kits in kit-release order (v30, v31, v32,
  /// v33), each with the template that completes it.
  static const List<SukoonKitMapEntryV34> entries = <SukoonKitMapEntryV34>[
    // v30 kits — templates followed in v31.
    SukoonKitMapEntryV34(
      kitId: 'health',
      labelAr: 'الصحة',
      kitVersion: '30.0.0',
      templateId: 'health',
      templateVersion: '31.0.0',
    ),
    SukoonKitMapEntryV34(
      kitId: 'travel',
      labelAr: 'السفر',
      kitVersion: '30.0.0',
      templateId: 'travel',
      templateVersion: '31.0.0',
    ),
    SukoonKitMapEntryV34(
      kitId: 'food',
      labelAr: 'الطعام',
      kitVersion: '30.0.0',
      templateId: 'food',
      templateVersion: '31.0.0',
    ),
    // v31 kits — education's template predates its kit (v30);
    // finance and productivity are completed by v34, here.
    SukoonKitMapEntryV34(
      kitId: 'education',
      labelAr: 'التعليم',
      kitVersion: '31.0.0',
      templateId: 'education',
      templateVersion: '30.0.0',
    ),
    SukoonKitMapEntryV34(
      kitId: 'finance',
      labelAr: 'المالية',
      kitVersion: '31.0.0',
      templateId: 'finance',
      templateVersion: sukoonTemplatesV34Version,
    ),
    SukoonKitMapEntryV34(
      kitId: 'productivity',
      labelAr: 'الإنتاجية',
      kitVersion: '31.0.0',
      templateId: 'productivity',
      templateVersion: sukoonTemplatesV34Version,
    ),
    // v32 kits — templates in the same release.
    SukoonKitMapEntryV34(
      kitId: 'social',
      labelAr: 'التواصل',
      kitVersion: '32.0.0',
      templateId: 'social',
      templateVersion: '32.0.0',
    ),
    SukoonKitMapEntryV34(
      kitId: 'commerce',
      labelAr: 'التجارة',
      kitVersion: '32.0.0',
      templateId: 'commerce',
      templateVersion: '32.0.0',
    ),
    SukoonKitMapEntryV34(
      kitId: 'media',
      labelAr: 'الميديا',
      kitVersion: '32.0.0',
      templateId: 'media',
      templateVersion: '32.0.0',
    ),
    // v33 kits — templates in the same release.
    SukoonKitMapEntryV34(
      kitId: 'news',
      labelAr: 'الأخبار',
      kitVersion: '33.0.0',
      templateId: 'news',
      templateVersion: '33.0.0',
    ),
    SukoonKitMapEntryV34(
      kitId: 'sports',
      labelAr: 'الرياضة',
      kitVersion: '33.0.0',
      templateId: 'sports',
      templateVersion: '33.0.0',
    ),
    SukoonKitMapEntryV34(
      kitId: 'real-estate',
      labelAr: 'العقارات',
      kitVersion: '33.0.0',
      templateId: 'real-estate',
      templateVersion: '33.0.0',
    ),
  ];

  static int get totalKits => entries.length;

  static int get templatedKits =>
      entries.where((SukoonKitMapEntryV34 e) => e.hasTemplate).length;

  static List<SukoonKitMapEntryV34> get missingTemplates => entries
      .where((SukoonKitMapEntryV34 e) => !e.hasTemplate)
      .toList(growable: false);

  /// True only when every kit has a full project template.
  static bool get isComplete => totalKits == 12 && templatedKits == totalKits;

  /// Coverage in exact permille: 12 of 12 is 1000, stated
  /// plainly; a partial map would floor, never round up.
  static int get coveragePermille =>
      totalKits <= 0 ? 0 : templatedKits * 1000 ~/ totalKits;

  /// `12/12` — the form generated metadata declares.
  static String get coverageLabel => '$templatedKits/$totalKits';

  static SukoonKitMapEntryV34? byKitId(String kitId) {
    for (final SukoonKitMapEntryV34 e in entries) {
      if (e.kitId == kitId) return e;
    }
    return null;
  }

  static String get summaryAr => isComplete
      ? 'خريطة الكيتس كاملة: $coverageLabel — كل كيت من الاثني '
            'عشر له قالب مشروع كامل، والمالية والإنتاجية '
            'اكتملوا في v34.'
      : 'خريطة الكيتس $coverageLabel: لسه '
            '${missingTemplates.map((SukoonKitMapEntryV34 e) => e.labelAr).join('، ')} '
            'من غير قالب كامل.';

  static Map<String, Object?> toJson() => <String, Object?>{
    'mapVersion': sukoonTemplatesV34Version,
    'totalKits': totalKits,
    'templatedKits': templatedKits,
    'coverage': coverageLabel,
    'coveragePermille': coveragePermille,
    'isComplete': isComplete,
    'entries': entries.map((SukoonKitMapEntryV34 e) => e.toJson()).toList(),
  };
}

// 3. Generated template project -----------------------------------------------

/// One generated v34 template: text files, real PNG icons, and
/// the deflate ZIP of the whole set under a root folder.
@immutable
class SukoonTemplateProjectV34 {
  SukoonTemplateProjectV34({
    required this.template,
    required this.spec,
    required Map<String, String> textFiles,
    required Map<String, Uint8List> iconPngs,
    required this.zipResult,
  }) : textFiles = Map<String, String>.unmodifiable(textFiles),
       iconPngs = Map<String, Uint8List>.unmodifiable(iconPngs);

  final SukoonAppTemplateV34 template;
  final SukoonProjectRecipeSpec spec;

  /// Path → text, in apply order (pubspec → code → domain →
  /// screens → tests → platform snippets → spec → docs).
  final Map<String, String> textFiles;

  /// Path → PNG bytes (Android mipmaps + 512 store icon).
  final Map<String, Uint8List> iconPngs;

  /// The whole project packed by the v28 deflate ZIP writer.
  final SukoonDeflateZipResult zipResult;

  Uint8List get zipBytes => zipResult.zipBytes;
  String get zipFileName => '${spec.dartPackageName}-sukoon-v34.zip';
  int get fileCount => textFiles.length + iconPngs.length;

  int get totalTextBytes => textFiles.values.fold<int>(
    0,
    (int sum, String t) => sum + utf8.encode(t).length,
  );

  String get summaryAr =>
      'قالب ${template.labelAr} «${spec.appNameAr}»: $fileCount ملف '
      '(${textFiles.length} نصي و${iconPngs.length} أيقونة PNG)، '
      'ثلاث شاشات دفترية وملف دومين ${template.domainFile}، '
      'وسكون مثبّتة على $sukoonTemplatesV34GitRef، وخريطة '
      'الكيتس ${SukoonKitMapV34.coverageLabel}. '
      '${zipResult.summaryAr}.';

  /// Runs the v34 pre-publish check over this exact file set.
  SukoonPrePublishReportV34 prePublish() =>
      SukoonPrePublishCheckV34.checkTemplate(this);

  /// The APK smoke plan for this project (commands only;
  /// running them is the caller's step, recorded in a result).
  SukoonApkSmokePlanV34 get smokePlan => SukoonApkSmokePlanV34.forProject(this);
}

/// Generates [SukoonTemplateProjectV34]s. Deterministic and
/// side-effect free, exactly like the v29–v33 generators:
/// writing files, `flutter create`, and compiling are the
/// caller's steps.
class SukoonTemplatesV34 {
  const SukoonTemplatesV34._();

  static SukoonTemplateProjectV34 generateFinance({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV34.finance, spec: spec);

  static SukoonTemplateProjectV34 generateProductivity({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV34.productivity, spec: spec);

  static List<SukoonTemplateProjectV34> generateAll() =>
      <SukoonTemplateProjectV34>[
        for (final SukoonAppTemplateV34 t in SukoonAppTemplateV34.values)
          generate(t),
      ];

  static SukoonTemplateProjectV34 generate(
    SukoonAppTemplateV34 template, {
    SukoonProjectRecipeSpec? spec,
  }) {
    final SukoonProjectRecipeSpec effective = spec ?? template.recipe;
    effective.validate();

    // Base file set from the v26 generator, re-pinned to
    // v34.0.0 the same way v29–v33 re-pinned to their refs.
    // main.dart, the widget test and the README are replaced
    // below; domain, screens and the domain test are added.
    final SukoonGeneratedProject base =
        SukoonFlutterProjectGenerator.generateFrom(effective);
    final Map<String, String> files = <String, String>{
      for (final MapEntry<String, String> e in base.files.entries)
        e.key: e.value
            .replaceAll('v26.0.0', sukoonTemplatesV34GitRef)
            .replaceAll('26.0.0', sukoonTemplatesV34Version),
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
        '${const JsonEncoder.withIndent('  ').convert(<String, Object?>{'template': template.id, 'labelAr': template.labelAr, 'sukoonVersion': sukoonTemplatesV34Version, 'sukoonGitRef': sukoonTemplatesV34GitRef, 'domainFile': template.domainFile, 'screens': template.screenFiles, 'appNameAr': effective.appNameAr, 'packageId': effective.packageId, 'kitMapCoverage': SukoonKitMapV34.coverageLabel})}\n';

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
    return SukoonTemplateProjectV34(
      template: template,
      spec: effective,
      textFiles: files,
      iconPngs: icons,
      zipResult: zip,
    );
  }

  static String _fill(
    String source,
    SukoonAppTemplateV34 template,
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
    SukoonAppTemplateV34 template,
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

// 4. Generated sources ---------------------------------------------------------
// Raw templates with __TOKEN__ placeholders. The generated code
// is ledger editorial: SukoonEditorialHeader + SukoonSpecimenRow,
// solid surfaces, sample data labelled as sample data, exact
// integer arithmetic in the domain files. No letter-spacing on
// Arabic, no gradient text, no emoji icons, no hype copy — the
// pre-publish check scans for exactly those and must pass clean.

const String _mainTemplate = r'''
// __APP_AR__ — تطبيق مولّد من قالب سكون UI v34.0.0.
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

const Map<SukoonAppTemplateV34, String> _domainTemplates =
    <SukoonAppTemplateV34, String>{
      SukoonAppTemplateV34.finance: _financeDomainTemplate,
      SukoonAppTemplateV34.productivity: _productivityDomainTemplate,
    };

const String _financeDomainTemplate = r'''
// دومين المالية: الفلوس بالقرش (عدد صحيح) من أول سطر لآخر
// سطر — مفيش عدد عشري جنب الفلوس. المصروف بيتحسب من سجل
// المعاملات مش مكتوب مرتين، وحصص الميزانية بنقاط الأساس
// (basis points) بأكبر باقي ومجموعها 10000 بالضبط — مية في
// المية، مش 99.9 — والفئة اللي عدّت مخططها بتتقال بزيادتها
// بالقرش، مش بتتخفي.

/// فئة ميزانية: المخطط لها في الشهر، بالقرش.
class BudgetCategory {
  const BudgetCategory({
    required this.id,
    required this.labelAr,
    required this.plannedPiasters,
  });

  final String id;
  final String labelAr;
  final int plannedPiasters;
}

/// معاملة في السجل. kind هي income أو expense، والمبلغ
/// بالقرش وموجب دايمًا — الاتجاه من kind مش من إشارة.
/// categoryId بيربط المصروف بفئته؛ من غير فئة بيتحسب لوحده
/// ومعلن، مش بيضيع.
class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.labelAr,
    required this.kind,
    required this.amountPiasters,
    required this.dateLabelAr,
    this.categoryId,
  });

  final String id;
  final String labelAr;
  final String kind;
  final int amountPiasters;
  final String dateLabelAr;
  final String? categoryId;

  bool get isIncome => kind == 'income';

  /// المبلغ بإشارته: الدخل موجب والمصروف سالب، بالقرش.
  int get signedPiasters => isIncome ? amountPiasters : -amountPiasters;
}

/// سطر ميزانية محسوب: الفئة ومصروفها من السجل وحصتها من
/// المخطط ومن المصروف بنقاط الأساس. spentPermille ممكن يعدي
/// 1000 — دي إشارة الزيادة الصريحة، وoverspendPiasters
/// الزيادة نفسها بالقرش.
class BudgetLine {
  const BudgetLine({
    required this.category,
    required this.spentPiasters,
    required this.plannedShareBasisPoints,
    required this.spentShareBasisPoints,
  });

  final BudgetCategory category;
  final int spentPiasters;
  final int plannedShareBasisPoints;
  final int spentShareBasisPoints;

  int get plannedPiasters => category.plannedPiasters;
  int get remainingPiasters => plannedPiasters - spentPiasters;
  bool get isOverspent => spentPiasters > plannedPiasters;
  int get overspendPiasters =>
      isOverspent ? spentPiasters - plannedPiasters : 0;
  int get spentPermille =>
      FinanceMath.permille(spentPiasters, plannedPiasters);
}

/// هدف ادخار: الباقي وشهور الوصول بأعداد صحيحة.
class SavingsGoal {
  const SavingsGoal({
    required this.labelAr,
    required this.targetPiasters,
    required this.savedPiasters,
    required this.monthlyPiasters,
  });

  final String labelAr;
  final int targetPiasters;
  final int savedPiasters;
  final int monthlyPiasters;

  int get progressPermille =>
      FinanceMath.permille(savedPiasters, targetPiasters);

  int get remainingPiasters =>
      savedPiasters >= targetPiasters ? 0 : targetPiasters - savedPiasters;

  bool get reached => targetPiasters > 0 && savedPiasters >= targetPiasters;

  /// شهور الوصول مقربة لفوق؛ null لو مفيش مساهمة شهرية
  /// والهدف لسه ما اتحققش — ما بنخترعش تاريخ.
  int? get monthsToGoal {
    if (reached) return 0;
    if (monthlyPiasters <= 0) return null;
    return (remainingPiasters + monthlyPiasters - 1) ~/ monthlyPiasters;
  }
}

/// حسابات المالية، كلها أعداد صحيحة.
abstract final class FinanceMath {
  /// بالألف: الجزء × 1000 ÷ الكل (قسمة صحيحة لأسفل، فالتقدم
  /// عمره ما بيتلّمع لفوق).
  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  /// حصص بنقاط الأساس بأكبر باقي: المجموع 10000 بالضبط طول
  /// ما مجموع الأوزان موجب، وأصفار لو مش موجب. نقطة الباقي
  /// بتروح لأكبر كسر، والتعادل للأسبق في الترتيب — حتمية.
  static List<int> basisPointShares(List<int> weights) {
    final int total = weights.fold(0, (int s, int w) => s + w);
    if (total <= 0) return List<int>.filled(weights.length, 0);
    final List<int> shares = <int>[
      for (final int w in weights) w * 10000 ~/ total,
    ];
    int leftover = 10000 - shares.fold(0, (int s, int v) => s + v);
    final List<int> order = List<int>.generate(weights.length, (int i) => i)
      ..sort((int a, int b) {
        final int ra = weights[a] * 10000 % total;
        final int rb = weights[b] * 10000 % total;
        if (ra != rb) return rb.compareTo(ra);
        return a.compareTo(b);
      });
    for (final int i in order) {
      if (leftover <= 0) break;
      shares[i] += 1;
      leftover -= 1;
    }
    return shares;
  }

  static int incomePiasters(List<LedgerEntry> entries) => entries
      .where((LedgerEntry e) => e.isIncome)
      .fold(0, (int s, LedgerEntry e) => s + e.amountPiasters);

  static int expensePiasters(List<LedgerEntry> entries) => entries
      .where((LedgerEntry e) => !e.isIncome)
      .fold(0, (int s, LedgerEntry e) => s + e.amountPiasters);

  /// الرصيد: الدخل ناقص المصروف، من السجل نفسه.
  static int balancePiasters(List<LedgerEntry> entries) =>
      incomePiasters(entries) - expensePiasters(entries);

  /// اللي اتبقى من الدخل بالألف.
  static int keptPermille(List<LedgerEntry> entries) =>
      permille(balancePiasters(entries), incomePiasters(entries));

  static int plannedPiasters(List<BudgetCategory> categories) =>
      categories.fold(0, (int s, BudgetCategory c) => s + c.plannedPiasters);

  /// دخل مش موزع على فئات: الدخل ناقص المخطط، بالقرش.
  static int unallocatedPiasters(
    List<BudgetCategory> categories,
    List<LedgerEntry> entries,
  ) => incomePiasters(entries) - plannedPiasters(categories);

  static int spentForPiasters(List<LedgerEntry> entries, String categoryId) =>
      entries
          .where(
            (LedgerEntry e) => !e.isIncome && e.categoryId == categoryId,
          )
          .fold(0, (int s, LedgerEntry e) => s + e.amountPiasters);

  /// مصروف من غير فئة معروفة: بيتحسب ومعلن، مش بيضيع.
  static int uncategorisedPiasters(
    List<BudgetCategory> categories,
    List<LedgerEntry> entries,
  ) {
    final Set<String> known = <String>{
      for (final BudgetCategory c in categories) c.id,
    };
    return entries
        .where(
          (LedgerEntry e) =>
              !e.isIncome &&
              (e.categoryId == null || !known.contains(e.categoryId)),
        )
        .fold(0, (int s, LedgerEntry e) => s + e.amountPiasters);
  }

  /// سطور الميزانية: مصروف كل فئة من السجل، وحصص المخطط
  /// والمصروف بنقاط الأساس — كل مجموعة مجموعها 10000.
  static List<BudgetLine> budgetLines(
    List<BudgetCategory> categories,
    List<LedgerEntry> entries,
  ) {
    final List<int> spent = <int>[
      for (final BudgetCategory c in categories)
        spentForPiasters(entries, c.id),
    ];
    final List<int> plannedShares = basisPointShares(<int>[
      for (final BudgetCategory c in categories) c.plannedPiasters,
    ]);
    final List<int> spentShares = basisPointShares(spent);
    return <BudgetLine>[
      for (int i = 0; i < categories.length; i++)
        BudgetLine(
          category: categories[i],
          spentPiasters: spent[i],
          plannedShareBasisPoints: plannedShares[i],
          spentShareBasisPoints: spentShares[i],
        ),
    ];
  }

  static List<BudgetLine> overspentLines(List<BudgetLine> lines) =>
      lines.where((BudgetLine l) => l.isOverspent).toList();

  static int totalOverspendPiasters(List<BudgetLine> lines) => lines.fold(
    0,
    (int s, BudgetLine l) => s + l.overspendPiasters,
  );

  /// نقاط الأساس كنسبة: 3237 تبقى "32.37٪" و540 تبقى "5.40٪".
  static String formatBasisPoints(int basisPoints) =>
      '${basisPoints ~/ 100}.${(basisPoints % 100).toString().padLeft(2, '0')}٪';

  /// بالألف كنسبة بعشرية واحدة: 278 تبقى "27.8٪".
  static String formatPermille(int permille) =>
      '${permille ~/ 10}.${permille % 10}٪';
}

/// قرش لصيغة جنيه: 891300 تبقى "8913.00 ج.م" والسالب بإشارته.
String formatEgp(int piasters) {
  final int abs = piasters.abs();
  final String sign = piasters < 0 ? '-' : '';
  return '$sign${abs ~/ 100}.${(abs % 100).toString().padLeft(2, '0')} ج.م';
}

/// بيانات تجريبية للعرض — شهر كامل: دخل 32000 ج.م، مخطط
/// 27800، مصروف 23087 بالضبط، وفئة الترفيه زايدة 220 ج.م عن
/// مخططها ومعلنة كزيادة. بدّلها بسجلك الحقيقي.
abstract final class FinanceSample {
  static const String monthLabelAr = 'ديسمبر ٢٠٢٦';

  static const List<BudgetCategory> categories = <BudgetCategory>[
    BudgetCategory(id: 'housing', labelAr: 'السكن', plannedPiasters: 900000),
    BudgetCategory(id: 'food', labelAr: 'الأكل والبيت', plannedPiasters: 700000),
    BudgetCategory(id: 'transport', labelAr: 'المواصلات', plannedPiasters: 250000),
    BudgetCategory(id: 'bills', labelAr: 'الفواتير', plannedPiasters: 180000),
    BudgetCategory(id: 'leisure', labelAr: 'الترفيه والكتب', plannedPiasters: 150000),
    BudgetCategory(id: 'savings', labelAr: 'الادخار', plannedPiasters: 600000),
  ];

  static const List<LedgerEntry> entries = <LedgerEntry>[
    LedgerEntry(id: 'tx-salary', labelAr: 'راتب ديسمبر', kind: 'income', amountPiasters: 3200000, dateLabelAr: '١ ديسمبر'),
    LedgerEntry(id: 'tx-rent', labelAr: 'إيجار الشقة', kind: 'expense', amountPiasters: 900000, dateLabelAr: '١ ديسمبر', categoryId: 'housing'),
    LedgerEntry(id: 'tx-savings', labelAr: 'تحويل لصندوق الطوارئ', kind: 'expense', amountPiasters: 600000, dateLabelAr: '٢ ديسمبر', categoryId: 'savings'),
    LedgerEntry(id: 'tx-groceries', labelAr: 'طلبات البيت الأسبوعية', kind: 'expense', amountPiasters: 235050, dateLabelAr: '٥ ديسمبر', categoryId: 'food'),
    LedgerEntry(id: 'tx-market', labelAr: 'خضار ولحوم من السوق', kind: 'expense', amountPiasters: 118025, dateLabelAr: '١٢ ديسمبر', categoryId: 'food'),
    LedgerEntry(id: 'tx-fuel', labelAr: 'بنزين العربية', kind: 'expense', amountPiasters: 64000, dateLabelAr: '٨ ديسمبر', categoryId: 'transport'),
    LedgerEntry(id: 'tx-metro', labelAr: 'اشتراك مترو ومواصلات', kind: 'expense', amountPiasters: 42050, dateLabelAr: '٣ ديسمبر', categoryId: 'transport'),
    LedgerEntry(id: 'tx-electric', labelAr: 'فاتورة الكهرباء', kind: 'expense', amountPiasters: 112575, dateLabelAr: '١٥ ديسمبر', categoryId: 'bills'),
    LedgerEntry(id: 'tx-internet', labelAr: 'الإنترنت المنزلي', kind: 'expense', amountPiasters: 65000, dateLabelAr: '١٠ ديسمبر', categoryId: 'bills'),
    LedgerEntry(id: 'tx-cinema', labelAr: 'سينما مع العيلة', kind: 'expense', amountPiasters: 78000, dateLabelAr: '١٩ ديسمبر', categoryId: 'leisure'),
    LedgerEntry(id: 'tx-books', labelAr: 'كتب من معرض الكتاب', kind: 'expense', amountPiasters: 94000, dateLabelAr: '٢٢ ديسمبر', categoryId: 'leisure'),
  ];

  static const SavingsGoal goal = SavingsGoal(
    labelAr: 'صندوق الطوارئ',
    targetPiasters: 9000000,
    savedPiasters: 5475000,
    monthlyPiasters: 600000,
  );
}
''';

const String _productivityDomainTemplate = r'''
// دومين الإنتاجية: الإنجاز بالألف (permille) المضبوط بطريقتين
// وبيتعرضوا الاتنين — بالعدد وبوزن الأولوية — عشان خلاص
// المهمة العاجلة مش زي خلاص الخفيفة، والوزن معلن مش مخفي.
// التركيز دقائق مسجلة على هدف اليوم، والمتأخر مكتوب باسمه.

/// أولوية المهمة ووزنها الصحيح في حساب الإنجاز المرجّح.
enum TaskPriority {
  urgent('عاجلة', 4),
  high('عالية', 3),
  normal('عادية', 2),
  low('منخفضة', 1);

  const TaskPriority(this.labelAr, this.weight);
  final String labelAr;
  final int weight;
}

/// عمود اللوحة. الترتيب هو المشوار: لسه، شغالة، خلصت.
enum TaskColumn {
  pending('لسه'),
  doing('شغالة'),
  done('خلصت');

  const TaskColumn(this.labelAr);
  final String labelAr;
}

/// مهمة على اللوحة. dueInDays صفر يعني النهارده، والسالب
/// يعني متأخرة بعدد أيامه.
class TaskItem {
  const TaskItem({
    required this.id,
    required this.titleAr,
    required this.noteAr,
    required this.priority,
    required this.column,
    required this.estimateMinutes,
    required this.dueInDays,
  });

  final String id;
  final String titleAr;
  final String noteAr;
  final TaskPriority priority;
  final TaskColumn column;
  final int estimateMinutes;
  final int dueInDays;

  bool get isDone => column == TaskColumn.done;
  bool get isOverdue => !isDone && dueInDays < 0;

  String get dueLabelAr {
    if (isDone) return 'خلصت';
    if (dueInDays < 0) return 'متأخرة ${-dueInDays} يوم';
    if (dueInDays == 0) return 'النهارده';
    if (dueInDays == 1) return 'بكره';
    return 'بعد $dueInDays أيام';
  }
}

/// جلسة تركيز: مخطط ومسجل فعليًا. المسجل هو اللي بيتحسب —
/// الجلسة اللي لسه ما بدأتش مسجلها صفر، مش مخططها.
class FocusSession {
  const FocusSession({
    required this.id,
    required this.labelAr,
    required this.plannedMinutes,
    this.loggedMinutes = 0,
    this.completed = false,
  });

  final String id;
  final String labelAr;
  final int plannedMinutes;
  final int loggedMinutes;
  final bool completed;

  int get remainingMinutes =>
      plannedMinutes - loggedMinutes < 0 ? 0 : plannedMinutes - loggedMinutes;
}

/// حسابات الإنتاجية، كلها أعداد صحيحة.
abstract final class ProductivityMath {
  /// بالألف: الجزء × 1000 ÷ الكل (قسمة صحيحة لأسفل — مهمتين
  /// من تلاتة 666 بالألف، عمرها ما تبقى 667 تلميعًا).
  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  static int countIn(List<TaskItem> tasks, TaskColumn column) =>
      tasks.where((TaskItem t) => t.column == column).length;

  static int doneCount(List<TaskItem> tasks) =>
      countIn(tasks, TaskColumn.done);

  /// الإنجاز بالعدد: اللي خلص × 1000 ÷ الكل.
  static int completionPermille(List<TaskItem> tasks) =>
      permille(doneCount(tasks), tasks.length);

  static int totalWeight(List<TaskItem> tasks) =>
      tasks.fold(0, (int s, TaskItem t) => s + t.priority.weight);

  static int doneWeight(List<TaskItem> tasks) => tasks
      .where((TaskItem t) => t.isDone)
      .fold(0, (int s, TaskItem t) => s + t.priority.weight);

  /// الإنجاز المرجّح بوزن الأولوية: وزن اللي خلص × 1000 ÷
  /// الوزن الكلي. ده الرقم الرئيسي، وبالعدد جنبه للمقارنة.
  static int weightedCompletionPermille(List<TaskItem> tasks) =>
      permille(doneWeight(tasks), totalWeight(tasks));

  static int overdueCount(List<TaskItem> tasks) =>
      tasks.where((TaskItem t) => t.isOverdue).length;

  /// دقائق الشغل الباقي تقديريًا: اللي لسه واللي شغال بس.
  static int openEstimateMinutes(List<TaskItem> tasks) => tasks
      .where((TaskItem t) => !t.isDone)
      .fold(0, (int s, TaskItem t) => s + t.estimateMinutes);

  /// المهمة الجاية: أعلى أولوية مفتوحة، والأقرب استحقاقًا
  /// الأول، والشغالة قبل اللي لسه عند التعادل. null لو
  /// الكل خلص — ما بنخترعش مهمة.
  static TaskItem? nextTask(List<TaskItem> tasks) {
    final List<TaskItem> open = tasks
        .where((TaskItem t) => !t.isDone)
        .toList();
    if (open.isEmpty) return null;
    open.sort((TaskItem a, TaskItem b) {
      final int byWeight = b.priority.weight.compareTo(a.priority.weight);
      if (byWeight != 0) return byWeight;
      final int byDue = a.dueInDays.compareTo(b.dueInDays);
      if (byDue != 0) return byDue;
      return a.column.index.compareTo(b.column.index);
    });
    return open.first;
  }

  static int focusLoggedMinutes(List<FocusSession> sessions) =>
      sessions.fold(0, (int s, FocusSession f) => s + f.loggedMinutes);

  static int focusPlannedMinutes(List<FocusSession> sessions) =>
      sessions.fold(0, (int s, FocusSession f) => s + f.plannedMinutes);

  static int completedSessions(List<FocusSession> sessions) =>
      sessions.where((FocusSession f) => f.completed).length;

  /// التركيز بالألف من هدف اليوم بالدقائق.
  static int focusPermille(List<FocusSession> sessions, int goalMinutes) =>
      permille(focusLoggedMinutes(sessions), goalMinutes);

  static int focusRemainingMinutes(
    List<FocusSession> sessions,
    int goalMinutes,
  ) {
    final int left = goalMinutes - focusLoggedMinutes(sessions);
    return left < 0 ? 0 : left;
  }

  /// بالألف كنسبة بعشرية واحدة: 333 تبقى "33.3٪".
  static String formatPermille(int permille) =>
      '${permille ~/ 10}.${permille % 10}٪';

  /// دقائق بصيغة ساعة: 180 تبقى "3 س" و95 تبقى "1 س 35 د".
  static String formatMinutes(int minutes) {
    final int h = minutes ~/ 60;
    final int m = minutes % 60;
    if (h == 0) return '$m د';
    if (m == 0) return '$h س';
    return '$h س $m د';
  }
}

/// بيانات تجريبية للعرض — لوحة يوم: 8 مهام خلصت 3 (375
/// بالألف بالعدد و333 بوزن الأولوية)، مهمة متأخرة، وتركيز
/// 95 من 150 دقيقة. بدّلها بلوحتك الحقيقية.
abstract final class ProductivitySample {
  static const String dayLabelAr = 'السبت ٢٦ ديسمبر';
  static const int focusGoalMinutes = 150;

  static const List<TaskItem> tasks = <TaskItem>[
    TaskItem(id: 'task-review', titleAr: 'مراجعة عرض العميل', noteAr: 'النسخة الأخيرة قبل اجتماع بكره', priority: TaskPriority.urgent, column: TaskColumn.pending, estimateMinutes: 45, dueInDays: 0),
    TaskItem(id: 'task-invoice', titleAr: 'إصدار فاتورة ديسمبر', noteAr: 'بالبنود المتفق عليها في العقد', priority: TaskPriority.high, column: TaskColumn.pending, estimateMinutes: 30, dueInDays: 1),
    TaskItem(id: 'task-files', titleAr: 'ترتيب ملفات المشروع', noteAr: 'أرشفة النسخ القديمة من مجلد التسليم', priority: TaskPriority.normal, column: TaskColumn.pending, estimateMinutes: 20, dueInDays: 3),
    TaskItem(id: 'task-report', titleAr: 'تقرير الأسبوع للفريق', noteAr: 'أرقام المبيعات وملاحظات العملاء', priority: TaskPriority.high, column: TaskColumn.doing, estimateMinutes: 60, dueInDays: 0),
    TaskItem(id: 'task-reply', titleAr: 'الرد على بريد المورّد', noteAr: 'تأكيد موعد التسليم وسعر الشحن', priority: TaskPriority.normal, column: TaskColumn.doing, estimateMinutes: 25, dueInDays: -1),
    TaskItem(id: 'task-backup', titleAr: 'نسخة احتياطية لقاعدة البيانات', noteAr: 'اتعملت واتحقق من استعادتها', priority: TaskPriority.urgent, column: TaskColumn.done, estimateMinutes: 15, dueInDays: 0),
    TaskItem(id: 'task-meeting', titleAr: 'اجتماع متابعة الصباح', noteAr: 'نقاطه مكتوبة في دفتر الفريق', priority: TaskPriority.normal, column: TaskColumn.done, estimateMinutes: 30, dueInDays: 0),
    TaskItem(id: 'task-desk', titleAr: 'تنظيف المكتب والأدراج', noteAr: 'ربع ساعة آخر اليوم', priority: TaskPriority.low, column: TaskColumn.done, estimateMinutes: 15, dueInDays: 0),
  ];

  static const List<FocusSession> sessions = <FocusSession>[
    FocusSession(id: 'focus-morning', labelAr: 'تركيز الصباح: التقرير', plannedMinutes: 50, loggedMinutes: 50, completed: true),
    FocusSession(id: 'focus-midday', labelAr: 'تركيز الظهر: مراجعة العرض', plannedMinutes: 45, loggedMinutes: 45, completed: true),
    FocusSession(id: 'focus-evening', labelAr: 'تركيز المساء: الفاتورة', plannedMinutes: 25),
  ];
}
''';

const Map<SukoonAppTemplateV34, List<String>> _screenTemplates =
    <SukoonAppTemplateV34, List<String>>{
      SukoonAppTemplateV34.finance: <String>[
        _financeBudgetTemplate,
        _financeLedgerTemplate,
        _financeSavingsTemplate,
      ],
      SukoonAppTemplateV34.productivity: <String>[
        _productivityTasksTemplate,
        _productivityFocusTemplate,
        _productivityCompletionTemplate,
      ],
    };

const String _financeBudgetTemplate = r'''
// ميزانية المالية: دفتر هادئ — كل فئة سطر بمصروفها المحسوب
// من السجل وحصتها بنقاط الأساس، والزايدة عن مخططها مكتوبة
// بزيادتها. البيانات تجريبية (FinanceSample) لحد ما تربط
// سجلك الحقيقي.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/finance_domain.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<LedgerEntry> entries = FinanceSample.entries;
    final List<BudgetLine> lines = FinanceMath.budgetLines(
      FinanceSample.categories,
      entries,
    );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الميزانية · ${FinanceSample.monthLabelAr}',
              title: 'المتبقي ${formatEgp(FinanceMath.balancePiasters(entries))}',
              lede: 'دخل ${formatEgp(FinanceMath.incomePiasters(entries))} '
                  'ومصروف ${formatEgp(FinanceMath.expensePiasters(entries))}، '
                  'واتبقى ${FinanceMath.formatPermille(FinanceMath.keptPermille(entries))} '
                  'من الدخل. حصص المخطط مجموعها مية في المية '
                  'بالضبط. بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < lines.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: lines[i].category.labelAr,
                value: '${formatEgp(lines[i].spentPiasters)} من '
                    '${formatEgp(lines[i].plannedPiasters)}',
                note: 'حصة المخطط '
                    '${FinanceMath.formatBasisPoints(lines[i].plannedShareBasisPoints)} '
                    '· اتصرف ${FinanceMath.formatPermille(lines[i].spentPermille)}'
                    '${lines[i].isOverspent ? ' · زيادة ${formatEgp(lines[i].overspendPiasters)} عن المخطط' : ' · باقي ${formatEgp(lines[i].remainingPiasters)}'}',
                showHairline: i + 1 < lines.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _financeLedgerTemplate = r'''
// معاملات المالية: السجل نفسه سطر سطر، بإشارة كل مبلغ
// وفئته — المصروف في شاشة الميزانية محسوب من هنا، مش رقم
// تاني مكتوب على جنب. البيانات تجريبية (FinanceSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/finance_domain.dart';

class LedgerScreen extends StatelessWidget {
  const LedgerScreen({super.key});

  String _categoryAr(String? id) {
    for (final BudgetCategory c in FinanceSample.categories) {
      if (c.id == id) return c.labelAr;
    }
    return 'من غير فئة';
  }

  @override
  Widget build(BuildContext context) {
    const List<LedgerEntry> entries = FinanceSample.entries;
    final int uncategorised = FinanceMath.uncategorisedPiasters(
      FinanceSample.categories,
      entries,
    );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · المعاملات',
              title: '${entries.length} معاملة في السجل',
              lede: uncategorised == 0
                  ? 'كل مصروف مربوط بفئته، ومفيش حاجة من غير '
                        'فئة. بيانات تجريبية.'
                  : 'مصروف من غير فئة ${formatEgp(uncategorised)} '
                        'معلن لوحده. بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < entries.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: entries[i].labelAr,
                value: formatEgp(entries[i].signedPiasters),
                note: '${entries[i].dateLabelAr} · '
                    '${entries[i].isIncome ? 'دخل' : _categoryAr(entries[i].categoryId)}',
                showHairline: i + 1 < entries.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _financeSavingsTemplate = r'''
// ادخار المالية: هدف بصندوقه وباقيه وشهور وصوله، وملخص
// المخطط وغير الموزع — كلها بالقرش من ملف الدومين.
// البيانات تجريبية (FinanceSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/finance_domain.dart';

class SavingsScreen extends StatelessWidget {
  const SavingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const SavingsGoal goal = FinanceSample.goal;
    final int? months = goal.monthsToGoal;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الادخار',
              title: '${goal.labelAr}: '
                  '${FinanceMath.formatPermille(goal.progressPermille)}',
              lede: 'اتجمع ${formatEgp(goal.savedPiasters)} من '
                  '${formatEgp(goal.targetPiasters)}. بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            SukoonSpecimenRow(
              index: '٠١',
              label: 'الباقي للهدف',
              value: formatEgp(goal.remainingPiasters),
              note: goal.reached ? 'الهدف اتحقق' : 'لسه بيتبني شهر بشهر',
            ),
            SukoonSpecimenRow(
              index: '٠٢',
              label: 'المساهمة الشهرية',
              value: formatEgp(goal.monthlyPiasters),
              note: months == null
                  ? 'من غير مساهمة مفيش تاريخ وصول نخترعه'
                  : 'الوصول بعد $months شهور على المعدل ده',
            ),
            SukoonSpecimenRow(
              index: '٠٣',
              label: 'دخل مش موزع على فئات',
              value: formatEgp(
                FinanceMath.unallocatedPiasters(
                  FinanceSample.categories,
                  FinanceSample.entries,
                ),
              ),
              note: 'المخطط كله '
                  '${formatEgp(FinanceMath.plannedPiasters(FinanceSample.categories))} '
                  'من دخل الشهر',
              showHairline: false,
            ),
          ],
        ),
      ),
    );
  }
}
''';

const String _productivityTasksTemplate = r'''
// مهام الإنتاجية: اللوحة دفتر هادئ — كل مهمة سطر بأولويتها
// وعمودها واستحقاقها، والمتأخرة مكتوبة متأخرة. البيانات
// تجريبية (ProductivitySample) لحد ما تربط لوحتك الحقيقية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/productivity_domain.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<TaskItem> tasks = ProductivitySample.tasks;
    final TaskItem? next = ProductivityMath.nextTask(tasks);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · المهام · ${ProductivitySample.dayLabelAr}',
              title: 'خلصت ${ProductivityMath.doneCount(tasks)} من '
                  '${tasks.length} مهام',
              lede: next == null
                  ? 'اللوحة كلها خلصت. بيانات تجريبية.'
                  : 'الجاية: ${next.titleAr} (${next.priority.labelAr}، '
                        '${next.dueLabelAr}). متأخر '
                        '${ProductivityMath.overdueCount(tasks)}. '
                        'بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < tasks.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: tasks[i].titleAr,
                value: '${tasks[i].column.labelAr} · ${tasks[i].dueLabelAr}',
                note: '${tasks[i].priority.labelAr} · تقديريًا '
                    '${ProductivityMath.formatMinutes(tasks[i].estimateMinutes)} '
                    '· ${tasks[i].noteAr}',
                showHairline: i + 1 < tasks.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _productivityFocusTemplate = r'''
// تركيز الإنتاجية: جلسات اليوم ومسجلها الفعلي على هدف
// اليوم — الجلسة اللي لسه ما بدأتش مسجلها صفر، مش مخططها.
// البيانات تجريبية (ProductivitySample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/productivity_domain.dart';

class FocusScreen extends StatelessWidget {
  const FocusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<FocusSession> sessions = ProductivitySample.sessions;
    const int goal = ProductivitySample.focusGoalMinutes;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · التركيز',
              title: '${ProductivityMath.formatMinutes(ProductivityMath.focusLoggedMinutes(sessions))} '
                  'من ${ProductivityMath.formatMinutes(goal)}',
              lede: 'التركيز '
                  '${ProductivityMath.formatPermille(ProductivityMath.focusPermille(sessions, goal))} '
                  'من هدف اليوم، وباقي '
                  '${ProductivityMath.formatMinutes(ProductivityMath.focusRemainingMinutes(sessions, goal))}. '
                  'بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < sessions.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: sessions[i].labelAr,
                value: '${ProductivityMath.formatMinutes(sessions[i].loggedMinutes)} '
                    'من ${ProductivityMath.formatMinutes(sessions[i].plannedMinutes)}',
                note: sessions[i].completed
                    ? 'خلصت'
                    : 'لسه — باقي ${ProductivityMath.formatMinutes(sessions[i].remainingMinutes)} '
                          'من مخططها',
                showHairline: i + 1 < sessions.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _productivityCompletionTemplate = r'''
// إنجاز الإنتاجية: الرقم الرئيسي مرجّح بوزن الأولوية
// وبالألف المضبوط، وبالعدد جنبه للمقارنة — الاتنين معلنين
// عشان الفرق بينهم هو الحكاية. البيانات تجريبية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/productivity_domain.dart';

class CompletionScreen extends StatelessWidget {
  const CompletionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<TaskItem> tasks = ProductivitySample.tasks;
    final int weighted = ProductivityMath.weightedCompletionPermille(tasks);
    final int byCount = ProductivityMath.completionPermille(tasks);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الإنجاز',
              title: 'مرجّحًا ${ProductivityMath.formatPermille(weighted)}',
              lede: 'وزن اللي خلص ${ProductivityMath.doneWeight(tasks)} '
                  'من ${ProductivityMath.totalWeight(tasks)}، وبالعدد '
                  '${ProductivityMath.formatPermille(byCount)}. '
                  'بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            SukoonSpecimenRow(
              index: '٠١',
              label: 'اللوحة بأعمدتها',
              value: 'لسه ${ProductivityMath.countIn(tasks, TaskColumn.pending)} · '
                  'شغالة ${ProductivityMath.countIn(tasks, TaskColumn.doing)} · '
                  'خلصت ${ProductivityMath.countIn(tasks, TaskColumn.done)}',
              note: 'متأخر ${ProductivityMath.overdueCount(tasks)} '
                  'ومكتوب باسمه في شاشة المهام',
            ),
            SukoonSpecimenRow(
              index: '٠٢',
              label: 'الشغل الباقي تقديريًا',
              value: ProductivityMath.formatMinutes(
                ProductivityMath.openEstimateMinutes(tasks),
              ),
              note: 'مجموع تقديرات اللي لسه واللي شغال بس',
            ),
            SukoonSpecimenRow(
              index: '٠٣',
              label: 'جلسات التركيز المخلّصة',
              value: '${ProductivityMath.completedSessions(ProductivitySample.sessions)} '
                  'من ${ProductivitySample.sessions.length}',
              note: 'المسجل الفعلي هو اللي بيتحسب، مش المخطط',
              showHairline: false,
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

const Map<SukoonAppTemplateV34, String> _domainTestTemplates =
    <SukoonAppTemplateV34, String>{
      SukoonAppTemplateV34.finance: _financeDomainTestTemplate,
      SukoonAppTemplateV34.productivity: _productivityDomainTestTemplate,
    };

const String _financeDomainTestTemplate = r'''
// اختبارات دومين المالية: فلوس بالقرش وحصص نقاط أساس
// مجموعها 10000 بالضبط وزيادة معلنة، من البيانات التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/finance_domain.dart';

void main() {
  test('الشهر التجريبي: دخل ومصروف ورصيد بالقرش', () {
    const List<LedgerEntry> entries = FinanceSample.entries;
    expect(FinanceMath.incomePiasters(entries), 3200000);
    expect(FinanceMath.expensePiasters(entries), 2308700);
    expect(FinanceMath.balancePiasters(entries), 891300);
    expect(formatEgp(891300), '8913.00 ج.م');
    // اتبقى 891300 من 3200000 يعني 278 بالألف (لأسفل).
    expect(FinanceMath.keptPermille(entries), 278);
    expect(FinanceMath.formatPermille(278), '27.8٪');
    // المخطط 2780000 وغير الموزع 420000 قرش.
    expect(FinanceMath.plannedPiasters(FinanceSample.categories), 2780000);
    expect(
      FinanceMath.unallocatedPiasters(FinanceSample.categories, entries),
      420000,
    );
    expect(
      FinanceMath.uncategorisedPiasters(FinanceSample.categories, entries),
      0,
    );
  });

  test('حصص الميزانية بنقاط الأساس مجموعها 10000 بالضبط', () {
    final List<BudgetLine> lines = FinanceMath.budgetLines(
      FinanceSample.categories,
      FinanceSample.entries,
    );
    final List<int> plannedShares = <int>[
      for (final BudgetLine l in lines) l.plannedShareBasisPoints,
    ];
    final List<int> spentShares = <int>[
      for (final BudgetLine l in lines) l.spentShareBasisPoints,
    ];
    // سكن وأكل ومواصلات وفواتير وترفيه وادخار، بأكبر باقي.
    expect(plannedShares, <int>[3237, 2518, 899, 648, 540, 2158]);
    expect(spentShares, <int>[3898, 1529, 460, 769, 745, 2599]);
    expect(plannedShares.fold(0, (int s, int v) => s + v), 10000);
    expect(spentShares.fold(0, (int s, int v) => s + v), 10000);
    expect(FinanceMath.formatBasisPoints(3237), '32.37٪');
    // أوزان محرجة: تلاتة متساويين ما بيجمعوش 9999.
    expect(FinanceMath.basisPointShares(<int>[1, 1, 1]),
        <int>[3334, 3333, 3333]);
    expect(FinanceMath.basisPointShares(<int>[0, 0]), <int>[0, 0]);
    expect(FinanceMath.basisPointShares(<int>[]), <int>[]);
  });

  test('الترفيه زايد بزيادته المعلنة، والهدف بشهوره', () {
    final List<BudgetLine> lines = FinanceMath.budgetLines(
      FinanceSample.categories,
      FinanceSample.entries,
    );
    // الترفيه: صرف 172000 من مخطط 150000 — زيادة 22000 قرش
    // و1146 بالألف، فوق المية بصراحة.
    final BudgetLine leisure = lines[4];
    expect(leisure.spentPiasters, 172000);
    expect(leisure.isOverspent, isTrue);
    expect(leisure.overspendPiasters, 22000);
    expect(leisure.spentPermille, 1146);
    expect(FinanceMath.overspentLines(lines), hasLength(1));
    expect(FinanceMath.totalOverspendPiasters(lines), 22000);
    // الأكل: 353075 من 700000 يعني 504 بالألف.
    expect(lines[1].spentPiasters, 353075);
    expect(lines[1].spentPermille, 504);
    // صندوق الطوارئ: 5475000 من 9000000 يعني 608 بالألف،
    // والباقي 3525000 على 600000 شهريًا يعني 6 شهور.
    const SavingsGoal goal = FinanceSample.goal;
    expect(goal.progressPermille, 608);
    expect(goal.remainingPiasters, 3525000);
    expect(goal.monthsToGoal, 6);
    expect(goal.reached, isFalse);
  });
}
''';

const String _productivityDomainTestTemplate = r'''
// اختبارات دومين الإنتاجية: إنجاز مرجّح بوزن الأولوية
// وبالألف المضبوط وتركيز بالدقائق، من البيانات التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/productivity_domain.dart';

void main() {
  test('الإنجاز: بالعدد 375 ومرجّحًا 333 بالألف', () {
    const List<TaskItem> tasks = ProductivitySample.tasks;
    expect(tasks, hasLength(8));
    expect(ProductivityMath.doneCount(tasks), 3);
    expect(ProductivityMath.countIn(tasks, TaskColumn.pending), 3);
    expect(ProductivityMath.countIn(tasks, TaskColumn.doing), 2);
    // بالعدد: 3 من 8 يعني 375 بالألف.
    expect(ProductivityMath.completionPermille(tasks), 375);
    // بالوزن: اللي خلص وزنه 7 (عاجلة 4 وعادية 2 ومنخفضة 1)
    // من كلي 21 يعني 333 بالألف — أقل من بالعدد لأن العاجلة
    // لسه مفتوحة، وده الفرق المعلن.
    expect(ProductivityMath.totalWeight(tasks), 21);
    expect(ProductivityMath.doneWeight(tasks), 7);
    expect(ProductivityMath.weightedCompletionPermille(tasks), 333);
    expect(ProductivityMath.formatPermille(333), '33.3٪');
    // لوحة فاضية ما بتوقعش الحساب ولا بتخترع إنجاز.
    expect(ProductivityMath.weightedCompletionPermille(<TaskItem>[]), 0);
    expect(ProductivityMath.completionPermille(<TaskItem>[]), 0);
  });

  test('المتأخر والباقي والمهمة الجاية بالاسم', () {
    const List<TaskItem> tasks = ProductivitySample.tasks;
    // الرد على المورّد متأخر يوم وهو الوحيد.
    expect(ProductivityMath.overdueCount(tasks), 1);
    expect(tasks[4].isOverdue, isTrue);
    expect(tasks[4].dueLabelAr, 'متأخرة 1 يوم');
    // الباقي تقديريًا: 45+30+20+60+25 = 180 دقيقة.
    expect(ProductivityMath.openEstimateMinutes(tasks), 180);
    expect(ProductivityMath.formatMinutes(180), '3 س');
    // الجاية أعلى أولوية مفتوحة: مراجعة عرض العميل العاجلة.
    expect(ProductivityMath.nextTask(tasks)?.id, 'task-review');
    // كلها خلصت يعني مفيش جاية.
    expect(
      ProductivityMath.nextTask(<TaskItem>[tasks[5], tasks[6]]),
      isNull,
    );
  });

  test('التركيز: 95 مسجلة من هدف 150 يعني 633 بالألف', () {
    const List<FocusSession> sessions = ProductivitySample.sessions;
    expect(ProductivityMath.focusLoggedMinutes(sessions), 95);
    expect(ProductivityMath.focusPlannedMinutes(sessions), 120);
    expect(ProductivityMath.completedSessions(sessions), 2);
    expect(
      ProductivityMath.focusPermille(
        sessions,
        ProductivitySample.focusGoalMinutes,
      ),
      633,
    );
    expect(
      ProductivityMath.focusRemainingMinutes(
        sessions,
        ProductivitySample.focusGoalMinutes,
      ),
      55,
    );
    expect(ProductivityMath.formatMinutes(95), '1 س 35 د');
    // جلسة المساء لسه ما بدأتش: مسجلها صفر وباقيها مخططها.
    expect(sessions[2].loggedMinutes, 0);
    expect(sessions[2].remainingMinutes, 25);
  });
}
''';

const String _readmeTemplate = r'''
# __APP_AR__ (__APP_EN__)

__DESCRIPTION_AR__

مشروع Flutter مولّد من قالب سكون UI v34.0.0: ثلاث شاشات دفترية
(__LABEL1__، __LABEL2__، __LABEL3__) وملف دومين نقي
`__DOMAIN_FILE__` حساباته بأعداد صحيحة ومتغطية باختبارات.
الحزمة `__PACKAGE_ID__`، وسكون مثبّتة على إصدار `v34.0.0`
من الريبو الرسمي. البيانات اللي في الشاشات تجريبية ومكتوب
عليها كده — بدّلها ببياناتك الحقيقية. القالب ده واحد من
القالبين اللي كمّلوا خريطة كيتس سكون الاثني عشر: 12/12.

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
- `__DOMAIN_FILE__` — الحسابات النقية (فلوس بالقرش وحصص
  ميزانية بنقاط أساس مجموعها مية في المية بالضبط وزيادة
  معلنة / إنجاز مرجّح بوزن الأولوية وبالألف وتركيز
  بالدقائق) من غير أي ويدجت.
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
  بيانات المالية والمهام بالذات ما تتجمعش من غير موافقة
  صريحة وسبب مكتوب للمستخدم.
- أرقام الميزانية والادخار في القالب بيانات تجريبية معلنة؛
  قبل أي عرض حقيقي اتأكد من أرقامك من مصدرها، وما تقدّمش
  توقع ادخار على إنه ضمان.
- أوزان الأولوية في حساب الإنجاز المرجّح معلنة في الدومين
  (عاجلة 4 وعالية 3 وعادية 2 ومنخفضة 1)؛ لو غيّرتها غيّر
  اختباراتها معاها عشان الرقم يفضل صادق.
- الأسرار (مفاتيح API، كلمات سر، ملفات توقيع) عمرها ما تدخل
  الكود أو الريبو؛ مرّرها وقت التشغيل بـ `--dart-define`
  أو من خزنة أسرار، و`.gitignore` المولّد بيحجب الأنواع
  الشائعة. فحص ما قبل النشر v34 بيدوّر على أشكالها الشائعة.

## قبل النشر

شغّل فحص ما قبل النشر v34 على ملفات المشروع: أسرار، أيقونات،
تثبيت مرجع سكون على `v34.0.0`، اكتمال القالب (دومين واختباره
وثلاث شاشات)، حسابات دومين بأعداد صحيحة (حصص نقاط أساس
مجموعها 10000 في المالية وإنجاز مرجّح بالألف في الإنتاجية)،
بيانات تجريبية مُعلنة كتجريبية، إعلان اكتمال خريطة الكيتس
12/12 في بيانات القالب، تبرير الأذونات، نصوص الخصوصية،
وتلميحات ضد السلوب — وبيديك درجة من ١٠٠ وملاحظات عربية
بإصلاحات محددة. الفحص نصي؛ البناء والتجربة على جهاز لسه
شرط قبل الإرسال، وخطة دخان الـAPK (توليد، إنشاء، جلب،
تحليل، اختبار، بناء) لازم تعدي خطواتها كلها قبل ما تقول
إن فيه APK.

## ملحوظات صادقة

- القالب مولّد كنصوص وأيقونات؛ محدش كمّله أو جرّبه على جهاز
  نيابة عنك. `flutter analyze` و`flutter test` و`flutter run`
  هم إثباتك الأول.
- سكون UI لسه مش على pub.dev؛ الاعتمادية من GitHub بـ ref
  مثبّت `v34.0.0`، فالبناء قابل للتكرار طالما الريبو متاح.
- خدمات البنوك والمزامنة والإشعارات المدفوعة محتاجة حساباتك
  ومفاتيحك وإعداد المنصة؛ القالب بيجهّز الشاشات والحسابات بس.
''';

// 5. Pre-publish check v34 -----------------------------------------------------

/// The verdict of [SukoonPrePublishCheckV34]: the v33 report
/// (which contains the v32/v31/v30/v29/v26 reports) plus the
/// v34 findings, scored together (100 − 15/error − 5/warning −
/// 1/info, clamped — same arithmetic as v26–v33 so scores
/// compare across versions).
@immutable
class SukoonPrePublishReportV34 {
  SukoonPrePublishReportV34({
    required this.baseReport,
    required List<SukoonPublishFinding> extraFindings,
  }) : extraFindings = List<SukoonPublishFinding>.unmodifiable(extraFindings);

  /// What the v33 check (v26 + v29 + v30 + v31 + v32 + v33
  /// layers) found.
  final SukoonPrePublishReportV33 baseReport;

  /// Findings only the v34 layer adds.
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
      ? 'جاهز للنشر من ناحية فحص v34 النصي: الدرجة $score/100، '
            'من غير أخطاء مانعة، و$warnings تنبيه و$infos ملحوظة. '
            'لسه لازم بناء وتجربة حقيقية على جهاز قبل الإرسال.'
      : 'مش جاهز للنشر: الدرجة $score/100، وفيه $errors خطأ مانع '
            'و$warnings تنبيه. صلّح الأخطاء الأول وبعدين أعد الفحص.';

  Map<String, Object?> toJson() => <String, Object?>{
    'checkVersion': sukoonTemplatesV34Version,
    'score': score,
    'readyToPublish': readyToPublish,
    'errors': errors,
    'warnings': warnings,
    'infos': infos,
    'kitMapCoverage': SukoonKitMapV34.coverageLabel,
    'summaryAr': summaryAr,
    'findings': findings.map((SukoonPublishFinding f) => f.toJson()).toList(),
  };
}

typedef _AddFindingV34 = void Function(
  String id,
  SukoonPublishSeverity sev,
  String titleAr,
  String detailAr,
  String fixAr, {
  String? file,
  int? line,
});

/// Pre-publish check v34: the v33 scan plus a seventh layer.
///
/// Inherited (v26 + v29 + v30 + v31 + v32 + v33): required
/// files, Sukoon ref pinned to an exact release, version
/// consistency, placeholders, icons, permission justification,
/// privacy strings, secret shapes including literal API keys,
/// moving git refs, template completeness, float-money and
/// fake-metric hints, anti-slop code hints, stale-ref and
/// domain-exactness and sample-labelling checks.
///
/// Added in v34:
///  * stale v33 refs (`v33.0.0`) left in generated files after a
///    re-pin — a template that says two versions ships neither;
///  * a finance domain whose budget shares do not state the
///    exact rule (no `basisPointShares` summing to `10000`) —
///    a budget split that adds to 99.9% is a finding, and so
///    is one that never states how it adds up;
///  * a productivity domain with no weighted completion
///    (`weightedCompletionPermille`) — count-only completion
///    hides which work actually finished;
///  * template metadata (`sukoon/template.json`) that does not
///    declare the completed kit map (`12/12`) — the two v34
///    templates exist to complete it, so their metadata says so.
///
/// Pure text analysis over the maps handed in. Regex shapes catch
/// common leaks; they cannot prove a tree is clean, and no score
/// here proves the app builds — that is the APK smoke chain.
class SukoonPrePublishCheckV34 {
  const SukoonPrePublishCheckV34({
    this.expectedSukoonRef = sukoonTemplatesV34GitRef,
    this.justifiedPermissions = const <String>{},
  });

  final String expectedSukoonRef;
  final Set<String> justifiedPermissions;

  static SukoonPrePublishReportV34 checkFiles(
    Map<String, String> files, {
    String expectedSukoonRef = sukoonTemplatesV34GitRef,
    Set<String> justifiedPermissions = const <String>{},
    Iterable<String> binaryPaths = const <String>[],
  }) => SukoonPrePublishCheckV34(
    expectedSukoonRef: expectedSukoonRef,
    justifiedPermissions: justifiedPermissions,
  ).run(files, binaryPaths: binaryPaths);

  static SukoonPrePublishReportV34 checkTemplate(
    SukoonTemplateProjectV34 project,
  ) => checkFiles(project.textFiles, binaryPaths: project.iconPngs.keys);

  SukoonPrePublishReportV34 run(
    Map<String, String> files, {
    Iterable<String> binaryPaths = const <String>[],
  }) {
    final SukoonPrePublishReportV33 base = SukoonPrePublishCheckV33.checkFiles(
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
    _checkFinanceBasisPoints(files, add);
    _checkProductivityWeighted(files, add);
    _checkKitMapDeclared(files, add);
    return SukoonPrePublishReportV34(baseReport: base, extraFindings: out);
  }

  void _checkStaleRefs(Map<String, String> files, _AddFindingV34 add) {
    // Split literal so this file does not flag its own documentation
    // when a generated tree happens to include it.
    const String stale =
        'v33'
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
            'stale-ref-v34',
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

  void _checkFinanceBasisPoints(Map<String, String> files, _AddFindingV34 add) {
    final String? domain = files['lib/domain/finance_domain.dart'];
    if (domain == null) return;
    if (!domain.contains('basisPointShares') || !domain.contains('10000')) {
      add(
        'finance-basis-points-v34',
        SukoonPublishSeverity.warning,
        'حصص الميزانية مش معلنة بنقاط أساس مجموعها 10000',
        'lib/domain/finance_domain.dart ما بيقولش قاعدة '
            'basisPointShares اللي مجموعها 10000 بالضبط — '
            'تقسيمة ميزانية بتجمع 99.9٪ أو مش معلنة أصلًا '
            'هتتقرأ كأنها دقيقة وهي مش كده.',
        'احسب الحصص بأكبر باقي بنقاط الأساس وغطي مجموع '
            'الـ10000 باختبار صريح.',
        file: 'lib/domain/finance_domain.dart',
      );
    }
  }

  void _checkProductivityWeighted(
    Map<String, String> files,
    _AddFindingV34 add,
  ) {
    final String? domain = files['lib/domain/productivity_domain.dart'];
    if (domain == null) return;
    if (!domain.contains('weightedCompletionPermille')) {
      add(
        'productivity-weighted-v34',
        SukoonPublishSeverity.warning,
        'الإنجاز مش مرجّح بوزن الأولوية',
        'lib/domain/productivity_domain.dart ما فيهوش '
            'weightedCompletionPermille — الإنجاز بالعدد بس '
            'بيخبي أنهي شغل خلص فعلًا: العاجلة مش زي الخفيفة.',
        'احسب الإنجاز المرجّح بوزن الأولوية وبالألف المضبوط، '
            'واعرضه جنب الإنجاز بالعدد.',
        file: 'lib/domain/productivity_domain.dart',
      );
    }
  }

  void _checkKitMapDeclared(Map<String, String> files, _AddFindingV34 add) {
    final String? meta = files['sukoon/template.json'];
    if (meta == null) return;
    if (!meta.contains(SukoonKitMapV34.coverageLabel)) {
      add(
        'kit-map-v34',
        SukoonPublishSeverity.warning,
        'بيانات القالب مش معلنة اكتمال خريطة الكيتس',
        'sukoon/template.json ما بيقولش إن خريطة الكيتس '
            '${SukoonKitMapV34.coverageLabel} — قالبا المالية '
            'والإنتاجية موجودين عشان يكملوها، وبياناتهم لازم '
            'تقول كده.',
        'ولّد القالب من جديد أو ضيف kitMapCoverage بقيمة '
            '${SukoonKitMapV34.coverageLabel} لبيانات القالب.',
        file: 'sukoon/template.json',
      );
    }
  }
}

// 6. APK smoke plan / result ---------------------------------------------------

/// One stage of the real proof chain for a generated template.
enum SukoonApkSmokeStageV34 {
  generate('التوليد'),
  flutterCreate('إنشاء مجلدات المنصة'),
  pubGet('جلب الاعتماديات'),
  analyze('التحليل'),
  test('الاختبارات'),
  buildApk('بناء APK');

  const SukoonApkSmokeStageV34(this.labelAr);
  final String labelAr;
}

/// Honest per-step outcome. `blocked` means the environment
/// stopped the step (for example Java/Gradle networking refused
/// in a sandbox) — recorded with its exact failure, never a pass.
enum SukoonApkSmokeStatusV34 {
  passed('عدّت'),
  failed('وقعت'),
  blocked('اتحجبت'),
  notRun('لسه ما اشتغلتش');

  const SukoonApkSmokeStatusV34(this.labelAr);
  final String labelAr;
}

/// One recorded smoke step: stage, status, the exact command,
/// exit code when there is one, and a detail line.
@immutable
class SukoonApkSmokeStepV34 {
  const SukoonApkSmokeStepV34({
    required this.stage,
    required this.status,
    required this.command,
    this.exitCode,
    this.detailAr = '',
  });

  final SukoonApkSmokeStageV34 stage;
  final SukoonApkSmokeStatusV34 status;
  final String command;
  final int? exitCode;
  final String detailAr;

  SukoonApkSmokeStepV34 copyWith({
    SukoonApkSmokeStatusV34? status,
    int? exitCode,
    String? detailAr,
  }) => SukoonApkSmokeStepV34(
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
class SukoonApkSmokePlanV34 {
  const SukoonApkSmokePlanV34({
    required this.templateId,
    required this.packageName,
    required this.steps,
  });

  factory SukoonApkSmokePlanV34.forProject(SukoonTemplateProjectV34 project) {
    final String pkg = project.spec.dartPackageName;
    final String org = project.spec.packageId.split('.').take(2).join('.');
    SukoonApkSmokeStepV34 step(SukoonApkSmokeStageV34 stage, String command) =>
        SukoonApkSmokeStepV34(
          stage: stage,
          status: SukoonApkSmokeStatusV34.notRun,
          command: command,
        );
    return SukoonApkSmokePlanV34(
      templateId: project.template.id,
      packageName: pkg,
      steps: List<SukoonApkSmokeStepV34>.unmodifiable(<SukoonApkSmokeStepV34>[
        step(
          SukoonApkSmokeStageV34.generate,
          'SukoonTemplatesV34.generate(${project.template.id}) '
          '→ ${project.zipFileName}',
        ),
        step(
          SukoonApkSmokeStageV34.flutterCreate,
          'flutter create --project-name $pkg --org $org '
          '--platforms=android .',
        ),
        step(SukoonApkSmokeStageV34.pubGet, 'flutter pub get'),
        step(SukoonApkSmokeStageV34.analyze, 'flutter analyze'),
        step(SukoonApkSmokeStageV34.test, 'flutter test'),
        step(SukoonApkSmokeStageV34.buildApk, 'flutter build apk --debug'),
      ]),
    );
  }

  final String templateId;
  final String packageName;
  final List<SukoonApkSmokeStepV34> steps;

  String get summaryAr =>
      'خطة دخان APK لقالب $templateId: ${steps.length} خطوات — '
      '${steps.map((SukoonApkSmokeStepV34 s) => s.stage.labelAr).join('، ')}. '
      'الخطة لوحدها مش إثبات؛ النتيجة المسجلة هي الإثبات.';
}

/// A recorded smoke run. [apkBuilt] is true only when the build
/// step itself passed — a blocked or failed build is reported
/// as exactly that, with its failure text.
@immutable
class SukoonApkSmokeResultV34 {
  SukoonApkSmokeResultV34({
    required this.templateId,
    required List<SukoonApkSmokeStepV34> steps,
  }) : steps = List<SukoonApkSmokeStepV34>.unmodifiable(steps);

  /// A plan that has not been run at all.
  factory SukoonApkSmokeResultV34.notRun(SukoonApkSmokePlanV34 plan) =>
      SukoonApkSmokeResultV34(templateId: plan.templateId, steps: plan.steps);

  final String templateId;
  final List<SukoonApkSmokeStepV34> steps;

  SukoonApkSmokeStepV34? stepOf(SukoonApkSmokeStageV34 stage) {
    for (final SukoonApkSmokeStepV34 s in steps) {
      if (s.stage == stage) return s;
    }
    return null;
  }

  int countOf(SukoonApkSmokeStatusV34 status) =>
      steps.where((SukoonApkSmokeStepV34 s) => s.status == status).length;

  /// True only when `flutter build apk` itself passed.
  bool get apkBuilt =>
      stepOf(SukoonApkSmokeStageV34.buildApk)?.status ==
      SukoonApkSmokeStatusV34.passed;

  bool get analyzePassed =>
      stepOf(SukoonApkSmokeStageV34.analyze)?.status ==
      SukoonApkSmokeStatusV34.passed;

  bool get testsPassed =>
      stepOf(SukoonApkSmokeStageV34.test)?.status ==
      SukoonApkSmokeStatusV34.passed;

  String get summaryAr {
    final SukoonApkSmokeStepV34? build = stepOf(
      SukoonApkSmokeStageV34.buildApk,
    );
    if (apkBuilt) {
      return 'دخان APK لقالب $templateId: البناء عدّى وAPK اتبنى فعلًا '
          '(${countOf(SukoonApkSmokeStatusV34.passed)} من '
          '${steps.length} خطوات عدّت).';
    }
    final String buildState = switch (build?.status) {
      SukoonApkSmokeStatusV34.blocked => 'بناء APK اتحجب: ${build!.detailAr}',
      SukoonApkSmokeStatusV34.failed => 'بناء APK وقع: ${build!.detailAr}',
      _ => 'بناء APK لسه ما اشتغلش',
    };
    return 'دخان APK لقالب $templateId: مفيش APK مبني. $buildState '
        '(${countOf(SukoonApkSmokeStatusV34.passed)} عدّت، '
        '${countOf(SukoonApkSmokeStatusV34.failed)} وقعت، '
        '${countOf(SukoonApkSmokeStatusV34.blocked)} اتحجبت، '
        '${countOf(SukoonApkSmokeStatusV34.notRun)} لسه).';
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'templateId': templateId,
    'apkBuilt': apkBuilt,
    'summaryAr': summaryAr,
    'steps': steps.map((SukoonApkSmokeStepV34 s) => s.toJson()).toList(),
  };
}

// 7. Ledger cards --------------------------------------------------------------

/// Template ledger: the two v34 templates with file counts,
/// ZIP sizes and pre-publish scores, under the completed
/// 12/12 kit map. Solid surface, ledger rows, gold seed micro
/// only. Projects are generated by the caller.
class SukoonTemplatesCardV34 extends StatelessWidget {
  const SukoonTemplatesCardV34({
    super.key,
    required this.projects,
    this.onTemplateTap,
  });

  final List<SukoonTemplateProjectV34> projects;
  final ValueChanged<SukoonAppTemplateV34>? onTemplateTap;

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
                    'قوالب تطبيقات كاملة — v34',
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
              'مالية وإنتاجية: آخر قالبين في خريطة الكيتس '
              '${SukoonKitMapV34.coverageLabel}، كل قالب مشروع '
              'Flutter كامل مثبّت على $sukoonTemplatesV34GitRef، '
              'دومين بحسابات صحيحة واختبارات، أيقونات PNG، '
              'وZIP مضغوط DEFLATE.',
              style: _body(13, FontWeight.w600, _muted),
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < projects.length; i++) ...<Widget>[
              if (i > 0) const Divider(height: 1, color: _hairline),
              _TemplateRowV34(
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

class _TemplateRowV34 extends StatelessWidget {
  const _TemplateRowV34({required this.project, this.onTap});

  final SukoonTemplateProjectV34 project;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SukoonPrePublishReportV34 report = project.prePublish();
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

/// Kit-map ledger: all twelve kits with the template that
/// completes each one. The two v34 rows are marked as the
/// completion; nothing is listed as templated that is not.
class SukoonKitMapCardV34 extends StatelessWidget {
  const SukoonKitMapCardV34({super.key, this.onEntryTap});

  final ValueChanged<SukoonKitMapEntryV34>? onEntryTap;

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
                    'خريطة الكيتس ${SukoonKitMapV34.coverageLabel}',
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
              SukoonKitMapV34.summaryAr,
              style: _body(13, FontWeight.w600, _muted),
            ),
            const SizedBox(height: 12),
            for (
              int i = 0;
              i < SukoonKitMapV34.entries.length;
              i++
            ) ...<Widget>[
              if (i > 0) const Divider(height: 1, color: _hairline),
              _KitMapRowV34(
                index: i,
                entry: SukoonKitMapV34.entries[i],
                onTap: onEntryTap == null
                    ? null
                    : () => onEntryTap!(SukoonKitMapV34.entries[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _KitMapRowV34 extends StatelessWidget {
  const _KitMapRowV34({required this.index, required this.entry, this.onTap});

  final int index;
  final SukoonKitMapEntryV34 entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '${index + 1}'.padLeft(2, '0'),
              style: _body(12.5, FontWeight.w800, _gold),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    entry.labelAr,
                    style: _body(14.5, FontWeight.w800, _ink),
                  ),
                  Text(
                    'كيت v${entry.kitVersion} · ${entry.statusAr}'
                    '${entry.completedInV34 ? ' · اكتملت الخريطة بيه' : ''}',
                    style: _body(12.5, FontWeight.w600, _muted),
                  ),
                ],
              ),
            ),
            Text(
              entry.hasTemplate ? 'قالب كامل' : 'ناقص',
              style: _body(
                12.5,
                FontWeight.w800,
                entry.hasTemplate ? _sage : _ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
