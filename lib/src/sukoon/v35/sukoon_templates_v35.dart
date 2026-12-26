// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v35 — local AI / privacy / offline full project
/// templates, the fifteen-kit map registry, pre-publish check
/// v35, and an APK smoke plan/result model.
///
/// v34 completed the twelve-kit map (12/12). v35 adds three
/// device-trust kits (local AI, privacy, offline — see
/// `sukoon_kits_v35.dart`) and ships a complete runnable
/// project template for each in the same release, so
/// [SukoonKitMapV35] stands at 15/15: the twelve v34 registry
/// rows reused as-is from [SukoonKitMapV34], plus the three
/// new rows declared here. The previous 12/12 coverage is
/// stated in generated metadata beside the new figure, so the
/// history is readable instead of overwritten.
///
///  * [SukoonAppTemplateV35.localAi] — «سكون ذكاء محلي»:
///    models, prompt history, storage. Sizes are whole
///    megabytes, download progress is exact permille, and
///    every tokens/second figure carries its basis (measured,
///    estimated, or unknown with no number). No host runtime
///    is bundled and none is claimed: downloading and
///    inference are the app's adapter to supply.
///  * [SukoonAppTemplateV35.privacy] — «سكون خصوصية»:
///    permissions, data inventory, requests. Inventory bytes
///    are exact integers, category shares are largest-
///    remainder basis points summing to exactly 10000, and
///    export/delete requests move through a named state
///    machine whose illegal jumps are refused.
///  * [SukoonAppTemplateV35.offline] — «سكون دون اتصال»:
///    sync queue, conflicts, storage. Pending counts and
///    bytes are exact per status, declared budget shares sum
///    to exactly 10000 basis points, and the retry backoff
///    schedule is whole seconds, doubling to a cap.
///
/// Each template: `pubspec.yaml` pinning Sukoon to `v35.0.0`,
/// `lib/main.dart` booting through `SukoonApp`, three ledger
/// screens, a pure-Dart domain file, widget + domain tests, an
/// Arabic README, Android/iOS manifest snippets, real PNG
/// icons, and the whole set as deterministic deflate ZIP bytes
/// (v26 recipe + file generator, v27 PNG icon renderer, v28
/// deflate ZIP writer — the same primitives as v29–v34).
/// None of the three domains matches a v26 glass recipe kit,
/// so each template honestly selects none and ships ledger
/// screens only.
///
/// [SukoonPrePublishCheckV35] layers on the v34 check (which
/// layers on v33/v32/v31/v30/v29/v26) and adds v35-specific
/// findings: stale v34 refs left in generated files, a local
/// AI domain with no speed-basis honesty, a privacy domain
/// without exact basis-point shares and a request state
/// machine, an offline domain without a backoff schedule and
/// the exact-10000 budget rule, and template metadata that
/// does not declare the fifteen-kit map (15/15).
///
/// [SukoonApkSmokePlanV35] / [SukoonApkSmokeResultV35] model
/// the real-device proof chain with honest per-step status;
/// the model never reports an APK as built unless the build
/// step passed.
///
/// Design: calm solid surfaces, glass functional only, one
/// sage accent + gold seed, Arabic line-height 1.8, no
/// letter-spacing on Arabic, no glow, no gradient text, no
/// emoji icons, no hype copy, no fake metrics. Sample data in
/// the generated screens is labelled as sample data.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart' show Divider;
import 'package:flutter/widgets.dart';

import '../v25/sukoon_bundle_studio_v25.dart';
import '../v26/sukoon_project_gen_v26.dart';
import '../v27/sukoon_project_zip_v27.dart';
import '../v28/sukoon_project_deflate_v28.dart';
import '../v34/sukoon_templates_v34.dart';

/// Version stamp for v35 template artifacts.
const String sukoonTemplatesV35Version = '35.0.0';

/// The exact Sukoon git ref generated pubspecs pin.
const String sukoonTemplatesV35GitRef = 'v35.0.0';

// Palette (file-local, mirrors the anti-slop tokens) --------------------------

class _CardPaletteV35 {
  const _CardPaletteV35({
    required this.ink,
    required this.sage,
    required this.muted,
    required this.gold,
    required this.hairline,
    required this.surface,
  });

  final Color ink;
  final Color sage;
  final Color muted;
  final Color gold;
  final Color hairline;
  final Color surface;

  static const _CardPaletteV35 light = _CardPaletteV35(
    ink: Color(0xFF15231A),
    sage: Color(0xFF3E5C48),
    muted: Color(0xFF5A6A5C),
    gold: Color(0xFFC9A86A),
    hairline: Color(0xFFD8D2BE),
    surface: Color(0xFFFBF8EE),
  );

  static const _CardPaletteV35 dark = _CardPaletteV35(
    ink: Color(0xFFEDE8D8),
    sage: Color(0xFF9DB8A4),
    muted: Color(0xFFA8B3A4),
    gold: Color(0xFFC9A86A),
    hairline: Color(0xFF3A453C),
    surface: Color(0xFF1B241D),
  );

  static _CardPaletteV35 of(bool dark) => dark ? _CardPaletteV35.dark : light;
}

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

/// A full app template: identity, recipe, screens, and the
/// pure Dart domain file whose arithmetic the generated tests
/// verify.
enum SukoonAppTemplateV35 {
  localAi(
    id: 'local-ai',
    kitId: 'local-ai',
    labelAr: 'تطبيق ذكاء محلي',
    appNameAr: 'سكون ذكاء محلي',
    appNameEn: 'Sukoon Local AI',
    packageId: 'com.sukoon.localai',
    descriptionAr:
        'ذكاء محلي هادي بالعربي: نماذج على الجهاز بأحجام '
        'ميجابايت كاملة، وسرعة مكتوب مصدرها مقاسة أو تقدير أو '
        'مش معروفة، وسجل أسئلة محلي — من غير ادعاء اتصال ولا '
        'تشغيل المضيف ما أعلنش عنه.',
    screenLabelsAr: <String>['النماذج', 'الأسئلة', 'التخزين'],
    screenFiles: <String>[
      'lib/screens/models_screen.dart',
      'lib/screens/prompts_screen.dart',
      'lib/screens/storage_screen.dart',
    ],
    screenClasses: <String>['ModelsScreen', 'PromptsScreen', 'StorageScreen'],
    domainFile: 'lib/domain/local_ai_domain.dart',
  ),
  privacy(
    id: 'privacy',
    kitId: 'privacy',
    labelAr: 'تطبيق خصوصية',
    appNameAr: 'سكون خصوصية',
    appNameEn: 'Sukoon Privacy',
    packageId: 'com.sukoon.privacy',
    descriptionAr:
        'خصوصية هادية بالعربي: أذونات بحالتها وسببها، وجرد '
        'بيانات ببايتات مضبوطة وحصص مجموعها مية في المية '
        'بالضبط، وطلبات تصدير وحذف ماشية على خطوات مسماة.',
    screenLabelsAr: <String>['الأذونات', 'جرد البيانات', 'الطلبات'],
    screenFiles: <String>[
      'lib/screens/permissions_screen.dart',
      'lib/screens/inventory_screen.dart',
      'lib/screens/requests_screen.dart',
    ],
    screenClasses: <String>[
      'PermissionsScreen',
      'InventoryScreen',
      'RequestsScreen',
    ],
    domainFile: 'lib/domain/privacy_domain.dart',
  ),
  offline(
    id: 'offline',
    kitId: 'offline',
    labelAr: 'تطبيق دون اتصال',
    appNameAr: 'سكون دون اتصال',
    appNameEn: 'Sukoon Offline',
    packageId: 'com.sukoon.offline',
    descriptionAr:
        'مزامنة هادية بالعربي: طابور بعدده وبايتاته المضبوطة، '
        'وتعارضات بقرار صريح، وميزانية تخزين حصصها مجموعها '
        'مية في المية بالضبط وانتظار إعادة محسوب بالثانية.',
    screenLabelsAr: <String>['الطابور', 'التعارضات', 'التخزين'],
    screenFiles: <String>[
      'lib/screens/queue_screen.dart',
      'lib/screens/conflicts_screen.dart',
      'lib/screens/storage_screen.dart',
    ],
    screenClasses: <String>['QueueScreen', 'ConflictsScreen', 'StorageScreen'],
    domainFile: 'lib/domain/offline_domain.dart',
  );

  const SukoonAppTemplateV35({
    required this.id,
    required this.kitId,
    required this.labelAr,
    required this.appNameAr,
    required this.appNameEn,
    required this.packageId,
    required this.descriptionAr,
    required this.screenLabelsAr,
    required this.screenFiles,
    required this.screenClasses,
    required this.domainFile,
  });

  /// Stable id used in `sukoon/template.json`.
  final String id;

  /// The v35 kit this template completes (same id by design).
  final String kitId;
  final String labelAr;
  final String appNameAr;
  final String appNameEn;
  final String packageId;
  final String descriptionAr;

  /// Bottom-switcher labels, screen files, and screen classes,
  /// in switcher order.
  final List<String> screenLabelsAr;
  final List<String> screenFiles;
  final List<String> screenClasses;

  /// Pure-Dart domain file (exact integer math).
  final String domainFile;

  /// No v26 glass recipe kit honestly matches local AI,
  /// privacy, or offline sync, so these templates select none
  /// and ship ledger screens only — no kit under a false name.
  SukoonProjectKit? get kit => null;

  /// Whether the recipe enables the media-session bundle.
  bool get mediaSession => false;

  /// The v26 recipe this template is generated from. Callers
  /// may pass their own spec to rename the app; the template
  /// still owns the screens and domain.
  SukoonProjectRecipeSpec get recipe => SukoonProjectRecipeSpec(
    appNameAr: appNameAr,
    appNameEn: appNameEn,
    packageId: packageId,
    kits: const <SukoonProjectKit>[],
    descriptionAr: descriptionAr,
    island: true,
    notifications: true,
    mediaSession: mediaSession,
  );

  static SukoonAppTemplateV35? byId(String id) {
    for (final SukoonAppTemplateV35 t in values) {
      if (t.id == id) return t;
    }
    return null;
  }
}

// 2. The fifteen-kit map --------------------------------------------------------

/// One row of the kit map: an interactive kit, the release
/// that shipped it, and the full project template that
/// completes it (id + the release that shipped the template).
@immutable
class SukoonKitMapEntryV35 {
  const SukoonKitMapEntryV35({
    required this.kitId,
    required this.labelAr,
    required this.kitVersion,
    required this.templateId,
    required this.templateVersion,
  });

  /// Stable kit id (`health`, `finance`, `local-ai`, …).
  final String kitId;
  final String labelAr;

  /// Release that shipped the interactive kit (`30.0.0` …).
  final String kitVersion;

  /// Template id in its catalogue, or null while a kit has no
  /// full project template yet. In v35 no entry is null.
  final String? templateId;

  /// Release that shipped the template, or null with
  /// [templateId].
  final String? templateVersion;

  bool get hasTemplate => templateId != null;

  /// True when this kit and its template both arrived in v35.
  bool get addedInV35 => kitVersion == sukoonTemplatesV35Version;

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

  @override
  bool operator ==(Object other) =>
      other is SukoonKitMapEntryV35 &&
      other.kitId == kitId &&
      other.kitVersion == kitVersion &&
      other.templateId == templateId &&
      other.templateVersion == templateVersion;

  @override
  int get hashCode =>
      Object.hash(kitId, kitVersion, templateId, templateVersion);
}

/// The registry of all fifteen interactive kits and their full
/// project templates. The first twelve rows are the v34
/// registry reused exactly ([SukoonKitMapV34.entries] — the
/// map v34 completed at 12/12); the last three are the v35
/// device-trust kits, each with its template in this release.
/// Coverage is stated as counts and exact permille, never as
/// a rounded compliment.
abstract final class SukoonKitMapV35 {
  /// All fifteen kits in kit-release order (v30, v31, v32,
  /// v33, then the v35 three), each with its template.
  static final List<SukoonKitMapEntryV35> entries =
      List<SukoonKitMapEntryV35>.unmodifiable(<SukoonKitMapEntryV35>[
        for (final SukoonKitMapEntryV34 e in SukoonKitMapV34.entries)
          SukoonKitMapEntryV35(
            kitId: e.kitId,
            labelAr: e.labelAr,
            kitVersion: e.kitVersion,
            templateId: e.templateId,
            templateVersion: e.templateVersion,
          ),
        const SukoonKitMapEntryV35(
          kitId: 'local-ai',
          labelAr: 'الذكاء المحلي',
          kitVersion: sukoonTemplatesV35Version,
          templateId: 'local-ai',
          templateVersion: sukoonTemplatesV35Version,
        ),
        const SukoonKitMapEntryV35(
          kitId: 'privacy',
          labelAr: 'الخصوصية',
          kitVersion: sukoonTemplatesV35Version,
          templateId: 'privacy',
          templateVersion: sukoonTemplatesV35Version,
        ),
        const SukoonKitMapEntryV35(
          kitId: 'offline',
          labelAr: 'دون اتصال',
          kitVersion: sukoonTemplatesV35Version,
          templateId: 'offline',
          templateVersion: sukoonTemplatesV35Version,
        ),
      ]);

