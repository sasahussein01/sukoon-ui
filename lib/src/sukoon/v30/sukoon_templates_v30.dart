// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v30 (part C) — store / education / AI-agent project
/// templates, pre-publish check v30, and an APK smoke plan/result
/// model.
///
/// Three complete, runnable Flutter project templates (~22 files
/// each) built on the v29 template primitives (v26 recipe + file
/// generator, v27 PNG icon renderer, v28 deflate ZIP writer):
///
///  * [SukoonAppTemplateV30.store] — «سكون متجر»: catalog ledger,
///    cart, checkout. Money is integer piasters end to end; totals
///    (discount, shipping, 14% VAT, grand total) are exact integer
///    arithmetic in the generated `lib/domain/store_domain.dart`,
///    never floating point.
///  * [SukoonAppTemplateV30.education] — «سكون تعليم»: courses,
///    lessons, progress. Progress is integer permille
///    (completed×1000÷total) in the generated domain file.
///  * [SukoonAppTemplateV30.agent] — «سكون وكيل»: thread with a
///    working composer, tool-call ledger rows, session settings.
///    No API key in code: the generated app reads it from
///    `--dart-define` at run time.
///
/// Each template: `pubspec.yaml` pinning Sukoon to `v30.0.0`,
/// `lib/main.dart` booting through `SukoonApp`, three ledger
/// screens, a pure-Dart domain file, widget + domain tests, an
/// Arabic README, Android/iOS manifest snippets, real PNG icons,
/// and the whole set as deterministic deflate ZIP bytes.
///
/// [SukoonPrePublishCheckV30] layers on the v29 check (which layers
/// on v26): wider secret shapes including literal API keys,
/// unpinned/moving git refs, template completeness (domain file,
/// domain test, three screens), float-money and placeholder and
/// fake-metric hints, plus everything v29 already scanned
/// (secrets, icons, permission docs, privacy link, anti-slop code
/// hints). Score 0–100, Arabic findings with fixes.
///
/// [SukoonApkSmokePlanV30] / [SukoonApkSmokeResultV30] model the
/// real-device proof chain (generate → flutter create → pub get →
/// analyze → test → build apk) with honest per-step status:
/// passed / failed / blocked / notRun. The model never reports an
/// APK as built unless the build step itself passed. In sandboxes
/// where Java/Gradle networking is blocked the build step is
/// `blocked` with the exact failure recorded — that is a result,
/// not a success.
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
import '../v29/sukoon_project_templates_v29.dart';

/// Version stamp for v30 template artifacts.
const String sukoonTemplatesV30Version = '30.0.0';

/// The exact Sukoon git ref generated pubspecs pin.
const String sukoonTemplatesV30GitRef = 'v30.0.0';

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

// 1. Template catalogue --------------------------------------------------------

/// A full app template: identity, recipe, screens, and the pure
/// Dart domain file whose arithmetic the generated tests verify.
enum SukoonAppTemplateV30 {
  store(
    id: 'store',
    labelAr: 'تطبيق متجر',
    appNameAr: 'سكون متجر',
    appNameEn: 'Sukoon Store',
    packageId: 'com.sukoon.store',
    kit: null,
    descriptionAr:
        'متجر هادئ بالعربي: كتالوج دفتري، سلة، وإتمام شراء '
        'بإجماليات دقيقة بالقرش من غير كسور عائمة.',
    screenLabelsAr: <String>['الكتالوج', 'السلة', 'إتمام الشراء'],
    screenFiles: <String>[
      'lib/screens/catalog_screen.dart',
      'lib/screens/cart_screen.dart',
      'lib/screens/checkout_screen.dart',
    ],
    screenClasses: <String>['CatalogScreen', 'CartScreen', 'CheckoutScreen'],
    domainFile: 'lib/domain/store_domain.dart',
  ),
  education(
    id: 'education',
    labelAr: 'تطبيق تعليم',
    appNameAr: 'سكون تعليم',
    appNameEn: 'Sukoon Learn',
    packageId: 'com.sukoon.learn',
    kit: SukoonProjectKit.learning,
    descriptionAr:
        'تعلّم هادئ بالعربي: كورسات ودروس وتقدّم محسوب '
        'بالألف من غير أرقام تجميلية.',
    screenLabelsAr: <String>['الكورسات', 'الدروس', 'التقدّم'],
    screenFiles: <String>[
      'lib/screens/courses_screen.dart',
      'lib/screens/lessons_screen.dart',
      'lib/screens/progress_screen.dart',
    ],
    screenClasses: <String>['CoursesScreen', 'LessonsScreen', 'ProgressScreen'],
    domainFile: 'lib/domain/education_domain.dart',
  ),
  agent(
    id: 'agent',
    labelAr: 'تطبيق وكيل ذكاء',
    appNameAr: 'سكون وكيل',
    appNameEn: 'Sukoon Agent',
    packageId: 'com.sukoon.agent',
    kit: null,
    descriptionAr:
        'وكيل هادئ بالعربي: محادثة دفترية، سطور أدوات بحالتها '
        'ووقتها، ومحرّر رسائل — والمفتاح بره الكود.',
    screenLabelsAr: <String>['المحادثة', 'الأدوات', 'الجلسة'],
    screenFiles: <String>[
      'lib/screens/thread_screen.dart',
      'lib/screens/tools_screen.dart',
      'lib/screens/session_screen.dart',
    ],
    screenClasses: <String>['ThreadScreen', 'ToolsScreen', 'SessionScreen'],
    domainFile: 'lib/domain/agent_domain.dart',
  );

