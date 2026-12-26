// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v39 — cinema / books / museums full project
/// templates, the twenty-seven-kit map registry, pre-publish
/// check v39, and an APK smoke plan/result model.
///
/// v38 completed the twenty-four-kit map (24/24). v39 adds
/// three culture kits (cinema, books, museums — see
/// `sukoon_kits_v39.dart`) and ships a complete runnable
/// project template for each in the same release, so
/// [SukoonKitMapV39] stands at 27/27: the twenty-four v38
/// registry rows reused as-is from [SukoonKitMapV38], plus
/// the three new rows declared here. The previous 24/24
/// coverage (and the earlier 21/21, 18/18, 15/15 and 12/12)
/// is stated in generated metadata beside the new figure, so
/// the history is readable instead of overwritten.
///
///  * [SukoonAppTemplateV39.cinema] — «سكون سينما»: showtimes,
///    films, bookings. Seat prices are whole piastres,
///    occupancy is exact permille, genre shares are
///    largest-remainder basis points summing to exactly
///    10000, ratings carry their declared source, and the
///    honesty note says a rating is not a guarantee and the
///    ledger neither books nor pays.
///  * [SukoonAppTemplateV39.books] — «سكون كتب»: shelf,
///    loans, genres. Reading progress is exact permille,
///    genre page shares sum to exactly 10000, lending due
///    dates are whole days with overdue counted exactly, and
///    the honesty note says it is not a library notice.
///  * [SukoonAppTemplateV39.museums] — «سكون متاحف»: museums,
///    exhibits, tickets. Visited exhibits are exact
///    permille, timed-entry ticket totals are visitors ×
///    price in whole piastres for booked tickets only,
///    category shares sum to exactly 10000, and the honesty
///    note says it is not a guaranteed entry.
///
/// Each template: `pubspec.yaml` pinning Sukoon to
/// `v39.0.0`, `lib/main.dart` booting through `SukoonApp`,
/// three ledger screens, a pure-Dart domain file, widget +
/// domain tests, an Arabic README, Android/iOS manifest
/// snippets, real PNG icons, and the whole set as
/// deterministic deflate ZIP bytes (v26 recipe + file
/// generator, v27 PNG icon renderer, v28 deflate ZIP writer
/// — the same primitives as v29–v38). None of the three
/// domains matches a v26 glass recipe kit, so each template
/// honestly selects none and ships ledger screens only.
///
/// [SukoonPrePublishCheckV39] layers on the v38 check (which
/// layers on v37/v36/v35/v34/v33/v32/v31/v30/v29/v26) and
/// adds v39 findings: stale v38 refs left in generated
/// files, a cinema domain with no seat-price piastres beside
/// its exact genre shares and not-a-guarantee note, a books
/// domain without progress permille, due-date counting and
/// the not-a-library-notice note, a museums domain without
/// visited permille, booked-ticket piastres and the
/// not-a-guaranteed-entry note, and template metadata that
/// does not declare the twenty-seven-kit map (27/27).
///
/// [SukoonApkSmokePlanV39] / [SukoonApkSmokeResultV39] model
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
import '../v38/sukoon_templates_v38.dart';

/// Version stamp for v39 template artifacts.
const String sukoonTemplatesV39Version = '39.0.0';

/// The exact Sukoon git ref generated pubspecs pin.
const String sukoonTemplatesV39GitRef = 'v39.0.0';

// Palette (file-local, mirrors the anti-slop tokens) --------------------------

