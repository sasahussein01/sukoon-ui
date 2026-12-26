// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v36 — mental health / habits / journal full
/// project templates, the eighteen-kit map registry,
/// pre-publish check v36, and an APK smoke plan/result model.
///
/// v35 completed the fifteen-kit map (15/15). v36 adds three
/// daily-life kits (mental health, habits, journal — see
/// `sukoon_kits_v36.dart`) and ships a complete runnable
/// project template for each in the same release, so
/// [SukoonKitMapV36] stands at 18/18: the fifteen v35 registry
/// rows reused as-is from [SukoonKitMapV35], plus the three
/// new rows declared here. The previous 15/15 coverage (and
/// the earlier 12/12) is stated in generated metadata beside
/// the new figure, so the history is readable instead of
/// overwritten.
///
///  * [SukoonAppTemplateV36.mentalHealth] — «سكون صحة
///    نفسية»: mood, breathing, support. Check-in averages are
///    exact permille, band shares are largest-remainder basis
///    points summing to exactly 10000, breathing seconds are
///    whole-cycle math, and the crisis disclaimer says
///    plainly this is not medical care, not a diagnosis and
///    not a treatment — support contacts are the host's to
///    declare, no hotline number is invented.
///  * [SukoonAppTemplateV36.habits] — «سكون عادات»: today,
///    habits, reminders. Completion is exact permille of
///    completed days over the days weekly targets expect,
///    streaks are counted from recorded days, and the next
///    reminder is derived from a declared minute.
///  * [SukoonAppTemplateV36.journal] — «سكون يوميات»:
///    entries, tags, week. Word counts are derived from the
///    entry text itself, tag shares are basis points summing
///    to exactly 10000, and the writing streak is counted,
///    never rounded up.
///
/// Each template: `pubspec.yaml` pinning Sukoon to `v36.0.0`,
/// `lib/main.dart` booting through `SukoonApp`, three ledger
/// screens, a pure-Dart domain file, widget + domain tests, an
/// Arabic README, Android/iOS manifest snippets, real PNG
/// icons, and the whole set as deterministic deflate ZIP bytes
/// (v26 recipe + file generator, v27 PNG icon renderer, v28
/// deflate ZIP writer — the same primitives as v29–v35).
/// None of the three domains matches a v26 glass recipe kit,
/// so each template honestly selects none and ships ledger
/// screens only.
///
/// [SukoonPrePublishCheckV36] layers on the v35 check (which
/// layers on v34/v33/v32/v31/v30/v29/v26) and adds v36
/// findings: stale v35 refs left in generated files, a mental
/// health domain with no crisis disclaimer beside its mood
/// permille, a habits domain without completion permille and
/// streaks, a journal domain without derived word counts and
/// exact tag shares, and template metadata that does not
/// declare the eighteen-kit map (18/18).
///
/// [SukoonApkSmokePlanV36] / [SukoonApkSmokeResultV36] model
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
import '../v35/sukoon_templates_v35.dart';

/// Version stamp for v36 template artifacts.
const String sukoonTemplatesV36Version = '36.0.0';

/// The exact Sukoon git ref generated pubspecs pin.
const String sukoonTemplatesV36GitRef = 'v36.0.0';

// Palette (file-local, mirrors the anti-slop tokens) --------------------------

