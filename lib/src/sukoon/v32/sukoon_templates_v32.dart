// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v32 — social / commerce / media full project
/// templates, pre-publish check v32, and an APK smoke
/// plan/result model.
///
/// v31 shipped health / travel / food templates; v32 completes
/// the set with the three domains v32 turned into interactive
/// kits, now as complete runnable Flutter projects (22 files
/// each) built on the same primitives (v26 recipe + file
/// generator, v27 PNG icon renderer, v28 deflate ZIP writer):
///
///  * [SukoonAppTemplateV32.social] — «سكون تواصل»: feed,
///    people, composer. Counts are derived (base + your edge)
///    and composer validation is exact integer length math in
///    the generated domain file.
///  * [SukoonAppTemplateV32.commerce] — «سكون تجارة»: catalog,
///    cart, checkout. Money is integer piasters; coupon,
///    shipping and ١٤٪ VAT are exact, stock refusal is a named
///    result, and the order total identity holds to the piastre.
///  * [SukoonAppTemplateV32.media] — «سكون ميديا»: now playing,
///    queue, downloads. Progress is integer permille, durations
///    sum in whole seconds, download bytes are exact.
///
/// Each template: `pubspec.yaml` pinning Sukoon to `v32.0.0`,
/// `lib/main.dart` booting through `SukoonApp`, three ledger
/// screens, a pure-Dart domain file, widget + domain tests, an
/// Arabic README, Android/iOS manifest snippets, real PNG
/// icons, and the whole set as deterministic deflate ZIP bytes.
///
/// [SukoonPrePublishCheckV32] layers on the v31 check (which
/// layers on v30/v29/v26) and adds v32-specific findings: stale
/// v31 refs left in generated files, a domain file with no
/// exact-integer math, and sample data not labelled as sample.
///
/// [SukoonApkSmokePlanV32] / [SukoonApkSmokeResultV32] model the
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
import '../v31/sukoon_templates_v31.dart';

/// Version stamp for v32 template artifacts.
const String sukoonTemplatesV32Version = '32.0.0';

/// The exact Sukoon git ref generated pubspecs pin.
const String sukoonTemplatesV32GitRef = 'v32.0.0';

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
enum SukoonAppTemplateV32 {
  social(
    id: 'social',
    labelAr: 'تطبيق تواصل',
    appNameAr: 'سكون تواصل',
    appNameEn: 'Sukoon Social',
    packageId: 'com.sukoon.social',
    kit: SukoonProjectKit.social,
    mediaSession: false,
    descriptionAr:
        'تواصل هادئ بالعربي: خلاصة وناس ومحرر منشورات، '
        'وكل عدد محسوب من سجله مش مكتوب مرتين.',
    screenLabelsAr: <String>['الخلاصة', 'الناس', 'منشور جديد'],
    screenFiles: <String>[
      'lib/screens/feed_screen.dart',
      'lib/screens/people_screen.dart',
      'lib/screens/composer_screen.dart',
    ],
    screenClasses: <String>['FeedScreen', 'PeopleScreen', 'ComposerScreen'],
    domainFile: 'lib/domain/social_domain.dart',
  ),
  commerce(
    id: 'commerce',
    labelAr: 'تطبيق تجارة',
    appNameAr: 'سكون تجارة',
    appNameEn: 'Sukoon Commerce',
    packageId: 'com.sukoon.commerce',
    kit: null,
    mediaSession: false,
    descriptionAr:
        'تجارة هادئة بالعربي: كتالوج وسلة وإتمام شراء '
        'بإجماليات دقيقة بالقرش ورفض مخزون بالاسم.',
    screenLabelsAr: <String>['الكتالوج', 'السلة', 'إتمام الشراء'],
    screenFiles: <String>[
      'lib/screens/catalog_screen.dart',
      'lib/screens/cart_screen.dart',
      'lib/screens/checkout_screen.dart',
    ],
    screenClasses: <String>['CatalogScreen', 'CartScreen', 'CheckoutScreen'],
    domainFile: 'lib/domain/commerce_domain.dart',
  ),
  media(
    id: 'media',
    labelAr: 'تطبيق ميديا',
    appNameAr: 'سكون ميديا',
    appNameEn: 'Sukoon Media',
    packageId: 'com.sukoon.media',
    kit: SukoonProjectKit.music,
    mediaSession: true,
    descriptionAr:
        'ميديا هادئة بالعربي: تشغيل وقائمة وتنزيلات، '
        'وتقدم بالألف ومدد بالثانية المضبوطة.',
    screenLabelsAr: <String>['التشغيل', 'القائمة', 'التنزيلات'],
    screenFiles: <String>[
      'lib/screens/playing_screen.dart',
      'lib/screens/queue_screen.dart',
      'lib/screens/downloads_screen.dart',
    ],
    screenClasses: <String>['PlayingScreen', 'QueueScreen', 'DownloadsScreen'],
    domainFile: 'lib/domain/media_domain.dart',
  );

