// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v29 (part C) — full app templates + pre-publish check v29.
///
/// Two complete, runnable Flutter project templates generated from a
/// recipe, not sketches:
///
///  * [SukoonAppTemplateV29.music] — «سكون ميوزك»: the real
///    `SukoonGlassMusicKit` as the home screen, a library ledger
///    screen and a settings screen, media-session manifest snippets.
///  * [SukoonAppTemplateV29.wallet] — «سكون محفظة»: the real
///    `SukoonGlassBankingKit` as the home screen, a cards/transactions
///    ledger screen and a security settings screen.
///
/// Each template is a full file set: `pubspec.yaml` pinning Sukoon to
/// `v29.0.0`, `lib/main.dart` booting through the `SukoonApp`
/// one-liner, `lib/screens/*.dart`, an Arabic README, Android/iOS
/// manifest snippets, real PNG icons, a widget test, and the whole
/// set packed as actual ZIP bytes by the v28 deflate packager
/// ([SukoonDeflateZipWriter]). Generation is deterministic: same
/// template, same files, same ZIP bytes.
///
/// [SukoonPrePublishCheckV29] extends the v26 pre-publish check
/// (secrets, pinned ref, icons, permission justification, privacy
/// strings) with wider secret shapes, actual icon-file presence,
/// documented permission justification in the README, a privacy
/// policy link check, and anti-slop code hints (letter-spacing near
/// Arabic, gradient text, hype copy, glow shadows, emoji-as-icon,
/// gradient fields). Pure Dart text analysis: score 0–100 plus
/// Arabic findings with fixes. It proves nothing about runtime
/// behaviour or store approval — `flutter analyze`, `flutter test`
/// and a device run are still the proof.
///
/// Design: calm solid surfaces, glass functional only (the kits),
/// one sage accent + gold seed, Arabic line-height 1.8, no
/// letter-spacing on Arabic, no glow, no hype copy.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart' show Divider;
import 'package:flutter/widgets.dart';

import '../v25/sukoon_bundle_studio_v25.dart';
import '../v26/sukoon_project_gen_v26.dart';
import '../v27/sukoon_project_zip_v27.dart';
import '../v28/sukoon_project_deflate_v28.dart';

/// Version stamp for v29 template artifacts.
const String sukoonProjectTemplatesV29Version = '29.0.0';

/// The exact Sukoon git ref generated pubspecs pin.
const String sukoonProjectTemplatesV29GitRef = 'v29.0.0';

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

/// A full app template: identity, recipe, and the real Sukoon kit
/// its generated home screen mounts. Every widget named here exists
/// in the library with a const, no-required-argument constructor
/// (verified against lib/ when this file was written), so the
/// generated code compiles as written once Sukoon v29.0.0 resolves.
enum SukoonAppTemplateV29 {
  music(
    id: 'music',
    labelAr: 'تطبيق موسيقى',
    appNameAr: 'سكون ميوزك',
    appNameEn: 'Sukoon Music',
    packageId: 'com.sukoon.music',
    kitWidgetName: 'SukoonGlassMusicKit',
    kit: SukoonProjectKit.music,
    descriptionAr:
        'مشغّل موسيقى هادئ بالعربي: مكتبة دفترية، تشغيل في الخلفية، '
        'وإشعارات جزيرة من غير إزعاج.',
    mediaSession: true,
    homeLabelAr: 'التشغيل',
    ledgerLabelAr: 'المكتبة',
    settingsLabelAr: 'الإعدادات',
  ),
  wallet(
    id: 'wallet',
    labelAr: 'تطبيق محفظة',
    appNameAr: 'سكون محفظة',
    appNameEn: 'Sukoon Wallet',
    packageId: 'com.sukoon.wallet',
    kitWidgetName: 'SukoonGlassBankingKit',
    kit: SukoonProjectKit.banking,
    descriptionAr:
        'محفظة هادية بالعربي: رصيد واضح، حركات دفترية بأرقام محددة، '
        'وإعدادات أمان من غير زحمة.',
    mediaSession: false,
    homeLabelAr: 'المحفظة',
    ledgerLabelAr: 'الحركات',
    settingsLabelAr: 'الأمان',
  );

  const SukoonAppTemplateV29({
    required this.id,
    required this.labelAr,
    required this.appNameAr,
    required this.appNameEn,
    required this.packageId,
    required this.kitWidgetName,
    required this.kit,
    required this.descriptionAr,
    required this.mediaSession,
    required this.homeLabelAr,
    required this.ledgerLabelAr,
    required this.settingsLabelAr,
  });

  /// Stable id used in `sukoon/template.json`.
  final String id;
  final String labelAr;
  final String appNameAr;
  final String appNameEn;
  final String packageId;

  /// Exported Sukoon kit widget the generated home screen mounts.
  final String kitWidgetName;

  /// The v26 recipe kit this template selects.
  final SukoonProjectKit kit;
  final String descriptionAr;

  /// Music declares a media session; the wallet does not.
  final bool mediaSession;

  /// Bottom-switcher labels of the three generated screens.
  final String homeLabelAr;
  final String ledgerLabelAr;
  final String settingsLabelAr;

  /// Screen files the generated project ships, in switcher order.
  List<String> get screenFiles => const <String>[
    'lib/screens/home_screen.dart',
    'lib/screens/ledger_screen.dart',
    'lib/screens/settings_screen.dart',
  ];