class _CardPaletteV39 {
  const _CardPaletteV39({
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

  static const _CardPaletteV39 light = _CardPaletteV39(
    ink: Color(0xFF15231A),
    sage: Color(0xFF3E5C48),
    muted: Color(0xFF5A6A5C),
    gold: Color(0xFFC9A86A),
    hairline: Color(0xFFD8D2BE),
    surface: Color(0xFFFBF8EE),
  );

  static const _CardPaletteV39 dark = _CardPaletteV39(
    ink: Color(0xFFEDE8D8),
    sage: Color(0xFF9DB8A4),
    muted: Color(0xFFA8B3A4),
    gold: Color(0xFFC9A86A),
    hairline: Color(0xFF3A453C),
    surface: Color(0xFF1B241D),
  );

  static _CardPaletteV39 of(bool dark) => dark ? _CardPaletteV39.dark : light;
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
enum SukoonAppTemplateV39 {
  cinema(
    id: 'cinema',
    kitId: 'cinema',
    labelAr: 'تطبيق سينما',
    appNameAr: 'سكون سينما',
    appNameEn: 'Sukoon Cinema',
    packageId: 'com.sukoon.cinema',
    descriptionAr:
        'سينما هادية بالعربي: مواعيد عرض ومقاعد بأسعار '
        'بالقرش المضبوط، وأفلام بتقييم مصدره معلن جنبه، '
        'وحجوزات دفتر مجموعها محسوب، من غير ادعاء حجز '
        'مؤكد أو ضمان إن الفيلم هيعجبك.',
    screenLabelsAr: <String>['مواعيد العرض', 'الأفلام', 'الحجوزات'],
    screenFiles: <String>[
      'lib/screens/showtimes_screen.dart',
      'lib/screens/films_screen.dart',
      'lib/screens/bookings_screen.dart',
    ],
    screenClasses: <String>['ShowtimesScreen', 'FilmsScreen', 'BookingsScreen'],
    domainFile: 'lib/domain/cinema_domain.dart',
  ),
  books(
    id: 'books',
    kitId: 'books',
    labelAr: 'تطبيق كتب',
    appNameAr: 'سكون كتب',
    appNameEn: 'Sukoon Books',
    packageId: 'com.sukoon.books',
    descriptionAr:
        'كتب هادية بالعربي: رف بتقدم قراءة بالألف المضبوط، '
        'وإعارة بمواعيد استحقاق بالأيام والمتأخر محسوب، '
        'وحصص أنواع مجموعها مية في المية، من غير ادعاء '
        'إشعار مكتبة.',
    screenLabelsAr: <String>['الرف', 'الإعارة', 'الأنواع'],
    screenFiles: <String>[
      'lib/screens/shelf_screen.dart',
      'lib/screens/loans_screen.dart',
      'lib/screens/genres_screen.dart',
    ],
    screenClasses: <String>['ShelfScreen', 'LoansScreen', 'GenresScreen'],
    domainFile: 'lib/domain/books_domain.dart',
  ),
  museums(
    id: 'museums',
    kitId: 'museums',
    labelAr: 'تطبيق متاحف',
    appNameAr: 'سكون متاحف',
    appNameEn: 'Sukoon Museums',
    packageId: 'com.sukoon.museums',
    descriptionAr:
        'متاحف هادية بالعربي: معروضات اتزارت بالألف '
        'المضبوط، وتذاكر دخول بموعد بأسعار بالقرش، وحصص '
        'فئات مجموعها مية في المية، من غير ادعاء دخول '
        'مضمون.',
    screenLabelsAr: <String>['المتاحف', 'المعروضات', 'التذاكر'],
    screenFiles: <String>[
      'lib/screens/museums_screen.dart',
      'lib/screens/exhibits_screen.dart',
      'lib/screens/tickets_screen.dart',
    ],
    screenClasses: <String>['MuseumsScreen', 'ExhibitsScreen', 'TicketsScreen'],
    domainFile: 'lib/domain/museums_domain.dart',
  );

  const SukoonAppTemplateV39({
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

  /// The v39 kit this template completes (same id by design).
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

  /// No v26 glass recipe kit honestly matches cinema, books,
  /// or museums, so these templates select none and ship
  /// ledger screens only — no kit under a false name.
  SukoonProjectKit? get kit => null;

  /// Whether the recipe enables the media-session bundle.
  /// None of the three ledgers plays media, so the template
  /// does not claim a media session it cannot run.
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

  static SukoonAppTemplateV39? byId(String id) {
    for (final SukoonAppTemplateV39 t in values) {
      if (t.id == id) return t;
    }
    return null;
  }
}

// 2. The twenty-seven-kit map -------------------------------------------------

/// One row of the kit map: an interactive kit, the release
/// that shipped it, and the full project template that
/// completes it (id + the release that shipped the template).
@immutable
class SukoonKitMapEntryV39 {
  const SukoonKitMapEntryV39({
    required this.kitId,
    required this.labelAr,
    required this.kitVersion,
    required this.templateId,
    required this.templateVersion,
  });

  /// Stable kit id (`health`, `finance`, `cinema`, …).
  final String kitId;
  final String labelAr;

  /// Release that shipped the interactive kit (`30.0.0` …).
  final String kitVersion;

  /// Template id in its catalogue, or null while a kit has
  /// no full project template yet. In v39 no entry is null.
  final String? templateId;

  /// Release that shipped the template, or null with
  /// [templateId].
  final String? templateVersion;

  bool get hasTemplate => templateId != null;

  /// True when this kit and its template both arrived in v39.
  bool get addedInV39 => kitVersion == sukoonTemplatesV39Version;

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
      other is SukoonKitMapEntryV39 &&
      other.kitId == kitId &&
      other.kitVersion == kitVersion &&
      other.templateId == templateId &&
      other.templateVersion == templateVersion;

  @override
  int get hashCode =>
      Object.hash(kitId, kitVersion, templateId, templateVersion);
}

/// The registry of all twenty-seven interactive kits and
/// their full project templates. The first twenty-four rows
/// are the v38 registry reused exactly
/// ([SukoonKitMapV38.entries] — the map v38 completed at
/// 24/24); the last three are the v39 culture kits, each
/// with its template in this release. Coverage is stated as
/// counts and exact permille, never as a rounded compliment.
abstract final class SukoonKitMapV39 {
  /// All twenty-seven kits in kit-release order (v30, v31,
  /// v32, v33, v35, v36, v37, v38, then the v39 three),
  /// each templated.
  static final List<SukoonKitMapEntryV39> entries =
      List<SukoonKitMapEntryV39>.unmodifiable(<SukoonKitMapEntryV39>[
        for (final SukoonKitMapEntryV38 e in SukoonKitMapV38.entries)
          SukoonKitMapEntryV39(
            kitId: e.kitId,
            labelAr: e.labelAr,
            kitVersion: e.kitVersion,
            templateId: e.templateId,
            templateVersion: e.templateVersion,
          ),
        const SukoonKitMapEntryV39(
          kitId: 'cinema',
          labelAr: 'السينما',
          kitVersion: sukoonTemplatesV39Version,
          templateId: 'cinema',
          templateVersion: sukoonTemplatesV39Version,
        ),
        const SukoonKitMapEntryV39(
          kitId: 'books',
          labelAr: 'الكتب',
          kitVersion: sukoonTemplatesV39Version,
          templateId: 'books',
          templateVersion: sukoonTemplatesV39Version,
        ),
        const SukoonKitMapEntryV39(
          kitId: 'museums',
          labelAr: 'المتاحف',
          kitVersion: sukoonTemplatesV39Version,
          templateId: 'museums',
          templateVersion: sukoonTemplatesV39Version,
        ),
      ]);

  static int get totalKits => entries.length;

  static int get templatedKits =>
      entries.where((SukoonKitMapEntryV39 e) => e.hasTemplate).length;

  static List<SukoonKitMapEntryV39> get missingTemplates => entries
      .where((SukoonKitMapEntryV39 e) => !e.hasTemplate)
      .toList(growable: false);

  /// True only when all twenty-seven kits have a full template.
  static bool get isComplete => totalKits == 27 && templatedKits == totalKits;

  /// Coverage in exact permille: 27 of 27 is 1000, stated
  /// plainly; a partial map would floor, never round up.
  static int get coveragePermille =>
      totalKits <= 0 ? 0 : templatedKits * 1000 ~/ totalKits;

  /// `27/27` — the form generated metadata declares.
  static String get coverageLabel => '$templatedKits/$totalKits';

  /// The coverage before v39, from the v38 registry itself:
  /// `24/24`. Generated metadata declares every figure.
  static String get previousCoverageLabel => SukoonKitMapV38.coverageLabel;

  /// The coverage before that, from the v38 registry's own
  /// history: `21/21`, also declared in generated metadata.
  static String get earlierCoverageLabel =>
      SukoonKitMapV38.previousCoverageLabel;

  /// The eighteen-kit map, `18/18`, kept in metadata so the
  /// inherited pre-publish layers still find it declared.
  static String get midCoverageLabel => SukoonKitMapV38.earlierCoverageLabel;

  /// The fifteen-kit map, `15/15`, kept for the same reason.
  static String get fifteenCoverageLabel => SukoonKitMapV38.midCoverageLabel;

  /// The first completed map, `12/12`, kept in metadata for
  /// the same reason.
  static String get earliestCoverageLabel =>
      SukoonKitMapV38.earliestCoverageLabel;

  static SukoonKitMapEntryV39? byKitId(String kitId) {
    for (final SukoonKitMapEntryV39 e in entries) {
      if (e.kitId == kitId) return e;
    }
    return null;
  }

  static String get summaryAr => isComplete
      ? 'خريطة الكيتس كاملة: $coverageLabel — السبعة وعشرين كيت '
            'كل واحد له قالب مشروع كامل، والسينما والكتب '
            'والمتاحف وصلوا في v39 بعد ما كانت '
            'الخريطة $previousCoverageLabel.'
      : 'خريطة الكيتس $coverageLabel: لسه '
            '${missingTemplates.map((SukoonKitMapEntryV39 e) => e.labelAr).join('، ')} '
            'من غير قالب كامل.';

  static Map<String, Object?> toJson() => <String, Object?>{
    'mapVersion': sukoonTemplatesV39Version,
    'totalKits': totalKits,
    'templatedKits': templatedKits,
    'coverage': coverageLabel,
    'previousCoverage': previousCoverageLabel,
    'earlierCoverage': earlierCoverageLabel,
    'midCoverage': midCoverageLabel,
    'fifteenCoverage': fifteenCoverageLabel,
    'earliestCoverage': earliestCoverageLabel,
    'coveragePermille': coveragePermille,
    'isComplete': isComplete,
    'entries': entries.map((SukoonKitMapEntryV39 e) => e.toJson()).toList(),
  };
}

// 3. Generated template project -----------------------------------------------

/// One generated v39 template: text files, real PNG icons,
/// and the deflate ZIP of the whole set under a root folder.
@immutable
class SukoonTemplateProjectV39 {
  SukoonTemplateProjectV39({
    required this.template,
    required this.spec,
    required Map<String, String> textFiles,
    required Map<String, Uint8List> iconPngs,
    required this.zipResult,
  }) : textFiles = Map<String, String>.unmodifiable(textFiles),
       iconPngs = Map<String, Uint8List>.unmodifiable(iconPngs);

  final SukoonAppTemplateV39 template;
  final SukoonProjectRecipeSpec spec;

  /// Path → text, in apply order (pubspec → code → domain →
  /// screens → tests → platform snippets → spec → docs).
  final Map<String, String> textFiles;

  /// Path → PNG bytes (Android mipmaps + 512 store icon).
  final Map<String, Uint8List> iconPngs;

  /// The whole project packed by the v28 deflate ZIP writer.
  final SukoonDeflateZipResult zipResult;

  Uint8List get zipBytes => zipResult.zipBytes;
  String get zipFileName => '${spec.dartPackageName}-sukoon-v39.zip';
  int get fileCount => textFiles.length + iconPngs.length;

  int get totalTextBytes => textFiles.values.fold<int>(
    0,
    (int sum, String t) => sum + utf8.encode(t).length,
  );

  String get summaryAr =>
      'قالب ${template.labelAr} «${spec.appNameAr}»: $fileCount ملف '
      '(${textFiles.length} نصي و${iconPngs.length} أيقونة PNG)، '
      'ثلاث شاشات دفترية وملف دومين ${template.domainFile}، '
      'وسكون مثبّتة على $sukoonTemplatesV39GitRef، وخريطة '
      'الكيتس ${SukoonKitMapV39.coverageLabel}. '
      '${zipResult.summaryAr}.';

  /// Runs the v39 pre-publish check over this exact file set.
  SukoonPrePublishReportV39 prePublish() =>
      SukoonPrePublishCheckV39.checkTemplate(this);

  /// The APK smoke plan for this project (commands only;
  /// running them is the caller's step, recorded in a result).
  SukoonApkSmokePlanV39 get smokePlan => SukoonApkSmokePlanV39.forProject(this);
}

/// Generates [SukoonTemplateProjectV39]s. Deterministic and
/// side-effect free, exactly like the v29–v38 generators:
/// writing files, `flutter create`, and compiling are the
/// caller's steps.
class SukoonTemplatesV39 {
  const SukoonTemplatesV39._();

  static SukoonTemplateProjectV39 generateCinema({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV39.cinema, spec: spec);

  static SukoonTemplateProjectV39 generateBooks({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV39.books, spec: spec);

  static SukoonTemplateProjectV39 generateMuseums({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV39.museums, spec: spec);

  static List<SukoonTemplateProjectV39> generateAll() =>
      <SukoonTemplateProjectV39>[
        for (final SukoonAppTemplateV39 t in SukoonAppTemplateV39.values)
          generate(t),
      ];

  static SukoonTemplateProjectV39 generate(
    SukoonAppTemplateV39 template, {
    SukoonProjectRecipeSpec? spec,
  }) {
    final SukoonProjectRecipeSpec effective = spec ?? template.recipe;
    effective.validate();

    // Base file set from the v26 generator, re-pinned to
    // v39.0.0 the same way v29–v38 re-pinned to their refs.
    // main.dart, the widget test and the README are replaced
    // below; domain, screens and the domain test are added.
    final SukoonGeneratedProject base =
        SukoonFlutterProjectGenerator.generateFrom(effective);
    final Map<String, String> files = <String, String>{
      for (final MapEntry<String, String> e in base.files.entries)
        e.key: e.value
            .replaceAll('v26.0.0', sukoonTemplatesV39GitRef)
            .replaceAll('26.0.0', sukoonTemplatesV39Version),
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
        '${const JsonEncoder.withIndent('  ').convert(<String, Object?>{'template': template.id, 'kitId': template.kitId, 'labelAr': template.labelAr, 'sukoonVersion': sukoonTemplatesV39Version, 'sukoonGitRef': sukoonTemplatesV39GitRef, 'domainFile': template.domainFile, 'screens': template.screenFiles, 'appNameAr': effective.appNameAr, 'packageId': effective.packageId, 'kitMapCoverage': SukoonKitMapV39.coverageLabel, 'previousKitMapCoverage': SukoonKitMapV39.previousCoverageLabel, 'earlierKitMapCoverage': SukoonKitMapV39.earlierCoverageLabel, 'midKitMapCoverage': SukoonKitMapV39.midCoverageLabel, 'fifteenKitMapCoverage': SukoonKitMapV39.fifteenCoverageLabel, 'earliestKitMapCoverage': SukoonKitMapV39.earliestCoverageLabel})}\n';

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
    return SukoonTemplateProjectV39(
      template: template,
      spec: effective,
      textFiles: files,
      iconPngs: icons,
      zipResult: zip,
    );
  }

  static String _fill(
    String source,
    SukoonAppTemplateV39 template,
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
    SukoonAppTemplateV39 template,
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
// __APP_AR__ — تطبيق مولّد من قالب سكون UI v39.0.0.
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

const Map<SukoonAppTemplateV39, String> _domainTemplates =
    <SukoonAppTemplateV39, String>{
      SukoonAppTemplateV39.cinema: _cinemaDomainTemplate,
      SukoonAppTemplateV39.books: _booksDomainTemplate,
      SukoonAppTemplateV39.museums: _museumsDomainTemplate,
    };

const String _cinemaDomainTemplate = r'''
// دومين السينما: مواعيد عرض بمقاعد معلنة وأسعار مقاعد
// بالقرش الكامل، وإشغال بالألف المضبوط، وحصص أنواع
// بأكبر باقي مجموعها 10000، وتقييم بمصدر معلن. حسابات
// نقية بأعداد صحيحة من غير أي ويدجت. البيانات تجريبية
// (CinemaSample) لحد ما تربط بياناتك الحقيقية.

/// تنبيه الصدق: المواعيد والأسعار والمقاعد كما أعلنها
/// المضيف، والتقييم رقم من مصدره المعلن ومش ضمان إن
/// الفيلم هيعجبك، والدفتر مش بيحجز ومش بيدفع.
const String cinemaHonestyAr =
    'تنبيه صريح: مواعيد العرض وأسعار المقاعد والمقاعد '
    'المحجوزة دي كما أعلنها المضيف وقت التسجيل، والتقييم '
    'رقم من مصدره المعلن جنبه ومش ضمان إن الفيلم هيعجبك. '
    'الدفتر ده مش بيحجز ومش بيدفع ومش بيأكد مقعد؛ الحجز '
    'والدفع والتأكيد مسؤولية خدمة السينما أو المضيف.';

class FilmRecord {
  const FilmRecord({
    required this.id,
    required this.titleAr,
    required this.genre,
    required this.runtimeMinutes,
    required this.ratingPermille,
    required this.ratingSourceAr,
  });

  final String id;
  final String titleAr;
  final String genre;
  final int runtimeMinutes;
  final int ratingPermille;
  final String ratingSourceAr;
}

class ShowtimeRecord {
  const ShowtimeRecord({
    required this.id,
    required this.filmId,
    required this.hallAr,
    required this.startMinuteOfDay,
    required this.seatPricePiastres,
    required this.totalSeats,
    required this.declaredBookedSeats,
  });

  final String id;
  final String filmId;
  final String hallAr;
  final int startMinuteOfDay;
  final int seatPricePiastres;
  final int totalSeats;
  final int declaredBookedSeats;

  int get occupancyPermille => CinemaMath.permille(
    declaredBookedSeats,
    totalSeats,
  );
}

class SeatBookingRecord {
  const SeatBookingRecord({
    required this.id,
    required this.showtimeId,
    required this.seats,
  });

  final String id;
  final String showtimeId;
  final int seats;
}

abstract final class CinemaMath {
  static const List<String> genres = <String>[
    'drama',
    'comedy',
    'scienceFiction',
    'documentary',
    'other',
  ];

  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  static String formatPermille(int permille) {
    final int whole = permille ~/ 10;
    final int tenth = permille % 10;
    return tenth == 0 ? '$whole٪' : '$whole.$tenth٪';
  }

  static List<int> basisPointShares(List<int> weights) {
    final int total = weights.fold<int>(0, (int a, int b) => a + b);
    if (total <= 0) return List<int>.filled(weights.length, 0);
    final List<int> shares = <int>[
      for (final int w in weights) w * 10000 ~/ total,
    ];
    int rest = 10000 - shares.fold<int>(0, (int a, int b) => a + b);
    final List<int> order = List<int>.generate(weights.length, (int i) => i)
      ..sort((int a, int b) {
        final int ra = weights[a] * 10000 % total;
        final int rb = weights[b] * 10000 % total;
        return rb != ra ? rb.compareTo(ra) : a.compareTo(b);
      });
    for (final int i in order) {
      if (rest <= 0) break;
      shares[i]++;
      rest--;
    }
    return shares;
  }

  static int averageRatingPermille(List<FilmRecord> films) => films.isEmpty
      ? 0
      : films.fold<int>(0, (int s, FilmRecord f) => s + f.ratingPermille) ~/
            films.length;

  static int totalSeats(List<ShowtimeRecord> showtimes) =>
      showtimes.fold<int>(0, (int s, ShowtimeRecord e) => s + e.totalSeats);

  static int declaredBookedSeats(List<ShowtimeRecord> showtimes) =>
      showtimes.fold<int>(
        0,
        (int s, ShowtimeRecord e) => s + e.declaredBookedSeats,
      );

  static int occupancyPermille(List<ShowtimeRecord> showtimes) => permille(
    declaredBookedSeats(showtimes),
    totalSeats(showtimes),
  );

  static int mySeatsFor(List<SeatBookingRecord> bookings, String showtimeId) =>
      bookings
          .where((SeatBookingRecord b) => b.showtimeId == showtimeId)
          .fold<int>(0, (int s, SeatBookingRecord b) => s + b.seats);

  static int remainingSeatsFor(
    List<ShowtimeRecord> showtimes,
    List<SeatBookingRecord> bookings,
    String showtimeId,
  ) {
    for (final ShowtimeRecord s in showtimes) {
      if (s.id == showtimeId) {
        return s.totalSeats -
            s.declaredBookedSeats -
            mySeatsFor(bookings, showtimeId);
      }
    }
    return 0;
  }

  static int bookingTotalPiastres(
    List<ShowtimeRecord> showtimes,
    SeatBookingRecord booking,
  ) {
    for (final ShowtimeRecord s in showtimes) {
      if (s.id == booking.showtimeId) {
        return booking.seats * s.seatPricePiastres;
      }
    }
    return 0;
  }

  static int bookingsTotalPiastres(
    List<ShowtimeRecord> showtimes,
    List<SeatBookingRecord> bookings,
  ) => bookings.fold<int>(
    0,
    (int s, SeatBookingRecord b) => s + bookingTotalPiastres(showtimes, b),
  );

  static int genreDeclaredBookedSeats(
    List<FilmRecord> films,
    List<ShowtimeRecord> showtimes,
    String genre,
  ) {
    final Set<String> ids = <String>{
      for (final FilmRecord f in films)
        if (f.genre == genre) f.id,
    };
    return showtimes
        .where((ShowtimeRecord s) => ids.contains(s.filmId))
        .fold<int>(0, (int s, ShowtimeRecord e) => s + e.declaredBookedSeats);
  }

  static List<int> genreShareBasisPoints(
    List<FilmRecord> films,
    List<ShowtimeRecord> showtimes,
  ) => basisPointShares(<int>[
    for (final String g in genres)
      genreDeclaredBookedSeats(films, showtimes, g),
  ]);
}

abstract final class CinemaSample {
  static const List<FilmRecord> films = <FilmRecord>[
    FilmRecord(
      id: 'f1',
      titleAr: 'نهر المدينة',
      genre: 'drama',
      runtimeMinutes: 118,
      ratingPermille: 860,
      ratingSourceAr: 'تقييم جمهور أعلنه المضيف',
    ),
    FilmRecord(
      id: 'f2',
      titleAr: 'ضحكة الحارة',
      genre: 'comedy',
      runtimeMinutes: 96,
      ratingPermille: 790,
      ratingSourceAr: 'تقييم جمهور أعلنه المضيف',
    ),
    FilmRecord(
      id: 'f3',
      titleAr: 'مدار أخير',
      genre: 'scienceFiction',
      runtimeMinutes: 132,
      ratingPermille: 910,
      ratingSourceAr: 'متوسط نقاد أعلنه المضيف',
    ),
    FilmRecord(
      id: 'f4',
      titleAr: 'أرشيف الصور',
      genre: 'documentary',
      runtimeMinutes: 84,
      ratingPermille: 840,
      ratingSourceAr: 'تقييم جمهور أعلنه المضيف',
    ),
  ];

  static const List<ShowtimeRecord> showtimes = <ShowtimeRecord>[
    ShowtimeRecord(
      id: 's1',
      filmId: 'f1',
      hallAr: 'قاعة ١',
      startMinuteOfDay: 1170,
      seatPricePiastres: 15000,
      totalSeats: 120,
      declaredBookedSeats: 84,
    ),
    ShowtimeRecord(
      id: 's2',
      filmId: 'f1',
      hallAr: 'قاعة ١',
      startMinuteOfDay: 1320,
      seatPricePiastres: 18000,
      totalSeats: 120,
      declaredBookedSeats: 102,
    ),
    ShowtimeRecord(
      id: 's3',
      filmId: 'f2',
      hallAr: 'قاعة ٢',
      startMinuteOfDay: 1035,
      seatPricePiastres: 12000,
      totalSeats: 100,
      declaredBookedSeats: 55,
    ),
    ShowtimeRecord(
      id: 's4',
      filmId: 'f3',
      hallAr: 'قاعة الشاشة الكبيرة',
      startMinuteOfDay: 1245,
      seatPricePiastres: 25000,
      totalSeats: 80,
      declaredBookedSeats: 72,
    ),
    ShowtimeRecord(
      id: 's5',
      filmId: 'f4',
      hallAr: 'قاعة ٣',
      startMinuteOfDay: 960,
      seatPricePiastres: 10000,
      totalSeats: 60,
      declaredBookedSeats: 21,
    ),
    ShowtimeRecord(
      id: 's6',
      filmId: 'f2',
      hallAr: 'قاعة ٢',
      startMinuteOfDay: 1290,
      seatPricePiastres: 15000,
      totalSeats: 100,
      declaredBookedSeats: 88,
    ),
  ];

  static const List<SeatBookingRecord> bookings = <SeatBookingRecord>[
    SeatBookingRecord(id: 'b1', showtimeId: 's1', seats: 2),
    SeatBookingRecord(id: 'b2', showtimeId: 's4', seats: 3),
    SeatBookingRecord(id: 'b3', showtimeId: 's3', seats: 4),
  ];
}
''';

const String _booksDomainTemplate = r'''
// دومين الكتب: رف بصفحات كاملة ومقروءة وتقدم قراءة
// بالألف المضبوط، وحصص أنواع بأكبر باقي مجموعها 10000،
// وإعارة بمواعيد استحقاق بالأيام والمتأخر محسوب بالضبط.
// حسابات نقية بأعداد صحيحة من غير أي ويدجت. البيانات
// تجريبية (BooksSample) لحد ما تربط رفك الحقيقي.

/// تنبيه الصدق: التقدم والمواعيد مسجلة في الدفتر ده بس،
/// مش إشعار مكتبة ومش حكم على فهم أو سرعة قراءة.
const String booksHonestyAr =
    'تنبيه صريح: تقدم القراءة ومواعيد استحقاق الإعارة دي '
    'صفحات وتواريخ مسجلة في الدفتر ده بس، مش إشعار مكتبة '
    'ومش حكم على فهم أو سرعة قراءة. أي غرامة أو تجديد أو '
    'حجز عند مكتبة حقيقية مسؤولية نظامها وقواعدها المعلنة.';

const int booksDueSoonDays = 3;

class BookRecord {
  const BookRecord({
    required this.id,
    required this.titleAr,
    required this.authorAr,
    required this.genre,
    required this.shelfAr,
    required this.totalPages,
    required this.readPages,
  });

  final String id;
  final String titleAr;
  final String authorAr;
  final String genre;
  final String shelfAr;
  final int totalPages;
  final int readPages;

  int get progressPermille => BooksMath.permille(readPages, totalPages);
  bool get finished => readPages >= totalPages;
}

class BookLoanRecord {
  const BookLoanRecord({
    required this.id,
    required this.bookId,
    required this.borrowerAr,
    required this.lentDaysAgo,
    required this.dueInDays,
    required this.returned,
  });

  final String id;
  final String bookId;
  final String borrowerAr;
  final int lentDaysAgo;
  final int dueInDays;
  final bool returned;

  bool get active => !returned;
  bool get overdue => active && dueInDays < 0;
  bool get dueSoon =>
      active && dueInDays >= 0 && dueInDays <= booksDueSoonDays;
}

abstract final class BooksMath {
  static const List<String> genres = <String>[
    'fiction',
    'history',
    'science',
    'poetry',
    'children',
    'other',
  ];

  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  static String formatPermille(int permille) {
    final int whole = permille ~/ 10;
    final int tenth = permille % 10;
    return tenth == 0 ? '$whole٪' : '$whole.$tenth٪';
  }

  static List<int> basisPointShares(List<int> weights) {
    final int total = weights.fold<int>(0, (int a, int b) => a + b);
    if (total <= 0) return List<int>.filled(weights.length, 0);
    final List<int> shares = <int>[
      for (final int w in weights) w * 10000 ~/ total,
    ];
    int rest = 10000 - shares.fold<int>(0, (int a, int b) => a + b);
    final List<int> order = List<int>.generate(weights.length, (int i) => i)
      ..sort((int a, int b) {
        final int ra = weights[a] * 10000 % total;
        final int rb = weights[b] * 10000 % total;
        return rb != ra ? rb.compareTo(ra) : a.compareTo(b);
      });
    for (final int i in order) {
      if (rest <= 0) break;
      shares[i]++;
      rest--;
    }
    return shares;
  }

  static int totalPages(List<BookRecord> books) =>
      books.fold<int>(0, (int s, BookRecord b) => s + b.totalPages);

  static int readPages(List<BookRecord> books) =>
      books.fold<int>(0, (int s, BookRecord b) => s + b.readPages);

  static int progressPermille(List<BookRecord> books) =>
      permille(readPages(books), totalPages(books));

  static int finishedCount(List<BookRecord> books) =>
      books.where((BookRecord b) => b.finished).length;

  static int activeLoanCount(List<BookLoanRecord> loans) =>
      loans.where((BookLoanRecord l) => l.active).length;

  static int overdueLoanCount(List<BookLoanRecord> loans) =>
      loans.where((BookLoanRecord l) => l.overdue).length;

  static int dueSoonLoanCount(List<BookLoanRecord> loans) =>
      loans.where((BookLoanRecord l) => l.dueSoon).length;

  static int goalPermille(int todayPages, int dailyGoalPages) =>
      permille(todayPages, dailyGoalPages);

  static int genreTotalPages(List<BookRecord> books, String genre) => books
      .where((BookRecord b) => b.genre == genre)
      .fold<int>(0, (int s, BookRecord b) => s + b.totalPages);

  static List<int> genreShareBasisPoints(List<BookRecord> books) =>
      basisPointShares(<int>[
        for (final String g in genres) genreTotalPages(books, g),
      ]);
}

abstract final class BooksSample {
  static const int dailyGoalPages = 30;
  static const int todayPages = 24;

  static const List<BookRecord> books = <BookRecord>[
    BookRecord(
      id: 'k1',
      titleAr: 'رواية النيل',
      authorAr: 'ليلى حسن',
      genre: 'fiction',
      shelfAr: 'رف الروايات',
      totalPages: 320,
      readPages: 208,
    ),
    BookRecord(
      id: 'k2',
      titleAr: 'تاريخ المدن',
      authorAr: 'عمر فاروق',
      genre: 'history',
      shelfAr: 'رف التاريخ',
      totalPages: 450,
      readPages: 450,
    ),
    BookRecord(
      id: 'k3',
      titleAr: 'فيزياء هادية',
      authorAr: 'سارة نبيل',
      genre: 'science',
      shelfAr: 'رف العلوم',
      totalPages: 280,
      readPages: 70,
    ),
    BookRecord(
      id: 'k4',
      titleAr: 'ديوان الميناء',
      authorAr: 'يوسف رامي',
      genre: 'poetry',
      shelfAr: 'رف الشعر',
      totalPages: 120,
      readPages: 96,
    ),
    BookRecord(
      id: 'k5',
      titleAr: 'حكايات قبل النوم',
      authorAr: 'منى سامي',
      genre: 'children',
      shelfAr: 'رف الأطفال',
      totalPages: 80,
      readPages: 80,
    ),
    BookRecord(
      id: 'k6',
      titleAr: 'خرائط قديمة',
      authorAr: 'كريم عادل',
      genre: 'history',
      shelfAr: 'رف التاريخ',
      totalPages: 200,
      readPages: 40,
    ),
  ];

  static const List<BookLoanRecord> loans = <BookLoanRecord>[
    BookLoanRecord(
      id: 'l1',
      bookId: 'k6',
      borrowerAr: 'سارة',
      lentDaysAgo: 12,
      dueInDays: -2,
      returned: false,
    ),
    BookLoanRecord(
      id: 'l2',
      bookId: 'k4',
      borrowerAr: 'عمر',
      lentDaysAgo: 5,
      dueInDays: 3,
      returned: false,
    ),
    BookLoanRecord(
      id: 'l3',
      bookId: 'k5',
      borrowerAr: 'منى',
      lentDaysAgo: 20,
      dueInDays: -6,
      returned: true,
    ),
  ];
}
''';

const String _museumsDomainTemplate = r'''
// دومين المتاحف: معروضات اتزارت بالألف المضبوط، وتذاكر
// دخول بموعد بأسعار بالقرش الكامل مجموعها للمسجلة بس،
// وحصص فئات بأكبر باقي مجموعها 10000. حسابات نقية
// بأعداد صحيحة من غير أي ويدجت. البيانات تجريبية
// (MuseumsSample) لحد ما تربط زياراتك الحقيقية.

/// تنبيه الصدق: المواعيد والأسعار كما أعلنها المضيف،
/// والدفتر مش تذكرة مؤكدة ومش ضمان دخول.
const String museumsHonestyAr =
    'تنبيه صريح: مواعيد الدخول وأسعار التذاكر دي كما '
    'أعلنها المضيف وقت التسجيل، والدفتر ده مش تذكرة مؤكدة '
    'ومش ضمان دخول ومش بيحجز ومش بيدفع. التأكيد والدخول '
    'مسؤولية المتحف أو خدمة الحجز وقواعدها المعلنة، '
    'والمعروضات اللي اتزارت مسجلة هنا بس.';

class MuseumRecord {
  const MuseumRecord({
    required this.id,
    required this.nameAr,
    required this.cityAr,
  });

  final String id;
  final String nameAr;
  final String cityAr;
}

class ExhibitRecord {
  const ExhibitRecord({
    required this.id,
    required this.museumId,
    required this.titleAr,
    required this.hallAr,
    required this.category,
    required this.suggestedMinutes,
    required this.visited,
  });

  final String id;
  final String museumId;
  final String titleAr;
  final String hallAr;
  final String category;
  final int suggestedMinutes;
  final bool visited;
}

class MuseumTicketRecord {
  const MuseumTicketRecord({
    required this.id,
    required this.museumId,
    required this.inDays,
    required this.entryMinuteOfDay,
    required this.visitors,
    required this.pricePerVisitorPiastres,
    required this.status,
  });

  final String id;
  final String museumId;
  final int inDays;
  final int entryMinuteOfDay;
  final int visitors;
  final int pricePerVisitorPiastres;
  final String status;

  int get totalPiastres => visitors * pricePerVisitorPiastres;
  bool get isBooked => status == 'booked';
}

abstract final class MuseumsMath {
  static const List<String> categories = <String>[
    'maps',
    'crafts',
    'photos',
    'maritime',
    'documents',
    'other',
  ];

  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  static String formatPermille(int permille) {
    final int whole = permille ~/ 10;
    final int tenth = permille % 10;
    return tenth == 0 ? '$whole٪' : '$whole.$tenth٪';
  }

  static List<int> basisPointShares(List<int> weights) {
    final int total = weights.fold<int>(0, (int a, int b) => a + b);
    if (total <= 0) return List<int>.filled(weights.length, 0);
    final List<int> shares = <int>[
      for (final int w in weights) w * 10000 ~/ total,
    ];
    int rest = 10000 - shares.fold<int>(0, (int a, int b) => a + b);
    final List<int> order = List<int>.generate(weights.length, (int i) => i)
      ..sort((int a, int b) {
        final int ra = weights[a] * 10000 % total;
        final int rb = weights[b] * 10000 % total;
        return rb != ra ? rb.compareTo(ra) : a.compareTo(b);
      });
    for (final int i in order) {
      if (rest <= 0) break;
      shares[i]++;
      rest--;
    }
    return shares;
  }

  static int visitedCount(List<ExhibitRecord> exhibits) =>
      exhibits.where((ExhibitRecord e) => e.visited).length;

  static int visitedPermille(List<ExhibitRecord> exhibits) =>
      permille(visitedCount(exhibits), exhibits.length);

  static int visitedPermilleFor(
    List<ExhibitRecord> exhibits,
    String museumId,
  ) {
    final List<ExhibitRecord> mine = exhibits
        .where((ExhibitRecord e) => e.museumId == museumId)
        .toList();
    return permille(visitedCount(mine), mine.length);
  }

  static int remainingSuggestedMinutes(List<ExhibitRecord> exhibits) =>
      exhibits
          .where((ExhibitRecord e) => !e.visited)
          .fold<int>(0, (int s, ExhibitRecord e) => s + e.suggestedMinutes);

  static int bookedTicketsTotalPiastres(List<MuseumTicketRecord> tickets) =>
      tickets
          .where((MuseumTicketRecord t) => t.isBooked)
          .fold<int>(0, (int s, MuseumTicketRecord t) => s + t.totalPiastres);

  static int bookedVisitorCount(List<MuseumTicketRecord> tickets) => tickets
      .where((MuseumTicketRecord t) => t.isBooked)
      .fold<int>(0, (int s, MuseumTicketRecord t) => s + t.visitors);

  static int categoryExhibitCount(
    List<ExhibitRecord> exhibits,
    String category,
  ) => exhibits.where((ExhibitRecord e) => e.category == category).length;

  static List<int> categoryShareBasisPoints(List<ExhibitRecord> exhibits) =>
      basisPointShares(<int>[
        for (final String c in categories)
          categoryExhibitCount(exhibits, c),
      ]);
}

abstract final class MuseumsSample {
  static const List<MuseumRecord> museums = <MuseumRecord>[
    MuseumRecord(id: 'm1', nameAr: 'متحف المدينة', cityAr: 'القاهرة'),
    MuseumRecord(id: 'm2', nameAr: 'متحف البحر', cityAr: 'إسكندرية'),
    MuseumRecord(id: 'm3', nameAr: 'بيت الأرشيف', cityAr: 'الجيزة'),
  ];

  static const List<ExhibitRecord> exhibits = <ExhibitRecord>[
    ExhibitRecord(
      id: 'e1',
      museumId: 'm1',
      titleAr: 'قاعة الخرائط',
      hallAr: 'القاعة الأولى',
      category: 'maps',
      suggestedMinutes: 35,
      visited: true,
    ),
    ExhibitRecord(
      id: 'e2',
      museumId: 'm1',
      titleAr: 'أواني النيل',
      hallAr: 'القاعة الثانية',
      category: 'crafts',
      suggestedMinutes: 25,
      visited: true,
    ),
    ExhibitRecord(
      id: 'e3',
      museumId: 'm1',
      titleAr: 'صور السوق',
      hallAr: 'القاعة الثالثة',
      category: 'photos',
      suggestedMinutes: 30,
      visited: false,
    ),
    ExhibitRecord(
      id: 'e4',
      museumId: 'm1',
      titleAr: 'حرف الورش',
      hallAr: 'القاعة الرابعة',
      category: 'crafts',
      suggestedMinutes: 40,
      visited: false,
    ),
    ExhibitRecord(
      id: 'e5',
      museumId: 'm2',
      titleAr: 'منارة قديمة',
      hallAr: 'قاعة البحر',
      category: 'maritime',
      suggestedMinutes: 20,
      visited: true,
    ),
    ExhibitRecord(
      id: 'e6',
      museumId: 'm2',
      titleAr: 'شباك الصيادين',
      hallAr: 'قاعة البحر',
      category: 'maritime',
      suggestedMinutes: 25,
      visited: false,
    ),
    ExhibitRecord(
      id: 'e7',
      museumId: 'm3',
      titleAr: 'رسائل مكتوبة',
      hallAr: 'قاعة الأرشيف',
      category: 'documents',
      suggestedMinutes: 15,
      visited: true,
    ),
    ExhibitRecord(
      id: 'e8',
      museumId: 'm3',
      titleAr: 'أختام المدينة',
      hallAr: 'قاعة الأرشيف',
      category: 'documents',
      suggestedMinutes: 20,
      visited: false,
    ),
  ];

  static const List<MuseumTicketRecord> tickets = <MuseumTicketRecord>[
    MuseumTicketRecord(
      id: 't1',
      museumId: 'm1',
      inDays: 2,
      entryMinuteOfDay: 600,
      visitors: 2,
      pricePerVisitorPiastres: 8000,
      status: 'booked',
    ),
    MuseumTicketRecord(
      id: 't2',
      museumId: 'm2',
      inDays: 5,
      entryMinuteOfDay: 690,
      visitors: 3,
      pricePerVisitorPiastres: 6000,
      status: 'booked',
    ),
    MuseumTicketRecord(
      id: 't3',
      museumId: 'm3',
      inDays: 0,
      entryMinuteOfDay: 540,
      visitors: 1,
      pricePerVisitorPiastres: 5000,
      status: 'used',
    ),
    MuseumTicketRecord(
      id: 't4',
      museumId: 'm1',
      inDays: 3,
      entryMinuteOfDay: 660,
      visitors: 2,
      pricePerVisitorPiastres: 8000,
      status: 'cancelled',
    ),
  ];
}
''';

const Map<SukoonAppTemplateV39, List<String>> _screenTemplates =
    <SukoonAppTemplateV39, List<String>>{
      SukoonAppTemplateV39.cinema: <String>[
        _showtimesScreenTemplate,
        _filmsScreenTemplate,
        _bookingsScreenTemplate,
      ],
      SukoonAppTemplateV39.books: <String>[
        _shelfScreenTemplate,
        _loansScreenTemplate,
        _genresScreenTemplate,
      ],
      SukoonAppTemplateV39.museums: <String>[
        _museumsScreenTemplate,
        _exhibitsScreenTemplate,
        _ticketsScreenTemplate,
      ],
    };

const String _showtimesScreenTemplate = r'''
// مواعيد عرض السينما: كل موعد سطر بمقاعده المعلنة وسعر
// المقعد بالقرش. البيانات تجريبية (CinemaSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/cinema_domain.dart';

class ShowtimesScreen extends StatelessWidget {
  const ShowtimesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<ShowtimeRecord> showtimes = CinemaSample.showtimes;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · مواعيد العرض',
              title: '${CinemaSample.showtimes.length} مواعيد عرض مسجلة',
              lede: 'إشغال معلن ${CinemaMath.formatPermille(CinemaMath.occupancyPermille(CinemaSample.showtimes))} '
                  'من ${CinemaMath.totalSeats(CinemaSample.showtimes)} مقعد. بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < showtimes.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: '${showtimes[i].hallAr} · ${showtimes[i].startMinuteOfDay ~/ 60}:${(showtimes[i].startMinuteOfDay % 60).toString().padLeft(2, '0')}',
                value: 'مقعد ${showtimes[i].seatPricePiastres} قرش',
                note: 'محجوز معلن ${showtimes[i].declaredBookedSeats} من '
                    '${showtimes[i].totalSeats} '
                    '(${CinemaMath.formatPermille(showtimes[i].occupancyPermille)})',
                showHairline: i + 1 < showtimes.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _filmsScreenTemplate = r'''
// أفلام السينما: التقييم بمصدره المعلن جنبه، ومش ضمان.
// البيانات تجريبية (CinemaSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/cinema_domain.dart';

class FilmsScreen extends StatelessWidget {
  const FilmsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<FilmRecord> films = CinemaSample.films;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الأفلام',
              title: '${CinemaSample.films.length} أفلام بتقييم معلن',
              lede: 'متوسط التقييم المعلن ${CinemaMath.averageRatingPermille(CinemaSample.films)} بالألف من عشرة، '
                  'وكل رقم مصدره مكتوب جنبه. بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < films.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: films[i].titleAr,
                value: '${films[i].ratingPermille} بالألف',
                note: '${films[i].runtimeMinutes} دقيقة · المصدر المعلن: '
                    '${films[i].ratingSourceAr}',
                showHairline: i + 1 < films.length,
              ),
            const SizedBox(height: 20),
            const Text(
              cinemaHonestyAr,
              style: TextStyle(height: 1.8),
            ),
          ],
        ),
      ),
    );
  }
}
''';

const String _bookingsScreenTemplate = r'''
// حجوزات مقاعد السينما في الدفتر: المجموع بالقرش
// المضبوط. البيانات تجريبية (CinemaSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/cinema_domain.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<SeatBookingRecord> bookings = CinemaSample.bookings;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الحجوزات',
              title: 'حجوزات الدفتر ${CinemaMath.bookingsTotalPiastres(CinemaSample.showtimes, CinemaSample.bookings)} قرش',
              lede: '${CinemaSample.bookings.length} حجوزات مسجلة، والتأكيد عند خدمة السينما. بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < bookings.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: 'حجز ${bookings[i].seats} مقاعد',
                value: '${CinemaMath.bookingTotalPiastres(CinemaSample.showtimes, bookings[i])} قرش',
                note: 'باقي على المعلن في موعده '
                    '${CinemaMath.remainingSeatsFor(CinemaSample.showtimes, bookings, bookings[i].showtimeId)} مقعد',
                showHairline: i + 1 < bookings.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _shelfScreenTemplate = r'''
// رف الكتب: تقدم كل كتاب بالألف المضبوط. البيانات
// تجريبية (BooksSample) لحد ما تربط رفك الحقيقي.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/books_domain.dart';

class ShelfScreen extends StatelessWidget {
  const ShelfScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<BookRecord> books = BooksSample.books;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الرف',
              title: 'اتقرا ${BooksMath.readPages(BooksSample.books)} من ${BooksMath.totalPages(BooksSample.books)} صفحة',
              lede: 'تقدم الرف ${BooksMath.formatPermille(BooksMath.progressPermille(BooksSample.books))} '
                  'وهدف النهارده ${BooksSample.todayPages} من ${BooksSample.dailyGoalPages} صفحة. بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < books.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: books[i].titleAr,
                value: '${books[i].readPages} من ${books[i].totalPages}',
                note: '${books[i].authorAr} · ${books[i].shelfAr} · '
                    '${BooksMath.formatPermille(books[i].progressPermille)}',
                showHairline: i + 1 < books.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _loansScreenTemplate = r'''
// إعارة الكتب: مواعيد الاستحقاق بالأيام والمتأخر محسوب
// وتنبيه الصدق بالحرف. البيانات تجريبية (BooksSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/books_domain.dart';

class LoansScreen extends StatelessWidget {
  const LoansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<BookLoanRecord> loans = BooksSample.loans;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الإعارة',
              title: 'إعارة نشطة ${BooksMath.activeLoanCount(BooksSample.loans)} منها متأخر ${BooksMath.overdueLoanCount(BooksSample.loans)}',
              lede: 'قرب استحقاقها ${BooksMath.dueSoonLoanCount(BooksSample.loans)}، والمواعيد مسجلة في الدفتر بس. بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < loans.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: 'عند ${loans[i].borrowerAr}',
                value: loans[i].returned ? 'رجع' : 'استحقاق بعد ${loans[i].dueInDays} أيام',
                note: 'من ${loans[i].lentDaysAgo} أيام'
                    '${loans[i].overdue ? ' · متأخر' : ''}',
                showHairline: i + 1 < loans.length,
              ),
            const SizedBox(height: 20),
            const Text(
              booksHonestyAr,
              style: TextStyle(height: 1.8),
            ),
          ],
        ),
      ),
    );
  }
}
''';

const String _genresScreenTemplate = r'''
// أنواع كتب الرف: صفحات كل نوع وحصته، والمجموع مية في
// المية بالضبط. البيانات تجريبية (BooksSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/books_domain.dart';

