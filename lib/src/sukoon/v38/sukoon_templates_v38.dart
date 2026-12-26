// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v38 — games / podcast / social maps full
/// project templates, the twenty-four-kit map registry,
/// pre-publish check v38, and an APK smoke plan/result model.
///
/// v37 completed the twenty-one-kit map (21/21). v38 adds
/// three play-and-place kits (games, podcast, social maps —
/// see `sukoon_kits_v38.dart`) and ships a complete runnable
/// project template for each in the same release, so
/// [SukoonKitMapV38] stands at 24/24: the twenty-one v37
/// registry rows reused as-is from [SukoonKitMapV37], plus
/// the three new rows declared here. The previous 21/21
/// coverage (and the earlier 18/18, 15/15 and 12/12) is
/// stated in generated metadata beside the new figure, so
/// the history is readable instead of overwritten.
///
///  * [SukoonAppTemplateV38.games] — «سكون ألعاب»: sessions,
///    achievements, categories. Scores are whole points
///    against declared maxima, score and win permille are
///    exact, category shares are largest-remainder basis
///    points summing to exactly 10000, and the honesty note
///    says the figures are not a certified rank.
///  * [SukoonAppTemplateV38.podcast] — «سكون بودكاست»:
///    episodes, queue, storage. Durations and positions are
///    whole seconds, downloads are whole bytes against a
///    declared budget in exact basis points, queue remaining
///    time is re-timed at the declared speed permille, and
///    the honesty note says playback belongs to the host
///    app's audio adapter.
///  * [SukoonAppTemplateV38.socialMaps] — «سكون خرائط
///    اجتماعية»: places, check-ins, privacy. No precise
///    coordinates are stored, sharing is off by default,
///    shared check-ins are blurred to a declared approximate
///    radius, and category shares sum to exactly 10000.
///
/// Each template: `pubspec.yaml` pinning Sukoon to
/// `v38.0.0`, `lib/main.dart` booting through `SukoonApp`,
/// three ledger screens, a pure-Dart domain file, widget +
/// domain tests, an Arabic README, Android/iOS manifest
/// snippets, real PNG icons, and the whole set as
/// deterministic deflate ZIP bytes (v26 recipe + file
/// generator, v27 PNG icon renderer, v28 deflate ZIP writer
/// — the same primitives as v29–v37). None of the three
/// domains matches a v26 glass recipe kit, so each template
/// honestly selects none and ships ledger screens only.
///
/// [SukoonPrePublishCheckV38] layers on the v37 check (which
/// layers on v36/v35/v34/v33/v32/v31/v30/v29/v26) and adds
/// v38 findings: stale v37 refs left in generated files, a
/// games domain with no score permille beside its exact
/// category shares and not-a-certified-rank note, a podcast
/// domain without storage-budget basis points, queue time at
/// speed and the host-adapter note, a social-maps domain
/// without effectively-shared counting, exact shares and
/// the sharing-off-by-default note, and template metadata
/// that does not declare the twenty-four-kit map (24/24).
///
/// [SukoonApkSmokePlanV38] / [SukoonApkSmokeResultV38] model
/// the real-device proof chain with honest per-step status;
/// the model never reports an APK as built unless the build
/// step passed.
///
/// Design: calm solid surfaces, glass functional only, one
/// sage accent + gold seed, Arabic line-height 1.8, no
/// letter-spacing on Arabic, no glow, no gradient text, no
/// emoji icons, no hype copy, no fake metrics. Sample data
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
import '../v37/sukoon_templates_v37.dart';

/// Version stamp for v38 template artifacts.
const String sukoonTemplatesV38Version = '38.0.0';

/// The exact Sukoon git ref generated pubspecs pin.
const String sukoonTemplatesV38GitRef = 'v38.0.0';

// Palette (file-local, mirrors the anti-slop tokens) --------------------------