  /// The v26 recipe this template is generated from. Callers may
  /// pass their own spec to the generator to rename the app; the
  /// template still owns the screens and kit.
  SukoonProjectRecipeSpec get recipe => SukoonProjectRecipeSpec(
    appNameAr: appNameAr,
    appNameEn: appNameEn,
    packageId: packageId,
    kits: <SukoonProjectKit>[kit],
    descriptionAr: descriptionAr,
    island: true,
    notifications: true,
    mediaSession: mediaSession,
  );

  static SukoonAppTemplateV29? byId(String id) {
    for (final SukoonAppTemplateV29 t in values) {
      if (t.id == id) return t;
    }
    return null;
  }
}

// 2. Generated template project ------------------------------------------------

/// One generated template: text files, real PNG icons, and the
/// deflate ZIP of the whole set under a root folder.
@immutable
class SukoonTemplateProjectV29 {
  SukoonTemplateProjectV29({
    required this.template,
    required this.spec,
    required Map<String, String> textFiles,
    required Map<String, Uint8List> iconPngs,
    required this.zipResult,
  }) : textFiles = Map<String, String>.unmodifiable(textFiles),
       iconPngs = Map<String, Uint8List>.unmodifiable(iconPngs);

  final SukoonAppTemplateV29 template;
  final SukoonProjectRecipeSpec spec;

  /// Path → text, in apply order (pubspec → code → screens →
  /// platform snippets → spec → docs).
  final Map<String, String> textFiles;

  /// Path → PNG bytes (Android mipmaps + 512 store icon).
  final Map<String, Uint8List> iconPngs;

  /// The whole project packed by the v28 deflate ZIP writer.
  final SukoonDeflateZipResult zipResult;

  Uint8List get zipBytes => zipResult.zipBytes;
  String get zipFileName => '${spec.dartPackageName}-sukoon-v29.zip';
  int get fileCount => textFiles.length + iconPngs.length;

  int get totalTextBytes => textFiles.values.fold<int>(
    0,
    (int sum, String t) => sum + utf8.encode(t).length,
  );

  String get summaryAr =>
      'قالب ${template.labelAr} «${spec.appNameAr}»: $fileCount ملف '
      '(${textFiles.length} نصي و${iconPngs.length} أيقونة PNG)، '
      'الشاشة الرئيسية ${template.kitWidgetName}، وسكون مثبّتة على '
      '$sukoonProjectTemplatesV29GitRef. ${zipResult.summaryAr}.';

  /// Runs the v29 pre-publish check over this exact file set
  /// (text + icon paths), so the score describes what ships.
  SukoonPrePublishReportV29 prePublish() =>
      SukoonPrePublishCheckV29.checkTemplate(this);
}

/// Generates [SukoonTemplateProjectV29]s. Deterministic and
/// side-effect free: writing files, `flutter create` for platform
/// folders, and compiling are the caller's steps (the generated
/// README spells them out in Arabic).
class SukoonProjectTemplatesV29 {
  const SukoonProjectTemplatesV29._();

