// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v33 — news / sports / real-estate full project
/// templates, pre-publish check v33, and an APK smoke
/// plan/result model.
///
/// v32 shipped social / commerce / media templates; v33
/// completes the set with the three domains v33 turned into
/// interactive kits — the last three of the twelve — now as
/// complete runnable Flutter projects (22 files each) built on
/// the same primitives (v26 recipe + file generator, v27 PNG
/// icon renderer, v28 deflate ZIP writer):
///
///  * [SukoonAppTemplateV33.news] — «سكون أخبار»: headlines,
///    digest, sources. Read/save counts are derived (base +
///    your edge), reading progress is exact permille over whole
///    words, and source-trust labels are honest declarations.
///  * [SukoonAppTemplateV33.sports] — «سكون رياضة»: matches,
///    standings, scorers. Scores are counted from the events
///    ledger and the table (points, goal difference) is
///    computed from finished matches only.
///  * [SukoonAppTemplateV33.realEstate] — «سكون عقارات»:
///    listings, compare, mortgage. Prices are integer piastres,
///    price-per-metre states its remainder, and the monthly
///    mortgage payment is exact integer amortisation.
///
/// Each template: `pubspec.yaml` pinning Sukoon to `v33.0.0`,
/// `lib/main.dart` booting through `SukoonApp`, three ledger
/// screens, a pure-Dart domain file, widget + domain tests, an
/// Arabic README, Android/iOS manifest snippets, real PNG
/// icons, and the whole set as deterministic deflate ZIP bytes.
///
/// [SukoonPrePublishCheckV33] layers on the v32 check (which
/// layers on v31/v30/v29/v26) and adds v33-specific findings:
/// stale v32 refs left in generated files, a domain file with
/// no exact-integer math, and sample data not labelled as
/// sample.
///
/// [SukoonApkSmokePlanV33] / [SukoonApkSmokeResultV33] model the
/// real-device proof chain with honest per-step status; the
/// model never reports an APK as built unless the build step
/// passed.
///
/// Design: calm solid surfaces, glass functional only, one sage
/// accent + gold seed, Arabic line-height 1.8, no letter-spacing
/// on Arabic, no glow, no hype copy, no fake metrics. Sample
/// data in the generated screens is labelled as sample data.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart' show Divider;
import 'package:flutter/widgets.dart';

import '../v25/sukoon_bundle_studio_v25.dart';
import '../v26/sukoon_project_gen_v26.dart';
import '../v27/sukoon_project_zip_v27.dart';
import '../v28/sukoon_project_deflate_v28.dart';
import '../v32/sukoon_templates_v32.dart';

/// Version stamp for v33 template artifacts.
const String sukoonTemplatesV33Version = '33.0.0';

/// The exact Sukoon git ref generated pubspecs pin.
const String sukoonTemplatesV33GitRef = 'v33.0.0';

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
enum SukoonAppTemplateV33 {
  news(
    id: 'news',
    labelAr: 'تطبيق أخبار',
    appNameAr: 'سكون أخبار',
    appNameEn: 'Sukoon News',
    packageId: 'com.sukoon.news',
    kit: null,
    mediaSession: false,
    descriptionAr:
        'أخبار هادية بالعربي: عناوين وملخص قراءة ومصادر موصوفة '
        'بصدق، وكل عدد محسوب من سجله مش مكتوب مرتين.',
    screenLabelsAr: <String>['العناوين', 'الملخص', 'المصادر'],
    screenFiles: <String>[
      'lib/screens/headlines_screen.dart',
      'lib/screens/digest_screen.dart',
      'lib/screens/sources_screen.dart',
    ],
    screenClasses: <String>['HeadlinesScreen', 'DigestScreen', 'SourcesScreen'],
    domainFile: 'lib/domain/news_domain.dart',
  ),
  sports(
    id: 'sports',
    labelAr: 'تطبيق رياضة',
    appNameAr: 'سكون رياضة',
    appNameEn: 'Sukoon Sports',
    packageId: 'com.sukoon.sports',
    kit: null,
    mediaSession: false,
    descriptionAr:
        'رياضة هادية بالعربي: مباريات وجدول وهدافون، والنتيجة '
        'محسوبة من أحداثها والجدول من المنتهية بس.',
    screenLabelsAr: <String>['المباريات', 'الجدول', 'الهدافون'],
    screenFiles: <String>[
      'lib/screens/matches_screen.dart',
      'lib/screens/standings_screen.dart',
      'lib/screens/scorers_screen.dart',
    ],
    screenClasses: <String>[
      'MatchesScreen',
      'StandingsScreen',
      'ScorersScreen',
    ],
    domainFile: 'lib/domain/sports_domain.dart',
  ),
  realEstate(
    id: 'real-estate',
    labelAr: 'تطبيق عقارات',
    appNameAr: 'سكون عقارات',
    appNameEn: 'Sukoon Real Estate',
    packageId: 'com.sukoon.realestate',
    kit: null,
    mediaSession: false,
    descriptionAr:
        'عقارات هادية بالعربي: إعلانات ومقارنة وتمويل، والأسعار '
        'بالقرش وسعر المتر بباقيه والقسط بأعداد صحيحة.',
    screenLabelsAr: <String>['الإعلانات', 'المقارنة', 'التمويل'],
    screenFiles: <String>[
      'lib/screens/listings_screen.dart',
      'lib/screens/compare_screen.dart',
      'lib/screens/mortgage_screen.dart',
    ],
    screenClasses: <String>[
      'ListingsScreen',
      'CompareScreen',
      'MortgageScreen',
    ],
    domainFile: 'lib/domain/real_estate_domain.dart',
  );