class _CardPaletteV38 {
  const _CardPaletteV38({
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

  static const _CardPaletteV38 light = _CardPaletteV38(
    ink: Color(0xFF15231A),
    sage: Color(0xFF3E5C48),
    muted: Color(0xFF5A6A5C),
    gold: Color(0xFFC9A86A),
    hairline: Color(0xFFD8D2BE),
    surface: Color(0xFFFBF8EE),
  );

  static const _CardPaletteV38 dark = _CardPaletteV38(
    ink: Color(0xFFEDE8D8),
    sage: Color(0xFF9DB8A4),
    muted: Color(0xFFA8B3A4),
    gold: Color(0xFFC9A86A),
    hairline: Color(0xFF3A453C),
    surface: Color(0xFF1B241D),
  );

  static _CardPaletteV38 of(bool dark) => dark ? _CardPaletteV38.dark : light;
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
/// pure Dart domain file whose arithmetic the generated
/// tests verify.
enum SukoonAppTemplateV38 {
  games(
    id: 'games',
    kitId: 'games',
    labelAr: 'تطبيق ألعاب',
    appNameAr: 'سكون ألعاب',
    appNameEn: 'Sukoon Games',
    packageId: 'com.sukoon.games',
    descriptionAr:
        'ألعاب هادية بالعربي: جلسات مسجلة بنقاط مضبوطة ضد '
        'حدود معلنة، وسلاسل أيام وإنجازات بأهداف واضحة، '
        'وحصص فئات مجموعها مية في المية، من غير ادعاء '
        'تصنيف معتمد.',
    screenLabelsAr: <String>['الجلسات', 'الإنجازات', 'الفئات'],
    screenFiles: <String>[
      'lib/screens/sessions_screen.dart',
      'lib/screens/achievements_screen.dart',
      'lib/screens/categories_screen.dart',
    ],
    screenClasses: <String>[
      'SessionsScreen',
      'AchievementsScreen',
      'CategoriesScreen',
    ],
    domainFile: 'lib/domain/games_domain.dart',
  ),
  podcast(
    id: 'podcast',
    kitId: 'podcast',
    labelAr: 'تطبيق بودكاست',
    appNameAr: 'سكون بودكاست',
    appNameEn: 'Sukoon Podcast',
    packageId: 'com.sukoon.podcast',
    descriptionAr:
        'بودكاست هادئ بالعربي: حلقات بالثانية ومواضع '
        'استماع مسجلة، وطابور تشغيل بسرعة معلنة، وتنزيلات '
        'بالبايت ضد ميزانية تخزين واضحة، والتشغيل نفسه '
        'مسؤولية محول صوت المضيف.',
    screenLabelsAr: <String>['الحلقات', 'الطابور', 'التخزين'],
    screenFiles: <String>[
      'lib/screens/episodes_screen.dart',
      'lib/screens/queue_screen.dart',
      'lib/screens/storage_screen.dart',
    ],
    screenClasses: <String>['EpisodesScreen', 'QueueScreen', 'StorageScreen'],
    domainFile: 'lib/domain/podcast_domain.dart',
  ),
  socialMaps(
    id: 'social-maps',
    kitId: 'social-maps',
    labelAr: 'تطبيق خرائط اجتماعية',
    appNameAr: 'سكون خرائط اجتماعية',
    appNameEn: 'Sukoon Social Maps',
    packageId: 'com.sukoon.socialmaps',
    descriptionAr:
        'خرائط اجتماعية هادية بالعربي: أماكن محفوظة '
        'بمناطق تقريبية وتسجيلات حضور من غير إحداثيات '
        'دقيقة، والمشاركة مقفولة افتراضيًا وتتفتح '
        'باختيارك بنطاق تقريب معلن.',
    screenLabelsAr: <String>['الأماكن', 'الحضور', 'الخصوصية'],
    screenFiles: <String>[
      'lib/screens/places_screen.dart',
      'lib/screens/checkins_screen.dart',
      'lib/screens/privacy_screen.dart',
    ],
    screenClasses: <String>['PlacesScreen', 'CheckInsScreen', 'PrivacyScreen'],
    domainFile: 'lib/domain/social_maps_domain.dart',
  );

  const SukoonAppTemplateV38({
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

  /// The v38 kit this template completes (same id by design).
  final String kitId;
  final String labelAr;
  final String appNameAr;
  final String appNameEn;
  final String packageId;
  final String descriptionAr;

  /// Bottom-switcher labels, screen files, and screen
  /// classes, in switcher order.
  final List<String> screenLabelsAr;
  final List<String> screenFiles;
  final List<String> screenClasses;

  /// Pure-Dart domain file (exact integer math).
  final String domainFile;

  /// No v26 glass recipe kit honestly matches games,
  /// podcast, or social maps, so these templates select
  /// none and ship ledger screens only — no kit under a
  /// false name.
  SukoonProjectKit? get kit => null;

  /// Whether the recipe enables the media-session bundle.
  /// Podcast playback belongs to the host adapter, so the
  /// template does not claim a media session it cannot run.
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

  static SukoonAppTemplateV38? byId(String id) {
    for (final SukoonAppTemplateV38 t in values) {
      if (t.id == id) return t;
    }
    return null;
  }
}

// 2. The twenty-four-kit map --------------------------------------------------

/// One row of the kit map: an interactive kit, the release
/// that shipped it, and the full project template that
/// completes it (id + the release that shipped the template).
@immutable
class SukoonKitMapEntryV38 {
  const SukoonKitMapEntryV38({
    required this.kitId,
    required this.labelAr,
    required this.kitVersion,
    required this.templateId,
    required this.templateVersion,
  });

  /// Stable kit id (`health`, `finance`, `games`, …).
  final String kitId;
  final String labelAr;

  /// Release that shipped the interactive kit (`30.0.0` …).
  final String kitVersion;

  /// Template id in its catalogue, or null while a kit has
  /// no full project template yet. In v38 no entry is null.
  final String? templateId;

  /// Release that shipped the template, or null with
  /// [templateId].
  final String? templateVersion;

  bool get hasTemplate => templateId != null;

  /// True when this kit and its template both arrived in v38.
  bool get addedInV38 => kitVersion == sukoonTemplatesV38Version;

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
      other is SukoonKitMapEntryV38 &&
      other.kitId == kitId &&
      other.kitVersion == kitVersion &&
      other.templateId == templateId &&
      other.templateVersion == templateVersion;

  @override
  int get hashCode =>
      Object.hash(kitId, kitVersion, templateId, templateVersion);
}

/// The registry of all twenty-four interactive kits and
/// their full project templates. The first twenty-one rows
/// are the v37 registry reused exactly
/// ([SukoonKitMapV37.entries] — the map v37 completed at
/// 21/21); the last three are the v38 play-and-place kits,
/// each with its template in this release. Coverage is
/// stated as counts and exact permille, never as a rounded
/// compliment.
abstract final class SukoonKitMapV38 {
  /// All twenty-four kits in kit-release order (v30, v31,
  /// v32, v33, v35, v36, v37, then the v38 three), each
  /// templated.
  static final List<SukoonKitMapEntryV38> entries =
      List<SukoonKitMapEntryV38>.unmodifiable(<SukoonKitMapEntryV38>[
        for (final SukoonKitMapEntryV37 e in SukoonKitMapV37.entries)
          SukoonKitMapEntryV38(
            kitId: e.kitId,
            labelAr: e.labelAr,
            kitVersion: e.kitVersion,
            templateId: e.templateId,
            templateVersion: e.templateVersion,
          ),
        const SukoonKitMapEntryV38(
          kitId: 'games',
          labelAr: 'الألعاب',
          kitVersion: sukoonTemplatesV38Version,
          templateId: 'games',
          templateVersion: sukoonTemplatesV38Version,
        ),
        const SukoonKitMapEntryV38(
          kitId: 'podcast',
          labelAr: 'البودكاست',
          kitVersion: sukoonTemplatesV38Version,
          templateId: 'podcast',
          templateVersion: sukoonTemplatesV38Version,
        ),
        const SukoonKitMapEntryV38(
          kitId: 'social-maps',
          labelAr: 'خرائط اجتماعية',
          kitVersion: sukoonTemplatesV38Version,
          templateId: 'social-maps',
          templateVersion: sukoonTemplatesV38Version,
        ),
      ]);

  static int get totalKits => entries.length;

  static int get templatedKits =>
      entries.where((SukoonKitMapEntryV38 e) => e.hasTemplate).length;

  static List<SukoonKitMapEntryV38> get missingTemplates => entries
      .where((SukoonKitMapEntryV38 e) => !e.hasTemplate)
      .toList(growable: false);

  /// True only when all twenty-four kits have a full template.
  static bool get isComplete => totalKits == 24 && templatedKits == totalKits;

  /// Coverage in exact permille: 24 of 24 is 1000, stated
  /// plainly; a partial map would floor, never round up.
  static int get coveragePermille =>
      totalKits <= 0 ? 0 : templatedKits * 1000 ~/ totalKits;

  /// `24/24` — the form generated metadata declares.
  static String get coverageLabel => '$templatedKits/$totalKits';

  /// The coverage before v38, from the v37 registry itself:
  /// `21/21`. Generated metadata declares every figure.
  static String get previousCoverageLabel => SukoonKitMapV37.coverageLabel;

  /// The coverage before that, from the v37 registry's own
  /// history: `18/18`, also declared in generated metadata.
  static String get earlierCoverageLabel =>
      SukoonKitMapV37.previousCoverageLabel;

  /// The fifteen-kit map, `15/15`, kept in metadata so the
  /// inherited pre-publish layers still find it declared.
  static String get midCoverageLabel => SukoonKitMapV37.earlierCoverageLabel;

  /// The first completed map, `12/12`, kept in metadata for
  /// the same reason.
  static String get earliestCoverageLabel =>
      SukoonKitMapV37.earliestCoverageLabel;

  static SukoonKitMapEntryV38? byKitId(String kitId) {
    for (final SukoonKitMapEntryV38 e in entries) {
      if (e.kitId == kitId) return e;
    }
    return null;
  }

  static String get summaryAr => isComplete
      ? 'خريطة الكيتس كاملة: $coverageLabel — الأربعة وعشرين كيت '
            'كل واحد له قالب مشروع كامل، والألعاب والبودكاست '
            'والخرائط الاجتماعية وصلوا في v38 بعد ما كانت '
            'الخريطة $previousCoverageLabel.'
      : 'خريطة الكيتس $coverageLabel: لسه '
            '${missingTemplates.map((SukoonKitMapEntryV38 e) => e.labelAr).join('، ')} '
            'من غير قالب كامل.';

  static Map<String, Object?> toJson() => <String, Object?>{
    'mapVersion': sukoonTemplatesV38Version,
    'totalKits': totalKits,
    'templatedKits': templatedKits,
    'coverage': coverageLabel,
    'previousCoverage': previousCoverageLabel,
    'earlierCoverage': earlierCoverageLabel,
    'midCoverage': midCoverageLabel,
    'earliestCoverage': earliestCoverageLabel,
    'coveragePermille': coveragePermille,
    'isComplete': isComplete,
    'entries': entries.map((SukoonKitMapEntryV38 e) => e.toJson()).toList(),
  };
}

// 3. Generated template project -----------------------------------------------

/// One generated v38 template: text files, real PNG icons,
/// and the deflate ZIP of the whole set under a root folder.
@immutable
class SukoonTemplateProjectV38 {
  SukoonTemplateProjectV38({
    required this.template,
    required this.spec,
    required Map<String, String> textFiles,
    required Map<String, Uint8List> iconPngs,
    required this.zipResult,
  }) : textFiles = Map<String, String>.unmodifiable(textFiles),
       iconPngs = Map<String, Uint8List>.unmodifiable(iconPngs);

  final SukoonAppTemplateV38 template;
  final SukoonProjectRecipeSpec spec;

  /// Path → text, in apply order (pubspec → code → domain →
  /// screens → tests → platform snippets → spec → docs).
  final Map<String, String> textFiles;

  /// Path → PNG bytes (Android mipmaps + 512 store icon).
  final Map<String, Uint8List> iconPngs;

  /// The whole project packed by the v28 deflate ZIP writer.
  final SukoonDeflateZipResult zipResult;

  Uint8List get zipBytes => zipResult.zipBytes;
  String get zipFileName => '${spec.dartPackageName}-sukoon-v38.zip';
  int get fileCount => textFiles.length + iconPngs.length;

  int get totalTextBytes => textFiles.values.fold<int>(
    0,
    (int sum, String t) => sum + utf8.encode(t).length,
  );

  String get summaryAr =>
      'قالب ${template.labelAr} «${spec.appNameAr}»: $fileCount ملف '
      '(${textFiles.length} نصي و${iconPngs.length} أيقونة PNG)، '
      'ثلاث شاشات دفترية وملف دومين ${template.domainFile}، '
      'وسكون مثبّتة على $sukoonTemplatesV38GitRef، وخريطة '
      'الكيتس ${SukoonKitMapV38.coverageLabel}. '
      '${zipResult.summaryAr}.';

  /// Runs the v38 pre-publish check over this exact file set.
  SukoonPrePublishReportV38 prePublish() =>
      SukoonPrePublishCheckV38.checkTemplate(this);

  /// The APK smoke plan for this project (commands only;
  /// running them is the caller's step, recorded in a result).
  SukoonApkSmokePlanV38 get smokePlan => SukoonApkSmokePlanV38.forProject(this);
}

/// Generates [SukoonTemplateProjectV38]s. Deterministic and
/// side-effect free, exactly like the v29–v37 generators:
/// writing files, `flutter create`, and compiling are the
/// caller's steps.
class SukoonTemplatesV38 {
  const SukoonTemplatesV38._();

  static SukoonTemplateProjectV38 generateGames({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV38.games, spec: spec);

  static SukoonTemplateProjectV38 generatePodcast({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV38.podcast, spec: spec);

  static SukoonTemplateProjectV38 generateSocialMaps({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV38.socialMaps, spec: spec);

  static List<SukoonTemplateProjectV38> generateAll() =>
      <SukoonTemplateProjectV38>[
        for (final SukoonAppTemplateV38 t in SukoonAppTemplateV38.values)
          generate(t),
      ];

  static SukoonTemplateProjectV38 generate(
    SukoonAppTemplateV38 template, {
    SukoonProjectRecipeSpec? spec,
  }) {
    final SukoonProjectRecipeSpec effective = spec ?? template.recipe;
    effective.validate();

    // Base file set from the v26 generator, re-pinned to
    // v38.0.0 the same way v29–v37 re-pinned to their refs.
    // main.dart, the widget test and the README are replaced
    // below; domain, screens and the domain test are added.
    final SukoonGeneratedProject base =
        SukoonFlutterProjectGenerator.generateFrom(effective);
    final Map<String, String> files = <String, String>{
      for (final MapEntry<String, String> e in base.files.entries)
        e.key: e.value
            .replaceAll('v26.0.0', sukoonTemplatesV38GitRef)
            .replaceAll('26.0.0', sukoonTemplatesV38Version),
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
        '${const JsonEncoder.withIndent('  ').convert(<String, Object?>{'template': template.id, 'kitId': template.kitId, 'labelAr': template.labelAr, 'sukoonVersion': sukoonTemplatesV38Version, 'sukoonGitRef': sukoonTemplatesV38GitRef, 'domainFile': template.domainFile, 'screens': template.screenFiles, 'appNameAr': effective.appNameAr, 'packageId': effective.packageId, 'kitMapCoverage': SukoonKitMapV38.coverageLabel, 'previousKitMapCoverage': SukoonKitMapV38.previousCoverageLabel, 'earlierKitMapCoverage': SukoonKitMapV38.earlierCoverageLabel, 'midKitMapCoverage': SukoonKitMapV38.midCoverageLabel, 'earliestKitMapCoverage': SukoonKitMapV38.earliestCoverageLabel})}\n';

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
    return SukoonTemplateProjectV38(
      template: template,
      spec: effective,
      textFiles: files,
      iconPngs: icons,
      zipResult: zip,
    );
  }

  static String _fill(
    String source,
    SukoonAppTemplateV38 template,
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
    SukoonAppTemplateV38 template,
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
// __APP_AR__ — تطبيق مولّد من قالب سكون UI v38.0.0.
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

const Map<SukoonAppTemplateV38, String> _domainTemplates =
    <SukoonAppTemplateV38, String>{
      SukoonAppTemplateV38.games: _gamesDomainTemplate,
      SukoonAppTemplateV38.podcast: _podcastDomainTemplate,
      SukoonAppTemplateV38.socialMaps: _socialMapsDomainTemplate,
    };

const String _gamesDomainTemplate = r'''
// دومين الألعاب: جلسات مسجلة بنقاط كاملة ضد حدود معلنة،
// ونقاط وفوز بالألف المضبوط، وحصص فئات بأكبر باقي مجموعها
// 10000، وسلاسل أيام وإنجازات بأهداف معلنة. حسابات نقية
// بأعداد صحيحة من غير أي ويدجت. البيانات تجريبية
// (GamesSample) لحد ما تربط جلساتك الحقيقية.

/// تنبيه الصدق: الأرقام دي من جلسات مسجلة بس، مش تصنيف
/// معتمد ومش لوحة صدارة ومش حكم على لعب عادل.
const String gamesHonestyAr =
    'تنبيه صريح: النقاط والمستوى والسلاسل دي محسوبة من '
    'جلساتك المسجلة في الدفتر ده بس، مش تصنيف معتمد ومش '
    'لوحة صدارة ومش حكم على لعب عادل.';

/// نقاط كل مستوى: المستوى بيزيد كل 2500 نقطة مسجلة.
const int gamesPointsPerLevel = 2500;

class GameSessionRecord {
  const GameSessionRecord({
    required this.id,
    required this.labelAr,
    required this.category,
    required this.score,
    required this.maxScore,
    required this.minutes,
    required this.daysAgo,
    required this.won,
  });

  final String id;
  final String labelAr;

  /// puzzle / strategy / arcade / words / other
  final String category;
  final int score;
  final int maxScore;
  final int minutes;
  final int daysAgo;
  final bool won;
}

class AchievementRecord {
  const AchievementRecord({
    required this.id,
    required this.labelAr,
    required this.target,
    required this.progress,
  });

  final String id;
  final String labelAr;
  final int target;
  final int progress;

  bool get unlocked => progress >= target;
}

abstract final class GamesMath {
  static const List<String> categories = <String>[
    'puzzle',
    'strategy',
    'arcade',
    'words',
    'other',
  ];

  /// بالألف المضبوط: أرضية، وصفر لو المقام مش موجب.
  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  /// حصص نقاط أساس بأكبر باقي، مجموعها 10000 بالضبط.
  static List<int> basisPointShares(List<int> weights) {
    final int total = weights.fold<int>(0, (int s, int w) => s + w);
    if (total <= 0) return List<int>.filled(weights.length, 0);
    final List<int> base = <int>[
      for (final int w in weights) w * 10000 ~/ total,
    ];
    int remainder = 10000 - base.fold<int>(0, (int s, int v) => s + v);
    final List<int> order = List<int>.generate(weights.length, (int i) => i)
      ..sort((int a, int b) {
        final int ra = weights[a] * 10000 - base[a] * total;
        final int rb = weights[b] * 10000 - base[b] * total;
        final int c = rb.compareTo(ra);
        return c != 0 ? c : a.compareTo(b);
      });
    for (final int i in order) {
      if (remainder <= 0) break;
      base[i]++;
      remainder--;
    }
    return base;
  }

  static int totalScore(List<GameSessionRecord> sessions) =>
      sessions.fold<int>(0, (int s, GameSessionRecord e) => s + e.score);

  static int totalMaxScore(List<GameSessionRecord> sessions) =>
      sessions.fold<int>(0, (int s, GameSessionRecord e) => s + e.maxScore);

  /// النقاط المسجلة على الحدود المعلنة، بالألف المضبوط.
  static int scorePermille(List<GameSessionRecord> sessions) =>
      permille(totalScore(sessions), totalMaxScore(sessions));

  static int winCount(List<GameSessionRecord> sessions) =>
      sessions.where((GameSessionRecord s) => s.won).length;

  static int winPermille(List<GameSessionRecord> sessions) =>
      permille(winCount(sessions), sessions.length);

  static int totalMinutes(List<GameSessionRecord> sessions) =>
      sessions.fold<int>(0, (int s, GameSessionRecord e) => s + e.minutes);

  static int level(List<GameSessionRecord> sessions) =>
      totalScore(sessions) ~/ gamesPointsPerLevel + 1;

  static int pointsToNextLevel(List<GameSessionRecord> sessions) =>
      gamesPointsPerLevel - totalScore(sessions) % gamesPointsPerLevel;

  /// سلسلة الأيام المتتالية لحد النهارده من أيام مسجلة.
  static int currentStreak(List<GameSessionRecord> sessions) {
    final Set<int> days = <int>{
      for (final GameSessionRecord s in sessions) s.daysAgo,
    };
    int streak = 0;
    while (days.contains(streak)) {
      streak++;
    }
    return streak;
  }

  static int categoryScore(
    List<GameSessionRecord> sessions,
    String category,
  ) => sessions
      .where((GameSessionRecord s) => s.category == category)
      .fold<int>(0, (int s, GameSessionRecord e) => s + e.score);

  /// حصص نقاط الفئات، مجموعها 10000. الترتيب ترتيب الفئات.
  static List<int> categoryShareBasisPoints(
    List<GameSessionRecord> sessions,
  ) => basisPointShares(<int>[
    for (final String c in categories) categoryScore(sessions, c),
  ]);

  static int unlockedCount(List<AchievementRecord> achievements) =>
      achievements.where((AchievementRecord a) => a.unlocked).length;

  static int achievementPermille(List<AchievementRecord> achievements) =>
      permille(unlockedCount(achievements), achievements.length);

  /// تقدم الإنجازات الكلي: كل إنجاز بيتحسب لحد هدفه بس.
  static int achievementProgressPermille(
    List<AchievementRecord> achievements,
  ) {
    int counted = 0;
    int targets = 0;
    for (final AchievementRecord a in achievements) {
      counted += a.progress < a.target ? a.progress : a.target;
      targets += a.target;
    }
    return permille(counted, targets);
  }

  static String formatPermille(int permille) {
    final int whole = permille ~/ 10;
    final int rest = permille % 10;
    return rest == 0 ? '$whole٪' : '$whole.$rest٪';
  }
}

/// بيانات تجريبية معلنة: 8 جلسات بمجموع 9630 نقطة من
/// 11600، و6 فوز، وسلسلة 6 أيام، و3 إنجازات من 6.
abstract final class GamesSample {
  static const List<GameSessionRecord> sessions = <GameSessionRecord>[
    GameSessionRecord(
      id: 'g1',
      labelAr: 'ألغاز الصبح: شبكة النيل',
      category: 'puzzle',
      score: 1840,
      maxScore: 2000,
      minutes: 24,
      daysAgo: 0,
      won: true,
    ),
    GameSessionRecord(
      id: 'g2',
      labelAr: 'استراتيجية: ميناء هادئ',
      category: 'strategy',
      score: 920,
      maxScore: 1200,
      minutes: 38,
      daysAgo: 0,
      won: true,
    ),
    GameSessionRecord(
      id: 'g3',
      labelAr: 'أركيد: سباق الحارة',
      category: 'arcade',
      score: 1450,
      maxScore: 1800,
      minutes: 16,
      daysAgo: 1,
      won: false,
    ),
    GameSessionRecord(
      id: 'g4',
      labelAr: 'كلمات: حرف اليوم',
      category: 'words',
      score: 760,
      maxScore: 800,
      minutes: 12,
      daysAgo: 1,
      won: true,
    ),
    GameSessionRecord(
      id: 'g5',
      labelAr: 'ألغاز: برج الحروف',
      category: 'puzzle',
      score: 1710,
      maxScore: 2000,
      minutes: 22,
      daysAgo: 2,
      won: true,
    ),
    GameSessionRecord(
      id: 'g6',
      labelAr: 'استراتيجية: حصار السوق',
      category: 'strategy',
      score: 640,
      maxScore: 1200,
      minutes: 30,
      daysAgo: 3,
      won: false,
    ),
    GameSessionRecord(
      id: 'g7',
      labelAr: 'أركيد: قفزة السطح',
      category: 'arcade',
      score: 1620,
      maxScore: 1800,
      minutes: 18,
      daysAgo: 4,
      won: true,
    ),
    GameSessionRecord(
      id: 'g8',
      labelAr: 'كلمات: سلسلة المعاني',
      category: 'words',
      score: 690,
      maxScore: 800,
      minutes: 11,
      daysAgo: 5,
      won: true,
    ),
  ];

  static const List<AchievementRecord> achievements = <AchievementRecord>[
    AchievementRecord(id: 'a1', labelAr: 'أول عشر جلسات', target: 10, progress: 10),
    AchievementRecord(id: 'a2', labelAr: 'خمسين فوز', target: 50, progress: 37),
    AchievementRecord(id: 'a3', labelAr: 'مية لغز محلول', target: 100, progress: 100),
    AchievementRecord(id: 'a4', labelAr: 'خمسة وعشرين يوم لعب', target: 25, progress: 18),
    AchievementRecord(id: 'a5', labelAr: 'خمس جلسات كلمات', target: 5, progress: 5),
    AchievementRecord(id: 'a6', labelAr: 'ميتين جلسة مسجلة', target: 200, progress: 143),
  ];
}
''';

const String _podcastDomainTemplate = r'''
// دومين البودكاست: حلقات بثواني كاملة ومواضع مسجلة،
// وتنزيلات ببايتات كاملة ضد ميزانية تخزين معلنة بنقاط
// أساس مضبوطة، وطابور تشغيل وقته المتبقي بيتعاد توقيته
// بسرعة معلنة بالألف وبقسمة سقف. حسابات نقية بأعداد
// صحيحة من غير أي ويدجت. البيانات تجريبية
// (PodcastSample) لحد ما تربط حلقاتك الحقيقية.

/// تنبيه الصدق: الدفتر بيسجل المواضع والتنزيلات بس، مش
/// بيشغّل صوت ومش بينزّل حلقات ومش بيبث حاجة؛ التشغيل
/// والتنزيل مسؤولية محول الصوت في تطبيق المضيف.
const String podcastHonestyAr =
    'تنبيه صريح: الدفتر ده بيسجل مواضع الاستماع وأحجام '
    'التنزيلات وطابور التشغيل بس، مش بيشغّل صوت ومش '
    'بينزّل حلقات ومش بيبث حاجة. التشغيل والتنزيل والبث '
    'مسؤولية محول الصوت في تطبيق المضيف.';

class EpisodeRecord {
  const EpisodeRecord({
    required this.id,
    required this.showAr,
    required this.titleAr,
    required this.durationSeconds,
    this.positionSeconds = 0,
    this.downloadedBytes = 0,
  });

  final String id;
  final String showAr;
  final String titleAr;
  final int durationSeconds;
  final int positionSeconds;

  /// بايتات كاملة على الجهاز؛ صفر يعني مش متنزلة.
  final int downloadedBytes;

  bool get downloaded => downloadedBytes > 0;
  bool get finished => positionSeconds >= durationSeconds;
  int get remainingSeconds => durationSeconds - positionSeconds;
}

abstract final class PodcastMath {
  /// بالألف المضبوط: أرضية، وصفر لو المقام مش موجب.
  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  /// قسمة سقف لأعداد غير سالبة: الوقت ما يتقللش بالتقريب.
  static int ceilDiv(int a, int b) => (a + b - 1) ~/ b;

  static int totalDurationSeconds(List<EpisodeRecord> episodes) =>
      episodes.fold<int>(0, (int s, EpisodeRecord e) => s + e.durationSeconds);

  static int listenedSeconds(List<EpisodeRecord> episodes) =>
      episodes.fold<int>(0, (int s, EpisodeRecord e) => s + e.positionSeconds);

  static int listenedPermille(List<EpisodeRecord> episodes) =>
      permille(listenedSeconds(episodes), totalDurationSeconds(episodes));

  static int finishedCount(List<EpisodeRecord> episodes) =>
      episodes.where((EpisodeRecord e) => e.finished).length;

  static int downloadedBytesTotal(List<EpisodeRecord> episodes) =>
      episodes.fold<int>(0, (int s, EpisodeRecord e) => s + e.downloadedBytes);

  /// التنزيلات على ميزانية التخزين، نقاط أساس مضبوطة.
  static int storageBudgetBasisPoints(
    List<EpisodeRecord> episodes,
    int storageBudgetBytes,
  ) => storageBudgetBytes <= 0
      ? 0
      : downloadedBytesTotal(episodes) * 10000 ~/ storageBudgetBytes;

  static int remainingBudgetBytes(
    List<EpisodeRecord> episodes,
    int storageBudgetBytes,
  ) => storageBudgetBytes - downloadedBytesTotal(episodes);

  static List<EpisodeRecord> queueEpisodes(
    List<EpisodeRecord> episodes,
    List<String> queueIds,
  ) => <EpisodeRecord>[
    for (final String id in queueIds)
      episodes.firstWhere((EpisodeRecord e) => e.id == id),
  ];

  static int queueRemainingSeconds(
    List<EpisodeRecord> episodes,
    List<String> queueIds,
  ) => queueEpisodes(
    episodes,
    queueIds,
  ).fold<int>(0, (int s, EpisodeRecord e) => s + e.remainingSeconds);

  /// وقت الطابور المتبقي بسرعة معلنة بالألف: سقف مضبوط،
  /// فالوقت المعلن عمره ما يقل عن الحقيقي.
  static int queueRemainingAtSpeedSeconds(
    List<EpisodeRecord> episodes,
    List<String> queueIds,
    int speedPermille,
  ) => ceilDiv(
    queueRemainingSeconds(episodes, queueIds) * 1000,
    speedPermille,
  );

  static String formatSeconds(int seconds) {
    final int minutes = seconds ~/ 60;
    final int rest = seconds % 60;
    return rest == 0 ? '$minutes د' : '$minutes د $rest ث';
  }

  static String formatPermille(int permille) {
    final int whole = permille ~/ 10;
    final int rest = permille % 10;
    return rest == 0 ? '$whole٪' : '$whole.$rest٪';
  }
}

/// بيانات تجريبية معلنة: 6 حلقات مجموعها 18360 ثانية،
// اتسمع 11730، وتنزيلات 219840000 بايت من ميزانية
/// 500000000، وطابور 3 حلقات بسرعة 1500 بالألف.
abstract final class PodcastSample {
  static const List<EpisodeRecord> episodes = <EpisodeRecord>[
    EpisodeRecord(
      id: 'p1',
      showAr: 'حكايات النيل',
      titleAr: 'المركب اللي ما وصلتش',
      durationSeconds: 2820,
      positionSeconds: 2820,
      downloadedBytes: 45120000,
    ),
    EpisodeRecord(
      id: 'p2',
      showAr: 'حكايات النيل',
      titleAr: 'سوق الجمعة القديم',
      durationSeconds: 3540,
      positionSeconds: 1230,
      downloadedBytes: 56640000,
    ),
    EpisodeRecord(
      id: 'p3',
      showAr: 'علم على الهادي',
      titleAr: 'ليه القمر بيبان أكبر؟',
      durationSeconds: 1980,
    ),
    EpisodeRecord(
      id: 'p4',
      showAr: 'علم على الهادي',
      titleAr: 'خرائط النجوم عند القدماء',
      durationSeconds: 4260,
      positionSeconds: 3900,
      downloadedBytes: 68160000,
    ),
    EpisodeRecord(
      id: 'p5',
      showAr: 'مطبخ الحكاية',
      titleAr: 'الخبز البلدي من الأول',
      durationSeconds: 2640,
      positionSeconds: 660,
    ),
    EpisodeRecord(
      id: 'p6',
      showAr: 'مطبخ الحكاية',
      titleAr: 'قهوة على الرمل',
      durationSeconds: 3120,
      positionSeconds: 3120,
      downloadedBytes: 49920000,
    ),
  ];

  static const List<String> queueIds = <String>['p2', 'p4', 'p5'];
  static const int speedPermille = 1500;
  static const int storageBudgetBytes = 500000000;
}
''';

const String _socialMapsDomainTemplate = r'''
// دومين الخرائط الاجتماعية: أماكن بمناطق تقريبية من غير
// إحداثيات دقيقة أصلًا، وتسجيلات حضور بنية ظهور معلنة،
// والمشاركة مقفولة افتراضيًا فالمشترك فعليًا صفر لحد ما
// المستخدم يفعّلها بنفسه، وحصص فئات بأكبر باقي مجموعها
// 10000. حسابات نقية بأعداد صحيحة من غير أي ويدجت.
// البيانات تجريبية (SocialMapsSample) لحد ما تربط
// أماكنك الحقيقية.

/// تنبيه الخصوصية: مفيش إحداثيات دقيقة بتتخزن،
/// والمشاركة مقفولة افتراضيًا، وأي مشاركة تقريبية في
/// نطاق معلن مش نقطة مضبوطة.
const String socialMapsPrivacyAr =
    'تنبيه خصوصية صريح: الدفتر ده مش بيخزن إحداثيات دقيقة '
    'أصلًا، والمكان اسم ومنطقة تقريبية بس. المشاركة مقفولة '
    'افتراضيًا، ولو فعّلتها بنفسك فتسجيل الحضور بيظهر '
    'تقريبي في نطاق معلن مش نقطة مضبوطة.';

class PlaceRecord {
  const PlaceRecord({
    required this.id,
    required this.nameAr,
    required this.areaAr,
    required this.category,
    this.saved = false,
    this.visits = 0,
  });

  final String id;
  final String nameAr;

  /// منطقة تقريبية بس، مش عنوان مضبوط ولا إحداثيات.
  final String areaAr;

  /// cafe / park / market / culture / other
  final String category;
  final bool saved;
  final int visits;
}

class CheckInRecord {
  const CheckInRecord({
    required this.id,
    required this.placeId,
    required this.daysAgo,
    this.visibility = 'private',
  });

  final String id;
  final String placeId;
  final int daysAgo;

  /// private / friends / public — نية ظهور، مش أثر فعلي.
  final String visibility;

  bool get intendedShared => visibility != 'private';
}

abstract final class SocialMapsMath {
  static const List<String> categories = <String>[
    'cafe',
    'park',
    'market',
    'culture',
    'other',
  ];

  /// بالألف المضبوط: أرضية، وصفر لو المقام مش موجب.
  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  /// حصص نقاط أساس بأكبر باقي، مجموعها 10000 بالضبط.
  static List<int> basisPointShares(List<int> weights) {
    final int total = weights.fold<int>(0, (int s, int w) => s + w);
    if (total <= 0) return List<int>.filled(weights.length, 0);
    final List<int> base = <int>[
      for (final int w in weights) w * 10000 ~/ total,
    ];
    int remainder = 10000 - base.fold<int>(0, (int s, int v) => s + v);
    final List<int> order = List<int>.generate(weights.length, (int i) => i)
      ..sort((int a, int b) {
        final int ra = weights[a] * 10000 - base[a] * total;
        final int rb = weights[b] * 10000 - base[b] * total;
        final int c = rb.compareTo(ra);
        return c != 0 ? c : a.compareTo(b);
      });
    for (final int i in order) {
      if (remainder <= 0) break;
      base[i]++;
      remainder--;
    }
    return base;
  }

  static int savedCount(List<PlaceRecord> places) =>
      places.where((PlaceRecord p) => p.saved).length;

  static int totalVisits(List<PlaceRecord> places) =>
      places.fold<int>(0, (int s, PlaceRecord p) => s + p.visits);

  static int intendedSharedCount(List<CheckInRecord> checkIns) =>
      checkIns.where((CheckInRecord c) => c.intendedShared).length;

  /// المشترك فعليًا: صفر بالضبط والمشاركة مقفولة، مهما
  /// كانت نية الظهور المسجلة.
  static int effectivelySharedCount(
    List<CheckInRecord> checkIns,
    bool sharingEnabled,
  ) => sharingEnabled ? intendedSharedCount(checkIns) : 0;

  static int effectivelyPrivatePermille(
    List<CheckInRecord> checkIns,
    bool sharingEnabled,
  ) => permille(
    checkIns.length - effectivelySharedCount(checkIns, sharingEnabled),
    checkIns.length,
  );

  static int recentCheckInCount(List<CheckInRecord> checkIns) =>
      checkIns.where((CheckInRecord c) => c.daysAgo <= 6).length;

  static int categoryCheckInCount(
    List<PlaceRecord> places,
    List<CheckInRecord> checkIns,
    String category,
  ) {
    final Set<String> ids = <String>{
      for (final PlaceRecord p in places)
        if (p.category == category) p.id,
    };
    return checkIns.where((CheckInRecord c) => ids.contains(c.placeId)).length;
  }

  /// حصص فئات التسجيلات، مجموعها 10000. ترتيب الفئات ثابت.
  static List<int> categoryShareBasisPoints(
    List<PlaceRecord> places,
    List<CheckInRecord> checkIns,
  ) => basisPointShares(<int>[
    for (final String c in categories)
      categoryCheckInCount(places, checkIns, c),
  ]);

  static String formatPermille(int permille) {
    final int whole = permille ~/ 10;
    final int rest = permille % 10;
    return rest == 0 ? '$whole٪' : '$whole.$rest٪';
  }
}

/// بيانات تجريبية معلنة: 6 أماكن و21 زيارة و8 تسجيلات
/// حضور، والمشاركة مقفولة فالمشترك فعليًا صفر، ونطاق
/// تقريب 500 متر.
abstract final class SocialMapsSample {
  static const List<PlaceRecord> places = <PlaceRecord>[
    PlaceRecord(
      id: 'm1',
      nameAr: 'قهوة الحارة القديمة',
      areaAr: 'وسط البلد',
      category: 'cafe',
      saved: true,
      visits: 6,
    ),
    PlaceRecord(
      id: 'm2',
      nameAr: 'حديقة النيل الهادية',
      areaAr: 'الكورنيش',
      category: 'park',
      saved: true,
      visits: 4,
    ),
    PlaceRecord(
      id: 'm3',
      nameAr: 'سوق الحرفيين',
      areaAr: 'الحي القديم',
      category: 'market',
      visits: 3,
    ),
    PlaceRecord(
      id: 'm4',
      nameAr: 'مكتبة الحي العامة',
      areaAr: 'شارع الجامعة',
      category: 'culture',
      saved: true,
      visits: 2,
    ),
    PlaceRecord(
      id: 'm5',
      nameAr: 'قهوة السطح',
      areaAr: 'حي الجامعة',
      category: 'cafe',
      saved: true,
      visits: 5,
    ),
    PlaceRecord(
      id: 'm6',
      nameAr: 'ورشة الخزف',
      areaAr: 'منطقة الحرف',
      category: 'other',
      visits: 1,
    ),
  ];

  static const List<CheckInRecord> checkIns = <CheckInRecord>[
    CheckInRecord(id: 'c1', placeId: 'm1', daysAgo: 0),
    CheckInRecord(id: 'c2', placeId: 'm5', daysAgo: 0),
    CheckInRecord(id: 'c3', placeId: 'm2', daysAgo: 1, visibility: 'friends'),
    CheckInRecord(id: 'c4', placeId: 'm1', daysAgo: 2),
    CheckInRecord(id: 'c5', placeId: 'm3', daysAgo: 3),
    CheckInRecord(id: 'c6', placeId: 'm4', daysAgo: 6, visibility: 'friends'),
    CheckInRecord(id: 'c7', placeId: 'm5', daysAgo: 8),
    CheckInRecord(id: 'c8', placeId: 'm6', daysAgo: 12),
  ];

  /// المشاركة مقفولة افتراضيًا؛ تفعيلها خطوة المستخدم.
  static const bool sharingEnabled = false;
  static const int approximateRadiusMeters = 500;
}
''';

const Map<SukoonAppTemplateV38, List<String>> _screenTemplates =
    <SukoonAppTemplateV38, List<String>>{
      SukoonAppTemplateV38.games: <String>[
        _sessionsScreenTemplate,
        _achievementsScreenTemplate,
        _categoriesScreenTemplate,
      ],
      SukoonAppTemplateV38.podcast: <String>[
        _episodesScreenTemplate,
        _queueScreenTemplate,
        _storageScreenTemplate,
      ],
      SukoonAppTemplateV38.socialMaps: <String>[
        _placesScreenTemplate,
        _checkInsScreenTemplate,
        _privacyScreenTemplate,
      ],
    };

const String _sessionsScreenTemplate = r'''
// جلسات الألعاب: النقاط المسجلة ضد حدودها المعلنة
// والمستوى والسلسلة في دفتر واحد. البيانات تجريبية
// (GamesSample) لحد ما تربط جلساتك الحقيقية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/games_domain.dart';

class SessionsScreen extends StatelessWidget {
  const SessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<GameSessionRecord> sessions = GamesSample.sessions;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الجلسات',
              title: '${GamesMath.totalScore(sessions)} نقطة في '
                  '${sessions.length} جلسات',
              lede: 'نقاط ${GamesMath.formatPermille(GamesMath.scorePermille(sessions))} '
                  'من الحدود المعلنة، وفوز '
                  '${GamesMath.formatPermille(GamesMath.winPermille(sessions))}، '
                  'والمستوى ${GamesMath.level(sessions)} وفاضل '
                  '${GamesMath.pointsToNextLevel(sessions)} نقطة للجاي. '
                  'بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < sessions.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: sessions[i].labelAr,
                value: '${sessions[i].score} من ${sessions[i].maxScore}',
                note: '${sessions[i].minutes} دقيقة · '
                    '${sessions[i].won ? 'فوز' : 'خسارة'} · '
                    'سلسلة ${GamesMath.currentStreak(sessions)} أيام',
                showHairline: i + 1 < sessions.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _achievementsScreenTemplate = r'''
// إنجازات الألعاب: أهداف معلنة وتقدم مسجل، والمفتوح
// بيبان لما التقدم يوصل الهدف بالضبط، وتنبيه الصدق
// بالحرف. البيانات تجريبية (GamesSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/games_domain.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<AchievementRecord> achievements = GamesSample.achievements;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الإنجازات',
              title: 'مفتوح ${GamesMath.unlockedCount(achievements)} من '
                  '${achievements.length} إنجازات',
              lede: 'تقدم كلي '
                  '${GamesMath.formatPermille(GamesMath.achievementProgressPermille(achievements))} '
                  'من الأهداف المعلنة. بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < achievements.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: achievements[i].labelAr,
                value: achievements[i].unlocked ? 'مفتوح' : 'لسه',
                note: 'تقدم ${achievements[i].progress} من هدف '
                    '${achievements[i].target}',
                showHairline: i + 1 < achievements.length,
              ),
            const SizedBox(height: 20),
            const Text(
              gamesHonestyAr,
              style: TextStyle(height: 1.8),
            ),
          ],
        ),
      ),
    );
  }
}
''';

const String _categoriesScreenTemplate = r'''
// فئات الألعاب: نقاط كل فئة وحصتها، والمجموع مية في
// المية بالضبط بأكبر باقي. البيانات تجريبية
// (GamesSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/games_domain.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  String _categoryAr(String category) => switch (category) {
    'puzzle' => 'ألغاز',
    'strategy' => 'استراتيجية',
    'arcade' => 'أركيد',
    'words' => 'كلمات',
    _ => 'أخرى',
  };

  @override
  Widget build(BuildContext context) {
    const List<GameSessionRecord> sessions = GamesSample.sessions;
    final List<int> shares = GamesMath.categoryShareBasisPoints(sessions);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الفئات',
              title: 'توزيع ${GamesMath.totalScore(sessions)} نقطة',
              lede: 'ألغاز ${shares[0] / 100}٪ واستراتيجية '
                  '${shares[1] / 100}٪ وأركيد ${shares[2] / 100}٪ '
                  'وكلمات ${shares[3] / 100}٪، والمجموع مية في '
                  'المية بالضبط. بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < GamesMath.categories.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: _categoryAr(GamesMath.categories[i]),
                value: '${shares[i] / 100}٪',
                note: '${GamesMath.categoryScore(sessions, GamesMath.categories[i])} '
                    'نقطة مسجلة في الفئة دي',
                showHairline: i + 1 < GamesMath.categories.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _episodesScreenTemplate = r'''
// حلقات البودكاست: كل حلقة سطر بموضعها ومدتها وتنزيلها
// بالبايت. البيانات تجريبية (PodcastSample) لحد ما
// تربط حلقاتك الحقيقية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/podcast_domain.dart';

class EpisodesScreen extends StatelessWidget {
  const EpisodesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<EpisodeRecord> episodes = PodcastSample.episodes;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الحلقات',
              title: '${episodes.length} حلقات، سمعت '
                  '${PodcastMath.formatPermille(PodcastMath.listenedPermille(episodes))}',
              lede: 'مخلص ${PodcastMath.finishedCount(episodes)} حلقات '
                  'من مجموع '
                  '${PodcastMath.formatSeconds(PodcastMath.totalDurationSeconds(episodes))}. '
                  'بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < episodes.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: episodes[i].titleAr,
                value: episodes[i].finished
                    ? 'مخلصة'
                    : 'فاضل ${PodcastMath.formatSeconds(episodes[i].remainingSeconds)}',
                note: '${episodes[i].showAr} · وقفت عند '
                    '${PodcastMath.formatSeconds(episodes[i].positionSeconds)} '
                    'من ${PodcastMath.formatSeconds(episodes[i].durationSeconds)} · '
                    '${episodes[i].downloaded ? '${episodes[i].downloadedBytes} بايت متنزلة' : 'مش متنزلة'}',
                showHairline: i + 1 < episodes.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _queueScreenTemplate = r'''
// طابور البودكاست: الحلقات بترتيبها ووقتها المتبقي
// بسرعة معلنة، وتنبيه محول المضيف بالحرف. البيانات
// تجريبية (PodcastSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/podcast_domain.dart';

class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<EpisodeRecord> episodes = PodcastSample.episodes;
    final List<EpisodeRecord> queue = PodcastMath.queueEpisodes(
      episodes,
      PodcastSample.queueIds,
    );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الطابور',
              title: 'فاضل ${PodcastMath.formatSeconds(PodcastMath.queueRemainingAtSpeedSeconds(episodes, PodcastSample.queueIds, PodcastSample.speedPermille))} '
                  'بسرعة معلنة',
              lede: 'الطابور ${queue.length} حلقات، فاضل منه '
                  '${PodcastMath.formatSeconds(PodcastMath.queueRemainingSeconds(episodes, PodcastSample.queueIds))} '
                  'بسرعة عادية. بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < queue.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: queue[i].titleAr,
                value: 'فاضل ${PodcastMath.formatSeconds(queue[i].remainingSeconds)}',
                note: '${queue[i].showAr} · في الطابور بالترتيب ده',
                showHairline: i + 1 < queue.length,
              ),
            const SizedBox(height: 20),
            const Text(
              podcastHonestyAr,
              style: TextStyle(height: 1.8),
            ),
          ],
        ),
      ),
    );
  }
}
''';

const String _storageScreenTemplate = r'''
// تخزين البودكاست: التنزيلات بالبايت ضد ميزانية معلنة
// بنقاط أساس مضبوطة. البيانات تجريبية (PodcastSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/podcast_domain.dart';