  static SukoonTemplateProjectV29 generateMusic({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV29.music, spec: spec);

  static SukoonTemplateProjectV29 generateWallet({
    SukoonProjectRecipeSpec? spec,
  }) => generate(SukoonAppTemplateV29.wallet, spec: spec);

  static List<SukoonTemplateProjectV29> generateAll() =>
      <SukoonTemplateProjectV29>[
        for (final SukoonAppTemplateV29 t in SukoonAppTemplateV29.values)
          generate(t),
      ];

  static SukoonTemplateProjectV29 generate(
    SukoonAppTemplateV29 template, {
    SukoonProjectRecipeSpec? spec,
  }) {
    final SukoonProjectRecipeSpec effective = spec ?? template.recipe;
    effective.validate();

    // Base file set from the v26 generator (pubspec, analysis
    // options, gitignore, manifest snippets, icon spec, recipe),
    // re-pinned from v26.0.0 to v29.0.0 exactly like v27 re-pinned
    // to its own ref. main.dart, the widget test and the README are
    // then replaced with template-specific versions below.
    final SukoonGeneratedProject base =
        SukoonFlutterProjectGenerator.generateFrom(effective);
    final Map<String, String> files = <String, String>{
      for (final MapEntry<String, String> e in base.files.entries)
        e.key: e.value
            .replaceAll('v26.0.0', sukoonProjectTemplatesV29GitRef)
            .replaceAll('26.0.0', sukoonProjectTemplatesV29Version),
    };
    files['lib/main.dart'] = _mainDart(template, effective);
    files['lib/screens/home_screen.dart'] = _homeScreen(template, effective);
    files['lib/screens/ledger_screen.dart'] = _ledgerScreen(
      template,
      effective,
    );
    files['lib/screens/settings_screen.dart'] = _settingsScreen(
      template,
      effective,
    );
    files['test/widget_test.dart'] = _widgetTest(template, effective);
    files['README.md'] = _readmeAr(template, effective);
    files['sukoon/template.json'] =
        '${const JsonEncoder.withIndent('  ').convert(<String, Object?>{'template': template.id, 'labelAr': template.labelAr, 'sukoonVersion': sukoonProjectTemplatesV29Version, 'sukoonGitRef': sukoonProjectTemplatesV29GitRef, 'kitWidget': template.kitWidgetName, 'screens': template.screenFiles, 'appNameAr': effective.appNameAr, 'packageId': effective.packageId})}\n';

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
    return SukoonTemplateProjectV29(
      template: template,
      spec: effective,
      textFiles: files,
      iconPngs: icons,
      zipResult: zip,
    );
  }

  /// Fills `__TOKEN__` placeholders in a generated-source template.
  /// Tokens (not Dart interpolation) keep the raw templates readable
  /// and the output deterministic.
  static String _fill(
    String source,
    SukoonAppTemplateV29 template,
    SukoonProjectRecipeSpec spec,
  ) => source
      .replaceAll('__APP_AR__', spec.appNameAr)
      .replaceAll('__APP_EN__', spec.appNameEn)
      .replaceAll('__TYPE__', spec.typePrefix)
      .replaceAll('__PACKAGE__', spec.dartPackageName)
      .replaceAll('__PACKAGE_ID__', spec.packageId)
      .replaceAll('__KIT__', template.kitWidgetName)
      .replaceAll('__HOME_LABEL__', template.homeLabelAr)
      .replaceAll('__LEDGER_LABEL__', template.ledgerLabelAr)
      .replaceAll('__SETTINGS_LABEL__', template.settingsLabelAr)
      .replaceAll('__DESCRIPTION_AR__', spec.descriptionAr);

  static String _mainDart(
    SukoonAppTemplateV29 template,
    SukoonProjectRecipeSpec spec,
  ) => _fill(_mainTemplate, template, spec);

  static String _homeScreen(
    SukoonAppTemplateV29 template,
    SukoonProjectRecipeSpec spec,
  ) => _fill(
    template == SukoonAppTemplateV29.music
        ? _musicHomeTemplate
        : _walletHomeTemplate,
    template,
    spec,
  );

  static String _ledgerScreen(
    SukoonAppTemplateV29 template,
    SukoonProjectRecipeSpec spec,
  ) => _fill(
    template == SukoonAppTemplateV29.music
        ? _musicLedgerTemplate
        : _walletLedgerTemplate,
    template,
    spec,
  );

  static String _settingsScreen(
    SukoonAppTemplateV29 template,
    SukoonProjectRecipeSpec spec,
  ) => _fill(
    template == SukoonAppTemplateV29.music
        ? _musicSettingsTemplate
        : _walletSettingsTemplate,
    template,
    spec,
  );

  static String _widgetTest(
    SukoonAppTemplateV29 template,
    SukoonProjectRecipeSpec spec,
  ) => _fill(_widgetTestTemplate, template, spec);

  static String _readmeAr(
    SukoonAppTemplateV29 template,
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
// Raw templates with __TOKEN__ placeholders (see _fill). The code
// below is what the generated project ships: SukoonApp one-liner,
// the real kit on the home screen, ledger screens built from
// SukoonEditorialHeader + SukoonSpecimenRow. No letter-spacing on
// Arabic, no gradient text, no emoji icons, no hype copy — the
// pre-publish check scans for exactly those and must pass clean.

const String _mainTemplate = r'''
// __APP_AR__ — تطبيق مولّد من قالب سكون UI v29.0.0.
// عدّل بحرية: ده كودك من أول سطر، والقالب مش هيكتب فوقه.
import 'package:sukoon_ui/sukoon_ui.dart';

import 'screens/home_screen.dart';
import 'screens/ledger_screen.dart';
import 'screens/settings_screen.dart';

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
/// الرئيسية هي كيت سكون الجاهزة، والباقي شاشات دفترية من كودك.
class _ShellPage extends StatefulWidget {
  const _ShellPage();

  @override
  State<_ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<_ShellPage> {
  int _index = 0;

  static const List<String> _labels = <String>[
    '__HOME_LABEL__',
    '__LEDGER_LABEL__',
    '__SETTINGS_LABEL__',
  ];

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const <Widget>[
          HomeScreen(),
          LedgerScreen(),
          SettingsScreen(),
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

const String _musicHomeTemplate = r'''
// الشاشة الرئيسية: كيت الموسيقى الزجاجية من سكون كما هي.
// اربط onPlayPause وonSeek بمشغّل الصوت الحقيقي بتاعك.
import 'package:sukoon_ui/sukoon_ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SukoonGlassMusicKit();
  }
}
''';

const String _walletHomeTemplate = r'''
// الشاشة الرئيسية: كيت المحفظة الزجاجية من سكون كما هي.
// اربط onActionTap وonTransactionTap ببيانات حسابك الحقيقية.
import 'package:sukoon_ui/sukoon_ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SukoonGlassBankingKit();
  }
}
''';

const String _musicLedgerTemplate = r'''
// مكتبة الموسيقى: دفتر هادئ — عنوان تحريري وسطور بأرقام محددة،
// مش شبكة كروت متطابقة. بدّل البيانات دي بمكتبتك الحقيقية.
import 'package:sukoon_ui/sukoon_ui.dart';