  static int get totalKits => entries.length;

  static int get templatedKits =>
      entries.where((SukoonKitMapEntryV35 e) => e.hasTemplate).length;

  static List<SukoonKitMapEntryV35> get missingTemplates => entries
      .where((SukoonKitMapEntryV35 e) => !e.hasTemplate)
      .toList(growable: false);

  /// True only when all fifteen kits have a full template.
  static bool get isComplete => totalKits == 15 && templatedKits == totalKits;

  /// Coverage in exact permille: 15 of 15 is 1000, stated
  /// plainly; a partial map would floor, never round up.
  static int get coveragePermille =>
      totalKits <= 0 ? 0 : templatedKits * 1000 ~/ totalKits;

  /// `15/15` — the form generated metadata declares.
  static String get coverageLabel => '$templatedKits/$totalKits';

  /// The coverage before v35, from the v34 registry itself:
  /// `12/12`. Generated metadata declares both figures.
  static String get previousCoverageLabel => SukoonKitMapV34.coverageLabel;

  static SukoonKitMapEntryV35? byKitId(String kitId) {
    for (final SukoonKitMapEntryV35 e in entries) {
      if (e.kitId == kitId) return e;
    }
    return null;
  }

  static String get summaryAr => isComplete
      ? 'خريطة الكيتس كاملة: $coverageLabel — الخمسة عشر كيت '
            'كل واحد له قالب مشروع كامل، والذكاء المحلي '
            'والخصوصية ودون اتصال وصلوا في v35 بعد ما كانت '
            'الخريطة $previousCoverageLabel.'
      : 'خريطة الكيتس $coverageLabel: لسه '
            '${missingTemplates.map((SukoonKitMapEntryV35 e) => e.labelAr).join('، ')} '
            'من غير قالب كامل.';

  static Map<String, Object?> toJson() => <String, Object?>{
    'mapVersion': sukoonTemplatesV35Version,
    'totalKits': totalKits,
    'templatedKits': templatedKits,
    'coverage': coverageLabel,
    'previousCoverage': previousCoverageLabel,
    'coveragePermille': coveragePermille,
    'isComplete': isComplete,
    'entries': entries.map((SukoonKitMapEntryV35 e) => e.toJson()).toList(),
  };
}

// 3. Generated template project -----------------------------------------------

/// One generated v35 template: text files, real PNG icons,
/// and the deflate ZIP of the whole set under a root folder.
@immutable
class SukoonTemplateProjectV35 {
  SukoonTemplateProjectV35({
    required this.template,
    required this.spec,
    required Map<String, String> textFiles,
    required Map<String, Uint8List> iconPngs,
    required this.zipResult,
  }) : textFiles = Map<String, String>.unmodifiable(textFiles),
       iconPngs = Map<String, Uint8List>.unmodifiable(iconPngs);

  final SukoonAppTemplateV35 template;
  final SukoonProjectRecipeSpec spec;

  /// Path → text, in apply order (pubspec → code → domain →
  /// screens → tests → platform snippets → spec → docs).
  final Map<String, String> textFiles;

  /// Path → PNG bytes (Android mipmaps + 512 store icon).
  final Map<String, Uint8List> iconPngs;

  /// The whole project packed by the v28 deflate ZIP writer.
  final SukoonDeflateZipResult zipResult;

  Uint8List get zipBytes => zipResult.zipBytes;
  String get zipFileName => '${spec.dartPackageName}-sukoon-v35.zip';
  int get fileCount => textFiles.length + iconPngs.length;

  int get totalTextBytes => textFiles.values.fold<int>(
    0,
    (int sum, String t) => sum + utf8.encode(t).length,
  );

  String get summaryAr =>
      'قالب ${template.labelAr} «${spec.appNameAr}»: $fileCount ملف '
      '(${textFiles.length} نصي و${iconPngs.length} أيقونة PNG)، '
      'ثلاث شاشات دفترية وملف دومين ${template.domainFile}، '
      'وسكون مثبّتة على $sukoonTemplatesV35GitRef، وخريطة '
      'الكيتس ${SukoonKitMapV35.coverageLabel}. '
      '${zipResult.summaryAr}.';

  /// Runs the v35 pre-publish check over this exact file set.
  SukoonPrePublishReportV35 prePublish() =>
      SukoonPrePublishCheckV35.checkTemplate(this);

  /// The APK smoke plan for this project (commands only;
  /// running them is the caller's step, recorded in a result).
  SukoonApkSmokePlanV35 get smokePlan => SukoonApkSmokePlanV35.forProject(this);
}

/// Generates [SukoonTemplateProjectV35]s. Deterministic and
/// side-effect free, exactly like the v29–v34 generators:
/// writing files, `flutter create`, and compiling are the
/// caller's steps.
class SukoonTemplatesV35 {
  const SukoonTemplatesV35._();