class StorageScreen extends StatelessWidget {
  const StorageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<EpisodeRecord> episodes = PodcastSample.episodes;
    final int basisPoints = PodcastMath.storageBudgetBasisPoints(
      episodes,
      PodcastSample.storageBudgetBytes,
    );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · التخزين',
              title: 'تنزيلات ${basisPoints / 100}٪ من الميزانية',
              lede: '${PodcastMath.downloadedBytesTotal(episodes)} بايت '
                  'من ميزانية ${PodcastSample.storageBudgetBytes} بايت، '
                  'وفاضل '
                  '${PodcastMath.remainingBudgetBytes(episodes, PodcastSample.storageBudgetBytes)} '
                  'بايت. بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < episodes.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: episodes[i].titleAr,
                value: episodes[i].downloaded
                    ? '${episodes[i].downloadedBytes} بايت'
                    : 'مش متنزلة',
                note: '${episodes[i].showAr} · الحجم المعلن من المضيف',
                showHairline: i + 1 < episodes.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _placesScreenTemplate = r'''
// أماكن الخرائط الاجتماعية: أسماء ومناطق تقريبية
// وزيارات مسجلة، من غير إحداثيات دقيقة. البيانات
// تجريبية (SocialMapsSample) لحد ما تربط أماكنك.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/social_maps_domain.dart';

class PlacesScreen extends StatelessWidget {
  const PlacesScreen({super.key});

  String _categoryAr(String category) => switch (category) {
    'cafe' => 'قهوة',
    'park' => 'حديقة',
    'market' => 'سوق',
    'culture' => 'ثقافة',
    _ => 'أخرى',
  };

  @override
  Widget build(BuildContext context) {
    const List<PlaceRecord> places = SocialMapsSample.places;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الأماكن',
              title: '${places.length} أماكن و'
                  '${SocialMapsMath.totalVisits(places)} زيارات',
              lede: 'المحفوظ ${SocialMapsMath.savedCount(places)} أماكن، '
                  'وكل مكان منطقة تقريبية بس من غير موقع دقيق. '
                  'بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < places.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: places[i].nameAr,
                value: '${places[i].visits} زيارات',
                note: '${_categoryAr(places[i].category)} · '
                    '${places[i].areaAr} (منطقة تقريبية)'
                    '${places[i].saved ? ' · محفوظ' : ''}',
                showHairline: i + 1 < places.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _checkInsScreenTemplate = r'''
// تسجيلات حضور الخرائط الاجتماعية: نية الظهور قصاد
// الأثر الفعلي والمشاركة مقفولة. البيانات تجريبية
// (SocialMapsSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/social_maps_domain.dart';

class CheckInsScreen extends StatelessWidget {
  const CheckInsScreen({super.key});