class LedgerScreen extends StatelessWidget {
  const LedgerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: const <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · المكتبة',
              title: '٤٢ أغنية محفوظة، آخرها من يومين',
              lede: 'القوائم مرتبة بتاريخ الإضافة، والتنزيلات '
                  '١٨ أغنية (٩٦ ميجا) جاهزة من غير نت.',
              numeral: '42',
            ),
            SizedBox(height: 24),
            SukoonSpecimenRow(
              index: '٠١',
              label: 'سهرة الخميس',
              value: '١٤ أغنية',
              note: 'آخر تشغيل: امبارح ١١ بالليل',
            ),
            SukoonSpecimenRow(
              index: '٠٢',
              label: 'طريق الشغل',
              value: '٩ أغاني',
              note: 'منزّلة بالكامل — ٤١ ميجا',
            ),
            SukoonSpecimenRow(
              index: '٠٣',
              label: 'هدوء قبل النوم',
              value: '٧ أغاني',
              note: 'مؤقّت الإيقاف: ٣٠ دقيقة',
            ),
            SukoonSpecimenRow(
              index: '٠٤',
              label: 'أعجبني',
              value: '١٢ أغنية',
              note: 'آخر إضافة: من يومين',
              showHairline: false,
            ),
          ],
        ),
      ),
    );
  }
}
''';

const String _walletLedgerTemplate = r'''
// حركات المحفظة: دفتر هادئ — عنوان تحريري وسطور بأرقام محددة،
// مش شبكة كروت متطابقة. بدّل البيانات دي بحركات حسابك الحقيقية.
import 'package:sukoon_ui/sukoon_ui.dart';

class LedgerScreen extends StatelessWidget {
  const LedgerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: const <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الحركات',
              title: '٤٨٬٢٥٠ جنيه، منها ٩٬٠٠٠ للإيجار الخميس',
              lede: 'آخر حركة من ساعتين، والرصيد بعدها ثابت '
                  'لحد ما يتحول المرتب يوم ٢٨.',
              numeral: '01',
            ),
            SizedBox(height: 24),
            SukoonSpecimenRow(
              index: '٠١',
              label: 'تحويل وارد — أحمد',
              value: '+٢٬٥٠٠ ج.م',
              note: 'النهارده ١٠:١٥ صباحًا',
            ),
            SukoonSpecimenRow(
              index: '٠٢',
              label: 'فاتورة الكهرباء',
              value: '−٨٤٠ ج.م',
              note: 'امبارح — خصم تلقائي',
            ),
            SukoonSpecimenRow(
              index: '٠٣',
              label: 'اشتراك النت',
              value: '−٤٥٠ ج.م',
              note: 'من ٣ أيام — يتجدد يوم ١٢',
            ),
            SukoonSpecimenRow(
              index: '٠٤',
              label: 'تحويل صادر — سارة',
              value: '−١٬٢٠٠ ج.م',
              note: 'من ٤ أيام — من غير رسوم',
              showHairline: false,
            ),
          ],
        ),
      ),
    );
  }
}
''';

const String _musicSettingsTemplate = r'''
// إعدادات الموسيقى: سطور دفترية، كل سطر قيمة محددة.
// اربط كل سطر بإعداد حقيقي محفوظ عندك.
import 'package:sukoon_ui/sukoon_ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: const <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الإعدادات',
              title: 'جودة عالية، وتنزيل على الواي فاي بس',
              lede: 'الإشعارات مقفولة وقت التشغيل، ومؤقّت النوم '
                  'بيوقف بعد ٣٠ دقيقة سكوت.',
              numeral: '03',
            ),
            SizedBox(height: 24),
            SukoonSpecimenRow(
              index: '٠١',
              label: 'جودة الصوت',
              value: 'عالية — ٣٢٠ كيلوبت',
            ),
            SukoonSpecimenRow(
              index: '٠٢',
              label: 'التنزيل التلقائي',
              value: 'واي فاي فقط',
              note: 'التنزيلات الحالية: ٩٦ ميجا',
            ),
            SukoonSpecimenRow(
              index: '٠٣',
              label: 'إشعارات الجزيرة',
              value: 'مفعّلة',
              note: 'بتظهر فوق التطبيق وبتختفي لوحدها',
            ),
            SukoonSpecimenRow(
              index: '٠٤',
              label: 'مؤقّت النوم',
              value: '٣٠ دقيقة',
              showHairline: false,
            ),
          ],
        ),
      ),
    );
  }
}
''';

const String _walletSettingsTemplate = r'''
// إعدادات الأمان: سطور دفترية، كل سطر قيمة محددة.
// اربط كل سطر بإعداد حقيقي محفوظ عندك، والأسرار بره الكود.
import 'package:sukoon_ui/sukoon_ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: const <Widget>[
            SukoonEditorialHeader(
              eyebrow: '__APP_AR__ · الأمان',
              title: 'بصمة للدخول، وحد يومي ٢٠٬٠٠٠ جنيه',
              lede: 'أي تحويل فوق ٥٬٠٠٠ جنيه بيطلب تأكيد تاني، '
                  'والجلسة بتقفل بعد ٥ دقائق سكوت.',
              numeral: '03',
            ),
            SizedBox(height: 24),
            SukoonSpecimenRow(
              index: '٠١',
              label: 'الدخول بالبصمة',
              value: 'مفعّل',
            ),
            SukoonSpecimenRow(
              index: '٠٢',
              label: 'الحد اليومي للتحويل',
              value: '٢٠٬٠٠٠ ج.م',
              note: 'اتستخدم منه النهارده ١٬٢٠٠ ج.م',
            ),
            SukoonSpecimenRow(
              index: '٠٣',
              label: 'تنبيهات الحركات',
              value: 'مفعّلة',
              note: 'إشعار جزيرة هادي لكل حركة فوق ١٠٠ ج.م',
            ),
            SukoonSpecimenRow(
              index: '٠٤',
              label: 'قفل الجلسة التلقائي',
              value: '٥ دقائق',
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
    expect(find.text('__HOME_LABEL__'), findsWidgets);
    expect(find.text('__LEDGER_LABEL__'), findsWidgets);
  });
}
''';

const String _readmeTemplate = r'''
# __APP_AR__ (__APP_EN__)