  static SukoonTemplateProjectV35 generateLocalAi({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV35.localAi, spec: spec);

  static SukoonTemplateProjectV35 generatePrivacy({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV35.privacy, spec: spec);

  static SukoonTemplateProjectV35 generateOffline({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV35.offline, spec: spec);

  static List<SukoonTemplateProjectV35> generateAll() =>
      <SukoonTemplateProjectV35>[
        for (final SukoonAppTemplateV35 t in SukoonAppTemplateV35.values)
          generate(t),
      ];

  static SukoonTemplateProjectV35 generate(
    SukoonAppTemplateV35 template, {
    SukoonProjectRecipeSpec? spec,
  }) {
    final SukoonProjectRecipeSpec effective = spec ?? template.recipe;
    effective.validate();

    // Base file set from the v26 generator, re-pinned to
    // v35.0.0 the same way v29–v34 re-pinned to their refs.
    // main.dart, the widget test and the README are replaced
    // below; domain, screens and the domain test are added.
    final SukoonGeneratedProject base =
        SukoonFlutterProjectGenerator.generateFrom(effective);
    final Map<String, String> files = <String, String>{
      for (final MapEntry<String, String> e in base.files.entries)
        e.key: e.value
            .replaceAll('v26.0.0', sukoonTemplatesV35GitRef)
            .replaceAll('26.0.0', sukoonTemplatesV35Version),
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
        '${const JsonEncoder.withIndent('  ').convert(<String, Object?>{'template': template.id, 'kitId': template.kitId, 'labelAr': template.labelAr, 'sukoonVersion': sukoonTemplatesV35Version, 'sukoonGitRef': sukoonTemplatesV35GitRef, 'domainFile': template.domainFile, 'screens': template.screenFiles, 'appNameAr': effective.appNameAr, 'packageId': effective.packageId, 'kitMapCoverage': SukoonKitMapV35.coverageLabel, 'previousKitMapCoverage': SukoonKitMapV35.previousCoverageLabel})}\n';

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
    return SukoonTemplateProjectV35(
      template: template,
      spec: effective,
      textFiles: files,
      iconPngs: icons,
      zipResult: zip,
    );
  }

  static String _fill(
    String source,
    SukoonAppTemplateV35 template,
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
    SukoonAppTemplateV35 template,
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
// __APP_AR__ — تطبيق مولّد من قالب سكون UI v35.0.0.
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

const Map<SukoonAppTemplateV35, String> _domainTemplates =
    <SukoonAppTemplateV35, String>{
      SukoonAppTemplateV35.localAi: _localAiDomainTemplate,
      SukoonAppTemplateV35.privacy: _privacyDomainTemplate,
      SukoonAppTemplateV35.offline: _offlineDomainTemplate,
    };

const String _localAiDomainTemplate = r'''
// دومين الذكاء المحلي: أحجام النماذج بميجابايت كاملة
// وتقدم التنزيل بالألف (permille) المضبوط، وكل سرعة مكتوب
// مصدرها في speedBasis — مقاسة على الجهاز أو تقدير من
// المضيف أو مش معروفة من غير رقم. سرعة سجل الأسئلة مقاسة
// من رموز الرد على الوقت المنقضي، مش مكتوبة على جنب.
// التنزيل والتشغيل شغل مضيف التطبيق؛ الدومين ده بيسجل
// اللي المضيف يبلّغه بس ومش بيدّعي اتصال ولا تشغيل.

/// نموذج على الجهاز كما أعلنه المضيف. state هي notDownloaded
/// أو queued أو downloading أو paused أو ready أو failed،
/// وready تعني الحجم كله على الجهاز.
class ModelRecord {
  const ModelRecord({
    required this.id,
    required this.labelAr,
    required this.sizeMb,
    required this.downloadedMb,
    required this.state,
    required this.speedBasis,
    this.declaredTokensPerSecond,
  });

  final String id;
  final String labelAr;

  /// الحجم المعلن والمتنزّل فعليًا، بميجابايت كاملة.
  final int sizeMb;
  final int downloadedMb;
  final String state;

  /// مصدر رقم السرعة: measured أو estimated أو unknown.
  /// unknown يعني declaredTokensPerSecond فاضية بالضرورة.
  final String speedBasis;
  final int? declaredTokensPerSecond;

  bool get isReady => state == 'ready';

  /// تقدم التنزيل بالألف: 1872 من 4680 يعني 400 بالضبط.
  int get downloadPermille => LocalAiMath.permille(downloadedMb, sizeMb);

  int get remainingMb => sizeMb - downloadedMb;

  /// سطر السرعة كما يتعرض: الرقم ومصدره، أو غيابه الصريح.
  String get speedLabelAr {
    final int? speed = declaredTokensPerSecond;
    if (speed == null) return 'السرعة مش معروفة — مفيش رقم نخترعه';
    if (speedBasis == 'measured') {
      return '$speed رمز/ثانية (مقاسة على الجهاز ده)';
    }
    return '$speed رمز/ثانية (تقدير من المضيف، مش قياس)';
  }
}

/// سؤال في السجل المحلي: رموز السؤال والرد والوقت المنقضي
/// بالمللي ثانية كما بلّغها المضيف.
class PromptRecord {
  const PromptRecord({
    required this.id,
    required this.modelId,
    required this.promptAr,
    required this.promptTokens,
    required this.responseTokens,
    required this.elapsedMs,
  });

  final String id;
  final String modelId;
  final String promptAr;
  final int promptTokens;
  final int responseTokens;
  final int elapsedMs;

  /// السرعة المقاسة للتشغيلة دي: رموز الرد على الوقت،
  /// مقربة لأسفل. 180 رمز في 12000 مللي ثانية يعني 15.
  int get measuredTokensPerSecond =>
      elapsedMs <= 0 ? 0 : responseTokens * 1000 ~/ elapsedMs;
}

/// حسابات الذكاء المحلي، كلها أعداد صحيحة.
abstract final class LocalAiMath {
  /// بالألف: الجزء × 1000 ÷ الكل (قسمة صحيحة لأسفل، فالتقدم
  /// عمره ما بيتلّمع لفوق).
  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  static int catalogMb(List<ModelRecord> models) =>
      models.fold(0, (int s, ModelRecord m) => s + m.sizeMb);

  /// المتنزّل فعليًا، والتنزيلات الجزئية محسوبة لأنها
  /// واخدة مساحة فعلًا.
  static int downloadedMb(List<ModelRecord> models) =>
      models.fold(0, (int s, ModelRecord m) => s + m.downloadedMb);

  static int readyCount(List<ModelRecord> models) =>
      models.where((ModelRecord m) => m.isReady).length;

  static int readyMb(List<ModelRecord> models) => models
      .where((ModelRecord m) => m.isReady)
      .fold(0, (int s, ModelRecord m) => s + m.sizeMb);

  /// اللي لسه مديون بتنزيل: الشغال والواقف والواقع بس.
  /// اللي ما اتطلبش أصلًا مش مديون بحاجة.
  static int remainingDownloadMb(List<ModelRecord> models) => models
      .where(
        (ModelRecord m) =>
            m.state == 'queued' ||
            m.state == 'downloading' ||
            m.state == 'paused' ||
            m.state == 'failed',
      )
      .fold(0, (int s, ModelRecord m) => s + m.remainingMb);

  /// استخدام ميزانية التخزين بالألف؛ ممكن يعدي 1000 وساعتها
  /// الزيادة بتتقال برقمها.
  static int storagePermille(List<ModelRecord> models, int budgetMb) =>
      permille(downloadedMb(models), budgetMb);

  static int overBudgetMb(List<ModelRecord> models, int budgetMb) {
    final int used = downloadedMb(models);
    return used > budgetMb ? used - budgetMb : 0;
  }

  static int countBySpeedBasis(List<ModelRecord> models, String basis) =>
      models.where((ModelRecord m) => m.speedBasis == basis).length;

  static int totalResponseTokens(List<PromptRecord> prompts) =>
      prompts.fold(0, (int s, PromptRecord p) => s + p.responseTokens);

  static int totalElapsedMs(List<PromptRecord> prompts) =>
      prompts.fold(0, (int s, PromptRecord p) => s + p.elapsedMs);

  /// السرعة المقاسة الكلية: كل رموز الرد على كل الوقت،
  /// مرجحة بطبيعتها — التشغيلة الطويلة البطيئة بتوزن أكتر.
  static int overallMeasuredTokensPerSecond(List<PromptRecord> prompts) {
    final int elapsed = totalElapsedMs(prompts);
    return elapsed <= 0 ? 0 : totalResponseTokens(prompts) * 1000 ~/ elapsed;
  }

  /// بالألف كنسبة بعشرية واحدة: 705 تبقى "70.5٪".
  static String formatPermille(int permille) =>
      '${permille ~/ 10}.${permille % 10}٪';

  static String formatMb(int megabytes) => '$megabytes ميجابايت';
}

/// بيانات تجريبية للعرض — خمسة نماذج: اتنين جاهزين، واحد
/// بيتنزّل عند 400 بالألف، واحد واقف عند النص، وواحد سرعته
/// مش معروفة. بدّلها بكتالوج المضيف الحقيقي.
abstract final class LocalAiSample {
  static const int storageBudgetMb = 8192;

  static const List<ModelRecord> models = <ModelRecord>[
    ModelRecord(id: 'hayy-small', labelAr: 'نموذج الحي الصغير', sizeMb: 780, downloadedMb: 780, state: 'ready', speedBasis: 'measured', declaredTokensPerSecond: 24),
    ModelRecord(id: 'daftar-medium', labelAr: 'نموذج الدفتر المتوسط', sizeMb: 2140, downloadedMb: 2140, state: 'ready', speedBasis: 'measured', declaredTokensPerSecond: 14),
    ModelRecord(id: 'arabic-large', labelAr: 'نموذج العربية الكبير', sizeMb: 4680, downloadedMb: 1872, state: 'downloading', speedBasis: 'estimated', declaredTokensPerSecond: 8),
    ModelRecord(id: 'tarjama-light', labelAr: 'نموذج الترجمة الخفيف', sizeMb: 1024, downloadedMb: 0, state: 'notDownloaded', speedBasis: 'unknown'),
    ModelRecord(id: 'code-local', labelAr: 'نموذج الكود المحلي', sizeMb: 1980, downloadedMb: 990, state: 'paused', speedBasis: 'estimated', declaredTokensPerSecond: 11),
  ];

  static const List<PromptRecord> prompts = <PromptRecord>[
    PromptRecord(id: 'p1', modelId: 'daftar-medium', promptAr: 'لخّص محضر اجتماع النهارده في خمس سطور', promptTokens: 42, responseTokens: 180, elapsedMs: 12000),
    PromptRecord(id: 'p2', modelId: 'hayy-small', promptAr: 'اكتب عنوان قصير لملحوظة المشتريات', promptTokens: 18, responseTokens: 96, elapsedMs: 4000),
    PromptRecord(id: 'p3', modelId: 'daftar-medium', promptAr: 'رتّب مهام الأسبوع حسب الاستحقاق', promptTokens: 65, responseTokens: 210, elapsedMs: 15000),
    PromptRecord(id: 'p4', modelId: 'hayy-small', promptAr: 'حوّل القائمة دي لجدول أيام', promptTokens: 30, responseTokens: 55, elapsedMs: 2500),
  ];
}
''';

const String _privacyDomainTemplate = r'''
// دومين الخصوصية: جرد البيانات ببايتات صحيحة مضبوطة وحصص
// الفئات بنقاط الأساس (basis points) بأكبر باقي ومجموعها
// 10000 بالضبط — مية في المية مش 99.9 — والأذونات الحساسة
// محسوبة لوحدها، وطلبات التصدير والحذف ماشية على آلة حالات
// مسماة (canTransition) والقفزات غير القانونية مرفوضة.
// المشاركة والتشفير إعلانات مضيف مسجلة، مش فحص من الهاتف.

/// إذن في السجل: حالته وسببه المعلن وهل هو حساس. status هي
/// granted أو denied أو notAsked أو limited — والمحدود حالة
/// لوحده، ما بيترقاش لمسموح.
class PermissionRecord {
  const PermissionRecord({
    required this.id,
    required this.labelAr,
    required this.purposeAr,
    required this.status,
    required this.sensitive,
  });

  final String id;
  final String labelAr;
  final String purposeAr;
  final String status;
  final bool sensitive;
}

/// سطر جرد: بايتات مضبوطة وعدد سجلات لفئة بيانات، وهل
/// معلن إنه بيروح لطرف تالت أو مشفر وقت الحفظ.
class InventoryItem {
  const InventoryItem({
    required this.id,
    required this.category,
    required this.labelAr,
    required this.bytes,
    required this.recordCount,
    required this.sharedWithThirdParty,
    required this.encryptedAtRest,
  });

  final String id;

  /// profile أو messages أو media أو location أو usage أو
  /// backups أو diagnostics.
  final String category;
  final String labelAr;
  final int bytes;
  final int recordCount;
  final bool sharedWithThirdParty;
  final bool encryptedAtRest;
}

/// مفتاح تتبع بحالته وملحوظة صريحة عن اللي بيطلع وهو شغال.
class TrackingToggle {
  const TrackingToggle({
    required this.kind,
    required this.labelAr,
    required this.enabled,
    required this.noteAr,
  });

  final String kind;
  final String labelAr;
  final bool enabled;
  final String noteAr;
}

/// طلب تصدير أو حذف: نطاقه فئات مسماة وحالته في آلة
/// الحالات. exportBytes بايتات مضبوطة بلّغها المضيف لما
/// التصدير بقى جاهز، وطلب الحذف عمره ما بيحملها.
class PrivacyRequest {
  const PrivacyRequest({
    required this.id,
    required this.kind,
    required this.status,
    required this.categories,
    required this.requestedDaysAgo,
    this.exportBytes,
  });

  final String id;

  /// export أو delete.
  final String kind;

  /// draft أو submitted أو inProgress أو ready أو completed
  /// أو rejected أو cancelled.
  final String status;
  final List<String> categories;
  final int requestedDaysAgo;
  final int? exportBytes;

  bool get isOpen =>
      status == 'submitted' || status == 'inProgress' || status == 'ready';

  bool get isTerminal =>
      status == 'completed' || status == 'rejected' || status == 'cancelled';
}

/// حسابات الخصوصية، كلها أعداد صحيحة.
abstract final class PrivacyMath {
  /// بالألف: الجزء × 1000 ÷ الكل (قسمة صحيحة لأسفل).
  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  /// حصص بنقاط الأساس بأكبر باقي: المجموع 10000 بالضبط طول
  /// ما مجموع الأوزان موجب، وأصفار لو مش موجب. نقطة الباقي
  /// بتروح لأكبر كسر، والتعادل للأسبق — حتمية.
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

  /// ترتيب الفئات الثابت اللي الحصص بتتحسب عليه.
  static const List<String> categoryOrder = <String>[
    'profile',
    'messages',
    'media',
    'location',
    'usage',
    'backups',
    'diagnostics',
  ];

  static int totalBytes(List<InventoryItem> items) =>
      items.fold(0, (int s, InventoryItem i) => s + i.bytes);

  static int totalRecords(List<InventoryItem> items) =>
      items.fold(0, (int s, InventoryItem i) => s + i.recordCount);

  static int bytesInCategory(List<InventoryItem> items, String category) =>
      items
          .where((InventoryItem i) => i.category == category)
          .fold(0, (int s, InventoryItem i) => s + i.bytes);

  /// حصص الفئات بنقاط الأساس بترتيب categoryOrder، مجموعها
  /// 10000 بالضبط طول ما في بايتات.
  static List<int> categoryShareBasisPoints(List<InventoryItem> items) =>
      basisPointShares(<int>[
        for (final String c in categoryOrder) bytesInCategory(items, c),
      ]);

  static int sharedBytes(List<InventoryItem> items) => items
      .where((InventoryItem i) => i.sharedWithThirdParty)
      .fold(0, (int s, InventoryItem i) => s + i.bytes);

  static int unencryptedBytes(List<InventoryItem> items) => items
      .where((InventoryItem i) => !i.encryptedAtRest)
      .fold(0, (int s, InventoryItem i) => s + i.bytes);

  static int countPermissions(
    List<PermissionRecord> permissions,
    String status,
  ) => permissions.where((PermissionRecord p) => p.status == status).length;

  /// أذونات حساسة مسموحة بالكامل — الرقم اللي مجموع هادي
  /// عمره ما يدفنه جواه.
  static int grantedSensitiveCount(List<PermissionRecord> permissions) =>
      permissions
          .where(
            (PermissionRecord p) => p.sensitive && p.status == 'granted',
          )
          .length;

  static int trackingEnabledCount(List<TrackingToggle> toggles) =>
      toggles.where((TrackingToggle t) => t.enabled).length;

  static int trackingOffPermille(List<TrackingToggle> toggles) => permille(
    toggles.length - trackingEnabledCount(toggles),
    toggles.length,
  );

  static int openRequestCount(List<PrivacyRequest> requests) =>
      requests.where((PrivacyRequest r) => r.isOpen).length;

  /// آلة حالات الطلبات، معلنة مرة واحدة: مسودة لاتبعت أو
  /// اتلغى، اتبعت لشغال أو اترفض أو اتلغى، شغال لجاهز
  /// (تصدير بس) أو خلص (حذف بس) أو اترفض، جاهز لخلص أو
  /// اتلغى. الحالات النهائية ما بتتحركش، والتصدير ما
  /// بيقفزش خطوة الجاهز والحذف ما بيدّعيش تنزيل.
  static bool canTransition(String kind, String from, String to) {
    if (from == to) return false;
    return switch (from) {
      'draft' => to == 'submitted' || to == 'cancelled',
      'submitted' =>
        to == 'inProgress' || to == 'rejected' || to == 'cancelled',
      'inProgress' => switch (to) {
        'ready' => kind == 'export',
        'completed' => kind == 'delete',
        'rejected' => true,
        _ => false,
      },
      'ready' => to == 'completed' || to == 'cancelled',
      _ => false,
    };
  }

  /// نقاط الأساس كنسبة: 6581 تبقى "65.81٪".
  static String formatBasisPoints(int basisPoints) =>
      '${basisPoints ~/ 100}.${(basisPoints % 100).toString().padLeft(2, '0')}٪';

  static String formatBytes(int bytes) => '$bytes بايت';
}

/// بيانات تجريبية للعرض — ستة أذونات (حساس مسموح واحد بس)،
/// جرد 407910144 بايت أكبره الصور والملفات، مفاتيح تتبع
/// نصها مقفول، وأربعة طلبات في أربع حالات. بدّلها بسجلك.
abstract final class PrivacySample {
  static const int exportRetentionDays = 30;

  static const List<PermissionRecord> permissions = <PermissionRecord>[
    PermissionRecord(id: 'camera', labelAr: 'الكاميرا', purposeAr: 'تصوير الإيصالات لما تطلب بنفسك', status: 'granted', sensitive: true),
    PermissionRecord(id: 'microphone', labelAr: 'الميكروفون', purposeAr: 'ملحوظات صوتية داخل التطبيق', status: 'denied', sensitive: true),
    PermissionRecord(id: 'location', labelAr: 'الموقع التقريبي', purposeAr: 'ترتيب الفروع القريبة من حيّك', status: 'limited', sensitive: true),
    PermissionRecord(id: 'notifications', labelAr: 'الإشعارات', purposeAr: 'تنبيه الاستحقاق واكتمال المزامنة', status: 'granted', sensitive: false),
    PermissionRecord(id: 'contacts', labelAr: 'جهات الاتصال', purposeAr: 'اختيار مستلم تحويل من دفترك', status: 'notAsked', sensitive: true),
    PermissionRecord(id: 'photos', labelAr: 'صور مختارة', purposeAr: 'الصور اللي تختارها بنفسك للإرفاق', status: 'limited', sensitive: true),
  ];

  static const List<InventoryItem> inventory = <InventoryItem>[
    InventoryItem(id: 'inv-profile', category: 'profile', labelAr: 'بيانات الحساب والملف', bytes: 18432, recordCount: 12, sharedWithThirdParty: false, encryptedAtRest: true),
    InventoryItem(id: 'inv-messages', category: 'messages', labelAr: 'رسائل الدعم والمحادثات', bytes: 4812544, recordCount: 1284, sharedWithThirdParty: false, encryptedAtRest: true),
    InventoryItem(id: 'inv-media', category: 'media', labelAr: 'صور الإيصالات والمرفقات', bytes: 268435456, recordCount: 342, sharedWithThirdParty: false, encryptedAtRest: false),
    InventoryItem(id: 'inv-location', category: 'location', labelAr: 'سجل المواقع التقريبية', bytes: 98304, recordCount: 96, sharedWithThirdParty: true, encryptedAtRest: true),
    InventoryItem(id: 'inv-usage', category: 'usage', labelAr: 'أحداث الاستخدام المجمعة', bytes: 262144, recordCount: 2048, sharedWithThirdParty: true, encryptedAtRest: true),
    InventoryItem(id: 'inv-backups', category: 'backups', labelAr: 'نسخ احتياطية مشفرة', bytes: 134217728, recordCount: 4, sharedWithThirdParty: false, encryptedAtRest: true),
    InventoryItem(id: 'inv-diagnostics', category: 'diagnostics', labelAr: 'تقارير أعطال مرسلة', bytes: 65536, recordCount: 128, sharedWithThirdParty: true, encryptedAtRest: false),
  ];

  static const List<TrackingToggle> tracking = <TrackingToggle>[
    TrackingToggle(kind: 'analytics', labelAr: 'قياس الاستخدام', enabled: false, noteAr: 'وهو شغال: أحداث شاشات مجمعة بتطلع من الجهاز'),
    TrackingToggle(kind: 'ads', labelAr: 'إعلانات مخصصة', enabled: false, noteAr: 'وهو شغال: اهتماماتك بتتستخدم في اختيار الإعلانات'),
    TrackingToggle(kind: 'crash', labelAr: 'تقارير الأعطال', enabled: true, noteAr: 'وهو شغال: تقرير العطل وطراز الجهاز بيتبعتوا وقت الوقوع'),
    TrackingToggle(kind: 'improvement', labelAr: 'تحسين المنتج', enabled: true, noteAr: 'وهو شغال: أزرار بتتضغط كتير بتتحسب من غير نصوصك'),
  ];

  static const List<PrivacyRequest> requests = <PrivacyRequest>[
    PrivacyRequest(id: 'req-export-done', kind: 'export', status: 'completed', categories: <String>['profile', 'messages', 'media'], requestedDaysAgo: 12, exportBytes: 273000000),
    PrivacyRequest(id: 'req-delete-location', kind: 'delete', status: 'inProgress', categories: <String>['location', 'diagnostics'], requestedDaysAgo: 2),
    PrivacyRequest(id: 'req-export-ready', kind: 'export', status: 'ready', categories: <String>['messages', 'usage'], requestedDaysAgo: 1, exportBytes: 5100000),
    PrivacyRequest(id: 'req-delete-backups', kind: 'delete', status: 'draft', categories: <String>['backups'], requestedDaysAgo: 0),
  ];
}
''';

const String _offlineDomainTemplate = r'''
// دومين دون اتصال: طابور مزامنة بعدده وبايتاته المضبوطة
// لكل حالة، وتعارضات بقرار صريح (الدمج بس لما المضيف يعلن
// إنه يقدر)، وميزانية تخزين حصصها المعلنة بنقاط الأساس
// مجموعها 10000 بالضبط وحصص الاستخدام الفعلي محسوبة بأكبر
// باقي لنفس المجموع، وانتظار إعادة محاولة بالثواني الكاملة
// بيضاعف لحد سقف — مفيش كسر عائم جنب البايتات ولا الوقت.

/// عنصر في طابور المزامنة: بايتات مضبوطة ومحاولات وانتظار.
/// status هي queued أو sending أو failed أو conflict أو
/// done، وكل اللي مش done لسه مديون للخادم.
class SyncItem {
  const SyncItem({
    required this.id,
    required this.labelAr,
    required this.kind,
    required this.status,
    required this.bytes,
    required this.attempts,
    required this.queuedMinutesAgo,
  });

  final String id;
  final String labelAr;

  /// create أو update أو delete أو upload.
  final String kind;
  final String status;
  final int bytes;
  final int attempts;
  final int queuedMinutesAgo;

  bool get isPending => status != 'done';
}

/// تعارض بين نسخة الجهاز ونسخة الخادم، بقرار مسجل أو لسه.
/// mergeSupported إعلان مضيف: الدمج اختيار حقيقي بس لما
/// يبقى معلن، وdecideLater بيتحسب لسه ما اتقررش لأنه كده.
class ConflictRecord {
  const ConflictRecord({
    required this.id,
    required this.itemId,
    required this.labelAr,
    required this.localBytes,
    required this.remoteBytes,
    required this.mergeSupported,
    this.choice,
  });

  final String id;
  final String itemId;
  final String labelAr;
  final int localBytes;
  final int remoteBytes;
  final bool mergeSupported;

  /// keepLocal أو keepRemote أو mergeBoth أو decideLater،
  /// وفاضية يعني لسه محدش اختار.
  final String? choice;

  bool get isDecided => choice != null && choice != 'decideLater';
}

/// فئة تخزين: بايتات مضبوطة وحصتها المعلنة من الميزانية
/// بنقاط الأساس. الحصص المعلنة على الفئات مجموعها 10000.
class StorageBucket {
  const StorageBucket({
    required this.id,
    required this.labelAr,
    required this.bytes,
    required this.budgetBasisPoints,
  });

  final String id;
  final String labelAr;
  final int bytes;
  final int budgetBasisPoints;
}

/// حسابات دون اتصال، كلها أعداد صحيحة.
abstract final class OfflineMath {
  /// بالألف: الجزء × 1000 ÷ الكل (قسمة صحيحة لأسفل).
  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  /// حصص بنقاط الأساس بأكبر باقي: المجموع 10000 بالضبط طول
  /// ما مجموع الأوزان موجب، وأصفار لو مش موجب.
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

  static int countInStatus(List<SyncItem> items, String status) =>
      items.where((SyncItem i) => i.status == status).length;

  static int bytesInStatus(List<SyncItem> items, String status) => items
      .where((SyncItem i) => i.status == status)
      .fold(0, (int s, SyncItem i) => s + i.bytes);

  static int pendingCount(List<SyncItem> items) =>
      items.where((SyncItem i) => i.isPending).length;

  /// البايتات اللي لسه مديونة للخادم بالضبط.
  static int pendingBytes(List<SyncItem> items) => items
      .where((SyncItem i) => i.isPending)
      .fold(0, (int s, SyncItem i) => s + i.bytes);

  static int donePermille(List<SyncItem> items) =>
      permille(countInStatus(items, 'done'), items.length);

  /// اللي وقع ولسه له محاولات، واللي خلصت محاولاته لوحده.
  static int retryableCount(List<SyncItem> items, int maxAttempts) => items
      .where((SyncItem i) => i.status == 'failed' && i.attempts < maxAttempts)
      .length;

  static int exhaustedCount(List<SyncItem> items, int maxAttempts) => items
      .where((SyncItem i) => i.status == 'failed' && i.attempts >= maxAttempts)
      .length;

  static int undecidedConflictCount(List<ConflictRecord> conflicts) =>
      conflicts.where((ConflictRecord c) => !c.isDecided).length;

  static int storageUsedBytes(List<StorageBucket> buckets) =>
      buckets.fold(0, (int s, StorageBucket b) => s + b.bytes);

  /// حصص الاستخدام الفعلي بنقاط الأساس، مجموعها 10000.
  static List<int> actualShareBasisPoints(List<StorageBucket> buckets) =>
      basisPointShares(<int>[for (final StorageBucket b in buckets) b.bytes]);

  /// بايتات الميزانية المخصصة لفئة: الكلي × الحصة ÷ 10000
  /// مقربة لأسفل، والباقي غير الموزع بيتقال برقمه.
  static int budgetBytesFor(StorageBucket bucket, int totalBudgetBytes) =>
      totalBudgetBytes * bucket.budgetBasisPoints ~/ 10000;

  static int unallottedBudgetBytes(
    List<StorageBucket> buckets,
    int totalBudgetBytes,
  ) =>
      totalBudgetBytes -
      buckets.fold(
        0,
        (int s, StorageBucket b) => s + budgetBytesFor(b, totalBudgetBytes),
      );

  static int storageUsedPermille(
    List<StorageBucket> buckets,
    int totalBudgetBytes,
  ) => permille(storageUsedBytes(buckets), totalBudgetBytes);

  static int overBudgetBytes(
    List<StorageBucket> buckets,
    int totalBudgetBytes,
  ) {
    final int used = storageUsedBytes(buckets);
    return used > totalBudgetBytes ? used - totalBudgetBytes : 0;
  }

  /// انتظار قبل محاولة رقم attempt (من واحد): الأساس
  /// بيضاعف كل مرة لحد السقف، بالثواني الكاملة.
  static int backoffDelaySeconds(int attempt, int baseSeconds, int capSeconds) {
    final int shift = attempt - 1 > 20 ? 20 : attempt - 1;
    final int doubled = baseSeconds << shift;
    return doubled > capSeconds ? capSeconds : doubled;
  }

  /// الجدول الكامل لمحاولات 1..maxAttempts بالثواني:
  /// أساس 30 وسقف 900 وخمس محاولات يعني 30، 60، 120، 240، 480.
  static List<int> backoffScheduleSeconds(
    int baseSeconds,
    int capSeconds,
    int maxAttempts,
  ) => <int>[
    for (int a = 1; a <= maxAttempts; a++)
      backoffDelaySeconds(a, baseSeconds, capSeconds),
  ];

  static String formatBytes(int bytes) => '$bytes بايت';

  static String formatBasisPoints(int basisPoints) =>
      '${basisPoints ~/ 100}.${(basisPoints % 100).toString().padLeft(2, '0')}٪';
}

/// بيانات تجريبية للعرض — عشرة عناصر: تمانية لسه ما وصلوش
/// (5264896 بايت)، تعارضان واحد ما اتقررش، وتخزين زايد عن
/// ميزانيته ومعلن بزيادته. بدّلها بطابورك الحقيقي.
abstract final class OfflineSample {
  static const int totalBudgetBytes = 268435456;
  static const int backoffBaseSeconds = 30;
  static const int backoffCapSeconds = 900;
  static const int maxAttempts = 5;

  static const List<SyncItem> items = <SyncItem>[
    SyncItem(id: 's1', labelAr: 'ملحوظة اجتماع جديدة', kind: 'create', status: 'queued', bytes: 2048, attempts: 0, queuedMinutesAgo: 42),
    SyncItem(id: 's2', labelAr: 'تعديل عنوان التسليم', kind: 'update', status: 'queued', bytes: 1536, attempts: 0, queuedMinutesAgo: 38),
    SyncItem(id: 's3', labelAr: 'صورة إيصال الكهرباء', kind: 'upload', status: 'queued', bytes: 5242880, attempts: 0, queuedMinutesAgo: 25),
    SyncItem(id: 's4', labelAr: 'تعديل رقم الهاتف', kind: 'update', status: 'sending', bytes: 4096, attempts: 1, queuedMinutesAgo: 12),
    SyncItem(id: 's5', labelAr: 'قائمة مشتريات الأسبوع', kind: 'create', status: 'failed', bytes: 3072, attempts: 2, queuedMinutesAgo: 90),
    SyncItem(id: 's6', labelAr: 'حذف مسودة قديمة', kind: 'delete', status: 'failed', bytes: 512, attempts: 5, queuedMinutesAgo: 180),
    SyncItem(id: 's7', labelAr: 'تعديل ميزانية الشهر', kind: 'update', status: 'conflict', bytes: 8192, attempts: 1, queuedMinutesAgo: 65),
    SyncItem(id: 's8', labelAr: 'ملحوظة قصيرة وصلت', kind: 'create', status: 'done', bytes: 1024, attempts: 1, queuedMinutesAgo: 200),
    SyncItem(id: 's9', labelAr: 'صورة عقد وصلت', kind: 'upload', status: 'done', bytes: 1048576, attempts: 1, queuedMinutesAgo: 300),
    SyncItem(id: 's10', labelAr: 'تعديل موعد التسليم', kind: 'update', status: 'conflict', bytes: 2560, attempts: 0, queuedMinutesAgo: 55),
  ];

  static const List<ConflictRecord> conflicts = <ConflictRecord>[
    ConflictRecord(id: 'c1', itemId: 's7', labelAr: 'ميزانية الشهر اتعدلت هنا وهناك', localBytes: 8192, remoteBytes: 6144, mergeSupported: true),
    ConflictRecord(id: 'c2', itemId: 's10', labelAr: 'موعد التسليم اتغير على جهاز تاني', localBytes: 2560, remoteBytes: 2560, mergeSupported: false, choice: 'keepRemote'),
  ];

  static const List<StorageBucket> buckets = <StorageBucket>[
    StorageBucket(id: 'documents', labelAr: 'المستندات والملحوظات', bytes: 73400320, budgetBasisPoints: 4000),
    StorageBucket(id: 'media', labelAr: 'الصور والمرفقات', bytes: 157286400, budgetBasisPoints: 3500),
    StorageBucket(id: 'cache', labelAr: 'ذاكرة مؤقتة', bytes: 31457280, budgetBasisPoints: 1500),
    StorageBucket(id: 'database', labelAr: 'قاعدة البيانات المحلية', bytes: 20971520, budgetBasisPoints: 1000),
  ];
}
''';

const Map<SukoonAppTemplateV35, List<String>> _screenTemplates =
    <SukoonAppTemplateV35, List<String>>{
      SukoonAppTemplateV35.localAi: <String>[
        _localAiModelsTemplate,
        _localAiPromptsTemplate,
        _localAiStorageTemplate,
      ],
      SukoonAppTemplateV35.privacy: <String>[
        _privacyPermissionsTemplate,
        _privacyInventoryTemplate,
        _privacyRequestsTemplate,
      ],
      SukoonAppTemplateV35.offline: <String>[
        _offlineQueueTemplate,
        _offlineConflictsTemplate,
        _offlineStorageTemplate,
      ],
    };

const String _localAiModelsTemplate = r'''
// نماذج الذكاء المحلي: دفتر هادئ — كل نموذج سطر بحجمه
// الكامل وتقدم تنزيله بالألف وسرعته بمصدرها مكتوب جنبها.
// البيانات تجريبية (LocalAiSample) لحد ما تربط كتالوج
// المضيف الحقيقي؛ التنزيل والتشغيل شغل المضيف.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/local_ai_domain.dart';

class ModelsScreen extends StatelessWidget {
  const ModelsScreen({super.key});

  String _stateAr(String state) => switch (state) {
    'ready' => 'جاهز على الجهاز',
    'downloading' => 'بيتنزّل دلوقتي',
    'paused' => 'التنزيل واقف مؤقتًا',
    'queued' => 'في طابور التنزيل',
    'failed' => 'التنزيل وقع',
    _ => 'مش متنزّل',
  };

  @override
  Widget build(BuildContext context) {
    const List<ModelRecord> models = LocalAiSample.models;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · النماذج',
              title: '${LocalAiMath.readyCount(models)} نماذج جاهزة '
                  'من ${models.length}',
              lede: 'المتنزّل فعليًا '
                  '${LocalAiMath.formatMb(LocalAiMath.downloadedMb(models))}، '
                  'ولسه مديون بتنزيل '
                  '${LocalAiMath.formatMb(LocalAiMath.remainingDownloadMb(models))}. '
                  'سرعة مقاسة ${LocalAiMath.countBySpeedBasis(models, 'measured')}، '
                  'تقديرية ${LocalAiMath.countBySpeedBasis(models, 'estimated')}، '
                  'ومش معروفة ${LocalAiMath.countBySpeedBasis(models, 'unknown')} '
                  'من غير رقم مخترع. بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < models.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: models[i].labelAr,
                value: '${_stateAr(models[i].state)} · '
                    '${LocalAiMath.formatMb(models[i].downloadedMb)} من '
                    '${LocalAiMath.formatMb(models[i].sizeMb)}',
                note: 'تقدم التنزيل '
                    '${LocalAiMath.formatPermille(models[i].downloadPermille)} · '
                    '${models[i].speedLabelAr}',
                showHairline: i + 1 < models.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _localAiPromptsTemplate = r'''
// أسئلة الذكاء المحلي: السجل المحلي سطر سطر، وسرعة كل
// تشغيلة مقاسة من رموز ردها على وقتها — مش رقم معلن على
// جنب. البيانات تجريبية (LocalAiSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/local_ai_domain.dart';

class PromptsScreen extends StatelessWidget {
  const PromptsScreen({super.key});

  String _modelAr(String id) {
    for (final ModelRecord m in LocalAiSample.models) {
      if (m.id == id) return m.labelAr;
    }
    return id;
  }

  @override
  Widget build(BuildContext context) {
    const List<PromptRecord> prompts = LocalAiSample.prompts;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الأسئلة',
              title: '${prompts.length} أسئلة في السجل المحلي',
              lede: 'ردّت بـ${LocalAiMath.totalResponseTokens(prompts)} رمز '
                  'في ${LocalAiMath.totalElapsedMs(prompts)} مللي ثانية — '
                  'مقاسة '
                  '${LocalAiMath.overallMeasuredTokensPerSecond(prompts)} '
                  'رمز/ثانية على الكل. بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < prompts.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: prompts[i].promptAr,
                value: 'رد ${prompts[i].responseTokens} رمز · مقاسة '
                    '${prompts[i].measuredTokensPerSecond} رمز/ثانية',
                note: '${_modelAr(prompts[i].modelId)} · سؤال '
                    '${prompts[i].promptTokens} رمز في '
                    '${prompts[i].elapsedMs} مللي ثانية',
                showHairline: i + 1 < prompts.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _localAiStorageTemplate = r'''
// تخزين الذكاء المحلي: الميزانية والمتنزّل والكتالوج كله
// بميجابايت كاملة، والزيادة عن الميزانية معلنة برقمها لو
// حصلت. البيانات تجريبية (LocalAiSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/local_ai_domain.dart';

class StorageScreen extends StatelessWidget {
  const StorageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<ModelRecord> models = LocalAiSample.models;
    const int budget = LocalAiSample.storageBudgetMb;
    final int over = LocalAiMath.overBudgetMb(models, budget);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · التخزين',
              title: '${LocalAiMath.formatMb(LocalAiMath.downloadedMb(models))} '
                  'من ${LocalAiMath.formatMb(budget)}',
              lede: 'استخدام الميزانية '
                  '${LocalAiMath.formatPermille(LocalAiMath.storagePermille(models, budget))}'
                  '${over > 0 ? '، وزايد بـ${LocalAiMath.formatMb(over)} معلنة' : ''}. '
                  'بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            SukoonSpecimenRow(
              index: '٠١',
              label: 'الجاهز على الجهاز',
              value: LocalAiMath.formatMb(LocalAiMath.readyMb(models)),
              note: '${LocalAiMath.readyCount(models)} نماذج جاهزة للتشغيل '
                  'لما المضيف يعلن إنه يقدر',
            ),
            SukoonSpecimenRow(
              index: '٠٢',
              label: 'لسه مديون بتنزيل',
              value: LocalAiMath.formatMb(
                LocalAiMath.remainingDownloadMb(models),
              ),
              note: 'تنزيلات شغالة أو واقفة أو واقعة بس',
            ),
            SukoonSpecimenRow(
              index: '٠٣',
              label: 'الكتالوج كله لو اتنزّل',
              value: LocalAiMath.formatMb(LocalAiMath.catalogMb(models)),
              note: 'أكبر من الميزانية، فالاختيار جزء من الشغلانة',
              showHairline: false,
            ),
          ],
        ),
      ),
    );
  }
}
''';

const String _privacyPermissionsTemplate = r'''
// أذونات الخصوصية: دفتر هادئ — كل إذن سطر بحالته وسببه
// المعلن، والحساس مكتوب حساس. البيانات تجريبية
// (PrivacySample) لحد ما تربط حالة النظام الحقيقية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/privacy_domain.dart';

class PermissionsScreen extends StatelessWidget {
  const PermissionsScreen({super.key});

  String _statusAr(String status) => switch (status) {
    'granted' => 'مسموح',
    'denied' => 'مرفوض',
    'limited' => 'مسموح بحدود',
    _ => 'لسه ما اتطلبش',
  };

  @override
  Widget build(BuildContext context) {
    const List<PermissionRecord> permissions = PrivacySample.permissions;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الأذونات',
              title: 'حساس مسموح بالكامل: '
                  '${PrivacyMath.grantedSensitiveCount(permissions)}',
              lede: 'مسموح '
                  '${PrivacyMath.countPermissions(permissions, 'granted')} · '
                  'بحدود '
                  '${PrivacyMath.countPermissions(permissions, 'limited')} · '
                  'مرفوض '
                  '${PrivacyMath.countPermissions(permissions, 'denied')} · '
                  'لسه ما اتطلبش '
                  '${PrivacyMath.countPermissions(permissions, 'notAsked')}. '
                  'بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < permissions.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: '${permissions[i].labelAr}'
                    '${permissions[i].sensitive ? ' · حساس' : ''}',
                value: _statusAr(permissions[i].status),
                note: permissions[i].purposeAr,
                showHairline: i + 1 < permissions.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _privacyInventoryTemplate = r'''
// جرد بيانات الخصوصية: كل فئة سطر ببايتاتها المضبوطة
// وحصتها بنقاط الأساس — الحصص مجموعها مية في المية
// بالضبط. البيانات تجريبية (PrivacySample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/privacy_domain.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  String _categoryAr(String category) => switch (category) {
    'profile' => 'الملف الشخصي',
    'messages' => 'الرسائل',
    'media' => 'الصور والملفات',
    'location' => 'الموقع',
    'usage' => 'بيانات الاستخدام',
    'backups' => 'النسخ الاحتياطية',
    _ => 'بيانات الأعطال',
  };

  @override
  Widget build(BuildContext context) {
    const List<InventoryItem> items = PrivacySample.inventory;
    final List<int> shares = PrivacyMath.categoryShareBasisPoints(items);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · جرد البيانات',
              title: PrivacyMath.formatBytes(PrivacyMath.totalBytes(items)),
              lede: '${PrivacyMath.totalRecords(items)} سجل، وحصص الفئات '
                  'مجموعها مية في المية بالضبط. معلن إنه بيروح لطرف '
                  'تالت ${PrivacyMath.formatBytes(PrivacyMath.sharedBytes(items))}، '
                  'ومش معلن تشفيره '
                  '${PrivacyMath.formatBytes(PrivacyMath.unencryptedBytes(items))}. '
                  'بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < PrivacyMath.categoryOrder.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: _categoryAr(PrivacyMath.categoryOrder[i]),
                value: PrivacyMath.formatBytes(
                  PrivacyMath.bytesInCategory(
                    items,
                    PrivacyMath.categoryOrder[i],
                  ),
                ),
                note: 'حصة ${PrivacyMath.formatBasisPoints(shares[i])}',
                showHairline: i + 1 < PrivacyMath.categoryOrder.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _privacyRequestsTemplate = r'''
// طلبات الخصوصية ومفاتيح التتبع: الطلبات بحالتها في آلة
// الحالات ونطاقها المسمى، والمفاتيح بحالتها وملحوظتها.
// البيانات تجريبية (PrivacySample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/privacy_domain.dart';

class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key});

  String _statusAr(String status) => switch (status) {
    'draft' => 'مسودة لسه ما اتبعتتش',
    'submitted' => 'اتبعت ومستني البدء',
    'inProgress' => 'شغال عليه',
    'ready' => 'التصدير جاهز للتنزيل',
    'completed' => 'خلص',
    'rejected' => 'اترفض مع سبب',
    _ => 'اتلغى',
  };

  @override
  Widget build(BuildContext context) {
    const List<PrivacyRequest> requests = PrivacySample.requests;
    const List<TrackingToggle> tracking = PrivacySample.tracking;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الطلبات',
              title: 'طلبات مفتوحة: '
                  '${PrivacyMath.openRequestCount(requests)}',
              lede: 'مفاتيح التتبع شغال منها '
                  '${PrivacyMath.trackingEnabledCount(tracking)} من '
                  '${tracking.length}. التصدير الجاهز بيقعد '
                  '${PrivacySample.exportRetentionDays} يوم للتنزيل. '
                  'بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < requests.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: '${requests[i].kind == 'export' ? 'تصدير' : 'حذف'} — '
                    '${requests[i].categories.join('، ')}',
                value: _statusAr(requests[i].status),
                note: 'من ${requests[i].requestedDaysAgo} يوم'
                    '${requests[i].exportBytes == null ? '' : ' · حجمه المعلن ${PrivacyMath.formatBytes(requests[i].exportBytes!)}'}',
                showHairline: true,
              ),
            for (int i = 0; i < tracking.length; i++)
              SukoonSpecimenRow(
                index: '${requests.length + i + 1}'.padLeft(2, '0'),
                label: tracking[i].labelAr,
                value: tracking[i].enabled ? 'شغال' : 'مقفول',
                note: tracking[i].noteAr,
                showHairline: i + 1 < tracking.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _offlineQueueTemplate = r'''
// طابور دون اتصال: دفتر هادئ — كل عنصر سطر بحالته
// وبايتاته المضبوطة ومحاولاته. البيانات تجريبية
// (OfflineSample) لحد ما تربط طابورك الحقيقي؛ الإرسال
// نفسه شغل المضيف.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/offline_domain.dart';

class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});

  String _statusAr(String status) => switch (status) {
    'queued' => 'مستني دوره',
    'sending' => 'بيتبعت دلوقتي',
    'failed' => 'وقع ومستني إعادة',
    'conflict' => 'متعارض ومستني قرارك',
    _ => 'وصل واتأكد',
  };

  @override
  Widget build(BuildContext context) {
    const List<SyncItem> items = OfflineSample.items;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الطابور',
              title: '${OfflineMath.pendingCount(items)} عناصر لسه ما وصلتش',
              lede: 'المديون للخادم '
                  '${OfflineMath.formatBytes(OfflineMath.pendingBytes(items))} '
                  'بالضبط. مستني دوره '
                  '${OfflineMath.countInStatus(items, 'queued')}، وقع '
                  '${OfflineMath.countInStatus(items, 'failed')}، ووصل '
                  'واتأكد ${OfflineMath.countInStatus(items, 'done')}. '
                  'بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < items.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: items[i].labelAr,
                value: '${_statusAr(items[i].status)} · '
                    '${OfflineMath.formatBytes(items[i].bytes)}',
                note: 'مستني من ${items[i].queuedMinutesAgo} دقيقة · '
                    'محاولات ${items[i].attempts} من '
                    '${OfflineSample.maxAttempts}',
                showHairline: i + 1 < items.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _offlineConflictsTemplate = r'''
// تعارضات دون اتصال: كل تعارض سطر بنسختيه وقراره المسجل
// أو غيابه الصريح — الدمج مكتوب بس لما المضيف يعلنه.
// البيانات تجريبية (OfflineSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/offline_domain.dart';

class ConflictsScreen extends StatelessWidget {
  const ConflictsScreen({super.key});

  String _choiceAr(String? choice) => switch (choice) {
    'keepLocal' => 'القرار: خلي نسخة الجهاز',
    'keepRemote' => 'القرار: خلي نسخة الخادم',
    'mergeBoth' => 'القرار: ادمج النسختين',
    'decideLater' => 'لسه ما اتقررش',
    _ => 'لسه ما اتقررش',
  };

  @override
  Widget build(BuildContext context) {
    const List<ConflictRecord> conflicts = OfflineSample.conflicts;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · التعارضات',
              title: 'لسه ما اتقررش: '
                  '${OfflineMath.undecidedConflictCount(conflicts)} '
                  'من ${conflicts.length}',
              lede: 'كل تعارض بقرار صريح منك، والدمج اختيار بس '
                  'لما المضيف يعلن إنه يقدر عليه للسجل ده. '
                  'بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < conflicts.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: conflicts[i].labelAr,
                value: _choiceAr(conflicts[i].choice),
                note: 'نسخة الجهاز '
                    '${OfflineMath.formatBytes(conflicts[i].localBytes)}، '
                    'ونسخة الخادم '
                    '${OfflineMath.formatBytes(conflicts[i].remoteBytes)} · '
                    '${conflicts[i].mergeSupported ? 'الدمج معلن إنه ممكن' : 'الدمج مش معلن للسجل ده'}',
                showHairline: i + 1 < conflicts.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _offlineStorageTemplate = r'''
// تخزين دون اتصال: الفئات بحصصها المعلنة والفعلية بنقاط
// الأساس — كل مجموعة مجموعها مية في المية بالضبط —
// والزيادة عن الميزانية معلنة برقمها، وجدول انتظار إعادة
// المحاولة بالثواني. البيانات تجريبية (OfflineSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/offline_domain.dart';

class StorageScreen extends StatelessWidget {
  const StorageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<StorageBucket> buckets = OfflineSample.buckets;
    const int budget = OfflineSample.totalBudgetBytes;
    final List<int> actual = OfflineMath.actualShareBasisPoints(buckets);
    final int over = OfflineMath.overBudgetBytes(buckets, budget);
    final List<int> schedule = OfflineMath.backoffScheduleSeconds(
      OfflineSample.backoffBaseSeconds,
      OfflineSample.backoffCapSeconds,
      OfflineSample.maxAttempts,
    );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · التخزين',
              title: '${OfflineMath.formatBytes(OfflineMath.storageUsedBytes(buckets))} '
                  'من ${OfflineMath.formatBytes(budget)}',
              lede: over > 0
                  ? 'زايد عن الميزانية بـ${OfflineMath.formatBytes(over)} '
                        'ومعلنة بزيادتها. بيانات تجريبية.'
                  : 'جوه الميزانية. بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < buckets.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: buckets[i].labelAr,
                value: OfflineMath.formatBytes(buckets[i].bytes),
                note: 'حصته المعلنة '
                    '${OfflineMath.formatBasisPoints(buckets[i].budgetBasisPoints)} · '
                    'فعليًا ${OfflineMath.formatBasisPoints(actual[i])}',
                showHairline: true,
              ),
            SukoonSpecimenRow(
              index: '٠٥',
              label: 'انتظار إعادة المحاولة بالثواني',
              value: schedule.join('، '),
              note: 'بيضاعف من ${OfflineSample.backoffBaseSeconds} لحد سقف '
                  '${OfflineSample.backoffCapSeconds} ثانية',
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

const Map<SukoonAppTemplateV35, String> _domainTestTemplates =
    <SukoonAppTemplateV35, String>{
      SukoonAppTemplateV35.localAi: _localAiDomainTestTemplate,
      SukoonAppTemplateV35.privacy: _privacyDomainTestTemplate,
      SukoonAppTemplateV35.offline: _offlineDomainTestTemplate,
    };

const String _localAiDomainTestTemplate = r'''
// اختبارات دومين الذكاء المحلي: أحجام كاملة وتقدم بالألف
// وسرعة بمصدرها وسجل مقاس، من البيانات التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/local_ai_domain.dart';

void main() {
  test('الكتالوج والمتنزّل والجاهز بميجابايت كاملة', () {
    const List<ModelRecord> models = LocalAiSample.models;
    expect(models, hasLength(5));
    // الكتالوج 780+2140+4680+1024+1980 = 10604.
    expect(LocalAiMath.catalogMb(models), 10604);
    // المتنزّل فعليًا 780+2140+1872+0+990 = 5782.
    expect(LocalAiMath.downloadedMb(models), 5782);
    expect(LocalAiMath.readyCount(models), 2);
    expect(LocalAiMath.readyMb(models), 2920);
    // المديون: (4680-1872) + (1980-990) = 3798.
    expect(LocalAiMath.remainingDownloadMb(models), 3798);
    // 5782 من ميزانية 8192 يعني 705 بالألف (لأسفل).
    expect(
      LocalAiMath.storagePermille(models, LocalAiSample.storageBudgetMb),
      705,
    );
    expect(LocalAiMath.formatPermille(705), '70.5٪');
    expect(
      LocalAiMath.overBudgetMb(models, LocalAiSample.storageBudgetMb),
      0,
    );
  });

  test('تقدم التنزيل بالألف ومصدر السرعة مكتوب', () {
    const List<ModelRecord> models = LocalAiSample.models;
    // الكبير: 1872 من 4680 يعني 400 بالألف بالضبط.
    expect(models[2].downloadPermille, 400);
    // الكود واقف عند النص: 990 من 1980 يعني 500.
    expect(models[4].downloadPermille, 500);
    expect(models[0].downloadPermille, 1000);
    expect(models[3].downloadPermille, 0);
    // مقاسة اتنين وتقديرية اتنين ومش معروفة واحد.
    expect(LocalAiMath.countBySpeedBasis(models, 'measured'), 2);
    expect(LocalAiMath.countBySpeedBasis(models, 'estimated'), 2);
    expect(LocalAiMath.countBySpeedBasis(models, 'unknown'), 1);
    // المش معروفة من غير رقم، والمقاسة مكتوب إنها مقاسة.
    expect(models[3].declaredTokensPerSecond, isNull);
    expect(models[3].speedLabelAr, contains('مش معروفة'));
    expect(models[0].speedLabelAr, contains('مقاسة'));
    expect(models[2].speedLabelAr, contains('تقدير'));
  });

  test('سجل الأسئلة: سرعة مقاسة من الرموز على الوقت', () {
    const List<PromptRecord> prompts = LocalAiSample.prompts;
    expect(prompts, hasLength(4));
    // 180 رمز في 12000 مللي ثانية يعني 15 بالضبط.
    expect(prompts[0].measuredTokensPerSecond, 15);
    expect(prompts[1].measuredTokensPerSecond, 24);
    expect(LocalAiMath.totalResponseTokens(prompts), 541);
    expect(LocalAiMath.totalElapsedMs(prompts), 33500);
    // الكلي مرجح: 541000 ÷ 33500 = 16 (لأسفل).
    expect(LocalAiMath.overallMeasuredTokensPerSecond(prompts), 16);
    expect(LocalAiMath.overallMeasuredTokensPerSecond(<PromptRecord>[]), 0);
  });
}
''';

const String _privacyDomainTestTemplate = r'''
// اختبارات دومين الخصوصية: بايتات مضبوطة وحصص نقاط أساس
// مجموعها 10000 بالضبط وآلة حالات طلبات، من البيانات
// التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/privacy_domain.dart';

void main() {
  test('الجرد: بايتات وسجلات ومشاركة وتشفير معلنين', () {
    const List<InventoryItem> items = PrivacySample.inventory;
    expect(PrivacyMath.totalBytes(items), 407910144);
    expect(PrivacyMath.totalRecords(items), 3914);
    expect(PrivacyMath.bytesInCategory(items, 'media'), 268435456);
    // المعلن لطرف تالت: 98304+262144+65536 = 425984.
    expect(PrivacyMath.sharedBytes(items), 425984);
    // مش معلن تشفيره: 268435456+65536 = 268500992.
    expect(PrivacyMath.unencryptedBytes(items), 268500992);
    expect(PrivacyMath.permille(425984, 407910144), 1);
  });

  test('حصص الفئات بنقاط الأساس مجموعها 10000 بالضبط', () {
    final List<int> shares = PrivacyMath.categoryShareBasisPoints(
      PrivacySample.inventory,
    );
    // ملف ورسائل وصور وموقع واستخدام ونسخ وأعطال، بأكبر باقي.
    expect(shares, <int>[1, 118, 6581, 2, 6, 3290, 2]);
    expect(shares.fold(0, (int s, int v) => s + v), 10000);
    expect(PrivacyMath.formatBasisPoints(6581), '65.81٪');
    // أوزان محرجة: تلاتة متساويين ما بيجمعوش 9999.
    expect(PrivacyMath.basisPointShares(<int>[1, 1, 1]),
        <int>[3334, 3333, 3333]);
    expect(PrivacyMath.basisPointShares(<int>[0, 0]), <int>[0, 0]);
  });

  test('الأذونات والمفاتيح وآلة حالات الطلبات', () {
    const List<PermissionRecord> permissions = PrivacySample.permissions;
    expect(PrivacyMath.countPermissions(permissions, 'granted'), 2);
    expect(PrivacyMath.countPermissions(permissions, 'limited'), 2);
    expect(PrivacyMath.countPermissions(permissions, 'denied'), 1);
    expect(PrivacyMath.countPermissions(permissions, 'notAsked'), 1);
    // حساس مسموح بالكامل واحد بس: الكاميرا.
    expect(PrivacyMath.grantedSensitiveCount(permissions), 1);
    expect(PrivacyMath.trackingEnabledCount(PrivacySample.tracking), 2);
    expect(PrivacyMath.trackingOffPermille(PrivacySample.tracking), 500);
    expect(PrivacyMath.openRequestCount(PrivacySample.requests), 2);
    // الطريق القانوني والقفزات المرفوضة.
    expect(PrivacyMath.canTransition('export', 'draft', 'submitted'), isTrue);
    expect(PrivacyMath.canTransition('export', 'inProgress', 'ready'), isTrue);
    expect(PrivacyMath.canTransition('export', 'inProgress', 'completed'),
        isFalse);
    expect(PrivacyMath.canTransition('delete', 'inProgress', 'completed'),
        isTrue);
    expect(PrivacyMath.canTransition('delete', 'inProgress', 'ready'),
        isFalse);
    expect(PrivacyMath.canTransition('export', 'draft', 'completed'), isFalse);
    expect(PrivacyMath.canTransition('export', 'completed', 'submitted'),
        isFalse);
    expect(PrivacyMath.canTransition('delete', 'ready', 'completed'), isTrue);
  });
}
''';

const String _offlineDomainTestTemplate = r'''
// اختبارات دومين دون اتصال: طابور ببايتات مضبوطة وميزانية
// حصصها 10000 بالضبط وجدول انتظار بالثواني، من البيانات
// التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/offline_domain.dart';

void main() {
  test('الطابور: عدد وبايتات لكل حالة بالضبط', () {
    const List<SyncItem> items = OfflineSample.items;
    expect(items, hasLength(10));
    expect(OfflineMath.pendingCount(items), 8);
    // المدين: 2048+1536+5242880+4096+3072+512+8192+2560.
    expect(OfflineMath.pendingBytes(items), 5264896);
    expect(OfflineMath.countInStatus(items, 'queued'), 3);
    expect(OfflineMath.bytesInStatus(items, 'queued'), 5246464);
    expect(OfflineMath.countInStatus(items, 'failed'), 2);
    expect(OfflineMath.bytesInStatus(items, 'failed'), 3584);
    expect(OfflineMath.countInStatus(items, 'done'), 2);
    expect(OfflineMath.donePermille(items), 200);
    // وقع ولسه له محاولات واحد، وخلصت محاولاته واحد.
    expect(OfflineMath.retryableCount(items, OfflineSample.maxAttempts), 1);
    expect(OfflineMath.exhaustedCount(items, OfflineSample.maxAttempts), 1);
    expect(
      OfflineMath.undecidedConflictCount(OfflineSample.conflicts),
      1,
    );
  });

  test('ميزانية التخزين: حصص مجموعها 10000 وزيادة معلنة', () {
    const List<StorageBucket> buckets = OfflineSample.buckets;
    const int budget = OfflineSample.totalBudgetBytes;
    // المعلنة: 4000+3500+1500+1000 = 10000 بالضبط.
    expect(
      buckets.fold(0, (int s, StorageBucket b) => s + b.budgetBasisPoints),
      10000,
    );
    final List<int> actual = OfflineMath.actualShareBasisPoints(buckets);
    expect(actual, <int>[2593, 5555, 1111, 741]);
    expect(actual.fold(0, (int s, int v) => s + v), 10000);
    expect(OfflineMath.storageUsedBytes(buckets), 283115520);
    // زايد عن ميزانية 268435456 بـ14680064 بايت، معلنة.
    expect(OfflineMath.overBudgetBytes(buckets, budget), 14680064);
    expect(OfflineMath.storageUsedPermille(buckets, budget), 1054);
    // مخصص المستندات 40٪ من الميزانية مقرب لأسفل،
    // وغير الموزع بايتين بالضبط.
    expect(OfflineMath.budgetBytesFor(buckets[0], budget), 107374182);
    expect(OfflineMath.unallottedBudgetBytes(buckets, budget), 2);
  });

  test('جدول انتظار إعادة المحاولة بالثواني الكاملة', () {
    expect(
      OfflineMath.backoffScheduleSeconds(
        OfflineSample.backoffBaseSeconds,
        OfflineSample.backoffCapSeconds,
        OfflineSample.maxAttempts,
      ),
      <int>[30, 60, 120, 240, 480],
    );
    // بعد السقف بيقف عنده: المحاولة السادسة 900 مش 960.
    expect(OfflineMath.backoffDelaySeconds(6, 30, 900), 900);
    expect(OfflineMath.backoffDelaySeconds(1, 30, 900), 30);
    expect(
      OfflineMath.basisPointShares(<int>[1, 1, 1]),
      <int>[3334, 3333, 3333],
    );
  });
}
''';

const String _readmeTemplate = r'''
# __APP_AR__ (__APP_EN__)

__DESCRIPTION_AR__

مشروع Flutter مولّد من قالب سكون UI v35.0.0: ثلاث شاشات دفترية
(__LABEL1__، __LABEL2__، __LABEL3__) وملف دومين نقي
`__DOMAIN_FILE__` حساباته بأعداد صحيحة ومتغطية باختبارات.
الحزمة `__PACKAGE_ID__`، وسكون مثبّتة على إصدار `v35.0.0`
من الريبو الرسمي. البيانات اللي في الشاشات تجريبية ومكتوب
عليها كده — بدّلها ببياناتك الحقيقية. القالب ده واحد من
ثلاثة قوالب وصلوا مع كيتاتهم في نفس الإصدار ووسّعوا خريطة
كيتس سكون من 12/12 لـ15/15.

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
- `__DOMAIN_FILE__` — الحسابات النقية من غير أي ويدجت:
  أحجام نماذج كاملة وسرعة بمصدرها وسجل مقاس في الذكاء
  المحلي، بايتات مضبوطة وحصص نقاط أساس مجموعها 10000 وآلة
  حالات طلبات في الخصوصية، طابور ببايتات مضبوطة وميزانية
  حصصها 10000 وجدول انتظار بالثواني في دون اتصال.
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
- الذكاء المحلي: القالب مش بيضمّن محرك تشغيل نماذج ومش
  بيدّعي تنزيل ولا تشغيل على الجهاز — دي شغلانة مضيف
  التطبيق وتراخيص النماذج اللي يختارها. أرقام السرعة لازم
  تفضل مكتوب مصدرها (مقاسة أو تقدير أو مش معروفة)، وسجل
  الأسئلة بيانات مستخدم: احفظه محليًا وامسحه بطلب صاحبه.
- الخصوصية: جرد البيانات والمشاركة والتشفير في القالب
  إعلانات تجريبية؛ قبل أي عرض حقيقي قيس بايتاتك من مصدرها
  واكتب إعلاناتك زي ما هي، وطلب حذف مكتمل معناه المضيف
  بلّغ إنه خلص — مش وعد القالب بيوفيه لوحده.
- دون اتصال: المزامنة الفعلية وسياسة التعارضات ودمج
  النسخ شغل خادمك ومضيفك؛ القالب بيجهّز الطابور والحسابات
  وجدول الانتظار بس، والدمج ما يتعرضش اختيارًا إلا لما
  المضيف يعلن إنه يقدر عليه.
- الأسرار (مفاتيح API، كلمات سر، ملفات توقيع) عمرها ما تدخل
  الكود أو الريبو؛ مرّرها وقت التشغيل بـ `--dart-define`
  أو من خزنة أسرار، و`.gitignore` المولّد بيحجب الأنواع
  الشائعة. فحص ما قبل النشر v35 بيدوّر على أشكالها الشائعة.

## قبل النشر

شغّل فحص ما قبل النشر v35 على ملفات المشروع: أسرار، أيقونات،
تثبيت مرجع سكون على `v35.0.0`، اكتمال القالب (دومين واختباره
وثلاث شاشات)، حسابات دومين بأعداد صحيحة (سرعة بمصدرها في
الذكاء المحلي، حصص نقاط أساس مجموعها 10000 وآلة حالات في
الخصوصية، جدول انتظار وميزانية 10000 في دون اتصال)، بيانات
تجريبية مُعلنة كتجريبية، إعلان خريطة الكيتس 15/15 في بيانات
القالب، تبرير الأذونات، نصوص الخصوصية، وتلميحات ضد
السلوب — وبيديك درجة من ١٠٠ وملاحظات عربية بإصلاحات محددة.
الفحص نصي؛ البناء والتجربة على جهاز لسه شرط قبل الإرسال،
وخطة دخان الـAPK (توليد، إنشاء، جلب، تحليل، اختبار، بناء)
لازم تعدي خطواتها كلها قبل ما تقول إن فيه APK.

## ملحوظات صادقة

- القالب مولّد كنصوص وأيقونات؛ محدش كمّله أو جرّبه على جهاز
  نيابة عنك. `flutter analyze` و`flutter test` و`flutter run`
  هم إثباتك الأول.
- سكون UI لسه مش على pub.dev؛ الاعتمادية من GitHub بـ ref
  مثبّت `v35.0.0`، فالبناء قابل للتكرار طالما الريبو متاح.
- محركات النماذج المحلية وخدمات المزامنة والحذف الفعلي من
  الخوادم محتاجة إعداد منصتك وحساباتك وتراخيصك؛ القالب
  بيجهّز الشاشات والحسابات والسجلات بس.
''';

// 5. Pre-publish check v35 -----------------------------------------------------

/// The verdict of [SukoonPrePublishCheckV35]: the v34 report
/// (which contains the v33/v32/v31/v30/v29/v26 reports) plus
/// the v35 findings, scored together (100 − 15/error −
/// 5/warning − 1/info, clamped — same arithmetic as v26–v34
/// so scores compare across versions).
@immutable
class SukoonPrePublishReportV35 {
  SukoonPrePublishReportV35({
    required this.baseReport,
    required List<SukoonPublishFinding> extraFindings,
  }) : extraFindings = List<SukoonPublishFinding>.unmodifiable(extraFindings);

  /// What the v34 check (v26 + v29 + v30 + v31 + v32 + v33 +
  /// v34 layers) found.
  final SukoonPrePublishReportV34 baseReport;

  /// Findings only the v35 layer adds.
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
      ? 'جاهز للنشر من ناحية فحص v35 النصي: الدرجة $score/100، '
            'من غير أخطاء مانعة، و$warnings تنبيه و$infos ملحوظة. '
            'لسه لازم بناء وتجربة حقيقية على جهاز قبل الإرسال.'
      : 'مش جاهز للنشر: الدرجة $score/100، وفيه $errors خطأ مانع '
            'و$warnings تنبيه. صلّح الأخطاء الأول وبعدين أعد الفحص.';

  Map<String, Object?> toJson() => <String, Object?>{
    'checkVersion': sukoonTemplatesV35Version,
    'score': score,
    'readyToPublish': readyToPublish,
    'errors': errors,
    'warnings': warnings,
    'infos': infos,
    'kitMapCoverage': SukoonKitMapV35.coverageLabel,
    'previousKitMapCoverage': SukoonKitMapV35.previousCoverageLabel,
    'summaryAr': summaryAr,
    'findings': findings.map((SukoonPublishFinding f) => f.toJson()).toList(),
  };
}

typedef _AddFindingV35 = void Function(
  String id,
  SukoonPublishSeverity sev,
  String titleAr,
  String detailAr,
  String fixAr, {
  String? file,
  int? line,
});

/// Pre-publish check v35: the v34 scan plus an eighth layer.
///
/// Inherited (v26 + v29 + v30 + v31 + v32 + v33 + v34):
/// required files, Sukoon ref pinned to an exact release,
/// version consistency, placeholders, icons, permission
/// justification, privacy strings, secret shapes including
/// literal API keys, moving git refs, template completeness,
/// float-money and fake-metric hints, anti-slop code hints,
/// stale-ref, domain-exactness, sample-labelling, and the
/// completed-map declaration of its own release.
///
/// Added in v35:
///  * stale v34 refs (`v34.0.0`) left in generated files after
///    a re-pin — a template that says two versions ships
///    neither;
///  * a local AI domain with no speed-basis honesty (no
///    `speedBasis` beside `measuredTokensPerSecond`) — a
///    tokens/second figure without its source is a claim,
///    not a measurement;
///  * a privacy domain without exact basis-point shares
///    (`basisPointShares` summing to `10000`) and a request
///    state machine (`canTransition`) — inventory shares that
///    add to 99.9% and request jumps with no named road are
///    findings, not details;
///  * an offline domain without a backoff schedule
///    (`backoffScheduleSeconds`) and the exact-10000 budget
///    rule — retries with no stated wait and a budget that
///    does not add up are how queues misbehave quietly;
///  * template metadata (`sukoon/template.json`) that does not
///    declare the fifteen-kit map (`15/15`) — the three v35
///    templates exist to extend it, so their metadata says so.
///
/// Pure text analysis over the maps handed in. Regex shapes
/// catch common leaks; they cannot prove a tree is clean, and
/// no score here proves the app builds — that is the APK
/// smoke chain.
class SukoonPrePublishCheckV35 {
  const SukoonPrePublishCheckV35({
    this.expectedSukoonRef = sukoonTemplatesV35GitRef,
    this.justifiedPermissions = const <String>{},
  });

  final String expectedSukoonRef;
  final Set<String> justifiedPermissions;

  static SukoonPrePublishReportV35 checkFiles(
    Map<String, String> files, {
    String expectedSukoonRef = sukoonTemplatesV35GitRef,
    Set<String> justifiedPermissions = const <String>{},
    Iterable<String> binaryPaths = const <String>[],
  }) => SukoonPrePublishCheckV35(
    expectedSukoonRef: expectedSukoonRef,
    justifiedPermissions: justifiedPermissions,
  ).run(files, binaryPaths: binaryPaths);

  static SukoonPrePublishReportV35 checkTemplate(
    SukoonTemplateProjectV35 project,
  ) => checkFiles(project.textFiles, binaryPaths: project.iconPngs.keys);

  SukoonPrePublishReportV35 run(
    Map<String, String> files, {
    Iterable<String> binaryPaths = const <String>[],
  }) {
    final SukoonPrePublishReportV34 base = SukoonPrePublishCheckV34.checkFiles(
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
    _checkLocalAiSpeedBasis(files, add);
    _checkPrivacyExactness(files, add);
    _checkOfflineBackoff(files, add);
    _checkKitMapDeclared(files, add);
    return SukoonPrePublishReportV35(baseReport: base, extraFindings: out);
  }

  void _checkStaleRefs(Map<String, String> files, _AddFindingV35 add) {
    // Split literal so this file does not flag its own documentation
    // when a generated tree happens to include it.
    const String stale =
        'v34'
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
            'stale-ref-v35',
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

  void _checkLocalAiSpeedBasis(Map<String, String> files, _AddFindingV35 add) {
    final String? domain = files['lib/domain/local_ai_domain.dart'];
    if (domain == null) return;
    if (!domain.contains('speedBasis') ||
        !domain.contains('measuredTokensPerSecond')) {
      add(
        'local-ai-speed-basis-v35',
        SukoonPublishSeverity.warning,
        'سرعة النموذج من غير مصدر معلن',
        'lib/domain/local_ai_domain.dart ما بيقولش speedBasis '
            'جنب measuredTokensPerSecond — رقم رمز/ثانية من غير '
            'مصدره (مقاس أو تقدير أو مش معروف) ادعاء مش قياس.',
        'اكتب مصدر كل سرعة مع الرقم، وخلي المش معروفة من '
            'غير رقم، وغطي السرعة المقاسة باختبار صريح.',
        file: 'lib/domain/local_ai_domain.dart',
      );
    }
  }

  void _checkPrivacyExactness(Map<String, String> files, _AddFindingV35 add) {
    final String? domain = files['lib/domain/privacy_domain.dart'];
    if (domain == null) return;
    if (!domain.contains('basisPointShares') ||
        !domain.contains('10000') ||
        !domain.contains('canTransition')) {
      add(
        'privacy-exact-v35',
        SukoonPublishSeverity.warning,
        'جرد الخصوصية أو طلباتها من غير قاعدة مضبوطة',
        'lib/domain/privacy_domain.dart ناقصه basisPointShares '
            'اللي مجموعها 10000 أو آلة حالات canTransition — '
            'حصص بتجمع 99.9٪ أو طلبات بتقفز من غير طريق مسمى '
            'هتتقرأ كأنها دقيقة وهي مش كده.',
        'احسب الحصص بأكبر باقي بنقاط الأساس وعرّف انتقالات '
            'الطلبات صراحة، وغطي الاتنين باختبارات.',
        file: 'lib/domain/privacy_domain.dart',
      );
    }
  }

  void _checkOfflineBackoff(Map<String, String> files, _AddFindingV35 add) {
    final String? domain = files['lib/domain/offline_domain.dart'];
    if (domain == null) return;
    if (!domain.contains('backoffScheduleSeconds') ||
        !domain.contains('10000')) {
      add(
        'offline-backoff-v35',
        SukoonPublishSeverity.warning,
        'طابور دون اتصال من غير جدول انتظار أو ميزانية مضبوطة',
        'lib/domain/offline_domain.dart ناقصه '
            'backoffScheduleSeconds أو قاعدة الـ10000 — إعادة '
            'محاولة من غير انتظار معلن وميزانية ما بتجمعش '
            'مية في المية هي أصل سلوك طابور وحش بهدوء.',
        'عرّف جدول الانتظار بالثواني الكاملة وحصص الميزانية '
            'بنقاط الأساس، وغطي مجموع الـ10000 باختبار.',
        file: 'lib/domain/offline_domain.dart',
      );
    }
  }

  void _checkKitMapDeclared(Map<String, String> files, _AddFindingV35 add) {
    final String? meta = files['sukoon/template.json'];
    if (meta == null) return;
    if (!meta.contains(SukoonKitMapV35.coverageLabel)) {
      add(
        'kit-map-v35',
        SukoonPublishSeverity.warning,
        'بيانات القالب مش معلنة خريطة الكيتس الخمسة عشر',
        'sukoon/template.json ما بيقولش إن خريطة الكيتس '
            '${SukoonKitMapV35.coverageLabel} — قوالب الذكاء '
            'المحلي والخصوصية ودون اتصال موجودة عشان توسعها، '
            'وبياناتهم لازم تقول كده.',
        'ولّد القالب من جديد أو ضيف kitMapCoverage بقيمة '
            '${SukoonKitMapV35.coverageLabel} لبيانات القالب.',
        file: 'sukoon/template.json',
      );
    }
  }
}

// 6. APK smoke plan / result ---------------------------------------------------

/// One stage of the real proof chain for a generated template.
enum SukoonApkSmokeStageV35 {
  generate('التوليد'),
  flutterCreate('إنشاء مجلدات المنصة'),
  pubGet('جلب الاعتماديات'),
  analyze('التحليل'),
  test('الاختبارات'),
  buildApk('بناء APK');

  const SukoonApkSmokeStageV35(this.labelAr);
  final String labelAr;
}

/// Honest per-step outcome. `blocked` means the environment
/// stopped the step (for example Java/Gradle networking
/// refused in a sandbox) — recorded with its exact failure,
/// never a pass.
enum SukoonApkSmokeStatusV35 {
  passed('عدّت'),
  failed('وقعت'),
  blocked('اتحجبت'),
  notRun('لسه ما اشتغلتش');

  const SukoonApkSmokeStatusV35(this.labelAr);
  final String labelAr;
}

/// One recorded smoke step: stage, status, the exact command,
/// exit code when there is one, and a detail line.
@immutable
class SukoonApkSmokeStepV35 {
  const SukoonApkSmokeStepV35({
    required this.stage,
    required this.status,
    required this.command,
    this.exitCode,
    this.detailAr = '',
  });

  final SukoonApkSmokeStageV35 stage;
  final SukoonApkSmokeStatusV35 status;
  final String command;
  final int? exitCode;
  final String detailAr;

  SukoonApkSmokeStepV35 copyWith({
    SukoonApkSmokeStatusV35? status,
    int? exitCode,
    String? detailAr,
  }) => SukoonApkSmokeStepV35(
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

/// The smoke plan for one template: the exact commands, in
/// order. A plan proves nothing by itself; only a result does.
@immutable
class SukoonApkSmokePlanV35 {
  const SukoonApkSmokePlanV35({
    required this.templateId,
    required this.packageName,
    required this.steps,
  });

  factory SukoonApkSmokePlanV35.forProject(SukoonTemplateProjectV35 project) {
    final String pkg = project.spec.dartPackageName;
    final String org = project.spec.packageId.split('.').take(2).join('.');
    SukoonApkSmokeStepV35 step(SukoonApkSmokeStageV35 stage, String command) =>
        SukoonApkSmokeStepV35(
          stage: stage,
          status: SukoonApkSmokeStatusV35.notRun,
          command: command,
        );
    return SukoonApkSmokePlanV35(
      templateId: project.template.id,
      packageName: pkg,
      steps: List<SukoonApkSmokeStepV35>.unmodifiable(<SukoonApkSmokeStepV35>[
        step(
          SukoonApkSmokeStageV35.generate,
          'SukoonTemplatesV35.generate(${project.template.id}) '
          '→ ${project.zipFileName}',
        ),
        step(
          SukoonApkSmokeStageV35.flutterCreate,
          'flutter create --project-name $pkg --org $org '
          '--platforms=android .',
        ),
        step(SukoonApkSmokeStageV35.pubGet, 'flutter pub get'),
        step(SukoonApkSmokeStageV35.analyze, 'flutter analyze'),
        step(SukoonApkSmokeStageV35.test, 'flutter test'),
        step(SukoonApkSmokeStageV35.buildApk, 'flutter build apk --debug'),
      ]),
    );
  }

  final String templateId;
  final String packageName;
  final List<SukoonApkSmokeStepV35> steps;

  String get summaryAr =>
      'خطة دخان APK لقالب $templateId: ${steps.length} خطوات — '
      '${steps.map((SukoonApkSmokeStepV35 s) => s.stage.labelAr).join('، ')}. '
      'الخطة لوحدها مش إثبات؛ النتيجة المسجلة هي الإثبات.';
}

/// A recorded smoke run. [apkBuilt] is true only when the
/// build step itself passed — a blocked or failed build is
/// reported as exactly that, with its failure text.
@immutable
class SukoonApkSmokeResultV35 {
  SukoonApkSmokeResultV35({
    required this.templateId,
    required List<SukoonApkSmokeStepV35> steps,
  }) : steps = List<SukoonApkSmokeStepV35>.unmodifiable(steps);

  /// A plan that has not been run at all.
  factory SukoonApkSmokeResultV35.notRun(SukoonApkSmokePlanV35 plan) =>
      SukoonApkSmokeResultV35(templateId: plan.templateId, steps: plan.steps);

  final String templateId;
  final List<SukoonApkSmokeStepV35> steps;

  SukoonApkSmokeStepV35? stepOf(SukoonApkSmokeStageV35 stage) {
    for (final SukoonApkSmokeStepV35 s in steps) {
      if (s.stage == stage) return s;
    }
    return null;
  }

  int countOf(SukoonApkSmokeStatusV35 status) =>
      steps.where((SukoonApkSmokeStepV35 s) => s.status == status).length;

  /// True only when `flutter build apk` itself passed.
  bool get apkBuilt =>
      stepOf(SukoonApkSmokeStageV35.buildApk)?.status ==
      SukoonApkSmokeStatusV35.passed;

  bool get analyzePassed =>
      stepOf(SukoonApkSmokeStageV35.analyze)?.status ==
      SukoonApkSmokeStatusV35.passed;

  bool get testsPassed =>
      stepOf(SukoonApkSmokeStageV35.test)?.status ==
      SukoonApkSmokeStatusV35.passed;

  String get summaryAr {
    final SukoonApkSmokeStepV35? build = stepOf(
      SukoonApkSmokeStageV35.buildApk,
    );
    if (apkBuilt) {
      return 'دخان APK لقالب $templateId: البناء عدّى وAPK اتبنى فعلًا '
          '(${countOf(SukoonApkSmokeStatusV35.passed)} من '
          '${steps.length} خطوات عدّت).';
    }
    final String buildState = switch (build?.status) {
      SukoonApkSmokeStatusV35.blocked => 'بناء APK اتحجب: ${build!.detailAr}',
      SukoonApkSmokeStatusV35.failed => 'بناء APK وقع: ${build!.detailAr}',
      _ => 'بناء APK لسه ما اشتغلش',
    };
    return 'دخان APK لقالب $templateId: مفيش APK مبني. $buildState '
        '(${countOf(SukoonApkSmokeStatusV35.passed)} عدّت، '
        '${countOf(SukoonApkSmokeStatusV35.failed)} وقعت، '
        '${countOf(SukoonApkSmokeStatusV35.blocked)} اتحجبت، '
        '${countOf(SukoonApkSmokeStatusV35.notRun)} لسه).';
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'templateId': templateId,
    'apkBuilt': apkBuilt,
    'summaryAr': summaryAr,
    'steps': steps.map((SukoonApkSmokeStepV35 s) => s.toJson()).toList(),
  };
}

// 7. Ledger cards --------------------------------------------------------------

/// Template ledger: the three v35 templates with file counts,
/// ZIP sizes and pre-publish scores, under the fifteen-kit
/// map. Solid surface, ledger rows, gold seed micro only,
/// light or dark. Projects are generated by the caller.
class SukoonTemplatesCardV35 extends StatelessWidget {
  const SukoonTemplatesCardV35({
    super.key,
    required this.projects,
    this.dark = false,
    this.onTemplateTap,
  });

  final List<SukoonTemplateProjectV35> projects;
  final bool dark;
  final ValueChanged<SukoonAppTemplateV35>? onTemplateTap;

  @override
  Widget build(BuildContext context) {
    final _CardPaletteV35 palette = _CardPaletteV35.of(dark);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: palette.hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'قوالب تطبيقات كاملة — v35',
                    style: _body(16, FontWeight.w800, palette.ink),
                  ),
                ),
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: palette.gold,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            Text(
              'ذكاء محلي وخصوصية ودون اتصال: ثلاثة قوالب وسّعوا '
              'خريطة الكيتس من ${SukoonKitMapV35.previousCoverageLabel} '
              'لـ${SukoonKitMapV35.coverageLabel}، كل قالب مشروع '
              'Flutter كامل مثبّت على $sukoonTemplatesV35GitRef، '
              'دومين بحسابات صحيحة واختبارات، أيقونات PNG، '
              'وZIP مضغوط DEFLATE.',
              style: _body(13, FontWeight.w600, palette.muted),
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < projects.length; i++) ...<Widget>[
              if (i > 0) Divider(height: 1, color: palette.hairline),
              _TemplateRowV35(
                project: projects[i],
                palette: palette,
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

class _TemplateRowV35 extends StatelessWidget {
  const _TemplateRowV35({
    required this.project,
    required this.palette,
    this.onTap,
  });

  final SukoonTemplateProjectV35 project;
  final _CardPaletteV35 palette;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SukoonPrePublishReportV35 report = project.prePublish();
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
                    style: _body(14.5, FontWeight.w800, palette.ink),
                  ),
                  Text(
                    '${project.fileCount} ملف · '
                    '${project.template.screenLabelsAr.join('، ')} · '
                    'ZIP ${(project.zipBytes.length / 1024).toStringAsFixed(0)} كيلوبايت',
                    style: _body(12.5, FontWeight.w600, palette.muted),
                  ),
                ],
              ),
            ),
            Text(
              '${report.score}/100',
              style: _body(
                14.5,
                FontWeight.w800,
                report.readyToPublish ? palette.sage : palette.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kit-map ledger: all fifteen kits with the template that
/// completes each one. The three v35 rows are marked as the
/// new arrivals; nothing is listed as templated that is not.
class SukoonKitMapCardV35 extends StatelessWidget {
  const SukoonKitMapCardV35({super.key, this.dark = false, this.onEntryTap});

  final bool dark;
  final ValueChanged<SukoonKitMapEntryV35>? onEntryTap;

  @override
  Widget build(BuildContext context) {
    final _CardPaletteV35 palette = _CardPaletteV35.of(dark);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: palette.hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'خريطة الكيتس ${SukoonKitMapV35.coverageLabel}',
                    style: _body(16, FontWeight.w800, palette.ink),
                  ),
                ),
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: palette.gold,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            Text(
              SukoonKitMapV35.summaryAr,
              style: _body(13, FontWeight.w600, palette.muted),
            ),
            const SizedBox(height: 12),
            for (
              int i = 0;
              i < SukoonKitMapV35.entries.length;
              i++
            ) ...<Widget>[
              if (i > 0) Divider(height: 1, color: palette.hairline),
              _KitMapRowV35(
                index: i,
                entry: SukoonKitMapV35.entries[i],
                palette: palette,
                onTap: onEntryTap == null
                    ? null
                    : () => onEntryTap!(SukoonKitMapV35.entries[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _KitMapRowV35 extends StatelessWidget {
  const _KitMapRowV35({
    required this.index,
    required this.entry,
    required this.palette,
    this.onTap,
  });

  final int index;
  final SukoonKitMapEntryV35 entry;
  final _CardPaletteV35 palette;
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
              style: _body(12.5, FontWeight.w800, palette.gold),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    entry.labelAr,
                    style: _body(14.5, FontWeight.w800, palette.ink),
                  ),
                  Text(
                    'كيت v${entry.kitVersion} · ${entry.statusAr}'
                    '${entry.addedInV35 ? ' · جديد في v35' : ''}',
                    style: _body(12.5, FontWeight.w600, palette.muted),
                  ),
                ],
              ),
            ),
            Text(
              entry.hasTemplate ? 'قالب كامل' : 'ناقص',
              style: _body(
                12.5,
                FontWeight.w800,
                entry.hasTemplate ? palette.sage : palette.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