class _CardPaletteV36 {
  const _CardPaletteV36({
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

  static const _CardPaletteV36 light = _CardPaletteV36(
    ink: Color(0xFF15231A),
    sage: Color(0xFF3E5C48),
    muted: Color(0xFF5A6A5C),
    gold: Color(0xFFC9A86A),
    hairline: Color(0xFFD8D2BE),
    surface: Color(0xFFFBF8EE),
  );

  static const _CardPaletteV36 dark = _CardPaletteV36(
    ink: Color(0xFFEDE8D8),
    sage: Color(0xFF9DB8A4),
    muted: Color(0xFFA8B3A4),
    gold: Color(0xFFC9A86A),
    hairline: Color(0xFF3A453C),
    surface: Color(0xFF1B241D),
  );

  static _CardPaletteV36 of(bool dark) => dark ? _CardPaletteV36.dark : light;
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
enum SukoonAppTemplateV36 {
  mentalHealth(
    id: 'mental-health',
    kitId: 'mental-health',
    labelAr: 'تطبيق صحة نفسية',
    appNameAr: 'سكون صحة نفسية',
    appNameEn: 'Sukoon Mental Health',
    packageId: 'com.sukoon.mentalhealth',
    descriptionAr:
        'صحة نفسية هادية بالعربي: تسجيلات مزاج بمتوسطات بالألف '
        'المضبوط، وجلسات تنفس بثواني محسوبة من دورات كاملة، '
        'وبطاقة دعم صريحة بتقول إن ده مش رعاية طبية ولا '
        'تشخيص ولا علاج.',
    screenLabelsAr: <String>['المزاج', 'التنفس', 'الدعم'],
    screenFiles: <String>[
      'lib/screens/mood_screen.dart',
      'lib/screens/breathing_screen.dart',
      'lib/screens/support_screen.dart',
    ],
    screenClasses: <String>['MoodScreen', 'BreathingScreen', 'SupportScreen'],
    domainFile: 'lib/domain/mental_health_domain.dart',
  ),
  habits(
    id: 'habits',
    kitId: 'habits',
    labelAr: 'تطبيق عادات',
    appNameAr: 'سكون عادات',
    appNameEn: 'Sukoon Habits',
    packageId: 'com.sukoon.habits',
    descriptionAr:
        'عادات هادية بالعربي: أهداف أسبوعية معلنة، وسلاسل أيام '
        'محسوبة من اللي اتسجل فعلًا، وإتمام بالألف المضبوط، '
        'وتذكير جاي محسوب من دقيقة معلنة.',
    screenLabelsAr: <String>['اليوم', 'العادات', 'التذكيرات'],
    screenFiles: <String>[
      'lib/screens/today_screen.dart',
      'lib/screens/habits_screen.dart',
      'lib/screens/reminders_screen.dart',
    ],
    screenClasses: <String>['TodayScreen', 'HabitsScreen', 'RemindersScreen'],
    domainFile: 'lib/domain/habits_domain.dart',
  ),
  journal(
    id: 'journal',
    kitId: 'journal',
    labelAr: 'تطبيق يوميات',
    appNameAr: 'سكون يوميات',
    appNameEn: 'Sukoon Journal',
    packageId: 'com.sukoon.journal',
    descriptionAr:
        'يوميات هادية بالعربي: مدخلات بعدّ كلمات محسوب من '
        'النص نفسه، ووسوم بحصص نقاط أساس مجموعها مية في '
        'المية بالضبط، وسلسلة كتابة محسوبة من أيامها.',
    screenLabelsAr: <String>['المدخلات', 'الوسوم', 'الأسبوع'],
    screenFiles: <String>[
      'lib/screens/entries_screen.dart',
      'lib/screens/tags_screen.dart',
      'lib/screens/week_screen.dart',
    ],
    screenClasses: <String>['EntriesScreen', 'TagsScreen', 'WeekScreen'],
    domainFile: 'lib/domain/journal_domain.dart',
  );

  const SukoonAppTemplateV36({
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

  /// The v36 kit this template completes (same id by design).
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

  /// No v26 glass recipe kit honestly matches mental health,
  /// habits, or journal, so these templates select none and
  /// ship ledger screens only — no kit under a false name.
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

  static SukoonAppTemplateV36? byId(String id) {
    for (final SukoonAppTemplateV36 t in values) {
      if (t.id == id) return t;
    }
    return null;
  }
}

// 2. The eighteen-kit map ------------------------------------------------------

/// One row of the kit map: an interactive kit, the release
/// that shipped it, and the full project template that
/// completes it (id + the release that shipped the template).
@immutable
class SukoonKitMapEntryV36 {
  const SukoonKitMapEntryV36({
    required this.kitId,
    required this.labelAr,
    required this.kitVersion,
    required this.templateId,
    required this.templateVersion,
  });

  /// Stable kit id (`health`, `finance`, `mental-health`, …).
  final String kitId;
  final String labelAr;

  /// Release that shipped the interactive kit (`30.0.0` …).
  final String kitVersion;

  /// Template id in its catalogue, or null while a kit has no
  /// full project template yet. In v36 no entry is null.
  final String? templateId;

  /// Release that shipped the template, or null with
  /// [templateId].
  final String? templateVersion;

  bool get hasTemplate => templateId != null;

  /// True when this kit and its template both arrived in v36.
  bool get addedInV36 => kitVersion == sukoonTemplatesV36Version;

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
      other is SukoonKitMapEntryV36 &&
      other.kitId == kitId &&
      other.kitVersion == kitVersion &&
      other.templateId == templateId &&
      other.templateVersion == templateVersion;

  @override
  int get hashCode =>
      Object.hash(kitId, kitVersion, templateId, templateVersion);
}

/// The registry of all eighteen interactive kits and their
/// full project templates. The first fifteen rows are the v35
/// registry reused exactly ([SukoonKitMapV35.entries] — the
/// map v35 completed at 15/15); the last three are the v36
/// daily-life kits, each with its template in this release.
/// Coverage is stated as counts and exact permille, never as
/// a rounded compliment.
abstract final class SukoonKitMapV36 {
  /// All eighteen kits in kit-release order (v30, v31, v32,
  /// v33, v35, then the v36 three), each with its template.
  static final List<SukoonKitMapEntryV36> entries =
      List<SukoonKitMapEntryV36>.unmodifiable(<SukoonKitMapEntryV36>[
        for (final SukoonKitMapEntryV35 e in SukoonKitMapV35.entries)
          SukoonKitMapEntryV36(
            kitId: e.kitId,
            labelAr: e.labelAr,
            kitVersion: e.kitVersion,
            templateId: e.templateId,
            templateVersion: e.templateVersion,
          ),
        const SukoonKitMapEntryV36(
          kitId: 'mental-health',
          labelAr: 'الصحة النفسية',
          kitVersion: sukoonTemplatesV36Version,
          templateId: 'mental-health',
          templateVersion: sukoonTemplatesV36Version,
        ),
        const SukoonKitMapEntryV36(
          kitId: 'habits',
          labelAr: 'العادات',
          kitVersion: sukoonTemplatesV36Version,
          templateId: 'habits',
          templateVersion: sukoonTemplatesV36Version,
        ),
        const SukoonKitMapEntryV36(
          kitId: 'journal',
          labelAr: 'اليوميات',
          kitVersion: sukoonTemplatesV36Version,
          templateId: 'journal',
          templateVersion: sukoonTemplatesV36Version,
        ),
      ]);

  static int get totalKits => entries.length;

  static int get templatedKits =>
      entries.where((SukoonKitMapEntryV36 e) => e.hasTemplate).length;

  static List<SukoonKitMapEntryV36> get missingTemplates => entries
      .where((SukoonKitMapEntryV36 e) => !e.hasTemplate)
      .toList(growable: false);

  /// True only when all eighteen kits have a full template.
  static bool get isComplete => totalKits == 18 && templatedKits == totalKits;

  /// Coverage in exact permille: 18 of 18 is 1000, stated
  /// plainly; a partial map would floor, never round up.
  static int get coveragePermille =>
      totalKits <= 0 ? 0 : templatedKits * 1000 ~/ totalKits;

  /// `18/18` — the form generated metadata declares.
  static String get coverageLabel => '$templatedKits/$totalKits';

  /// The coverage before v36, from the v35 registry itself:
  /// `15/15`. Generated metadata declares both figures.
  static String get previousCoverageLabel => SukoonKitMapV35.coverageLabel;

  /// The coverage before that, from the v35 registry's own
  /// history: `12/12`, also declared in generated metadata.
  static String get earlierCoverageLabel =>
      SukoonKitMapV35.previousCoverageLabel;

  static SukoonKitMapEntryV36? byKitId(String kitId) {
    for (final SukoonKitMapEntryV36 e in entries) {
      if (e.kitId == kitId) return e;
    }
    return null;
  }

  static String get summaryAr => isComplete
      ? 'خريطة الكيتس كاملة: $coverageLabel — الثمانية عشر كيت '
            'كل واحد له قالب مشروع كامل، والصحة النفسية '
            'والعادات واليوميات وصلوا في v36 بعد ما كانت '
            'الخريطة $previousCoverageLabel.'
      : 'خريطة الكيتس $coverageLabel: لسه '
            '${missingTemplates.map((SukoonKitMapEntryV36 e) => e.labelAr).join('، ')} '
            'من غير قالب كامل.';

  static Map<String, Object?> toJson() => <String, Object?>{
    'mapVersion': sukoonTemplatesV36Version,
    'totalKits': totalKits,
    'templatedKits': templatedKits,
    'coverage': coverageLabel,
    'previousCoverage': previousCoverageLabel,
    'earlierCoverage': earlierCoverageLabel,
    'coveragePermille': coveragePermille,
    'isComplete': isComplete,
    'entries': entries.map((SukoonKitMapEntryV36 e) => e.toJson()).toList(),
  };
}

// 3. Generated template project -----------------------------------------------

/// One generated v36 template: text files, real PNG icons,
/// and the deflate ZIP of the whole set under a root folder.
@immutable
class SukoonTemplateProjectV36 {
  SukoonTemplateProjectV36({
    required this.template,
    required this.spec,
    required Map<String, String> textFiles,
    required Map<String, Uint8List> iconPngs,
    required this.zipResult,
  }) : textFiles = Map<String, String>.unmodifiable(textFiles),
       iconPngs = Map<String, Uint8List>.unmodifiable(iconPngs);

  final SukoonAppTemplateV36 template;
  final SukoonProjectRecipeSpec spec;

  /// Path → text, in apply order (pubspec → code → domain →
  /// screens → tests → platform snippets → spec → docs).
  final Map<String, String> textFiles;

  /// Path → PNG bytes (Android mipmaps + 512 store icon).
  final Map<String, Uint8List> iconPngs;

  /// The whole project packed by the v28 deflate ZIP writer.
  final SukoonDeflateZipResult zipResult;

  Uint8List get zipBytes => zipResult.zipBytes;
  String get zipFileName => '${spec.dartPackageName}-sukoon-v36.zip';
  int get fileCount => textFiles.length + iconPngs.length;

  int get totalTextBytes => textFiles.values.fold<int>(
    0,
    (int sum, String t) => sum + utf8.encode(t).length,
  );

  String get summaryAr =>
      'قالب ${template.labelAr} «${spec.appNameAr}»: $fileCount ملف '
      '(${textFiles.length} نصي و${iconPngs.length} أيقونة PNG)، '
      'ثلاث شاشات دفترية وملف دومين ${template.domainFile}، '
      'وسكون مثبّتة على $sukoonTemplatesV36GitRef، وخريطة '
      'الكيتس ${SukoonKitMapV36.coverageLabel}. '
      '${zipResult.summaryAr}.';

  /// Runs the v36 pre-publish check over this exact file set.
  SukoonPrePublishReportV36 prePublish() =>
      SukoonPrePublishCheckV36.checkTemplate(this);

  /// The APK smoke plan for this project (commands only;
  /// running them is the caller's step, recorded in a result).
  SukoonApkSmokePlanV36 get smokePlan => SukoonApkSmokePlanV36.forProject(this);
}

/// Generates [SukoonTemplateProjectV36]s. Deterministic and
/// side-effect free, exactly like the v29–v35 generators:
/// writing files, `flutter create`, and compiling are the
/// caller's steps.
class SukoonTemplatesV36 {
  const SukoonTemplatesV36._();

  static SukoonTemplateProjectV36 generateMentalHealth({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV36.mentalHealth, spec: spec);

  static SukoonTemplateProjectV36 generateHabits({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV36.habits, spec: spec);

  static SukoonTemplateProjectV36 generateJournal({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV36.journal, spec: spec);

  static List<SukoonTemplateProjectV36> generateAll() =>
      <SukoonTemplateProjectV36>[
        for (final SukoonAppTemplateV36 t in SukoonAppTemplateV36.values)
          generate(t),
      ];

  static SukoonTemplateProjectV36 generate(
    SukoonAppTemplateV36 template, {
    SukoonProjectRecipeSpec? spec,
  }) {
    final SukoonProjectRecipeSpec effective = spec ?? template.recipe;
    effective.validate();

    // Base file set from the v26 generator, re-pinned to
    // v36.0.0 the same way v29–v35 re-pinned to their refs.
    // main.dart, the widget test and the README are replaced
    // below; domain, screens and the domain test are added.
    final SukoonGeneratedProject base =
        SukoonFlutterProjectGenerator.generateFrom(effective);
    final Map<String, String> files = <String, String>{
      for (final MapEntry<String, String> e in base.files.entries)
        e.key: e.value
            .replaceAll('v26.0.0', sukoonTemplatesV36GitRef)
            .replaceAll('26.0.0', sukoonTemplatesV36Version),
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
        '${const JsonEncoder.withIndent('  ').convert(<String, Object?>{'template': template.id, 'kitId': template.kitId, 'labelAr': template.labelAr, 'sukoonVersion': sukoonTemplatesV36Version, 'sukoonGitRef': sukoonTemplatesV36GitRef, 'domainFile': template.domainFile, 'screens': template.screenFiles, 'appNameAr': effective.appNameAr, 'packageId': effective.packageId, 'kitMapCoverage': SukoonKitMapV36.coverageLabel, 'previousKitMapCoverage': SukoonKitMapV36.previousCoverageLabel, 'earlierKitMapCoverage': SukoonKitMapV36.earlierCoverageLabel})}\n';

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
    return SukoonTemplateProjectV36(
      template: template,
      spec: effective,
      textFiles: files,
      iconPngs: icons,
      zipResult: zip,
    );
  }

  static String _fill(
    String source,
    SukoonAppTemplateV36 template,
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
    SukoonAppTemplateV36 template,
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
// __APP_AR__ — تطبيق مولّد من قالب سكون UI v36.0.0.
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

const Map<SukoonAppTemplateV36, String> _domainTemplates =
    <SukoonAppTemplateV36, String>{
      SukoonAppTemplateV36.mentalHealth: _mentalHealthDomainTemplate,
      SukoonAppTemplateV36.habits: _habitsDomainTemplate,
      SukoonAppTemplateV36.journal: _journalDomainTemplate,
    };

const String _mentalHealthDomainTemplate = r'''
// دومين الصحة النفسية: تسجيلات مزاج من 1 لـ10 ومتوسطاتها
// بالألف (permille) المضبوط، وحصص نطاقات المزاج بنقاط
// الأساس (basis points) بأكبر باقي ومجموعها 10000 بالضبط،
// وجلسات تنفس ثوانيها محسوبة من دورات كاملة. تنبيه الأزمة
// مكتوب في crisisDisclaimerAr وبيتعرض مع بطاقة الدعم:
// ده دفتر تسجيل شخصي، مش رعاية طبية ومش تشخيص ومش علاج،
// ومفيش متخصص بيراقب اللي بيتسجل.

/// تنبيه الأزمة كما يتعرض للمستخدم بالحرف. ما تشيلوش من
/// شاشة الدعم: من غيره البطاقة ممكن تتفهم كأنها خدمة طبية.
const String crisisDisclaimerAr =
    'تنبيه صريح: التطبيق ده دفتر تسجيل شخصي، مش رعاية طبية '
    'ومش تشخيص ومش علاج، ومفيش متخصص بيراقب اللي بتسجله '
    'ولا بيوصله تنبيه. لو حاسس إنك في خطر على نفسك أو '
    'مش قادر تكمل اليوم، كلّم الطوارئ المحلية أو شخص تثق '
    'فيه أو متخصص صحة نفسية فورًا — ما تستناش التطبيق.';

/// تسجيل مزاج واحد: مزاج وطاقة من 1 لـ10، ونوم بأعشار
/// ساعة (75 يعني 7.5 ساعة) عشان مفيش كسر عشري يوصف ليلة.
class MoodRecord {
  const MoodRecord({
    required this.id,
    required this.daysAgo,
    required this.moodScore,
    required this.energyScore,
    required this.sleepTenths,
    required this.noteAr,
  });

  final String id;
  final int daysAgo;
  final int moodScore;
  final int energyScore;
  final int sleepTenths;
  final String noteAr;

  /// نطاق المزاج: low من 1 لـ3، mid من 4 لـ6، good من 7
  /// لـ8، high من 9 لـ10. وصف للرقم المسجل بس، مش حكم طبي.
  String get band {
    if (moodScore <= 3) return 'low';
    if (moodScore <= 6) return 'mid';
    if (moodScore <= 8) return 'good';
    return 'high';
  }
}

/// جلسة تنفس: نمط بثواني كاملة لكل مرحلة ودورات مخططة
/// ومعمولة. المدد مشتقة: دورات × ثواني الدورة.
class BreathingRecord {
  const BreathingRecord({
    required this.id,
    required this.labelAr,
    required this.inhaleSeconds,
    required this.holdSeconds,
    required this.exhaleSeconds,
    required this.holdAfterSeconds,
    required this.plannedCycles,
    required this.completedCycles,
    required this.daysAgo,
  });

  final String id;
  final String labelAr;
  final int inhaleSeconds;
  final int holdSeconds;
  final int exhaleSeconds;
  final int holdAfterSeconds;
  final int plannedCycles;
  final int completedCycles;
  final int daysAgo;

  int get cycleSeconds =>
      inhaleSeconds + holdSeconds + exhaleSeconds + holdAfterSeconds;

  int get plannedSeconds => plannedCycles * cycleSeconds;
  int get completedSeconds => completedCycles * cycleSeconds;

  int get completionPermille =>
      MentalHealthMath.permille(completedCycles, plannedCycles);

  bool get isComplete => completedCycles >= plannedCycles;
}

/// حسابات الصحة النفسية، كلها أعداد صحيحة.
abstract final class MentalHealthMath {
  /// بالألف: الجزء × 1000 ÷ الكل (قسمة صحيحة لأسفل).
  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  /// متوسط المزاج بالألف من مقياس العشرة: متوسط 6.5 يعني
  /// 650 بالضبط، وبيتقرب لأسفل عمره ما بيتلّمع لفوق.
  static int moodPermille(List<MoodRecord> records) => records.isEmpty
      ? 0
      : records.fold(0, (int s, MoodRecord r) => s + r.moodScore) *
            1000 ~/
            (records.length * 10);

  static int energyPermille(List<MoodRecord> records) => records.isEmpty
      ? 0
      : records.fold(0, (int s, MoodRecord r) => s + r.energyScore) *
            1000 ~/
            (records.length * 10);

  /// متوسط النوم بأعشار ساعة، مقرب لأسفل.
  static int averageSleepTenths(List<MoodRecord> records) => records.isEmpty
      ? 0
      : records.fold(0, (int s, MoodRecord r) => s + r.sleepTenths) ~/
            records.length;

  /// تغطية التسجيل: أيام مميزة متسجلة على نافذة معلنة.
  static int coveragePermille(List<MoodRecord> records, int windowDays) =>
      permille(
        records.map((MoodRecord r) => r.daysAgo).toSet().length,
        windowDays,
      );

  /// السلسلة الحالية: أيام متتالية لحد النهارده أو امبارح.
  static int currentStreak(List<MoodRecord> records) {
    final Set<int> days = records.map((MoodRecord r) => r.daysAgo).toSet();
    int start = days.contains(0) ? 0 : 1;
    if (!days.contains(start)) return 0;
    int streak = 0;
    while (days.contains(start)) {
      streak++;
      start++;
    }
    return streak;
  }

  static int countInBand(List<MoodRecord> records, String band) =>
      records.where((MoodRecord r) => r.band == band).length;

  /// حصص النطاقات بنقاط الأساس بأكبر باقي، مجموعها 10000
  /// بالضبط لما فيه تسجيلات. الترتيب low, mid, good, high.
  static List<int> bandShareBasisPoints(List<MoodRecord> records) =>
      basisPointShares(<int>[
        countInBand(records, 'low'),
        countInBand(records, 'mid'),
        countInBand(records, 'good'),
        countInBand(records, 'high'),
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

  static int lowMoodDays(List<MoodRecord> records) =>
      records.where((MoodRecord r) => r.moodScore <= 4).length;

  static int plannedBreathingSeconds(List<BreathingRecord> sessions) =>
      sessions.fold(0, (int s, BreathingRecord b) => s + b.plannedSeconds);

  static int completedBreathingSeconds(List<BreathingRecord> sessions) =>
      sessions.fold(0, (int s, BreathingRecord b) => s + b.completedSeconds);

  static int breathingSecondsPermille(List<BreathingRecord> sessions) =>
      permille(
        completedBreathingSeconds(sessions),
        plannedBreathingSeconds(sessions),
      );

  static int completedSessionCount(List<BreathingRecord> sessions) =>
      sessions.where((BreathingRecord b) => b.isComplete).length;

  /// بالألف كنسبة بعشرية واحدة: 650 تبقى "65.0٪".
  static String formatPermille(int permille) =>
      '${permille ~/ 10}.${permille % 10}٪';

  static String formatBasisPoints(int basisPoints) =>
      '${basisPoints ~/ 100}.${(basisPoints % 100).toString().padLeft(2, '0')}٪';
}

/// بيانات تجريبية للعرض — 10 تسجيلات في 14 يوم وأربع
/// جلسات تنفس. بدّلها ببيانات المستخدم الحقيقية، وحط جهات
/// دعم محلية موثقة من عندك: القالب مش بيخترع أرقام.
abstract final class MentalHealthSample {
  static const int windowDays = 14;

  static const List<MoodRecord> checkIns = <MoodRecord>[
    MoodRecord(id: 'm0', daysAgo: 0, moodScore: 7, energyScore: 6, sleepTenths: 75, noteAr: 'يوم شغل تقيل بس خلص على خير'),
    MoodRecord(id: 'm1', daysAgo: 1, moodScore: 6, energyScore: 5, sleepTenths: 70, noteAr: 'مزاج متوسط وطاقة على القد'),
    MoodRecord(id: 'm2', daysAgo: 2, moodScore: 8, energyScore: 7, sleepTenths: 80, noteAr: 'نوم كويس ويوم خفيف'),
    MoodRecord(id: 'm3', daysAgo: 3, moodScore: 5, energyScore: 4, sleepTenths: 65, noteAr: 'صداع خفيف من أول اليوم'),
    MoodRecord(id: 'm5', daysAgo: 5, moodScore: 6, energyScore: 6, sleepTenths: 72, noteAr: 'مشي بعد العشا فرق شوية'),
    MoodRecord(id: 'm6', daysAgo: 6, moodScore: 7, energyScore: 7, sleepTenths: 78, noteAr: 'قعدة عيلة هادية'),
    MoodRecord(id: 'm8', daysAgo: 8, moodScore: 4, energyScore: 3, sleepTenths: 60, noteAr: 'نوم قليل ويوم مضغوط'),
    MoodRecord(id: 'm9', daysAgo: 9, moodScore: 6, energyScore: 5, sleepTenths: 70, noteAr: 'رجعت للروتين بالتدريج'),
    MoodRecord(id: 'm11', daysAgo: 11, moodScore: 7, energyScore: 6, sleepTenths: 74, noteAr: 'إنجاز صغير رفع المعنويات'),
    MoodRecord(id: 'm13', daysAgo: 13, moodScore: 9, energyScore: 7, sleepTenths: 82, noteAr: 'يوم إجازة كامل من غير خطط'),
  ];

  static const List<BreathingRecord> sessions = <BreathingRecord>[
    BreathingRecord(id: 'b1', labelAr: 'تنفس الصندوق قبل النوم', inhaleSeconds: 4, holdSeconds: 4, exhaleSeconds: 4, holdAfterSeconds: 4, plannedCycles: 8, completedCycles: 8, daysAgo: 0),
    BreathingRecord(id: 'b2', labelAr: 'زفير أطول لتهدئة التوتر', inhaleSeconds: 4, holdSeconds: 2, exhaleSeconds: 6, holdAfterSeconds: 0, plannedCycles: 10, completedCycles: 7, daysAgo: 1),
    BreathingRecord(id: 'b3', labelAr: 'نمط ٤-٧-٨ المسائي', inhaleSeconds: 4, holdSeconds: 7, exhaleSeconds: 8, holdAfterSeconds: 0, plannedCycles: 6, completedCycles: 6, daysAgo: 3),
    BreathingRecord(id: 'b4', labelAr: 'تنفس قصير بين الاجتماعات', inhaleSeconds: 3, holdSeconds: 0, exhaleSeconds: 5, holdAfterSeconds: 0, plannedCycles: 12, completedCycles: 9, daysAgo: 6),
  ];
}
''';

const String _habitsDomainTemplate = r'''
// دومين العادات: هدف أسبوعي معلن لكل عادة، وأيام معمولة
// مسجلة، وإتمام بالألف (permille) من الأيام اللي الهدف
// بيتوقعها في النافذة، وسلاسل أيام محسوبة من التسجيل.
// التذكير دقيقة معلنة من اليوم؛ جدولة إشعار النظام شغل
// التطبيق المضيف، والدومين بيحسب التذكير الجاي بس.

/// عادة واحدة: هدفها الأسبوعي وأيامها المعمولة وتذكيرها.
class HabitRecord {
  const HabitRecord({
    required this.id,
    required this.labelAr,
    required this.noteAr,
    required this.targetPerWeek,
    required this.completedDaysAgo,
    required this.reminderMinuteOfDay,
    required this.reminderEnabled,
  });

  final String id;
  final String labelAr;
  final String noteAr;

  /// الهدف المعلن: من 1 لـ7 أيام في الأسبوع.
  final int targetPerWeek;

  /// الأيام المعمولة، بأيام كاملة قبل النهارده (0 النهارده).
  final List<int> completedDaysAgo;

  /// وقت التذكير كدقيقة من اليوم، من 0 لـ1439.
  final int reminderMinuteOfDay;
  final bool reminderEnabled;

  bool get doneToday => completedDaysAgo.contains(0);

  /// السلسلة الحالية: أيام متتالية لحد النهارده أو امبارح.
  int get currentStreak {
    final Set<int> days = completedDaysAgo.toSet();
    int start = days.contains(0) ? 0 : 1;
    if (!days.contains(start)) return 0;
    int streak = 0;
    while (days.contains(start)) {
      streak++;
      start++;
    }
    return streak;
  }

  int get longestStreak {
    final Set<int> days = completedDaysAgo.toSet();
    int best = 0;
    for (final int d in days) {
      if (days.contains(d - 1)) continue;
      int run = 0;
      int cur = d;
      while (days.contains(cur)) {
        run++;
        cur++;
      }
      if (run > best) best = run;
    }
    return best;
  }

  int completionsInWindow(int windowDays) =>
      completedDaysAgo.where((int d) => d >= 0 && d < windowDays).length;

  /// الأيام المتوقعة من الهدف في النافذة: هدف × أسابيع كاملة.
  int expectedInWindow(int windowDays) => targetPerWeek * windowDays ~/ 7;

  /// الإتمام بالألف من الأيام المتوقعة، مقرب لأسفل. ممكن
  /// يعدي 1000 لو العادة اتعملت أكتر من هدفها، وبيتقال.
  int completionPermille(int windowDays) => HabitsMath.permille(
    completionsInWindow(windowDays),
    expectedInWindow(windowDays),
  );
}

/// حسابات العادات، كلها أعداد صحيحة.
abstract final class HabitsMath {
  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  static int doneTodayCount(List<HabitRecord> habits) =>
      habits.where((HabitRecord h) => h.doneToday).length;

  static int todayPermille(List<HabitRecord> habits) =>
      permille(doneTodayCount(habits), habits.length);

  static int totalCompletions(List<HabitRecord> habits, int windowDays) =>
      habits.fold(
        0,
        (int s, HabitRecord h) => s + h.completionsInWindow(windowDays),
      );

  static int totalExpected(List<HabitRecord> habits, int windowDays) =>
      habits.fold(
        0,
        (int s, HabitRecord h) => s + h.expectedInWindow(windowDays),
      );

  static int overallCompletionPermille(
    List<HabitRecord> habits,
    int windowDays,
  ) => permille(
    totalCompletions(habits, windowDays),
    totalExpected(habits, windowDays),
  );

  static int remindersEnabledCount(List<HabitRecord> habits) =>
      habits.where((HabitRecord h) => h.reminderEnabled).length;

  /// التذكير الجاي من دقيقة معلنة: أول تذكير مفتوح النهارده
  /// بعد الدقيقة دي، أو أبكر واحد بكره لو الكل عدى.
  static HabitRecord? nextReminderHabit(
    List<HabitRecord> habits,
    int nowMinuteOfDay,
  ) {
    HabitRecord? today;
    HabitRecord? tomorrow;
    for (final HabitRecord h in habits) {
      if (!h.reminderEnabled) continue;
      if (h.reminderMinuteOfDay >= nowMinuteOfDay &&
          (today == null ||
              h.reminderMinuteOfDay < today.reminderMinuteOfDay)) {
        today = h;
      }
      if (tomorrow == null ||
          h.reminderMinuteOfDay < tomorrow.reminderMinuteOfDay) {
        tomorrow = h;
      }
    }
    return today ?? tomorrow;
  }

  /// دقائق كاملة لحد التذكير الجاي، بتلف بعد نص الليل.
  static int? minutesUntilNextReminder(
    List<HabitRecord> habits,
    int nowMinuteOfDay,
  ) {
    final HabitRecord? next = nextReminderHabit(habits, nowMinuteOfDay);
    if (next == null) return null;
    final int diff = next.reminderMinuteOfDay - nowMinuteOfDay;
    return diff >= 0 ? diff : diff + 1440;
  }

  static String formatPermille(int permille) =>
      '${permille ~/ 10}.${permille % 10}٪';

  static String formatMinuteOfDay(int minuteOfDay) {
    final int m = minuteOfDay.clamp(0, 1439);
    return '${(m ~/ 60).toString().padLeft(2, '0')}:'
        '${(m % 60).toString().padLeft(2, '0')}';
  }
}

/// بيانات تجريبية للعرض — خمس عادات في 28 يوم، والوقت
/// المعلن 08:00. بدّلها بعادات المستخدم الحقيقية.
abstract final class HabitsSample {
  static const int windowDays = 28;
  static const int nowMinuteOfDay = 480;

  static const List<HabitRecord> habits = <HabitRecord>[
    HabitRecord(id: 'reading', labelAr: 'قراءة قبل النوم', noteAr: 'عشر صفحات على الأقل من كتاب ورقي', targetPerWeek: 7, completedDaysAgo: <int>[0, 1, 2, 3, 4, 5, 6, 8, 9, 10, 12, 13, 14, 15, 17, 18, 19, 20, 22, 23, 24, 25, 27], reminderMinuteOfDay: 1260, reminderEnabled: true),
    HabitRecord(id: 'walking', labelAr: 'مشي الصبح', noteAr: 'نص ساعة مشي قبل الشغل', targetPerWeek: 5, completedDaysAgo: <int>[0, 1, 3, 4, 6, 8, 10, 11, 13, 15, 17, 18, 20, 22, 24, 25], reminderMinuteOfDay: 450, reminderEnabled: true),
    HabitRecord(id: 'writing', labelAr: 'كتابة حرة', noteAr: 'صفحة واحدة من غير مراجعة', targetPerWeek: 3, completedDaysAgo: <int>[1, 4, 7, 10, 13, 16, 19, 22, 25], reminderMinuteOfDay: 1200, reminderEnabled: false),
    HabitRecord(id: 'water', labelAr: 'شرب مية كفاية', noteAr: 'ازازة كاملة قبل الضهر', targetPerWeek: 7, completedDaysAgo: <int>[0, 2, 3, 5, 6, 9, 10, 12, 14, 15, 17, 19, 20, 22, 24, 26], reminderMinuteOfDay: 540, reminderEnabled: true),
    HabitRecord(id: 'exercise', labelAr: 'تمرين في البيت', noteAr: 'ربع ساعة مقاومة خفيفة', targetPerWeek: 4, completedDaysAgo: <int>[0, 2, 4, 7, 9, 11, 14, 16, 18, 21, 23, 25], reminderMinuteOfDay: 1110, reminderEnabled: true),
  ];
}
''';

const String _journalDomainTemplate = r'''
// دومين اليوميات: عدد كلمات كل مدخلة محسوب من نصها نفسه
// (wordCount مشتق، عمره ما بيتكتب على جنب)، وحصص الوسوم
// بنقاط الأساس (basis points) بأكبر باقي ومجموعها 10000
// بالضبط، وسلسلة كتابة محسوبة من الأيام المسجلة.

/// مدخلة يوميات واحدة. wordCount بيتحسب من bodyAr كل مرة.
class JournalRecord {
  const JournalRecord({
    required this.id,
    required this.titleAr,
    required this.bodyAr,
    required this.daysAgo,
    required this.tagsAr,
    this.pinned = false,
  });

  final String id;
  final String titleAr;
  final String bodyAr;
  final int daysAgo;
  final List<String> tagsAr;
  final bool pinned;

  /// الكلمات: وحدات مفصولة بمسافات، محسوبة من النص نفسه.
  int get wordCount {
    final String trimmed = bodyAr.trim();
    if (trimmed.isEmpty) return 0;
    return trimmed.split(RegExp(r'\s+')).length;
  }

  int get characterCount => bodyAr.runes.length;
}

/// حسابات اليوميات، كلها أعداد صحيحة.
abstract final class JournalMath {
  /// بالألف: الجزء × 1000 ÷ الكل (قسمة صحيحة لأسفل).
  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  static int totalWords(List<JournalRecord> entries) =>
      entries.fold(0, (int s, JournalRecord e) => s + e.wordCount);

  static int averageWords(List<JournalRecord> entries) =>
      entries.isEmpty ? 0 : totalWords(entries) ~/ entries.length;

  static int pinnedCount(List<JournalRecord> entries) =>
      entries.where((JournalRecord e) => e.pinned).length;

  static int entriesThisWeek(List<JournalRecord> entries) =>
      entries.where((JournalRecord e) => e.daysAgo < 7).length;

  static int wordsThisWeek(List<JournalRecord> entries) => entries
      .where((JournalRecord e) => e.daysAgo < 7)
      .fold(0, (int s, JournalRecord e) => s + e.wordCount);

  /// كلمات الأسبوع بالألف من كل الكلمات، مقربة لأسفل.
  static int wordsThisWeekPermille(List<JournalRecord> entries) =>
      permille(wordsThisWeek(entries), totalWords(entries));

  /// سلسلة الكتابة الحالية: أيام متتالية لحد النهارده أو
  /// امبارح، محسوبة من أيام المدخلات.
  static int currentStreak(List<JournalRecord> entries) {
    final Set<int> days = entries.map((JournalRecord e) => e.daysAgo).toSet();
    int start = days.contains(0) ? 0 : 1;
    if (!days.contains(start)) return 0;
    int streak = 0;
    while (days.contains(start)) {
      streak++;
      start++;
    }
    return streak;
  }

  /// عدّ مواضع كل وسم، بترتيب أول ظهور.
  static Map<String, int> tagCounts(List<JournalRecord> entries) {
    final Map<String, int> counts = <String, int>{};
    for (final JournalRecord e in entries) {
      for (final String t in e.tagsAr) {
        counts[t] = (counts[t] ?? 0) + 1;
      }
    }
    return counts;
  }

  /// حصص الوسوم بنقاط الأساس، مجموعها 10000 بالضبط.
  static Map<String, int> tagShareBasisPoints(List<JournalRecord> entries) {
    final Map<String, int> counts = tagCounts(entries);
    final List<String> keys = counts.keys.toList(growable: false);
    final List<int> shares = basisPointShares(<int>[
      for (final String k in keys) counts[k]!,
    ]);
    return <String, int>{
      for (int i = 0; i < keys.length; i++) keys[i]: shares[i],
    };
  }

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

  static String formatBasisPoints(int basisPoints) =>
      '${basisPoints ~/ 100}.${(basisPoints % 100).toString().padLeft(2, '0')}٪';
}

/// بيانات تجريبية للعرض — تمن مدخلات و88 كلمة محسوبة من
/// نصوصها. بدّلها بمدخلات المستخدم الحقيقية.
abstract final class JournalSample {
  static const List<JournalRecord> entries = <JournalRecord>[
    JournalRecord(id: 'j1', titleAr: 'صباح هادي', bodyAr: 'بدأت اليوم بتركيز واضح وكتبت أهم ثلاث مهام قبل ما أفتح أي إشعارات', daysAgo: 0, tagsAr: <String>['شغل', 'تركيز'], pinned: true),
    JournalRecord(id: 'j2', titleAr: 'عشا العيلة', bodyAr: 'قعدنا على العشا وحكينا عن خطط الأسبوع من غير استعجال', daysAgo: 1, tagsAr: <String>['عيلة']),
    JournalRecord(id: 'j3', titleAr: 'مراجعة التصميم', bodyAr: 'خلصت مراجعة التصميم وسجلت ملاحظات صغيرة هتفرق في النسخة الجاية من المشروع', daysAgo: 2, tagsAr: <String>['شغل', 'تعلم'], pinned: true),
    JournalRecord(id: 'j4', titleAr: 'مشي المغرب', bodyAr: 'مشيت نص ساعة بعد المغرب وحسيت إن دماغي هديت فعلا', daysAgo: 4, tagsAr: <String>['صحة']),
    JournalRecord(id: 'j5', titleAr: 'فصل عن الكتابة', bodyAr: 'قرأت فصل قصير عن عادات الكتابة ودوّنت فكرتين أجربهم بكره الصبح', daysAgo: 5, tagsAr: <String>['تعلم', 'قراءة']),
    JournalRecord(id: 'j6', titleAr: 'يوم بطيء', bodyAr: 'يوم بطيء ومريح قضيناه في البيت من غير خطط كبيرة', daysAgo: 7, tagsAr: <String>['عيلة', 'صحة']),
    JournalRecord(id: 'j7', titleAr: 'اجتماع طويل', bodyAr: 'اجتماع طويل لكنه طلع بقرارات واضحة ومسؤوليات موزعة على الفريق كله', daysAgo: 9, tagsAr: <String>['شغل']),
    JournalRecord(id: 'j8', titleAr: 'كتاب قديم', bodyAr: 'رجعت لكتاب قديم ولقيت تعليقاتي على الهامش أجمل من النص نفسه', daysAgo: 12, tagsAr: <String>['قراءة']),
  ];
}
''';

const Map<SukoonAppTemplateV36, List<String>> _screenTemplates =
    <SukoonAppTemplateV36, List<String>>{
      SukoonAppTemplateV36.mentalHealth: <String>[
        _mentalMoodTemplate,
        _mentalBreathingTemplate,
        _mentalSupportTemplate,
      ],
      SukoonAppTemplateV36.habits: <String>[
        _habitsTodayTemplate,
        _habitsListTemplate,
        _habitsRemindersTemplate,
      ],
      SukoonAppTemplateV36.journal: <String>[
        _journalEntriesTemplate,
        _journalTagsTemplate,
        _journalWeekTemplate,
      ],
    };

const String _mentalMoodTemplate = r'''
// مزاج الصحة النفسية: دفتر هادئ — كل تسجيل سطر بدرجته
// وطاقته ونومه، والمتوسطات بالألف المضبوط. البيانات
// تجريبية (MentalHealthSample) لحد ما تربط تسجيلاتك.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/mental_health_domain.dart';

class MoodScreen extends StatelessWidget {
  const MoodScreen({super.key});

  String _dayAr(int daysAgo) => switch (daysAgo) {
    0 => 'النهارده',
    1 => 'امبارح',
    _ => 'من $daysAgo أيام',
  };

  @override
  Widget build(BuildContext context) {
    const List<MoodRecord> records = MentalHealthSample.checkIns;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · المزاج',
              title: 'متوسط المزاج '
                  '${MentalHealthMath.formatPermille(MentalHealthMath.moodPermille(records))} '
                  'من عشرة',
              lede: '${records.length} تسجيلات في '
                  '${MentalHealthSample.windowDays} يوم '
                  '(${MentalHealthMath.formatPermille(MentalHealthMath.coveragePermille(records, MentalHealthSample.windowDays))} '
                  'تغطية)، وسلسلة '
                  '${MentalHealthMath.currentStreak(records)} أيام. '
                  'بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < records.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: '${_dayAr(records[i].daysAgo)} — ${records[i].noteAr}',
                value: 'مزاج ${records[i].moodScore} من 10',
                note: 'طاقة ${records[i].energyScore} من 10 · نوم '
                    '${records[i].sleepTenths ~/ 10}.${records[i].sleepTenths % 10} ساعة',
                showHairline: i + 1 < records.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _mentalBreathingTemplate = r'''
// تنفس الصحة النفسية: كل جلسة سطر بنمطها ودوراتها وثوانيها
// المحسوبة من دورات كاملة، والجزئية باينة جزئية. البيانات
// تجريبية (MentalHealthSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/mental_health_domain.dart';

class BreathingScreen extends StatelessWidget {
  const BreathingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<BreathingRecord> sessions = MentalHealthSample.sessions;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · التنفس',
              title: '${MentalHealthMath.completedBreathingSeconds(sessions)} '
                  'ثانية تنفس معمولة',
              lede: 'من '
                  '${MentalHealthMath.plannedBreathingSeconds(sessions)} '
                  'ثانية مخططة '
                  '(${MentalHealthMath.formatPermille(MentalHealthMath.breathingSecondsPermille(sessions))})، '
                  'وجلسات كاملة '
                  '${MentalHealthMath.completedSessionCount(sessions)} '
                  'من ${sessions.length}. بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < sessions.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: sessions[i].labelAr,
                value: '${sessions[i].completedCycles} من '
                    '${sessions[i].plannedCycles} دورات',
                note: 'شهيق ${sessions[i].inhaleSeconds} · حبس '
                    '${sessions[i].holdSeconds} · زفير '
                    '${sessions[i].exhaleSeconds} · حبس '
                    '${sessions[i].holdAfterSeconds} ثانية · '
                    '${sessions[i].completedSeconds} ثانية معمولة',
                showHairline: i + 1 < sessions.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _mentalSupportTemplate = r'''
// دعم الصحة النفسية: تنبيه الأزمة بالحرف الأول، وبعده جهات
// الدعم اللي التطبيق يعلنها. البيانات تجريبية: مفيش أرقام
// مخترعة هنا، والمضيف بيحط جهات محلية موثقة.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/mental_health_domain.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            const SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الدعم',
              title: 'الدعم وقت الأزمة',
              lede: crisisDisclaimerAr,
              numeral: '03',
            ),
            const SizedBox(height: 24),
            const SukoonSpecimenRow(
              index: '٠١',
              label: 'جهة دعم محلية يضيفها التطبيق',
              value: 'المضيف يضيف الرقم الموثق',
              note: 'بيانات تجريبية لحد ما المضيف يعلن جهة حقيقية، '
                  'والقالب مش بيخترع أرقام',
            ),
            const SukoonSpecimenRow(
              index: '٠٢',
              label: 'شخص تثق فيه',
              value: 'اختاره بنفسك',
              note: 'أقرب دعم غالبًا بيبدأ من شخص يعرفك',
            ),
            const SukoonSpecimenRow(
              index: '٠٣',
              label: 'أيام مزاجها 4 أو أقل في الدفتر',
              value: 'عدّ مسجل، مش درجة خطورة',
              note: 'الرقم ده وصف للي اتسجل، ومش تشخيص ولا تنبيه '
                  'لأي متخصص',
              showHairline: false,
            ),
          ],
        ),
      ),
    );
  }
}
''';

const String _habitsTodayTemplate = r'''
// يوم العادات: اللي اتعمل النهارده واللي لسه، بإتمام بالألف
// المضبوط. البيانات تجريبية (HabitsSample) لحد ما تربط
// عاداتك الحقيقية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/habits_domain.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<HabitRecord> habits = HabitsSample.habits;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · اليوم',
              title: '${HabitsMath.doneTodayCount(habits)} عادات اتعملت '
                  'النهارده من ${habits.length}',
              lede: 'إتمام النهارده '
                  '${HabitsMath.formatPermille(HabitsMath.todayPermille(habits))}، '
                  'وإتمام ${HabitsSample.windowDays} يوم '
                  '${HabitsMath.formatPermille(HabitsMath.overallCompletionPermille(habits, HabitsSample.windowDays))}. '
                  'بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < habits.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: habits[i].labelAr,
                value: habits[i].doneToday ? 'اتعملت النهارده' : 'لسه النهارده',
                note: 'سلسلة حالية ${habits[i].currentStreak} أيام · '
                    'هدف ${habits[i].targetPerWeek} أيام في الأسبوع',
                showHairline: i + 1 < habits.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _habitsListTemplate = r'''
// قائمة العادات: كل عادة سطر بهدفها وسلسلتها وإتمامها
// بالألف من الأيام المتوقعة. البيانات تجريبية
// (HabitsSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/habits_domain.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<HabitRecord> habits = HabitsSample.habits;
    const int window = HabitsSample.windowDays;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · العادات',
              title: '${HabitsMath.totalCompletions(habits, window)} يوم '
                  'معمول من ${HabitsMath.totalExpected(habits, window)} '
                  'متوقع',
              lede: 'الإتمام الكلي '
                  '${HabitsMath.formatPermille(HabitsMath.overallCompletionPermille(habits, window))} '
                  'في $window يوم. بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < habits.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: habits[i].labelAr,
                value: 'إتمام '
                    '${HabitsMath.formatPermille(habits[i].completionPermille(window))}',
                note: '${habits[i].noteAr} · معمول '
                    '${habits[i].completionsInWindow(window)} من '
                    '${habits[i].expectedInWindow(window)} يوم متوقع · '
                    'أطول سلسلة ${habits[i].longestStreak} أيام',
                showHairline: i + 1 < habits.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _habitsRemindersTemplate = r'''
// تذكيرات العادات: كل تذكير سطر بوقته وحالته، والتذكير
// الجاي محسوب من دقيقة معلنة. جدولة إشعار النظام شغل
// التطبيق. البيانات تجريبية (HabitsSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/habits_domain.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<HabitRecord> habits = HabitsSample.habits;
    const int now = HabitsSample.nowMinuteOfDay;
    final HabitRecord? next = HabitsMath.nextReminderHabit(habits, now);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · التذكيرات',
              title: next == null
                  ? 'مفيش تذكير مفتوح'
                  : 'التذكير الجاي: ${next.labelAr} '
                        '${HabitsMath.formatMinuteOfDay(next.reminderMinuteOfDay)}',
              lede: 'الوقت المعلن دلوقتي '
                  '${HabitsMath.formatMinuteOfDay(now)}، والتذكيرات '
                  'المفتوحة ${HabitsMath.remindersEnabledCount(habits)} '
                  'من ${habits.length}، والجاي بعد '
                  '${HabitsMath.minutesUntilNextReminder(habits, now) ?? 0} '
                  'دقيقة. بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < habits.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: habits[i].labelAr,
                value: habits[i].reminderEnabled
                    ? 'تذكير ${HabitsMath.formatMinuteOfDay(habits[i].reminderMinuteOfDay)}'
                    : 'التذكير مقفول',
                note: habits[i].reminderEnabled
                    ? 'جدولة إشعار النظام على التطبيق المضيف'
                    : 'الوقت المحفوظ '
                          '${HabitsMath.formatMinuteOfDay(habits[i].reminderMinuteOfDay)} '
                          'لو فتحته تاني',
                showHairline: i + 1 < habits.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _journalEntriesTemplate = r'''
// مدخلات اليوميات: كل مدخلة سطر بعنوانها وكلماتها المحسوبة
// من نصها ووسومها. البيانات تجريبية (JournalSample) لحد ما
// تربط مدخلاتك الحقيقية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/journal_domain.dart';

class EntriesScreen extends StatelessWidget {
  const EntriesScreen({super.key});

  String _dayAr(int daysAgo) => switch (daysAgo) {
    0 => 'النهارده',
    1 => 'امبارح',
    _ => 'من $daysAgo أيام',
  };

  @override
  Widget build(BuildContext context) {
    const List<JournalRecord> entries = JournalSample.entries;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · المدخلات',
              title: '${entries.length} مدخلات و'
                  '${JournalMath.totalWords(entries)} كلمة',
              lede: 'عدد الكلمات محسوب من النص نفسه، بمتوسط '
                  '${JournalMath.averageWords(entries)} كلمة للمدخلة، '
                  'وسلسلة كتابة ${JournalMath.currentStreak(entries)} '
                  'أيام. بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < entries.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: '${entries[i].titleAr} — ${_dayAr(entries[i].daysAgo)}',
                value: '${entries[i].wordCount} كلمة'
                    '${entries[i].pinned ? ' · مثبتة' : ''}',
                note: '${entries[i].bodyAr} · وسوم: '
                    '${entries[i].tagsAr.join('، ')}',
                showHairline: i + 1 < entries.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _journalTagsTemplate = r'''
// وسوم اليوميات: كل وسم سطر بعدده وحصته بنقاط الأساس،
// والحصص مجموعها مية في المية بالضبط. البيانات تجريبية
// (JournalSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/journal_domain.dart';

class TagsScreen extends StatelessWidget {
  const TagsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<JournalRecord> entries = JournalSample.entries;
    final Map<String, int> counts = JournalMath.tagCounts(entries);
    final Map<String, int> shares =
        JournalMath.tagShareBasisPoints(entries);
    final List<String> tags = counts.keys.toList(growable: false);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الوسوم',
              title: '${tags.length} وسوم على المدخلات',
              lede: 'حصص الوسوم بنقاط الأساس بأكبر باقي، ومجموعها '
                  'مية في المية بالضبط مش 99.9. بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < tags.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: tags[i],
                value: JournalMath.formatBasisPoints(shares[tags[i]] ?? 0),
                note: '${counts[tags[i]]} مدخلات شايلة الوسم ده',
                showHairline: i + 1 < tags.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _journalWeekTemplate = r'''
// أسبوع اليوميات: مدخلات وكلمات آخر سبع أيام والمثبتة،
// بأرقام محسوبة من النصوص. البيانات تجريبية
// (JournalSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/journal_domain.dart';

class WeekScreen extends StatelessWidget {
  const WeekScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<JournalRecord> entries = JournalSample.entries;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الأسبوع',
              title: '${JournalMath.entriesThisWeek(entries)} مدخلات '
                  'الأسبوع ده',
              lede: 'بـ${JournalMath.wordsThisWeek(entries)} كلمة محسوبة '
                  'من النصوص، وسلسلة كتابة حالية '
                  '${JournalMath.currentStreak(entries)} أيام. '
                  'بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            SukoonSpecimenRow(
              index: '٠١',
              label: 'كلمات الأسبوع',
              value: '${JournalMath.wordsThisWeek(entries)} كلمة',
              note: 'من ${JournalMath.entriesThisWeek(entries)} مدخلات '
                  'في آخر سبع أيام',
            ),
            SukoonSpecimenRow(
              index: '٠٢',
              label: 'المدخلات المثبتة',
              value: '${JournalMath.pinnedCount(entries)} مثبتة',
              note: 'من ${entries.length} مدخلات في الدفتر كله',
            ),
            SukoonSpecimenRow(
              index: '٠٣',
              label: 'كل الكلمات',
              value: '${JournalMath.totalWords(entries)} كلمة',
              note: 'بمتوسط ${JournalMath.averageWords(entries)} كلمة '
                  'للمدخلة الواحدة',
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

const Map<SukoonAppTemplateV36, String> _domainTestTemplates =
    <SukoonAppTemplateV36, String>{
      SukoonAppTemplateV36.mentalHealth: _mentalHealthDomainTestTemplate,
      SukoonAppTemplateV36.habits: _habitsDomainTestTemplate,
      SukoonAppTemplateV36.journal: _journalDomainTestTemplate,
    };

const String _mentalHealthDomainTestTemplate = r'''
// اختبارات دومين الصحة النفسية: متوسطات بالألف وحصص
// نطاقات مجموعها 10000 وتنفس بثواني دورات وتنبيه أزمة
// صريح، من البيانات التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/mental_health_domain.dart';

void main() {
  test('المزاج والطاقة والنوم والتغطية والسلسلة بالألف المضبوط', () {
    const List<MoodRecord> records = MentalHealthSample.checkIns;
    expect(records, hasLength(10));
    // مجموع المزاج 65 على 10 تسجيلات يعني 650 بالألف.
    expect(MentalHealthMath.moodPermille(records), 650);
    expect(MentalHealthMath.energyPermille(records), 560);
    // مجموع النوم 726 أعشار على 10 يعني 72 مقربة لأسفل.
    expect(MentalHealthMath.averageSleepTenths(records), 72);
    // 10 أيام مميزة من نافذة 14 يعني 714 بالألف.
    expect(
      MentalHealthMath.coveragePermille(records, MentalHealthSample.windowDays),
      714,
    );
    expect(MentalHealthMath.currentStreak(records), 4);
    expect(MentalHealthMath.lowMoodDays(records), 1);
    expect(MentalHealthMath.formatPermille(650), '65.0٪');
  });

  test('حصص النطاقات بنقاط الأساس مجموعها 10000 بالضبط', () {
    final List<int> shares =
        MentalHealthMath.bandShareBasisPoints(MentalHealthSample.checkIns);
    // منخفض 0 ومتوسط 5 وكويس 4 وعالي 1 من 10.
    expect(shares, <int>[0, 5000, 4000, 1000]);
    expect(shares.fold(0, (int s, int v) => s + v), 10000);
    // أوزان محرجة: تلاتة متساويين ما بيجمعوش 9999.
    expect(MentalHealthMath.basisPointShares(<int>[1, 1, 1]),
        <int>[3334, 3333, 3333]);
    expect(MentalHealthMath.basisPointShares(<int>[0, 0]), <int>[0, 0]);
  });

  test('التنفس: ثواني دورات كاملة وتنبيه أزمة مش طبي', () {
    const List<BreathingRecord> sessions = MentalHealthSample.sessions;
    expect(sessions, hasLength(4));
    // المخطط 128+120+114+96 = 458 ثانية.
    expect(MentalHealthMath.plannedBreathingSeconds(sessions), 458);
    // المعمول 128+84+114+72 = 398 ثانية.
    expect(MentalHealthMath.completedBreathingSeconds(sessions), 398);
    // 398 من 458 يعني 868 بالألف (لأسفل).
    expect(MentalHealthMath.breathingSecondsPermille(sessions), 868);
    expect(MentalHealthMath.completedSessionCount(sessions), 2);
    expect(sessions[1].completionPermille, 700);
    // التنبيه بيقول صراحة إنه مش رعاية طبية ولا تشخيص.
    expect(crisisDisclaimerAr, contains('مش رعاية طبية'));
    expect(crisisDisclaimerAr, contains('مش تشخيص'));
    expect(crisisDisclaimerAr, contains('مش علاج'));
  });
}
''';

const String _habitsDomainTestTemplate = r'''
// اختبارات دومين العادات: إتمام بالألف وسلاسل أيام وتذكير
// جاي محسوب من دقيقة معلنة، من البيانات التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/habits_domain.dart';

void main() {
  test('النهارده والإتمام الكلي بالألف المضبوط', () {
    const List<HabitRecord> habits = HabitsSample.habits;
    expect(habits, hasLength(5));
    // اتعمل النهارده 4 من 5 يعني 800 بالألف.
    expect(HabitsMath.doneTodayCount(habits), 4);
    expect(HabitsMath.todayPermille(habits), 800);
    // المعمول 23+16+9+16+12 = 76 والمتوقع 28+20+12+28+16 = 104.
    expect(HabitsMath.totalCompletions(habits, HabitsSample.windowDays), 76);
    expect(HabitsMath.totalExpected(habits, HabitsSample.windowDays), 104);
    // 76 من 104 يعني 730 بالألف (لأسفل).
    expect(
      HabitsMath.overallCompletionPermille(habits, HabitsSample.windowDays),
      730,
    );
    expect(HabitsMath.formatPermille(730), '73.0٪');
  });

  test('سلاسل وإتمام كل عادة لوحدها', () {
    const List<HabitRecord> habits = HabitsSample.habits;
    // القراءة: سلسلة 7 وإتمام 23 من 28 يعني 821 بالألف.
    expect(habits[0].currentStreak, 7);
    expect(habits[0].longestStreak, 7);
    expect(habits[0].completionPermille(HabitsSample.windowDays), 821);
    // الكتابة: آخر يوم امبارح فسلسلتها 1، وإتمامها 9 من 12.
    expect(habits[2].doneToday, isFalse);
    expect(habits[2].currentStreak, 1);
    expect(habits[2].completionPermille(HabitsSample.windowDays), 750);
    // المية: 16 من 28 يعني 571 بالألف.
    expect(habits[3].completionPermille(HabitsSample.windowDays), 571);
  });

  test('التذكير الجاي من الدقيقة المعلنة', () {
    const List<HabitRecord> habits = HabitsSample.habits;
    expect(HabitsMath.remindersEnabledCount(habits), 4);
    // الوقت المعلن 08:00 والجاي تذكير المية 09:00 بعد 60 دقيقة.
    final HabitRecord? next =
        HabitsMath.nextReminderHabit(habits, HabitsSample.nowMinuteOfDay);
    expect(next?.id, 'water');
    expect(
      HabitsMath.minutesUntilNextReminder(
        habits,
        HabitsSample.nowMinuteOfDay,
      ),
      60,
    );
    expect(HabitsMath.formatMinuteOfDay(540), '09:00');
    // بعد آخر تذكير النهارده، الجاي أبكر واحد بكره.
    expect(HabitsMath.nextReminderHabit(habits, 1300)?.id, 'walking');
    expect(HabitsMath.minutesUntilNextReminder(habits, 1300), 590);
  });
}
''';

const String _journalDomainTestTemplate = r'''
// اختبارات دومين اليوميات: كلمات محسوبة من النص وحصص وسوم
// مجموعها 10000 وسلسلة كتابة، من البيانات التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/journal_domain.dart';

void main() {
  test('الكلمات محسوبة من النصوص نفسها', () {
    const List<JournalRecord> entries = JournalSample.entries;
    expect(entries, hasLength(8));
    // كلمات المدخلات 13+10+12+10+11+10+11+11 = 88.
    expect(JournalMath.totalWords(entries), 88);
    expect(JournalMath.averageWords(entries), 11);
    expect(entries[0].wordCount, 13);
    expect(entries[2].wordCount, 12);
    // الأسبوع ده 5 مدخلات بـ56 كلمة.
    expect(JournalMath.entriesThisWeek(entries), 5);
    expect(JournalMath.wordsThisWeek(entries), 56);
    // 56 من 88 كلمة يعني 636 بالألف (لأسفل).
    expect(JournalMath.wordsThisWeekPermille(entries), 636);
    expect(JournalMath.pinnedCount(entries), 2);
    expect(JournalMath.currentStreak(entries), 3);
  });

  test('حصص الوسوم بنقاط الأساس مجموعها 10000 بالضبط', () {
    final Map<String, int> counts =
        JournalMath.tagCounts(JournalSample.entries);
    // شغل 3 وتركيز 1 وعيلة 2 وتعلم 2 وصحة 2 وقراءة 2.
    expect(counts['شغل'], 3);
    expect(counts['تركيز'], 1);
    expect(counts.values.fold(0, (int s, int v) => s + v), 12);
    final Map<String, int> shares =
        JournalMath.tagShareBasisPoints(JournalSample.entries);
    expect(shares.values.toList(), <int>[2500, 833, 1667, 1667, 1667, 1666]);
    expect(shares.values.fold(0, (int s, int v) => s + v), 10000);
    expect(JournalMath.formatBasisPoints(2500), '25.00٪');
    // أوزان محرجة: تلاتة متساويين ما بيجمعوش 9999.
    expect(JournalMath.basisPointShares(<int>[1, 1, 1]),
        <int>[3334, 3333, 3333]);
  });
}
''';

const String _readmeTemplate = r'''
# __APP_AR__ (__APP_EN__)

__DESCRIPTION_AR__

مشروع Flutter مولّد من قالب سكون UI v36.0.0: ثلاث شاشات دفترية
(__LABEL1__، __LABEL2__، __LABEL3__) وملف دومين نقي
`__DOMAIN_FILE__` حساباته بأعداد صحيحة ومتغطية باختبارات.
الحزمة `__PACKAGE_ID__`، وسكون مثبّتة على إصدار `v36.0.0`
من الريبو الرسمي. البيانات اللي في الشاشات تجريبية ومكتوب
عليها كده — بدّلها ببياناتك الحقيقية. القالب ده واحد من
ثلاثة قوالب وصلوا مع كيتاتهم في نفس الإصدار ووسّعوا خريطة
كيتس سكون من 15/15 لـ18/18، بعد ما كانت 12/12 قبلها.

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
  متوسطات مزاج بالألف وحصص نطاقات مجموعها 10000 وتنبيه
  أزمة صريح في الصحة النفسية، إتمام عادات بالألف وسلاسل
  أيام وتذكير جاي محسوب في العادات، كلمات محسوبة من النص
  وحصص وسوم مجموعها 10000 في اليوميات.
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
- الصحة النفسية: القالب دفتر تسجيل شخصي، مش رعاية طبية
  ومش تشخيص ومش علاج، ومفيش متخصص بيراقب اللي بيتسجل.
  تنبيه الأزمة في الدومين لازم يفضل معروض في شاشة الدعم،
  وجهات الدعم المحلية الموثقة مسؤولية التطبيق المضيف —
  القالب مش بيخترع أرقام خطوط مساعدة. تسجيلات المزاج
  بيانات حساسة: احفظها محليًا وامسحها بطلب صاحبها.
- العادات: جدولة إشعارات التذكير شغل التطبيق المضيف
  وأذونات النظام؛ القالب بيحسب التذكير الجاي من دقيقة
  معلنة بس ومش بيدّعي إنه نبّه حد.
- اليوميات: نصوص المدخلات بيانات مستخدم خاصة؛ احفظها
  محليًا أو مشفرة وامسحها بطلب صاحبها، وعدد الكلمات
  بيتحسب من النص فما تكتبوش على جنب.
- الأسرار (مفاتيح API، كلمات سر، ملفات توقيع) عمرها ما تدخل
  الكود أو الريبو؛ مرّرها وقت التشغيل بـ `--dart-define`
  أو من خزنة أسرار، و`.gitignore` المولّد بيحجب الأنواع
  الشائعة. فحص ما قبل النشر v36 بيدوّر على أشكالها الشائعة.

## قبل النشر

شغّل فحص ما قبل النشر v36 على ملفات المشروع: أسرار، أيقونات،
تثبيت مرجع سكون على `v36.0.0`، اكتمال القالب (دومين واختباره
وثلاث شاشات)، حسابات دومين بأعداد صحيحة (تنبيه أزمة ومتوسط
مزاج بالألف في الصحة النفسية، إتمام بالألف وسلاسل في
العادات، كلمات مشتقة وحصص وسوم مجموعها 10000 في اليوميات)،
بيانات تجريبية مُعلنة كتجريبية، إعلان خريطة الكيتس 18/18 في
بيانات القالب، تبرير الأذونات، نصوص الخصوصية، وتلميحات ضد
السلوب — وبيديك درجة من ١٠٠ وملاحظات عربية بإصلاحات محددة.
الفحص نصي؛ البناء والتجربة على جهاز لسه شرط قبل الإرسال،
وخطة دخان الـAPK (توليد، إنشاء، جلب، تحليل، اختبار، بناء)
لازم تعدي خطواتها كلها قبل ما تقول إن فيه APK.

## ملحوظات صادقة

- القالب مولّد كنصوص وأيقونات؛ محدش كمّله أو جرّبه على جهاز
  نيابة عنك. `flutter analyze` و`flutter test` و`flutter run`
  هم إثباتك الأول.
- سكون UI لسه مش على pub.dev؛ الاعتمادية من GitHub بـ ref
  مثبّت `v36.0.0`، فالبناء قابل للتكرار طالما الريبو متاح.
- خدمات الدعم النفسي وجدولة الإشعارات ومزامنة اليوميات
  محتاجة إعداد منصتك وحساباتك ومراجعة مختصين؛ القالب
  بيجهّز الشاشات والحسابات والسجلات بس.
''';

// 5. Pre-publish check v36 -----------------------------------------------------

/// The verdict of [SukoonPrePublishCheckV36]: the v35 report
/// (which contains the v34/v33/v32/v31/v30/v29/v26 reports)
/// plus the v36 findings, scored together (100 − 15/error −
/// 5/warning − 1/info, clamped — same arithmetic as v26–v35
/// so scores compare across versions).
@immutable
class SukoonPrePublishReportV36 {
  SukoonPrePublishReportV36({
    required this.baseReport,
    required List<SukoonPublishFinding> extraFindings,
  }) : extraFindings = List<SukoonPublishFinding>.unmodifiable(extraFindings);

  /// What the v35 check (v26 + v29 + v30 + v31 + v32 + v33 +
  /// v34 + v35 layers) found.
  final SukoonPrePublishReportV35 baseReport;

  /// Findings only the v36 layer adds.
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
      ? 'جاهز للنشر من ناحية فحص v36 النصي: الدرجة $score/100، '
            'من غير أخطاء مانعة، و$warnings تنبيه و$infos ملحوظة. '
            'لسه لازم بناء وتجربة حقيقية على جهاز قبل الإرسال.'
      : 'مش جاهز للنشر: الدرجة $score/100، وفيه $errors خطأ مانع '
            'و$warnings تنبيه. صلّح الأخطاء الأول وبعدين أعد الفحص.';

  Map<String, Object?> toJson() => <String, Object?>{
    'checkVersion': sukoonTemplatesV36Version,
    'score': score,
    'readyToPublish': readyToPublish,
    'errors': errors,
    'warnings': warnings,
    'infos': infos,
    'kitMapCoverage': SukoonKitMapV36.coverageLabel,
    'previousKitMapCoverage': SukoonKitMapV36.previousCoverageLabel,
    'earlierKitMapCoverage': SukoonKitMapV36.earlierCoverageLabel,
    'summaryAr': summaryAr,
    'findings': findings.map((SukoonPublishFinding f) => f.toJson()).toList(),
  };
}

typedef _AddFindingV36 = void Function(
  String id,
  SukoonPublishSeverity sev,
  String titleAr,
  String detailAr,
  String fixAr, {
  String? file,
  int? line,
});

/// Pre-publish check v36: the v35 scan plus a ninth layer.
///
/// Inherited (v26 + v29 + v30 + v31 + v32 + v33 + v34 + v35):
/// required files, Sukoon ref pinned to an exact release,
/// version consistency, placeholders, icons, permission
/// justification, privacy strings, secret shapes including
/// literal API keys, moving git refs, template completeness,
/// float-money and fake-metric hints, anti-slop code hints,
/// stale-ref, domain-exactness, sample-labelling, and the
/// completed-map declarations of their own releases.
///
/// Added in v36:
///  * stale v35 refs (`v35.0.0`) left in generated files after
///    a re-pin — a template that says two versions ships
///    neither;
///  * a mental health domain with no crisis disclaimer
///    (`crisisDisclaimerAr`) beside its mood permille
///    (`moodPermille`) — a mood ledger that does not say it
///    is not medical care can be read as a service it is not;
///  * a habits domain without completion permille
///    (`completionPermille`) and counted streaks
///    (`currentStreak`) — a habit percentage with no stated
///    denominator is decoration;
///  * a journal domain without derived word counts
///    (`wordCount`) and exact tag shares
///    (`tagShareBasisPoints` summing to `10000`) — counts
///    typed beside the text drift from the text;
///  * template metadata (`sukoon/template.json`) that does not
///    declare the eighteen-kit map (`18/18`) — the three v36
///    templates exist to extend it, so their metadata says so.
///
/// Pure text analysis over the maps handed in. Regex shapes
/// catch common leaks; they cannot prove a tree is clean, and
/// no score here proves the app builds — that is the APK
/// smoke chain.
class SukoonPrePublishCheckV36 {
  const SukoonPrePublishCheckV36({
    this.expectedSukoonRef = sukoonTemplatesV36GitRef,
    this.justifiedPermissions = const <String>{},
  });

  final String expectedSukoonRef;
  final Set<String> justifiedPermissions;

  static SukoonPrePublishReportV36 checkFiles(
    Map<String, String> files, {
    String expectedSukoonRef = sukoonTemplatesV36GitRef,
    Set<String> justifiedPermissions = const <String>{},
    Iterable<String> binaryPaths = const <String>[],
  }) => SukoonPrePublishCheckV36(
    expectedSukoonRef: expectedSukoonRef,
    justifiedPermissions: justifiedPermissions,
  ).run(files, binaryPaths: binaryPaths);

  static SukoonPrePublishReportV36 checkTemplate(
    SukoonTemplateProjectV36 project,
  ) => checkFiles(project.textFiles, binaryPaths: project.iconPngs.keys);

  SukoonPrePublishReportV36 run(
    Map<String, String> files, {
    Iterable<String> binaryPaths = const <String>[],
  }) {
    final SukoonPrePublishReportV35 base = SukoonPrePublishCheckV35.checkFiles(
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
    _checkMentalHealthDisclaimer(files, add);
    _checkHabitsCompletion(files, add);
    _checkJournalExactness(files, add);
    _checkKitMapDeclared(files, add);
    return SukoonPrePublishReportV36(baseReport: base, extraFindings: out);
  }

  void _checkStaleRefs(Map<String, String> files, _AddFindingV36 add) {
    // Split literal so this file does not flag its own documentation
    // when a generated tree happens to include it.
    const String stale =
        'v35'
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
            'stale-ref-v36',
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

  void _checkMentalHealthDisclaimer(
    Map<String, String> files,
    _AddFindingV36 add,
  ) {
    final String? domain = files['lib/domain/mental_health_domain.dart'];
    if (domain == null) return;
    if (!domain.contains('crisisDisclaimerAr') ||
        !domain.contains('moodPermille') ||
        !domain.contains('مش رعاية طبية')) {
      add(
        'mental-health-disclaimer-v36',
        SukoonPublishSeverity.warning,
        'دفتر صحة نفسية من غير تنبيه أزمة صريح',
        'lib/domain/mental_health_domain.dart ما بيقولش '
            'crisisDisclaimerAr جنب moodPermille، أو التنبيه مش '
            'بيقول إنه مش رعاية طبية — دفتر مزاج ساكت عن حدوده '
            'ممكن يتفهم كخدمة طبية وهو مش كده.',
        'اكتب تنبيه الأزمة صراحة (مش رعاية طبية ومش تشخيص '
            'ومش علاج) واعرضه في شاشة الدعم، وغطيه باختبار.',
        file: 'lib/domain/mental_health_domain.dart',
      );
    }
  }

  void _checkHabitsCompletion(Map<String, String> files, _AddFindingV36 add) {
    final String? domain = files['lib/domain/habits_domain.dart'];
    if (domain == null) return;
    if (!domain.contains('completionPermille') ||
        !domain.contains('currentStreak')) {
      add(
        'habits-completion-v36',
        SukoonPublishSeverity.warning,
        'عادات من غير إتمام بالألف أو سلاسل محسوبة',
        'lib/domain/habits_domain.dart ناقصه completionPermille '
            'أو currentStreak — نسبة إتمام من غير مقام معلن '
            'وسلسلة مش محسوبة من الأيام زينة مش دفتر.',
        'احسب الإتمام بالألف من الأيام المتوقعة من الهدف '
            'الأسبوعي، والسلاسل من الأيام المسجلة، وغطيهم باختبارات.',
        file: 'lib/domain/habits_domain.dart',
      );
    }
  }

  void _checkJournalExactness(Map<String, String> files, _AddFindingV36 add) {
    final String? domain = files['lib/domain/journal_domain.dart'];
    if (domain == null) return;
    if (!domain.contains('wordCount') ||
        !domain.contains('tagShareBasisPoints') ||
        !domain.contains('10000')) {
      add(
        'journal-exact-v36',
        SukoonPublishSeverity.warning,
        'يوميات من غير كلمات مشتقة أو حصص وسوم مضبوطة',
        'lib/domain/journal_domain.dart ناقصه wordCount '
            'المحسوب من النص أو tagShareBasisPoints اللي '
            'مجموعها 10000 — عدّ مكتوب على جنب بيبعد عن النص '
            'مع أول تعديل.',
        'اشتق عدد الكلمات من النص نفسه واحسب حصص الوسوم '
            'بأكبر باقي، وغطي مجموع الـ10000 باختبار.',
        file: 'lib/domain/journal_domain.dart',
      );
    }
  }

  void _checkKitMapDeclared(Map<String, String> files, _AddFindingV36 add) {
    final String? meta = files['sukoon/template.json'];
    if (meta == null) return;
    if (!meta.contains(SukoonKitMapV36.coverageLabel)) {
      add(
        'kit-map-v36',
        SukoonPublishSeverity.warning,
        'بيانات القالب مش معلنة خريطة الكيتس الثمانية عشر',
        'sukoon/template.json ما بيقولش إن خريطة الكيتس '
            '${SukoonKitMapV36.coverageLabel} — قوالب الصحة '
            'النفسية والعادات واليوميات موجودة عشان توسعها، '
            'وبياناتهم لازم تقول كده.',
        'ولّد القالب من جديد أو ضيف kitMapCoverage بقيمة '
            '${SukoonKitMapV36.coverageLabel} لبيانات القالب.',
        file: 'sukoon/template.json',
      );
    }
  }
}

// 6. APK smoke plan / result ---------------------------------------------------

/// One stage of the real proof chain for a generated template.
enum SukoonApkSmokeStageV36 {
  generate('التوليد'),
  flutterCreate('إنشاء مجلدات المنصة'),
  pubGet('جلب الاعتماديات'),
  analyze('التحليل'),
  test('الاختبارات'),
  buildApk('بناء APK');

  const SukoonApkSmokeStageV36(this.labelAr);
  final String labelAr;
}

/// Honest per-step outcome. `blocked` means the environment
/// stopped the step (for example Java/Gradle networking
/// refused in a sandbox) — recorded with its exact failure,
/// never a pass.
enum SukoonApkSmokeStatusV36 {
  passed('عدّت'),
  failed('وقعت'),
  blocked('اتحجبت'),
  notRun('لسه ما اشتغلتش');

  const SukoonApkSmokeStatusV36(this.labelAr);
  final String labelAr;
}

/// One recorded smoke step: stage, status, the exact command,
/// exit code when there is one, and a detail line.
@immutable
class SukoonApkSmokeStepV36 {
  const SukoonApkSmokeStepV36({
    required this.stage,
    required this.status,
    required this.command,
    this.exitCode,
    this.detailAr = '',
  });

  final SukoonApkSmokeStageV36 stage;
  final SukoonApkSmokeStatusV36 status;
  final String command;
  final int? exitCode;
  final String detailAr;

  SukoonApkSmokeStepV36 copyWith({
    SukoonApkSmokeStatusV36? status,
    int? exitCode,
    String? detailAr,
  }) => SukoonApkSmokeStepV36(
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
class SukoonApkSmokePlanV36 {
  const SukoonApkSmokePlanV36({
    required this.templateId,
    required this.packageName,
    required this.steps,
  });

  factory SukoonApkSmokePlanV36.forProject(SukoonTemplateProjectV36 project) {
    final String pkg = project.spec.dartPackageName;
    final String org = project.spec.packageId.split('.').take(2).join('.');
    SukoonApkSmokeStepV36 step(SukoonApkSmokeStageV36 stage, String command) =>
        SukoonApkSmokeStepV36(
          stage: stage,
          status: SukoonApkSmokeStatusV36.notRun,
          command: command,
        );
    return SukoonApkSmokePlanV36(
      templateId: project.template.id,
      packageName: pkg,
      steps: List<SukoonApkSmokeStepV36>.unmodifiable(<SukoonApkSmokeStepV36>[
        step(
          SukoonApkSmokeStageV36.generate,
          'SukoonTemplatesV36.generate(${project.template.id}) '
          '→ ${project.zipFileName}',
        ),
        step(
          SukoonApkSmokeStageV36.flutterCreate,
          'flutter create --project-name $pkg --org $org '
          '--platforms=android .',
        ),
        step(SukoonApkSmokeStageV36.pubGet, 'flutter pub get'),
        step(SukoonApkSmokeStageV36.analyze, 'flutter analyze'),
        step(SukoonApkSmokeStageV36.test, 'flutter test'),
        step(SukoonApkSmokeStageV36.buildApk, 'flutter build apk --debug'),
      ]),
    );
  }

  final String templateId;
  final String packageName;
  final List<SukoonApkSmokeStepV36> steps;

  String get summaryAr =>
      'خطة دخان APK لقالب $templateId: ${steps.length} خطوات — '
      '${steps.map((SukoonApkSmokeStepV36 s) => s.stage.labelAr).join('، ')}. '
      'الخطة لوحدها مش إثبات؛ النتيجة المسجلة هي الإثبات.';
}

/// A recorded smoke run. [apkBuilt] is true only when the
/// build step itself passed — a blocked or failed build is
/// reported as exactly that, with its failure text.
@immutable
class SukoonApkSmokeResultV36 {
  SukoonApkSmokeResultV36({
    required this.templateId,
    required List<SukoonApkSmokeStepV36> steps,
  }) : steps = List<SukoonApkSmokeStepV36>.unmodifiable(steps);

  /// A plan that has not been run at all.
  factory SukoonApkSmokeResultV36.notRun(SukoonApkSmokePlanV36 plan) =>
      SukoonApkSmokeResultV36(templateId: plan.templateId, steps: plan.steps);

  final String templateId;
  final List<SukoonApkSmokeStepV36> steps;

  SukoonApkSmokeStepV36? stepOf(SukoonApkSmokeStageV36 stage) {
    for (final SukoonApkSmokeStepV36 s in steps) {
      if (s.stage == stage) return s;
    }
    return null;
  }

  int countOf(SukoonApkSmokeStatusV36 status) =>
      steps.where((SukoonApkSmokeStepV36 s) => s.status == status).length;

  /// True only when `flutter build apk` itself passed.
  bool get apkBuilt =>
      stepOf(SukoonApkSmokeStageV36.buildApk)?.status ==
      SukoonApkSmokeStatusV36.passed;

  bool get analyzePassed =>
      stepOf(SukoonApkSmokeStageV36.analyze)?.status ==
      SukoonApkSmokeStatusV36.passed;

  bool get testsPassed =>
      stepOf(SukoonApkSmokeStageV36.test)?.status ==
      SukoonApkSmokeStatusV36.passed;

  String get summaryAr {
    final SukoonApkSmokeStepV36? build = stepOf(
      SukoonApkSmokeStageV36.buildApk,
    );
    if (apkBuilt) {
      return 'دخان APK لقالب $templateId: البناء عدّى وAPK اتبنى فعلًا '
          '(${countOf(SukoonApkSmokeStatusV36.passed)} من '
          '${steps.length} خطوات عدّت).';
    }
    final String buildState = switch (build?.status) {
      SukoonApkSmokeStatusV36.blocked => 'بناء APK اتحجب: ${build!.detailAr}',
      SukoonApkSmokeStatusV36.failed => 'بناء APK وقع: ${build!.detailAr}',
      _ => 'بناء APK لسه ما اشتغلش',
    };
    return 'دخان APK لقالب $templateId: مفيش APK مبني. $buildState '
        '(${countOf(SukoonApkSmokeStatusV36.passed)} عدّت، '
        '${countOf(SukoonApkSmokeStatusV36.failed)} وقعت، '
        '${countOf(SukoonApkSmokeStatusV36.blocked)} اتحجبت، '
        '${countOf(SukoonApkSmokeStatusV36.notRun)} لسه).';
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'templateId': templateId,
    'apkBuilt': apkBuilt,
    'summaryAr': summaryAr,
    'steps': steps.map((SukoonApkSmokeStepV36 s) => s.toJson()).toList(),
  };
}

// 7. Ledger cards --------------------------------------------------------------

/// Template ledger: the three v36 templates with file counts,
/// ZIP sizes and pre-publish scores, under the eighteen-kit
/// map. Solid surface, ledger rows, gold seed micro only,
/// light or dark. Projects are generated by the caller.
class SukoonTemplatesCardV36 extends StatelessWidget {
  const SukoonTemplatesCardV36({
    super.key,
    required this.projects,
    this.dark = false,
    this.onTemplateTap,
  });

  final List<SukoonTemplateProjectV36> projects;
  final bool dark;
  final ValueChanged<SukoonAppTemplateV36>? onTemplateTap;

  @override
  Widget build(BuildContext context) {
    final _CardPaletteV36 palette = _CardPaletteV36.of(dark);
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
                    'قوالب تطبيقات كاملة — v36',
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
              'صحة نفسية وعادات ويوميات: ثلاثة قوالب وسّعوا '
              'خريطة الكيتس من ${SukoonKitMapV36.previousCoverageLabel} '
              'لـ${SukoonKitMapV36.coverageLabel}، كل قالب مشروع '
              'Flutter كامل مثبّت على $sukoonTemplatesV36GitRef، '
              'دومين بحسابات صحيحة واختبارات، أيقونات PNG، '
              'وZIP مضغوط DEFLATE.',
              style: _body(13, FontWeight.w600, palette.muted),
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < projects.length; i++) ...<Widget>[
              if (i > 0) Divider(height: 1, color: palette.hairline),
              _TemplateRowV36(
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

class _TemplateRowV36 extends StatelessWidget {
  const _TemplateRowV36({
    required this.project,
    required this.palette,
    this.onTap,
  });

  final SukoonTemplateProjectV36 project;
  final _CardPaletteV36 palette;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SukoonPrePublishReportV36 report = project.prePublish();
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

/// Kit-map ledger: all eighteen kits with the template that
/// completes each one. The three v36 rows are marked as the
/// new arrivals; nothing is listed as templated that is not.
class SukoonKitMapCardV36 extends StatelessWidget {
  const SukoonKitMapCardV36({super.key, this.dark = false, this.onEntryTap});

  final bool dark;
  final ValueChanged<SukoonKitMapEntryV36>? onEntryTap;

  @override
  Widget build(BuildContext context) {
    final _CardPaletteV36 palette = _CardPaletteV36.of(dark);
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
                    'خريطة الكيتس ${SukoonKitMapV36.coverageLabel}',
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
              SukoonKitMapV36.summaryAr,
              style: _body(13, FontWeight.w600, palette.muted),
            ),
            const SizedBox(height: 12),
            for (
              int i = 0;
              i < SukoonKitMapV36.entries.length;
              i++
            ) ...<Widget>[
              if (i > 0) Divider(height: 1, color: palette.hairline),
              _KitMapRowV36(
                index: i,
                entry: SukoonKitMapV36.entries[i],
                palette: palette,
                onTap: onEntryTap == null
                    ? null
                    : () => onEntryTap!(SukoonKitMapV36.entries[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _KitMapRowV36 extends StatelessWidget {
  const _KitMapRowV36({
    required this.index,
    required this.entry,
    required this.palette,
    this.onTap,
  });

  final int index;
  final SukoonKitMapEntryV36 entry;
  final _CardPaletteV36 palette;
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
                    '${entry.addedInV36 ? ' · جديد في v36' : ''}',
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