__DESCRIPTION_AR__

مشروع Flutter مولّد من قالب سكون UI v29.0.0: الشاشة الرئيسية
هي كيت `__KIT__` الجاهزة من سكون، ومعاها شاشة دفترية وشاشة
إعدادات من كود عادي تقدر تعدّله. الحزمة `__PACKAGE_ID__`،
وسكون مثبّتة على إصدار `v29.0.0` من الريبو الرسمي.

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

## الشاشات

- `lib/main.dart` — جذر التطبيق بسطر `SukoonApp` والمبدّل السفلي.
- `lib/screens/home_screen.dart` — كيت `__KIT__` كما هي؛
  اربط ردودها (تشغيل، إجراءات، حركات) ببياناتك الحقيقية.
- `lib/screens/ledger_screen.dart` — شاشة دفترية بأرقام محددة،
  بدّل بياناتها ببياناتك.
- `lib/screens/settings_screen.dart` — إعدادات دفترية،
  اربط كل سطر بإعداد محفوظ.

## الأذونات وليه

__PERMISSIONS__

كل إذن فوق مربوط بميزة مفعّلة في القالب (`sukoon/template.json`
و`sukoon/recipe.json`). لو قفلت ميزة، شيل إذنها من المانيفست —
المتاجر بتراجع الأذونات الزايدة وبتطلب تبريرها.

## الخصوصية

- سياسة الخصوصية: انشر صفحة سياسة خصوصية وحط رابطها هنا وفي
  بيانات المتجر وشاشة «عن التطبيق» قبل الإرسال للمراجعة.
- أي إذن حساس (كاميرا، ميكروفون، موقع) لازم يقابله نص توضيحي
  للمستخدم في iOS وشرح داخل التطبيق قبل طلب الإذن في أندرويد.
- الأسرار (مفاتيح، كلمات سر، ملفات توقيع) عمرها ما تدخل الريبو؛
  `.gitignore` المولّد بيحجب الأنواع الشائعة، وفحص ما قبل النشر
  في سكون v29 بيدوّر على أشكالها الشائعة.

## قبل النشر

شغّل فحص ما قبل النشر v29 على ملفات المشروع: أسرار، أيقونات،
تثبيت مرجع سكون، تبرير الأذونات، نصوص الخصوصية، وتلميحات
ضد السلوب في الكود — وبيديك درجة من ١٠٠ وملاحظات عربية
بإصلاحات محددة. الفحص نصي؛ البناء والتجربة على جهاز لسه
شرط قبل الإرسال.

## ملحوظات صادقة

- القالب مولّد كنصوص وأيقونات؛ محدش كمّله أو جرّبه على جهاز
  نيابة عنك. `flutter analyze` و`flutter test` و`flutter run`
  هم إثباتك الأول.
- سكون UI لسه مش على pub.dev؛ الاعتمادية من GitHub بـ ref
  مثبّت `v29.0.0`، فالبناء قابل للتكرار طالما الريبو متاح.
- خدمات النظام (إشعارات فعلية، جلسة وسائط) محتاجة إعداد
  المنصة وحساباتك؛ المقتطفات دي هي نقطة البداية بس.
