// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v37 — social travel / language learning /
/// kitchen full project templates, the twenty-one-kit map
/// registry, pre-publish check v37, and an APK smoke
/// plan/result model.
///
/// v36 completed the eighteen-kit map (18/18). v37 adds three
/// shared-life kits (social travel, language learning,
/// kitchen — see `sukoon_kits_v37.dart`) and ships a complete
/// runnable project template for each in the same release, so
/// [SukoonKitMapV37] stands at 21/21: the eighteen v36
/// registry rows reused as-is from [SukoonKitMapV36], plus
/// the three new rows declared here. The previous 18/18
/// coverage (and the earlier 15/15 and 12/12) is stated in
/// generated metadata beside the new figure, so the history
/// is readable instead of overwritten.
///
///  * [SukoonAppTemplateV37.socialTravel] — «سكون سفر
///    جماعي»: trip, expenses, settlement. Money is integer
///    piastres, equal splits hand remainder piastres out in
///    member order so balances sum to exactly zero, category
///    shares are largest-remainder basis points summing to
///    exactly 10000, and the privacy note says plainly the
///    ledger moves no money and shares no location.
///  * [SukoonAppTemplateV37.languageLearning] — «سكون تعلم
///    لغة»: today, cards, progress. Leitner boxes with
///    retention in exact permille of recorded reviews, box
///    shares summing to exactly 10000, and an honesty note
///    that the figures are not a certified language level.
///  * [SukoonAppTemplateV37.kitchen] — «سكون مطبخ»:
///    recipes, pantry, shopping. Ingredient grams scale with
///    exact ceiling division, missing grams are derived per
///    recipe and for the shopping list, expiry bands sum to
///    exactly 10000, and the expiry note says the kit never
///    judges food safety.
///
/// Each template: `pubspec.yaml` pinning Sukoon to `v37.0.0`,
/// `lib/main.dart` booting through `SukoonApp`, three ledger
/// screens, a pure-Dart domain file, widget + domain tests, an
/// Arabic README, Android/iOS manifest snippets, real PNG
/// icons, and the whole set as deterministic deflate ZIP bytes
/// (v26 recipe + file generator, v27 PNG icon renderer, v28
/// deflate ZIP writer — the same primitives as v29–v36).
/// None of the three domains matches a v26 glass recipe kit,
/// so each template honestly selects none and ships ledger
/// screens only.
///
/// [SukoonPrePublishCheckV37] layers on the v36 check (which
/// layers on v35/v34/v33/v32/v31/v30/v29/v26) and adds v37
/// findings: stale v36 refs left in generated files, a social
/// travel domain with no settlement beside its zero-sum
/// balances and location-privacy note, a language domain
/// without retention permille, exact box shares and the
/// not-a-certified-level note, a kitchen domain without
/// scaled grams, missing grams and the food-safety note, and
/// template metadata that does not declare the twenty-one-kit
/// map (21/21).
///
/// [SukoonApkSmokePlanV37] / [SukoonApkSmokeResultV37] model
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
import '../v36/sukoon_templates_v36.dart';

/// Version stamp for v37 template artifacts.
const String sukoonTemplatesV37Version = '37.0.0';

/// The exact Sukoon git ref generated pubspecs pin.
const String sukoonTemplatesV37GitRef = 'v37.0.0';

// Palette (file-local, mirrors the anti-slop tokens) --------------------------