  const SukoonAppTemplateV32({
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
  /// matches the domain (social, music for media). Commerce
  /// ships ledger screens only — no kit under a false name.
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

  static SukoonAppTemplateV32? byId(String id) {
    for (final SukoonAppTemplateV32 t in values) {
      if (t.id == id) return t;
    }
    return null;
  }
}

// 2. Generated template project -----------------------------------------------

/// One generated v32 template: text files, real PNG icons, and
/// the deflate ZIP of the whole set under a root folder.
@immutable
class SukoonTemplateProjectV32 {
  SukoonTemplateProjectV32({
    required this.template,
    required this.spec,
    required Map<String, String> textFiles,
    required Map<String, Uint8List> iconPngs,
    required this.zipResult,
  }) : textFiles = Map<String, String>.unmodifiable(textFiles),
       iconPngs = Map<String, Uint8List>.unmodifiable(iconPngs);

  final SukoonAppTemplateV32 template;
  final SukoonProjectRecipeSpec spec;

  /// Path → text, in apply order (pubspec → code → domain →
  /// screens → tests → platform snippets → spec → docs).
  final Map<String, String> textFiles;

  /// Path → PNG bytes (Android mipmaps + 512 store icon).
  final Map<String, Uint8List> iconPngs;

  /// The whole project packed by the v28 deflate ZIP writer.
  final SukoonDeflateZipResult zipResult;

  Uint8List get zipBytes => zipResult.zipBytes;
  String get zipFileName => '${spec.dartPackageName}-sukoon-v32.zip';
  int get fileCount => textFiles.length + iconPngs.length;

  int get totalTextBytes => textFiles.values.fold<int>(
    0,
    (int sum, String t) => sum + utf8.encode(t).length,
  );

  String get summaryAr =>
      'قالب ${template.labelAr} «${spec.appNameAr}»: $fileCount ملف '
      '(${textFiles.length} نصي و${iconPngs.length} أيقونة PNG)، '
      'ثلاث شاشات دفترية وملف دومين ${template.domainFile}، '
      'وسكون مثبّتة على $sukoonTemplatesV32GitRef. '
      '${zipResult.summaryAr}.';

  /// Runs the v32 pre-publish check over this exact file set.
  SukoonPrePublishReportV32 prePublish() =>
      SukoonPrePublishCheckV32.checkTemplate(this);

  /// The APK smoke plan for this project (commands only;
  /// running them is the caller's step, recorded in a result).
  SukoonApkSmokePlanV32 get smokePlan => SukoonApkSmokePlanV32.forProject(this);
}

/// Generates [SukoonTemplateProjectV32]s. Deterministic and
/// side-effect free, exactly like the v29–v31 generators:
/// writing files, `flutter create`, and compiling are the
/// caller's steps.
class SukoonTemplatesV32 {
  const SukoonTemplatesV32._();

  static SukoonTemplateProjectV32 generateSocial({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV32.social, spec: spec);

  static SukoonTemplateProjectV32 generateCommerce({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV32.commerce, spec: spec);

  static SukoonTemplateProjectV32 generateMedia({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV32.media, spec: spec);

  static List<SukoonTemplateProjectV32> generateAll() =>
      <SukoonTemplateProjectV32>[
        for (final SukoonAppTemplateV32 t in SukoonAppTemplateV32.values)
          generate(t),
      ];

  static SukoonTemplateProjectV32 generate(
    SukoonAppTemplateV32 template, {
    SukoonProjectRecipeSpec? spec,
  }) {
    final SukoonProjectRecipeSpec effective = spec ?? template.recipe;
    effective.validate();

    // Base file set from the v26 generator, re-pinned to
    // v32.0.0 the same way v29–v31 re-pinned to their refs.
    // main.dart, the widget test and the README are replaced
    // below; domain, screens and the domain test are added.
    final SukoonGeneratedProject base =
        SukoonFlutterProjectGenerator.generateFrom(effective);
    final Map<String, String> files = <String, String>{
      for (final MapEntry<String, String> e in base.files.entries)
        e.key: e.value
            .replaceAll('v26.0.0', sukoonTemplatesV32GitRef)
            .replaceAll('26.0.0', sukoonTemplatesV32Version),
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
        '${const JsonEncoder.withIndent('  ').convert(<String, Object?>{'template': template.id, 'labelAr': template.labelAr, 'sukoonVersion': sukoonTemplatesV32Version, 'sukoonGitRef': sukoonTemplatesV32GitRef, 'domainFile': template.domainFile, 'screens': template.screenFiles, 'appNameAr': effective.appNameAr, 'packageId': effective.packageId})}\n';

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
    return SukoonTemplateProjectV32(
      template: template,
      spec: effective,
      textFiles: files,
      iconPngs: icons,
      zipResult: zip,
    );
  }

  static String _fill(
    String source,
    SukoonAppTemplateV32 template,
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
    SukoonAppTemplateV32 template,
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
// __APP_AR__ — تطبيق مولّد من قالب سكون UI v32.0.0.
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

const Map<SukoonAppTemplateV32, String> _domainTemplates =
    <SukoonAppTemplateV32, String>{
      SukoonAppTemplateV32.social: _socialDomainTemplate,
      SukoonAppTemplateV32.commerce: _commerceDomainTemplate,
      SukoonAppTemplateV32.media: _mediaDomainTemplate,
    };

const String _socialDomainTemplate = r'''
// دومين التواصل: كل عدد محسوب من سجله — المتابعون أساس مسجل
// زائد متابعتك أنت، والإعجاب أساس زائد إعجابك، والتعليقات طول
// قائمتها. تقدم الحفظ بالألف (permille) بأعداد صحيحة، ومحرر
// المنشورات بيرفض بالاسم: فاضي، أطول من الحد، وسوم كتير.

/// شخص في السجل. baseFollowers هو العدد قبل متابعتك أنت.
class Profile {
  const Profile({
    required this.id,
    required this.nameAr,
    required this.bioAr,
    required this.baseFollowers,
    required this.following,
  });

  final String id;
  final String nameAr;
  final String bioAr;
  final int baseFollowers;

  /// هل أنت بتتابعه؟ متابعتك بتزود عدده واحد بالضبط.
  final bool following;
}

/// منشور. baseLikes قبل إعجابك، وcommentCount عدد تعليقاته.
class Post {
  const Post({
    required this.id,
    required this.authorAr,
    required this.textAr,
    required this.minutesAgo,
    required this.baseLikes,
    required this.liked,
    required this.saved,
    required this.commentCount,
  });

  final String id;
  final String authorAr;
  final String textAr;
  final int minutesAgo;
  final int baseLikes;
  final bool liked;
  final bool saved;
  final int commentCount;
}

/// حسابات التواصل، كلها أعداد صحيحة.
abstract final class SocialMath {
  static const int maxPostLength = 280;
  static const int maxHashtags = 5;

  /// بالألف: الجزء × ١٠٠٠ ÷ الكل (قسمة صحيحة لأسفل).
  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  static int followersOf(Profile p) =>
      p.baseFollowers + (p.following ? 1 : 0);

  static int likesOf(Post p) => p.baseLikes + (p.liked ? 1 : 0);

  static int followingCount(List<Profile> people) =>
      people.where((Profile p) => p.following).length;

  static int savedCount(List<Post> posts) =>
      posts.where((Post p) => p.saved).length;

  static int savedPermille(List<Post> posts) =>
      permille(savedCount(posts), posts.length);

  static int totalComments(List<Post> posts) =>
      posts.fold(0, (int s, Post p) => s + p.commentCount);

  static int hashtagCount(String text) => '#'.allMatches(text).length;

  static int remainingChars(String text) =>
      maxPostLength - text.trim().length;

  /// أسباب رفض المسودة بأسمائها، فاضية يعني صالحة للنشر.
  static List<String> composerIssues(String text) {
    final String t = text.trim();
    return <String>[
      if (t.isEmpty) 'المنشور فاضي',
      if (t.length > maxPostLength) 'المنشور أطول من الحد',
      if (hashtagCount(t) > maxHashtags) 'وسوم كتير — خمسة بالكتير',
    ];
  }

  static bool canPublish(String text) => composerIssues(text).isEmpty;

  /// بالألف كنسبة بعشرية واحدة: 166 تبقى "16.6٪".
  static String formatPermille(int permille) =>
      '${permille ~/ 10}.${permille % 10}٪';
}

/// بيانات تجريبية للعرض — بدّلها بسجلك الحقيقي.
abstract final class SocialSample {
  static const List<Profile> people = <Profile>[
    Profile(id: 'sara', nameAr: 'سارة محمود', bioAr: 'بتكتب عن الكتب والمشي الصبح بدري.', baseFollowers: 1240, following: true),
    Profile(id: 'omar', nameAr: 'عمر فاروق', bioAr: 'مبرمج واجهات، ملاحظات قصيرة.', baseFollowers: 864, following: true),
    Profile(id: 'nour', nameAr: 'نور الدين', bioAr: 'وصفات بيتية بمقادير بالجرام.', baseFollowers: 2315, following: false),
    Profile(id: 'layla', nameAr: 'ليلى حسن', bioAr: 'مصورة شوارع القاهرة القديمة.', baseFollowers: 512, following: false),
  ];

  static const List<Post> feed = <Post>[
    Post(id: 'p1', authorAr: 'سارة محمود', textAr: 'خلصت فصلين من رواية جديدة قبل الشغل.', minutesAgo: 35, baseLikes: 42, liked: false, saved: false, commentCount: 2),
    Post(id: 'p2', authorAr: 'عمر فاروق', textAr: 'كل رقم في الواجهة لازم يكون محسوب من بياناته.', minutesAgo: 95, baseLikes: 87, liked: true, saved: true, commentCount: 1),
    Post(id: 'p3', authorAr: 'سارة محمود', textAr: 'مشوار المشي النهارده كان على الكورنيش.', minutesAgo: 320, baseLikes: 63, liked: false, saved: false, commentCount: 0),
  ];

  static const String draftAr = 'ملاحظة النهارده: الهدوء في التصميم مش فراغ، ده ترتيب.';
}
''';

const String _commerceDomainTemplate = r'''
// دومين التجارة: الفلوس بالقرش (عدد صحيح) من أول سطر لآخر
// سطر. خصم كوبون بسقف وحد أدنى، شحن بمنطقة ومجاني من حد،
// وضريبة قيمة مضافة ١٤٪ على الفرعي بعد الخصم — كلها حسابات
// صحيحة، والمخزون بيرفض بالاسم بدل ما يقص الكمية في صمت.

/// منتج في الكتالوج. السعر بالقرش: 14500 يعني 145.00 جنيه.
class Product {
  const Product({
    required this.id,
    required this.nameAr,
    required this.categoryAr,
    required this.pricePiasters,
    required this.stock,
  });

  final String id;
  final String nameAr;
  final String categoryAr;
  final int pricePiasters;
  final int stock;

  bool get inStock => stock > 0;
}

/// سطر في السلة: منتج وكمية.
class CartLine {
  const CartLine({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  int get lineTotalPiasters => product.pricePiasters * quantity;
}

/// كوبون: نسبة بسقف وحد أدنى للفرعي، كلها بالقرش.
class Coupon {
  const Coupon({
    required this.code,
    required this.percent,
    required this.capPiasters,
    required this.minSubtotalPiasters,
  });

  final String code;
  final int percent;
  final int capPiasters;
  final int minSubtotalPiasters;

  /// الخصم على فرعي: نسبة بتقريب نصف لأعلى، بسقف، وصفر
  /// تحت الحد الأدنى.
  int discountFor(int subtotalPiasters) {
    if (subtotalPiasters < minSubtotalPiasters) return 0;
    final int raw = (subtotalPiasters * percent + 50) ~/ 100;
    return raw > capPiasters ? capPiasters : raw;
  }
}

/// إجماليات السلة، كلها بالقرش. الهوية ثابتة:
/// الإجمالي = الفرعي − الخصم + الشحن + الضريبة.
class CartTotals {
  const CartTotals({
    required this.subtotalPiasters,
    required this.discountPiasters,
    required this.shippingPiasters,
    required this.taxPiasters,
    required this.totalPiasters,
    required this.itemCount,
  });

  final int subtotalPiasters;
  final int discountPiasters;
  final int shippingPiasters;
  final int taxPiasters;
  final int totalPiasters;
  final int itemCount;

  bool get freeShipping => shippingPiasters == 0 && subtotalPiasters > 0;
}

/// خطوات الطلب بعد الإتمام.
enum OrderStep { placed, preparing, shipped, delivered }

extension OrderStepAr on OrderStep {
  String get labelAr => switch (this) {
        OrderStep.placed => 'اتسجل الطلب',
        OrderStep.preparing => 'بيتجهز',
        OrderStep.shipped => 'طلع للتوصيل',
        OrderStep.delivered => 'وصل',
      };

  /// تقدم التتبع بالألف (permille) من الخطوة الحالية.
  int get progressPermille =>
      index * 1000 ~/ (OrderStep.values.length - 1);
}

/// قواعد التسعير والمخزون في مكان واحد.
abstract final class CommercePricing {
  /// شحن القاهرة 45.00 جنيه، ومجاني من فرعي بعد الخصم
  /// 500.00 جنيه أو أكتر.
  static const int shippingPiasters = 4500;
  static const int freeShippingThresholdPiasters = 50000;

  /// ضريبة القيمة المضافة ١٤٪.
  static const int vatPercent = 14;

  static int percentOf(int piasters, int percent) =>
      (piasters * percent + 50) ~/ 100;

  /// هل ينفع تضيف الكمية دي؟ الرفض له سبب مكتوب، أو null.
  static String? addRefusalAr(Product product, int inCart, int add) {
    if (!product.inStock) return 'المنتج خلص من المخزون';
    if (inCart + add > product.stock) {
      return 'الكمية أكبر من المخزون المتاح';
    }
    return null;
  }

  static CartTotals totals(List<CartLine> lines, {Coupon? coupon}) {
    int subtotal = 0;
    int items = 0;
    for (final CartLine line in lines) {
      subtotal += line.lineTotalPiasters;
      items += line.quantity;
    }
    final int discount = coupon?.discountFor(subtotal) ?? 0;
    final int discounted = subtotal - discount;
    final int shipping =
        subtotal == 0 || discounted >= freeShippingThresholdPiasters
            ? 0
            : shippingPiasters;
    final int tax = percentOf(discounted, vatPercent);
    return CartTotals(
      subtotalPiasters: subtotal,
      discountPiasters: discount,
      shippingPiasters: shipping,
      taxPiasters: tax,
      totalPiasters: discounted + shipping + tax,
      itemCount: items,
    );
  }
}

/// تنسيق مبلغ بالقرش: 55800 تبقى "558.00 ج.م".
String formatEgp(int piasters) {
  final String sign = piasters < 0 ? '-' : '';
  final int abs = piasters.abs();
  final String pounds = '${abs ~/ 100}';
  final String rest = '${abs % 100}'.padLeft(2, '0');
  return '$sign$pounds.$rest ج.م';
}

/// بيانات تجريبية للعرض — بدّلها بكتالوجك الحقيقي.
abstract final class CommerceSample {
  static const List<Product> catalog = <Product>[
    Product(id: 'notebook', nameAr: 'دفتر ملاحظات ورق معاد تدويره', categoryAr: 'مكتبية', pricePiasters: 14500, stock: 24),
    Product(id: 'pen', nameAr: 'قلم حبر سائل أسود', categoryAr: 'مكتبية', pricePiasters: 6200, stock: 60),
    Product(id: 'mug', nameAr: 'مج خزف مطفي', categoryAr: 'بيت', pricePiasters: 21000, stock: 9),
    Product(id: 'lamp', nameAr: 'مصباح مكتب خشب زان', categoryAr: 'بيت', pricePiasters: 68500, stock: 4),
    Product(id: 'bag', nameAr: 'شنطة قماش قطن ثقيل', categoryAr: 'خروج', pricePiasters: 17500, stock: 0),
    Product(id: 'bottle', nameAr: 'زجاجة ماء ستانلس', categoryAr: 'خروج', pricePiasters: 32000, stock: 15),
  ];

  /// سلة تجريبية: دفتر ×٢ ومج — فرعيها 500.00 جنيه بالضبط،
  /// وإجماليها بالكوبون محسوب في الاختبارات بالقرش.
  static const List<CartLine> cart = <CartLine>[
    CartLine(product: Product(id: 'notebook', nameAr: 'دفتر ملاحظات ورق معاد تدويره', categoryAr: 'مكتبية', pricePiasters: 14500, stock: 24), quantity: 2),
    CartLine(product: Product(id: 'mug', nameAr: 'مج خزف مطفي', categoryAr: 'بيت', pricePiasters: 21000, stock: 9), quantity: 1),
  ];

  static const Coupon coupon = Coupon(
    code: 'AHLAN10',
    percent: 10,
    capPiasters: 10000,
    minSubtotalPiasters: 30000,
  );

  static const OrderStep currentStep = OrderStep.placed;
}
''';

const String _mediaDomainTemplate = r'''
// دومين الميديا: الموضع بالثانية الصحيحة والتقدم بالألف
// (permille)، مدد القوائم مجموع مقاطعها، والتنزيلات بايتات
// مضبوطة: الحجم × الألف ÷ ١٠٠٠ للجزئي، والحجم كله لما يخلص.

/// مقطع ميديا: مدة بالثانية وحجم بالبايت.
class Track {
  const Track({
    required this.id,
    required this.titleAr,
    required this.artistAr,
    required this.durationSeconds,
    required this.sizeBytes,
  });

  final String id;
  final String titleAr;
  final String artistAr;
  final int durationSeconds;
  final int sizeBytes;
}

/// قائمة تشغيل محفوظة: مقاطعها بالترتيب.
class Playlist {
  const Playlist({required this.titleAr, required this.tracks});

  final String titleAr;
  final List<Track> tracks;
}

/// حالة تنزيل مقطع على الجهاز.
enum DownloadState { none, downloading, paused, done, failed }

extension DownloadStateAr on DownloadState {
  String get labelAr => switch (this) {
        DownloadState.none => 'مش متنزّل',
        DownloadState.downloading => 'بيتنزّل',
        DownloadState.paused => 'التنزيل واقف مؤقتًا',
        DownloadState.done => 'متنزّل على الجهاز',
        DownloadState.failed => 'التنزيل وقع — حاول تاني',
      };
}

/// تنزيل واحد: مقطع وحالته وتقدمه بالألف.
class Download {
  const Download({
    required this.track,
    required this.state,
    required this.permille,
  });

  final Track track;
  final DownloadState state;

  /// تقدم التنزيل بالألف: 640 يعني 64٪.
  final int permille;

  /// البايتات اللي على الجهاز فعلًا، بأعداد صحيحة.
  int get bytesOnDevice => state == DownloadState.done
      ? track.sizeBytes
      : track.sizeBytes * permille ~/ 1000;
}

/// حسابات الميديا، كلها أعداد صحيحة.
abstract final class MediaMath {
  /// بالألف: الجزء × ١٠٠٠ ÷ الكل (قسمة صحيحة لأسفل).
  static int permille(int part, int whole) =>
      whole <= 0 ? 0 : part * 1000 ~/ whole;

  static int progressPermille(int positionSeconds, Track track) =>
      permille(positionSeconds, track.durationSeconds);

  static int remainingSeconds(int positionSeconds, Track track) =>
      positionSeconds >= track.durationSeconds
          ? 0
          : track.durationSeconds - positionSeconds;

  static int totalDurationSeconds(List<Track> tracks) =>
      tracks.fold(0, (int s, Track t) => s + t.durationSeconds);

  static int downloadedBytes(List<Download> downloads) =>
      downloads.fold(0, (int s, Download d) => s + d.bytesOnDevice);

  static int doneCount(List<Download> downloads) => downloads
      .where((Download d) => d.state == DownloadState.done)
      .length;

  /// ثواني بصيغة ساعة: 754 تبقى "12:34".
  static String formatClock(int seconds) {
    final int m = seconds ~/ 60;
    final String rest = '${seconds % 60}'.padLeft(2, '0');
    return '$m:$rest';
  }

  /// بالألف كنسبة بعشرية واحدة: 426 تبقى "42.6٪".
  static String formatPermille(int permille) =>
      '${permille ~/ 10}.${permille % 10}٪';
}

/// بيانات تجريبية للعرض — بدّلها بمكتبتك الحقيقية.
abstract final class MediaSample {
  static const List<Track> queue = <Track>[
    Track(id: 'piano-1', titleAr: 'بيانو هادئ للقراءة', artistAr: 'مريم سامي', durationSeconds: 187, sizeBytes: 4194304),
    Track(id: 'ney-1', titleAr: 'ناي على ضفة النيل', artistAr: 'حسام رمزي', durationSeconds: 176, sizeBytes: 3670016),
    Track(id: 'oud-1', titleAr: 'تقاسيم عود على مقام الحجاز', artistAr: 'فرقة النيل', durationSeconds: 214, sizeBytes: 5242880),
    Track(id: 'qanun-1', titleAr: 'قانون وكونترباص', artistAr: 'فرقة النيل', durationSeconds: 243, sizeBytes: 6291456),
  ];

  /// المقطع الحالي وموضعه بالثانية — واقف مؤقتًا.
  static const Track current = Track(id: 'ney-1', titleAr: 'ناي على ضفة النيل', artistAr: 'حسام رمزي', durationSeconds: 176, sizeBytes: 3670016);
  static const int positionSeconds = 75;

  static const List<Playlist> playlists = <Playlist>[
    Playlist(titleAr: 'صبح هادئ', tracks: <Track>[
      Track(id: 'piano-1', titleAr: 'بيانو هادئ للقراءة', artistAr: 'مريم سامي', durationSeconds: 187, sizeBytes: 4194304),
      Track(id: 'ney-1', titleAr: 'ناي على ضفة النيل', artistAr: 'حسام رمزي', durationSeconds: 176, sizeBytes: 3670016),
      Track(id: 'oud-1', titleAr: 'تقاسيم عود على مقام الحجاز', artistAr: 'فرقة النيل', durationSeconds: 214, sizeBytes: 5242880),
    ]),
    Playlist(titleAr: 'سهرة طويلة', tracks: <Track>[
      Track(id: 'pod-1', titleAr: 'حكايات العمارة القديمة — حلقة ٤', artistAr: 'بودكاست المدينة', durationSeconds: 1830, sizeBytes: 26214400),
      Track(id: 'qanun-1', titleAr: 'قانون وكونترباص', artistAr: 'فرقة النيل', durationSeconds: 243, sizeBytes: 6291456),
    ]),
  ];

  static const List<Download> downloads = <Download>[
    Download(track: Track(id: 'piano-1', titleAr: 'بيانو هادئ للقراءة', artistAr: 'مريم سامي', durationSeconds: 187, sizeBytes: 4194304), state: DownloadState.done, permille: 1000),
    Download(track: Track(id: 'ney-1', titleAr: 'ناي على ضفة النيل', artistAr: 'حسام رمزي', durationSeconds: 176, sizeBytes: 3670016), state: DownloadState.done, permille: 1000),
    Download(track: Track(id: 'oud-1', titleAr: 'تقاسيم عود على مقام الحجاز', artistAr: 'فرقة النيل', durationSeconds: 214, sizeBytes: 5242880), state: DownloadState.downloading, permille: 640),
    Download(track: Track(id: 'pod-1', titleAr: 'حكايات العمارة القديمة — حلقة ٤', artistAr: 'بودكاست المدينة', durationSeconds: 1830, sizeBytes: 26214400), state: DownloadState.paused, permille: 250),
  ];

  /// ميزانية تخزين التنزيلات بالبايت: 500 ميجا تقريبًا.
  static const int storageBudgetBytes = 524288000;
}
''';

const Map<SukoonAppTemplateV32, List<String>> _screenTemplates =
    <SukoonAppTemplateV32, List<String>>{
      SukoonAppTemplateV32.social: <String>[
        _socialFeedTemplate,
        _socialPeopleTemplate,
        _socialComposerTemplate,
      ],
      SukoonAppTemplateV32.commerce: <String>[
        _commerceCatalogTemplate,
        _commerceCartTemplate,
        _commerceCheckoutTemplate,
      ],
      SukoonAppTemplateV32.media: <String>[
        _mediaPlayingTemplate,
        _mediaQueueTemplate,
        _mediaDownloadsTemplate,
      ],
    };

const String _socialFeedTemplate = r'''
// خلاصة التواصل: دفتر هادئ — كل منشور سطر بإعجابه وتعليقاته
// المحسوبين من ملف الدومين. البيانات تجريبية (SocialSample)
// لحد ما تربط سجلك الحقيقي.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/social_domain.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<Post> feed = SocialSample.feed;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الخلاصة',
              title: '${feed.length} منشورات من ناس بتتابعهم',
              lede: 'المحفوظ ${SocialMath.savedCount(feed)} '
                  '(${SocialMath.formatPermille(SocialMath.savedPermille(feed))})، '
                  'والتعليقات كلها ${SocialMath.totalComments(feed)}. '
                  'بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < feed.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: '${feed[i].authorAr} — منذ ${feed[i].minutesAgo} دقيقة',
                value: 'إعجاب ${SocialMath.likesOf(feed[i])}',
                note: '${feed[i].textAr} '
                    '· تعليقات ${feed[i].commentCount}'
                    '${feed[i].saved ? ' · محفوظ' : ''}',
                showHairline: i + 1 < feed.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _socialPeopleTemplate = r'''
// ناس التواصل: كل شخص سطر بمتابعيه المحسوبين — الأساس زائد
// متابعتك أنت لو بتتابعه. البيانات تجريبية (SocialSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/social_domain.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<Profile> people = SocialSample.people;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الناس',
              title: 'بتتابع ${SocialMath.followingCount(people)} '
                  'من ${people.length}',
              lede: 'عدد المتابعين بيزيد واحد بالضبط لما تتابع، '
                  'وبينقص واحد لما تلغي. بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < people.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: people[i].nameAr,
                value: 'متابعين ${SocialMath.followersOf(people[i])}',
                note: '${people[i].bioAr} '
                    '· ${people[i].following ? 'بتتابعه' : 'مش بتتابعه'}',
                showHairline: i + 1 < people.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _socialComposerTemplate = r'''
// محرر المنشور: المسودة وحكم التحقق عليها بالاسم — صالحة أو
// سبب الرفض مكتوب، وباقي الحروف محسوب. بيانات تجريبية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/social_domain.dart';

class ComposerScreen extends StatelessWidget {
  const ComposerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const String draft = SocialSample.draftAr;
    final List<String> issues = SocialMath.composerIssues(draft);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · منشور جديد',
              title: issues.isEmpty
                  ? 'المسودة صالحة للنشر'
                  : 'المسودة لسه: ${issues.first}',
              lede: 'باقي ${SocialMath.remainingChars(draft)} حرفًا '
                  'من ${SocialMath.maxPostLength}، '
                  'والوسوم ${SocialMath.hashtagCount(draft)} '
                  'من ${SocialMath.maxHashtags} بالكتير. '
                  'بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            SukoonSpecimenRow(
              index: '٠١',
              label: 'نص المسودة',
              value: '${draft.trim().length} حرفًا',
              note: draft,
            ),
            SukoonSpecimenRow(
              index: '٠٢',
              label: 'حكم التحقق',
              value: issues.isEmpty ? 'صالحة' : 'مرفوضة',
              note: issues.isEmpty
                  ? 'مفيش سبب رفض — انشرها من زرار النشر في تطبيقك.'
                  : issues.join('، '),
              showHairline: false,
            ),
          ],
        ),
      ),
    );
  }
}
''';

const String _commerceCatalogTemplate = r'''
// كتالوج التجارة: دفتر هادئ — كل منتج سطر بسعره بالجنيه
// والقرش ومخزونه، واللي خلص مكتوب إنه خلص. البيانات
// تجريبية (CommerceSample) لحد ما تربط كتالوجك الحقيقي.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/commerce_domain.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<Product> catalog = CommerceSample.catalog;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الكتالوج',
              title: '${catalog.length} منتجات، أغلاها المصباح',
              lede: 'الأسعار بالجنيه والقرش من ملف الدومين، '
                  'والشنطة خلصت من المخزون. بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < catalog.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: catalog[i].nameAr,
                value: catalog[i].inStock
                    ? formatEgp(catalog[i].pricePiasters)
                    : 'خلص',
                note: '${catalog[i].categoryAr} · '
                    '${catalog[i].inStock ? 'متاح ${catalog[i].stock}' : 'المخزون صفر'}',
                showHairline: i + 1 < catalog.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _commerceCartTemplate = r'''
// سلة التجارة: سطور الكميات وبعدها دفتر الإجماليات — فرعي،
// خصم كوبون، شحن، ضريبة، إجمالي. كل رقم من CommercePricing
// بالقرش، فاللي شايفه هو اللي هيتدفع. بيانات تجريبية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/commerce_domain.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<CartLine> lines = CommerceSample.cart;
    final CartTotals totals = CommercePricing.totals(
      lines,
      coupon: CommerceSample.coupon,
    );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · السلة',
              title: '${totals.itemCount} قطع بإجمالي '
                  '${formatEgp(totals.totalPiasters)}',
              lede: 'كوبون ${CommerceSample.coupon.code} خصم '
                  '${formatEgp(totals.discountPiasters)}، '
                  'والشحن ${totals.freeShipping ? 'مجاني' : formatEgp(totals.shippingPiasters)}. '
                  'بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < lines.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: lines[i].product.nameAr,
                value: formatEgp(lines[i].lineTotalPiasters),
                note: '${lines[i].quantity} × '
                    '${formatEgp(lines[i].product.pricePiasters)}',
              ),
            const SizedBox(height: 16),
            SukoonSpecimenRow(
              index: '—',
              label: 'المجموع الفرعي',
              value: formatEgp(totals.subtotalPiasters),
            ),
            SukoonSpecimenRow(
              index: '—',
              label: 'خصم الكوبون',
              value: '-${formatEgp(totals.discountPiasters)}',
            ),
            SukoonSpecimenRow(
              index: '—',
              label: 'الشحن',
              value: totals.freeShipping
                  ? 'مجاني'
                  : formatEgp(totals.shippingPiasters),
            ),
            SukoonSpecimenRow(
              index: '—',
              label: 'ضريبة القيمة المضافة ١٤٪',
              value: formatEgp(totals.taxPiasters),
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

const String _commerceCheckoutTemplate = r'''
// إتمام الشراء: الإجمالي نفسه من السلة، وخطوات الطلب
// بحالتها. اربط الخطوة بحالة شحنك الحقيقية؛ القالب ما
// بيخترعش موعد وصول. بيانات تجريبية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/commerce_domain.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CartTotals totals = CommercePricing.totals(
      CommerceSample.cart,
      coupon: CommerceSample.coupon,
    );
    const OrderStep current = CommerceSample.currentStep;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · إتمام الشراء',
              title: 'المستحق ${formatEgp(totals.totalPiasters)}',
              lede: 'الطلب ${current.labelAr}، والتقدم '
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

const String _mediaPlayingTemplate = r'''
// شاشة التشغيل: المقطع الحالي وموضعه وتقدمه بالألف من ملف
// الدومين. البيانات تجريبية (MediaSample) لحد ما تربط
// مشغّلك الحقيقي.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/media_domain.dart';

class PlayingScreen extends StatelessWidget {
  const PlayingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Track current = MediaSample.current;
    const int position = MediaSample.positionSeconds;
    final int permille = MediaMath.progressPermille(position, current);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · التشغيل',
              title: '${current.titleAr} — '
                  '${MediaMath.formatPermille(permille)}',
              lede: 'واقف مؤقتًا عند ${MediaMath.formatClock(position)} '
                  'من ${MediaMath.formatClock(current.durationSeconds)}، '
                  'وباقي ${MediaMath.formatClock(MediaMath.remainingSeconds(position, current))}. '
                  'بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            SukoonSpecimenRow(
              index: '٠١',
              label: current.titleAr,
              value: MediaMath.formatClock(current.durationSeconds),
              note: current.artistAr,
            ),
            SukoonSpecimenRow(
              index: '٠٢',
              label: 'الموضع الحالي',
              value: MediaMath.formatClock(position),
              note: 'التقدم ${MediaMath.formatPermille(permille)} '
                  'بالألف المضبوط، مش تقريب.',
              showHairline: false,
            ),
          ],
        ),
      ),
    );
  }
}
''';

const String _mediaQueueTemplate = r'''
// قائمة التشغيل والقوائم المحفوظة: كل مقطع سطر بمدته، ومدة
// كل قائمة مجموع مقاطعها بالضبط. بيانات تجريبية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/media_domain.dart';

class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<Track> queue = MediaSample.queue;
    const List<Playlist> playlists = MediaSample.playlists;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · القائمة',
              title: '${queue.length} مقاطع في '
                  '${MediaMath.formatClock(MediaMath.totalDurationSeconds(queue))}',
              lede: 'المقطع الحالي هو التاني في القائمة. '
                  'بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < queue.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: queue[i].titleAr,
                value: MediaMath.formatClock(queue[i].durationSeconds),
                note: queue[i].artistAr,
                showHairline: i + 1 < queue.length,
              ),
            const SizedBox(height: 16),
            for (int i = 0; i < playlists.length; i++)
              SukoonSpecimenRow(
                index: 'ق${i + 1}',
                label: 'قائمة ${playlists[i].titleAr}',
                value: MediaMath.formatClock(
                  MediaMath.totalDurationSeconds(playlists[i].tracks),
                ),
                note: '${playlists[i].tracks.length} مقاطع',
                showHairline: i + 1 < playlists.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _mediaDownloadsTemplate = r'''
// التنزيلات: كل مقطع سطر بحالته وبايتاته اللي على الجهاز،
// والمجموع ضد ميزانية التخزين. بيانات تجريبية.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/media_domain.dart';

class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<Download> downloads = MediaSample.downloads;
    final int bytes = MediaMath.downloadedBytes(downloads);
    final int storage = MediaMath.permille(
      bytes,
      MediaSample.storageBudgetBytes,
    );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · التنزيلات',
              title: 'متنزّل ${MediaMath.doneCount(downloads)} '
                  'من ${downloads.length}',
              lede: 'على الجهاز $bytes بايت من ميزانية '
                  '${MediaSample.storageBudgetBytes} '
                  '(${MediaMath.formatPermille(storage)}). '
                  'بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < downloads.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: downloads[i].track.titleAr,
                value: MediaMath.formatPermille(downloads[i].permille),
                note: '${downloads[i].state.labelAr} · '
                    '${downloads[i].bytesOnDevice} من '
                    '${downloads[i].track.sizeBytes} بايت',
                showHairline: i + 1 < downloads.length,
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

const Map<SukoonAppTemplateV32, String> _domainTestTemplates =
    <SukoonAppTemplateV32, String>{
      SukoonAppTemplateV32.social: _socialDomainTestTemplate,
      SukoonAppTemplateV32.commerce: _commerceDomainTestTemplate,
      SukoonAppTemplateV32.media: _mediaDomainTestTemplate,
    };

const String _socialDomainTestTemplate = r'''
// اختبارات دومين التواصل: أعداد مشتقة (أساس + حافتك) وتحقق
// محرر منشورات بالاسم، من البيانات التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/social_domain.dart';

void main() {
  test('المتابعون والإعجاب: الأساس زائد فعلك بالضبط', () {
    const List<Profile> people = SocialSample.people;
    // سارة أساسها 1240 وانت بتتابعها: 1241. نور 2315 من غيرك.
    expect(SocialMath.followersOf(people[0]), 1241);
    expect(SocialMath.followersOf(people[2]), 2315);
    expect(SocialMath.followingCount(people), 2);
    const List<Post> feed = SocialSample.feed;
    // منشور عمر أساسه 87 وإعجابك عليه: 88.
    expect(SocialMath.likesOf(feed[1]), 88);
    expect(SocialMath.likesOf(feed[0]), 42);
    expect(SocialMath.totalComments(feed), 3);
    // محفوظ واحد من ثلاثة: 333 بالألف (لأسفل).
    expect(SocialMath.savedPermille(feed), 333);
    expect(SocialMath.formatPermille(333), '33.3٪');
  });

  test('المحرر: صالح، وفاضي، وطويل، ووسوم كتير — بالاسم', () {
    expect(SocialMath.canPublish(SocialSample.draftAr), isTrue);
    expect(SocialMath.remainingChars(SocialSample.draftAr), 227);
    expect(SocialMath.composerIssues('   '), <String>['المنشور فاضي']);
    expect(
      SocialMath.composerIssues('أ' * 281),
      contains('المنشور أطول من الحد'),
    );
    expect(
      SocialMath.composerIssues('سطر #أ #ب #ج #د #هـ #و'),
      contains('وسوم كتير — خمسة بالكتير'),
    );
    expect(SocialMath.hashtagCount('سطر #واحد #اتنين'), 2);
  });
}
''';

const String _commerceDomainTestTemplate = r'''
// اختبارات دومين التجارة: إجماليات بالقرش مع كوبون وشحن
// وضريبة، ورفض مخزون بالاسم، من البيانات التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/commerce_domain.dart';

void main() {
  test('السلة بالكوبون: كل رقم بالقرش والهوية ثابتة', () {
    final CartTotals t = CommercePricing.totals(
      CommerceSample.cart,
      coupon: CommerceSample.coupon,
    );
    // دفتر 14500×2 + مج 21000 = 50000 فرعي.
    expect(t.subtotalPiasters, 50000);
    expect(t.itemCount, 3);
    // كوبون ١٠٪ من 50000 = 5000، تحت السقف 10000.
    expect(t.discountPiasters, 5000);
    // بعد الخصم 45000 تحت حد الشحن المجاني 50000: شحن 4500.
    expect(t.shippingPiasters, 4500);
    expect(t.freeShipping, isFalse);
    // ضريبة ١٤٪ من 45000 = 6300.
    expect(t.taxPiasters, 6300);
    expect(t.totalPiasters, 55800);
    expect(
      t.totalPiasters,
      t.subtotalPiasters -
          t.discountPiasters +
          t.shippingPiasters +
          t.taxPiasters,
    );
    expect(formatEgp(55800), '558.00 ج.م');
  });

  test('من غير كوبون الشحن مجاني عند الحد، والكوبون له سقف وحد', () {
    final CartTotals plain = CommercePricing.totals(CommerceSample.cart);
    expect(plain.discountPiasters, 0);
    expect(plain.shippingPiasters, 0);
    expect(plain.freeShipping, isTrue);
    expect(plain.taxPiasters, 7000);
    expect(plain.totalPiasters, 57000);
    // ١٠٪ من 200000 = 20000 بس السقف 10000.
    expect(CommerceSample.coupon.discountFor(200000), 10000);
    // تحت الحد الأدنى 30000 الخصم صفر.
    expect(CommerceSample.coupon.discountFor(29999), 0);
    expect(CommercePricing.totals(const <CartLine>[]).totalPiasters, 0);
  });

  test('المخزون بيرفض بالاسم، وخطوات الطلب بالألف', () {
    const Product bag = Product(
      id: 'bag',
      nameAr: 'شنطة',
      categoryAr: 'خروج',
      pricePiasters: 17500,
      stock: 0,
    );
    expect(
      CommercePricing.addRefusalAr(bag, 0, 1),
      'المنتج خلص من المخزون',
    );
    const Product mug = Product(
      id: 'mug',
      nameAr: 'مج',
      categoryAr: 'بيت',
      pricePiasters: 21000,
      stock: 9,
    );
    expect(CommercePricing.addRefusalAr(mug, 8, 1), isNull);
    expect(
      CommercePricing.addRefusalAr(mug, 9, 1),
      'الكمية أكبر من المخزون المتاح',
    );
    expect(OrderStep.placed.progressPermille, 0);
    expect(OrderStep.shipped.progressPermille, 666);
    expect(OrderStep.delivered.progressPermille, 1000);
  });
}
''';

const String _mediaDomainTestTemplate = r'''
// اختبارات دومين الميديا: تقدم بالألف ومدد بالثانية وبايتات
// تنزيل مضبوطة، من البيانات التجريبية.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/media_domain.dart';

void main() {
  test('التقدم والباقي: 75 ثانية من 176 يعني 426 بالألف', () {
    const Track current = MediaSample.current;
    expect(MediaMath.progressPermille(75, current), 426);
    expect(MediaMath.formatPermille(426), '42.6٪');
    expect(MediaMath.remainingSeconds(75, current), 101);
    expect(MediaMath.remainingSeconds(999, current), 0);
    expect(MediaMath.formatClock(75), '1:15');
    expect(MediaMath.formatClock(820), '13:40');
  });

  test('مدد القائمة والقوائم مجموع مقاطعها بالضبط', () {
    // 187 + 176 + 214 + 243 = 820 ثانية.
    expect(MediaMath.totalDurationSeconds(MediaSample.queue), 820);
    // صبح هادئ: 187 + 176 + 214 = 577. سهرة: 1830 + 243 = 2073.
    expect(
      MediaMath.totalDurationSeconds(MediaSample.playlists[0].tracks),
      577,
    );
    expect(
      MediaMath.totalDurationSeconds(MediaSample.playlists[1].tracks),
      2073,
    );
  });

  test('بايتات التنزيل: كاملة للمخلّص وجزئية بالألف لغيره', () {
    const List<Download> downloads = MediaSample.downloads;
    expect(MediaMath.doneCount(downloads), 2);
    // عود بيتنزّل عند 640 بالألف: 5242880 × 640 ÷ 1000.
    expect(downloads[2].bytesOnDevice, 3355443);
    // المجموع: كاملان + جزئي العود + ربع البودكاست.
    expect(MediaMath.downloadedBytes(downloads), 17773363);
    expect(
      MediaMath.permille(
        MediaMath.downloadedBytes(downloads),
        MediaSample.storageBudgetBytes,
      ),
      33,
    );
    expect(DownloadState.failed.labelAr, contains('حاول تاني'));
  });
}
''';

const String _readmeTemplate = r'''
# __APP_AR__ (__APP_EN__)

__DESCRIPTION_AR__

مشروع Flutter مولّد من قالب سكون UI v32.0.0: ثلاث شاشات دفترية
(__LABEL1__، __LABEL2__، __LABEL3__) وملف دومين نقي
`__DOMAIN_FILE__` حساباته بأعداد صحيحة ومتغطية باختبارات.
الحزمة `__PACKAGE_ID__`، وسكون مثبّتة على إصدار `v32.0.0`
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
- `__DOMAIN_FILE__` — الحسابات النقية (أعداد مشتقة وتحقق
  محرر / فلوس بالقرش وكوبون وشحن وضريبة / تقدم بالألف
  وبايتات تنزيل) من غير أي ويدجت.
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
  بيانات التواصل والدفع والميديا بالذات ما تتجمعش من غير
  موافقة صريحة وسبب مكتوب للمستخدم.
- الأسرار (مفاتيح API، كلمات سر، ملفات توقيع) عمرها ما تدخل
  الكود أو الريبو؛ مرّرها وقت التشغيل بـ `--dart-define`
  أو من خزنة أسرار، و`.gitignore` المولّد بيحجب الأنواع
  الشائعة. فحص ما قبل النشر v32 بيدوّر على أشكالها الشائعة.

## قبل النشر

شغّل فحص ما قبل النشر v32 على ملفات المشروع: أسرار، أيقونات،
تثبيت مرجع سكون على `v32.0.0`، اكتمال القالب (دومين واختباره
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
  مثبّت `v32.0.0`، فالبناء قابل للتكرار طالما الريبو متاح.
- خدمات النظام والدفع والخرائط محتاجة حساباتك ومفاتيحك
  وإعداد المنصة؛ القالب بيجهّز الشاشات والحسابات بس.
''';

// 4. Pre-publish check v32 -----------------------------------------------------

/// The verdict of [SukoonPrePublishCheckV32]: the v31 report
/// (which contains the v30/v29/v26 reports) plus the v32 findings,
/// scored together (100 − 15/error − 5/warning − 1/info, clamped
/// — same arithmetic as v26–v31 so scores compare across versions).
@immutable
class SukoonPrePublishReportV32 {
  SukoonPrePublishReportV32({
    required this.baseReport,
    required List<SukoonPublishFinding> extraFindings,
  }) : extraFindings = List<SukoonPublishFinding>.unmodifiable(extraFindings);

  /// What the v31 check (v26 + v29 + v30 + v31 layers) found.
  final SukoonPrePublishReportV31 baseReport;

  /// Findings only the v32 layer adds.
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
      ? 'جاهز للنشر من ناحية فحص v32 النصي: الدرجة $score/100، '
            'من غير أخطاء مانعة، و$warnings تنبيه و$infos ملحوظة. '
            'لسه لازم بناء وتجربة حقيقية على جهاز قبل الإرسال.'
      : 'مش جاهز للنشر: الدرجة $score/100، وفيه $errors خطأ مانع '
            'و$warnings تنبيه. صلّح الأخطاء الأول وبعدين أعد الفحص.';

  Map<String, Object?> toJson() => <String, Object?>{
    'checkVersion': sukoonTemplatesV32Version,
    'score': score,
    'readyToPublish': readyToPublish,
    'errors': errors,
    'warnings': warnings,
    'infos': infos,
    'summaryAr': summaryAr,
    'findings': findings.map((SukoonPublishFinding f) => f.toJson()).toList(),
  };
}

typedef _AddFindingV32 = void Function(
  String id,
  SukoonPublishSeverity sev,
  String titleAr,
  String detailAr,
  String fixAr, {
  String? file,
  int? line,
});

/// Pre-publish check v32: the v31 scan plus a fifth layer.
///
/// Inherited (v26 + v29 + v30 + v31): required files, Sukoon ref pinned
/// to an exact release, version consistency, placeholders, icons,
/// permission justification, privacy strings, secret shapes
/// including literal API keys, moving git refs, template
/// completeness, float-money and fake-metric hints, anti-slop
/// code hints.
///
/// Added in v32:
///  * stale v31 refs (`v31.0.0`) left in generated files after a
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
class SukoonPrePublishCheckV32 {
  const SukoonPrePublishCheckV32({
    this.expectedSukoonRef = sukoonTemplatesV32GitRef,
    this.justifiedPermissions = const <String>{},
  });

  final String expectedSukoonRef;
  final Set<String> justifiedPermissions;

  static SukoonPrePublishReportV32 checkFiles(
    Map<String, String> files, {
    String expectedSukoonRef = sukoonTemplatesV32GitRef,
    Set<String> justifiedPermissions = const <String>{},
    Iterable<String> binaryPaths = const <String>[],
  }) => SukoonPrePublishCheckV32(
    expectedSukoonRef: expectedSukoonRef,
    justifiedPermissions: justifiedPermissions,
  ).run(files, binaryPaths: binaryPaths);

  static SukoonPrePublishReportV32 checkTemplate(
    SukoonTemplateProjectV32 project,
  ) => checkFiles(project.textFiles, binaryPaths: project.iconPngs.keys);

  SukoonPrePublishReportV32 run(
    Map<String, String> files, {
    Iterable<String> binaryPaths = const <String>[],
  }) {
    final SukoonPrePublishReportV31 base = SukoonPrePublishCheckV31.checkFiles(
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
    return SukoonPrePublishReportV32(baseReport: base, extraFindings: out);
  }

  void _checkStaleRefs(Map<String, String> files, _AddFindingV32 add) {
    // Split literal so this file does not flag its own documentation
    // when a generated tree happens to include it.
    const String stale =
        'v31'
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
            'stale-ref-v32',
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

  void _checkDomainExactness(Map<String, String> files, _AddFindingV32 add) {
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
          'domain-exact-v32',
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

  void _checkSampleLabelling(Map<String, String> files, _AddFindingV32 add) {
    final StringBuffer code = StringBuffer();
    for (final MapEntry<String, String> e in files.entries) {
      if (e.key.startsWith('lib/domain/') || e.key.startsWith('lib/screens/')) {
        code.writeln(e.value);
      }
    }
    if (code.isNotEmpty && !code.toString().contains('تجريبية')) {
      add(
        'sample-labelled-v32',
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
enum SukoonApkSmokeStageV32 {
  generate('التوليد'),
  flutterCreate('إنشاء مجلدات المنصة'),
  pubGet('جلب الاعتماديات'),
  analyze('التحليل'),
  test('الاختبارات'),
  buildApk('بناء APK');

  const SukoonApkSmokeStageV32(this.labelAr);
  final String labelAr;
}

/// Honest per-step outcome. `blocked` means the environment
/// stopped the step (for example Java/Gradle networking refused
/// in a sandbox) — recorded with its exact failure, never a pass.
enum SukoonApkSmokeStatusV32 {
  passed('عدّت'),
  failed('وقعت'),
  blocked('اتحجبت'),
  notRun('لسه ما اشتغلتش');

  const SukoonApkSmokeStatusV32(this.labelAr);
  final String labelAr;
}

/// One recorded smoke step: stage, status, the exact command,
/// exit code when there is one, and a detail line.
@immutable
class SukoonApkSmokeStepV32 {
  const SukoonApkSmokeStepV32({
    required this.stage,
    required this.status,
    required this.command,
    this.exitCode,
    this.detailAr = '',
  });

  final SukoonApkSmokeStageV32 stage;
  final SukoonApkSmokeStatusV32 status;
  final String command;
  final int? exitCode;
  final String detailAr;

  SukoonApkSmokeStepV32 copyWith({
    SukoonApkSmokeStatusV32? status,
    int? exitCode,
    String? detailAr,
  }) => SukoonApkSmokeStepV32(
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
class SukoonApkSmokePlanV32 {
  const SukoonApkSmokePlanV32({
    required this.templateId,
    required this.packageName,
    required this.steps,
  });

  factory SukoonApkSmokePlanV32.forProject(SukoonTemplateProjectV32 project) {
    final String pkg = project.spec.dartPackageName;
    final String org = project.spec.packageId.split('.').take(2).join('.');
    SukoonApkSmokeStepV32 step(SukoonApkSmokeStageV32 stage, String command) =>
        SukoonApkSmokeStepV32(
          stage: stage,
          status: SukoonApkSmokeStatusV32.notRun,
          command: command,
        );
    return SukoonApkSmokePlanV32(
      templateId: project.template.id,
      packageName: pkg,
      steps: List<SukoonApkSmokeStepV32>.unmodifiable(<SukoonApkSmokeStepV32>[
        step(
          SukoonApkSmokeStageV32.generate,
          'SukoonTemplatesV32.generate(${project.template.id}) '
          '→ ${project.zipFileName}',
        ),
        step(
          SukoonApkSmokeStageV32.flutterCreate,
          'flutter create --project-name $pkg --org $org '
          '--platforms=android .',
        ),
        step(SukoonApkSmokeStageV32.pubGet, 'flutter pub get'),
        step(SukoonApkSmokeStageV32.analyze, 'flutter analyze'),
        step(SukoonApkSmokeStageV32.test, 'flutter test'),
        step(SukoonApkSmokeStageV32.buildApk, 'flutter build apk --debug'),
      ]),
    );
  }

  final String templateId;
  final String packageName;
  final List<SukoonApkSmokeStepV32> steps;

  String get summaryAr =>
      'خطة دخان APK لقالب $templateId: ${steps.length} خطوات — '
      '${steps.map((SukoonApkSmokeStepV32 s) => s.stage.labelAr).join('، ')}. '
      'الخطة لوحدها مش إثبات؛ النتيجة المسجلة هي الإثبات.';
}

/// A recorded smoke run. [apkBuilt] is true only when the build
/// step itself passed — a blocked or failed build is reported
/// as exactly that, with its failure text.
@immutable
class SukoonApkSmokeResultV32 {
  SukoonApkSmokeResultV32({
    required this.templateId,
    required List<SukoonApkSmokeStepV32> steps,
  }) : steps = List<SukoonApkSmokeStepV32>.unmodifiable(steps);

  /// A plan that has not been run at all.
  factory SukoonApkSmokeResultV32.notRun(SukoonApkSmokePlanV32 plan) =>
      SukoonApkSmokeResultV32(templateId: plan.templateId, steps: plan.steps);

  final String templateId;
  final List<SukoonApkSmokeStepV32> steps;

  SukoonApkSmokeStepV32? stepOf(SukoonApkSmokeStageV32 stage) {
    for (final SukoonApkSmokeStepV32 s in steps) {
      if (s.stage == stage) return s;
    }
    return null;
  }

  int countOf(SukoonApkSmokeStatusV32 status) =>
      steps.where((SukoonApkSmokeStepV32 s) => s.status == status).length;

  /// True only when `flutter build apk` itself passed.
  bool get apkBuilt =>
      stepOf(SukoonApkSmokeStageV32.buildApk)?.status ==
      SukoonApkSmokeStatusV32.passed;

  bool get analyzePassed =>
      stepOf(SukoonApkSmokeStageV32.analyze)?.status ==
      SukoonApkSmokeStatusV32.passed;

  bool get testsPassed =>
      stepOf(SukoonApkSmokeStageV32.test)?.status ==
      SukoonApkSmokeStatusV32.passed;

  String get summaryAr {
    final SukoonApkSmokeStepV32? build = stepOf(
      SukoonApkSmokeStageV32.buildApk,
    );
    if (apkBuilt) {
      return 'دخان APK لقالب $templateId: البناء عدّى وAPK اتبنى فعلًا '
          '(${countOf(SukoonApkSmokeStatusV32.passed)} من '
          '${steps.length} خطوات عدّت).';
    }
    final String buildState = switch (build?.status) {
      SukoonApkSmokeStatusV32.blocked => 'بناء APK اتحجب: ${build!.detailAr}',
      SukoonApkSmokeStatusV32.failed => 'بناء APK وقع: ${build!.detailAr}',
      _ => 'بناء APK لسه ما اشتغلش',
    };
    return 'دخان APK لقالب $templateId: مفيش APK مبني. $buildState '
        '(${countOf(SukoonApkSmokeStatusV32.passed)} عدّت، '
        '${countOf(SukoonApkSmokeStatusV32.failed)} وقعت، '
        '${countOf(SukoonApkSmokeStatusV32.blocked)} اتحجبت، '
        '${countOf(SukoonApkSmokeStatusV32.notRun)} لسه).';
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'templateId': templateId,
    'apkBuilt': apkBuilt,
    'summaryAr': summaryAr,
    'steps': steps.map((SukoonApkSmokeStepV32 s) => s.toJson()).toList(),
  };
}

// 6. Ledger card -----------------------------------------------------------------

/// Template ledger: the three v32 templates with file counts,
/// ZIP sizes and pre-publish scores. Solid surface, ledger rows,
/// gold seed micro only. Projects are generated by the caller.
class SukoonTemplatesCardV32 extends StatelessWidget {
  const SukoonTemplatesCardV32({
    super.key,
    required this.projects,
    this.onTemplateTap,
  });

  final List<SukoonTemplateProjectV32> projects;
  final ValueChanged<SukoonAppTemplateV32>? onTemplateTap;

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
                    'قوالب تطبيقات كاملة — v32',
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
              'تواصل وتجارة وميديا: كل قالب مشروع Flutter كامل '
              'مثبّت على $sukoonTemplatesV32GitRef، دومين بحسابات '
              'صحيحة واختبارات، أيقونات PNG، وZIP مضغوط DEFLATE.',
              style: _body(13, FontWeight.w600, _muted),
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < projects.length; i++) ...<Widget>[
              if (i > 0) const Divider(height: 1, color: _hairline),
              _TemplateRowV32(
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

class _TemplateRowV32 extends StatelessWidget {
  const _TemplateRowV32({required this.project, this.onTap});

  final SukoonTemplateProjectV32 project;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SukoonPrePublishReportV32 report = project.prePublish();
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