  const SukoonAppTemplateV33({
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
  /// matches the domain. News, sports and real estate ship
  /// ledger screens only — no kit under a false name.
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

  /// Pure-Dart domain file (permille / exact-piastre math).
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

  static SukoonAppTemplateV33? byId(String id) {
    for (final SukoonAppTemplateV33 t in values) {
      if (t.id == id) return t;
    }
    return null;
  }
}

// 2. Generated template project -----------------------------------------------

/// One generated v33 template: text files, real PNG icons, and
/// the deflate ZIP of the whole set under a root folder.
@immutable
class SukoonTemplateProjectV33 {
  SukoonTemplateProjectV33({
    required this.template,
    required this.spec,
    required Map<String, String> textFiles,
    required Map<String, Uint8List> iconPngs,
    required this.zipResult,
  }) : textFiles = Map<String, String>.unmodifiable(textFiles),
       iconPngs = Map<String, Uint8List>.unmodifiable(iconPngs);

  final SukoonAppTemplateV33 template;
  final SukoonProjectRecipeSpec spec;

  /// Path → text, in apply order (pubspec → code → domain →
  /// screens → tests → platform snippets → spec → docs).
  final Map<String, String> textFiles;

  /// Path → PNG bytes (Android mipmaps + 512 store icon).
  final Map<String, Uint8List> iconPngs;

  /// The whole project packed by the v28 deflate ZIP writer.
  final SukoonDeflateZipResult zipResult;

  Uint8List get zipBytes => zipResult.zipBytes;
  String get zipFileName => '${spec.dartPackageName}-sukoon-v33.zip';
  int get fileCount => textFiles.length + iconPngs.length;

  int get totalTextBytes => textFiles.values.fold<int>(
    0,
    (int sum, String t) => sum + utf8.encode(t).length,
  );

  String get summaryAr =>
      'قالب ${template.labelAr} «${spec.appNameAr}»: $fileCount ملف '
      '(${textFiles.length} نصي و${iconPngs.length} أيقونة PNG)، '
      'ثلاث شاشات دفترية وملف دومين ${template.domainFile}، '
      'وسكون مثبّتة على $sukoonTemplatesV33GitRef. '
      '${zipResult.summaryAr}.';

  /// Runs the v33 pre-publish check over this exact file set.
  SukoonPrePublishReportV33 prePublish() =>
      SukoonPrePublishCheckV33.checkTemplate(this);

  /// The APK smoke plan for this project (commands only;
  /// running them is the caller's step, recorded in a result).
  SukoonApkSmokePlanV33 get smokePlan => SukoonApkSmokePlanV33.forProject(this);
}

/// Generates [SukoonTemplateProjectV33]s. Deterministic and
/// side-effect free, exactly like the v29–v32 generators:
/// writing files, `flutter create`, and compiling are the
/// caller's steps.
class SukoonTemplatesV33 {
  const SukoonTemplatesV33._();

  static SukoonTemplateProjectV33 generateNews({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV33.news, spec: spec);

  static SukoonTemplateProjectV33 generateSports({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV33.sports, spec: spec);

  static SukoonTemplateProjectV33 generateRealEstate({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV33.realEstate, spec: spec);

  static List<SukoonTemplateProjectV33> generateAll() =>
      <SukoonTemplateProjectV33>[
        for (final SukoonAppTemplateV33 t in SukoonAppTemplateV33.values)
          generate(t),
      ];

  static SukoonTemplateProjectV33 generate(
    SukoonAppTemplateV33 template, {
    SukoonProjectRecipeSpec? spec,
  }) {
    final SukoonProjectRecipeSpec effective = spec ?? template.recipe;
    effective.validate();

    // Base file set from the v26 generator, re-pinned to
    // v33.0.0 the same way v29–v32 re-pinned to their refs.
    // main.dart, the widget test and the README are replaced
    // below; domain, screens and the domain test are added.
    final SukoonGeneratedProject base =
        SukoonFlutterProjectGenerator.generateFrom(effective);
    final Map<String, String> files = <String, String>{
      for (final MapEntry<String, String> e in base.files.entries)
        e.key: e.value
            .replaceAll('v26.0.0', sukoonTemplatesV33GitRef)
            .replaceAll('26.0.0', sukoonTemplatesV33Version),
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
        '${const JsonEncoder.withIndent('  ').convert(<String, Object?>{'template': template.id, 'labelAr': template.labelAr, 'sukoonVersion': sukoonTemplatesV33Version, 'sukoonGitRef': sukoonTemplatesV33GitRef, 'domainFile': template.domainFile, 'screens': template.screenFiles, 'appNameAr': effective.appNameAr, 'packageId': effective.packageId})}\n';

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
    return SukoonTemplateProjectV33(
      template: template,
      spec: effective,
      textFiles: files,
      iconPngs: icons,
      zipResult: zip,
    );
  }

  static String _fill(
    String source,
    SukoonAppTemplateV33 template,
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
    SukoonAppTemplateV33 template,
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
// Raw templates with __TOKEN__ placeholders. The generated code
// is ledger editorial: SukoonEditorialHeader + SukoonSpecimenRow,
// solid surfaces, sample data labelled as sample data, exact
// integer arithmetic in the domain files. No letter-spacing on
// Arabic, no gradient text, no emoji icons, no hype copy — the
// pre-publish check scans for exactly those and must pass clean.

const String _mainTemplate = r'''
// __APP_AR__ — تطبيق مولّد من قالب سكون UI v33.0.0.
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

const Map<SukoonAppTemplateV33, String> _domainTemplates =
    <SukoonAppTemplateV33, String>{
      SukoonAppTemplateV33.news: _newsDomainTemplate,
      SukoonAppTemplateV33.sports: _sportsDomainTemplate,
      SukoonAppTemplateV33.realEstate: _realEstateDomainTemplate,
    };

const String _newsDomainTemplate = r'''
// دومين الأخبار: كل عدد محسوب من سجله — القراءات والحفظ أساس
// مسجل زائد فعلك أنت، وتقدم القراءة بالكلمة الكاملة وبالألف
// (permille) بأعداد صحيحة، ووصف المصدر تعريف بيه مش ضمان
// لصحة الخبر: الرسمي ممكن يغلط، وغير المؤكد لازم يتأكد.

/// مصدر أخبار ووصفه المعلن. baseFollowers قبل متابعتك أنت.
class NewsSource {
  const NewsSource({
    required this.id,
    required this.nameAr,
    required this.trustAr,
    required this.baseFollowers,
    required this.following,
  });

  final String id;
  final String nameAr;

  /// وصف المصدر: «مصدر رسمي معلن» / «جهة نشر معروفة» /
  /// «مساهمة مجتمعية» / «غير مؤكد». تعريف، مش حكم على الخبر.
  final String trustAr;
  final int baseFollowers;
  final bool following;
}

/// مقال. wordCount طوله بالكلمات، وreadWords اللي قريته منه.
class Article {
  const Article({
    required this.id,
    required this.sourceAr,
    required this.categoryAr,
    required this.titleAr,
    required this.wordCount,
    required this.readWords,
    required this.baseReads,
    required this.baseSaves,
    required this.saved,
    required this.bookmarked,
  });

  final String id;
  final String sourceAr;
  final String categoryAr;
  final String titleAr;
  final int wordCount;
  final int readWords;
  final int baseReads;
  final int baseSaves;
  final bool saved;
  final bool bookmarked;

  bool get finished => readWords >= wordCount;
}

/// حسابات الأخبار، كلها أعداد صحيحة.
abstract final class NewsMath {
  static const int wordsPerMinute = 180;

  /// بالألف: الجزء × ١٠٠٠ ÷ الكل (قسمة صحيحة لأسفل).
  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  static int followersOf(NewsSource s) =>
      s.baseFollowers + (s.following ? 1 : 0);

  /// القراءات: الأساس زائد قراءتك المخلّصة بالضبط.
  static int readsOf(Article a) => a.baseReads + (a.finished ? 1 : 0);

  static int savesOf(Article a) => a.baseSaves + (a.saved ? 1 : 0);

  static int progressPermille(Article a) =>
      permille(a.readWords, a.wordCount);

  static int remainingWords(Article a) =>
      a.wordCount - a.readWords < 0 ? 0 : a.wordCount - a.readWords;

  /// دقائق القراءة الباقية، مقربة لفوق: ٢٧٠ كلمة = دقيقتين.
  static int remainingMinutes(Article a) =>
      (remainingWords(a) + wordsPerMinute - 1) ~/ wordsPerMinute;

  static int finishedCount(List<Article> articles) =>
      articles.where((Article a) => a.finished).length;

  static int savedCount(List<Article> articles) =>
      articles.where((Article a) => a.saved).length;

  static int bookmarkedCount(List<Article> articles) =>
      articles.where((Article a) => a.bookmarked).length;

  static int categoryCount(List<Article> articles, String categoryAr) =>
      articles.where((Article a) => a.categoryAr == categoryAr).length;

  static int totalWords(List<Article> articles) =>
      articles.fold(0, (int s, Article a) => s + a.wordCount);

  static int totalReadWords(List<Article> articles) =>
      articles.fold(0, (int s, Article a) => s + a.readWords);

  static int overallProgressPermille(List<Article> articles) =>
      permille(totalReadWords(articles), totalWords(articles));

  /// دقائق الملخص الباقية: مجموع باقي كل مقال في الطابور.
  static int digestRemainingMinutes(List<Article> queue) =>
      queue.fold(0, (int s, Article a) => s + remainingMinutes(a));

  /// بالألف كنسبة بعشرية واحدة: 375 تبقى "37.5٪".
  static String formatPermille(int permille) =>
      '${permille ~/ 10}.${permille % 10}٪';
}

/// بيانات تجريبية للعرض — بدّلها بسجلك الحقيقي.
abstract final class NewsSample {
  static const List<NewsSource> sources = <NewsSource>[
    NewsSource(id: 'wire', nameAr: 'وكالة النيل للأنباء', trustAr: 'مصدر رسمي معلن', baseFollowers: 48200, following: true),
    NewsSource(id: 'paper', nameAr: 'جريدة الحي', trustAr: 'جهة نشر معروفة', baseFollowers: 23150, following: true),
    NewsSource(id: 'flash', nameAr: 'برق الأخبار', trustAr: 'غير مؤكد — ما تعتمدش عليه لوحده', baseFollowers: 980, following: false),
  ];

  static const List<Article> articles = <Article>[
    Article(id: 'a1', sourceAr: 'وكالة النيل للأنباء', categoryAr: 'محلي', titleAr: 'افتتاح محطة مترو جديدة في شرق القاهرة', wordCount: 720, readWords: 0, baseReads: 12400, baseSaves: 860, saved: false, bookmarked: false),
    Article(id: 'a2', sourceAr: 'جريدة الحي', categoryAr: 'اقتصاد', titleAr: 'أسعار الخضار في السوق: إيه اللي نزل وإيه اللي ثبت', wordCount: 1080, readWords: 1080, baseReads: 8300, baseSaves: 512, saved: false, bookmarked: true),
    Article(id: 'a3', sourceAr: 'مختبر التقنية', categoryAr: 'تقنية', titleAr: 'بطارية الهاتف بتخلص بسرعة؟ الأسباب بالأرقام', wordCount: 540, readWords: 270, baseReads: 4100, baseSaves: 390, saved: true, bookmarked: false),
    Article(id: 'a4', sourceAr: 'جريدة الحي', categoryAr: 'ثقافة', titleAr: 'مكتبة الحي بترجع تفتح أبوابها بعد الترميم', wordCount: 900, readWords: 0, baseReads: 2600, baseSaves: 275, saved: true, bookmarked: false),
    Article(id: 'a5', sourceAr: 'برق الأخبار', categoryAr: 'عالم', titleAr: 'خبر عاجل متداول عن اتفاق تجاري جديد', wordCount: 360, readWords: 0, baseReads: 15000, baseSaves: 120, saved: false, bookmarked: false),
  ];

  /// طابور الملخص: أول مقالين لسه ما خلصوش.
  static const List<Article> digest = <Article>[
    Article(id: 'a1', sourceAr: 'وكالة النيل للأنباء', categoryAr: 'محلي', titleAr: 'افتتاح محطة مترو جديدة في شرق القاهرة', wordCount: 720, readWords: 0, baseReads: 12400, baseSaves: 860, saved: false, bookmarked: false),
    Article(id: 'a3', sourceAr: 'مختبر التقنية', categoryAr: 'تقنية', titleAr: 'بطارية الهاتف بتخلص بسرعة؟ الأسباب بالأرقام', wordCount: 540, readWords: 270, baseReads: 4100, baseSaves: 390, saved: true, bookmarked: false),
  ];
}
''';

const String _sportsDomainTemplate = r'''
// دومين الرياضة: النتيجة محسوبة من أحداث المباراة — الهدف
// والجزاء لفريقهم، والعكسي للفريق التاني — والجدول (نقاط
// وفارق أهداف) بيتحسب من المباريات المنتهية بس. تقدم النقاط
// بالألف (permille) من أقصى نقاط ممكنة.

/// فريق. baseFollowers قبل متابعتك أنت.
class Team {
  const Team({
    required this.id,
    required this.nameAr,
    required this.baseFollowers,
    required this.following,
  });

  final String id;
  final String nameAr;
  final int baseFollowers;
  final bool following;
}

/// حدث في مباراة: kind هي goal أو penalty أو ownGoal أو card.
class MatchEvent {
  const MatchEvent({
    required this.teamId,
    required this.kind,
    required this.minute,
    required this.playerAr,
  });

  final String teamId;
  final String kind;
  final int minute;
  final String playerAr;
}

/// مباراة من غير حقل نتيجة: الأهداف بتتعد من الأحداث.
class Match {
  const Match({
    required this.id,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.finished,
    required this.liveMinute,
    required this.events,
  });

  final String id;
  final String homeTeamId;
  final String awayTeamId;
  final bool finished;

  /// الدقيقة الحالية لو شغالة، والأخيرة لو انتهت.
  final int liveMinute;
  final List<MatchEvent> events;

  int goalsFor(String teamId) {
    int goals = 0;
    for (final MatchEvent e in events) {
      if (e.kind == 'goal' || e.kind == 'penalty') {
        if (e.teamId == teamId) goals++;
      } else if (e.kind == 'ownGoal') {
        if (e.teamId != teamId) goals++;
      }
    }
    return goals;
  }

  int get homeGoals => goalsFor(homeTeamId);
  int get awayGoals => goalsFor(awayTeamId);
}

/// سطر جدول محسوب: النقاط ٣ للفوز وواحدة للتعادل.
class StandingRow {
  const StandingRow({
    required this.teamId,
    required this.played,
    required this.won,
    required this.drawn,
    required this.lost,
    required this.goalsFor,
    required this.goalsAgainst,
  });

  final String teamId;
  final int played;
  final int won;
  final int drawn;
  final int lost;
  final int goalsFor;
  final int goalsAgainst;

  int get goalDifference => goalsFor - goalsAgainst;
  int get points => won * 3 + drawn;
}

/// حسابات الرياضة، كلها أعداد صحيحة.
abstract final class SportsMath {
  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  static int followersOf(Team t) => t.baseFollowers + (t.following ? 1 : 0);

  /// الجدول من المنتهية بس: نقاط، ثم فارق، ثم أهداف مسجلة.
  static List<StandingRow> standings(
    List<Team> teams,
    List<Match> matches,
  ) {
    final List<StandingRow> rows = <StandingRow>[
      for (final Team t in teams) _rowFor(t.id, matches),
    ]..sort((StandingRow a, StandingRow b) {
      if (a.points != b.points) return b.points.compareTo(a.points);
      if (a.goalDifference != b.goalDifference) {
        return b.goalDifference.compareTo(a.goalDifference);
      }
      if (a.goalsFor != b.goalsFor) return b.goalsFor.compareTo(a.goalsFor);
      return a.teamId.compareTo(b.teamId);
    });
    return rows;
  }

  static StandingRow _rowFor(String teamId, List<Match> matches) {
    int played = 0, won = 0, drawn = 0, lost = 0, gf = 0, ga = 0;
    for (final Match m in matches) {
      if (!m.finished) continue;
      if (m.homeTeamId != teamId && m.awayTeamId != teamId) continue;
      played++;
      final int mine = m.goalsFor(teamId);
      final int theirs = m.homeGoals + m.awayGoals - mine;
      gf += mine;
      ga += theirs;
      if (mine > theirs) {
        won++;
      } else if (mine == theirs) {
        drawn++;
      } else {
        lost++;
      }
    }
    return StandingRow(
      teamId: teamId,
      played: played,
      won: won,
      drawn: drawn,
      lost: lost,
      goalsFor: gf,
      goalsAgainst: ga,
    );
  }

  /// نقاط الفريق بالألف من أقصى نقاط لعبها (لعب × ٣).
  static int pointsPermille(StandingRow row) =>
      permille(row.points, row.played * 3);

  /// أهداف لاعب من أحداث الأهداف؛ العكسي ما بيتحسبش لصاحبه.
  static int goalsOfPlayer(List<Match> matches, String playerAr) {
    int goals = 0;
    for (final Match m in matches) {
      for (final MatchEvent e in m.events) {
        if (e.playerAr == playerAr &&
            (e.kind == 'goal' || e.kind == 'penalty')) {
          goals++;
        }
      }
    }
    return goals;
  }

  static int finishedGoals(List<Match> matches) => matches
      .where((Match m) => m.finished)
      .fold(0, (int s, Match m) => s + m.homeGoals + m.awayGoals);
}

/// بيانات تجريبية للعرض — بدّلها بسجلك الحقيقي.
abstract final class SportsSample {
  static const List<Team> teams = <Team>[
    Team(id: 'ahly', nameAr: 'الأهلي', baseFollowers: 912000, following: true),
    Team(id: 'zamalek', nameAr: 'الزمالك', baseFollowers: 845000, following: false),
    Team(id: 'pyramids', nameAr: 'بيراميدز', baseFollowers: 210000, following: false),
    Team(id: 'masry', nameAr: 'المصري', baseFollowers: 143000, following: false),
  ];

  static const List<Match> matches = <Match>[
    Match(id: 'm1', homeTeamId: 'ahly', awayTeamId: 'zamalek', finished: true, liveMinute: 94, events: <MatchEvent>[
      MatchEvent(teamId: 'ahly', kind: 'goal', minute: 12, playerAr: 'كريم سامي'),
      MatchEvent(teamId: 'ahly', kind: 'goal', minute: 55, playerAr: 'كريم سامي'),
      MatchEvent(teamId: 'zamalek', kind: 'goal', minute: 70, playerAr: 'يوسف ناصر'),
    ]),
    Match(id: 'm2', homeTeamId: 'pyramids', awayTeamId: 'masry', finished: true, liveMinute: 92, events: <MatchEvent>[
      MatchEvent(teamId: 'masry', kind: 'goal', minute: 30, playerAr: 'حسام عادل'),
      MatchEvent(teamId: 'pyramids', kind: 'penalty', minute: 78, playerAr: 'عمر رشاد'),
    ]),
    Match(id: 'm3', homeTeamId: 'zamalek', awayTeamId: 'pyramids', finished: true, liveMinute: 91, events: <MatchEvent>[
      MatchEvent(teamId: 'zamalek', kind: 'goal', minute: 41, playerAr: 'أحمد فؤاد'),
    ]),
    Match(id: 'm4', homeTeamId: 'masry', awayTeamId: 'ahly', finished: true, liveMinute: 93, events: <MatchEvent>[
      MatchEvent(teamId: 'ahly', kind: 'goal', minute: 20, playerAr: 'سيف الدين'),
      MatchEvent(teamId: 'masry', kind: 'ownGoal', minute: 66, playerAr: 'وليد منصور'),
    ]),
    Match(id: 'm5', homeTeamId: 'zamalek', awayTeamId: 'masry', finished: false, liveMinute: 67, events: <MatchEvent>[
      MatchEvent(teamId: 'zamalek', kind: 'goal', minute: 23, playerAr: 'أحمد فؤاد'),
      MatchEvent(teamId: 'masry', kind: 'penalty', minute: 51, playerAr: 'حسام عادل'),
    ]),
  ];
}
''';

const String _realEstateDomainTemplate = r'''
// دومين العقارات: الفلوس بالقرش (عدد صحيح) من أول سطر لآخر
// سطر. سعر المتر مقسوم لأسفل وباقيه معلن فالهوية ثابتة
// بالقرش، والقسط الشهري أصغر مبلغ صحيح يخلّص القرض في مدته
// بفايدة شهرية مقسومة لأسفل — بحث ثنائي بأعداد صحيحة، من
// غير أي عدد عشري جنب الفلوس. نسبة القسط للدخل بالألف
// (permille).

/// إعلان عقاري. السعر بالقرش: 485000000 يعني 4850000.00 جنيه.
class Listing {
  const Listing({
    required this.id,
    required this.titleAr,
    required this.districtAr,
    required this.kindAr,
    required this.statusAr,
    required this.pricePiasters,
    required this.areaSqm,
    required this.rooms,
    required this.baseViews,
    required this.baseFavorites,
    required this.favorite,
    required this.viewed,
  });

  final String id;
  final String titleAr;
  final String districtAr;
  final String kindAr;

  /// «متاحة» / «محجوزة» / «اتباعت» — مكتوبة، مش مخفية.
  final String statusAr;
  final int pricePiasters;
  final int areaSqm;
  final int rooms;
  final int baseViews;
  final int baseFavorites;
  final bool favorite;
  final bool viewed;

  /// سعر المتر بالقرش، مقسوم لأسفل.
  int get pricePerSqmPiasters => pricePiasters ~/ areaSqm;

  /// الباقي بعد سعر المتر المقسوم، بالقرش.
  int get pricePerSqmRemainderPiasters => pricePiasters % areaSqm;
}

/// حسابات العقارات والتمويل، كلها أعداد صحيحة.
abstract final class RealEstateMath {
  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  static int viewsOf(Listing l) => l.baseViews + (l.viewed ? 1 : 0);

  static int favoritesOf(Listing l) =>
      l.baseFavorites + (l.favorite ? 1 : 0);

  /// المقدم بالقرش: السعر × الألفية ÷ ١٠٠٠ (لأسفل).
  static int downPaymentPiasters(int pricePiasters, int downPermille) =>
      pricePiasters * downPermille ~/ 1000;

  static int loanPiasters(int pricePiasters, int downPermille) =>
      pricePiasters - downPaymentPiasters(pricePiasters, downPermille);

  /// فايدة شهر واحد على الرصيد، مقسومة لأسفل:
  /// الرصيد × الفايدة السنوية بنقاط الأساس ÷ ١٢٠٠٠٠.
  static int monthlyInterestPiasters(int balancePiasters, int annualBp) =>
      balancePiasters * annualBp ~/ 120000;

  static bool _amortises(
    int principalPiasters,
    int annualBp,
    int months,
    int paymentPiasters,
  ) {
    int balance = principalPiasters;
    for (int m = 0; m < months && balance > 0; m++) {
      final int interest = monthlyInterestPiasters(balance, annualBp);
      final int due = balance + interest;
      final int pay = paymentPiasters < due ? paymentPiasters : due;
      balance -= pay - interest;
    }
    return balance <= 0;
  }

  /// أصغر قسط شهري بالقرش يخلّص القرض جوه المدة.
  static int monthlyPaymentPiasters(
    int principalPiasters,
    int annualBp,
    int months,
  ) {
    if (principalPiasters <= 0) return 0;
    int lo = (principalPiasters + months - 1) ~/ months;
    int hi = principalPiasters +
        monthlyInterestPiasters(principalPiasters, annualBp);
    while (lo < hi) {
      final int mid = (lo + hi) ~/ 2;
      if (_amortises(principalPiasters, annualBp, months, mid)) {
        hi = mid;
      } else {
        lo = mid + 1;
      }
    }
    return lo;
  }

  /// مجموع المدفوع على كامل المدة، بالقرش.
  static int totalPaidPiasters(
    int principalPiasters,
    int annualBp,
    int months,
  ) {
    final int payment =
        monthlyPaymentPiasters(principalPiasters, annualBp, months);
    int balance = principalPiasters;
    int total = 0;
    for (int m = 0; m < months && balance > 0; m++) {
      final int interest = monthlyInterestPiasters(balance, annualBp);
      final int due = balance + interest;
      final int pay = payment < due ? payment : due;
      total += pay;
      balance -= pay - interest;
    }
    return total;
  }

  /// القسط بالألف من الدخل الشهري.
  static int housingRatioPermille(int paymentPiasters, int incomePiasters) =>
      permille(paymentPiasters, incomePiasters);
}

/// قرش لصيغة جنيه: 4221753 تبقى "42217.53 ج.م".
String formatEgp(int piasters) {
  final int pounds = piasters ~/ 100;
  final int rest = piasters % 100;
  return '$pounds.${rest.toString().padLeft(2, '0')} ج.م';
}

/// بيانات تجريبية للعرض — بدّلها بسجلك الحقيقي.
abstract final class RealEstateSample {
  static const List<Listing> listings = <Listing>[
    Listing(id: 'l1', titleAr: 'شقة هادية بإطلالة مفتوحة', districtAr: 'التجمع الخامس', kindAr: 'شقة', statusAr: 'متاحة', pricePiasters: 485000000, areaSqm: 145, rooms: 3, baseViews: 1840, baseFavorites: 96, favorite: true, viewed: true),
    Listing(id: 'l2', titleAr: 'شقة قريبة من المترو', districtAr: 'مدينة نصر', kindAr: 'شقة', statusAr: 'متاحة', pricePiasters: 320000000, areaSqm: 118, rooms: 3, baseViews: 2215, baseFavorites: 121, favorite: false, viewed: false),
    Listing(id: 'l3', titleAr: 'فيلا بحديقة خاصة', districtAr: 'الشيخ زايد', kindAr: 'فيلا', statusAr: 'متاحة', pricePiasters: 1275000000, areaSqm: 340, rooms: 5, baseViews: 987, baseFavorites: 64, favorite: true, viewed: false),
    Listing(id: 'l7', titleAr: 'قطعة أرض على شارع رئيسي', districtAr: 'العاصمة الإدارية', kindAr: 'أرض', statusAr: 'متاحة', pricePiasters: 260000000, areaSqm: 400, rooms: 0, baseViews: 764, baseFavorites: 41, favorite: false, viewed: false),
  ];

  /// افتراضات التمويل المعلنة: مقدم ٣٠٪، فايدة ١٤٪ سنويًا،
  /// ٢٠ سنة، ودخل شهري ١٢٥٠٠٠ جنيه.
  static const int downPermille = 300;
  static const int annualRateBp = 1400;
  static const int termMonths = 240;
  static const int monthlyIncomePiasters = 12500000;
}
''';

const Map<SukoonAppTemplateV33, List<String>> _screenTemplates =
    <SukoonAppTemplateV33, List<String>>{
      SukoonAppTemplateV33.news: <String>[
        _newsHeadlinesTemplate,
        _newsDigestTemplate,
        _newsSourcesTemplate,
      ],
      SukoonAppTemplateV33.sports: <String>[
        _sportsMatchesTemplate,
        _sportsStandingsTemplate,
        _sportsScorersTemplate,
      ],
      SukoonAppTemplateV33.realEstate: <String>[
        _realEstateListingsTemplate,
        _realEstateCompareTemplate,
        _realEstateMortgageTemplate,
      ],
    };

const String _newsHeadlinesTemplate = r'''
// عناوين الأخبار: دفتر هادئ — كل مقال سطر بتقدم قراءته
// وقراءاته المحسوبين من ملف الدومين. البيانات تجريبية
// (NewsSample) لحد ما تربط سجلك الحقيقي.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/news_domain.dart';

class HeadlinesScreen extends StatelessWidget {
  const HeadlinesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<Article> articles = NewsSample.articles;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · العناوين',
              title: '${articles.length} مقالات، خلّصت '
                  '${NewsMath.finishedCount(articles)}',
              lede: 'تقدم القراءة '
                  '${NewsMath.formatPermille(NewsMath.overallProgressPermille(articles))} '
                  'من الكلمات كلها، والمحفوظ '
                  '${NewsMath.savedCount(articles)}. بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < articles.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: '${articles[i].categoryAr} — ${articles[i].titleAr}',
                value: articles[i].finished
                    ? 'خلّصته'
                    : 'تقدم ${NewsMath.formatPermille(NewsMath.progressPermille(articles[i]))}',
                note: '${articles[i].sourceAr} '
                    '· قراءات ${NewsMath.readsOf(articles[i])} '
                    '· حفظ ${NewsMath.savesOf(articles[i])}'
                    '${articles[i].bookmarked ? ' · علامة مفضلة' : ''}',
                showHairline: i + 1 < articles.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _newsDigestTemplate = r'''
// ملخص القراءة: الطابور بالترتيب ودقائق باقية محسوبة من
// الكلمات اللي لسه ما اتقريتش. البيانات تجريبية (NewsSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/news_domain.dart';

class DigestScreen extends StatelessWidget {
  const DigestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<Article> queue = NewsSample.digest;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الملخص',
              title: '${queue.length} مقالات في الطابور',
              lede: 'باقي ${NewsMath.digestRemainingMinutes(queue)} '
                  'دقائق قراءة على سرعة '
                  '${NewsMath.wordsPerMinute} كلمة في الدقيقة. '
                  'بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < queue.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: queue[i].titleAr,
                value: 'باقي ${NewsMath.remainingMinutes(queue[i])} دقائق',
                note: '${queue[i].categoryAr} · ${queue[i].sourceAr} '
                    '· تقدم ${NewsMath.formatPermille(NewsMath.progressPermille(queue[i]))}',
                showHairline: i + 1 < queue.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _newsSourcesTemplate = r'''
// مصادر الأخبار: كل مصدر سطر بوصفه المعلن ومتابعيه
// المحسوبين. الوصف تعريف بالمصدر مش ضمان لصحة الخبر —
// الرسمي ممكن يغلط وغير المؤكد لازم يتأكد. بيانات تجريبية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/news_domain.dart';

class SourcesScreen extends StatelessWidget {
  const SourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<NewsSource> sources = NewsSample.sources;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · المصادر',
              title: '${sources.length} مصادر موصوفة بصدق',
              lede: 'عدد المتابعين بيزيد واحد بالضبط لما تتابع، '
                  'وبينقص واحد لما تلغي. بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < sources.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: sources[i].nameAr,
                value: 'متابعين ${NewsMath.followersOf(sources[i])}',
                note: '${sources[i].trustAr} '
                    '· ${sources[i].following ? 'بتتابعه' : 'مش بتتابعه'}',
                showHairline: i + 1 < sources.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _sportsMatchesTemplate = r'''
// مباريات الرياضة: دفتر هادئ — كل مباراة سطر بنتيجتها
// المحسوبة من أحداثها في ملف الدومين، والشغالة مكتوب
// دقيقتها. البيانات تجريبية (SportsSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/sports_domain.dart';

class MatchesScreen extends StatelessWidget {
  const MatchesScreen({super.key});

  String _teamAr(String id) => SportsSample.teams
      .firstWhere((Team t) => t.id == id)
      .nameAr;

  @override
  Widget build(BuildContext context) {
    const List<Match> matches = SportsSample.matches;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · المباريات',
              title: '${matches.length} مباريات في السجل',
              lede: 'أهداف المنتهية '
                  '${SportsMath.finishedGoals(matches)}، والنتيجة '
                  'بتتعد من الأحداث مش مكتوبة جاهزة. '
                  'بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < matches.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: '${_teamAr(matches[i].homeTeamId)} × '
                    '${_teamAr(matches[i].awayTeamId)}',
                value: '${matches[i].homeGoals} – ${matches[i].awayGoals}',
                note: matches[i].finished
                    ? 'انتهت في الدقيقة ${matches[i].liveMinute}'
                    : 'شغالة — الدقيقة ${matches[i].liveMinute}، '
                          'ولسه ما دخلتش الجدول',
                showHairline: i + 1 < matches.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _sportsStandingsTemplate = r'''
// جدول الرياضة: نقاط وفارق أهداف محسوبين من المباريات
// المنتهية بس، بترتيب نقاط ثم فارق ثم أهداف مسجلة.
// البيانات تجريبية (SportsSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/sports_domain.dart';

class StandingsScreen extends StatelessWidget {
  const StandingsScreen({super.key});

  String _teamAr(String id) => SportsSample.teams
      .firstWhere((Team t) => t.id == id)
      .nameAr;

  @override
  Widget build(BuildContext context) {
    final List<StandingRow> table = SportsMath.standings(
      SportsSample.teams,
      SportsSample.matches,
    );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الجدول',
              title: '${_teamAr(table.first.teamId)} متصدر '
                  'بـ${table.first.points} نقاط',
              lede: 'المباراة الشغالة ما بتدخلش الجدول قبل ما '
                  'تخلص. بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < table.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: _teamAr(table[i].teamId),
                value: '${table[i].points} نقاط · فارق '
                    '${table[i].goalDifference}',
                note: 'لعب ${table[i].played} · فاز ${table[i].won} '
                    '· اتعادل ${table[i].drawn} · خسر ${table[i].lost} '
                    '· سجل ${table[i].goalsFor} '
                    'واستقبل ${table[i].goalsAgainst}',
                showHairline: i + 1 < table.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _sportsScorersTemplate = r'''
// هدافو الرياضة: أهداف كل لاعب محسوبة من أحداث الأهداف،
// والهدف العكسي ما بيتحسبش لصاحبه. بيانات تجريبية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/sports_domain.dart';

class ScorersScreen extends StatelessWidget {
  const ScorersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<String> players = <String>[
      'كريم سامي',
      'يوسف ناصر',
      'أحمد فؤاد',
      'حسام عادل',
      'عمر رشاد',
      'سيف الدين',
    ];
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الهدافون',
              title: 'الأهداف محسوبة من الأحداث',
              lede: 'الجزاء بيتحسب هدف، والعكسي بيتحسب للفريق '
                  'التاني مش لصاحبه. بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < players.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: players[i],
                value: '${SportsMath.goalsOfPlayer(SportsSample.matches, players[i])} أهداف',
                note: 'من أحداث المباريات المسجلة في السجل',
                showHairline: i + 1 < players.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _realEstateListingsTemplate = r'''
// إعلانات العقارات: دفتر هادئ — كل إعلان سطر بسعره بالجنيه
// والقرش وسعر متره وحالته المكتوبة. البيانات تجريبية
// (RealEstateSample) لحد ما تربط سجلك الحقيقي.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/real_estate_domain.dart';

class ListingsScreen extends StatelessWidget {
  const ListingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<Listing> listings = RealEstateSample.listings;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الإعلانات',
              title: '${listings.length} إعلانات في السجل',
              lede: 'الأسعار بالقرش المضبوط، وسعر المتر مقسوم '
                  'وباقيه معلن في الدومين. بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < listings.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: '${listings[i].titleAr} — ${listings[i].districtAr}',
                value: formatEgp(listings[i].pricePiasters),
                note: '${listings[i].kindAr} · ${listings[i].areaSqm} م² '
                    '· المتر ${formatEgp(listings[i].pricePerSqmPiasters)} '
                    '· ${listings[i].statusAr} '
                    '· مشاهدات ${RealEstateMath.viewsOf(listings[i])}',
                showHairline: i + 1 < listings.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _realEstateCompareTemplate = r'''
// مقارنة العقارات: الإعلانات جنب بعض بسعر المتر والمساحة
// والمفضلة المحسوبة. البيانات تجريبية (RealEstateSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/real_estate_domain.dart';

class CompareScreen extends StatelessWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<Listing> listings = RealEstateSample.listings;
    final Listing cheapest = listings.reduce(
      (Listing a, Listing b) =>
          a.pricePerSqmPiasters <= b.pricePerSqmPiasters ? a : b,
    );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · المقارنة',
              title: 'أرخص متر: ${cheapest.titleAr}',
              lede: 'المتر بـ${formatEgp(cheapest.pricePerSqmPiasters)} '
                  'في ${cheapest.districtAr}. بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < listings.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: listings[i].titleAr,
                value: 'المتر ${formatEgp(listings[i].pricePerSqmPiasters)}',
                note: '${listings[i].areaSqm} م² · ${listings[i].rooms} غرف '
                    '· مفضلة ${RealEstateMath.favoritesOf(listings[i])}'
                    '${listings[i].id == cheapest.id ? ' · أرخص متر' : ''}',
                showHairline: i + 1 < listings.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _realEstateMortgageTemplate = r'''
// تمويل العقارات: مقدم وقرض وقسط شهري بأعداد صحيحة على
// افتراضات معلنة، ونسبة القسط للدخل بالألف. بيانات تجريبية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/real_estate_domain.dart';

class MortgageScreen extends StatelessWidget {
  const MortgageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Listing listing = RealEstateSample.listings.first;
    final int down = RealEstateMath.downPaymentPiasters(
      listing.pricePiasters,
      RealEstateSample.downPermille,
    );
    final int loan = RealEstateMath.loanPiasters(
      listing.pricePiasters,
      RealEstateSample.downPermille,
    );
    final int monthly = RealEstateMath.monthlyPaymentPiasters(
      loan,
      RealEstateSample.annualRateBp,
      RealEstateSample.termMonths,
    );
    final int ratio = RealEstateMath.housingRatioPermille(
      monthly,
      RealEstateSample.monthlyIncomePiasters,
    );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · التمويل',
              title: 'القسط ${formatEgp(monthly)} شهريًا',
              lede: 'لـ«${listing.titleAr}» بمقدم ٣٠٪ وفايدة ١٤٪ '
                  'سنويًا على ٢٠ سنة — افتراضات معلنة وبيانات '
                  'تجريبية، عدّلها على حالتك.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            SukoonSpecimenRow(
              index: '٠١',
              label: 'المقدم',
              value: formatEgp(down),
              note: '٣٠٪ من ${formatEgp(listing.pricePiasters)}',
            ),
            SukoonSpecimenRow(
              index: '٠٢',
              label: 'القرض',
              value: formatEgp(loan),
              note: 'السعر ناقص المقدم، بالقرش المضبوط',
            ),
            SukoonSpecimenRow(
              index: '٠٣',
              label: 'نسبة القسط للدخل',
              value: '${ratio ~/ 10}.${ratio % 10}٪',
              note: ratio <= 350
                  ? 'جوه قاعدة ٣٥٪ المتعارف عليها'
                  : 'فوق قاعدة ٣٥٪ المتعارف عليها',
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

const Map<SukoonAppTemplateV33, String> _domainTestTemplates =
    <SukoonAppTemplateV33, String>{
      SukoonAppTemplateV33.news: _newsDomainTestTemplate,
      SukoonAppTemplateV33.sports: _sportsDomainTestTemplate,
      SukoonAppTemplateV33.realEstate: _realEstateDomainTestTemplate,
    };

const String _newsDomainTestTemplate = r'''
// اختبارات دومين الأخبار: أعداد مشتقة (أساس + فعلك) وتقدم
// قراءة بالألف وملخص بالدقائق، من البيانات التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/news_domain.dart';

void main() {
  test('القراءات والحفظ والمتابعون: الأساس زائد فعلك بالضبط', () {
    const List<Article> articles = NewsSample.articles;
    // مقال الاقتصاد أساسه 8300 وانت خلّصته: 8301.
    expect(NewsMath.readsOf(articles[1]), 8301);
    expect(NewsMath.readsOf(articles[0]), 12400);
    // مقال التقنية أساس حفظه 390 وانت حافظه: 391.
    expect(NewsMath.savesOf(articles[2]), 391);
    // الوكالة أساسها 48200 وانت بتتابعها: 48201.
    expect(NewsMath.followersOf(NewsSample.sources[0]), 48201);
    expect(NewsMath.followersOf(NewsSample.sources[2]), 980);
    expect(NewsMath.finishedCount(articles), 1);
    expect(NewsMath.savedCount(articles), 2);
    expect(NewsMath.bookmarkedCount(articles), 1);
    expect(NewsMath.categoryCount(articles, 'ثقافة'), 1);
  });

  test('التقدم بالألف والملخص بالدقائق', () {
    const List<Article> articles = NewsSample.articles;
    // 270 من 540 كلمة يعني 500 بالألف بالضبط.
    expect(NewsMath.progressPermille(articles[2]), 500);
    expect(NewsMath.remainingWords(articles[2]), 270);
    expect(NewsMath.remainingMinutes(articles[2]), 2);
    // الكلمات كلها 3600 وقريت 1350: 375 بالألف.
    expect(NewsMath.totalWords(articles), 3600);
    expect(NewsMath.totalReadWords(articles), 1350);
    expect(NewsMath.overallProgressPermille(articles), 375);
    expect(NewsMath.formatPermille(375), '37.5٪');
    // الملخص: 720 كلمة (4 دقائق) + باقي 270 (دقيقتين) = 6.
    expect(NewsMath.digestRemainingMinutes(NewsSample.digest), 6);
  });
}
''';

const String _sportsDomainTestTemplate = r'''
// اختبارات دومين الرياضة: نتيجة من الأحداث وجدول محسوب من
// المنتهية بس وهدافون، من البيانات التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/sports_domain.dart';

void main() {
  test('النتيجة بتتعد من الأحداث والعكسي للفريق التاني', () {
    const List<Match> matches = SportsSample.matches;
    expect(matches[0].homeGoals, 2);
    expect(matches[0].awayGoals, 1);
    // المصري × الأهلي: هدف سيف الدين + عكسي وليد منصور = 0-2.
    expect(matches[3].homeGoals, 0);
    expect(matches[3].awayGoals, 2);
    // الشغالة 1-1 في الدقيقة 67 ولسه برّه الجدول.
    expect(matches[4].homeGoals, 1);
    expect(matches[4].awayGoals, 1);
    expect(SportsMath.finishedGoals(matches), 8);
  });

  test('الجدول: نقاط وفارق محسوبين والشغالة ما بتدخلش', () {
    final List<StandingRow> table = SportsMath.standings(
      SportsSample.teams,
      SportsSample.matches,
    );
    // الأهلي فاز مرتين: 6 نقاط، سجل 4 واستقبل 1.
    expect(table[0].teamId, 'ahly');
    expect(table[0].points, 6);
    expect(table[0].goalDifference, 3);
    expect(table[0].played, 2);
    // الزمالك فوز وخسارة: 3 نقاط وفارق صفر — مباراته
    // الشغالة ما اتحسبتش، ففضل لعب 2 بس.
    expect(table[1].teamId, 'zamalek');
    expect(table[1].points, 3);
    expect(table[1].goalDifference, 0);
    expect(table[1].played, 2);
    // بيراميدز والمصري نقطة لكل واحد، بيراميدز قبل بفارقه.
    expect(table[2].teamId, 'pyramids');
    expect(table[2].goalDifference, -1);
    expect(table[3].teamId, 'masry');
    expect(table[3].goalDifference, -2);
    // نقاط الأهلي بالألف من أقصاها: 6 من 6 يعني 1000.
    expect(SportsMath.pointsPermille(table[0]), 1000);
    expect(SportsMath.followersOf(SportsSample.teams[0]), 912001);
  });

  test('الهدافون من الأحداث والعكسي مش بيتحسب لصاحبه', () {
    const List<Match> matches = SportsSample.matches;
    expect(SportsMath.goalsOfPlayer(matches, 'كريم سامي'), 2);
    expect(SportsMath.goalsOfPlayer(matches, 'أحمد فؤاد'), 2);
    expect(SportsMath.goalsOfPlayer(matches, 'حسام عادل'), 2);
    expect(SportsMath.goalsOfPlayer(matches, 'وليد منصور'), 0);
  });
}
''';

const String _realEstateDomainTestTemplate = r'''
// اختبارات دومين العقارات: سعر متر بباقيه وقسط تمويل بأعداد
// صحيحة ونسبة دخل بالألف، من البيانات التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/real_estate_domain.dart';

void main() {
  test('سعر المتر: الهوية ثابتة بالقرش مع الباقي', () {
    const List<Listing> listings = RealEstateSample.listings;
    // 485000000 ÷ 145 = 3344827 والباقي 85 قرش.
    expect(listings[0].pricePerSqmPiasters, 3344827);
    expect(listings[0].pricePerSqmRemainderPiasters, 85);
    for (final Listing l in listings) {
      expect(
        l.pricePerSqmPiasters * l.areaSqm +
            l.pricePerSqmRemainderPiasters,
        l.pricePiasters,
      );
    }
    // الأرض أرخص متر: 260000000 ÷ 400 = 650000 بالضبط.
    expect(listings[3].pricePerSqmPiasters, 650000);
    expect(listings[3].pricePerSqmRemainderPiasters, 0);
    // المشاهدات والمفضلة: الأساس زائد فعلك.
    expect(RealEstateMath.viewsOf(listings[0]), 1841);
    expect(RealEstateMath.favoritesOf(listings[0]), 97);
    expect(formatEgp(485000000), '4850000.00 ج.م');
  });

  test('التمويل: مقدم وقرض وقسط صحيح ونسبة دخل', () {
    const Listing listing = RealEstateSample.listings.first;
    // مقدم 30٪ من 485000000 = 145500000، والقرض الباقي.
    final int down = RealEstateMath.downPaymentPiasters(
      listing.pricePiasters,
      RealEstateSample.downPermille,
    );
    expect(down, 145500000);
    final int loan = RealEstateMath.loanPiasters(
      listing.pricePiasters,
      RealEstateSample.downPermille,
    );
    expect(loan, 339500000);
    // فايدة 14٪ على 240 شهر: القسط 4221753 قرش بالضبط.
    final int monthly = RealEstateMath.monthlyPaymentPiasters(
      loan,
      RealEstateSample.annualRateBp,
      RealEstateSample.termMonths,
    );
    expect(monthly, 4221753);
    expect(formatEgp(monthly), '42217.53 ج.م');
    // مجموع المدفوع أكبر من القرض بالفايدة، وأقل من قسط
    // كامل مضروب في المدة (آخر قسط أصغر).
    final int total = RealEstateMath.totalPaidPiasters(
      loan,
      RealEstateSample.annualRateBp,
      RealEstateSample.termMonths,
    );
    expect(total, greaterThan(loan));
    expect(total, lessThan(monthly * RealEstateSample.termMonths));
    // القسط 337 بالألف من دخل 12500000 قرش — جوه قاعدة 35٪.
    expect(
      RealEstateMath.housingRatioPermille(
        monthly,
        RealEstateSample.monthlyIncomePiasters,
      ),
      337,
    );
    // من غير فايدة: 100000 على 3 شهور قسطها 33334.
    expect(RealEstateMath.monthlyPaymentPiasters(100000, 0, 3), 33334);
    expect(RealEstateMath.totalPaidPiasters(100000, 0, 3), 100000);
  });
}
''';

const String _readmeTemplate = r'''
# __APP_AR__ (__APP_EN__)

__DESCRIPTION_AR__

مشروع Flutter مولّد من قالب سكون UI v33.0.0: ثلاث شاشات دفترية
(__LABEL1__، __LABEL2__، __LABEL3__) وملف دومين نقي
`__DOMAIN_FILE__` حساباته بأعداد صحيحة ومتغطية باختبارات.
الحزمة `__PACKAGE_ID__`، وسكون مثبّتة على إصدار `v33.0.0`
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
- `__DOMAIN_FILE__` — الحسابات النقية (أعداد مشتقة وتقدم
  قراءة بالألف ووصف مصادر / نتيجة من أحداث وجدول محسوب /
  فلوس بالقرش وسعر متر بباقيه وقسط تمويل صحيح) من غير
  أي ويدجت.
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
  بيانات الأخبار والرياضة والعقارات بالذات ما تتجمعش من غير
  موافقة صريحة وسبب مكتوب للمستخدم.
- وصف مصدر الخبر تعريف بالمصدر مش ضمان لصحة الخبر؛ ما
  تقدّمش خبر غير مؤكد على إنه مؤكد في تطبيقك.
- أسعار العقارات وحسابات التمويل في القالب افتراضات معلنة؛
  قبل أي عرض حقيقي اتأكد من السعر والشروط من مصدرها.
- الأسرار (مفاتيح API، كلمات سر، ملفات توقيع) عمرها ما تدخل
  الكود أو الريبو؛ مرّرها وقت التشغيل بـ `--dart-define`
  أو من خزنة أسرار، و`.gitignore` المولّد بيحجب الأنواع
  الشائعة. فحص ما قبل النشر v33 بيدوّر على أشكالها الشائعة.

## قبل النشر

شغّل فحص ما قبل النشر v33 على ملفات المشروع: أسرار، أيقونات،
تثبيت مرجع سكون على `v33.0.0`، اكتمال القالب (دومين واختباره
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
  مثبّت `v33.0.0`، فالبناء قابل للتكرار طالما الريبو متاح.
- خدمات الأخبار والنتائج الحية والخرائط والدفع محتاجة
  حساباتك ومفاتيحك وإعداد المنصة؛ القالب بيجهّز الشاشات
  والحسابات بس.
''';

// 4. Pre-publish check v33 -----------------------------------------------------

/// The verdict of [SukoonPrePublishCheckV33]: the v32 report
/// (which contains the v31/v30/v29/v26 reports) plus the v33
/// findings, scored together (100 − 15/error − 5/warning −
/// 1/info, clamped — same arithmetic as v26–v32 so scores
/// compare across versions).
@immutable
class SukoonPrePublishReportV33 {
  SukoonPrePublishReportV33({
    required this.baseReport,
    required List<SukoonPublishFinding> extraFindings,
  }) : extraFindings = List<SukoonPublishFinding>.unmodifiable(extraFindings);

  /// What the v32 check (v26 + v29 + v30 + v31 + v32 layers) found.
  final SukoonPrePublishReportV32 baseReport;

  /// Findings only the v33 layer adds.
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
      ? 'جاهز للنشر من ناحية فحص v33 النصي: الدرجة $score/100، '
            'من غير أخطاء مانعة، و$warnings تنبيه و$infos ملحوظة. '
            'لسه لازم بناء وتجربة حقيقية على جهاز قبل الإرسال.'
      : 'مش جاهز للنشر: الدرجة $score/100، وفيه $errors خطأ مانع '
            'و$warnings تنبيه. صلّح الأخطاء الأول وبعدين أعد الفحص.';

  Map<String, Object?> toJson() => <String, Object?>{
    'checkVersion': sukoonTemplatesV33Version,
    'score': score,
    'readyToPublish': readyToPublish,
    'errors': errors,
    'warnings': warnings,
    'infos': infos,
    'summaryAr': summaryAr,
    'findings': findings.map((SukoonPublishFinding f) => f.toJson()).toList(),
  };
}

typedef _AddFindingV33 = void Function(
  String id,
  SukoonPublishSeverity sev,
  String titleAr,
  String detailAr,
  String fixAr, {
  String? file,
  int? line,
});

/// Pre-publish check v33: the v32 scan plus a sixth layer.
///
/// Inherited (v26 + v29 + v30 + v31 + v32): required files,
/// Sukoon ref pinned to an exact release, version consistency,
/// placeholders, icons, permission justification, privacy
/// strings, secret shapes including literal API keys, moving
/// git refs, template completeness, float-money and fake-metric
/// hints, anti-slop code hints.
///
/// Added in v33:
///  * stale v32 refs (`v32.0.0`) left in generated files after a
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
class SukoonPrePublishCheckV33 {
  const SukoonPrePublishCheckV33({
    this.expectedSukoonRef = sukoonTemplatesV33GitRef,
    this.justifiedPermissions = const <String>{},
  });

  final String expectedSukoonRef;
  final Set<String> justifiedPermissions;

  static SukoonPrePublishReportV33 checkFiles(
    Map<String, String> files, {
    String expectedSukoonRef = sukoonTemplatesV33GitRef,
    Set<String> justifiedPermissions = const <String>{},
    Iterable<String> binaryPaths = const <String>[],
  }) => SukoonPrePublishCheckV33(
    expectedSukoonRef: expectedSukoonRef,
    justifiedPermissions: justifiedPermissions,
  ).run(files, binaryPaths: binaryPaths);

  static SukoonPrePublishReportV33 checkTemplate(
    SukoonTemplateProjectV33 project,
  ) => checkFiles(project.textFiles, binaryPaths: project.iconPngs.keys);

  SukoonPrePublishReportV33 run(
    Map<String, String> files, {
    Iterable<String> binaryPaths = const <String>[],
  }) {
    final SukoonPrePublishReportV32 base = SukoonPrePublishCheckV32.checkFiles(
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
    return SukoonPrePublishReportV33(baseReport: base, extraFindings: out);
  }

  void _checkStaleRefs(Map<String, String> files, _AddFindingV33 add) {
    // Split literal so this file does not flag its own documentation
    // when a generated tree happens to include it.
    const String stale =
        'v32'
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
            'stale-ref-v33',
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

  void _checkDomainExactness(Map<String, String> files, _AddFindingV33 add) {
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
          'domain-exact-v33',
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

  void _checkSampleLabelling(Map<String, String> files, _AddFindingV33 add) {
    final StringBuffer code = StringBuffer();
    for (final MapEntry<String, String> e in files.entries) {
      if (e.key.startsWith('lib/domain/') || e.key.startsWith('lib/screens/')) {
        code.writeln(e.value);
      }
    }
    if (code.isNotEmpty && !code.toString().contains('تجريبية')) {
      add(
        'sample-labelled-v33',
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
enum SukoonApkSmokeStageV33 {
  generate('التوليد'),
  flutterCreate('إنشاء مجلدات المنصة'),
  pubGet('جلب الاعتماديات'),
  analyze('التحليل'),
  test('الاختبارات'),
  buildApk('بناء APK');

  const SukoonApkSmokeStageV33(this.labelAr);
  final String labelAr;
}

/// Honest per-step outcome. `blocked` means the environment
/// stopped the step (for example Java/Gradle networking refused
/// in a sandbox) — recorded with its exact failure, never a pass.
enum SukoonApkSmokeStatusV33 {
  passed('عدّت'),
  failed('وقعت'),
  blocked('اتحجبت'),
  notRun('لسه ما اشتغلتش');

  const SukoonApkSmokeStatusV33(this.labelAr);
  final String labelAr;
}

/// One recorded smoke step: stage, status, the exact command,
/// exit code when there is one, and a detail line.
@immutable
class SukoonApkSmokeStepV33 {
  const SukoonApkSmokeStepV33({
    required this.stage,
    required this.status,
    required this.command,
    this.exitCode,
    this.detailAr = '',
  });

  final SukoonApkSmokeStageV33 stage;
  final SukoonApkSmokeStatusV33 status;
  final String command;
  final int? exitCode;
  final String detailAr;

  SukoonApkSmokeStepV33 copyWith({
    SukoonApkSmokeStatusV33? status,
    int? exitCode,
    String? detailAr,
  }) => SukoonApkSmokeStepV33(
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
class SukoonApkSmokePlanV33 {
  const SukoonApkSmokePlanV33({
    required this.templateId,
    required this.packageName,
    required this.steps,
  });

  factory SukoonApkSmokePlanV33.forProject(SukoonTemplateProjectV33 project) {
    final String pkg = project.spec.dartPackageName;
    final String org = project.spec.packageId.split('.').take(2).join('.');
    SukoonApkSmokeStepV33 step(SukoonApkSmokeStageV33 stage, String command) =>
        SukoonApkSmokeStepV33(
          stage: stage,
          status: SukoonApkSmokeStatusV33.notRun,
          command: command,
        );
    return SukoonApkSmokePlanV33(
      templateId: project.template.id,
      packageName: pkg,
      steps: List<SukoonApkSmokeStepV33>.unmodifiable(<SukoonApkSmokeStepV33>[
        step(
          SukoonApkSmokeStageV33.generate,
          'SukoonTemplatesV33.generate(${project.template.id}) '
          '→ ${project.zipFileName}',
        ),
        step(
          SukoonApkSmokeStageV33.flutterCreate,
          'flutter create --project-name $pkg --org $org '
          '--platforms=android .',
        ),
        step(SukoonApkSmokeStageV33.pubGet, 'flutter pub get'),
        step(SukoonApkSmokeStageV33.analyze, 'flutter analyze'),
        step(SukoonApkSmokeStageV33.test, 'flutter test'),
        step(SukoonApkSmokeStageV33.buildApk, 'flutter build apk --debug'),
      ]),
    );
  }

  final String templateId;
  final String packageName;
  final List<SukoonApkSmokeStepV33> steps;

  String get summaryAr =>
      'خطة دخان APK لقالب $templateId: ${steps.length} خطوات — '
      '${steps.map((SukoonApkSmokeStepV33 s) => s.stage.labelAr).join('، ')}. '
      'الخطة لوحدها مش إثبات؛ النتيجة المسجلة هي الإثبات.';
}

/// A recorded smoke run. [apkBuilt] is true only when the build
/// step itself passed — a blocked or failed build is reported
/// as exactly that, with its failure text.
@immutable
class SukoonApkSmokeResultV33 {
  SukoonApkSmokeResultV33({
    required this.templateId,
    required List<SukoonApkSmokeStepV33> steps,
  }) : steps = List<SukoonApkSmokeStepV33>.unmodifiable(steps);

  /// A plan that has not been run at all.
  factory SukoonApkSmokeResultV33.notRun(SukoonApkSmokePlanV33 plan) =>
      SukoonApkSmokeResultV33(templateId: plan.templateId, steps: plan.steps);

  final String templateId;
  final List<SukoonApkSmokeStepV33> steps;

  SukoonApkSmokeStepV33? stepOf(SukoonApkSmokeStageV33 stage) {
    for (final SukoonApkSmokeStepV33 s in steps) {
      if (s.stage == stage) return s;
    }
    return null;
  }

  int countOf(SukoonApkSmokeStatusV33 status) =>
      steps.where((SukoonApkSmokeStepV33 s) => s.status == status).length;

  /// True only when `flutter build apk` itself passed.
  bool get apkBuilt =>
      stepOf(SukoonApkSmokeStageV33.buildApk)?.status ==
      SukoonApkSmokeStatusV33.passed;

  bool get analyzePassed =>
      stepOf(SukoonApkSmokeStageV33.analyze)?.status ==
      SukoonApkSmokeStatusV33.passed;

  bool get testsPassed =>
      stepOf(SukoonApkSmokeStageV33.test)?.status ==
      SukoonApkSmokeStatusV33.passed;

  String get summaryAr {
    final SukoonApkSmokeStepV33? build = stepOf(
      SukoonApkSmokeStageV33.buildApk,
    );
    if (apkBuilt) {
      return 'دخان APK لقالب $templateId: البناء عدّى وAPK اتبنى فعلًا '
          '(${countOf(SukoonApkSmokeStatusV33.passed)} من '
          '${steps.length} خطوات عدّت).';
    }
    final String buildState = switch (build?.status) {
      SukoonApkSmokeStatusV33.blocked => 'بناء APK اتحجب: ${build!.detailAr}',
      SukoonApkSmokeStatusV33.failed => 'بناء APK وقع: ${build!.detailAr}',
      _ => 'بناء APK لسه ما اشتغلش',
    };
    return 'دخان APK لقالب $templateId: مفيش APK مبني. $buildState '
        '(${countOf(SukoonApkSmokeStatusV33.passed)} عدّت، '
        '${countOf(SukoonApkSmokeStatusV33.failed)} وقعت، '
        '${countOf(SukoonApkSmokeStatusV33.blocked)} اتحجبت، '
        '${countOf(SukoonApkSmokeStatusV33.notRun)} لسه).';
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'templateId': templateId,
    'apkBuilt': apkBuilt,
    'summaryAr': summaryAr,
    'steps': steps.map((SukoonApkSmokeStepV33 s) => s.toJson()).toList(),
  };
}

// 6. Ledger card -----------------------------------------------------------------

/// Template ledger: the three v33 templates with file counts,
/// ZIP sizes and pre-publish scores. Solid surface, ledger rows,
/// gold seed micro only. Projects are generated by the caller.
class SukoonTemplatesCardV33 extends StatelessWidget {
  const SukoonTemplatesCardV33({
    super.key,
    required this.projects,
    this.onTemplateTap,
  });

  final List<SukoonTemplateProjectV33> projects;
  final ValueChanged<SukoonAppTemplateV33>? onTemplateTap;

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
                    'قوالب تطبيقات كاملة — v33',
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
              'أخبار ورياضة وعقارات: كل قالب مشروع Flutter كامل '
              'مثبّت على $sukoonTemplatesV33GitRef، دومين بحسابات '
              'صحيحة واختبارات، أيقونات PNG، وZIP مضغوط DEFLATE.',
              style: _body(13, FontWeight.w600, _muted),
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < projects.length; i++) ...<Widget>[
              if (i > 0) const Divider(height: 1, color: _hairline),
              _TemplateRowV33(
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

class _TemplateRowV33 extends StatelessWidget {
  const _TemplateRowV33({required this.project, this.onTap});

  final SukoonTemplateProjectV33 project;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SukoonPrePublishReportV33 report = project.prePublish();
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