class _CardPaletteV37 {
  const _CardPaletteV37({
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

  static const _CardPaletteV37 light = _CardPaletteV37(
    ink: Color(0xFF15231A),
    sage: Color(0xFF3E5C48),
    muted: Color(0xFF5A6A5C),
    gold: Color(0xFFC9A86A),
    hairline: Color(0xFFD8D2BE),
    surface: Color(0xFFFBF8EE),
  );

  static const _CardPaletteV37 dark = _CardPaletteV37(
    ink: Color(0xFFEDE8D8),
    sage: Color(0xFF9DB8A4),
    muted: Color(0xFFA8B3A4),
    gold: Color(0xFFC9A86A),
    hairline: Color(0xFF3A453C),
    surface: Color(0xFF1B241D),
  );

  static _CardPaletteV37 of(bool dark) => dark ? _CardPaletteV37.dark : light;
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
enum SukoonAppTemplateV37 {
  socialTravel(
    id: 'social-travel',
    kitId: 'social-travel',
    labelAr: 'تطبيق سفر جماعي',
    appNameAr: 'سكون سفر جماعي',
    appNameEn: 'Sukoon Social Travel',
    packageId: 'com.sukoon.socialtravel',
    descriptionAr:
        'سفر جماعي هادئ بالعربي: مصاريف بالقرش بتتقسم على '
        'المشاركين بالضبط، وأرصدة مجموعها صفر، وتسوية '
        'محسوبة بتحويلات قليلة، من غير نقل فلوس ولا مشاركة '
        'موقع أي حد.',
    screenLabelsAr: <String>['الرحلة', 'المصاريف', 'التسوية'],
    screenFiles: <String>[
      'lib/screens/trip_screen.dart',
      'lib/screens/expenses_screen.dart',
      'lib/screens/settlement_screen.dart',
    ],
    screenClasses: <String>['TripScreen', 'ExpensesScreen', 'SettlementScreen'],
    domainFile: 'lib/domain/social_travel_domain.dart',
  ),
  languageLearning(
    id: 'language-learning',
    kitId: 'language-learning',
    labelAr: 'تطبيق تعلم لغة',
    appNameAr: 'سكون تعلم لغة',
    appNameEn: 'Sukoon Language Learning',
    packageId: 'com.sukoon.languagelearning',
    descriptionAr:
        'تعلم لغة هادئ بالعربي: بطاقات لايتنر بصناديق '
        'ومواعيد مراجعة، واحتفاظ بالألف المضبوط من إجاباتك '
        'المسجلة، وحصص صناديق مجموعها مية في المية، من غير '
        'ادعاء مستوى معتمد.',
    screenLabelsAr: <String>['اليوم', 'البطاقات', 'التقدم'],
    screenFiles: <String>[
      'lib/screens/language_today_screen.dart',
      'lib/screens/cards_screen.dart',
      'lib/screens/progress_screen.dart',
    ],
    screenClasses: <String>[
      'LanguageTodayScreen',
      'CardsScreen',
      'ProgressScreen',
    ],
    domainFile: 'lib/domain/language_learning_domain.dart',
  ),
  kitchen(
    id: 'kitchen',
    kitId: 'kitchen',
    labelAr: 'تطبيق مطبخ',
    appNameAr: 'سكون مطبخ',
    appNameEn: 'Sukoon Kitchen',
    packageId: 'com.sukoon.kitchen',
    descriptionAr:
        'مطبخ هادئ بالعربي: وصفات بجرامات بتتدرج مع عدد '
        'الحصص بالضبط، ومخزون بتواريخ انتهاء مسجلة، وناقص '
        'تسوق محسوب بالجرام، من غير حكم على سلامة الأكل.',
    screenLabelsAr: <String>['الوصفات', 'المخزون', 'التسوق'],
    screenFiles: <String>[
      'lib/screens/recipes_screen.dart',
      'lib/screens/pantry_screen.dart',
      'lib/screens/shopping_screen.dart',
    ],
    screenClasses: <String>['RecipesScreen', 'PantryScreen', 'ShoppingScreen'],
    domainFile: 'lib/domain/kitchen_domain.dart',
  );

  const SukoonAppTemplateV37({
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

  /// The v37 kit this template completes (same id by design).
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

  /// No v26 glass recipe kit honestly matches social travel,
  /// language learning, or kitchen, so these templates select
  /// none and ship ledger screens only — no kit under a
  /// false name.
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

  static SukoonAppTemplateV37? byId(String id) {
    for (final SukoonAppTemplateV37 t in values) {
      if (t.id == id) return t;
    }
    return null;
  }
}

// 2. The twenty-one-kit map ----------------------------------------------------

/// One row of the kit map: an interactive kit, the release
/// that shipped it, and the full project template that
/// completes it (id + the release that shipped the template).
@immutable
class SukoonKitMapEntryV37 {
  const SukoonKitMapEntryV37({
    required this.kitId,
    required this.labelAr,
    required this.kitVersion,
    required this.templateId,
    required this.templateVersion,
  });

  /// Stable kit id (`health`, `finance`, `social-travel`, …).
  final String kitId;
  final String labelAr;

  /// Release that shipped the interactive kit (`30.0.0` …).
  final String kitVersion;

  /// Template id in its catalogue, or null while a kit has no
  /// full project template yet. In v37 no entry is null.
  final String? templateId;

  /// Release that shipped the template, or null with
  /// [templateId].
  final String? templateVersion;

  bool get hasTemplate => templateId != null;

  /// True when this kit and its template both arrived in v37.
  bool get addedInV37 => kitVersion == sukoonTemplatesV37Version;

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
      other is SukoonKitMapEntryV37 &&
      other.kitId == kitId &&
      other.kitVersion == kitVersion &&
      other.templateId == templateId &&
      other.templateVersion == templateVersion;

  @override
  int get hashCode =>
      Object.hash(kitId, kitVersion, templateId, templateVersion);
}

/// The registry of all twenty-one interactive kits and their
/// full project templates. The first eighteen rows are the
/// v36 registry reused exactly ([SukoonKitMapV36.entries] —
/// the map v36 completed at 18/18); the last three are the
/// v37 shared-life kits, each with its template in this
/// release. Coverage is stated as counts and exact permille,
/// never as a rounded compliment.
abstract final class SukoonKitMapV37 {
  /// All twenty-one kits in kit-release order (v30, v31, v32,
  /// v33, v35, v36, then the v37 three), each templated.
  static final List<SukoonKitMapEntryV37> entries =
      List<SukoonKitMapEntryV37>.unmodifiable(<SukoonKitMapEntryV37>[
        for (final SukoonKitMapEntryV36 e in SukoonKitMapV36.entries)
          SukoonKitMapEntryV37(
            kitId: e.kitId,
            labelAr: e.labelAr,
            kitVersion: e.kitVersion,
            templateId: e.templateId,
            templateVersion: e.templateVersion,
          ),
        const SukoonKitMapEntryV37(
          kitId: 'social-travel',
          labelAr: 'السفر الجماعي',
          kitVersion: sukoonTemplatesV37Version,
          templateId: 'social-travel',
          templateVersion: sukoonTemplatesV37Version,
        ),
        const SukoonKitMapEntryV37(
          kitId: 'language-learning',
          labelAr: 'تعلم لغة',
          kitVersion: sukoonTemplatesV37Version,
          templateId: 'language-learning',
          templateVersion: sukoonTemplatesV37Version,
        ),
        const SukoonKitMapEntryV37(
          kitId: 'kitchen',
          labelAr: 'المطبخ',
          kitVersion: sukoonTemplatesV37Version,
          templateId: 'kitchen',
          templateVersion: sukoonTemplatesV37Version,
        ),
      ]);

  static int get totalKits => entries.length;

  static int get templatedKits =>
      entries.where((SukoonKitMapEntryV37 e) => e.hasTemplate).length;

  static List<SukoonKitMapEntryV37> get missingTemplates => entries
      .where((SukoonKitMapEntryV37 e) => !e.hasTemplate)
      .toList(growable: false);

  /// True only when all twenty-one kits have a full template.
  static bool get isComplete => totalKits == 21 && templatedKits == totalKits;

  /// Coverage in exact permille: 21 of 21 is 1000, stated
  /// plainly; a partial map would floor, never round up.
  static int get coveragePermille =>
      totalKits <= 0 ? 0 : templatedKits * 1000 ~/ totalKits;

  /// `21/21` — the form generated metadata declares.
  static String get coverageLabel => '$templatedKits/$totalKits';

  /// The coverage before v37, from the v36 registry itself:
  /// `18/18`. Generated metadata declares every figure.
  static String get previousCoverageLabel => SukoonKitMapV36.coverageLabel;

  /// The coverage before that, from the v36 registry's own
  /// history: `15/15`, also declared in generated metadata.
  static String get earlierCoverageLabel =>
      SukoonKitMapV36.previousCoverageLabel;

  /// The first completed map, `12/12`, kept in metadata so
  /// the inherited pre-publish layers still find it declared.
  static String get earliestCoverageLabel =>
      SukoonKitMapV36.earlierCoverageLabel;

  static SukoonKitMapEntryV37? byKitId(String kitId) {
    for (final SukoonKitMapEntryV37 e in entries) {
      if (e.kitId == kitId) return e;
    }
    return null;
  }

  static String get summaryAr => isComplete
      ? 'خريطة الكيتس كاملة: $coverageLabel — الواحد وعشرين كيت '
            'كل واحد له قالب مشروع كامل، والسفر الجماعي وتعلم '
            'اللغة والمطبخ وصلوا في v37 بعد ما كانت الخريطة '
            '$previousCoverageLabel.'
      : 'خريطة الكيتس $coverageLabel: لسه '
            '${missingTemplates.map((SukoonKitMapEntryV37 e) => e.labelAr).join('، ')} '
            'من غير قالب كامل.';

  static Map<String, Object?> toJson() => <String, Object?>{
    'mapVersion': sukoonTemplatesV37Version,
    'totalKits': totalKits,
    'templatedKits': templatedKits,
    'coverage': coverageLabel,
    'previousCoverage': previousCoverageLabel,
    'earlierCoverage': earlierCoverageLabel,
    'earliestCoverage': earliestCoverageLabel,
    'coveragePermille': coveragePermille,
    'isComplete': isComplete,
    'entries': entries.map((SukoonKitMapEntryV37 e) => e.toJson()).toList(),
  };
}

// 3. Generated template project -----------------------------------------------

/// One generated v37 template: text files, real PNG icons,
/// and the deflate ZIP of the whole set under a root folder.
@immutable
class SukoonTemplateProjectV37 {
  SukoonTemplateProjectV37({
    required this.template,
    required this.spec,
    required Map<String, String> textFiles,
    required Map<String, Uint8List> iconPngs,
    required this.zipResult,
  }) : textFiles = Map<String, String>.unmodifiable(textFiles),
       iconPngs = Map<String, Uint8List>.unmodifiable(iconPngs);

  final SukoonAppTemplateV37 template;
  final SukoonProjectRecipeSpec spec;

  /// Path → text, in apply order (pubspec → code → domain →
  /// screens → tests → platform snippets → spec → docs).
  final Map<String, String> textFiles;

  /// Path → PNG bytes (Android mipmaps + 512 store icon).
  final Map<String, Uint8List> iconPngs;

  /// The whole project packed by the v28 deflate ZIP writer.
  final SukoonDeflateZipResult zipResult;

  Uint8List get zipBytes => zipResult.zipBytes;
  String get zipFileName => '${spec.dartPackageName}-sukoon-v37.zip';
  int get fileCount => textFiles.length + iconPngs.length;

  int get totalTextBytes => textFiles.values.fold<int>(
    0,
    (int sum, String t) => sum + utf8.encode(t).length,
  );

  String get summaryAr =>
      'قالب ${template.labelAr} «${spec.appNameAr}»: $fileCount ملف '
      '(${textFiles.length} نصي و${iconPngs.length} أيقونة PNG)، '
      'ثلاث شاشات دفترية وملف دومين ${template.domainFile}، '
      'وسكون مثبّتة على $sukoonTemplatesV37GitRef، وخريطة '
      'الكيتس ${SukoonKitMapV37.coverageLabel}. '
      '${zipResult.summaryAr}.';

  /// Runs the v37 pre-publish check over this exact file set.
  SukoonPrePublishReportV37 prePublish() =>
      SukoonPrePublishCheckV37.checkTemplate(this);

  /// The APK smoke plan for this project (commands only;
  /// running them is the caller's step, recorded in a result).
  SukoonApkSmokePlanV37 get smokePlan => SukoonApkSmokePlanV37.forProject(this);
}

/// Generates [SukoonTemplateProjectV37]s. Deterministic and
/// side-effect free, exactly like the v29–v36 generators:
/// writing files, `flutter create`, and compiling are the
/// caller's steps.
class SukoonTemplatesV37 {
  const SukoonTemplatesV37._();

  static SukoonTemplateProjectV37 generateSocialTravel({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV37.socialTravel, spec: spec);

  static SukoonTemplateProjectV37 generateLanguageLearning({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV37.languageLearning, spec: spec);

  static SukoonTemplateProjectV37 generateKitchen({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV37.kitchen, spec: spec);

  static List<SukoonTemplateProjectV37> generateAll() =>
      <SukoonTemplateProjectV37>[
        for (final SukoonAppTemplateV37 t in SukoonAppTemplateV37.values)
          generate(t),
      ];

  static SukoonTemplateProjectV37 generate(
    SukoonAppTemplateV37 template, {
    SukoonProjectRecipeSpec? spec,
  }) {
    final SukoonProjectRecipeSpec effective = spec ?? template.recipe;
    effective.validate();

    // Base file set from the v26 generator, re-pinned to
    // v37.0.0 the same way v29–v36 re-pinned to their refs.
    // main.dart, the widget test and the README are replaced
    // below; domain, screens and the domain test are added.
    final SukoonGeneratedProject base =
        SukoonFlutterProjectGenerator.generateFrom(effective);
    final Map<String, String> files = <String, String>{
      for (final MapEntry<String, String> e in base.files.entries)
        e.key: e.value
            .replaceAll('v26.0.0', sukoonTemplatesV37GitRef)
            .replaceAll('26.0.0', sukoonTemplatesV37Version),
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
        '${const JsonEncoder.withIndent('  ').convert(<String, Object?>{'template': template.id, 'kitId': template.kitId, 'labelAr': template.labelAr, 'sukoonVersion': sukoonTemplatesV37Version, 'sukoonGitRef': sukoonTemplatesV37GitRef, 'domainFile': template.domainFile, 'screens': template.screenFiles, 'appNameAr': effective.appNameAr, 'packageId': effective.packageId, 'kitMapCoverage': SukoonKitMapV37.coverageLabel, 'previousKitMapCoverage': SukoonKitMapV37.previousCoverageLabel, 'earlierKitMapCoverage': SukoonKitMapV37.earlierCoverageLabel, 'earliestKitMapCoverage': SukoonKitMapV37.earliestCoverageLabel})}\n';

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
    return SukoonTemplateProjectV37(
      template: template,
      spec: effective,
      textFiles: files,
      iconPngs: icons,
      zipResult: zip,
    );
  }

  static String _fill(
    String source,
    SukoonAppTemplateV37 template,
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
    SukoonAppTemplateV37 template,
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
// __APP_AR__ — تطبيق مولّد من قالب سكون UI v37.0.0.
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

const Map<SukoonAppTemplateV37, String> _domainTemplates =
    <SukoonAppTemplateV37, String>{
      SukoonAppTemplateV37.socialTravel: _socialTravelDomainTemplate,
      SukoonAppTemplateV37.languageLearning: _languageDomainTemplate,
      SukoonAppTemplateV37.kitchen: _kitchenDomainTemplate,
    };

const String _socialTravelDomainTemplate = r'''
// دومين السفر الجماعي: مصاريف بقروش كاملة بتتقسم بالتساوي
// على المشاركين وباقي القروش بيروح لأول مشاركين بترتيب
// الأعضاء، فالأرصدة (balanceOfPiastres) مجموعها صفر
// بالضبط والتسوية (settlementTransfers) بتصفّرها كلها.
// حصص الفئات بنقاط الأساس (basis points) بأكبر باقي
// ومجموعها 10000 بالضبط، والميزانية بالألف (permille).
// تنبيه الخصوصية في privacyNoteAr: الدفتر مش بينقل فلوس
// ومش بيشارك موقع أي حد من المجموعة.

/// تنبيه الخصوصية كما يتعرض للمستخدم بالحرف. ما تشيلوش
/// من شاشة التسوية: من غيره الدفتر ممكن يتفهم كأنه خدمة
/// تحويل أو تتبع موقع، وهو مش كده.
const String privacyNoteAr =
    'تنبيه صريح: الدفتر ده بيحسب الأرصدة والتسوية بس، '
    'مش بينقل فلوس ومش بيشارك موقع أي حد من المجموعة. '
    'التحويل الفعلي اتفاق بينكم بره التطبيق.';

/// عضو في المجموعة. الترتيب في القائمة هو ترتيب توزيع
/// باقي القروش وكسر التعادل في التسوية.
class MemberRecord {
  const MemberRecord({required this.id, required this.nameAr});

  final String id;
  final String nameAr;
}

/// مصروف مشترك: مين دفع، كام قرش كامل، ومين بيشاركه.
/// الفئة نص ثابت: stay, food, transport, activities, other.
class ExpenseRecord {
  const ExpenseRecord({
    required this.id,
    required this.labelAr,
    required this.payerId,
    required this.amountPiastres,
    required this.participantIds,
    required this.category,
    required this.daysAgo,
  });

  final String id;
  final String labelAr;
  final String payerId;
  final int amountPiastres;
  final List<String> participantIds;
  final String category;
  final int daysAgo;
}

/// محطة في خطة الرحلة: يومها ودقائقها المخططة وخلصت ولا لا.
class StopRecord {
  const StopRecord({
    required this.id,
    required this.labelAr,
    required this.dayOffset,
    required this.plannedMinutes,
    required this.done,
  });

  final String id;
  final String labelAr;
  final int dayOffset;
  final int plannedMinutes;
  final bool done;
}

/// تحويل تسوية واحد: fromId يدفع toId قروش كاملة.
class SettlementRecord {
  const SettlementRecord({
    required this.fromId,
    required this.toId,
    required this.amountPiastres,
  });

  final String fromId;
  final String toId;
  final int amountPiastres;
}

/// حسابات السفر الجماعي، كلها أعداد صحيحة.
abstract final class SocialTravelMath {
  /// بالألف: الجزء × 1000 ÷ الكل (قسمة صحيحة لأسفل).
  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  static int totalSpentPiastres(List<ExpenseRecord> expenses) =>
      expenses.fold(0, (int s, ExpenseRecord e) => s + e.amountPiastres);

  static int budgetPermille(List<ExpenseRecord> expenses, int budget) =>
      permille(totalSpentPiastres(expenses), budget);

  static int paidByPiastres(List<ExpenseRecord> expenses, String memberId) =>
      expenses
          .where((ExpenseRecord e) => e.payerId == memberId)
          .fold(0, (int s, ExpenseRecord e) => s + e.amountPiastres);

  /// نصيب عضو من مصروف واحد: تقسيم متساوي وباقي القروش
  /// لأول مشاركين بترتيب الأعضاء، فمجموع الأنصبة يساوي
  /// المبلغ بالقرش.
  static int shareOfPiastres(
    ExpenseRecord expense,
    List<MemberRecord> members,
    String memberId,
  ) {
    if (!expense.participantIds.contains(memberId)) return 0;
    final int n = expense.participantIds.length;
    final int base = expense.amountPiastres ~/ n;
    final int remainder = expense.amountPiastres - base * n;
    final List<String> ordered = <String>[
      for (final MemberRecord m in members)
        if (expense.participantIds.contains(m.id)) m.id,
    ];
    return base + (ordered.indexOf(memberId) < remainder ? 1 : 0);
  }

  static int owedByPiastres(
    List<ExpenseRecord> expenses,
    List<MemberRecord> members,
    String memberId,
  ) => expenses.fold(
    0,
    (int s, ExpenseRecord e) => s + shareOfPiastres(e, members, memberId),
  );

  /// المدفوع ناقص النصيب: الموجب ليه فلوس عند المجموعة.
  static int balanceOfPiastres(
    List<ExpenseRecord> expenses,
    List<MemberRecord> members,
    String memberId,
  ) =>
      paidByPiastres(expenses, memberId) -
      owedByPiastres(expenses, members, memberId);

  /// مجموع الأرصدة: صفر دائمًا، كل قرش مدفوع قرش مستحق.
  static int balanceSumPiastres(
    List<ExpenseRecord> expenses,
    List<MemberRecord> members,
  ) => members.fold(
    0,
    (int s, MemberRecord m) => s + balanceOfPiastres(expenses, members, m.id),
  );

  /// تسوية جشعة: أكبر مديون يدفع أكبر دائن، والتعادل
  /// بترتيب الأعضاء. تنفيذ التحويلات كلها بيصفّر الأرصدة.
  static List<SettlementRecord> settlementTransfers(
    List<ExpenseRecord> expenses,
    List<MemberRecord> members,
  ) {
    final Map<String, int> work = <String, int>{
      for (final MemberRecord m in members)
        m.id: balanceOfPiastres(expenses, members, m.id),
    };
    int order(String id) => members.indexWhere((MemberRecord m) => m.id == id);
    final List<String> debtors = <String>[
      for (final MemberRecord m in members)
        if (work[m.id]! < 0) m.id,
    ]..sort((String a, String b) {
      final int c = work[a]!.compareTo(work[b]!);
      return c != 0 ? c : order(a).compareTo(order(b));
    });
    final List<String> creditors = <String>[
      for (final MemberRecord m in members)
        if (work[m.id]! > 0) m.id,
    ]..sort((String a, String b) {
      final int c = work[b]!.compareTo(work[a]!);
      return c != 0 ? c : order(a).compareTo(order(b));
    });
    final List<SettlementRecord> out = <SettlementRecord>[];
    int di = 0;
    int ci = 0;
    while (di < debtors.length && ci < creditors.length) {
      final String d = debtors[di];
      final String c = creditors[ci];
      final int amount = -work[d]! < work[c]! ? -work[d]! : work[c]!;
      out.add(
        SettlementRecord(fromId: d, toId: c, amountPiastres: amount),
      );
      work[d] = work[d]! + amount;
      work[c] = work[c]! - amount;
      if (work[d] == 0) di++;
      if (work[c] == 0) ci++;
    }
    return out;
  }

  static const List<String> categories = <String>[
    'stay',
    'food',
    'transport',
    'activities',
    'other',
  ];

  static int categoryTotalPiastres(
    List<ExpenseRecord> expenses,
    String category,
  ) => expenses
      .where((ExpenseRecord e) => e.category == category)
      .fold(0, (int s, ExpenseRecord e) => s + e.amountPiastres);

  /// حصص الفئات بنقاط الأساس بأكبر باقي، مجموعها 10000
  /// بالضبط. الترتيب stay, food, transport, activities, other.
  static List<int> categoryShareBasisPoints(List<ExpenseRecord> expenses) =>
      basisPointShares(<int>[
        for (final String c in categories)
          categoryTotalPiastres(expenses, c),
      ]);

  /// أكبر باقي: حصص نقاط أساس مجموعها 10000 بالضبط.
  static List<int> basisPointShares(List<int> weights) {
    final int total = weights.fold(0, (int s, int w) => s + w);
    if (total <= 0) return List<int>.filled(weights.length, 0);
    final List<int> shares = <int>[
      for (final int w in weights) w * 10000 ~/ total,
    ];
    int left = 10000 - shares.fold(0, (int s, int v) => s + v);
    final List<int> order = List<int>.generate(weights.length, (int i) => i)
      ..sort((int a, int b) {
        final int ra = weights[a] * 10000 % total;
        final int rb = weights[b] * 10000 % total;
        return rb != ra ? rb.compareTo(ra) : a.compareTo(b);
      });
    for (final int i in order) {
      if (left <= 0) break;
      shares[i]++;
      left--;
    }
    return shares;
  }

  static int doneStopMinutes(List<StopRecord> stops) => stops
      .where((StopRecord s) => s.done)
      .fold(0, (int s, StopRecord t) => s + t.plannedMinutes);

  static int plannedStopMinutes(List<StopRecord> stops) =>
      stops.fold(0, (int s, StopRecord t) => s + t.plannedMinutes);

  static int itineraryPermille(List<StopRecord> stops) =>
      permille(doneStopMinutes(stops), plannedStopMinutes(stops));

  /// قروش كاملة كجنيهات مضبوطة: 874775 تبقى "8747.75 ج.م".
  static String formatPiastres(int piastres) {
    final int abs = piastres.abs();
    final String sign = piastres < 0 ? '-' : '';
    final int rest = abs % 100;
    if (rest == 0) return '$sign${abs ~/ 100} ج.م';
    return '$sign${abs ~/ 100}.${rest.toString().padLeft(2, '0')} ج.م';
  }

  /// بالألف كنسبة بعشرية واحدة: 437 تبقى "43.7٪".
  static String formatPermille(int permille) =>
      '${permille ~/ 10}.${permille % 10}٪';
}

/// بيانات تجريبية للعرض — أربعة أعضاء وستة مصاريف وست
/// محطات. بدّلها ببيانات مجموعتك الحقيقية.
abstract final class SocialTravelSample {
  static const String destinationAr = 'الأقصر';
  static const int budgetPiastres = 2000000;
  static const int tripDays = 4;

  static const List<MemberRecord> members = <MemberRecord>[
    MemberRecord(id: 'ahmed', nameAr: 'أحمد'),
    MemberRecord(id: 'sara', nameAr: 'سارة'),
    MemberRecord(id: 'mona', nameAr: 'منى'),
    MemberRecord(id: 'karim', nameAr: 'كريم'),
  ];

  static const List<ExpenseRecord> expenses = <ExpenseRecord>[
    ExpenseRecord(id: 'e1', labelAr: 'فندق ليلتين على النيل', payerId: 'ahmed', amountPiastres: 480000, participantIds: <String>['ahmed', 'sara', 'mona', 'karim'], category: 'stay', daysAgo: 2),
    ExpenseRecord(id: 'e2', labelAr: 'عشا جماعي أول ليلة', payerId: 'sara', amountPiastres: 126050, participantIds: <String>['ahmed', 'sara', 'mona'], category: 'food', daysAgo: 2),
    ExpenseRecord(id: 'e3', labelAr: 'عربية أجرة للمعابد', payerId: 'mona', amountPiastres: 90000, participantIds: <String>['ahmed', 'sara', 'mona', 'karim'], category: 'transport', daysAgo: 1),
    ExpenseRecord(id: 'e4', labelAr: 'تذاكر منطاد لاتنين', payerId: 'karim', amountPiastres: 45500, participantIds: <String>['sara', 'karim'], category: 'activities', daysAgo: 1),
    ExpenseRecord(id: 'e5', labelAr: 'غدا على المركب', payerId: 'ahmed', amountPiastres: 73225, participantIds: <String>['ahmed', 'mona', 'karim'], category: 'food', daysAgo: 0),
    ExpenseRecord(id: 'e6', labelAr: 'دخول المتحف للأربعة', payerId: 'sara', amountPiastres: 60000, participantIds: <String>['ahmed', 'sara', 'mona', 'karim'], category: 'activities', daysAgo: 0),
  ];

  static const List<StopRecord> stops = <StopRecord>[
    StopRecord(id: 's1', labelAr: 'الوصول وتسليم الفندق', dayOffset: 0, plannedMinutes: 60, done: true),
    StopRecord(id: 's2', labelAr: 'المدينة القديمة والسوق', dayOffset: 0, plannedMinutes: 180, done: true),
    StopRecord(id: 's3', labelAr: 'معبد الكرنك', dayOffset: 1, plannedMinutes: 150, done: true),
    StopRecord(id: 's4', labelAr: 'سوق الهدايا', dayOffset: 1, plannedMinutes: 120, done: false),
    StopRecord(id: 's5', labelAr: 'رحلة نهرية وقت الغروب', dayOffset: 2, plannedMinutes: 240, done: false),
    StopRecord(id: 's6', labelAr: 'المغادرة للمحطة', dayOffset: 3, plannedMinutes: 90, done: false),
  ];

  static String nameOf(String memberId) {
    for (final MemberRecord m in members) {
      if (m.id == memberId) return m.nameAr;
    }
    return memberId;
  }
}
''';

const String _languageDomainTemplate = r'''
// دومين تعلم اللغة: بطاقات لايتنر في صناديق من 1 لـ5،
// واحتفاظ (retentionPermille) بالألف من المراجعات الصح
// المسجلة، وحصص صناديق (boxShareBasisPoints) بنقاط
// الأساس بأكبر باقي ومجموعها 10000 بالضبط، وإتقان مرجح
// من أرقام الصناديق نفسها. تنبيه الصدق في honestyNoteAr:
// الأرقام دي مش مستوى لغة معتمد ومش اختبار تحديد مستوى.

/// تنبيه الصدق كما يتعرض للمستخدم بالحرف. ما تشيلوش من
/// شاشة التقدم: من غيره أرقام الاحتفاظ ممكن تتفهم كأنها
/// شهادة مستوى، وهي مش كده.
const String honestyNoteAr =
    'تنبيه صريح: أرقام الاحتفاظ والإتقان دي محسوبة من '
    'إجاباتك المسجلة في البطاقات والجلسات بس، مش مستوى '
    'لغة معتمد ومش اختبار تحديد مستوى ومش وعد بطلاقة.';

/// أيام لحد المراجعة الجاية لكل صندوق بعد إجابة صح.
const List<int> leitnerIntervalDays = <int>[1, 2, 4, 7, 15];

/// بطاقة مفردات: صندوقها وموعدها وسجل مراجعاتها.
/// dueInDays صفر يعني مستحقة النهارده والسالب متأخرة.
class CardRecord {
  const CardRecord({
    required this.id,
    required this.word,
    required this.meaningAr,
    required this.box,
    required this.dueInDays,
    required this.reviews,
    required this.correctReviews,
  });

  final String id;
  final String word;
  final String meaningAr;
  final int box;
  final int dueInDays;
  final int reviews;
  final int correctReviews;

  bool get isDue => dueInDays <= 0;
  bool get isOverdue => dueInDays < 0;
}

/// جلسة مذاكرة: دقائق وإجابات مسجلة، والدقة مشتقة منها.
class SessionRecord {
  const SessionRecord({
    required this.id,
    required this.labelAr,
    required this.daysAgo,
    required this.minutes,
    required this.correctAnswers,
    required this.totalAnswers,
  });

  final String id;
  final String labelAr;
  final int daysAgo;
  final int minutes;
  final int correctAnswers;
  final int totalAnswers;
}

/// حسابات تعلم اللغة، كلها أعداد صحيحة.
abstract final class LanguageMath {
  /// بالألف: الجزء × 1000 ÷ الكل (قسمة صحيحة لأسفل).
  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  static int dueCount(List<CardRecord> cards) =>
      cards.where((CardRecord c) => c.isDue).length;

  static int overdueCount(List<CardRecord> cards) =>
      cards.where((CardRecord c) => c.isOverdue).length;

  static int masteredCount(List<CardRecord> cards) =>
      cards.where((CardRecord c) => c.box >= 5).length;

  static List<int> boxCounts(List<CardRecord> cards) => <int>[
    for (int b = 1; b <= 5; b++)
      cards.where((CardRecord c) => c.box == b).length,
  ];

  /// حصص الصناديق بنقاط الأساس بأكبر باقي، مجموعها 10000
  /// بالضبط لما فيه بطاقات. الترتيب من الصندوق 1 لـ5.
  static List<int> boxShareBasisPoints(List<CardRecord> cards) =>
      basisPointShares(boxCounts(cards));

  /// أكبر باقي: حصص نقاط أساس مجموعها 10000 بالضبط.
  static List<int> basisPointShares(List<int> weights) {
    final int total = weights.fold(0, (int s, int w) => s + w);
    if (total <= 0) return List<int>.filled(weights.length, 0);
    final List<int> shares = <int>[
      for (final int w in weights) w * 10000 ~/ total,
    ];
    int left = 10000 - shares.fold(0, (int s, int v) => s + v);
    final List<int> order = List<int>.generate(weights.length, (int i) => i)
      ..sort((int a, int b) {
        final int ra = weights[a] * 10000 % total;
        final int rb = weights[b] * 10000 % total;
        return rb != ra ? rb.compareTo(ra) : a.compareTo(b);
      });
    for (final int i in order) {
      if (left <= 0) break;
      shares[i]++;
      left--;
    }
    return shares;
  }

  static int totalReviews(List<CardRecord> cards) =>
      cards.fold(0, (int s, CardRecord c) => s + c.reviews);

  static int totalCorrectReviews(List<CardRecord> cards) =>
      cards.fold(0, (int s, CardRecord c) => s + c.correctReviews);

  /// الاحتفاظ: الصح المسجل على المراجعات المسجلة بالألف.
  static int retentionPermille(List<CardRecord> cards) =>
      permille(totalCorrectReviews(cards), totalReviews(cards));

  /// الإتقان المرجح: مجموع أرقام الصناديق على سقف خمسة
  /// لكل بطاقة، بالألف المضبوط.
  static int weightedMasteryPermille(List<CardRecord> cards) => permille(
    cards.fold(0, (int s, CardRecord c) => s + c.box),
    cards.length * 5,
  );

  static int nextIntervalDays(int box) =>
      leitnerIntervalDays[box.clamp(1, 5) - 1];

  static int studyMinutesTotal(List<SessionRecord> sessions) =>
      sessions.fold(0, (int s, SessionRecord t) => s + t.minutes);

  static int todayMinutes(List<SessionRecord> sessions) => sessions
      .where((SessionRecord s) => s.daysAgo == 0)
      .fold(0, (int s, SessionRecord t) => s + t.minutes);

  static int dailyGoalPermille(
    List<SessionRecord> sessions,
    int goalMinutes,
  ) => permille(todayMinutes(sessions), goalMinutes);

  static int sessionAccuracyPermille(List<SessionRecord> sessions) =>
      permille(
        sessions.fold(0, (int s, SessionRecord t) => s + t.correctAnswers),
        sessions.fold(0, (int s, SessionRecord t) => s + t.totalAnswers),
      );

  /// السلسلة الحالية: أيام مذاكرة متتالية لحد النهارده
  /// أو امبارح، والفجوة بتوقف العد.
  static int currentStreak(List<SessionRecord> sessions) {
    final Set<int> days = sessions.map((SessionRecord s) => s.daysAgo).toSet();
    int start = days.contains(0) ? 0 : 1;
    if (!days.contains(start)) return 0;
    int streak = 0;
    while (days.contains(start)) {
      streak++;
      start++;
    }
    return streak;
  }

  /// بالألف كنسبة بعشرية واحدة: 775 تبقى "77.5٪".
  static String formatPermille(int permille) =>
      '${permille ~/ 10}.${permille % 10}٪';
}

/// بيانات تجريبية للعرض — 12 بطاقة و6 جلسات مذاكرة.
/// بدّلها ببطاقاتك وجلساتك الحقيقية.
abstract final class LanguageSample {
  static const String languageLabelAr = 'الإنجليزية';
  static const int dailyGoalMinutes = 30;

  static const List<CardRecord> cards = <CardRecord>[
    CardRecord(id: 'c1', word: 'journey', meaningAr: 'رحلة', box: 5, dueInDays: -2, reviews: 14, correctReviews: 13),
    CardRecord(id: 'c2', word: 'harbor', meaningAr: 'ميناء', box: 5, dueInDays: 3, reviews: 12, correctReviews: 11),
    CardRecord(id: 'c3', word: 'gentle', meaningAr: 'لطيف', box: 4, dueInDays: 0, reviews: 10, correctReviews: 8),
    CardRecord(id: 'c4', word: 'borrow', meaningAr: 'يستعير', box: 4, dueInDays: -1, reviews: 9, correctReviews: 7),
    CardRecord(id: 'c5', word: 'schedule', meaningAr: 'جدول مواعيد', box: 3, dueInDays: 0, reviews: 7, correctReviews: 5),
    CardRecord(id: 'c6', word: 'weather', meaningAr: 'طقس', box: 3, dueInDays: 2, reviews: 6, correctReviews: 4),
    CardRecord(id: 'c7', word: 'ticket', meaningAr: 'تذكرة', box: 2, dueInDays: -3, reviews: 5, correctReviews: 3),
    CardRecord(id: 'c8', word: 'market', meaningAr: 'سوق', box: 2, dueInDays: 1, reviews: 4, correctReviews: 2),
    CardRecord(id: 'c9', word: 'window', meaningAr: 'نافذة', box: 1, dueInDays: 0, reviews: 2, correctReviews: 1),
    CardRecord(id: 'c10', word: 'bridge', meaningAr: 'كوبري', box: 1, dueInDays: -1, reviews: 1, correctReviews: 0),
    CardRecord(id: 'c11', word: 'kitchen', meaningAr: 'مطبخ', box: 4, dueInDays: 5, reviews: 11, correctReviews: 9),
    CardRecord(id: 'c12', word: 'morning', meaningAr: 'صباح', box: 3, dueInDays: -2, reviews: 8, correctReviews: 6),
  ];

  static const List<SessionRecord> sessions = <SessionRecord>[
    SessionRecord(id: 'st0', labelAr: 'مراجعة كلمات السفر', daysAgo: 0, minutes: 25, correctAnswers: 18, totalAnswers: 20),
    SessionRecord(id: 'st1', labelAr: 'استماع قصير وكلماته', daysAgo: 1, minutes: 20, correctAnswers: 15, totalAnswers: 18),
    SessionRecord(id: 'st2', labelAr: 'بطاقات السوق والمواصلات', daysAgo: 2, minutes: 30, correctAnswers: 24, totalAnswers: 25),
    SessionRecord(id: 'st3', labelAr: 'مراجعة سريعة قبل النوم', daysAgo: 3, minutes: 15, correctAnswers: 10, totalAnswers: 12),
    SessionRecord(id: 'st5', labelAr: 'كلمات البيت والمطبخ', daysAgo: 5, minutes: 20, correctAnswers: 14, totalAnswers: 16),
    SessionRecord(id: 'st6', labelAr: 'مراجعة أسبوعية خفيفة', daysAgo: 6, minutes: 10, correctAnswers: 7, totalAnswers: 10),
  ];
}
''';

const String _kitchenDomainTemplate = r'''
// دومين المطبخ: وصفات بجرامات كاملة بتتدرج مع عدد الحصص
// بقسمة سقف مضبوطة (scaledGrams)، ومخزون بجرامات وتواريخ
// انتهاء مسجلة، وناقص محسوب لكل وصفة (missingGramsFor)
// ولقائمة التسوق كلها، وحصص نطاقات انتهاء بنقاط الأساس
// مجموعها 10000 بالضبط. تنبيه الانتهاء في
// expiryHonestyAr: الدفتر مش بيحكم على سلامة الأكل.

/// تنبيه الانتهاء كما يتعرض للمستخدم بالحرف. ما تشيلوش
/// من شاشة المخزون: التواريخ مدخلة من المستخدم والدفتر
/// مش بيحكم على سلامة الأكل ولا بيبدل تعليمات المنتج.
const String expiryHonestyAr =
    'تنبيه صريح: تواريخ الانتهاء اللي في الدفتر هي اللي '
    'انت مدخلها، والكيت مش بيحكم على سلامة الأكل ومش '
    'بديل عن بصّك وشمّك وتعليمات المنتج. لو شاكك في '
    'صنف، ما تاكلهوش واسأل مختص.';

/// سطر مكون: صنف مخزون وجراماته عند الحصص الأساسية.
class IngredientRecord {
  const IngredientRecord({required this.pantryItemId, required this.grams});

  final String pantryItemId;
  final int grams;
}

/// وصفة: حصص أساسية ودقائق تحضير وطبخ ومكونات بجرامات.
class RecipeRecord {
  const RecipeRecord({
    required this.id,
    required this.labelAr,
    required this.baseServings,
    required this.prepMinutes,
    required this.cookMinutes,
    required this.ingredients,
    required this.cookedCount,
    required this.favorite,
  });

  final String id;
  final String labelAr;
  final int baseServings;
  final int prepMinutes;
  final int cookMinutes;
  final List<IngredientRecord> ingredients;
  final int cookedCount;
  final bool favorite;

  int get totalMinutes => prepMinutes + cookMinutes;
}

/// صنف مخزون: جرامات موجودة وتاريخ انتهاء مسجل وحد قلة.
class PantryRecord {
  const PantryRecord({
    required this.id,
    required this.labelAr,
    required this.gramsOnHand,
    required this.expiresInDays,
    required this.minGrams,
  });

  final String id;
  final String labelAr;
  final int gramsOnHand;
  final int expiresInDays;
  final int minGrams;

  bool get isLow => gramsOnHand <= minGrams;
  bool get isExpired => expiresInDays < 0;
}

/// حسابات المطبخ، كلها أعداد صحيحة.
abstract final class KitchenMath {
  /// بالألف: الجزء × 1000 ÷ الكل (قسمة صحيحة لأسفل).
  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  /// قسمة سقف لأعداد غير سالبة على موجب.
  static int ceilDiv(int a, int b) => (a + b - 1) ~/ b;

  /// جرامات مكون عند عدد حصص: سقف(الجرامات × الحصص ÷
  /// الحصص الأساسية)، فالمقياس عمره ما ينقص عن المطلوب.
  static int scaledGrams(
    RecipeRecord recipe,
    IngredientRecord ingredient,
    int servings,
  ) => ceilDiv(ingredient.grams * servings, recipe.baseServings);

  static int scaledTotalGrams(RecipeRecord recipe, int servings) =>
      recipe.ingredients.fold(
        0,
        (int s, IngredientRecord i) => s + scaledGrams(recipe, i, servings),
      );

  static int onHandGrams(List<PantryRecord> pantry, String itemId) {
    for (final PantryRecord p in pantry) {
      if (p.id == itemId) return p.gramsOnHand;
    }
    return 0;
  }

  /// الناقص بالجرام لوصفة عند عدد حصص (الأساسية افتراضيًا).
  static int missingGramsFor(
    RecipeRecord recipe,
    List<PantryRecord> pantry, {
    int? servings,
  }) {
    final int target = servings ?? recipe.baseServings;
    int missing = 0;
    for (final IngredientRecord i in recipe.ingredients) {
      final int need = scaledGrams(recipe, i, target);
      final int have = onHandGrams(pantry, i.pantryItemId);
      if (need > have) missing += need - have;
    }
    return missing;
  }

  static int availableIngredientCount(
    RecipeRecord recipe,
    List<PantryRecord> pantry, {
    int? servings,
  }) {
    final int target = servings ?? recipe.baseServings;
    return recipe.ingredients
        .where(
          (IngredientRecord i) =>
              onHandGrams(pantry, i.pantryItemId) >=
              scaledGrams(recipe, i, target),
        )
        .length;
  }

  /// المكونات المكفية على كل المكونات بالألف المضبوط.
  static int canCookPermille(
    RecipeRecord recipe,
    List<PantryRecord> pantry, {
    int? servings,
  }) => permille(
    availableIngredientCount(recipe, pantry, servings: servings),
    recipe.ingredients.length,
  );

  static bool canCook(
    RecipeRecord recipe,
    List<PantryRecord> pantry, {
    int? servings,
  }) => missingGramsFor(recipe, pantry, servings: servings) == 0;

  static int cookableRecipeCount(
    List<RecipeRecord> recipes,
    List<PantryRecord> pantry,
  ) => recipes.where((RecipeRecord r) => canCook(r, pantry)).length;

  /// ناقص قائمة التسوق: مجموع احتياج الوصفات كلها بحصصها
  /// الأساسية ناقص الموجود، بالجرام المضبوط.
  static int shoppingMissingGrams(
    List<RecipeRecord> recipes,
    List<PantryRecord> pantry,
  ) {
    final Map<String, int> need = <String, int>{};
    for (final RecipeRecord r in recipes) {
      for (final IngredientRecord i in r.ingredients) {
        need[i.pantryItemId] =
            (need[i.pantryItemId] ?? 0) + scaledGrams(r, i, r.baseServings);
      }
    }
    int missing = 0;
    for (final MapEntry<String, int> e in need.entries) {
      final int have = onHandGrams(pantry, e.key);
      if (e.value > have) missing += e.value - have;
    }
    return missing;
  }

  static int pantryGramsTotal(List<PantryRecord> pantry) =>
      pantry.fold(0, (int s, PantryRecord p) => s + p.gramsOnHand);

  static int lowStockCount(List<PantryRecord> pantry) =>
      pantry.where((PantryRecord p) => p.isLow).length;

  static int expiredCount(List<PantryRecord> pantry) =>
      pantry.where((PantryRecord p) => p.isExpired).length;

  /// نطاقات الانتهاء: عدّى، خلال 3 أيام، خلال أسبوع، بعد كده.
  static List<int> expiryBandCounts(List<PantryRecord> pantry) => <int>[
    pantry.where((PantryRecord p) => p.expiresInDays < 0).length,
    pantry
        .where((PantryRecord p) => p.expiresInDays >= 0 && p.expiresInDays <= 3)
        .length,
    pantry
        .where((PantryRecord p) => p.expiresInDays >= 4 && p.expiresInDays <= 7)
        .length,
    pantry.where((PantryRecord p) => p.expiresInDays > 7).length,
  ];

  /// حصص نطاقات الانتهاء بنقاط الأساس بأكبر باقي،
  /// مجموعها 10000 بالضبط لما فيه مخزون.
  static List<int> expiryShareBasisPoints(List<PantryRecord> pantry) =>
      basisPointShares(expiryBandCounts(pantry));

  /// أكبر باقي: حصص نقاط أساس مجموعها 10000 بالضبط.
  static List<int> basisPointShares(List<int> weights) {
    final int total = weights.fold(0, (int s, int w) => s + w);
    if (total <= 0) return List<int>.filled(weights.length, 0);
    final List<int> shares = <int>[
      for (final int w in weights) w * 10000 ~/ total,
    ];
    int left = 10000 - shares.fold(0, (int s, int v) => s + v);
    final List<int> order = List<int>.generate(weights.length, (int i) => i)
      ..sort((int a, int b) {
        final int ra = weights[a] * 10000 % total;
        final int rb = weights[b] * 10000 % total;
        return rb != ra ? rb.compareTo(ra) : a.compareTo(b);
      });
    for (final int i in order) {
      if (left <= 0) break;
      shares[i]++;
      left--;
    }
    return shares;
  }

  /// جرامات كاملة: 650 تبقى "650 جم" و1800 تبقى "1.8 كجم".
  static String formatGrams(int grams) {
    if (grams < 1000) return '$grams جم';
    final int rest = grams % 1000;
    if (rest == 0) return '${grams ~/ 1000} كجم';
    String frac = rest.toString().padLeft(3, '0');
    while (frac.endsWith('0')) {
      frac = frac.substring(0, frac.length - 1);
    }
    return '${grams ~/ 1000}.$frac كجم';
  }

  /// بالألف كنسبة بعشرية واحدة: 750 تبقى "75.0٪".
  static String formatPermille(int permille) =>
      '${permille ~/ 10}.${permille % 10}٪';
}

/// بيانات تجريبية للعرض — أربع وصفات وعشرة أصناف مخزون.
/// بدّلها بوصفاتك ومخزونك الحقيقي.
abstract final class KitchenSample {
  static const List<RecipeRecord> recipes = <RecipeRecord>[
    RecipeRecord(id: 'koshari', labelAr: 'كشري بيتي', baseServings: 4, prepMinutes: 20, cookMinutes: 45, ingredients: <IngredientRecord>[IngredientRecord(pantryItemId: 'rice', grams: 400), IngredientRecord(pantryItemId: 'lentils', grams: 300), IngredientRecord(pantryItemId: 'onion', grams: 200), IngredientRecord(pantryItemId: 'tomato', grams: 300), IngredientRecord(pantryItemId: 'oil', grams: 60)], cookedCount: 6, favorite: true),
    RecipeRecord(id: 'chicken-rice', labelAr: 'فراخ وأرز', baseServings: 4, prepMinutes: 15, cookMinutes: 40, ingredients: <IngredientRecord>[IngredientRecord(pantryItemId: 'chicken', grams: 800), IngredientRecord(pantryItemId: 'rice', grams: 400), IngredientRecord(pantryItemId: 'onion', grams: 150), IngredientRecord(pantryItemId: 'oil', grams: 40)], cookedCount: 4, favorite: false),
    RecipeRecord(id: 'omelette', labelAr: 'أومليت بالجبنة', baseServings: 2, prepMinutes: 5, cookMinutes: 10, ingredients: <IngredientRecord>[IngredientRecord(pantryItemId: 'eggs', grams: 240), IngredientRecord(pantryItemId: 'cheese', grams: 80), IngredientRecord(pantryItemId: 'milk', grams: 100), IngredientRecord(pantryItemId: 'tomato', grams: 150)], cookedCount: 9, favorite: true),
    RecipeRecord(id: 'flatbread', labelAr: 'عيش بلدي', baseServings: 6, prepMinutes: 30, cookMinutes: 20, ingredients: <IngredientRecord>[IngredientRecord(pantryItemId: 'flour', grams: 600), IngredientRecord(pantryItemId: 'oil', grams: 30)], cookedCount: 2, favorite: false),
  ];

  static const List<PantryRecord> pantry = <PantryRecord>[
    PantryRecord(id: 'rice', labelAr: 'أرز', gramsOnHand: 1800, expiresInDays: 60, minGrams: 500),
    PantryRecord(id: 'lentils', labelAr: 'عدس', gramsOnHand: 700, expiresInDays: 45, minGrams: 300),
    PantryRecord(id: 'tomato', labelAr: 'طماطم', gramsOnHand: 900, expiresInDays: 2, minGrams: 400),
    PantryRecord(id: 'onion', labelAr: 'بصل', gramsOnHand: 650, expiresInDays: 9, minGrams: 300),
    PantryRecord(id: 'chicken', labelAr: 'فراخ', gramsOnHand: 1200, expiresInDays: 1, minGrams: 500),
    PantryRecord(id: 'oil', labelAr: 'زيت', gramsOnHand: 100, expiresInDays: 90, minGrams: 200),
    PantryRecord(id: 'flour', labelAr: 'دقيق', gramsOnHand: 1500, expiresInDays: 30, minGrams: 500),
    PantryRecord(id: 'milk', labelAr: 'لبن', gramsOnHand: 300, expiresInDays: -1, minGrams: 300),
    PantryRecord(id: 'eggs', labelAr: 'بيض', gramsOnHand: 180, expiresInDays: 5, minGrams: 240),
    PantryRecord(id: 'cheese', labelAr: 'جبنة', gramsOnHand: 60, expiresInDays: 4, minGrams: 200),
  ];
}
''';

const Map<SukoonAppTemplateV37, List<String>> _screenTemplates =
    <SukoonAppTemplateV37, List<String>>{
      SukoonAppTemplateV37.socialTravel: <String>[
        _tripScreenTemplate,
        _expensesScreenTemplate,
        _settlementScreenTemplate,
      ],
      SukoonAppTemplateV37.languageLearning: <String>[
        _languageTodayScreenTemplate,
        _cardsScreenTemplate,
        _progressScreenTemplate,
      ],
      SukoonAppTemplateV37.kitchen: <String>[
        _recipesScreenTemplate,
        _pantryScreenTemplate,
        _shoppingScreenTemplate,
      ],
    };

const String _tripScreenTemplate = r'''
// رحلة السفر الجماعي: الميزانية والمصروف والخطة بالدقائق
// في دفتر واحد. البيانات تجريبية (SocialTravelSample) لحد
// ما تربط رحلتك الحقيقية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/social_travel_domain.dart';

class TripScreen extends StatelessWidget {
  const TripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<ExpenseRecord> expenses = SocialTravelSample.expenses;
    const List<StopRecord> stops = SocialTravelSample.stops;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الرحلة',
              title: 'رحلة ${SocialTravelSample.destinationAr}: '
                  '${SocialTravelMath.formatPiastres(SocialTravelMath.totalSpentPiastres(expenses))}',
              lede: 'من ميزانية '
                  '${SocialTravelMath.formatPiastres(SocialTravelSample.budgetPiastres)} '
                  '(${SocialTravelMath.formatPermille(SocialTravelMath.budgetPermille(expenses, SocialTravelSample.budgetPiastres))} '
                  'اتصرف) على ${SocialTravelSample.members.length} أعضاء '
                  'و${SocialTravelSample.tripDays} أيام. بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < stops.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: stops[i].labelAr,
                value: stops[i].done ? 'خلصت' : 'لسه',
                note: 'اليوم ${stops[i].dayOffset + 1} · '
                    '${stops[i].plannedMinutes} دقيقة مخططة · الخطة '
                    '${SocialTravelMath.formatPermille(SocialTravelMath.itineraryPermille(stops))} بالدقائق',
                showHairline: i + 1 < stops.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _expensesScreenTemplate = r'''
// مصاريف السفر الجماعي: كل مصروف سطر بدافعه ومشاركيه
// ومبلغه بالقرش، وحصص الفئات مجموعها مية في المية.
// البيانات تجريبية (SocialTravelSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/social_travel_domain.dart';

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  String _categoryAr(String category) => switch (category) {
    'stay' => 'إقامة',
    'food' => 'أكل',
    'transport' => 'مواصلات',
    'activities' => 'أنشطة',
    _ => 'أخرى',
  };

  @override
  Widget build(BuildContext context) {
    const List<ExpenseRecord> expenses = SocialTravelSample.expenses;
    final List<int> shares =
        SocialTravelMath.categoryShareBasisPoints(expenses);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · المصاريف',
              title: '${expenses.length} مصاريف بمجموع '
                  '${SocialTravelMath.formatPiastres(SocialTravelMath.totalSpentPiastres(expenses))}',
              lede: 'إقامة ${shares[0] / 100}٪ وأكل ${shares[1] / 100}٪ '
                  'ومواصلات ${shares[2] / 100}٪ وأنشطة ${shares[3] / 100}٪، '
                  'والمجموع مية في المية بالضبط. بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < expenses.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: expenses[i].labelAr,
                value: SocialTravelMath.formatPiastres(
                  expenses[i].amountPiastres,
                ),
                note: '${_categoryAr(expenses[i].category)} · دفع '
                    '${SocialTravelSample.nameOf(expenses[i].payerId)} · على '
                    '${expenses[i].participantIds.length} أعضاء',
                showHairline: i + 1 < expenses.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _settlementScreenTemplate = r'''
// تسوية السفر الجماعي: أرصدة الأعضاء مجموعها صفر
// والتحويلات اللي بتصفرها، وتنبيه الخصوصية بالحرف.
// البيانات تجريبية (SocialTravelSample): مفيش فلوس بتتنقل
// هنا ومفيش موقع بيتمشارك.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/social_travel_domain.dart';

class SettlementScreen extends StatelessWidget {
  const SettlementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<ExpenseRecord> expenses = SocialTravelSample.expenses;
    const List<MemberRecord> members = SocialTravelSample.members;
    final List<SettlementRecord> transfers =
        SocialTravelMath.settlementTransfers(expenses, members);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            const SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · التسوية',
              title: 'الأرصدة مجموعها صفر بالقرش',
              lede: privacyNoteAr,
              numeral: '03',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < members.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: members[i].nameAr,
                value: SocialTravelMath.formatPiastres(
                  SocialTravelMath.balanceOfPiastres(
                    expenses,
                    members,
                    members[i].id,
                  ),
                ),
                note: 'دفع '
                    '${SocialTravelMath.formatPiastres(SocialTravelMath.paidByPiastres(expenses, members[i].id))} · '
                    'نصيبه '
                    '${SocialTravelMath.formatPiastres(SocialTravelMath.owedByPiastres(expenses, members, members[i].id))}',
              ),
            const SizedBox(height: 12),
            for (int i = 0; i < transfers.length; i++)
              SukoonSpecimenRow(
                index: 'ت${i + 1}',
                label: '${SocialTravelSample.nameOf(transfers[i].fromId)} يدفع '
                    '${SocialTravelSample.nameOf(transfers[i].toId)}',
                value: SocialTravelMath.formatPiastres(
                  transfers[i].amountPiastres,
                ),
                note: 'تحويل تسوية محسوب، التنفيذ اتفاق بره التطبيق',
                showHairline: i + 1 < transfers.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _languageTodayScreenTemplate = r'''
// يوم تعلم اللغة: هدف الدقائق والبطاقات المستحقة وسلسلة
// المذاكرة. البيانات تجريبية (LanguageSample) لحد ما تربط
// مذاكرتك الحقيقية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/language_learning_domain.dart';

class LanguageTodayScreen extends StatelessWidget {
  const LanguageTodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<CardRecord> cards = LanguageSample.cards;
    const List<SessionRecord> sessions = LanguageSample.sessions;
    final List<CardRecord> due = <CardRecord>[
      for (final CardRecord c in cards)
        if (c.isDue) c,
    ];
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · اليوم',
              title: '${LanguageMath.dueCount(cards)} بطاقات مستحقة النهارده',
              lede: 'ذاكرت ${LanguageMath.todayMinutes(sessions)} دقيقة من '
                  'هدف ${LanguageSample.dailyGoalMinutes} '
                  '(${LanguageMath.formatPermille(LanguageMath.dailyGoalPermille(sessions, LanguageSample.dailyGoalMinutes))})، '
                  'وسلسلة ${LanguageMath.currentStreak(sessions)} أيام، '
                  'ومتأخرة ${LanguageMath.overdueCount(cards)} بطاقات. '
                  'بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < due.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: '${due[i].word} — ${due[i].meaningAr}',
                value: 'صندوق ${due[i].box}',
                note: due[i].isOverdue
                    ? 'متأخرة ${-due[i].dueInDays} أيام · '
                          '${due[i].correctReviews} من ${due[i].reviews} صح'
                    : 'مستحقة النهارده · '
                          '${due[i].correctReviews} من ${due[i].reviews} صح',
                showHairline: i + 1 < due.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _cardsScreenTemplate = r'''
// بطاقات تعلم اللغة: كل بطاقة سطر بصندوقها وموعدها وسجل
// مراجعاتها، وحصص الصناديق مجموعها مية في المية.
// البيانات تجريبية (LanguageSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/language_learning_domain.dart';

class CardsScreen extends StatelessWidget {
  const CardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<CardRecord> cards = LanguageSample.cards;
    final List<int> shares = LanguageMath.boxShareBasisPoints(cards);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · البطاقات',
              title: '${cards.length} بطاقة في خمسة صناديق',
              lede: 'الصندوق الأول ${shares[0] / 100}٪ والثالث '
                  '${shares[2] / 100}٪ والخامس ${shares[4] / 100}٪، '
                  'والمجموع مية في المية بالضبط. بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < cards.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: '${cards[i].word} — ${cards[i].meaningAr}',
                value: 'صندوق ${cards[i].box}',
                note: cards[i].isDue
                    ? 'مستحقة · ${cards[i].correctReviews} من '
                          '${cards[i].reviews} مراجعة صح'
                    : 'بعد ${cards[i].dueInDays} أيام · '
                          '${cards[i].correctReviews} من '
                          '${cards[i].reviews} مراجعة صح',
                showHairline: i + 1 < cards.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _progressScreenTemplate = r'''
// تقدم تعلم اللغة: الاحتفاظ والإتقان المرجح ودقة الجلسات
// من السجل المسجل، وتنبيه الصدق بالحرف. البيانات
// تجريبية (LanguageSample): الأرقام مش مستوى معتمد.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/language_learning_domain.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<CardRecord> cards = LanguageSample.cards;
    const List<SessionRecord> sessions = LanguageSample.sessions;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · التقدم',
              title: 'الاحتفاظ '
                  '${LanguageMath.formatPermille(LanguageMath.retentionPermille(cards))}',
              lede: honestyNoteAr,
              numeral: '03',
            ),
            const SizedBox(height: 24),
            SukoonSpecimenRow(
              index: '٠١',
              label: 'إجابات صح مسجلة',
              value: '${LanguageMath.totalCorrectReviews(cards)} من '
                  '${LanguageMath.totalReviews(cards)} مراجعة',
              note: 'الاحتفاظ محسوب من السجل، مش مكتوب على جنبه',
            ),
            SukoonSpecimenRow(
              index: '٠٢',
              label: 'الإتقان المرجح بالصناديق',
              value: LanguageMath.formatPermille(
                LanguageMath.weightedMasteryPermille(cards),
              ),
              note: 'في الصندوق الخامس ${LanguageMath.masteredCount(cards)} '
                  'من ${cards.length} بطاقة',
            ),
            SukoonSpecimenRow(
              index: '٠٣',
              label: 'دقة جلسات المذاكرة',
              value: LanguageMath.formatPermille(
                LanguageMath.sessionAccuracyPermille(sessions),
              ),
              note: '${LanguageMath.studyMinutesTotal(sessions)} دقيقة في '
                  '${sessions.length} جلسات مسجلة',
              showHairline: false,
            ),
          ],
        ),
      ),
    );
  }
}
''';

const String _recipesScreenTemplate = r'''
// وصفات المطبخ: كل وصفة سطر بحصصها ووقتها وجراماتها
// وجاهزيتها من المخزون. البيانات تجريبية (KitchenSample)
// لحد ما تربط وصفاتك الحقيقية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/kitchen_domain.dart';

class RecipesScreen extends StatelessWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<RecipeRecord> recipes = KitchenSample.recipes;
    const List<PantryRecord> pantry = KitchenSample.pantry;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الوصفات',
              title: '${KitchenMath.cookableRecipeCount(recipes, pantry)} '
                  'وصفات تتطبخ دلوقتي من ${recipes.length}',
              lede: 'الجاهزية محسوبة من جرامات المخزون عند الحصص '
                  'الأساسية لكل وصفة، والناقص بالجرام المضبوط. '
                  'بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < recipes.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: recipes[i].labelAr,
                value: KitchenMath.canCook(recipes[i], pantry)
                    ? 'جاهزة'
                    : 'ناقص ${KitchenMath.formatGrams(KitchenMath.missingGramsFor(recipes[i], pantry))}',
                note: '${recipes[i].baseServings} حصص · '
                    '${recipes[i].totalMinutes} دقيقة · '
                    '${KitchenMath.formatGrams(KitchenMath.scaledTotalGrams(recipes[i], recipes[i].baseServings))} مكونات · '
                    'اتطبخت ${recipes[i].cookedCount} مرة',
                showHairline: i + 1 < recipes.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _pantryScreenTemplate = r'''
// مخزون المطبخ: كل صنف سطر بجراماته وتاريخه المسجل وحد
// قلته، وتنبيه الانتهاء بالحرف. البيانات تجريبية
// (KitchenSample): الدفتر مش بيحكم على سلامة الأكل.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/kitchen_domain.dart';

class PantryScreen extends StatelessWidget {
  const PantryScreen({super.key});

  String _expiryAr(PantryRecord item) {
    if (item.expiresInDays < 0) {
      return 'عدّى تاريخه المسجل من ${-item.expiresInDays} أيام';
    }
    if (item.expiresInDays == 0) return 'تاريخه المسجل النهارده';
    return 'ينتهي بعد ${item.expiresInDays} أيام';
  }

  @override
  Widget build(BuildContext context) {
    const List<PantryRecord> pantry = KitchenSample.pantry;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · المخزون',
              title: '${KitchenMath.formatGrams(KitchenMath.pantryGramsTotal(pantry))} '
                  'في ${pantry.length} أصناف',
              lede: expiryHonestyAr,
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < pantry.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: pantry[i].labelAr,
                value: KitchenMath.formatGrams(pantry[i].gramsOnHand),
                note: '${_expiryAr(pantry[i])} · حد القلة '
                    '${KitchenMath.formatGrams(pantry[i].minGrams)}'
                    '${pantry[i].isLow ? ' · قليل دلوقتي' : ''}',
                showHairline: i + 1 < pantry.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _shoppingScreenTemplate = r'''
// تسوق المطبخ: الناقص بالجرام عشان الوصفات كلها تتعمل
// مرة واحدة بحصصها الأساسية، وحصص نطاقات الانتهاء.
// البيانات تجريبية (KitchenSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/kitchen_domain.dart';

class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<RecipeRecord> recipes = KitchenSample.recipes;
    const List<PantryRecord> pantry = KitchenSample.pantry;
    final List<int> shares = KitchenMath.expiryShareBasisPoints(pantry);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · التسوق',
              title: 'ناقص '
                  '${KitchenMath.formatGrams(KitchenMath.shoppingMissingGrams(recipes, pantry))} '
                  'للوصفات كلها',
              lede: 'أصناف قليلة ${KitchenMath.lowStockCount(pantry)} وعدّى '
                  'تاريخها المسجل ${KitchenMath.expiredCount(pantry)}، '
                  'وحصص الانتهاء مجموعها مية في المية. بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < recipes.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: recipes[i].labelAr,
                value: KitchenMath.missingGramsFor(recipes[i], pantry) == 0
                    ? 'مكفية'
                    : 'ناقص ${KitchenMath.formatGrams(KitchenMath.missingGramsFor(recipes[i], pantry))}',
                note: 'جاهزية '
                    '${KitchenMath.formatPermille(KitchenMath.canCookPermille(recipes[i], pantry))} '
                    'من مكوناتها عند ${recipes[i].baseServings} حصص',
              ),
            const SizedBox(height: 12),
            SukoonSpecimenRow(
              index: '٠٥',
              label: 'توزيع انتهاء المخزون',
              value: 'لسه بدري ${shares[3] / 100}٪',
              note: 'عدّى ${shares[0] / 100}٪ وقريب ${shares[1] / 100}٪ '
                  'وأسبوع ${shares[2] / 100}٪، والمجموع مية في المية',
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

const Map<SukoonAppTemplateV37, String> _domainTestTemplates =
    <SukoonAppTemplateV37, String>{
      SukoonAppTemplateV37.socialTravel: _socialTravelDomainTestTemplate,
      SukoonAppTemplateV37.languageLearning: _languageDomainTestTemplate,
      SukoonAppTemplateV37.kitchen: _kitchenDomainTestTemplate,
    };

const String _socialTravelDomainTestTemplate = r'''
// اختبارات دومين السفر الجماعي: أرصدة مجموعها صفر وتسوية
// بتصفرها وحصص فئات مجموعها 10000 وتنبيه خصوصية صريح،
// من البيانات التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/social_travel_domain.dart';

void main() {
  test('المصروف والميزانية والخطة بالألف المضبوط', () {
    const List<ExpenseRecord> expenses = SocialTravelSample.expenses;
    expect(expenses, hasLength(6));
    // المجموع 480000+126050+90000+45500+73225+60000.
    expect(SocialTravelMath.totalSpentPiastres(expenses), 874775);
    // 874775 من ميزانية 2000000 يعني 437 بالألف (لأسفل).
    expect(
      SocialTravelMath.budgetPermille(
        expenses,
        SocialTravelSample.budgetPiastres,
      ),
      437,
    );
    // الخطة: 390 دقيقة معمولة من 840 يعني 464 بالألف.
    expect(SocialTravelMath.doneStopMinutes(SocialTravelSample.stops), 390);
    expect(
      SocialTravelMath.plannedStopMinutes(SocialTravelSample.stops),
      840,
    );
    expect(SocialTravelMath.itineraryPermille(SocialTravelSample.stops), 464);
    expect(SocialTravelMath.formatPiastres(874775), '8747.75 ج.م');
    expect(SocialTravelMath.formatPiastres(-36217), '-362.17 ج.م');
  });

  test('الأرصدة مجموعها صفر وباقي القروش بترتيب الأعضاء', () {
    const List<ExpenseRecord> expenses = SocialTravelSample.expenses;
    const List<MemberRecord> members = SocialTravelSample.members;
    // عشا 126050 على ثلاثة: 42017 و42017 و42016 بالترتيب.
    expect(
      SocialTravelMath.shareOfPiastres(expenses[1], members, 'ahmed'),
      42017,
    );
    expect(
      SocialTravelMath.shareOfPiastres(expenses[1], members, 'sara'),
      42017,
    );
    expect(
      SocialTravelMath.shareOfPiastres(expenses[1], members, 'mona'),
      42016,
    );
    expect(
      SocialTravelMath.balanceOfPiastres(expenses, members, 'ahmed'),
      329299,
    );
    expect(
      SocialTravelMath.balanceOfPiastres(expenses, members, 'sara'),
      -36217,
    );
    expect(
      SocialTravelMath.balanceOfPiastres(expenses, members, 'mona'),
      -133924,
    );
    expect(
      SocialTravelMath.balanceOfPiastres(expenses, members, 'karim'),
      -159158,
    );
    expect(SocialTravelMath.balanceSumPiastres(expenses, members), 0);
  });

  test('التسوية وحصص الفئات وتنبيه الخصوصية', () {
    const List<ExpenseRecord> expenses = SocialTravelSample.expenses;
    const List<MemberRecord> members = SocialTravelSample.members;
    final List<SettlementRecord> transfers =
        SocialTravelMath.settlementTransfers(expenses, members);
    expect(transfers, hasLength(3));
    expect(transfers[0].fromId, 'karim');
    expect(transfers[0].toId, 'ahmed');
    expect(transfers[0].amountPiastres, 159158);
    expect(transfers[1].fromId, 'mona');
    expect(transfers[1].amountPiastres, 133924);
    expect(transfers[2].fromId, 'sara');
    expect(transfers[2].amountPiastres, 36217);
    final List<int> shares =
        SocialTravelMath.categoryShareBasisPoints(expenses);
    expect(shares, <int>[5487, 2278, 1029, 1206, 0]);
    expect(shares.fold(0, (int s, int v) => s + v), 10000);
    // أوزان محرجة: تلاتة متساويين ما بيجمعوش 9999.
    expect(SocialTravelMath.basisPointShares(<int>[1, 1, 1]),
        <int>[3334, 3333, 3333]);
    expect(privacyNoteAr, contains('مش بينقل فلوس'));
    expect(privacyNoteAr, contains('مش بيشارك موقع'));
  });
}
''';

const String _languageDomainTestTemplate = r'''
// اختبارات دومين تعلم اللغة: احتفاظ بالألف وحصص صناديق
// مجموعها 10000 وإتقان مرجح وتنبيه صدق، من البيانات
// التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/language_learning_domain.dart';

void main() {
  test('المستحق والمتأخر والماستر من السجل', () {
    const List<CardRecord> cards = LanguageSample.cards;
    expect(cards, hasLength(12));
    expect(LanguageMath.dueCount(cards), 8);
    expect(LanguageMath.overdueCount(cards), 5);
    expect(LanguageMath.masteredCount(cards), 2);
    expect(LanguageMath.boxCounts(cards), <int>[2, 2, 3, 3, 2]);
    expect(LanguageMath.nextIntervalDays(1), 1);
    expect(LanguageMath.nextIntervalDays(5), 15);
  });

  test('الاحتفاظ والإتقان وحصص الصناديق المضبوطة', () {
    const List<CardRecord> cards = LanguageSample.cards;
    // 69 إجابة صح في 89 مراجعة يعني 775 بالألف (لأسفل).
    expect(LanguageMath.totalReviews(cards), 89);
    expect(LanguageMath.totalCorrectReviews(cards), 69);
    expect(LanguageMath.retentionPermille(cards), 775);
    // مجموع الصناديق 37 على سقف 60 يعني 616 بالألف.
    expect(LanguageMath.weightedMasteryPermille(cards), 616);
    final List<int> shares = LanguageMath.boxShareBasisPoints(cards);
    expect(shares, <int>[1667, 1667, 2500, 2500, 1666]);
    expect(shares.fold(0, (int s, int v) => s + v), 10000);
    expect(LanguageMath.basisPointShares(<int>[1, 1, 1]),
        <int>[3334, 3333, 3333]);
    expect(LanguageMath.formatPermille(775), '77.5٪');
  });

  test('الجلسات: هدف ودقة وسلسلة وتنبيه صدق', () {
    const List<SessionRecord> sessions = LanguageSample.sessions;
    expect(LanguageMath.studyMinutesTotal(sessions), 120);
    // 25 دقيقة النهارده من هدف 30 يعني 833 بالألف.
    expect(
      LanguageMath.dailyGoalPermille(
        sessions,
        LanguageSample.dailyGoalMinutes,
      ),
      833,
    );
    // 88 إجابة صح في 101 سؤال يعني 871 بالألف.
    expect(LanguageMath.sessionAccuracyPermille(sessions), 871);
    expect(LanguageMath.currentStreak(sessions), 4);
    expect(honestyNoteAr, contains('مش مستوى لغة معتمد'));
    expect(honestyNoteAr, contains('مش اختبار تحديد مستوى'));
  });
}
''';

const String _kitchenDomainTestTemplate = r'''
// اختبارات دومين المطبخ: جرامات متدرجة بسقف مضبوط وناقص
// بالجرام وحصص انتهاء مجموعها 10000 وتنبيه سلامة صريح،
// من البيانات التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/kitchen_domain.dart';

void main() {
  test('المخزون والجاهزية والناقص بالجرام', () {
    const List<RecipeRecord> recipes = KitchenSample.recipes;
    const List<PantryRecord> pantry = KitchenSample.pantry;
    expect(KitchenMath.pantryGramsTotal(pantry), 7390);
    expect(KitchenMath.lowStockCount(pantry), 4);
    expect(KitchenMath.expiredCount(pantry), 1);
    // ثلاث وصفات من أربعة تتطبخ بحصصها الأساسية.
    expect(KitchenMath.cookableRecipeCount(recipes, pantry), 3);
    // الأومليت ناقصه بيض 60 وجبنة 20 يعني 80 جم.
    expect(KitchenMath.missingGramsFor(recipes[2], pantry), 80);
    expect(KitchenMath.canCookPermille(recipes[2], pantry), 500);
    expect(KitchenMath.canCook(recipes[0], pantry), isTrue);
    // قائمة التسوق: بيض 60 وزيت 30 وجبنة 20 يعني 110 جم.
    expect(KitchenMath.shoppingMissingGrams(recipes, pantry), 110);
  });

  test('التدرج بقسمة سقف ما بينقصش عن المطلوب', () {
    const List<RecipeRecord> recipes = KitchenSample.recipes;
    const List<PantryRecord> pantry = KitchenSample.pantry;
    // بصل الفراخ والأرز: 150 جم لأربعة تبقى 113 لثلاثة.
    expect(
      KitchenMath.scaledGrams(recipes[1], recipes[1].ingredients[2], 3),
      113,
    );
    expect(KitchenMath.scaledTotalGrams(recipes[0], 4), 1260);
    // فراخ وأرز لثمانية: الفراخ 1600 والموجود 1200.
    expect(
      KitchenMath.missingGramsFor(recipes[1], pantry, servings: 8),
      400,
    );
    expect(KitchenMath.formatGrams(1800), '1.8 كجم');
    expect(KitchenMath.formatGrams(650), '650 جم');
  });

  test('حصص الانتهاء مجموعها 10000 وتنبيه السلامة', () {
    const List<PantryRecord> pantry = KitchenSample.pantry;
    expect(KitchenMath.expiryBandCounts(pantry), <int>[1, 2, 2, 5]);
    final List<int> shares = KitchenMath.expiryShareBasisPoints(pantry);
    expect(shares, <int>[1000, 2000, 2000, 5000]);
    expect(shares.fold(0, (int s, int v) => s + v), 10000);
    expect(KitchenMath.basisPointShares(<int>[1, 1, 1]),
        <int>[3334, 3333, 3333]);
    expect(expiryHonestyAr, contains('مش بيحكم على سلامة الأكل'));
    expect(expiryHonestyAr, contains('ما تاكلهوش'));
  });
}
''';

const String _readmeTemplate = r'''
# __APP_AR__ (__APP_EN__)

__DESCRIPTION_AR__

مشروع Flutter مولّد من قالب سكون UI v37.0.0: ثلاث شاشات دفترية
(__LABEL1__، __LABEL2__، __LABEL3__) وملف دومين نقي
`__DOMAIN_FILE__` حساباته بأعداد صحيحة ومتغطية باختبارات.
الحزمة `__PACKAGE_ID__`، وسكون مثبّتة على إصدار `v37.0.0`
من الريبو الرسمي. البيانات اللي في الشاشات تجريبية ومكتوب
عليها كده — بدّلها ببياناتك الحقيقية. القالب ده واحد من
ثلاثة قوالب وصلوا مع كيتاتهم في نفس الإصدار ووسّعوا خريطة
كيتس سكون من 18/18 لـ21/21، بعد ما كانت 15/15 وقبلها 12/12.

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
  أرصدة سفر مجموعها صفر وتسوية محسوبة وتنبيه خصوصية في
  السفر الجماعي، احتفاظ بالألف وحصص صناديق مجموعها 10000
  في تعلم اللغة، جرامات متدرجة بسقف مضبوط وناقص تسوق
  بالجرام في المطبخ.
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
- السفر الجماعي: الدفتر بيحسب الأرصدة والتسوية بس، مش
  بينقل فلوس ومش بيشارك موقع أي حد من المجموعة. أسماء
  الأعضاء ومصاريفهم بيانات خاصة بالمجموعة؛ احفظها محليًا
  أو مشفرة وامسحها بطلب أصحابها، وتنبيه الخصوصية في
  الدومين لازم يفضل معروض في شاشة التسوية.
- تعلم اللغة: أرقام الاحتفاظ والإتقان من إجابات مسجلة
  بس، مش مستوى لغة معتمد ومش اختبار تحديد مستوى. ما
  تسوّقش التطبيق بشهادة مستوى ما بيمنحهاش، وتنبيه الصدق
  في الدومين لازم يفضل معروض في شاشة التقدم.
- المطبخ: تواريخ الانتهاء مدخلة من المستخدم والدفتر مش
  بيحكم على سلامة الأكل ومش بديل عن تعليمات المنتج.
  الجرامات مقادير طبخ، مش نصيحة تغذية ولا حساب سعرات
  معتمد، وتنبيه الانتهاء لازم يفضل معروض في شاشة المخزون.
- الأسرار (مفاتيح API، كلمات سر، ملفات توقيع) عمرها ما تدخل
  الكود أو الريبو؛ مرّرها وقت التشغيل بـ `--dart-define`
  أو من خزنة أسرار، و`.gitignore` المولّد بيحجب الأنواع
  الشائعة. فحص ما قبل النشر v37 بيدوّر على أشكالها الشائعة.

## قبل النشر

شغّل فحص ما قبل النشر v37 على ملفات المشروع: أسرار، أيقونات،
تثبيت مرجع سكون على `v37.0.0`، اكتمال القالب (دومين واختباره
وثلاث شاشات)، حسابات دومين بأعداد صحيحة (أرصدة مجموعها صفر
وتسوية وتنبيه خصوصية في السفر الجماعي، احتفاظ بالألف وحصص
صناديق مجموعها 10000 في تعلم اللغة، جرامات متدرجة وناقص
بالجرام وتنبيه سلامة في المطبخ)، بيانات تجريبية مُعلنة
كتجريبية، إعلان خريطة الكيتس 21/21 في بيانات القالب، تبرير
الأذونات، نصوص الخصوصية، وتلميحات ضد السلوب — وبيديك درجة
من ١٠٠ وملاحظات عربية بإصلاحات محددة. الفحص نصي؛ البناء
والتجربة على جهاز لسه شرط قبل الإرسال، وخطة دخان الـAPK
(توليد، إنشاء، جلب، تحليل، اختبار، بناء) لازم تعدي خطواتها
كلها قبل ما تقول إن فيه APK.

## ملحوظات صادقة

- القالب مولّد كنصوص وأيقونات؛ محدش كمّله أو جرّبه على جهاز
  نيابة عنك. `flutter analyze` و`flutter test` و`flutter run`
  هم إثباتك الأول.
- سكون UI لسه مش على pub.dev؛ الاعتمادية من GitHub بـ ref
  مثبّت `v37.0.0`، فالبناء قابل للتكرار طالما الريبو متاح.
- تحويلات التسوية الفعلية وشهادات اللغة وسلامة الأكل
  محتاجة إعداد منصتك واتفاقاتك ومراجعة مختصين؛ القالب
  بيجهّز الشاشات والحسابات والسجلات بس.
''';

// 5. Pre-publish check v37 -----------------------------------------------------

/// The verdict of [SukoonPrePublishCheckV37]: the v36 report
/// (which contains the v35/v34/v33/v32/v31/v30/v29/v26
/// reports) plus the v37 findings, scored together (100 −
/// 15/error − 5/warning − 1/info, clamped — same arithmetic
/// as v26–v36 so scores compare across versions).
@immutable
class SukoonPrePublishReportV37 {
  SukoonPrePublishReportV37({
    required this.baseReport,
    required List<SukoonPublishFinding> extraFindings,
  }) : extraFindings = List<SukoonPublishFinding>.unmodifiable(extraFindings);

  /// What the v36 check (v26 + v29 + v30 + v31 + v32 + v33 +
  /// v34 + v35 + v36 layers) found.
  final SukoonPrePublishReportV36 baseReport;

  /// Findings only the v37 layer adds.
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
      ? 'جاهز للنشر من ناحية فحص v37 النصي: الدرجة $score/100، '
            'من غير أخطاء مانعة، و$warnings تنبيه و$infos ملحوظة. '
            'لسه لازم بناء وتجربة حقيقية على جهاز قبل الإرسال.'
      : 'مش جاهز للنشر: الدرجة $score/100، وفيه $errors خطأ مانع '
            'و$warnings تنبيه. صلّح الأخطاء الأول وبعدين أعد الفحص.';

  Map<String, Object?> toJson() => <String, Object?>{
    'checkVersion': sukoonTemplatesV37Version,
    'score': score,
    'readyToPublish': readyToPublish,
    'errors': errors,
    'warnings': warnings,
    'infos': infos,
    'kitMapCoverage': SukoonKitMapV37.coverageLabel,
    'previousKitMapCoverage': SukoonKitMapV37.previousCoverageLabel,
    'earlierKitMapCoverage': SukoonKitMapV37.earlierCoverageLabel,
    'earliestKitMapCoverage': SukoonKitMapV37.earliestCoverageLabel,
    'summaryAr': summaryAr,
    'findings': findings.map((SukoonPublishFinding f) => f.toJson()).toList(),
  };
}

typedef _AddFindingV37 = void Function(
  String id,
  SukoonPublishSeverity sev,
  String titleAr,
  String detailAr,
  String fixAr, {
  String? file,
  int? line,
});

/// Pre-publish check v37: the v36 scan plus a tenth layer.
///
/// Inherited (v26 + v29 + v30 + v31 + v32 + v33 + v34 + v35
/// + v36): required files, Sukoon ref pinned to an exact
/// release, version consistency, placeholders, icons,
/// permission justification, privacy strings, secret shapes
/// including literal API keys, moving git refs, template
/// completeness, float-money and fake-metric hints, anti-slop
/// code hints, stale-ref, domain-exactness, sample-labelling,
/// and the completed-map declarations of their own releases.
///
/// Added in v37:
///  * stale v36 refs (`v36.0.0`) left in generated files after
///    a re-pin — a template that says two versions ships
///    neither;
///  * a social travel domain with no settlement
///    (`settlementTransfers`) beside its zero-sum balances
///    (`balanceOfPiastres`) and location-privacy note
///    (`مش بيشارك موقع`) — a group ledger silent about money
///    movement and location can be read as a service it is
///    not;
///  * a language domain without retention permille
///    (`retentionPermille`), exact box shares
///    (`boxShareBasisPoints` summing to `10000`) and the
///    not-a-certified-level note (`مش مستوى لغة معتمد`) — a
///    retention figure with no stated denominator is a
///    certificate nobody issued;
///  * a kitchen domain without scaled grams (`scaledGrams`),
///    missing grams (`missingGramsFor`) and the food-safety
///    note (`مش بيحكم على سلامة الأكل`) — expiry dates with
///    no honesty note invite trust the ledger never earned;
///  * template metadata (`sukoon/template.json`) that does not
///    declare the twenty-one-kit map (`21/21`) — the three
///    v37 templates exist to extend it, so their metadata
///    says so.
///
/// Pure text analysis over the maps handed in. Regex shapes
/// catch common leaks; they cannot prove a tree is clean, and
/// no score here proves the app builds — that is the APK
/// smoke chain.
class SukoonPrePublishCheckV37 {
  const SukoonPrePublishCheckV37({
    this.expectedSukoonRef = sukoonTemplatesV37GitRef,
    this.justifiedPermissions = const <String>{},
  });

  final String expectedSukoonRef;
  final Set<String> justifiedPermissions;

  static SukoonPrePublishReportV37 checkFiles(
    Map<String, String> files, {
    String expectedSukoonRef = sukoonTemplatesV37GitRef,
    Set<String> justifiedPermissions = const <String>{},
    Iterable<String> binaryPaths = const <String>[],
  }) => SukoonPrePublishCheckV37(
    expectedSukoonRef: expectedSukoonRef,
    justifiedPermissions: justifiedPermissions,
  ).run(files, binaryPaths: binaryPaths);

  static SukoonPrePublishReportV37 checkTemplate(
    SukoonTemplateProjectV37 project,
  ) => checkFiles(project.textFiles, binaryPaths: project.iconPngs.keys);

  SukoonPrePublishReportV37 run(
    Map<String, String> files, {
    Iterable<String> binaryPaths = const <String>[],
  }) {
    final SukoonPrePublishReportV36 base = SukoonPrePublishCheckV36.checkFiles(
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
    _checkSocialTravelSettlement(files, add);
    _checkLanguageRetention(files, add);
    _checkKitchenGrams(files, add);
    _checkKitMapDeclared(files, add);
    return SukoonPrePublishReportV37(baseReport: base, extraFindings: out);
  }

  void _checkStaleRefs(Map<String, String> files, _AddFindingV37 add) {
    // Split literal so this file does not flag its own documentation
    // when a generated tree happens to include it.
    const String stale =
        'v36'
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
            'stale-ref-v37',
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

  void _checkSocialTravelSettlement(
    Map<String, String> files,
    _AddFindingV37 add,
  ) {
    final String? domain = files['lib/domain/social_travel_domain.dart'];
    if (domain == null) return;
    if (!domain.contains('settlementTransfers') ||
        !domain.contains('balanceOfPiastres') ||
        !domain.contains('مش بيشارك موقع')) {
      add(
        'social-travel-settlement-v37',
        SukoonPublishSeverity.warning,
        'سفر جماعي من غير تسوية أو تنبيه خصوصية صريح',
        'lib/domain/social_travel_domain.dart ناقصه '
            'settlementTransfers جنب balanceOfPiastres، أو '
            'مش بيقول إنه مش بيشارك موقع — دفتر جماعي ساكت '
            'عن نقل الفلوس والموقع ممكن يتفهم كخدمة تحويل '
            'أو تتبع وهو مش كده.',
        'احسب الأرصدة بالقرش بمجموع صفر والتسوية اللي '
            'بتصفرها، واعرض تنبيه الخصوصية في شاشة التسوية، '
            'وغطيهم باختبارات.',
        file: 'lib/domain/social_travel_domain.dart',
      );
    }
  }

  void _checkLanguageRetention(Map<String, String> files, _AddFindingV37 add) {
    final String? domain = files['lib/domain/language_learning_domain.dart'];
    if (domain == null) return;
    if (!domain.contains('retentionPermille') ||
        !domain.contains('boxShareBasisPoints') ||
        !domain.contains('10000') ||
        !domain.contains('مش مستوى لغة معتمد')) {
      add(
        'language-retention-v37',
        SukoonPublishSeverity.warning,
        'تعلم لغة من غير احتفاظ بالألف أو حصص صناديق مضبوطة',
        'lib/domain/language_learning_domain.dart ناقصه '
            'retentionPermille أو boxShareBasisPoints اللي '
            'مجموعها 10000، أو مش بيقول إنه مش مستوى لغة '
            'معتمد — رقم احتفاظ من غير مقام معلن شهادة محدش '
            'أصدرها.',
        'احسب الاحتفاظ بالألف من المراجعات المسجلة وحصص '
            'الصناديق بأكبر باقي، واعرض تنبيه الصدق في شاشة '
            'التقدم، وغطيهم باختبارات.',
        file: 'lib/domain/language_learning_domain.dart',
      );
    }
  }

  void _checkKitchenGrams(Map<String, String> files, _AddFindingV37 add) {
    final String? domain = files['lib/domain/kitchen_domain.dart'];
    if (domain == null) return;
    if (!domain.contains('scaledGrams') ||
        !domain.contains('missingGramsFor') ||
        !domain.contains('مش بيحكم على سلامة الأكل')) {
      add(
        'kitchen-grams-v37',
        SukoonPublishSeverity.warning,
        'مطبخ من غير جرامات متدرجة أو ناقص محسوب أو تنبيه سلامة',
        'lib/domain/kitchen_domain.dart ناقصه scaledGrams '
            'أو missingGramsFor، أو مش بيقول إنه مش بيحكم '
            'على سلامة الأكل — تواريخ انتهاء من غير تنبيه '
            'صدق بتطلب ثقة الدفتر ما كسبهاش.',
        'درّج الجرامات بقسمة سقف مضبوطة واحسب الناقص '
            'بالجرام، واعرض تنبيه الانتهاء في شاشة المخزون، '
            'وغطيهم باختبارات.',
        file: 'lib/domain/kitchen_domain.dart',
      );
    }
  }

  void _checkKitMapDeclared(Map<String, String> files, _AddFindingV37 add) {
    final String? meta = files['sukoon/template.json'];
    if (meta == null) return;
    if (!meta.contains(SukoonKitMapV37.coverageLabel)) {
      add(
        'kit-map-v37',
        SukoonPublishSeverity.warning,
        'بيانات القالب مش معلنة خريطة الكيتس الواحد وعشرين',
        'sukoon/template.json ما بيقولش إن خريطة الكيتس '
            '${SukoonKitMapV37.coverageLabel} — قوالب السفر '
            'الجماعي وتعلم اللغة والمطبخ موجودة عشان توسعها، '
            'وبياناتهم لازم تقول كده.',
        'ولّد القالب من جديد أو ضيف kitMapCoverage بقيمة '
            '${SukoonKitMapV37.coverageLabel} لبيانات القالب.',
        file: 'sukoon/template.json',
      );
    }
  }
}

// 6. APK smoke plan / result ---------------------------------------------------

/// One stage of the real proof chain for a generated template.
enum SukoonApkSmokeStageV37 {
  generate('التوليد'),
  flutterCreate('إنشاء مجلدات المنصة'),
  pubGet('جلب الاعتماديات'),
  analyze('التحليل'),
  test('الاختبارات'),
  buildApk('بناء APK');

  const SukoonApkSmokeStageV37(this.labelAr);
  final String labelAr;
}

/// Honest per-step outcome. `blocked` means the environment
/// stopped the step (for example Java/Gradle networking
/// refused in a sandbox) — recorded with its exact failure,
/// never a pass.
enum SukoonApkSmokeStatusV37 {
  passed('عدّت'),
  failed('وقعت'),
  blocked('اتحجبت'),
  notRun('لسه ما اشتغلتش');

  const SukoonApkSmokeStatusV37(this.labelAr);
  final String labelAr;
}

/// One recorded smoke step: stage, status, the exact command,
/// exit code when there is one, and a detail line.
@immutable
class SukoonApkSmokeStepV37 {
  const SukoonApkSmokeStepV37({
    required this.stage,
    required this.status,
    required this.command,
    this.exitCode,
    this.detailAr = '',
  });

  final SukoonApkSmokeStageV37 stage;
  final SukoonApkSmokeStatusV37 status;
  final String command;
  final int? exitCode;
  final String detailAr;

  SukoonApkSmokeStepV37 copyWith({
    SukoonApkSmokeStatusV37? status,
    int? exitCode,
    String? detailAr,
  }) => SukoonApkSmokeStepV37(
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
class SukoonApkSmokePlanV37 {
  const SukoonApkSmokePlanV37({
    required this.templateId,
    required this.packageName,
    required this.steps,
  });

  factory SukoonApkSmokePlanV37.forProject(SukoonTemplateProjectV37 project) {
    final String pkg = project.spec.dartPackageName;
    final String org = project.spec.packageId.split('.').take(2).join('.');
    SukoonApkSmokeStepV37 step(SukoonApkSmokeStageV37 stage, String command) =>
        SukoonApkSmokeStepV37(
          stage: stage,
          status: SukoonApkSmokeStatusV37.notRun,
          command: command,
        );
    return SukoonApkSmokePlanV37(
      templateId: project.template.id,
      packageName: pkg,
      steps: List<SukoonApkSmokeStepV37>.unmodifiable(<SukoonApkSmokeStepV37>[
        step(
          SukoonApkSmokeStageV37.generate,
          'SukoonTemplatesV37.generate(${project.template.id}) '
          '→ ${project.zipFileName}',
        ),
        step(
          SukoonApkSmokeStageV37.flutterCreate,
          'flutter create --project-name $pkg --org $org '
          '--platforms=android .',
        ),
        step(SukoonApkSmokeStageV37.pubGet, 'flutter pub get'),
        step(SukoonApkSmokeStageV37.analyze, 'flutter analyze'),
        step(SukoonApkSmokeStageV37.test, 'flutter test'),
        step(SukoonApkSmokeStageV37.buildApk, 'flutter build apk --debug'),
      ]),
    );
  }

  final String templateId;
  final String packageName;
  final List<SukoonApkSmokeStepV37> steps;

  String get summaryAr =>
      'خطة دخان APK لقالب $templateId: ${steps.length} خطوات — '
      '${steps.map((SukoonApkSmokeStepV37 s) => s.stage.labelAr).join('، ')}. '
      'الخطة لوحدها مش إثبات؛ النتيجة المسجلة هي الإثبات.';
}

/// A recorded smoke run. [apkBuilt] is true only when the
/// build step itself passed — a blocked or failed build is
/// reported as exactly that, with its failure text.
@immutable
class SukoonApkSmokeResultV37 {
  SukoonApkSmokeResultV37({
    required this.templateId,
    required List<SukoonApkSmokeStepV37> steps,
  }) : steps = List<SukoonApkSmokeStepV37>.unmodifiable(steps);

  /// A plan that has not been run at all.
  factory SukoonApkSmokeResultV37.notRun(SukoonApkSmokePlanV37 plan) =>
      SukoonApkSmokeResultV37(templateId: plan.templateId, steps: plan.steps);

  final String templateId;
  final List<SukoonApkSmokeStepV37> steps;

  SukoonApkSmokeStepV37? stepOf(SukoonApkSmokeStageV37 stage) {
    for (final SukoonApkSmokeStepV37 s in steps) {
      if (s.stage == stage) return s;
    }
    return null;
  }

  int countOf(SukoonApkSmokeStatusV37 status) =>
      steps.where((SukoonApkSmokeStepV37 s) => s.status == status).length;

  /// True only when `flutter build apk` itself passed.
  bool get apkBuilt =>
      stepOf(SukoonApkSmokeStageV37.buildApk)?.status ==
      SukoonApkSmokeStatusV37.passed;

  bool get analyzePassed =>
      stepOf(SukoonApkSmokeStageV37.analyze)?.status ==
      SukoonApkSmokeStatusV37.passed;

  bool get testsPassed =>
      stepOf(SukoonApkSmokeStageV37.test)?.status ==
      SukoonApkSmokeStatusV37.passed;

  String get summaryAr {
    final SukoonApkSmokeStepV37? build = stepOf(
      SukoonApkSmokeStageV37.buildApk,
    );
    if (apkBuilt) {
      return 'دخان APK لقالب $templateId: البناء عدّى وAPK اتبنى فعلًا '
          '(${countOf(SukoonApkSmokeStatusV37.passed)} من '
          '${steps.length} خطوات عدّت).';
    }
    final String buildState = switch (build?.status) {
      SukoonApkSmokeStatusV37.blocked => 'بناء APK اتحجب: ${build!.detailAr}',
      SukoonApkSmokeStatusV37.failed => 'بناء APK وقع: ${build!.detailAr}',
      _ => 'بناء APK لسه ما اشتغلش',
    };
    return 'دخان APK لقالب $templateId: مفيش APK مبني. $buildState '
        '(${countOf(SukoonApkSmokeStatusV37.passed)} عدّت، '
        '${countOf(SukoonApkSmokeStatusV37.failed)} وقعت، '
        '${countOf(SukoonApkSmokeStatusV37.blocked)} اتحجبت، '
        '${countOf(SukoonApkSmokeStatusV37.notRun)} لسه).';
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'templateId': templateId,
    'apkBuilt': apkBuilt,
    'summaryAr': summaryAr,
    'steps': steps.map((SukoonApkSmokeStepV37 s) => s.toJson()).toList(),
  };
}

// 7. Ledger cards --------------------------------------------------------------

/// Template ledger: the three v37 templates with file counts,
/// ZIP sizes and pre-publish scores, under the twenty-one-kit
/// map. Solid surface, ledger rows, gold seed micro only,
/// light or dark. Projects are generated by the caller.
class SukoonTemplatesCardV37 extends StatelessWidget {
  const SukoonTemplatesCardV37({
    super.key,
    required this.projects,
    this.dark = false,
    this.onTemplateTap,
  });

  final List<SukoonTemplateProjectV37> projects;
  final bool dark;
  final ValueChanged<SukoonAppTemplateV37>? onTemplateTap;

  @override
  Widget build(BuildContext context) {
    final _CardPaletteV37 palette = _CardPaletteV37.of(dark);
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
                    'قوالب تطبيقات كاملة — v37',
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
              'سفر جماعي وتعلم لغة ومطبخ: ثلاثة قوالب وسّعوا '
              'خريطة الكيتس من ${SukoonKitMapV37.previousCoverageLabel} '
              'لـ${SukoonKitMapV37.coverageLabel}، كل قالب مشروع '
              'Flutter كامل مثبّت على $sukoonTemplatesV37GitRef، '
              'دومين بحسابات صحيحة واختبارات، أيقونات PNG، '
              'وZIP مضغوط DEFLATE.',
              style: _body(13, FontWeight.w600, palette.muted),
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < projects.length; i++) ...<Widget>[
              if (i > 0) Divider(height: 1, color: palette.hairline),
              _TemplateRowV37(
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

class _TemplateRowV37 extends StatelessWidget {
  const _TemplateRowV37({
    required this.project,
    required this.palette,
    this.onTap,
  });

  final SukoonTemplateProjectV37 project;
  final _CardPaletteV37 palette;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SukoonPrePublishReportV37 report = project.prePublish();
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

/// Kit-map ledger: all twenty-one kits with the template that
/// completes each one. The three v37 rows are marked as the
/// new arrivals; nothing is listed as templated that is not.
class SukoonKitMapCardV37 extends StatelessWidget {
  const SukoonKitMapCardV37({super.key, this.dark = false, this.onEntryTap});

  final bool dark;
  final ValueChanged<SukoonKitMapEntryV37>? onEntryTap;

  @override
  Widget build(BuildContext context) {
    final _CardPaletteV37 palette = _CardPaletteV37.of(dark);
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
                    'خريطة الكيتس ${SukoonKitMapV37.coverageLabel}',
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
              SukoonKitMapV37.summaryAr,
              style: _body(13, FontWeight.w600, palette.muted),
            ),
            const SizedBox(height: 12),
            for (
              int i = 0;
              i < SukoonKitMapV37.entries.length;
              i++
            ) ...<Widget>[
              if (i > 0) Divider(height: 1, color: palette.hairline),
              _KitMapRowV37(
                index: i,
                entry: SukoonKitMapV37.entries[i],
                palette: palette,
                onTap: onEntryTap == null
                    ? null
                    : () => onEntryTap!(SukoonKitMapV37.entries[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _KitMapRowV37 extends StatelessWidget {
  const _KitMapRowV37({
    required this.index,
    required this.entry,
    required this.palette,
    this.onTap,
  });

  final int index;
  final SukoonKitMapEntryV37 entry;
  final _CardPaletteV37 palette;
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
                    '${entry.addedInV37 ? ' · جديد في v37' : ''}',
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