class GenresScreen extends StatelessWidget {
  const GenresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<BookRecord> books = BooksSample.books;
    final List<int> shares = BooksMath.genreShareBasisPoints(books);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الأنواع',
              title: 'توزيع ${BooksMath.totalPages(BooksSample.books)} صفحة',
              lede: 'حصص الأنواع بأكبر باقي ومجموعها مية في المية بالضبط. بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < BooksMath.genres.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: BooksMath.genres[i],
                value: '${shares[i] / 100}٪',
                note: '${BooksMath.genreTotalPages(books, BooksMath.genres[i])} صفحة على الرف',
                showHairline: i + 1 < BooksMath.genres.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _museumsScreenTemplate = r'''
// متاحف الدفتر: كل متحف سطر بمعروضاته اللي اتزارت
// بالألف. البيانات تجريبية (MuseumsSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/museums_domain.dart';

class MuseumsScreen extends StatelessWidget {
  const MuseumsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<MuseumRecord> museums = MuseumsSample.museums;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · المتاحف',
              title: '${MuseumsSample.museums.length} متاحف في الدفتر',
              lede: 'اتزار ${MuseumsMath.formatPermille(MuseumsMath.visitedPermille(MuseumsSample.exhibits))} '
                  'من المعروضات المسجلة. بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < museums.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: museums[i].nameAr,
                value: MuseumsMath.formatPermille(
                  MuseumsMath.visitedPermilleFor(MuseumsSample.exhibits, museums[i].id),
                ),
                note: museums[i].cityAr,
                showHairline: i + 1 < museums.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _exhibitsScreenTemplate = r'''
// معروضات المتاحف: اللي اتزار واللي فاضل ووقته المقترح.
// البيانات تجريبية (MuseumsSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/museums_domain.dart';

class ExhibitsScreen extends StatelessWidget {
  const ExhibitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<ExhibitRecord> exhibits = MuseumsSample.exhibits;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · المعروضات',
              title: 'اتزار ${MuseumsMath.visitedCount(MuseumsSample.exhibits)} من ${MuseumsSample.exhibits.length} معروضات',
              lede: 'فاضل وقت مقترح ${MuseumsMath.remainingSuggestedMinutes(MuseumsSample.exhibits)} دقيقة. بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < exhibits.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: exhibits[i].titleAr,
                value: exhibits[i].visited ? 'اتزارت' : 'لسه',
                note: '${exhibits[i].hallAr} · وقت مقترح '
                    '${exhibits[i].suggestedMinutes} دقيقة',
                showHairline: i + 1 < exhibits.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _ticketsScreenTemplate = r'''
// تذاكر دخول المتاحف بموعد: المسجلة بس في المجموع
// بالقرش، وتنبيه الصدق بالحرف. البيانات تجريبية
// (MuseumsSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/museums_domain.dart';

class TicketsScreen extends StatelessWidget {
  const TicketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<MuseumTicketRecord> tickets = MuseumsSample.tickets;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · التذاكر',
              title: 'تذاكر مسجلة ${MuseumsMath.bookedTicketsTotalPiastres(MuseumsSample.tickets)} قرش',
              lede: 'لـ${MuseumsMath.bookedVisitorCount(MuseumsSample.tickets)} زوار، والتأكيد عند المتحف. بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < tickets.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: 'دخول بعد ${tickets[i].inDays} أيام · ${tickets[i].entryMinuteOfDay ~/ 60}:${(tickets[i].entryMinuteOfDay % 60).toString().padLeft(2, '0')}',
                value: '${tickets[i].totalPiastres} قرش',
                note: '${tickets[i].status} · ${tickets[i].visitors} زوار × '
                    '${tickets[i].pricePerVisitorPiastres} قرش',
                showHairline: i + 1 < tickets.length,
              ),
            const SizedBox(height: 20),
            const Text(
              museumsHonestyAr,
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

const Map<SukoonAppTemplateV39, String> _domainTestTemplates =
    <SukoonAppTemplateV39, String>{
      SukoonAppTemplateV39.cinema: _cinemaDomainTestTemplate,
      SukoonAppTemplateV39.books: _booksDomainTestTemplate,
      SukoonAppTemplateV39.museums: _museumsDomainTestTemplate,
    };

const String _cinemaDomainTestTemplate = r'''
// اختبارات دومين السينما: إشغال بالألف وحجوزات بالقرش
// وحصص أنواع مجموعها 10000 وتنبيه صدق صريح، من البيانات
// التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/cinema_domain.dart';

void main() {
  test('الإشغال والتقييم المعلن بالأرقام الدقيقة', () {
    expect(CinemaMath.totalSeats(CinemaSample.showtimes), 580);
    expect(CinemaMath.declaredBookedSeats(CinemaSample.showtimes), 422);
    expect(CinemaMath.occupancyPermille(CinemaSample.showtimes), 727);
    expect(CinemaMath.averageRatingPermille(CinemaSample.films), 850);
  });

  test('حجوزات المقاعد بالقرش المضبوط', () {
    expect(
      CinemaMath.bookingsTotalPiastres(
        CinemaSample.showtimes,
        CinemaSample.bookings,
      ),
      153000,
    );
    expect(
      CinemaMath.remainingSeatsFor(
        CinemaSample.showtimes,
        CinemaSample.bookings,
        's1',
      ),
      34,
    );
  });

  test('حصص الأنواع مجموعها 10000 وتنبيه الصدق', () {
    expect(
      CinemaMath.genreShareBasisPoints(
        CinemaSample.films,
        CinemaSample.showtimes,
      ).fold<int>(0, (int a, int b) => a + b),
      10000,
    );
    expect(cinemaHonestyAr, contains('مش ضمان'));
    expect(cinemaHonestyAr, contains('مش بيحجز'));
  });
}
''';

const String _booksDomainTestTemplate = r'''
// اختبارات دومين الكتب: تقدم قراءة بالألف وحصص أنواع
// مجموعها 10000 ومواعيد استحقاق وتنبيه صدق صريح، من
// البيانات التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/books_domain.dart';

void main() {
  test('تقدم الرف بالأرقام الدقيقة', () {
    expect(BooksMath.totalPages(BooksSample.books), 1450);
    expect(BooksMath.readPages(BooksSample.books), 944);
    expect(BooksMath.progressPermille(BooksSample.books), 651);
    expect(BooksMath.finishedCount(BooksSample.books), 2);
    expect(
      BooksMath.goalPermille(
        BooksSample.todayPages,
        BooksSample.dailyGoalPages,
      ),
      800,
    );
  });

  test('الإعارة والاستحقاق بالأيام المضبوطة', () {
    expect(BooksMath.activeLoanCount(BooksSample.loans), 2);
    expect(BooksMath.overdueLoanCount(BooksSample.loans), 1);
    expect(BooksMath.dueSoonLoanCount(BooksSample.loans), 1);
  });

  test('حصص الأنواع مجموعها 10000 وتنبيه الصدق', () {
    expect(
      BooksMath.genreShareBasisPoints(
        BooksSample.books,
      ).fold<int>(0, (int a, int b) => a + b),
      10000,
    );
    expect(booksHonestyAr, contains('مش إشعار مكتبة'));
  });
}
''';

const String _museumsDomainTestTemplate = r'''
// اختبارات دومين المتاحف: معروضات اتزارت بالألف وتذاكر
// دخول بموعد بالقرش وحصص فئات مجموعها 10000 وتنبيه صدق
// صريح، من البيانات التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/museums_domain.dart';

void main() {
  test('المعروضات اللي اتزارت بالأرقام الدقيقة', () {
    expect(MuseumsMath.visitedCount(MuseumsSample.exhibits), 4);
    expect(MuseumsMath.visitedPermille(MuseumsSample.exhibits), 500);
    expect(
      MuseumsMath.visitedPermilleFor(MuseumsSample.exhibits, 'm1'),
      500,
    );
    expect(
      MuseumsMath.remainingSuggestedMinutes(MuseumsSample.exhibits),
      115,
    );
  });

  test('تذاكر الدخول المسجلة بالقرش المضبوط', () {
    expect(
      MuseumsMath.bookedTicketsTotalPiastres(MuseumsSample.tickets),
      34000,
    );
    expect(MuseumsMath.bookedVisitorCount(MuseumsSample.tickets), 5);
  });

  test('حصص الفئات مجموعها 10000 وتنبيه الصدق', () {
    expect(
      MuseumsMath.categoryShareBasisPoints(MuseumsSample.exhibits),
      <int>[1250, 2500, 1250, 2500, 2500, 0],
    );
    expect(museumsHonestyAr, contains('مش ضمان دخول'));
  });
}
''';

const String _readmeTemplate = r'''
# __APP_AR__ (__APP_EN__)

__DESCRIPTION_AR__

مشروع Flutter مولّد من قالب سكون UI v39.0.0: ثلاث شاشات دفترية
(__LABEL1__، __LABEL2__، __LABEL3__) وملف دومين نقي
`__DOMAIN_FILE__` حساباته بأعداد صحيحة ومتغطية باختبارات.
الحزمة `__PACKAGE_ID__`، وسكون مثبّتة على إصدار `v39.0.0`
من الريبو الرسمي. البيانات اللي في الشاشات تجريبية ومكتوب
عليها كده — بدّلها ببياناتك الحقيقية. القالب ده واحد من
ثلاثة قوالب وصلوا مع كيتاتهم في نفس الإصدار ووسّعوا خريطة
كيتس سكون من 24/24 لـ27/27، بعد ما كانت 21/21 وقبلها
18/18 وقبلها 15/15 وقبلها 12/12.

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
  مواعيد عرض ومقاعد بالقرش وإشغال بالألف وحصص أنواع
  مجموعها 10000 وتقييم بمصدر معلن في السينما، تقدم قراءة
  بالألف وإعارة بمواعيد استحقاق وحصص أنواع مجموعها 10000
  في الكتب، معروضات اتزارت بالألف وتذاكر دخول بموعد
  بالقرش وحصص فئات مجموعها 10000 في المتاحف.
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
- السينما: المواعيد والأسعار والمقاعد كما أعلنها المضيف،
  والتقييم رقم من مصدره المعلن ومش ضمان إن الفيلم هيعجب
  حد، والدفتر مش بيحجز ومش بيدفع. ما تسوّقش التطبيق
  بحجز مؤكد ما بيمنحوش، وتنبيه الصدق في الدومين لازم
  يفضل معروض في شاشة الأفلام.
- الكتب: التقدم ومواعيد الاستحقاق مسجلة في الدفتر بس،
  مش إشعار مكتبة ومش حكم على قراءة حد. أي غرامة أو
  تجديد عند مكتبة حقيقية مسؤولية نظامها، وتنبيه الصدق
  في الدومين لازم يفضل معروض في شاشة الإعارة.
- المتاحف: مواعيد الدخول والأسعار كما أعلنها المضيف،
  والدفتر مش تذكرة مؤكدة ومش ضمان دخول. التأكيد
  والدخول مسؤولية المتحف أو خدمة الحجز، وتنبيه الصدق
  في الدومين لازم يفضل معروض في شاشة التذاكر.
- الأسرار (مفاتيح API، كلمات سر، ملفات توقيع) عمرها ما تدخل
  الكود أو الريبو؛ مرّرها وقت التشغيل بـ `--dart-define`
  أو من خزنة أسرار، و`.gitignore` المولّد بيحجب الأنواع
  الشائعة. فحص ما قبل النشر v39 بيدوّر على أشكالها الشائعة.

## قبل النشر

شغّل فحص ما قبل النشر v39 على ملفات المشروع: أسرار، أيقونات،
تثبيت مرجع سكون على `v39.0.0`، اكتمال القالب (دومين واختباره
وثلاث شاشات)، حسابات دومين بأعداد صحيحة (مقاعد بالقرش
وإشغال بالألف وحصص أنواع مجموعها 10000 وتنبيه مش ضمان في
السينما، تقدم قراءة بالألف ومواعيد استحقاق وحصص أنواع
مجموعها 10000 وتنبيه مش إشعار مكتبة في الكتب، معروضات
اتزارت بالألف وتذاكر بالقرش وحصص فئات مجموعها 10000
وتنبيه مش ضمان دخول في المتاحف)، بيانات تجريبية
مُعلنة كتجريبية، إعلان خريطة الكيتس 27/27 في بيانات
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
  مثبّت `v39.0.0`، فالبناء قابل للتكرار طالما الريبو متاح.
- حجز المقاعد والتذاكر والدفع وخدمات المكتبات محتاجة
  إعداد منصتك واتفاقاتك ومراجعة مختصين؛ القالب بيجهّز
  الشاشات والحسابات والسجلات بس.
''';
// 5. Pre-publish check v39 -----------------------------------------------------

/// The verdict of [SukoonPrePublishCheckV39]: the v38 report
/// (which contains the v36/v35/v34/v33/v32/v31/v30/v29/v26
/// reports) plus the v39 findings, scored together (100 −
/// 15/error − 5/warning − 1/info, clamped — same arithmetic
/// as v26–v38 so scores compare across versions).
@immutable
class SukoonPrePublishReportV39 {
  SukoonPrePublishReportV39({
    required this.baseReport,
    required List<SukoonPublishFinding> extraFindings,
  }) : extraFindings = List<SukoonPublishFinding>.unmodifiable(extraFindings);

  /// What the v38 check (v26 + v29 + v30 + v31 + v32 + v33 +
  /// v34 + v35 + v36 + v37 + v38 layers) found.
  final SukoonPrePublishReportV38 baseReport;

  /// Findings only the v39 layer adds.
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
      ? 'جاهز للنشر من ناحية فحص v39 النصي: الدرجة $score/100، '
            'من غير أخطاء مانعة، و$warnings تنبيه و$infos ملحوظة. '
            'لسه لازم بناء وتجربة حقيقية على جهاز قبل الإرسال.'
      : 'مش جاهز للنشر: الدرجة $score/100، وفيه $errors خطأ مانع '
            'و$warnings تنبيه. صلّح الأخطاء الأول وبعدين أعد الفحص.';

  Map<String, Object?> toJson() => <String, Object?>{
    'checkVersion': sukoonTemplatesV39Version,
    'score': score,
    'readyToPublish': readyToPublish,
    'errors': errors,
    'warnings': warnings,
    'infos': infos,
    'kitMapCoverage': SukoonKitMapV39.coverageLabel,
    'previousKitMapCoverage': SukoonKitMapV39.previousCoverageLabel,
    'earlierKitMapCoverage': SukoonKitMapV39.earlierCoverageLabel,
    'midKitMapCoverage': SukoonKitMapV39.midCoverageLabel,
    'fifteenKitMapCoverage': SukoonKitMapV39.fifteenCoverageLabel,
    'earliestKitMapCoverage': SukoonKitMapV39.earliestCoverageLabel,
    'summaryAr': summaryAr,
    'findings': findings.map((SukoonPublishFinding f) => f.toJson()).toList(),
  };
}

typedef _AddFindingV39 = void Function(
  String id,
  SukoonPublishSeverity sev,
  String titleAr,
  String detailAr,
  String fixAr, {
  String? file,
  int? line,
});

/// Pre-publish check v39: the v38 scan plus a twelfth layer.
///
/// Inherited (v26 + v29 + v30 + v31 + v32 + v33 + v34 + v35
/// + v36 + v37 + v38): required files, Sukoon ref pinned to an exact
/// release, version consistency, placeholders, icons,
/// permission justification, privacy strings, secret shapes
/// including literal API keys, moving git refs, template
/// completeness, float-money and fake-metric hints, anti-slop
/// code hints, stale-ref, domain-exactness, sample-labelling,
/// and the completed-map declarations of their own releases.
///
/// Added in v39:
///  * stale v38 refs (`v38.0.0`) left in generated files after
///    a re-pin — a template that says two versions ships
///    neither;
///  * a cinema domain with no seat-price piastres
///    (`seatPricePiastres`) beside its exact genre shares
///    (`genreShareBasisPoints` summing to `10000`) and
///    not-a-guarantee note (`مش ضمان`) — a rating without its
///    declared source is a promise nobody made;
///  * a books domain without progress permille
///    (`progressPermille`), due-date counting
///    (`overdueLoanCount`) and the not-a-library-notice note
///    (`مش إشعار مكتبة`) — recorded pages are not a verdict;
///  * a museums domain without visited permille
///    (`visitedPermille`), booked-ticket piastres
///    (`bookedTicketsTotalPiastres`) and the
///    not-a-guaranteed-entry note (`مش ضمان دخول`) — a
///    ledger silent about confirmation can be read as a
///    ticket it is not;
///  * template metadata (`sukoon/template.json`) that does not
///    declare the twenty-seven-kit map (`27/27`) — the three
///    v39 templates exist to extend it, so their metadata
///    says so.
///
/// Pure text analysis over the maps handed in. Regex shapes
/// catch common leaks; they cannot prove a tree is clean, and
/// no score here proves the app builds — that is the APK
/// smoke chain.
class SukoonPrePublishCheckV39 {
  const SukoonPrePublishCheckV39({
    this.expectedSukoonRef = sukoonTemplatesV39GitRef,
    this.justifiedPermissions = const <String>{},
  });

  final String expectedSukoonRef;
  final Set<String> justifiedPermissions;

  static SukoonPrePublishReportV39 checkFiles(
    Map<String, String> files, {
    String expectedSukoonRef = sukoonTemplatesV39GitRef,
    Set<String> justifiedPermissions = const <String>{},
    Iterable<String> binaryPaths = const <String>[],
  }) => SukoonPrePublishCheckV39(
    expectedSukoonRef: expectedSukoonRef,
    justifiedPermissions: justifiedPermissions,
  ).run(files, binaryPaths: binaryPaths);

  static SukoonPrePublishReportV39 checkTemplate(
    SukoonTemplateProjectV39 project,
  ) => checkFiles(project.textFiles, binaryPaths: project.iconPngs.keys);

  SukoonPrePublishReportV39 run(
    Map<String, String> files, {
    Iterable<String> binaryPaths = const <String>[],
  }) {
    final SukoonPrePublishReportV38 base = SukoonPrePublishCheckV38.checkFiles(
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
    _checkCinemaSeats(files, add);
    _checkBooksProgress(files, add);
    _checkMuseumsVisited(files, add);
    _checkKitMapDeclared(files, add);
    return SukoonPrePublishReportV39(baseReport: base, extraFindings: out);
  }

  void _checkStaleRefs(Map<String, String> files, _AddFindingV39 add) {
    // Split literal so this file does not flag its own documentation
    // when a generated tree happens to include it.
    const String stale =
        'v38'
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
            'stale-ref-v39',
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

  void _checkCinemaSeats(Map<String, String> files, _AddFindingV39 add) {
    final String? domain = files['lib/domain/cinema_domain.dart'];
    if (domain == null) return;
    if (!domain.contains('seatPricePiastres') ||
        !domain.contains('bookingsTotalPiastres') ||
        !domain.contains('genreShareBasisPoints') ||
        !domain.contains('10000') ||
        !domain.contains('مش ضمان')) {
      add(
        'cinema-seats-v39',
        SukoonPublishSeverity.warning,
        'سينما من غير مقاعد بالقرش أو حصص أنواع مضبوطة أو تنبيه صدق',
        'lib/domain/cinema_domain.dart ناقصه seatPricePiastres أو '
            'bookingsTotalPiastres أو genreShareBasisPoints اللي '
            'مجموعها 10000، أو مش بيقول إن التقييم مش ضمان — '
            'تقييم من غير مصدره المعلن وعد محدش عمله.',
        'احسب المقاعد بالقرش الكامل وحصص الأنواع بأكبر باقي، '
            'واعرض تنبيه الصدق في شاشة الأفلام، وغطيهم باختبارات.',
        file: 'lib/domain/cinema_domain.dart',
      );
    }
  }

  void _checkBooksProgress(Map<String, String> files, _AddFindingV39 add) {
    final String? domain = files['lib/domain/books_domain.dart'];
    if (domain == null) return;
    if (!domain.contains('progressPermille') ||
        !domain.contains('overdueLoanCount') ||
        !domain.contains('genreShareBasisPoints') ||
        !domain.contains('10000') ||
        !domain.contains('مش إشعار مكتبة')) {
      add(
        'books-progress-v39',
        SukoonPublishSeverity.warning,
        'كتب من غير تقدم بالألف أو استحقاق محسوب أو تنبيه صدق',
        'lib/domain/books_domain.dart ناقصه progressPermille أو '
            'overdueLoanCount أو genreShareBasisPoints اللي '
            'مجموعها 10000، أو مش بيقول إنه مش إشعار مكتبة — '
            'صفحات مسجلة مش حكم على قراءة حد.',
        'احسب التقدم بالألف والمتأخر بالأيام وحصص الأنواع '
            'بأكبر باقي، واعرض تنبيه الصدق في شاشة الإعارة، '
            'وغطيهم باختبارات.',
        file: 'lib/domain/books_domain.dart',
      );
    }
  }

  void _checkMuseumsVisited(Map<String, String> files, _AddFindingV39 add) {
    final String? domain = files['lib/domain/museums_domain.dart'];
    if (domain == null) return;
    if (!domain.contains('visitedPermille') ||
        !domain.contains('bookedTicketsTotalPiastres') ||
        !domain.contains('categoryShareBasisPoints') ||
        !domain.contains('10000') ||
        !domain.contains('مش ضمان دخول')) {
      add(
        'museums-visited-v39',
        SukoonPublishSeverity.warning,
        'متاحف من غير معروضات بالألف أو تذاكر بالقرش أو تنبيه صدق',
        'lib/domain/museums_domain.dart ناقصه visitedPermille أو '
            'bookedTicketsTotalPiastres أو categoryShareBasisPoints '
            'اللي مجموعها 10000، أو مش بيقول إنه مش ضمان دخول — '
            'دفتر ساكت عن التأكيد ممكن يتفهم كتذكرة وهو مش كده.',
        'احسب اللي اتزار بالألف والتذاكر المسجلة بالقرش وحصص '
            'الفئات بأكبر باقي، واعرض تنبيه الصدق في شاشة '
            'التذاكر، وغطيهم باختبارات.',
        file: 'lib/domain/museums_domain.dart',
      );
    }
  }

  void _checkKitMapDeclared(Map<String, String> files, _AddFindingV39 add) {
    final String? meta = files['sukoon/template.json'];
    if (meta == null) return;
    if (!meta.contains(SukoonKitMapV39.coverageLabel)) {
      add(
        'kit-map-v39',
        SukoonPublishSeverity.warning,
        'بيانات القالب مش معلنة خريطة الكيتس السبعة وعشرين',
        'sukoon/template.json ما بيقولش إن خريطة الكيتس '
            '${SukoonKitMapV39.coverageLabel} — قوالب السينما '
            'والكتب والمتاحف موجودة عشان توسعها، '
            'وبياناتهم لازم تقول كده.',
        'ولّد القالب من جديد أو ضيف kitMapCoverage بقيمة '
            '${SukoonKitMapV39.coverageLabel} لبيانات القالب.',
        file: 'sukoon/template.json',
      );
    }
  }
}

// 6. APK smoke plan / result ---------------------------------------------------

/// One stage of the real proof chain for a generated template.
enum SukoonApkSmokeStageV39 {
  generate('التوليد'),
  flutterCreate('إنشاء مجلدات المنصة'),
  pubGet('جلب الاعتماديات'),
  analyze('التحليل'),
  test('الاختبارات'),
  buildApk('بناء APK');

  const SukoonApkSmokeStageV39(this.labelAr);
  final String labelAr;
}

/// Honest per-step outcome. `blocked` means the environment
/// stopped the step (for example Java/Gradle networking
/// refused in a sandbox) — recorded with its exact failure,
/// never a pass.
enum SukoonApkSmokeStatusV39 {
  passed('عدّت'),
  failed('وقعت'),
  blocked('اتحجبت'),
  notRun('لسه ما اشتغلتش');

  const SukoonApkSmokeStatusV39(this.labelAr);
  final String labelAr;
}

/// One recorded smoke step: stage, status, the exact command,
/// exit code when there is one, and a detail line.
@immutable
class SukoonApkSmokeStepV39 {
  const SukoonApkSmokeStepV39({
    required this.stage,
    required this.status,
    required this.command,
    this.exitCode,
    this.detailAr = '',
  });

  final SukoonApkSmokeStageV39 stage;
  final SukoonApkSmokeStatusV39 status;
  final String command;
  final int? exitCode;
  final String detailAr;

  SukoonApkSmokeStepV39 copyWith({
    SukoonApkSmokeStatusV39? status,
    int? exitCode,
    String? detailAr,
  }) => SukoonApkSmokeStepV39(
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
class SukoonApkSmokePlanV39 {
  const SukoonApkSmokePlanV39({
    required this.templateId,
    required this.packageName,
    required this.steps,
  });

  factory SukoonApkSmokePlanV39.forProject(SukoonTemplateProjectV39 project) {
    final String pkg = project.spec.dartPackageName;
    final String org = project.spec.packageId.split('.').take(2).join('.');
    SukoonApkSmokeStepV39 step(SukoonApkSmokeStageV39 stage, String command) =>
        SukoonApkSmokeStepV39(
          stage: stage,
          status: SukoonApkSmokeStatusV39.notRun,
          command: command,
        );
    return SukoonApkSmokePlanV39(
      templateId: project.template.id,
      packageName: pkg,
      steps: List<SukoonApkSmokeStepV39>.unmodifiable(<SukoonApkSmokeStepV39>[
        step(
          SukoonApkSmokeStageV39.generate,
          'SukoonTemplatesV39.generate(${project.template.id}) '
          '→ ${project.zipFileName}',
        ),
        step(
          SukoonApkSmokeStageV39.flutterCreate,
          'flutter create --project-name $pkg --org $org '
          '--platforms=android .',
        ),
        step(SukoonApkSmokeStageV39.pubGet, 'flutter pub get'),
        step(SukoonApkSmokeStageV39.analyze, 'flutter analyze'),
        step(SukoonApkSmokeStageV39.test, 'flutter test'),
        step(SukoonApkSmokeStageV39.buildApk, 'flutter build apk --debug'),
      ]),
    );
  }

  final String templateId;
  final String packageName;
  final List<SukoonApkSmokeStepV39> steps;

  String get summaryAr =>
      'خطة دخان APK لقالب $templateId: ${steps.length} خطوات — '
      '${steps.map((SukoonApkSmokeStepV39 s) => s.stage.labelAr).join('، ')}. '
      'الخطة لوحدها مش إثبات؛ النتيجة المسجلة هي الإثبات.';
}

/// A recorded smoke run. [apkBuilt] is true only when the
/// build step itself passed — a blocked or failed build is
/// reported as exactly that, with its failure text.
@immutable
class SukoonApkSmokeResultV39 {
  SukoonApkSmokeResultV39({
    required this.templateId,
    required List<SukoonApkSmokeStepV39> steps,
  }) : steps = List<SukoonApkSmokeStepV39>.unmodifiable(steps);

  /// A plan that has not been run at all.
  factory SukoonApkSmokeResultV39.notRun(SukoonApkSmokePlanV39 plan) =>
      SukoonApkSmokeResultV39(templateId: plan.templateId, steps: plan.steps);

  final String templateId;
  final List<SukoonApkSmokeStepV39> steps;

  SukoonApkSmokeStepV39? stepOf(SukoonApkSmokeStageV39 stage) {
    for (final SukoonApkSmokeStepV39 s in steps) {
      if (s.stage == stage) return s;
    }
    return null;
  }

  int countOf(SukoonApkSmokeStatusV39 status) =>
      steps.where((SukoonApkSmokeStepV39 s) => s.status == status).length;

  /// True only when `flutter build apk` itself passed.
  bool get apkBuilt =>
      stepOf(SukoonApkSmokeStageV39.buildApk)?.status ==
      SukoonApkSmokeStatusV39.passed;

  bool get analyzePassed =>
      stepOf(SukoonApkSmokeStageV39.analyze)?.status ==
      SukoonApkSmokeStatusV39.passed;

  bool get testsPassed =>
      stepOf(SukoonApkSmokeStageV39.test)?.status ==
      SukoonApkSmokeStatusV39.passed;

  String get summaryAr {
    final SukoonApkSmokeStepV39? build = stepOf(
      SukoonApkSmokeStageV39.buildApk,
    );
    if (apkBuilt) {
      return 'دخان APK لقالب $templateId: البناء عدّى وAPK اتبنى فعلًا '
          '(${countOf(SukoonApkSmokeStatusV39.passed)} من '
          '${steps.length} خطوات عدّت).';
    }
    final String buildState = switch (build?.status) {
      SukoonApkSmokeStatusV39.blocked => 'بناء APK اتحجب: ${build!.detailAr}',
      SukoonApkSmokeStatusV39.failed => 'بناء APK وقع: ${build!.detailAr}',
      _ => 'بناء APK لسه ما اشتغلش',
    };
    return 'دخان APK لقالب $templateId: مفيش APK مبني. $buildState '
        '(${countOf(SukoonApkSmokeStatusV39.passed)} عدّت، '
        '${countOf(SukoonApkSmokeStatusV39.failed)} وقعت، '
        '${countOf(SukoonApkSmokeStatusV39.blocked)} اتحجبت، '
        '${countOf(SukoonApkSmokeStatusV39.notRun)} لسه).';
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'templateId': templateId,
    'apkBuilt': apkBuilt,
    'summaryAr': summaryAr,
    'steps': steps.map((SukoonApkSmokeStepV39 s) => s.toJson()).toList(),
  };
}

// 7. Ledger cards --------------------------------------------------------------

/// Template ledger: the three v39 templates with file counts,
/// ZIP sizes and pre-publish scores, under the twenty-seven-kit
/// map. Solid surface, ledger rows, gold seed micro only,
/// light or dark. Projects are generated by the caller.
class SukoonTemplatesCardV39 extends StatelessWidget {
  const SukoonTemplatesCardV39({
    super.key,
    required this.projects,
    this.dark = false,
    this.onTemplateTap,
  });

  final List<SukoonTemplateProjectV39> projects;
  final bool dark;
  final ValueChanged<SukoonAppTemplateV39>? onTemplateTap;

  @override
  Widget build(BuildContext context) {
    final _CardPaletteV39 palette = _CardPaletteV39.of(dark);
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
                    'قوالب تطبيقات كاملة — v39',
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
              'خريطة الكيتس من ${SukoonKitMapV39.previousCoverageLabel} '
              'لـ${SukoonKitMapV39.coverageLabel}، كل قالب مشروع '
              'Flutter كامل مثبّت على $sukoonTemplatesV39GitRef، '
              'دومين بحسابات صحيحة واختبارات، أيقونات PNG، '
              'وZIP مضغوط DEFLATE.',
              style: _body(13, FontWeight.w600, palette.muted),
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < projects.length; i++) ...<Widget>[
              if (i > 0) Divider(height: 1, color: palette.hairline),
              _TemplateRowV39(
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

class _TemplateRowV39 extends StatelessWidget {
  const _TemplateRowV39({
    required this.project,
    required this.palette,
    this.onTap,
  });

  final SukoonTemplateProjectV39 project;
  final _CardPaletteV39 palette;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SukoonPrePublishReportV39 report = project.prePublish();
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

/// Kit-map ledger: all twenty-seven kits with the template that
/// completes each one. The three v39 rows are marked as the
/// new arrivals; nothing is listed as templated that is not.
class SukoonKitMapCardV39 extends StatelessWidget {
  const SukoonKitMapCardV39({super.key, this.dark = false, this.onEntryTap});

  final bool dark;
  final ValueChanged<SukoonKitMapEntryV39>? onEntryTap;

  @override
  Widget build(BuildContext context) {
    final _CardPaletteV39 palette = _CardPaletteV39.of(dark);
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
                    'خريطة الكيتس ${SukoonKitMapV39.coverageLabel}',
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
              SukoonKitMapV39.summaryAr,
              style: _body(13, FontWeight.w600, palette.muted),
            ),
            const SizedBox(height: 12),
            for (
              int i = 0;
              i < SukoonKitMapV39.entries.length;
              i++
            ) ...<Widget>[
              if (i > 0) Divider(height: 1, color: palette.hairline),
              _KitMapRowV39(
                index: i,
                entry: SukoonKitMapV39.entries[i],
                palette: palette,
                onTap: onEntryTap == null
                    ? null
                    : () => onEntryTap!(SukoonKitMapV39.entries[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _KitMapRowV39 extends StatelessWidget {
  const _KitMapRowV39({
    required this.index,
    required this.entry,
    required this.palette,
    this.onTap,
  });

  final int index;
  final SukoonKitMapEntryV39 entry;
  final _CardPaletteV39 palette;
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
                    '${entry.addedInV39 ? ' · جديد في v39' : ''}',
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