  const SukoonAppTemplateV30({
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

  /// The v26 recipe kit this template selects, when a real kit
  /// matches the domain (education). Store and agent ship ledger
  /// screens only — no kit is mounted under a false name.
  final SukoonProjectKit? kit;
  final String descriptionAr;

  /// Bottom-switcher labels, screen files, and screen classes, in
  /// switcher order.
  final List<String> screenLabelsAr;
  final List<String> screenFiles;
  final List<String> screenClasses;

  /// Pure-Dart domain file (money / progress / composer math).
  final String domainFile;

  /// The v26 recipe this template is generated from. Callers may
  /// pass their own spec to rename the app; the template still
  /// owns the screens and domain.
  SukoonProjectRecipeSpec get recipe => SukoonProjectRecipeSpec(
    appNameAr: appNameAr,
    appNameEn: appNameEn,
    packageId: packageId,
    kits: <SukoonProjectKit>[if (kit != null) kit!],
    descriptionAr: descriptionAr,
    island: true,
    notifications: true,
    mediaSession: false,
  );

  static SukoonAppTemplateV30? byId(String id) {
    for (final SukoonAppTemplateV30 t in values) {
      if (t.id == id) return t;
    }
    return null;
  }
}

// 2. Generated template project ------------------------------------------------

/// One generated v30 template: text files, real PNG icons, and
/// the deflate ZIP of the whole set under a root folder.
@immutable
class SukoonTemplateProjectV30 {
  SukoonTemplateProjectV30({
    required this.template,
    required this.spec,
    required Map<String, String> textFiles,
    required Map<String, Uint8List> iconPngs,
    required this.zipResult,
  }) : textFiles = Map<String, String>.unmodifiable(textFiles),
       iconPngs = Map<String, Uint8List>.unmodifiable(iconPngs);

  final SukoonAppTemplateV30 template;
  final SukoonProjectRecipeSpec spec;

  /// Path → text, in apply order (pubspec → code → domain →
  /// screens → tests → platform snippets → spec → docs).
  final Map<String, String> textFiles;

  /// Path → PNG bytes (Android mipmaps + 512 store icon).
  final Map<String, Uint8List> iconPngs;

  /// The whole project packed by the v28 deflate ZIP writer.
  final SukoonDeflateZipResult zipResult;

  Uint8List get zipBytes => zipResult.zipBytes;
  String get zipFileName => '${spec.dartPackageName}-sukoon-v30.zip';
  int get fileCount => textFiles.length + iconPngs.length;

  int get totalTextBytes => textFiles.values.fold<int>(
    0,
    (int sum, String t) => sum + utf8.encode(t).length,
  );

  String get summaryAr =>
      'قالب ${template.labelAr} «${spec.appNameAr}»: $fileCount ملف '
      '(${textFiles.length} نصي و${iconPngs.length} أيقونة PNG)، '
      'ثلاث شاشات دفترية وملف دومين ${template.domainFile}، '
      'وسكون مثبّتة على $sukoonTemplatesV30GitRef. '
      '${zipResult.summaryAr}.';

  /// Runs the v30 pre-publish check over this exact file set.
  SukoonPrePublishReportV30 prePublish() =>
      SukoonPrePublishCheckV30.checkTemplate(this);

  /// The APK smoke plan for this project (commands only; running
  /// them is the caller's step, recorded in a result).
  SukoonApkSmokePlanV30 get smokePlan => SukoonApkSmokePlanV30.forProject(this);
}

/// Generates [SukoonTemplateProjectV30]s. Deterministic and
/// side-effect free, exactly like the v29 generator: writing
/// files, `flutter create`, and compiling are the caller's steps.
class SukoonTemplatesV30 {
  const SukoonTemplatesV30._();

  static SukoonTemplateProjectV30 generateStore({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV30.store, spec: spec);

  static SukoonTemplateProjectV30 generateEducation({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV30.education, spec: spec);

  static SukoonTemplateProjectV30 generateAgent({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV30.agent, spec: spec);

  static List<SukoonTemplateProjectV30> generateAll() =>
      <SukoonTemplateProjectV30>[
        for (final SukoonAppTemplateV30 t in SukoonAppTemplateV30.values)
          generate(t),
      ];

  static SukoonTemplateProjectV30 generate(
    SukoonAppTemplateV30 template, {
    SukoonProjectRecipeSpec? spec,
  }) {
    final SukoonProjectRecipeSpec effective = spec ?? template.recipe;
    effective.validate();

    // Base file set from the v26 generator, re-pinned to v30.0.0
    // the same way v29 re-pinned to its own ref. main.dart, the
    // widget test and the README are replaced below; domain,
    // screens and the domain test are added.
    final SukoonGeneratedProject base =
        SukoonFlutterProjectGenerator.generateFrom(effective);
    final Map<String, String> files = <String, String>{
      for (final MapEntry<String, String> e in base.files.entries)
        e.key: e.value
            .replaceAll('v26.0.0', sukoonTemplatesV30GitRef)
            .replaceAll('26.0.0', sukoonTemplatesV30Version),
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
        '${const JsonEncoder.withIndent('  ').convert(<String, Object?>{'template': template.id, 'labelAr': template.labelAr, 'sukoonVersion': sukoonTemplatesV30Version, 'sukoonGitRef': sukoonTemplatesV30GitRef, 'domainFile': template.domainFile, 'screens': template.screenFiles, 'appNameAr': effective.appNameAr, 'packageId': effective.packageId})}\n';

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
    return SukoonTemplateProjectV30(
      template: template,
      spec: effective,
      textFiles: files,
      iconPngs: icons,
      zipResult: zip,
    );
  }

  static String _fill(
    String source,
    SukoonAppTemplateV30 template,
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
    SukoonAppTemplateV30 template,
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
// __APP_AR__ — تطبيق مولّد من قالب سكون UI v30.0.0.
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

const Map<SukoonAppTemplateV30, String> _domainTemplates =
    <SukoonAppTemplateV30, String>{
      SukoonAppTemplateV30.store: _storeDomainTemplate,
      SukoonAppTemplateV30.education: _educationDomainTemplate,
      SukoonAppTemplateV30.agent: _agentDomainTemplate,
    };

const String _storeDomainTemplate = r'''
// دومين المتجر: الفلوس بالقرش (عدد صحيح) من أول سطر لآخر سطر.
// مفيش كسور عائمة في أي إجمالي — الخصم والشحن وضريبة القيمة
// المضافة (١٤٪) حسابات صحيحة بتقريب نصف لأعلى، والاختبارات
// في test/domain_test.dart بتثبت الأرقام دي بالقرش.

/// منتج في الكتالوج. السعر بالقرش: 24500 يعني 245.00 جنيه.
class Product {
  const Product({
    required this.id,
    required this.nameAr,
    required this.pricePiasters,
    required this.stock,
  });

  final String id;
  final String nameAr;
  final int pricePiasters;
  final int stock;
}

/// سطر في السلة: منتج وكمية.
class CartLine {
  const CartLine({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  int get lineTotalPiasters => product.pricePiasters * quantity;
  bool get withinStock => quantity >= 0 && quantity <= product.stock;
}

/// إجماليات السلة، كلها بالقرش وكلها أعداد صحيحة.
class CartTotals {
  const CartTotals({
    required this.subtotalPiasters,
    required this.discountPiasters,
    required this.shippingPiasters,
    required this.vatPiasters,
    required this.totalPiasters,
    required this.itemCount,
  });

  final int subtotalPiasters;
  final int discountPiasters;
  final int shippingPiasters;
  final int vatPiasters;
  final int totalPiasters;
  final int itemCount;

  bool get freeShipping => shippingPiasters == 0 && subtotalPiasters > 0;
}

/// قواعد التسعير في مكان واحد عشان تتغير من غير ما تدوّر.
abstract final class StorePricing {
  /// خصم ١٠٪ لما المجموع الفرعي يوصل 500.00 جنيه أو أكتر.
  static const int discountThresholdPiasters = 50000;
  static const int discountPercent = 10;

  /// الشحن 60.00 جنيه، ومجاني لما الصافي بعد الخصم يوصل
  /// 1000.00 جنيه أو أكتر.
  static const int shippingPiasters = 6000;
  static const int freeShippingThresholdPiasters = 100000;

  /// ضريبة القيمة المضافة ١٤٪ على الصافي بعد الخصم.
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
    final int discount = subtotal >= discountThresholdPiasters
        ? percentOf(subtotal, discountPercent)
        : 0;
    final int net = subtotal - discount;
    final int shipping = subtotal == 0 || net >= freeShippingThresholdPiasters
        ? 0
        : shippingPiasters;
    final int vat = percentOf(net, vatPercent);
    return CartTotals(
      subtotalPiasters: subtotal,
      discountPiasters: discount,
      shippingPiasters: shipping,
      vatPiasters: vat,
      totalPiasters: net + shipping + vat,
      itemCount: items,
    );
  }

  /// السلة جاهزة لإتمام الشراء لما فيها حاجة، وكل كمية في
  /// حدود المخزون، والإجمالي موجب.
  static bool canCheckout(List<CartLine> lines) =>
      lines.isNotEmpty &&
      lines.every((CartLine l) => l.quantity > 0 && l.withinStock) &&
      totals(lines).totalPiasters > 0;
}

/// تنسيق مبلغ بالقرش: 69561 تبقى "695.61 ج.م".
String formatEgp(int piasters) {
  final String sign = piasters < 0 ? '-' : '';
  final int abs = piasters.abs();
  final String pounds = '${abs ~/ 100}';
  final String rest = '${abs % 100}'.padLeft(2, '0');
  return '$sign$pounds.$rest ج.م';
}

/// بيانات تجريبية للعرض — بدّلها بكتالوجك الحقيقي.
abstract final class StoreSample {
  static const List<Product> catalog = <Product>[
    Product(id: 'notebook', nameAr: 'دفتر ورقي مجلد', pricePiasters: 24500, stock: 34),
    Product(id: 'pen', nameAr: 'قلم حبر أسود', pricePiasters: 12950, stock: 120),
    Product(id: 'bag', nameAr: 'شنطة قماش', pricePiasters: 38900, stock: 17),
    Product(id: 'mug', nameAr: 'كوب خزفي', pricePiasters: 17525, stock: 48),
    Product(id: 'lamp', nameAr: 'مصباح مكتب', pricePiasters: 64000, stock: 9),
    Product(id: 'stand', nameAr: 'حامل هاتف خشبي', pricePiasters: 21075, stock: 26),
  ];

  /// سلة تجريبية: دفتران وقلم — إجماليها محسوب في الاختبارات.
  static const List<CartLine> cart = <CartLine>[
    CartLine(product: Product(id: 'notebook', nameAr: 'دفتر ورقي مجلد', pricePiasters: 24500, stock: 34), quantity: 2),
    CartLine(product: Product(id: 'pen', nameAr: 'قلم حبر أسود', pricePiasters: 12950, stock: 120), quantity: 1),
  ];
}
''';

const String _educationDomainTemplate = r'''
// دومين التعليم: التقدّم بالألف (permille) بأعداد صحيحة —
// 541 يعني 54.1٪. مفيش نسب تجميلية: كل رقم جاي من دروس
// منجزة على دروس كلية، والاختبارات بتثبت الحساب.

/// كورس: دروس كلية ومنجزة ودقائق متبقية محسوبة من الدروس.
class Course {
  const Course({
    required this.id,
    required this.titleAr,
    required this.totalLessons,
    required this.completedLessons,
    required this.minutesPerLesson,
  });

  final String id;
  final String titleAr;
  final int totalLessons;
  final int completedLessons;
  final int minutesPerLesson;

  int get remainingLessons => totalLessons - completedLessons;
  int get remainingMinutes => remainingLessons * minutesPerLesson;
  bool get finished => remainingLessons == 0 && totalLessons > 0;

  /// التقدّم بالألف: منجز × ١٠٠٠ ÷ كلي (قسمة صحيحة لأسفل).
  int get progressPermille =>
      totalLessons == 0 ? 0 : completedLessons * 1000 ~/ totalLessons;
}

/// درس واحد في قائمة الدروس.
class Lesson {
  const Lesson({
    required this.titleAr,
    required this.minutes,
    required this.done,
  });

  final String titleAr;
  final int minutes;
  final bool done;
}

/// حسابات التقدّم العامة عبر الكورسات.
abstract final class EducationProgress {
  static int totalLessons(List<Course> courses) =>
      courses.fold(0, (int s, Course c) => s + c.totalLessons);

  static int completedLessons(List<Course> courses) =>
      courses.fold(0, (int s, Course c) => s + c.completedLessons);

  static int remainingLessons(List<Course> courses) =>
      totalLessons(courses) - completedLessons(courses);

  static int remainingMinutes(List<Course> courses) =>
      courses.fold(0, (int s, Course c) => s + c.remainingMinutes);

  /// التقدّم العام مرجّح بالدروس، مش متوسط نسب الكورسات.
  static int overallPermille(List<Course> courses) {
    final int total = totalLessons(courses);
    return total == 0 ? 0 : completedLessons(courses) * 1000 ~/ total;
  }

  /// أول كورس لسه ما خلصش — هو «الدرس الجاي» في الشاشة.
  static Course? nextCourse(List<Course> courses) {
    for (final Course c in courses) {
      if (!c.finished) return c;
    }
    return null;
  }

  /// تنسيق بالألف كنسبة بعشرية واحدة: 541 تبقى "54.1٪".
  static String formatPermille(int permille) =>
      '${permille ~/ 10}.${permille % 10}٪';
}

/// بيانات تجريبية للعرض — بدّلها بكورساتك الحقيقية.
abstract final class EducationSample {
  static const List<Course> courses = <Course>[
    Course(id: 'arabic', titleAr: 'العربية للناطقين بغيرها', totalLessons: 24, completedLessons: 9, minutesPerLesson: 18),
    Course(id: 'math', titleAr: 'أساسيات الجبر', totalLessons: 18, completedLessons: 18, minutesPerLesson: 22),
    Course(id: 'history', titleAr: 'تاريخ مصر الحديث', totalLessons: 30, completedLessons: 12, minutesPerLesson: 15),
  ];

  static const List<Lesson> lessons = <Lesson>[
    Lesson(titleAr: 'الدرس ٨ — الجملة الاسمية', minutes: 18, done: true),
    Lesson(titleAr: 'الدرس ٩ — كان وأخواتها', minutes: 18, done: true),
    Lesson(titleAr: 'الدرس ١٠ — إنّ وأخواتها', minutes: 20, done: false),
    Lesson(titleAr: 'الدرس ١١ — الحال', minutes: 16, done: false),
    Lesson(titleAr: 'الدرس ١٢ — التمييز', minutes: 19, done: false),
  ];
}
''';

const String _agentDomainTemplate = r'''
// دومين الوكيل: رسائل المحادثة، سطور الأدوات بحالتها ووقتها،
// وحالة محرّر الرسائل. مفيش مفتاح API في الكود — الشاشة بتقراه
// من --dart-define وقت التشغيل، وفحص ما قبل النشر بيصطاد أي
// مفتاح مكتوب صراحة.

enum MessageRole { user, agent }

class ThreadMessage {
  const ThreadMessage({required this.role, required this.textAr});

  final MessageRole role;
  final String textAr;
}

enum ToolStatus { done, running, failed }

extension ToolStatusAr on ToolStatus {
  String get labelAr => switch (this) {
        ToolStatus.done => 'خلصت',
        ToolStatus.running => 'شغالة',
        ToolStatus.failed => 'وقعت',
      };
}

/// استدعاء أداة واحد: الاسم والحالة والوقت بالملي ثانية.
class ToolCall {
  const ToolCall({
    required this.nameAr,
    required this.status,
    required this.durationMs,
    required this.noteAr,
  });

  final String nameAr;
  final ToolStatus status;
  final int durationMs;
  final String noteAr;
}

/// ملخص سطور الأدوات: عدّادات بالحالة ومجموع الأوقات.
abstract final class ToolLedger {
  static int countOf(List<ToolCall> calls, ToolStatus status) =>
      calls.where((ToolCall c) => c.status == status).length;

  static int totalDurationMs(List<ToolCall> calls) =>
      calls.fold(0, (int s, ToolCall c) => s + c.durationMs);

  /// تنسيق مدة: 695 تبقى "695ms" و1500 تبقى "1.5s".
  static String formatDuration(int ms) =>
      ms < 1000 ? '${ms}ms' : '${(ms / 1000).toStringAsFixed(1)}s';
}

/// حالة محرّر الرسائل: حد أحرف، قابلية إرسال، وتقدير رموز
/// معلن كتقدير (٤ أحرف للرمز تقريبًا) مش رقم مقاس.
class ComposerState {
  const ComposerState(this.draft);

  final String draft;

  static const int maxChars = 2000;

  String get trimmed => draft.trim();
  int get charCount => draft.length;
  int get remainingChars => maxChars - charCount;
  bool get overLimit => charCount > maxChars;
  bool get canSend => trimmed.isNotEmpty && !overLimit;

  /// تقدير تقريبي بس: (الأحرف + ٣) ÷ ٤.
  int get estimatedTokens => (charCount + 3) ~/ 4;
}

/// بيانات تجريبية للعرض — بدّلها بمحادثتك الحقيقية.
abstract final class AgentSample {
  static const List<ThreadMessage> thread = <ThreadMessage>[
    ThreadMessage(role: MessageRole.user, textAr: 'لخّص ملف الاجتماع ورتّب المهام حسب الأقرب.'),
    ThreadMessage(role: MessageRole.agent, textAr: 'قرأت الملف: ٣ مهام، أقربها مراجعة العرض يوم الخميس.'),
    ThreadMessage(role: MessageRole.user, textAr: 'ضيفها في التقويم وابعت ملخص للفريق.'),
    ThreadMessage(role: MessageRole.agent, textAr: 'اتضافت في التقويم. الملخص جاهز ومستني تأكيدك قبل الإرسال.'),
  ];

  static const List<ToolCall> tools = <ToolCall>[
    ToolCall(nameAr: 'قراءة ملف الاجتماع', status: ToolStatus.done, durationMs: 420, noteAr: '٤ صفحات، ٣ مهام مستخرجة'),
    ToolCall(nameAr: 'إضافة حدث في التقويم', status: ToolStatus.done, durationMs: 180, noteAr: 'الخميس ١٠ صباحًا'),
    ToolCall(nameAr: 'صياغة ملخص الفريق', status: ToolStatus.running, durationMs: 0, noteAr: 'مستنية تأكيد الإرسال'),
    ToolCall(nameAr: 'رفع مرفق', status: ToolStatus.failed, durationMs: 95, noteAr: 'الشبكة قطعت — إعادة المحاولة يدويًا'),
  ];
}
''';

const Map<SukoonAppTemplateV30, List<String>> _screenTemplates =
    <SukoonAppTemplateV30, List<String>>{
      SukoonAppTemplateV30.store: <String>[
        _storeCatalogTemplate,
        _storeCartTemplate,
        _storeCheckoutTemplate,
      ],
      SukoonAppTemplateV30.education: <String>[
        _educationCoursesTemplate,
        _educationLessonsTemplate,
        _educationProgressTemplate,
      ],
      SukoonAppTemplateV30.agent: <String>[
        _agentThreadTemplate,
        _agentToolsTemplate,
        _agentSessionTemplate,
      ],
    };

const String _storeCatalogTemplate = r'''
// كتالوج المتجر: دفتر هادئ — كل منتج سطر بسعره بالجنيه والقرش
// والمخزون المتبقي. البيانات تجريبية (StoreSample) لحد ما
// تربط كتالوجك الحقيقي.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/store_domain.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<Product> catalog = StoreSample.catalog;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الكتالوج',
              title: '${catalog.length} منتجات، أغلاها مصباح المكتب',
              lede: 'الأسعار بالجنيه والقرش من ملف الدومين، '
                  'والمخزون مكتوب جنب كل منتج. بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < catalog.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: catalog[i].nameAr,
                value: formatEgp(catalog[i].pricePiasters),
                note: 'المخزون: ${catalog[i].stock} قطعة',
                showHairline: i + 1 < catalog.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _storeCartTemplate = r'''
// سلة المتجر: سطور الكميات وبعدها دفتر الإجماليات — مجموع
// فرعي، خصم، شحن، ضريبة، إجمالي. كل رقم جاي من StorePricing
// بالقرش، فاللي شايفه هو اللي هيتدفع.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/store_domain.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<CartLine> lines = StoreSample.cart;
    final CartTotals totals = StorePricing.totals(lines);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · السلة',
              title: '${totals.itemCount} قطع بإجمالي '
                  '${formatEgp(totals.totalPiasters)}',
              lede: 'خصم ١٠٪ اتطبق لأن المجموع الفرعي عدى '
                  '500.00 ج.م، والشحن لسه مش مجاني. بيانات تجريبية.',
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
              label: 'خصم ١٠٪',
              value: '-${formatEgp(totals.discountPiasters)}',
            ),
            SukoonSpecimenRow(
              index: '—',
              label: 'الشحن',
              value: totals.freeShipping
                  ? 'مجاني'
                  : formatEgp(totals.shippingPiasters),
              note: 'مجاني من صافي 1000.00 ج.م',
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

const String _storeCheckoutTemplate = r'''
// إتمام الشراء: مراجعة أخيرة قبل الدفع — الإجمالي نفسه من
// السلة، عنوان التوصيل، وطريقة الدفع. اربط زر التأكيد
// ببوابة الدفع بتاعتك؛ القالب ما بيخصمش حاجة.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/store_domain.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CartTotals totals = StorePricing.totals(StoreSample.cart);
    final bool ready = StorePricing.canCheckout(StoreSample.cart);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · إتمام الشراء',
              title: 'المستحق ${formatEgp(totals.totalPiasters)} '
                  'شامل الشحن والضريبة',
              lede: ready
                  ? 'السلة في حدود المخزون وجاهزة للتأكيد.'
                  : 'السلة مش جاهزة: راجع الكميات والمخزون.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            const SukoonSpecimenRow(
              index: '٠١',
              label: 'عنوان التوصيل',
              value: 'مدينة نصر',
              note: 'شارع مصطفى النحاس — بدّله بعنوان عميلك',
            ),
            const SukoonSpecimenRow(
              index: '٠٢',
              label: 'طريقة الدفع',
              value: 'بطاقة عند الاستلام',
              note: 'بوابة الدفع بتتربط من كودك، مش من القالب',
            ),
            SukoonSpecimenRow(
              index: '٠٣',
              label: 'الإجمالي النهائي',
              value: formatEgp(totals.totalPiasters),
              note: '${totals.itemCount} قطع، شحن '
                  '${formatEgp(totals.shippingPiasters)}',
              showHairline: false,
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: ready ? () {} : null,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: ready
                      ? scheme.primary
                      : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  'تأكيد الطلب — ${formatEgp(totals.totalPiasters)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: ready
                        ? scheme.onPrimary
                        : scheme.onSurfaceVariant,
                    height: 1.8,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
''';

const String _educationCoursesTemplate = r'''
// كورسات التعليم: دفتر هادئ — كل كورس سطر بدروسه المنجزة
// ونسبته المحسوبة بالألف. البيانات تجريبية (EducationSample).
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/education_domain.dart';

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<Course> courses = EducationSample.courses;
    final int overall = EducationProgress.overallPermille(courses);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الكورسات',
              title: '${EducationProgress.completedLessons(courses)} '
                  'من ${EducationProgress.totalLessons(courses)} درسًا '
                  'خلصوا (${EducationProgress.formatPermille(overall)})',
              lede: 'كورس الجبر خلص بالكامل، والباقي '
                  '${EducationProgress.remainingLessons(courses)} درسًا. '
                  'بيانات تجريبية.',
              numeral: '01',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < courses.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: courses[i].titleAr,
                value:
                    EducationProgress.formatPermille(courses[i].progressPermille),
                note: '${courses[i].completedLessons} من '
                    '${courses[i].totalLessons} درسًا — '
                    'متبقي ${courses[i].remainingMinutes} دقيقة',
                showHairline: i + 1 < courses.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _educationLessonsTemplate = r'''
// دروس الكورس الحالي: سطور بحالة كل درس ومدته، والدرس الجاي
// هو أول درس لسه ما اتعملش.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/education_domain.dart';

class LessonsScreen extends StatelessWidget {
  const LessonsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<Lesson> lessons = EducationSample.lessons;
    final int done = lessons.where((Lesson l) => l.done).length;
    final int minutesLeft = lessons
        .where((Lesson l) => !l.done)
        .fold(0, (int s, Lesson l) => s + l.minutes);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الدروس',
              title: 'خلصت $done من ${lessons.length} دروس معروضة هنا',
              lede: 'المتبقي في القائمة دي $minutesLeft دقيقة، '
                  'والدرس الجاي «إنّ وأخواتها». بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < lessons.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: lessons[i].titleAr,
                value: lessons[i].done ? 'خلص' : '${lessons[i].minutes} دقيقة',
                note: lessons[i].done
                    ? 'اتسجل منجزًا في الدومين'
                    : 'لسه ما اتفتحش',
                showHairline: i + 1 < lessons.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _educationProgressTemplate = r'''
// تقدّم التعليم: النسبة العامة المرجّحة بالدروس، الدروس
// والدقائق المتبقية، والكورس الجاي — كلها من الدومين.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/education_domain.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<Course> courses = EducationSample.courses;
    final int overall = EducationProgress.overallPermille(courses);
    final Course? next = EducationProgress.nextCourse(courses);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · التقدّم',
              title: 'التقدّم العام '
                  '${EducationProgress.formatPermille(overall)} '
                  'بالدروس المرجّحة',
              lede: 'متبقي '
                  '${EducationProgress.remainingLessons(courses)} درسًا '
                  'في ${EducationProgress.remainingMinutes(courses)} '
                  'دقيقة تقديرية. بيانات تجريبية.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: overall / 1000,
                minHeight: 8,
                backgroundColor: scheme.surfaceContainerHighest,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            SukoonSpecimenRow(
              index: '٠١',
              label: 'دروس منجزة',
              value: '${EducationProgress.completedLessons(courses)}',
            ),
            SukoonSpecimenRow(
              index: '٠٢',
              label: 'دروس متبقية',
              value: '${EducationProgress.remainingLessons(courses)}',
            ),
            SukoonSpecimenRow(
              index: '٠٣',
              label: 'الكورس الجاي',
              value: next?.titleAr ?? 'كله خلص',
              note: next == null
                  ? 'مفيش كورس مفتوح'
                  : 'متبقي فيه ${next.remainingLessons} درسًا',
              showHairline: false,
            ),
          ],
        ),
      ),
    );
  }
}
''';

const String _agentThreadTemplate = r'''
// محادثة الوكيل: سطور دفترية للرسائل (مش فقاعات ملوّنة)،
// ومحرّر رسائل شغال تحت: حد ٢٠٠٠ حرف، عدّاد متبقي، وتقدير
// رموز معلن كتقدير. الإرسال بيضيف سطرك للمحادثة محليًا؛
// اربطه بخدمتك الحقيقية، والمفتاح من --dart-define.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/agent_domain.dart';

class ThreadScreen extends StatefulWidget {
  const ThreadScreen({super.key});

  @override
  State<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends State<ThreadScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<ThreadMessage> _messages = <ThreadMessage>[
    ...AgentSample.thread,
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final ComposerState state = ComposerState(_controller.text);
    if (!state.canSend) return;
    setState(() {
      _messages.add(
        ThreadMessage(role: MessageRole.user, textAr: state.trimmed),
      );
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ComposerState composer = ComposerState(_controller.text);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                children: <Widget>[
                  SukoonEditorialHeader(
                    eyebrow: '__APP_AR__ · المحادثة',
                    title: '${_messages.length} رسائل في الجلسة دي',
                    lede: 'الأدوات اللي اشتغلت في تبويب «الأدوات» '
                        'بحالتها ووقتها. بيانات تجريبية.',
                    numeral: '01',
                  ),
                  const SizedBox(height: 24),
                  for (int i = 0; i < _messages.length; i++)
                    SukoonSpecimenRow(
                      index: '${i + 1}'.padLeft(2, '0'),
                      label: _messages[i].role == MessageRole.user
                          ? 'أنت'
                          : 'الوكيل',
                      value: '',
                      note: _messages[i].textAr,
                      showHairline: i + 1 < _messages.length,
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  TextField(
                    controller: _controller,
                    maxLines: 3,
                    minLines: 1,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'اكتب طلبك للوكيل…',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'متبقي ${composer.remainingChars} حرف — '
                          'تقدير الرموز ${composer.estimatedTokens}',
                          style: TextStyle(
                            color: composer.overLimit
                                ? scheme.error
                                : scheme.onSurfaceVariant,
                            height: 1.8,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: composer.canSend ? _send : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: composer.canSend
                                ? scheme.primary
                                : scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            'إرسال',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: composer.canSend
                                  ? scheme.onPrimary
                                  : scheme.onSurfaceVariant,
                              height: 1.8,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
''';

const String _agentToolsTemplate = r'''
// أدوات الوكيل: دفتر استدعاءات — كل أداة سطر بحالتها ووقتها
// وملحوظتها، والملخص فوق بعدّادات حقيقية من الدومين.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/agent_domain.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<ToolCall> tools = AgentSample.tools;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الأدوات',
              title: '${ToolLedger.countOf(tools, ToolStatus.done)} '
                  'خلصوا، وواحدة شغالة، وواحدة وقعت',
              lede: 'مجموع أوقات الأدوات '
                  '${ToolLedger.formatDuration(ToolLedger.totalDurationMs(tools))} '
                  'في الجلسة دي. بيانات تجريبية.',
              numeral: '02',
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < tools.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: tools[i].nameAr,
                value: tools[i].status == ToolStatus.running
                    ? tools[i].status.labelAr
                    : '${tools[i].status.labelAr} — '
                          '${ToolLedger.formatDuration(tools[i].durationMs)}',
                note: tools[i].noteAr,
                showHairline: i + 1 < tools.length,
              ),
          ],
        ),
      ),
    );
  }
}
''';

const String _agentSessionTemplate = r'''
// جلسة الوكيل: إعدادات دفترية. المفتاح بييجي من البيئة وقت
// التشغيل (--dart-define=AGENT_API_KEY=...) ومش مكتوب في
// الكود أبدًا — الشاشة بتعرض وجوده بس، مش قيمته.
import 'package:sukoon_ui/sukoon_ui.dart';

import '../domain/agent_domain.dart';

class SessionScreen extends StatelessWidget {
  const SessionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const String keyFromEnv = String.fromEnvironment('AGENT_API_KEY');
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            const SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الجلسة',
              title: 'المفتاح من البيئة، وحد الرسالة ٢٠٠٠ حرف',
              lede: 'أي إجراء بيبعت أو بيحذف بيستنى تأكيدك الأول، '
                  'وسطور الأدوات بتتسجل بحالتها ووقتها.',
              numeral: '03',
            ),
            const SizedBox(height: 24),
            SukoonSpecimenRow(
              index: '٠١',
              label: 'مفتاح الخدمة',
              value: keyFromEnv.isEmpty ? 'مش مضبوط' : 'مضبوط من البيئة',
              note: 'بيتمرر بـ --dart-define ومش بيظهر في الكود',
            ),
            const SukoonSpecimenRow(
              index: '٠٢',
              label: 'حد أحرف الرسالة',
              value: '${ComposerState.maxChars} حرف',
            ),
            const SukoonSpecimenRow(
              index: '٠٣',
              label: 'تأكيد قبل الإرسال الخارجي',
              value: 'مفعّل',
              note: 'الملخصات والرسائل بتستنى موافقتك',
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

const Map<SukoonAppTemplateV30, String> _domainTestTemplates =
    <SukoonAppTemplateV30, String>{
      SukoonAppTemplateV30.store: _storeDomainTestTemplate,
      SukoonAppTemplateV30.education: _educationDomainTestTemplate,
      SukoonAppTemplateV30.agent: _agentDomainTestTemplate,
    };

const String _storeDomainTestTemplate = r'''
// اختبارات دومين المتجر: إجماليات دقيقة بالقرش.
// السلة التجريبية: دفتران (2×245.00) وقلم (129.50):
// فرعي 619.50، خصم 10٪ = 61.95، صافي 557.55، شحن 60.00،
// ضريبة 14٪ من الصافي = 78.06، إجمالي 695.61 جنيه.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/store_domain.dart';

void main() {
  test('إجماليات السلة التجريبية بالقرش', () {
    final CartTotals t = StorePricing.totals(StoreSample.cart);
    expect(t.subtotalPiasters, 61950);
    expect(t.discountPiasters, 6195);
    expect(t.shippingPiasters, 6000);
    expect(t.vatPiasters, 7806);
    expect(t.totalPiasters, 69561);
    expect(t.itemCount, 3);
    expect(formatEgp(t.totalPiasters), '695.61 ج.م');
    expect(StorePricing.canCheckout(StoreSample.cart), isTrue);
  });

  test('من غير خصم تحت الحد، وشحن مجاني فوق الألف صافي', () {
    const Product cheap = Product(
      id: 'x',
      nameAr: 'منتج',
      pricePiasters: 10000,
      stock: 5,
    );
    final CartTotals small = StorePricing.totals(
      const <CartLine>[CartLine(product: cheap, quantity: 1)],
    );
    expect(small.discountPiasters, 0);
    expect(small.shippingPiasters, 6000);
    expect(small.vatPiasters, 1400);
    expect(small.totalPiasters, 17400);

    const Product pricey = Product(
      id: 'y',
      nameAr: 'منتج غالي',
      pricePiasters: 120000,
      stock: 2,
    );
    final CartTotals big = StorePricing.totals(
      const <CartLine>[CartLine(product: pricey, quantity: 1)],
    );
    // فرعي 1200.00، خصم 120.00، صافي 1080.00 فوق حد الشحن
    // المجاني، ضريبة 151.20، إجمالي 1231.20.
    expect(big.discountPiasters, 12000);
    expect(big.shippingPiasters, 0);
    expect(big.freeShipping, isTrue);
    expect(big.vatPiasters, 15120);
    expect(big.totalPiasters, 123120);
  });

  test('سلة فاضية أو فوق المخزون ما تتمامش', () {
    expect(StorePricing.totals(const <CartLine>[]).totalPiasters, 0);
    expect(StorePricing.canCheckout(const <CartLine>[]), isFalse);
    const Product scarce = Product(
      id: 'z',
      nameAr: 'نادر',
      pricePiasters: 5000,
      stock: 1,
    );
    expect(
      StorePricing.canCheckout(
        const <CartLine>[CartLine(product: scarce, quantity: 2)],
      ),
      isFalse,
    );
  });
}
''';

const String _educationDomainTestTemplate = r'''
// اختبارات دومين التعليم: تقدّم بالألف مرجّح بالدروس.
// التجريبي: 9/24 + 18/18 + 12/30 = 39 من 72 درسًا
// = 541 بالألف (54.1٪)، متبقي 33 درسًا.
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/education_domain.dart';

void main() {
  test('التقدّم العام مرجّح بالدروس مش متوسط نسب', () {
    const List<Course> courses = EducationSample.courses;
    expect(EducationProgress.totalLessons(courses), 72);
    expect(EducationProgress.completedLessons(courses), 39);
    expect(EducationProgress.remainingLessons(courses), 33);
    expect(EducationProgress.overallPermille(courses), 541);
    expect(EducationProgress.formatPermille(541), '54.1٪');
    // دقائق متبقية: 15×18 + 0×22 + 18×15 = 270 + 270 = 540.
    expect(EducationProgress.remainingMinutes(courses), 540);
  });

  test('نسبة كل كورس لوحده', () {
    const List<Course> courses = EducationSample.courses;
    expect(courses[0].progressPermille, 375);
    expect(courses[1].progressPermille, 1000);
    expect(courses[1].finished, isTrue);
    expect(courses[2].progressPermille, 400);
    expect(EducationProgress.nextCourse(courses)?.id, 'arabic');
  });

  test('قوائم فاضية وكورس بلا دروس ما بيوقعوش الحساب', () {
    expect(EducationProgress.overallPermille(const <Course>[]), 0);
    expect(EducationProgress.nextCourse(const <Course>[]), isNull);
    const Course empty = Course(
      id: 'e',
      titleAr: 'فارغ',
      totalLessons: 0,
      completedLessons: 0,
      minutesPerLesson: 10,
    );
    expect(empty.progressPermille, 0);
    expect(empty.finished, isFalse);
  });
}
''';

const String _agentDomainTestTemplate = r'''
// اختبارات دومين الوكيل: عدّادات الأدوات، مجموع الأوقات،
// وحالة المحرّر (حد، إرسال، تقدير رموز معلن كتقدير).
import 'package:flutter_test/flutter_test.dart';
import 'package:__PACKAGE__/domain/agent_domain.dart';

void main() {
  test('دفتر الأدوات: عدّادات ومجموع أوقات', () {
    const List<ToolCall> tools = AgentSample.tools;
    expect(ToolLedger.countOf(tools, ToolStatus.done), 2);
    expect(ToolLedger.countOf(tools, ToolStatus.running), 1);
    expect(ToolLedger.countOf(tools, ToolStatus.failed), 1);
    // 420 + 180 + 0 + 95 = 695 ملي ثانية.
    expect(ToolLedger.totalDurationMs(tools), 695);
    expect(ToolLedger.formatDuration(695), '695ms');
    expect(ToolLedger.formatDuration(1500), '1.5s');
  });

  test('المحرّر: فراغ ما يتبعتش، وفوق الحد ما يتبعتش', () {
    expect(const ComposerState('').canSend, isFalse);
    expect(const ComposerState('   ').canSend, isFalse);
    expect(const ComposerState('لخّص الملف').canSend, isTrue);
    final ComposerState over = ComposerState('أ' * 2001);
    expect(over.overLimit, isTrue);
    expect(over.canSend, isFalse);
    expect(over.remainingChars, -1);
  });

  test('تقدير الرموز تقريبي ومعلن', () {
    // 8 أحرف: (8 + 3) ÷ 4 = 2 (قسمة صحيحة).
    expect(const ComposerState('12345678').estimatedTokens, 2);
    expect(const ComposerState('').estimatedTokens, 0);
  });
}
''';

const String _readmeTemplate = r'''
# __APP_AR__ (__APP_EN__)

__DESCRIPTION_AR__

مشروع Flutter مولّد من قالب سكون UI v30.0.0: ثلاث شاشات دفترية
(__LABEL1__، __LABEL2__، __LABEL3__) وملف دومين نقي
`__DOMAIN_FILE__` حساباته بأعداد صحيحة ومتغطية باختبارات.
الحزمة `__PACKAGE_ID__`، وسكون مثبّتة على إصدار `v30.0.0`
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
- `__DOMAIN_FILE__` — الحسابات النقية (فلوس بالقرش / تقدّم
  بالألف / عدّادات أدوات ومحرّر) من غير أي ويدجت.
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
- الأسرار (مفاتيح API، كلمات سر، ملفات توقيع) عمرها ما تدخل
  الكود أو الريبو؛ مرّرها وقت التشغيل بـ `--dart-define`
  أو من خزنة أسرار، و`.gitignore` المولّد بيحجب الأنواع
  الشائعة. فحص ما قبل النشر v30 بيدوّر على أشكالها الشائعة
  بما فيها مفاتيح API مكتوبة صراحة.

## قبل النشر

شغّل فحص ما قبل النشر v30 على ملفات المشروع: أسرار، أيقونات،
تثبيت مرجع سكون على `v30.0.0`، اكتمال القالب (دومين واختباره
وثلاث شاشات)، تبرير الأذونات، نصوص الخصوصية، وتلميحات ضد
السلوب — وبيديك درجة من ١٠٠ وملاحظات عربية بإصلاحات محددة.
الفحص نصي؛ البناء والتجربة على جهاز لسه شرط قبل الإرسال،
وخطة دخان الـAPK (توليد، إنشاء، جلب، تحليل، اختبار، بناء)
لازم تعدي خطواتها كلها قبل ما تقول إن فيه APK.

## ملحوظات صادقة

- القالب مولّد كنصوص وأيقونات؛ محدش كمّله أو جرّبه على جهاز
  نيابة عنك. `flutter analyze` و`flutter test` و`flutter run`
  هم إثباتك الأول.
- سكون UI لسه مش على pub.dev؛ الاعتمادية من GitHub بـ ref
  مثبّت `v30.0.0`، فالبناء قابل للتكرار طالما الريبو متاح.
- خدمات النظام والدفع والذكاء محتاجة حساباتك ومفاتيحك وإعداد
  المنصة؛ القالب بيجهّز الشاشات والحسابات بس.
''';

// 4. Pre-publish check v30 -----------------------------------------------------

/// The verdict of [SukoonPrePublishCheckV30]: the v29 report
/// (which contains the v26 report) plus the v30 findings, scored
/// together (100 − 15/error − 5/warning − 1/info, clamped — same
/// arithmetic as v26/v29 so scores compare across versions).
@immutable
class SukoonPrePublishReportV30 {
  SukoonPrePublishReportV30({
    required this.baseReport,
    required List<SukoonPublishFinding> extraFindings,
  }) : extraFindings = List<SukoonPublishFinding>.unmodifiable(extraFindings);

  /// What the v29 check (v26 + v29 layers) found on the same files.
  final SukoonPrePublishReportV29 baseReport;

  /// Findings only the v30 layer adds.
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
      ? 'جاهز للنشر من ناحية فحص v30 النصي: الدرجة $score/100، '
            'من غير أخطاء مانعة، و$warnings تنبيه و$infos ملحوظة. '
            'لسه لازم بناء وتجربة حقيقية على جهاز قبل الإرسال.'
      : 'مش جاهز للنشر: الدرجة $score/100، وفيه $errors خطأ مانع '
            'و$warnings تنبيه. صلّح الأخطاء الأول وبعدين أعد الفحص.';

  Map<String, Object?> toJson() => <String, Object?>{
    'checkVersion': sukoonTemplatesV30Version,
    'score': score,
    'readyToPublish': readyToPublish,
    'errors': errors,
    'warnings': warnings,
    'infos': infos,
    'summaryAr': summaryAr,
    'findings': findings.map((SukoonPublishFinding f) => f.toJson()).toList(),
  };
}

typedef _AddFindingV30 = void Function(
  String id,
  SukoonPublishSeverity sev,
  String titleAr,
  String detailAr,
  String fixAr, {
  String? file,
  int? line,
});

/// Pre-publish check v30: the v29 scan plus a third layer.
///
/// Inherited (v26 + v29): required files, Sukoon ref pinned to an
/// exact release, version consistency, placeholders, icon spec +
/// actual icon files, permission justification in code and in the
/// README, privacy strings + link, common and wider secret shapes
/// (Stripe live, Google API, JWT, Slack, committed `.env`,
/// keystore/service-account files), `.gitignore` hygiene, Arabic
/// copy, anti-slop code hints (letter-spacing near Arabic,
/// gradient text/fields, hype copy, glow shadows, emoji icons).
///
/// Added in v30:
///  * literal API keys (`apiKey = '...'` shapes) as errors;
///  * moving git refs (`main`/`master`/`HEAD`/`develop`) named
///    explicitly, and a `sukoon/template.json` ref that disagrees
///    with the expected release;
///  * template completeness: a pure-Dart domain file under
///    `lib/domain/`, its `test/domain_test.dart`, and at least
///    three screen files under `lib/screens/`;
///  * float-money hints (`double` price/total/amount fields —
///    money belongs in integer piasters);
///  * leftover placeholder markers and fake-metric copy
///    (percentage-improvement claims with no source).
///
/// Pure text analysis over the maps handed in. Regex shapes catch
/// common leaks; they cannot prove a tree is clean, and no score
/// here proves the app builds — that is the APK smoke chain.
class SukoonPrePublishCheckV30 {
  const SukoonPrePublishCheckV30({
    this.expectedSukoonRef = sukoonTemplatesV30GitRef,
    this.justifiedPermissions = const <String>{},
  });

  final String expectedSukoonRef;
  final Set<String> justifiedPermissions;

  static SukoonPrePublishReportV30 checkFiles(
    Map<String, String> files, {
    String expectedSukoonRef = sukoonTemplatesV30GitRef,
    Set<String> justifiedPermissions = const <String>{},
    Iterable<String> binaryPaths = const <String>[],
  }) => SukoonPrePublishCheckV30(
    expectedSukoonRef: expectedSukoonRef,
    justifiedPermissions: justifiedPermissions,
  ).run(files, binaryPaths: binaryPaths);

  static SukoonPrePublishReportV30 checkTemplate(
    SukoonTemplateProjectV30 project,
  ) => checkFiles(project.textFiles, binaryPaths: project.iconPngs.keys);

  SukoonPrePublishReportV30 run(
    Map<String, String> files, {
    Iterable<String> binaryPaths = const <String>[],
  }) {
    final SukoonPrePublishReportV29 base = SukoonPrePublishCheckV29.checkFiles(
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

    _checkApiKeyLiterals(files, add);
    _checkMovingRef(files, add);
    _checkTemplateCompleteness(files, add);
    _checkFloatMoneyAndPlaceholders(files, add);
    return SukoonPrePublishReportV30(baseReport: base, extraFindings: out);
  }

  void _checkApiKeyLiterals(Map<String, String> files, _AddFindingV30 add) {
    // Split literal so this file does not trip scanners looking
    // for the very shape listed here.
    final RegExp apiKey = RegExp(
      'api'
      r'[_-]?key\s*[:=]\s*['
      "'"
      r'"][^'
      "'"
      r'"]{8,}['
      "'"
      r'"]',
      caseSensitive: false,
    );
    for (final MapEntry<String, String> e in files.entries) {
      if (!e.key.endsWith('.dart')) continue;
      final List<String> lines = e.value.split('\n');
      for (int i = 0; i < lines.length; i++) {
        if (apiKey.hasMatch(lines[i])) {
          add(
            'secret-scan-v30',
            SukoonPublishSeverity.error,
            'مفتاح API مكتوب صراحة في الكود',
            'السطر ${i + 1} في ${e.key}: مفتاح مكتوب كقيمة '
                'ثابتة يعتبر مكشوفًا لأي حد معاه الحزمة.',
            'احذف المفتاح ودوّره، ومرّره وقت التشغيل بـ '
                '--dart-define أو من خزنة أسرار.',
            file: e.key,
            line: i + 1,
          );
        }
      }
    }
  }

  void _checkMovingRef(Map<String, String> files, _AddFindingV30 add) {
    final String pubspec = files['pubspec.yaml'] ?? '';
    final RegExpMatch? ref = RegExp(r'ref:\s*([^\s#]+)').firstMatch(pubspec);
    const Set<String> moving = <String>{'main', 'master', 'HEAD', 'develop'};
    if (ref != null && moving.contains(ref.group(1))) {
      add(
        'unpinned-ref-v30',
        SukoonPublishSeverity.error,
        'مرجع سكون فرع متحرك: ${ref.group(1)}',
        'البناء على فرع متحرك بيتغير من غير ما تغيّر سطر، '
            'فمش هتعرف تعيد إنتاج نفس الـAPK.',
        'ثبّت ref: $expectedSukoonRef في pubspec.yaml.',
        file: 'pubspec.yaml',
      );
    }
    final String templateJson = files['sukoon/template.json'] ?? '';
    if (templateJson.isNotEmpty &&
        !templateJson.contains('"sukoonGitRef": "$expectedSukoonRef"')) {
      add(
        'unpinned-ref-v30',
        SukoonPublishSeverity.warning,
        'مرجع القالب في template.json مش $expectedSukoonRef',
        'بيانات القالب بتقول إصدار غير اللي الفحص متوقعه؛ '
            'واحد منهم قديم.',
        'ولّد القالب من جديد أو حدّث sukoonGitRef ليتطابق مع '
            'pubspec.',
        file: 'sukoon/template.json',
      );
    }
  }

  void _checkTemplateCompleteness(
    Map<String, String> files,
    _AddFindingV30 add,
  ) {
    final bool hasDomain = files.keys.any(
      (String p) => p.startsWith('lib/domain/') && p.endsWith('_domain.dart'),
    );
    if (!hasDomain) {
      add(
        'template-complete-v30',
        SukoonPublishSeverity.warning,
        'مفيش ملف دومين نقي في lib/domain',
        'حسابات القالب (فلوس/تقدّم/أدوات) المفروض تعيش في '
            'ملف نقي قابل للاختبار، مش متناثرة في الشاشات.',
        'ضيف lib/domain/<name>_domain.dart وانقل الحسابات له.',
      );
    }
    if (hasDomain && !files.containsKey('test/domain_test.dart')) {
      add(
        'template-complete-v30',
        SukoonPublishSeverity.warning,
        'ملف الدومين من غير اختبار حسابات',
        'حسابات دقيقة من غير اختبار بترجع تتكسر بصمت.',
        'ضيف test/domain_test.dart بأرقام متوقعة صريحة.',
        file: 'test/domain_test.dart',
      );
    }
    final int screens = files.keys
        .where(
          (String p) => p.startsWith('lib/screens/') && p.endsWith('.dart'),
        )
        .length;
    if (screens < 3) {
      add(
        'template-complete-v30',
        SukoonPublishSeverity.warning,
        'شاشات القالب $screens بس، والمفروض ٣ على الأقل',
        'قالب بشاشة واحدة عيّنة مش مشروع؛ المبدّل السفلي '
            'محتاج شاشاته الثلاث.',
        'كمّل شاشات lib/screens لثلاث على الأقل.',
      );
    }
  }

  void _checkFloatMoneyAndPlaceholders(
    Map<String, String> files,
    _AddFindingV30 add,
  ) {
    final RegExp floatMoney = RegExp(
      r'\bdouble\s+\w*(price|total|amount|cost|balance)\w*',
      caseSensitive: false,
    );
    // Split literals: this file documents the hints it scans for.
    final RegExp placeholder = RegExp(
      'TO'
      'DO|FIX'
      'ME|lorem '
      'ipsum',
      caseSensitive: false,
    );
    final RegExp fakeMetric = RegExp(r'\b\d{2,3}%\s*(أسرع|أفضل|زيادة|توفير)');
    for (final MapEntry<String, String> e in files.entries) {
      final bool isDart = e.key.endsWith('.dart');
      if (!isDart && !e.key.endsWith('.md')) continue;
      final List<String> lines = e.value.split('\n');
      for (int i = 0; i < lines.length; i++) {
        final String line = lines[i];
        if (isDart && floatMoney.hasMatch(line)) {
          add(
            'money-float-v30',
            SukoonPublishSeverity.warning,
            'فلوس في كسر عائم (double)',
            'السطر ${i + 1} في ${e.key}: الكسور العائمة '
                'بتقرّب الإجماليات غلط بالقرش.',
            'خزّن الفلوس بالقرش في int واحسب بنسب صحيحة.',
            file: e.key,
            line: i + 1,
          );
        }
        if (placeholder.hasMatch(line)) {
          add(
            'anti-slop-placeholder-v30',
            SukoonPublishSeverity.warning,
            'علامة ناقصة متسابة في الملف',
            'السطر ${i + 1} في ${e.key}: علامة شغل ناقص '
                'وصلت لنسخة النشر.',
            'كمّل الشغل أو احذف العلامة قبل الإرسال.',
            file: e.key,
            line: i + 1,
          );
        }
        if (fakeMetric.hasMatch(line)) {
          add(
            'anti-slop-fake-metric-v30',
            SukoonPublishSeverity.warning,
            'رقم تحسين من غير مصدر',
            'السطر ${i + 1} في ${e.key}: نسبة تحسين معلنة '
                'من غير قياس وراها.',
            'احذف الرقم أو حط القياس ومصدره جنبه.',
            file: e.key,
            line: i + 1,
          );
        }
      }
    }
  }
}

// 5. APK smoke plan / result ---------------------------------------------------

/// One stage of the real proof chain for a generated template.
enum SukoonApkSmokeStageV30 {
  generate('التوليد'),
  flutterCreate('إنشاء مجلدات المنصة'),
  pubGet('جلب الاعتماديات'),
  analyze('التحليل'),
  test('الاختبارات'),
  buildApk('بناء APK');

  const SukoonApkSmokeStageV30(this.labelAr);
  final String labelAr;
}

/// Honest per-step outcome. `blocked` means the environment
/// stopped the step (for example Java/Gradle networking refused
/// in a sandbox) — it is recorded with its exact failure and is
/// never presented as a pass.
enum SukoonApkSmokeStatusV30 {
  passed('عدّت'),
  failed('وقعت'),
  blocked('اتحجبت'),
  notRun('لسه ما اشتغلتش');

  const SukoonApkSmokeStatusV30(this.labelAr);
  final String labelAr;
}

/// One recorded smoke step: stage, status, the exact command,
/// exit code when there is one, and a detail line (the failure
/// text for failed/blocked steps).
@immutable
class SukoonApkSmokeStepV30 {
  const SukoonApkSmokeStepV30({
    required this.stage,
    required this.status,
    required this.command,
    this.exitCode,
    this.detailAr = '',
  });

  final SukoonApkSmokeStageV30 stage;
  final SukoonApkSmokeStatusV30 status;
  final String command;
  final int? exitCode;
  final String detailAr;

  SukoonApkSmokeStepV30 copyWith({
    SukoonApkSmokeStatusV30? status,
    int? exitCode,
    String? detailAr,
  }) => SukoonApkSmokeStepV30(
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
class SukoonApkSmokePlanV30 {
  const SukoonApkSmokePlanV30({
    required this.templateId,
    required this.packageName,
    required this.steps,
  });

  factory SukoonApkSmokePlanV30.forProject(SukoonTemplateProjectV30 project) {
    final String pkg = project.spec.dartPackageName;
    final String org = project.spec.packageId.split('.').take(2).join('.');
    SukoonApkSmokeStepV30 step(SukoonApkSmokeStageV30 stage, String command) =>
        SukoonApkSmokeStepV30(
          stage: stage,
          status: SukoonApkSmokeStatusV30.notRun,
          command: command,
        );
    return SukoonApkSmokePlanV30(
      templateId: project.template.id,
      packageName: pkg,
      steps: List<SukoonApkSmokeStepV30>.unmodifiable(<SukoonApkSmokeStepV30>[
        step(
          SukoonApkSmokeStageV30.generate,
          'SukoonTemplatesV30.generate(${project.template.id}) '
          '→ ${project.zipFileName}',
        ),
        step(
          SukoonApkSmokeStageV30.flutterCreate,
          'flutter create --project-name $pkg --org $org '
          '--platforms=android .',
        ),
        step(SukoonApkSmokeStageV30.pubGet, 'flutter pub get'),
        step(SukoonApkSmokeStageV30.analyze, 'flutter analyze'),
        step(SukoonApkSmokeStageV30.test, 'flutter test'),
        step(SukoonApkSmokeStageV30.buildApk, 'flutter build apk --debug'),
      ]),
    );
  }

  final String templateId;
  final String packageName;
  final List<SukoonApkSmokeStepV30> steps;

  String get summaryAr =>
      'خطة دخان APK لقالب $templateId: ${steps.length} خطوات — '
      '${steps.map((SukoonApkSmokeStepV30 s) => s.stage.labelAr).join('، ')}. '
      'الخطة لوحدها مش إثبات؛ النتيجة المسجلة هي الإثبات.';
}

/// A recorded smoke run. [apkBuilt] is true only when the build
/// step itself passed — a blocked or failed build is reported
/// as exactly that, with its failure text.
@immutable
class SukoonApkSmokeResultV30 {
  SukoonApkSmokeResultV30({
    required this.templateId,
    required List<SukoonApkSmokeStepV30> steps,
  }) : steps = List<SukoonApkSmokeStepV30>.unmodifiable(steps);

  /// A plan that has not been run at all.
  factory SukoonApkSmokeResultV30.notRun(SukoonApkSmokePlanV30 plan) =>
      SukoonApkSmokeResultV30(templateId: plan.templateId, steps: plan.steps);

  final String templateId;
  final List<SukoonApkSmokeStepV30> steps;

  SukoonApkSmokeStepV30? stepOf(SukoonApkSmokeStageV30 stage) {
    for (final SukoonApkSmokeStepV30 s in steps) {
      if (s.stage == stage) return s;
    }
    return null;
  }

  int countOf(SukoonApkSmokeStatusV30 status) =>
      steps.where((SukoonApkSmokeStepV30 s) => s.status == status).length;

  /// True only when `flutter build apk` itself passed.
  bool get apkBuilt =>
      stepOf(SukoonApkSmokeStageV30.buildApk)?.status ==
      SukoonApkSmokeStatusV30.passed;

  bool get analyzePassed =>
      stepOf(SukoonApkSmokeStageV30.analyze)?.status ==
      SukoonApkSmokeStatusV30.passed;

  bool get testsPassed =>
      stepOf(SukoonApkSmokeStageV30.test)?.status ==
      SukoonApkSmokeStatusV30.passed;

  String get summaryAr {
    final SukoonApkSmokeStepV30? build = stepOf(
      SukoonApkSmokeStageV30.buildApk,
    );
    if (apkBuilt) {
      return 'دخان APK لقالب $templateId: البناء عدّى وAPK اتبنى فعلًا '
          '(${countOf(SukoonApkSmokeStatusV30.passed)} من '
          '${steps.length} خطوات عدّت).';
    }
    final String buildState = switch (build?.status) {
      SukoonApkSmokeStatusV30.blocked => 'بناء APK اتحجب: ${build!.detailAr}',
      SukoonApkSmokeStatusV30.failed => 'بناء APK وقع: ${build!.detailAr}',
      _ => 'بناء APK لسه ما اشتغلش',
    };
    return 'دخان APK لقالب $templateId: مفيش APK مبني. $buildState '
        '(${countOf(SukoonApkSmokeStatusV30.passed)} عدّت، '
        '${countOf(SukoonApkSmokeStatusV30.failed)} وقعت، '
        '${countOf(SukoonApkSmokeStatusV30.blocked)} اتحجبت، '
        '${countOf(SukoonApkSmokeStatusV30.notRun)} لسه).';
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'templateId': templateId,
    'apkBuilt': apkBuilt,
    'summaryAr': summaryAr,
    'steps': steps.map((SukoonApkSmokeStepV30 s) => s.toJson()).toList(),
  };
}

// 6. Ledger card -----------------------------------------------------------------

/// Template ledger: the three v30 templates with file counts,
/// ZIP sizes and pre-publish scores. Solid surface, ledger rows,
/// gold seed micro only. Projects are generated by the caller.
class SukoonTemplatesCardV30 extends StatelessWidget {
  const SukoonTemplatesCardV30({
    super.key,
    required this.projects,
    this.onTemplateTap,
  });

  final List<SukoonTemplateProjectV30> projects;
  final ValueChanged<SukoonAppTemplateV30>? onTemplateTap;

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
                    'قوالب تطبيقات كاملة — v30',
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
              'متجر وتعليم ووكيل: كل قالب مشروع Flutter كامل '
              'مثبّت على $sukoonTemplatesV30GitRef، دومين بحسابات '
              'صحيحة واختبارات، أيقونات PNG، وZIP مضغوط DEFLATE.',
              style: _body(13, FontWeight.w600, _muted),
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < projects.length; i++) ...<Widget>[
              if (i > 0) const Divider(height: 1, color: _hairline),
              _TemplateRowV30(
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

class _TemplateRowV30 extends StatelessWidget {
  const _TemplateRowV30({required this.project, this.onTap});

  final SukoonTemplateProjectV30 project;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SukoonPrePublishReportV30 report = project.prePublish();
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