''';

// 4. Pre-publish check v29 -----------------------------------------------------

/// The verdict of [SukoonPrePublishCheckV29]: the v26 report plus
/// the v29 findings, scored together (100 − 15/error − 5/warning
/// − 1/info, clamped — same arithmetic as v26 so scores compare).
@immutable
class SukoonPrePublishReportV29 {
  SukoonPrePublishReportV29({
    required this.baseReport,
    required List<SukoonPublishFinding> extraFindings,
  }) : extraFindings = List<SukoonPublishFinding>.unmodifiable(extraFindings);

  /// What the v26 check found on the same files.
  final SukoonPrePublishReport baseReport;

  /// Findings only the v29 layer adds.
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
      ? 'جاهز للنشر من ناحية فحص v29 النصي: الدرجة $score/100، '
            'من غير أخطاء مانعة، و$warnings تنبيه و$infos ملحوظة. '
            'لسه لازم بناء وتجربة حقيقية على جهاز قبل الإرسال.'
      : 'مش جاهز للنشر: الدرجة $score/100، وفيه $errors خطأ مانع '
            'و$warnings تنبيه. صلّح الأخطاء الأول وبعدين أعد الفحص.';

  Map<String, Object?> toJson() => <String, Object?>{
    'checkVersion': sukoonProjectTemplatesV29Version,
    'score': score,
    'readyToPublish': readyToPublish,
    'errors': errors,
    'warnings': warnings,
    'infos': infos,
    'summaryAr': summaryAr,
    'findings': findings.map((SukoonPublishFinding f) => f.toJson()).toList(),
  };
}

typedef _AddFindingV29 = void Function(
  String id,
  SukoonPublishSeverity sev,
  String titleAr,
  String detailAr,
  String fixAr, {
  String? file,
  int? line,
});

/// Pre-publish check v29: the v26 scan plus a second layer.
///
/// Inherited from v26 (via [SukoonPrePublishCheck]): required files,
/// Sukoon ref pinned to an exact release, version consistency,
/// placeholder leftovers, icon-size spec coverage, manifest
/// permissions against the justification table, privacy strings,
/// common secret shapes, `.gitignore` hygiene, Arabic copy.
///
/// Added in v29:
///  * wider secret shapes (Stripe live keys, Google API keys, JWTs,
///    Slack tokens, a committed `.env` with values, keystore /
///    service-account files inside the project map);
///  * actual icon files: when binary paths are known, the five
///    Android mipmaps and the 512 store icon must be present, not
///    just declared in the spec;
///  * permission justification documented in the README (each
///    declared permission named there), not only known to the check;
///  * a privacy-policy link in the README (info until published);
///  * anti-slop code hints: letter-spacing near Arabic, gradient
///    text, hype copy, large-blur glow shadows, emoji used as UI
///    icons, and gradient fields in screen code.
///
/// Pure text analysis over the maps handed in. Regex shapes catch
/// common leaks; they cannot prove a tree is clean.
class SukoonPrePublishCheckV29 {
  const SukoonPrePublishCheckV29({
    this.expectedSukoonRef = sukoonProjectTemplatesV29GitRef,
    this.justifiedPermissions = const <String>{},
  });

  final String expectedSukoonRef;
  final Set<String> justifiedPermissions;

  static SukoonPrePublishReportV29 checkFiles(
    Map<String, String> files, {
    String expectedSukoonRef = sukoonProjectTemplatesV29GitRef,
    Set<String> justifiedPermissions = const <String>{},
    Iterable<String> binaryPaths = const <String>[],
  }) => SukoonPrePublishCheckV29(
    expectedSukoonRef: expectedSukoonRef,
    justifiedPermissions: justifiedPermissions,
  ).run(files, binaryPaths: binaryPaths);

  static SukoonPrePublishReportV29 checkTemplate(
    SukoonTemplateProjectV29 project,
  ) => checkFiles(project.textFiles, binaryPaths: project.iconPngs.keys);

  SukoonPrePublishReportV29 run(
    Map<String, String> files, {
    Iterable<String> binaryPaths = const <String>[],
  }) {
    final SukoonPrePublishReport base = SukoonPrePublishCheck(
      expectedSukoonRef: expectedSukoonRef,
      justifiedPermissions: justifiedPermissions,
    ).run(files);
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

    _checkMoreSecrets(files, binaryPaths, add);
    _checkIconFiles(binaryPaths, add);
    _checkPermissionDocs(files, add);
    _checkPrivacyLink(files, add);
    _checkAntiSlopCode(files, add);
    return SukoonPrePublishReportV29(baseReport: base, extraFindings: out);
  }

  void _checkMoreSecrets(
    Map<String, String> files,
    Iterable<String> binaryPaths,
    _AddFindingV29 add,
  ) {
    final List<(RegExp, String)> patterns = <(RegExp, String)>[
      (RegExp(r'\b[sr]k_live_[A-Za-z0-9]{16,}'), 'مفتاح دفع حي (live)'),
      (RegExp(r'\bAIza[A-Za-z0-9_-]{30,}'), 'مفتاح Google API'),
      (
        RegExp(r'\beyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.'),
        'توكن JWT مكتوب في الكود',
      ),
      (RegExp(r'\bxox[baprs]-[A-Za-z0-9-]{10,}'), 'توكن Slack'),
      (
        RegExp(
          r'''(secret|token)\s*[:=]\s*['"][^'"]{12,}['"]''',
          caseSensitive: false,
        ),
        'قيمة سر/توكن مكتوبة في الكود',
      ),
    ];
    for (final MapEntry<String, String> e in files.entries) {
      final List<String> lines = e.value.split('\n');
      for (int i = 0; i < lines.length; i++) {
        for (final (RegExp pattern, String what) in patterns) {
          if (pattern.hasMatch(lines[i])) {
            add(
              'secret-scan-v29',
              SukoonPublishSeverity.error,
              'سر محتمل مكشوف: $what',
              'السطر ${i + 1} في ${e.key} شكله $what. أي سر '
                  'دخل ملف قابل للنشر يعتبر مكشوف خلاص.',
              'احذف السر، ودوّره عند مقدّم الخدمة، وحمّله وقت '
                  'التشغيل من مكان آمن بره الريبو.',
              file: e.key,
              line: i + 1,
            );
          }
        }
      }
      // A committed .env with real values (not the .example stub).
      final String name = e.key.split('/').last;
      if (name == '.env' &&
          RegExp(r'^[A-Z_]+=.+', multiLine: true).hasMatch(e.value)) {
        add(
          'secret-scan-v29',
          SukoonPublishSeverity.error,
          'ملف .env بقيم حقيقية جوه المشروع',
          '${e.key} فيه قيم معلنة؛ ده مكانه بره الريبو تمامًا.',
          'احذف الملف من المشروع، ودوّر القيم اللي كانت فيه، '
              'وخلي .env.example بس من غير قيم.',
          file: e.key,
        );
      }
    }
    for (final String path in <String>[...files.keys, ...binaryPaths]) {
      final String name = path.split('/').last.toLowerCase();
      if (name.endsWith('.jks') ||
          name.endsWith('.keystore') ||
          name == 'google-services.json' ||
          name == 'googleservice-info.plist' ||
          name.contains('service-account')) {
        add(
          'secret-scan-v29',
          SukoonPublishSeverity.error,
          'ملف حساس جوه المشروع: $path',
          'ملفات التوقيع وإعدادات الخدمات ما بتتسلمش مع المشروع.',
          'شيل الملف من الحزمة، وخلّيه عندك محليًا أو في خزنة '
              'أسرار، واتأكد إنه محجوب في .gitignore.',
          file: path,
        );
      }
    }
  }

  void _checkIconFiles(Iterable<String> binaryPaths, _AddFindingV29 add) {
    final List<String> paths = binaryPaths.toList();
    if (paths.isEmpty) {
      add(
        'icon-files-v29',
        SukoonPublishSeverity.info,
        'أيقونات PNG مش في الخريطة المفحوصة',
        'الفحص شاف مواصفة الأيقونة بس؛ ملفات PNG نفسها مش '
            'ممررة، فمش متأكد إنها موجودة فعلًا.',
        'مرّر مسارات الملفات الثنائية للفحص أو اتأكد يدويًا من '
            'مجلدات mipmap وأيقونة المتجر ٥١٢.',
      );
      return;
    }
    const List<String> required = <String>[
      'mipmap-mdpi',
      'mipmap-hdpi',
      'mipmap-xhdpi',
      'mipmap-xxhdpi',
      'mipmap-xxxhdpi',
    ];
    final List<String> missing = required
        .where((String m) => !paths.any((String p) => p.contains(m)))
        .toList();
    if (missing.isNotEmpty) {
      add(
        'icon-files-v29',
        SukoonPublishSeverity.error,
        'ملفات أيقونة أندرويد ناقصة: ${missing.join('، ')}',
        'المواصفة معلنة لكن ملفات PNG نفسها مش موجودة في الحزمة.',
        'ولّد الأيقونات من قالب سكون v29 أو انسخ مجلدات '
            'mipmap الناقصة قبل البناء.',
      );
    }
    if (!paths.any((String p) => p.contains('512'))) {
      add(
        'icon-files-v29',
        SukoonPublishSeverity.warning,
        'أيقونة المتجر ٥١٢ مش موجودة',
        'متجر Play بيطلب أيقونة 512×512 منفصلة عن أيقونة التطبيق.',
        'ضيف store/icon-512.png (القالب بيولّدها جاهزة).',
      );
    }
  }

  void _checkPermissionDocs(Map<String, String> files, _AddFindingV29 add) {
    final String readme = files['README.md'] ?? '';
    final Set<String> permissions = <String>{};
    for (final MapEntry<String, String> e in files.entries) {
      if (!e.key.contains('AndroidManifest')) continue;
      for (final RegExpMatch m in RegExp(
        r'uses-permission[^>]*android:name="([^"]+)"',
      ).allMatches(e.value)) {
        permissions.add(m.group(1)!);
      }
    }
    for (final String p in permissions) {
      if (!readme.contains(p)) {
        add(
          'permission-docs-v29',
          SukoonPublishSeverity.warning,
          'إذن مش موثّق في README: $p',
          'الإذن معلن في المانيفست لكن سبب وجوده مش مكتوب؛ '
              'المراجع والمطوّر اللي بعدك هيخمّنوا.',
          'ضيف سطر في قسم «الأذونات وليه» في README بيشرح '
              'الميزة اللي الإذن بيخدمها.',
          file: 'README.md',
        );
      }
    }
  }

  void _checkPrivacyLink(Map<String, String> files, _AddFindingV29 add) {
    final String readme = files['README.md'] ?? '';
    final bool mentionsPolicy =
        readme.contains('سياسة الخصوصية') ||
        readme.toLowerCase().contains('privacy policy');
    if (!mentionsPolicy) return; // v26 already warns about this.
    if (!RegExp(r'https?://\S+').hasMatch(readme)) {
      add(
        'privacy-link-v29',
        SukoonPublishSeverity.info,
        'رابط سياسة الخصوصية لسه مش منشور في README',
        'القسم موجود لكن من غير رابط فعلي؛ المتجران بيطلبوا '
            'رابطًا منشورًا قبل المراجعة.',
        'انشر صفحة السياسة وحط رابطها في README وبيانات المتجر.',
        file: 'README.md',
      );
    }
  }

  void _checkAntiSlopCode(Map<String, String> files, _AddFindingV29 add) {
    final RegExp arabic = RegExp(r'[\u0600-\u06FF]');
    final RegExp letterSpacing = RegExp(r'letterSpacing:\s*(-?[0-9.]+)');
    // Split literals so this file does not trip the code checker
    // that scans for the very hints listed here.
    final RegExp gradientText = RegExp(
      'Shader'
      'Mask|foreground:\\s*Paint\\(\\)[^)]*shader|create'
      'Shader',
    );
    final RegExp glow = RegExp(
      r'BoxShadow\([^)]*(blurRadius:\s*(2[4-9]|[3-9][0-9])'
      r'|spreadRadius:\s*[1-9])',
      dotAll: true,
    );
    final RegExp emoji = RegExp(
      r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}]',
      unicode: true,
    );
    const List<String> hype = <String>[
      'تجربة '
          'رائعة',
      'كل ما '
          'تحتاجه',
      'ثورة '
          'في',
      'الأفضل على '
          'الإطلاق',
      'super'
          'charge',
      'revolu'
          'tionize',
      'game'
          '-changer',
      'seamless '
          'experience',
      'unlock the '
          'power',
      'elevate '
          'your',
    ];
    for (final MapEntry<String, String> e in files.entries) {
      if (!e.key.endsWith('.dart')) continue;
      final List<String> lines = e.value.split('\n');
      for (int i = 0; i < lines.length; i++) {
        final String line = lines[i];
        final RegExpMatch? spacing = letterSpacing.firstMatch(line);
        if (spacing != null && double.parse(spacing.group(1)!) != 0) {
          final String window = lines
              .sublist(
                i - 5 < 0 ? 0 : i - 5,
                i + 6 > lines.length ? lines.length : i + 6,
              )
              .join('\n');
          if (arabic.hasMatch(window)) {
            add(
              'anti-slop-letter-spacing',
              SukoonPublishSeverity.warning,
              'تباعد حروف جنب نص عربي',
              'السطر ${i + 1} في ${e.key}: تباعد الحروف بيكسر '
                  'اتصال الحروف العربية.',
              'شيل letterSpacing من أي ستايل بيعرّض عربي؛ '
                  'ارتفاع السطر ١٫٨ هو الإيقاع.',
              file: e.key,
              line: i + 1,
            );
          }
        }
        if (gradientText.hasMatch(line)) {
          add(
            'anti-slop-gradient-text',
            SukoonPublishSeverity.warning,
            'تلميح نص متدرج اللون',
            'السطر ${i + 1} في ${e.key}: العناوين لون واحد صلب '
                'في سكون، مش تدرج.',
            'استبدل التدرج بلون الحبر أو الأخضر المريمي الصلب.',
            file: e.key,
            line: i + 1,
          );
        }
        if (line.contains('LinearGradient') ||
            line.contains('RadialGradient')) {
          add(
            'anti-slop-gradient-field',
            SukoonPublishSeverity.info,
            'حقل متدرج في كود الشاشة',
            'السطر ${i + 1} في ${e.key}: الأسطح الصلبة هي '
                'الهوية؛ التدرج محتاج سبب وظيفي واضح.',
            'لو مش وظيفي (زجاج فوق محتوى مثلًا) استبدله بسطح صلب.',
            file: e.key,
            line: i + 1,
          );
        }
        if (emoji.hasMatch(line)) {
          add(
            'anti-slop-emoji-icon',
            SukoonPublishSeverity.warning,
            'إيموجي مستخدم كأيقونة في الواجهة',
            'السطر ${i + 1} في ${e.key}: الأيقونات من مجموعة '
                'سكون، والإيموجي للمحتوى بس.',
            'استبدل الإيموجي بأيقونة حقيقية من المكتبة.',
            file: e.key,
            line: i + 1,
          );
        }
        for (final String phrase in hype) {
          if (line.toLowerCase().contains(phrase.toLowerCase())) {
            add(
              'anti-slop-hype-copy',
              SukoonPublishSeverity.warning,
              'نص تسويقي مبالغ فيه',
              'السطر ${i + 1} في ${e.key} فيه عبارة دعائية؛ '
                  'سكون بيكتب أرقامًا وأسماء محددة بدل الوعود.',
              'استبدل العبارة بجملة محددة فيها رقم أو اسم.',
              file: e.key,
              line: i + 1,
            );
          }
        }
      }
      for (final RegExpMatch m in glow.allMatches(e.value)) {
        add(
          'anti-slop-glow',
          SukoonPublishSeverity.warning,
          'تلميح توهج (ظل كبير منتشر)',
          'في ${e.key}: ظل بتمويه كبير شكله توهج، وسكون '
              'من غير توهج.',
          'قلّل التمويه والانتشار أو شيل الظل وخلي السطح صلبًا.',
          file: e.key,
          line: e.value.substring(0, m.start).split('\n').length,
        );
      }
    }
  }
}

// 5. Ledger card -----------------------------------------------------------------

/// Template ledger: both templates with file counts, ZIP sizes and
/// their pre-publish scores. Solid surface, ledger rows, gold seed
/// micro only. Projects are generated by the caller (generation is
/// not free), never inside build.
class SukoonProjectTemplatesCardV29 extends StatelessWidget {
  const SukoonProjectTemplatesCardV29({
    super.key,
    required this.projects,
    this.onTemplateTap,
  });

  final List<SukoonTemplateProjectV29> projects;
  final ValueChanged<SukoonAppTemplateV29>? onTemplateTap;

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
                    'قوالب تطبيقات كاملة — v29',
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
              'كل قالب مشروع Flutter كامل: pubspec مثبّتة على '
              '$sukoonProjectTemplatesV29GitRef، شاشات حقيقية، '
              'أيقونات PNG، وZIP مضغوط DEFLATE.',
              style: _body(13, FontWeight.w600, _muted),
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < projects.length; i++) ...<Widget>[
              if (i > 0) const Divider(height: 1, color: _hairline),
              _TemplateRow(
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

class _TemplateRow extends StatelessWidget {
  const _TemplateRow({required this.project, this.onTap});

  final SukoonTemplateProjectV29 project;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SukoonPrePublishReportV29 report = project.prePublish();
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
                    '${project.template.kitWidgetName} · '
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