  String _placeName(String id) => SocialMapsSample.places
      .firstWhere((PlaceRecord p) => p.id == id)
      .nameAr;

  String _visibilityAr(String visibility) => switch (visibility) {
    'friends' => 'للأصدقاء',
    'public' => 'عام',
    _ => 'خاص',
  };

  @override
  Widget build(BuildContext context) {
    const List<CheckInRecord> checkIns = SocialMapsSample.checkIns;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الحضور',
              title: '${checkIns.length} تسجيلات حضور',
              lede: 'نية مشاركة '
                  '${SocialMapsMath.intendedSharedCount(checkIns)}، '
                  'والمشترك فعليًا '
                  '${SocialMapsMath.effectivelySharedCount(checkIns, SocialMapsSample.sharingEnabled)} '
                  'لأن المشاركة مقفولة، وآخر سبع أيام '
                  '${SocialMapsMath.recentCheckInCount(checkIns)} تسجيلات. '
                  'بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < checkIns.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: _placeName(checkIns[i].placeId),
                value: checkIns[i].intendedShared
                    ? 'محجوب: المشاركة مقفولة'
                    : 'خاص',
                note: 'من ${checkIns[i].daysAgo} أيام · النية '
                    '${_visibilityAr(checkIns[i].visibility)} · '
                    'تقريبي في نطاق '
                    '${SocialMapsSample.approximateRadiusMeters} متر',
                showHairline: i + 1 < checkIns.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _privacyScreenTemplate = r'''
// خصوصية الخرائط الاجتماعية: المشاركة مقفولة
// افتراضيًا ونطاق التقريب معلن وحصص الفئات مجموعها
// مية في المية، وتنبيه الخصوصية بالحرف. البيانات
// تجريبية (SocialMapsSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/social_maps_domain.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  String _categoryAr(String category) => switch (category) {
    'cafe' => 'قهوة',
    'park' => 'حديقة',
    'market' => 'سوق',
    'culture' => 'ثقافة',
    _ => 'أخرى',
  };

  @override
  Widget build(BuildContext context) {
    const List<PlaceRecord> places = SocialMapsSample.places;
    const List<CheckInRecord> checkIns = SocialMapsSample.checkIns;
    final List<int> shares = SocialMapsMath.categoryShareBasisPoints(
      places,
      checkIns,
    );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الخصوصية',
              title: 'المشاركة مقفولة، والخصوصية '
                  '${SocialMapsMath.formatPermille(SocialMapsMath.effectivelyPrivatePermille(checkIns, SocialMapsSample.sharingEnabled))}',
              lede: 'قهوة ${shares[0] / 100}٪ من التسجيلات، '
                  'والمجموع مية في المية بالضبط، ونطاق التقريب '
                  '${SocialMapsSample.approximateRadiusMeters} متر. '
                  'بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < SocialMapsMath.categories.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: _categoryAr(SocialMapsMath.categories[i]),
                value: '${shares[i] / 100}٪',
                note: '${SocialMapsMath.categoryCheckInCount(places, checkIns, SocialMapsMath.categories[i])} '
                    'تسجيلات حضور في الفئة دي',
                showHairline: i + 1 < SocialMapsMath.categories.length,
              ),
            const SizedBox(height: 20),
            const Text(
              socialMapsPrivacyAr,
              style: TextStyle(height: 1.8),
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

const Map<SukoonAppTemplateV38, String> _domainTestTemplates =
    <SukoonAppTemplateV38, String>{
      SukoonAppTemplateV38.games: _gamesDomainTestTemplate,
      SukoonAppTemplateV38.podcast: _podcastDomainTestTemplate,
      SukoonAppTemplateV38.socialMaps: _socialMapsDomainTestTemplate,
    };

const String _gamesDomainTestTemplate = r'''
// اختبارات دومين الألعاب: نقاط بالألف وحصص فئات مجموعها
// 10000 وسلاسل وإنجازات وتنبيه صدق صريح، من البيانات
// التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/games_domain.dart';

void main() {
  test('النقاط والفوز والمستوى بالأرقام الدقيقة', () {
    expect(GamesMath.totalScore(GamesSample.sessions), 9630);
    expect(GamesMath.totalMaxScore(GamesSample.sessions), 11600);
    expect(GamesMath.scorePermille(GamesSample.sessions), 830);
    expect(GamesMath.winCount(GamesSample.sessions), 6);
    expect(GamesMath.winPermille(GamesSample.sessions), 750);
    expect(GamesMath.totalMinutes(GamesSample.sessions), 171);
    expect(GamesMath.level(GamesSample.sessions), 4);
    expect(GamesMath.pointsToNextLevel(GamesSample.sessions), 370);
    expect(GamesMath.currentStreak(GamesSample.sessions), 6);
  });

  test('حصص الفئات مجموعها 10000 بالضبط', () {
    expect(
      GamesMath.categoryShareBasisPoints(GamesSample.sessions),
      <int>[3686, 1620, 3188, 1506, 0],
    );
    expect(
      GamesMath.categoryShareBasisPoints(
        GamesSample.sessions,
      ).fold<int>(0, (int a, int b) => a + b),
      10000,
    );
  });

  test('الإنجازات وتنبيه الصدق', () {
    expect(GamesMath.unlockedCount(GamesSample.achievements), 3);
    expect(GamesMath.achievementPermille(GamesSample.achievements), 500);
    expect(
      GamesMath.achievementProgressPermille(GamesSample.achievements),
      802,
    );
    expect(gamesHonestyAr, contains('مش تصنيف معتمد'));
  });
}
''';

const String _podcastDomainTestTemplate = r'''
// اختبارات دومين البودكاست: سماع بالألف وميزانية تخزين
// بنقاط أساس وطابور بسرعة معلنة وتنبيه محول المضيف، من
// البيانات التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/podcast_domain.dart';

void main() {
  test('السماع والمخلص بالأرقام الدقيقة', () {
    expect(PodcastMath.totalDurationSeconds(PodcastSample.episodes), 18360);
    expect(PodcastMath.listenedSeconds(PodcastSample.episodes), 11730);
    expect(PodcastMath.listenedPermille(PodcastSample.episodes), 638);
    expect(PodcastMath.finishedCount(PodcastSample.episodes), 2);
  });

  test('ميزانية التخزين بنقاط أساس مضبوطة', () {
    expect(
      PodcastMath.downloadedBytesTotal(PodcastSample.episodes),
      219840000,
    );
    expect(
      PodcastMath.storageBudgetBasisPoints(
        PodcastSample.episodes,
        PodcastSample.storageBudgetBytes,
      ),
      4396,
    );
    expect(
      PodcastMath.remainingBudgetBytes(
        PodcastSample.episodes,
        PodcastSample.storageBudgetBytes,
      ),
      280160000,
    );
  });

  test('الطابور بسرعة معلنة وتنبيه المضيف', () {
    expect(
      PodcastMath.queueRemainingSeconds(
        PodcastSample.episodes,
        PodcastSample.queueIds,
      ),
      4650,
    );
    expect(
      PodcastMath.queueRemainingAtSpeedSeconds(
        PodcastSample.episodes,
        PodcastSample.queueIds,
        PodcastSample.speedPermille,
      ),
      3100,
    );
    expect(podcastHonestyAr, contains('مش بيشغّل صوت'));
    expect(podcastHonestyAr, contains('محول الصوت في تطبيق المضيف'));
  });
}
''';

const String _socialMapsDomainTestTemplate = r'''
// اختبارات دومين الخرائط الاجتماعية: مشاركة مقفولة
// افتراضيًا فالمشترك فعليًا صفر، وحصص فئات مجموعها
// 10000، وتنبيه خصوصية صريح، من البيانات التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/social_maps_domain.dart';

void main() {
  test('الأماكن والزيارات بالأرقام الدقيقة', () {
    expect(SocialMapsSample.places.length, 6);
    expect(SocialMapsMath.savedCount(SocialMapsSample.places), 4);
    expect(SocialMapsMath.totalVisits(SocialMapsSample.places), 21);
    expect(SocialMapsMath.recentCheckInCount(SocialMapsSample.checkIns), 6);
  });

  test('المشاركة مقفولة فالمشترك فعليًا صفر', () {
    expect(SocialMapsSample.sharingEnabled, isFalse);
    expect(
      SocialMapsMath.intendedSharedCount(SocialMapsSample.checkIns),
      2,
    );
    expect(
      SocialMapsMath.effectivelySharedCount(
        SocialMapsSample.checkIns,
        SocialMapsSample.sharingEnabled,
      ),
      0,
    );
    expect(
      SocialMapsMath.effectivelyPrivatePermille(
        SocialMapsSample.checkIns,
        SocialMapsSample.sharingEnabled,
      ),
      1000,
    );
    expect(SocialMapsSample.approximateRadiusMeters, 500);
  });

  test('حصص الفئات مجموعها 10000 وتنبيه الخصوصية', () {
    expect(
      SocialMapsMath.categoryShareBasisPoints(
        SocialMapsSample.places,
        SocialMapsSample.checkIns,
      ),
      <int>[5000, 1250, 1250, 1250, 1250],
    );
    expect(socialMapsPrivacyAr, contains('المشاركة مقفولة افتراضيًا'));
    expect(socialMapsPrivacyAr, contains('مش بيخزن إحداثيات دقيقة'));
  });
}
''';

const String _readmeTemplate = r'''
# __APP_AR__ (__APP_EN__)

__DESCRIPTION_AR__

مشروع Flutter مولّد من قالب سكون UI v38.0.0: ثلاث شاشات دفترية
(__LABEL1__، __LABEL2__، __LABEL3__) وملف دومين نقي
`__DOMAIN_FILE__` حساباته بأعداد صحيحة ومتغطية باختبارات.
الحزمة `__PACKAGE_ID__`، وسكون مثبّتة على إصدار `v38.0.0`
من الريبو الرسمي. البيانات اللي في الشاشات تجريبية ومكتوب
عليها كده — بدّلها ببياناتك الحقيقية. القالب ده واحد من
ثلاثة قوالب وصلوا مع كيتاتهم في نفس الإصدار ووسّعوا خريطة
كيتس سكون من 21/21 لـ24/24، بعد ما كانت 18/18 وقبلها
15/15 وقبلها 12/12.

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
  نقاط وفوز بالألف وحصص فئات مجموعها 10000 وتنبيه صدق في
  الألعاب، سماع بالثانية وميزانية تخزين بنقاط أساس وطابور
  بسرعة معلنة في البودكاست، أماكن تقريبية ومشاركة مقفولة
  افتراضيًا وحصص فئات مجموعها 10000 في الخرائط الاجتماعية.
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
- الألعاب: النقاط والمستوى من جلسات مسجلة بس، مش تصنيف
  معتمد ومش لوحة صدارة. ما تسوّقش التطبيق بتصنيف ما
  بيمنحوش، وتنبيه الصدق في الدومين لازم يفضل معروض في
  شاشة الإنجازات.
- البودكاست: الدفتر بيسجل المواضع والتنزيلات بس، مش
  بيشغّل صوت ومش بينزّل حلقات؛ التشغيل والتنزيل والبث
  مسؤولية محول الصوت في تطبيقك، ولازم تراجع حقوق الحلقات
  وتراخيصها قبل أي توزيع، وتنبيه المضيف في الدومين لازم
  يفضل معروض في شاشة الطابور.
- الخرائط الاجتماعية: مفيش إحداثيات دقيقة بتتخزن
  أصلًا، والمشاركة مقفولة افتراضيًا وبتتفتح باختيار
  المستخدم بنطاق تقريب معلن. ما تضيفش موقع دقيق أو تتبع
  مباشر من ورا الدفتر، وتنبيه الخصوصية في الدومين لازم
  يفضل معروض في شاشة الخصوصية.
- الأسرار (مفاتيح API، كلمات سر، ملفات توقيع) عمرها ما تدخل
  الكود أو الريبو؛ مرّرها وقت التشغيل بـ `--dart-define`
  أو من خزنة أسرار، و`.gitignore` المولّد بيحجب الأنواع
  الشائعة. فحص ما قبل النشر v38 بيدوّر على أشكالها الشائعة.

## قبل النشر

شغّل فحص ما قبل النشر v38 على ملفات المشروع: أسرار، أيقونات،
تثبيت مرجع سكون على `v38.0.0`، اكتمال القالب (دومين واختباره
وثلاث شاشات)، حسابات دومين بأعداد صحيحة (نقاط بالألف وحصص
فئات مجموعها 10000 وتنبيه صدق في الألعاب، ميزانية تخزين
بنقاط أساس وطابور بسرعة معلنة وتنبيه مضيف في البودكاست،
مشاركة مقفولة افتراضيًا ومشترك فعلي محسوب وحصص فئات
مجموعها 10000 في الخرائط الاجتماعية)، بيانات تجريبية
مُعلنة كتجريبية، إعلان خريطة الكيتس 24/24 في بيانات
القالب، تبرير الأذونات، نصوص الخصوصية، وتلميحات ضد
السلوب — وبيديك درجة من ١٠٠ وملاحظات عربية بإصلاحات
محددة. الفحص نصي؛ البناء والتجربة على جهاز لسه شرط قبل
الإرسال، وخطة دخان الـAPK (توليد، إنشاء، جلب، تحليل،
اختبار، بناء) لازم تعدي خطواتها كلها قبل ما تقول إن فيه APK.

## ملحوظات صادقة

- القالب مولّد كنصوص وأيقونات؛ محدش كمّله أو جرّبه على جهاز
  نيابة عنك. `flutter analyze` و`flutter test` و`flutter run`
  هم إثباتك الأول.
- سكون UI لسه مش على pub.dev؛ الاعتمادية من GitHub بـ ref
  مثبّت `v38.0.0`، فالبناء قابل للتكرار طالما الريبو متاح.
- لوحات الصدارة وتشغيل الصوت وخدمات الخرائط محتاجة إعداد
  منصتك واتفاقاتك ومراجعة مختصين؛ القالب بيجهّز الشاشات
  والحسابات والسجلات بس.
''';
// 5. Pre-publish check v38 -----------------------------------------------------

/// The verdict of [SukoonPrePublishCheckV38]: the v37 report
/// (which contains the v36/v35/v34/v33/v32/v31/v30/v29/v26
/// reports) plus the v38 findings, scored together (100 −
/// 15/error − 5/warning − 1/info, clamped — same arithmetic
/// as v26–v37 so scores compare across versions).
@immutable
class SukoonPrePublishReportV38 {
  SukoonPrePublishReportV38({
    required this.baseReport,
    required List<SukoonPublishFinding> extraFindings,
  }) : extraFindings = List<SukoonPublishFinding>.unmodifiable(extraFindings);

  /// What the v37 check (v26 + v29 + v30 + v31 + v32 + v33 +
  /// v34 + v35 + v36 + v37 layers) found.
  final SukoonPrePublishReportV37 baseReport;

  /// Findings only the v38 layer adds.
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
      ? 'جاهز للنشر من ناحية فحص v38 النصي: الدرجة $score/100، '
            'من غير أخطاء مانعة، و$warnings تنبيه و$infos ملحوظة. '
            'لسه لازم بناء وتجربة حقيقية على جهاز قبل الإرسال.'
      : 'مش جاهز للنشر: الدرجة $score/100، وفيه $errors خطأ مانع '
            'و$warnings تنبيه. صلّح الأخطاء الأول وبعدين أعد الفحص.';

  Map<String, Object?> toJson() => <String, Object?>{
    'checkVersion': sukoonTemplatesV38Version,
    'score': score,
    'readyToPublish': readyToPublish,
    'errors': errors,
    'warnings': warnings,
    'infos': infos,
    'kitMapCoverage': SukoonKitMapV38.coverageLabel,
    'previousKitMapCoverage': SukoonKitMapV38.previousCoverageLabel,
    'earlierKitMapCoverage': SukoonKitMapV38.earlierCoverageLabel,
    'midKitMapCoverage': SukoonKitMapV38.midCoverageLabel,
    'earliestKitMapCoverage': SukoonKitMapV38.earliestCoverageLabel,
    'summaryAr': summaryAr,
    'findings': findings.map((SukoonPublishFinding f) => f.toJson()).toList(),
  };
}

typedef _AddFindingV38 = void Function(
  String id,
  SukoonPublishSeverity sev,
  String titleAr,
  String detailAr,
  String fixAr, {
  String? file,
  int? line,
});

/// Pre-publish check v38: the v37 scan plus an eleventh layer.
///
/// Inherited (v26 + v29 + v30 + v31 + v32 + v33 + v34 + v35
/// + v36 + v37): required files, Sukoon ref pinned to an exact
/// release, version consistency, placeholders, icons,
/// permission justification, privacy strings, secret shapes
/// including literal API keys, moving git refs, template
/// completeness, float-money and fake-metric hints, anti-slop
/// code hints, stale-ref, domain-exactness, sample-labelling,
/// and the completed-map declarations of their own releases.
///
/// Added in v38:
///  * stale v37 refs (`v37.0.0`) left in generated files after
///    a re-pin — a template that says two versions ships
///    neither;
///  * a games domain with no score permille
///    (`scorePermille`) beside its exact category shares
///    (`categoryShareBasisPoints` summing to `10000`) and
///    not-a-certified-rank note (`مش تصنيف معتمد`) — a score
///    with no declared maximum is a rank nobody awarded;
///  * a podcast domain without storage-budget basis points
///    (`storageBudgetBasisPoints`), queue time at speed
///    (`queueRemainingAtSpeedSeconds`) and the host-adapter
///    note (`مش بيشغّل صوت`) — a ledger silent about playback
///    can be read as a player it is not;
///  * a social-maps domain without effectively-shared
///    counting (`effectivelySharedCount`), exact category
///    shares (`categoryShareBasisPoints` summing to `10000`)
///    and the sharing-off-by-default note
///    (`المشاركة مقفولة افتراضيًا`) — intended visibility
///    without the sharing switch overstates what left the
///    device;
///  * template metadata (`sukoon/template.json`) that does not
///    declare the twenty-four-kit map (`24/24`) — the three
///    v38 templates exist to extend it, so their metadata
///    says so.
///
/// Pure text analysis over the maps handed in. Regex shapes
/// catch common leaks; they cannot prove a tree is clean, and
/// no score here proves the app builds — that is the APK
/// smoke chain.
class SukoonPrePublishCheckV38 {
  const SukoonPrePublishCheckV38({
    this.expectedSukoonRef = sukoonTemplatesV38GitRef,
    this.justifiedPermissions = const <String>{},
  });

  final String expectedSukoonRef;
  final Set<String> justifiedPermissions;

  static SukoonPrePublishReportV38 checkFiles(
    Map<String, String> files, {
    String expectedSukoonRef = sukoonTemplatesV38GitRef,
    Set<String> justifiedPermissions = const <String>{},
    Iterable<String> binaryPaths = const <String>[],
  }) => SukoonPrePublishCheckV38(
    expectedSukoonRef: expectedSukoonRef,
    justifiedPermissions: justifiedPermissions,
  ).run(files, binaryPaths: binaryPaths);

  static SukoonPrePublishReportV38 checkTemplate(
    SukoonTemplateProjectV38 project,
  ) => checkFiles(project.textFiles, binaryPaths: project.iconPngs.keys);

  SukoonPrePublishReportV38 run(
    Map<String, String> files, {
    Iterable<String> binaryPaths = const <String>[],
  }) {
    final SukoonPrePublishReportV37 base = SukoonPrePublishCheckV37.checkFiles(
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
    _checkGamesScore(files, add);
    _checkPodcastStorage(files, add);
    _checkSocialMapsSharing(files, add);
    _checkKitMapDeclared(files, add);
    return SukoonPrePublishReportV38(baseReport: base, extraFindings: out);
  }

  void _checkStaleRefs(Map<String, String> files, _AddFindingV38 add) {
    // Split literal so this file does not flag its own documentation
    // when a generated tree happens to include it.
    const String stale =
        'v37'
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
            'stale-ref-v38',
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

  void _checkGamesScore(Map<String, String> files, _AddFindingV38 add) {
    final String? domain = files['lib/domain/games_domain.dart'];
    if (domain == null) return;
    if (!domain.contains('scorePermille') ||
        !domain.contains('categoryShareBasisPoints') ||
        !domain.contains('10000') ||
        !domain.contains('مش تصنيف معتمد')) {
      add(
        'games-score-v38',
        SukoonPublishSeverity.warning,
        'ألعاب من غير نقاط بالألف أو حصص فئات مضبوطة أو تنبيه صدق',
        'lib/domain/games_domain.dart ناقصه scorePermille أو '
            'categoryShareBasisPoints اللي مجموعها 10000، أو '
            'مش بيقول إنه مش تصنيف معتمد — نقطة من غير حد '
            'أقصى معلن تصنيف محدش منحه.',
        'احسب النقاط بالألف ضد الحدود المعلنة وحصص الفئات '
            'بأكبر باقي، واعرض تنبيه الصدق في شاشة الإنجازات، '
            'وغطيهم باختبارات.',
        file: 'lib/domain/games_domain.dart',
      );
    }
  }

  void _checkPodcastStorage(Map<String, String> files, _AddFindingV38 add) {
    final String? domain = files['lib/domain/podcast_domain.dart'];
    if (domain == null) return;
    if (!domain.contains('storageBudgetBasisPoints') ||
        !domain.contains('queueRemainingAtSpeedSeconds') ||
        !domain.contains('مش بيشغّل صوت')) {
      add(
        'podcast-storage-v38',
        SukoonPublishSeverity.warning,
        'بودكاست من غير ميزانية تخزين أو طابور بسرعة أو تنبيه مضيف',
        'lib/domain/podcast_domain.dart ناقصه '
            'storageBudgetBasisPoints أو '
            'queueRemainingAtSpeedSeconds، أو مش بيقول إنه '
            'مش بيشغّل صوت — دفتر ساكت عن التشغيل ممكن '
            'يتفهم كمشغّل وهو مش كده.',
        'احسب التنزيلات بالبايت ضد الميزانية بنقاط أساس '
            'ووقت الطابور بسرعة معلنة، واعرض تنبيه المضيف '
            'في شاشة الطابور، وغطيهم باختبارات.',
        file: 'lib/domain/podcast_domain.dart',
      );
    }
  }

  void _checkSocialMapsSharing(Map<String, String> files, _AddFindingV38 add) {
    final String? domain = files['lib/domain/social_maps_domain.dart'];
    if (domain == null) return;
    if (!domain.contains('effectivelySharedCount') ||
        !domain.contains('categoryShareBasisPoints') ||
        !domain.contains('10000') ||
        !domain.contains('المشاركة مقفولة افتراضيًا')) {
      add(
        'social-maps-sharing-v38',
        SukoonPublishSeverity.warning,
        'خرائط اجتماعية من غير مشترك فعلي أو حصص مضبوطة أو تنبيه خصوصية',
        'lib/domain/social_maps_domain.dart ناقصه '
            'effectivelySharedCount أو '
            'categoryShareBasisPoints اللي مجموعها 10000، '
            'أو مش بيقول إن المشاركة مقفولة افتراضيًا — نية '
            'ظهور من غير مفتاح مشاركة بتضخم اللي خرج من '
            'الجهاز فعلًا.',
        'احسب المشترك فعليًا صفر والمشاركة مقفولة وحصص '
            'الفئات بأكبر باقي، واعرض تنبيه الخصوصية في '
            'شاشة الخصوصية، وغطيهم باختبارات.',
        file: 'lib/domain/social_maps_domain.dart',
      );
    }
  }

  void _checkKitMapDeclared(Map<String, String> files, _AddFindingV38 add) {
    final String? meta = files['sukoon/template.json'];
    if (meta == null) return;
    if (!meta.contains(SukoonKitMapV38.coverageLabel)) {
      add(
        'kit-map-v38',
        SukoonPublishSeverity.warning,
        'بيانات القالب مش معلنة خريطة الكيتس الأربعة وعشرين',
        'sukoon/template.json ما بيقولش إن خريطة الكيتس '
            '${SukoonKitMapV38.coverageLabel} — قوالب الألعاب '
            'والبودكاست والخرائط الاجتماعية موجودة عشان توسعها، '
            'وبياناتهم لازم تقول كده.',
        'ولّد القالب من جديد أو ضيف kitMapCoverage بقيمة '
            '${SukoonKitMapV38.coverageLabel} لبيانات القالب.',
        file: 'sukoon/template.json',
      );
    }
  }
}

// 6. APK smoke plan / result ---------------------------------------------------

/// One stage of the real proof chain for a generated template.
enum SukoonApkSmokeStageV38 {
  generate('التوليد'),
  flutterCreate('إنشاء مجلدات المنصة'),
  pubGet('جلب الاعتماديات'),
  analyze('التحليل'),
  test('الاختبارات'),
  buildApk('بناء APK');

  const SukoonApkSmokeStageV38(this.labelAr);
  final String labelAr;
}

/// Honest per-step outcome. `blocked` means the environment
/// stopped the step (for example Java/Gradle networking
/// refused in a sandbox) — recorded with its exact failure,
/// never a pass.
enum SukoonApkSmokeStatusV38 {
  passed('عدّت'),
  failed('وقعت'),
  blocked('اتحجبت'),
  notRun('لسه ما اشتغلتش');

  const SukoonApkSmokeStatusV38(this.labelAr);
  final String labelAr;
}

/// One recorded smoke step: stage, status, the exact command,
/// exit code when there is one, and a detail line.
@immutable
class SukoonApkSmokeStepV38 {
  const SukoonApkSmokeStepV38({
    required this.stage,
    required this.status,
    required this.command,
    this.exitCode,
    this.detailAr = '',
  });

  final SukoonApkSmokeStageV38 stage;
  final SukoonApkSmokeStatusV38 status;
  final String command;
  final int? exitCode;
  final String detailAr;

  SukoonApkSmokeStepV38 copyWith({
    SukoonApkSmokeStatusV38? status,
    int? exitCode,
    String? detailAr,
  }) => SukoonApkSmokeStepV38(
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
class SukoonApkSmokePlanV38 {
  const SukoonApkSmokePlanV38({
    required this.templateId,
    required this.packageName,
    required this.steps,
  });

  factory SukoonApkSmokePlanV38.forProject(SukoonTemplateProjectV38 project) {
    final String pkg = project.spec.dartPackageName;
    final String org = project.spec.packageId.split('.').take(2).join('.');
    SukoonApkSmokeStepV38 step(SukoonApkSmokeStageV38 stage, String command) =>
        SukoonApkSmokeStepV38(
          stage: stage,
          status: SukoonApkSmokeStatusV38.notRun,
          command: command,
        );
    return SukoonApkSmokePlanV38(
      templateId: project.template.id,
      packageName: pkg,
      steps: List<SukoonApkSmokeStepV38>.unmodifiable(<SukoonApkSmokeStepV38>[
        step(
          SukoonApkSmokeStageV38.generate,
          'SukoonTemplatesV38.generate(${project.template.id}) '
          '→ ${project.zipFileName}',
        ),
        step(
          SukoonApkSmokeStageV38.flutterCreate,
          'flutter create --project-name $pkg --org $org '
          '--platforms=android .',
        ),
        step(SukoonApkSmokeStageV38.pubGet, 'flutter pub get'),
        step(SukoonApkSmokeStageV38.analyze, 'flutter analyze'),
        step(SukoonApkSmokeStageV38.test, 'flutter test'),
        step(SukoonApkSmokeStageV38.buildApk, 'flutter build apk --debug'),
      ]),
    );
  }

  final String templateId;
  final String packageName;
  final List<SukoonApkSmokeStepV38> steps;

  String get summaryAr =>
      'خطة دخان APK لقالب $templateId: ${steps.length} خطوات — '
      '${steps.map((SukoonApkSmokeStepV38 s) => s.stage.labelAr).join('، ')}. '
      'الخطة لوحدها مش إثبات؛ النتيجة المسجلة هي الإثبات.';
}

/// A recorded smoke run. [apkBuilt] is true only when the
/// build step itself passed — a blocked or failed build is
/// reported as exactly that, with its failure text.
@immutable
class SukoonApkSmokeResultV38 {
  SukoonApkSmokeResultV38({
    required this.templateId,
    required List<SukoonApkSmokeStepV38> steps,
  }) : steps = List<SukoonApkSmokeStepV38>.unmodifiable(steps);

  /// A plan that has not been run at all.
  factory SukoonApkSmokeResultV38.notRun(SukoonApkSmokePlanV38 plan) =>
      SukoonApkSmokeResultV38(templateId: plan.templateId, steps: plan.steps);

  final String templateId;
  final List<SukoonApkSmokeStepV38> steps;

  SukoonApkSmokeStepV38? stepOf(SukoonApkSmokeStageV38 stage) {
    for (final SukoonApkSmokeStepV38 s in steps) {
      if (s.stage == stage) return s;
    }
    return null;
  }

  int countOf(SukoonApkSmokeStatusV38 status) =>
      steps.where((SukoonApkSmokeStepV38 s) => s.status == status).length;

  /// True only when `flutter build apk` itself passed.
  bool get apkBuilt =>
      stepOf(SukoonApkSmokeStageV38.buildApk)?.status ==
      SukoonApkSmokeStatusV38.passed;

  bool get analyzePassed =>
      stepOf(SukoonApkSmokeStageV38.analyze)?.status ==
      SukoonApkSmokeStatusV38.passed;

  bool get testsPassed =>
      stepOf(SukoonApkSmokeStageV38.test)?.status ==
      SukoonApkSmokeStatusV38.passed;

  String get summaryAr {
    final SukoonApkSmokeStepV38? build = stepOf(
      SukoonApkSmokeStageV38.buildApk,
    );
    if (apkBuilt) {
      return 'دخان APK لقالب $templateId: البناء عدّى وAPK اتبنى فعلًا '
          '(${countOf(SukoonApkSmokeStatusV38.passed)} من '
          '${steps.length} خطوات عدّت).';
    }
    final String buildState = switch (build?.status) {
      SukoonApkSmokeStatusV38.blocked => 'بناء APK اتحجب: ${build!.detailAr}',
      SukoonApkSmokeStatusV38.failed => 'بناء APK وقع: ${build!.detailAr}',
      _ => 'بناء APK لسه ما اشتغلش',
    };
    return 'دخان APK لقالب $templateId: مفيش APK مبني. $buildState '
        '(${countOf(SukoonApkSmokeStatusV38.passed)} عدّت، '
        '${countOf(SukoonApkSmokeStatusV38.failed)} وقعت، '
        '${countOf(SukoonApkSmokeStatusV38.blocked)} اتحجبت، '
        '${countOf(SukoonApkSmokeStatusV38.notRun)} لسه).';
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'templateId': templateId,
    'apkBuilt': apkBuilt,
    'summaryAr': summaryAr,
    'steps': steps.map((SukoonApkSmokeStepV38 s) => s.toJson()).toList(),
  };
}

// 7. Ledger cards --------------------------------------------------------------

/// Template ledger: the three v38 templates with file counts,
/// ZIP sizes and pre-publish scores, under the twenty-four-kit
/// map. Solid surface, ledger rows, gold seed micro only,
/// light or dark. Projects are generated by the caller.
class SukoonTemplatesCardV38 extends StatelessWidget {
  const SukoonTemplatesCardV38({
    super.key,
    required this.projects,
    this.dark = false,
    this.onTemplateTap,
  });

  final List<SukoonTemplateProjectV38> projects;
  final bool dark;
  final ValueChanged<SukoonAppTemplateV38>? onTemplateTap;

  @override
  Widget build(BuildContext context) {
    final _CardPaletteV38 palette = _CardPaletteV38.of(dark);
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
                    'قوالب تطبيقات كاملة — v38',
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
              'ألعاب وبودكاست وخرائط اجتماعية: ثلاثة قوالب وسّعوا '
              'خريطة الكيتس من ${SukoonKitMapV38.previousCoverageLabel} '
              'لـ${SukoonKitMapV38.coverageLabel}، كل قالب مشروع '
              'Flutter كامل مثبّت على $sukoonTemplatesV38GitRef، '
              'دومين بحسابات صحيحة واختبارات، أيقونات PNG، '
              'وZIP مضغوط DEFLATE.',
              style: _body(13, FontWeight.w600, palette.muted),
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < projects.length; i++) ...<Widget>[
              if (i > 0) Divider(height: 1, color: palette.hairline),
              _TemplateRowV38(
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

class _TemplateRowV38 extends StatelessWidget {
  const _TemplateRowV38({
    required this.project,
    required this.palette,
    this.onTap,
  });

  final SukoonTemplateProjectV38 project;
  final _CardPaletteV38 palette;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SukoonPrePublishReportV38 report = project.prePublish();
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

/// Kit-map ledger: all twenty-four kits with the template that
/// completes each one. The three v38 rows are marked as the
/// new arrivals; nothing is listed as templated that is not.
class SukoonKitMapCardV38 extends StatelessWidget {
  const SukoonKitMapCardV38({super.key, this.dark = false, this.onEntryTap});

  final bool dark;
  final ValueChanged<SukoonKitMapEntryV38>? onEntryTap;

  @override
  Widget build(BuildContext context) {
    final _CardPaletteV38 palette = _CardPaletteV38.of(dark);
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
                    'خريطة الكيتس ${SukoonKitMapV38.coverageLabel}',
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
              SukoonKitMapV38.summaryAr,
              style: _body(13, FontWeight.w600, palette.muted),
            ),
            const SizedBox(height: 12),
            for (
              int i = 0;
              i < SukoonKitMapV38.entries.length;
              i++
            ) ...<Widget>[
              if (i > 0) Divider(height: 1, color: palette.hairline),
              _KitMapRowV38(
                index: i,
                entry: SukoonKitMapV38.entries[i],
                palette: palette,
                onTap: onEntryTap == null
                    ? null
                    : () => onEntryTap!(SukoonKitMapV38.entries[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _KitMapRowV38 extends StatelessWidget {
  const _KitMapRowV38({
    required this.index,
    required this.entry,
    required this.palette,
    this.onTap,
  });

  final int index;
  final SukoonKitMapEntryV38 entry;
  final _CardPaletteV38 palette;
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
                    '${entry.addedInV38 ? ' · جديد في v38' : ''}',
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
