// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v26 — bundle studio, part C: a full runnable Flutter
/// project generated from a recipe, plus a pre-publish check.
///
///  * **Recipe → project** — [SukoonFlutterProjectGenerator] takes a
///    [SukoonProjectRecipeSpec] (Arabic/English app name, package id,
///    [SukoonPreset], selected [SukoonProjectKit]s) and returns a
///    [SukoonGeneratedProject]: an ordered `Map<String, String>` with
///    a real `pubspec.yaml` (Sukoon pinned to the `v26.0.0` git ref),
///    a runnable `lib/main.dart` (`SukoonApp` + the chosen glass kits
///    behind a calm bottom switcher), Android/iOS manifest patch
///    snippets from the v25 [SukoonManifestPatcher] over a v23
///    [SukoonSystemBundleConfig], an Arabic setup README,
///    `analysis_options.yaml`, `.gitignore`, an icon spec JSON and a
///    smoke widget test.
///  * **Pre-publish check** — [SukoonPrePublishCheck] scans any such
///    file map (generated or hand-edited) for version/ref consistency,
///    TODO/placeholder leftovers, icon-size coverage, unjustified
///    manifest permissions, missing privacy strings, an unpinned
///    Sukoon ref, leaked-secret shapes and missing Arabic copy. It
///    returns a [SukoonPrePublishReport]: a 0–100 score plus Arabic
///    findings, each with a concrete fix.
///  * **Glass cards** — [SukoonProjectGenCard] browses the generated
///    tree and previews a file; [SukoonPrePublishCard] shows the
///    score and findings. Calm frosted glass, petal corners, one
///    gold seed, Arabic RTL first, **no glow**.
///
/// Honesty: generation is pure Dart string building — nothing is
/// written to disk, no `flutter create` is run, and the generated
/// project is not compiled by this code. The file map is the app
/// layer (`lib/`, pubspec, snippets, spec); the platform folders
/// still come from `flutter create` (the generated README says
/// exactly how, in Arabic). Icons are a *spec* here — real PNG bytes
/// come from the v25 `SukoonProjectPackageBuilder`. The secret scan
/// is regex shapes, not a guarantee: it catches common leaks, it
/// cannot prove a tree is clean. Generation is deterministic: the
/// same spec always produces byte-identical files.
library;

import 'dart:convert';

import 'package:flutter/material.dart' show Icons, SelectableText;
import 'package:flutter/widgets.dart';

import '../foundation/sukoon_presets.dart';
import '../v23/sukoon_system_bundle_v23.dart';
import '../v25/sukoon_bundle_studio_v25.dart';

/// Version stamp for v26 project-generator artifacts.
const String sukoonProjectGenVersion = '26.0.0';

/// Git ref the generated pubspec pins Sukoon UI to.
const String sukoonProjectGenGitRef = 'v26.0.0';

/// Repository the generated pubspec pulls Sukoon UI from.
const String sukoonProjectGenGitUrl =
    'https://github.com/sasahussein01/sukoon-ui.git';

// Shared chrome (file-local, mirrors the v20–v25 palette) --------------------

const Color _gold = Color(0xFFC9A86A);
const Color _deep = Color(0xFF3E5C48);
const Color _sage = Color(0xFF9DB8A4);
const Color _island = Color(0xFF0B0F0C);
const Color _ivory = Color(0xFFF4F1E6);
const Color _danger = Color(0xFFB3402E);
const List<String> _fontFallback = <String>[
  'packages/sukoon_ui/SukoonArabic',
  'SukoonArabic',
];

TextStyle _style(double size, FontWeight w, Color c, {double height = 1.35}) =>
    TextStyle(
      fontFamilyFallback: _fontFallback,
      fontSize: size,
      fontWeight: w,
      color: c,
      height: height,
    );

BorderRadius _petal(double r) => BorderRadius.only(
  topRight: Radius.circular(r),
  topLeft: Radius.circular(r),
  bottomLeft: Radius.circular(r),
  bottomRight: Radius.circular(r * 0.32),
);

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

/// Escape [s] for a single-quoted Dart string literal.
String _dartStr(String s) => s
    .replaceAll('\\', '\\\\')
    .replaceAll("'", "\\'")
    .replaceAll('\$', '\\\$')
    .replaceAll('\n', '\\n');

// 1. Recipe spec --------------------------------------------------------------

/// A selectable glass app kit the generated `main.dart` can mount.
///
/// Each value names a real exported Sukoon widget with a const,
/// no-required-argument constructor, so the generated switcher code
/// compiles as written.
enum SukoonProjectKit {
  music('music', 'الموسيقى', 'Music', 'SukoonGlassMusicKit'),
  health('health', 'الصحة', 'Health', 'SukoonGlassHealthKit'),
  home('home', 'البيت', 'Home', 'SukoonGlassHomeKit'),
  banking('banking', 'البنك', 'Banking', 'SukoonGlassBankingKit'),
  social('social', 'التواصل', 'Social', 'SukoonGlassSocialKit'),
  learning('learning', 'التعلّم', 'Learning', 'SukoonGlassLearningKit'),
  travel('travel', 'السفر', 'Travel', 'SukoonGlassTravelKit'),
  food('food', 'الأكل', 'Food', 'SukoonGlassFoodKit'),
  camera('camera', 'الكاميرا', 'Camera', 'SukoonGlassCameraKit'),
  maps('maps', 'الخرائط', 'Maps', 'SukoonGlassMapsKit');

  const SukoonProjectKit(this.id, this.labelAr, this.labelEn, this.widgetName);

  /// Stable id used in the recipe JSON.
  final String id;
  final String labelAr;
  final String labelEn;

  /// Exported Sukoon widget class the generated code instantiates.
  final String widgetName;

  static SukoonProjectKit? byId(String id) {
    for (final SukoonProjectKit kit in values) {
      if (kit.id == id) return kit;
    }
    return null;
  }
}

/// The recipe a whole project is generated from: who the app is,
/// which calm preset it wears, and which glass kits it ships with.
@immutable
class SukoonProjectRecipeSpec {
  const SukoonProjectRecipeSpec({
    this.appNameAr = 'سكون',
    this.appNameEn = 'Sukoon',
    this.packageId = 'com.example.sukoon',
    this.preset = SukoonPreset.sukoon,
    this.kits = const <SukoonProjectKit>[],
    this.version = '1.0.0+1',
    this.descriptionAr =
        'تطبيق هادئ مبني بسكون UI — عربي أولًا، زجاج مطفي، '
        'وجزيرة إشعارات سوداء.',
    this.island = true,
    this.notifications = true,
    this.mediaSession = false,
  });

  /// Display name, Arabic first (Android label, app title, README).
  final String appNameAr;

  /// Latin display name; seeds the Dart package + type names.
  final String appNameEn;

  /// Android application id / reverse-domain package id.
  final String packageId;

  /// Calm color preset the generated app boots with.
  final SukoonPreset preset;

  /// Glass kits mounted in the generated home switcher, in order.
  final List<SukoonProjectKit> kits;

  /// Pubspec version, `x.y.z+build`.
  final String version;

  /// One-line Arabic description for pubspec + README.
  final String descriptionAr;

  /// Enable the Sukoon Island host in the generated app.
  final bool island;

  /// Declare notification permission/channels in the snippets.
  final bool notifications;

  /// Declare the Media3 media session (music-style apps).
  final bool mediaSession;

  /// The v23 bundle config this recipe implies — the single source
  /// the manifest snippets and permissions are derived from.
  SukoonSystemBundleConfig get bundleConfig => SukoonSystemBundleConfig(
    appName: appNameAr,
    appNameEn: appNameEn,
    packageId: packageId,
    mediaSession: mediaSession,
    foregroundService: mediaSession,
    backgroundAudio: mediaSession,
    notifications: notifications,
    smartNotifications: notifications,
    seedColorHex: _hex(preset.accent),
    deepColorHex: _hex(preset.seed),
  );

  /// Dart package name derived from [appNameEn] (`My App` → `my_app`).
  String get dartPackageName {
    final String snake = appNameEn
        .trim()
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '_')
        .replaceAll(RegExp('^_+|_+\$'), '');
    if (snake.isEmpty || RegExp('^[0-9]').hasMatch(snake)) {
      return 'sukoon_app';
    }
    return snake;
  }

  /// PascalCase prefix for generated types (via the v23 config).
  String get typePrefix => bundleConfig.typePrefix;

  /// Throws [ArgumentError] when the recipe cannot produce a valid
  /// project. Called by the generator; call it to validate a form.
  void validate() {
    bundleConfig.validate();
    if (!RegExp(r'^\d+\.\d+\.\d+(\+\d+)?$').hasMatch(version)) {
      throw ArgumentError.value(version, 'version', 'must look like 1.0.0+1');
    }
    if (descriptionAr.trim().isEmpty) {
      throw ArgumentError.value(
        descriptionAr,
        'descriptionAr',
        'must not be empty',
      );
    }
    final Set<SukoonProjectKit> seen = <SukoonProjectKit>{};
    for (final SukoonProjectKit kit in kits) {
      if (!seen.add(kit)) {
        throw ArgumentError.value(kits, 'kits', 'duplicate kit: ${kit.id}');
      }
    }
  }

  SukoonProjectRecipeSpec copyWith({
    String? appNameAr,
    String? appNameEn,
    String? packageId,
    SukoonPreset? preset,
    List<SukoonProjectKit>? kits,
    String? version,
    String? descriptionAr,
    bool? island,
    bool? notifications,
    bool? mediaSession,
  }) => SukoonProjectRecipeSpec(
    appNameAr: appNameAr ?? this.appNameAr,
    appNameEn: appNameEn ?? this.appNameEn,
    packageId: packageId ?? this.packageId,
    preset: preset ?? this.preset,
    kits: kits ?? this.kits,
    version: version ?? this.version,
    descriptionAr: descriptionAr ?? this.descriptionAr,
    island: island ?? this.island,
    notifications: notifications ?? this.notifications,
    mediaSession: mediaSession ?? this.mediaSession,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'sukoonVersion': sukoonProjectGenVersion,
    'sukoonGitRef': sukoonProjectGenGitRef,
    'appNameAr': appNameAr,
    'appNameEn': appNameEn,
    'packageId': packageId,
    'dartPackageName': dartPackageName,
    'preset': preset.name,
    'kits': kits.map((SukoonProjectKit k) => k.id).toList(),
    'version': version,
    'descriptionAr': descriptionAr,
    'island': island,
    'notifications': notifications,
    'mediaSession': mediaSession,
  };

  factory SukoonProjectRecipeSpec.fromJson(Map<String, Object?> json) {
    SukoonPreset preset = SukoonPreset.sukoon;
    for (final SukoonPreset p in SukoonPreset.values) {
      if (p.name == json['preset']) preset = p;
    }
    return SukoonProjectRecipeSpec(
      appNameAr: (json['appNameAr'] as String?) ?? 'سكون',
      appNameEn: (json['appNameEn'] as String?) ?? 'Sukoon',
      packageId: (json['packageId'] as String?) ?? 'com.example.sukoon',
      preset: preset,
      kits: <SukoonProjectKit>[
        for (final Object? id in (json['kits'] as List<Object?>?) ?? const [])
          if (id is String && SukoonProjectKit.byId(id) != null)
            SukoonProjectKit.byId(id)!,
      ],
      version: (json['version'] as String?) ?? '1.0.0+1',
      descriptionAr:
          (json['descriptionAr'] as String?) ?? 'تطبيق هادئ مبني بسكون UI.',
      island: (json['island'] as bool?) ?? true,
      notifications: (json['notifications'] as bool?) ?? true,
      mediaSession: (json['mediaSession'] as bool?) ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonProjectRecipeSpec &&
      other.appNameAr == appNameAr &&
      other.appNameEn == appNameEn &&
      other.packageId == packageId &&
      other.preset == preset &&
      other.version == version &&
      other.descriptionAr == descriptionAr &&
      other.island == island &&
      other.notifications == notifications &&
      other.mediaSession == mediaSession &&
      other.kits.length == kits.length &&
      List.generate(
        kits.length,
        (int i) => kits[i] == other.kits[i],
      ).every((bool e) => e);

  @override
  int get hashCode => Object.hash(
    appNameAr,
    appNameEn,
    packageId,
    preset,
    Object.hashAll(kits),
    version,
    island,
    notifications,
    mediaSession,
  );
}

// 2. Generated project --------------------------------------------------------

/// A generated project: the spec plus its ordered file map.
@immutable
class SukoonGeneratedProject {
  SukoonGeneratedProject({
    required this.spec,
    required Map<String, String> files,
  }) : files = Map<String, String>.unmodifiable(files);

  final SukoonProjectRecipeSpec spec;

  /// Path → text content, in apply order (pubspec → code → platform
  /// snippets → spec → docs).
  final Map<String, String> files;

  List<String> get fileNames => List<String>.unmodifiable(files.keys);

  int get totalBytes => files.values.fold<int>(
    0,
    (int sum, String t) => sum + utf8.encode(t).length,
  );

  String? textFile(String path) => files[path];

  String get summaryAr =>
      'مشروع ${spec.appNameAr} (${spec.packageId}) مولّد من وصفة سكون '
      'v$sukoonProjectGenVersion: ${files.length} ملف، '
      '${sukoonFormatBytesAr(totalBytes)}، بريست ${spec.preset.arabicLabel}، '
      '${spec.kits.length} كيت زجاجي، وسكون مثبّتة على $sukoonProjectGenGitRef.';

  Map<String, Object?> toJson() => <String, Object?>{
    'spec': spec.toJson(),
    'files': <Map<String, Object?>>[
      for (final MapEntry<String, String> e in files.entries)
        <String, Object?>{
          'path': e.key,
          'bytes': utf8.encode(e.value).length,
          'fingerprintFnv1a32Crc32': SukoonChecksum.fingerprint(
            utf8.encode(e.value),
          ),
        },
    ],
    'checksumNoteAr': SukoonChecksum.labelAr,
  };
}

// 3. Project generator --------------------------------------------------------

/// Turns a [SukoonProjectRecipeSpec] into a full Flutter project
/// file map. Deterministic and side-effect free: writing the files,
/// running `flutter create` for the platform folders and compiling
/// are the caller's steps (spelled out in the generated README).
class SukoonFlutterProjectGenerator {
  const SukoonFlutterProjectGenerator({
    this.spec = const SukoonProjectRecipeSpec(),
  });

  final SukoonProjectRecipeSpec spec;

  static SukoonGeneratedProject generateFrom(SukoonProjectRecipeSpec spec) =>
      SukoonFlutterProjectGenerator(spec: spec).generate();

  SukoonGeneratedProject generate() {
    spec.validate();
    final SukoonSystemBundleConfig config = spec.bundleConfig;
    final Map<String, String> files = <String, String>{
      'pubspec.yaml': _pubspec(),
      'analysis_options.yaml': _analysisOptions(),
      '.gitignore': _gitignore(),
      'lib/main.dart': _mainDart(),
      'test/widget_test.dart': _widgetTest(),
      'android/AndroidManifest.sukoon-patch.xml':
          SukoonManifestPatcher.androidManifestPatchSnippet(config),
      'ios/Info.plist.sukoon-patch.xml':
          SukoonManifestPatcher.infoPlistPatchSnippet(config),
      'sukoon/icon_spec.json': _iconSpec(),
      'sukoon/recipe.json':
          '${const JsonEncoder.withIndent('  ').convert(spec.toJson())}\n',
      'README.md': _readmeAr(config),
    };
    return SukoonGeneratedProject(spec: spec, files: files);
  }

  String _pubspec() =>
      '''
name: ${spec.dartPackageName}
description: "${_dartStr(spec.descriptionAr)}"
# تطبيق خاص — مش للنشر على pub.dev. شيل السطر ده لو هتنشر مكتبة.
publish_to: 'none'
version: ${spec.version}

environment:
  sdk: ^3.13.0
  flutter: ">=3.47.0"

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  # سكون UI مثبّتة على إصدار محدد (مش فرع متحرك) عشان البناء يبقى
  # قابل للتكرار. للترقية غيّر الـ ref لإصدار أحدث وراجع الـ CHANGELOG.
  sukoon_ui:
    git:
      url: $sukoonProjectGenGitUrl
      ref: $sukoonProjectGenGitRef

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0

flutter:
  uses-material-design: true
''';

  String _analysisOptions() =>
      '''
# قواعد تحليل ${spec.appNameAr} — مولّدة مع المشروع (سكون v$sukoonProjectGenVersion).
include: package:flutter_lints/flutter.yaml

analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true

linter:
  rules:
    prefer_single_quotes: true
    require_trailing_commas: true
    avoid_print: true
''';

  String _gitignore() => '''
# Flutter / Dart
.dart_tool/
.packages
build/
pubspec.lock
.flutter-plugins
.flutter-plugins-dependencies

# Android
android/local.properties
android/app/build/
*.keystore
*.jks
key.properties

# iOS
ios/Pods/
ios/.symlinks/
ios/Runner.xcworkspace/xcshareddata/

# أسرار — عمرها ما تدخل الريبو
.env
.env.*
!.env.example
*.pem
*.p12
google-services.json
GoogleService-Info.plist

# محررات ونظام
.idea/
.vscode/
.DS_Store
''';

  String _mainDart() {
    final StringBuffer b = StringBuffer()
      ..writeln(
        '// ${spec.appNameAr} — تطبيق مولّد من وصفة سكون UI '
        'v$sukoonProjectGenVersion.',
      )
      ..writeln(
        '// البريست: ${spec.preset.arabicLabel} '
        '(${spec.preset.label}) · الحزمة: ${spec.packageId}',
      )
      ..writeln('// عدّل بحرية: ده كودك من أول سطر، والمولّد مش هيكتب فوقه.')
      ..writeln()
      ..writeln("import 'package:sukoon_ui/sukoon_ui.dart';")
      ..writeln()
      ..writeln('void main() => runApp(const ${spec.typePrefix}App());')
      ..writeln()
      ..writeln(
        '/// جذر التطبيق: سكون بالعربي أولًا، بريست '
        '${spec.preset.arabicLabel}،',
      )
      ..writeln('/// وجزيرة الإشعارات ${spec.island ? 'مفعّلة' : 'مقفولة'}.')
      ..writeln('class ${spec.typePrefix}App extends StatelessWidget {')
      ..writeln('  const ${spec.typePrefix}App({super.key});')
      ..writeln()
      ..writeln('  @override')
      ..writeln('  Widget build(BuildContext context) {')
      ..writeln('    return SukoonApp(')
      ..writeln("      title: '${_dartStr(spec.appNameAr)}',")
      ..writeln('      preset: SukoonPreset.${spec.preset.name},')
      ..writeln('      island: ${spec.island},')
      ..writeln('      home: const _HomePage(),')
      ..writeln('    );')
      ..writeln('  }')
      ..writeln('}')
      ..writeln();

    if (spec.kits.isEmpty) {
      b
        ..writeln('class _HomePage extends StatelessWidget {')
        ..writeln('  const _HomePage();')
        ..writeln()
        ..writeln('  @override')
        ..writeln('  Widget build(BuildContext context) {')
        ..writeln('    return const _WelcomePage();')
        ..writeln('  }')
        ..writeln('}')
        ..writeln();
    } else {
      b
        ..writeln('/// الشاشة الرئيسية: ترحيب + الكيتس المختارة في الوصفة،')
        ..writeln('/// بمبدّل سفلي هادئ. كل كيت شاشة زجاجية كاملة من سكون.')
        ..writeln('class _HomePage extends StatefulWidget {')
        ..writeln('  const _HomePage();')
        ..writeln()
        ..writeln('  @override')
        ..writeln('  State<_HomePage> createState() => _HomePageState();')
        ..writeln('}')
        ..writeln()
        ..writeln('class _HomePageState extends State<_HomePage> {')
        ..writeln('  int _index = 0;')
        ..writeln()
        ..writeln('  static const List<String> _labels = <String>[')
        ..writeln("    'الرئيسية',");
      for (final SukoonProjectKit kit in spec.kits) {
        b.writeln("    '${_dartStr(kit.labelAr)}',");
      }
      b
        ..writeln('  ];')
        ..writeln()
        ..writeln('  @override')
        ..writeln('  Widget build(BuildContext context) {')
        ..writeln(
          '    final ColorScheme scheme = '
          'Theme.of(context).colorScheme;',
        )
        ..writeln('    return Scaffold(')
        ..writeln('      body: IndexedStack(')
        ..writeln('        index: _index,')
        ..writeln('        children: const <Widget>[')
        ..writeln('          _WelcomePage(),');
      for (final SukoonProjectKit kit in spec.kits) {
        b.writeln('          ${kit.widgetName}(),');
      }
      b
        ..writeln('        ],')
        ..writeln('      ),')
        ..writeln('      bottomNavigationBar: SafeArea(')
        ..writeln('        child: Padding(')
        ..writeln(
          '          padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),',
        )
        ..writeln('          child: Row(')
        ..writeln('            children: <Widget>[')
        ..writeln('              for (int i = 0; i < _labels.length; i++)')
        ..writeln('                Expanded(')
        ..writeln('                  child: GestureDetector(')
        ..writeln(
          '                    onTap: () => setState(() => _index = i),',
        )
        ..writeln('                    child: Container(')
        ..writeln('                      padding: const EdgeInsets.symmetric(')
        ..writeln('                        vertical: 10,')
        ..writeln('                      ),')
        ..writeln('                      decoration: BoxDecoration(')
        ..writeln('                        color: i == _index')
        ..writeln('                            ? scheme.primaryContainer')
        ..writeln(
          '                            : scheme.surfaceContainerHighest,',
        )
        ..writeln(
          '                        borderRadius: BorderRadius.circular(18),',
        )
        ..writeln('                      ),')
        ..writeln('                      child: Text(')
        ..writeln('                        _labels[i],')
        ..writeln('                        textAlign: TextAlign.center,')
        ..writeln('                        style: TextStyle(')
        ..writeln('                          fontWeight: i == _index')
        ..writeln('                              ? FontWeight.w800')
        ..writeln('                              : FontWeight.w600,')
        ..writeln('                          color: i == _index')
        ..writeln('                              ? scheme.onPrimaryContainer')
        ..writeln('                              : scheme.onSurfaceVariant,')
        ..writeln('                        ),')
        ..writeln('                      ),')
        ..writeln('                    ),')
        ..writeln('                  ),')
        ..writeln('                ),')
        ..writeln('            ],')
        ..writeln('          ),')
        ..writeln('        ),')
        ..writeln('      ),')
        ..writeln('    );')
        ..writeln('  }')
        ..writeln('}')
        ..writeln();
    }

    b
      ..writeln('/// شاشة الترحيب: اسم التطبيق، البريست، والكيتس الجاهزة.')
      ..writeln('class _WelcomePage extends StatelessWidget {')
      ..writeln('  const _WelcomePage();')
      ..writeln()
      ..writeln('  @override')
      ..writeln('  Widget build(BuildContext context) {')
      ..writeln('    final TextTheme text = Theme.of(context).textTheme;')
      ..writeln('    return Scaffold(')
      ..writeln('      appBar: AppBar(')
      ..writeln("        title: const Text('${_dartStr(spec.appNameAr)}'),")
      ..writeln('      ),')
      ..writeln('      body: ListView(')
      ..writeln('        padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),')
      ..writeln('        children: <Widget>[')
      ..writeln('          Text(')
      ..writeln("            'أهلًا بيك في ${_dartStr(spec.appNameAr)}',")
      ..writeln('            style: text.headlineMedium,')
      ..writeln('          ),')
      ..writeln('          const SizedBox(height: 8),')
      ..writeln('          Text(')
      ..writeln("            '${_dartStr(spec.descriptionAr)}',")
      ..writeln('            style: text.bodyLarge,')
      ..writeln('          ),')
      ..writeln('          const SizedBox(height: 24),')
      ..writeln('          ListTile(')
      ..writeln('            leading: const Icon(Icons.palette_rounded),')
      ..writeln("            title: const Text('بريست الألوان'),")
      ..writeln('            subtitle: const Text(')
      ..writeln(
        "              '${_dartStr(spec.preset.arabicLabel)} "
        "(${_dartStr(spec.preset.label)})',",
      )
      ..writeln('            ),')
      ..writeln('          ),')
      ..writeln('          ListTile(')
      ..writeln('            leading: const Icon(Icons.notifications_rounded),')
      ..writeln("            title: const Text('جزيرة سكون'),")
      ..writeln('            subtitle: const Text(')
      ..writeln(
        spec.island
            ? "              'مفعّلة — إشعارات زجاجية هادية فوق التطبيق',"
            : "              'مقفولة — فعّلها من SukoonApp(island: true)',",
      )
      ..writeln('            ),')
      ..writeln('          ),');
    if (spec.kits.isEmpty) {
      b
        ..writeln('          const ListTile(')
        ..writeln('            leading: Icon(Icons.widgets_rounded),')
        ..writeln("            title: Text('الكيتس'),")
        ..writeln(
          "            subtitle: Text('لسه مفيش كيتس مختارة — "
          "ضيف من استوديو سكون أو من الكود مباشرة'),",
        )
        ..writeln('          ),');
    } else {
      for (final SukoonProjectKit kit in spec.kits) {
        b
          ..writeln('          const ListTile(')
          ..writeln('            leading: Icon(Icons.widgets_rounded),')
          ..writeln("            title: Text('كيت ${_dartStr(kit.labelAr)}'),")
          ..writeln(
            "            subtitle: Text('${kit.widgetName} — "
            "جاهزة من المبدّل اللي تحت'),",
          )
          ..writeln('          ),');
      }
    }
    b
      ..writeln('        ],')
      ..writeln('      ),')
      ..writeln('    );')
      ..writeln('  }')
      ..writeln('}');
    return b.toString();
  }

  String _widgetTest() =>
      '''
// اختبار دخان مولّد مع المشروع: التطبيق بيفتح واسمُه ظاهر.
import 'package:flutter_test/flutter_test.dart';
import 'package:${spec.dartPackageName}/main.dart';

void main() {
  testWidgets('${_dartStr(spec.appNameAr)} بيفتح على شاشة الترحيب',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ${spec.typePrefix}App());
    await tester.pump();
    expect(find.text('${_dartStr(spec.appNameAr)}'), findsWidgets);
  });
}
''';

  String _iconSpec() {
    final Map<String, Object?> iconSpec = <String, Object?>{
      'generator':
          'SukoonFlutterProjectGenerator (Sukoon UI '
          'v$sukoonProjectGenVersion)',
      'appNameAr': spec.appNameAr,
      'appNameEn': spec.appNameEn,
      'packageId': spec.packageId,
      'appVersion': spec.version,
      'mark': 'petal + gold seed on deep calm green, matte, no glow',
      'colors': <String, String>{
        'seed': _hex(spec.preset.accent),
        'deep': _hex(spec.preset.seed),
        'island': '#0B0F0C',
        'ivory': '#F4F1E6',
      },
      'android': <String, Object?>{
        'adaptiveForeground': 'ic_sukoon_seed (safe zone 66%)',
        'mipmapSizesPx': <String, int>{
          'mipmap-mdpi': 48,
          'mipmap-hdpi': 72,
          'mipmap-xhdpi': 96,
          'mipmap-xxhdpi': 144,
          'mipmap-xxxhdpi': 192,
        },
        'playStoreIconPx': 512,
      },
      'ios': <String, Object?>{
        'appIconSizesPx': <int>[40, 58, 60, 80, 87, 120, 180, 1024],
        'appStoreIconPx': 1024,
        'opaque': true,
      },
      'noteAr':
          'دي مواصفة الأيقونة بس؛ ملفات PNG الحقيقية بتتولد من '
          'SukoonProjectPackageBuilder في سكون v25 بنفس الألوان.',
    };
    return '${const JsonEncoder.withIndent('  ').convert(iconSpec)}\n';
  }

  String _readmeAr(SukoonSystemBundleConfig config) {
    final List<String> permissions = SukoonManifestPatcher.androidPermissions(
      config,
    );
    final String kitLines = spec.kits.isEmpty
        ? '- لسه مفيش كيتس مختارة في الوصفة.'
        : spec.kits
              .map(
                (SukoonProjectKit k) =>
                    '- **${k.labelAr}** (`${k.widgetName}`)',
              )
              .join('\n');
    final String permissionLines = permissions.isEmpty
        ? '- مفيش أذونات أندرويد إضافية مطلوبة من الوصفة دي.'
        : permissions.map((String p) => '- `$p`').join('\n');
    return '''
# ${spec.appNameAr} (${spec.appNameEn})

${spec.descriptionAr}

مشروع Flutter مولّد من وصفة سكون UI v$sukoonProjectGenVersion:
بريست **${spec.preset.arabicLabel}**، حزمة `${spec.packageId}`،
وسكون مثبّتة على إصدار `$sukoonProjectGenGitRef` من الريبو الرسمي.

## التشغيل من الصفر

الملفات المولّدة هي طبقة التطبيق (`lib/` والإعدادات والمقتطفات).
مجلدات المنصة (`android/` و`ios/` الكاملة) بتتولد بـ Flutter نفسه:

1. اعمل مجلد فاضي وحط الملفات المولّدة فيه.
2. شغّل أمر إنشاء المنصات من غير ما يكتب فوق كودك:

   ```bash
   flutter create --project-name ${spec.dartPackageName} --org ${_orgOf(spec.packageId)} --platforms=android,ios .
   ```

   لو سألك عن الكتابة فوق `lib/main.dart` أو `pubspec.yaml` ارفض —
   النسخ المولّدة هي المقصودة.
3. ادمج مقتطف `android/AndroidManifest.sukoon-patch.xml` في
   `android/app/src/main/AndroidManifest.xml` (الأذونات قبل
   `<application>` والباقي جواها)، ومقتطف
   `ios/Info.plist.sukoon-patch.xml` في `ios/Runner/Info.plist`.
   أو شغّل `SukoonManifestPatcher` من سكون v25 على الملفات الحقيقية —
   بيضيف الناقص بس ومن غير تكرار.
4. الأيقونات: المواصفة في `sukoon/icon_spec.json` (المقاسات والألوان).
   ملفات PNG الحقيقية بتتولد من `SukoonProjectPackageBuilder` في
   سكون v25، وبعدها انسخ مجلدات `mipmap-*` و`AppIcon.appiconset`.
5. شغّل:

   ```bash
   flutter pub get
   flutter analyze
   flutter test
   flutter run
   ```

## الكيتس المختارة في الوصفة

$kitLines

## الأذونات وليه

$permissionLines

كل إذن فوق مربوط بميزة مفعّلة في الوصفة (`sukoon/recipe.json`).
لو قفلت ميزة، شيل إذنها من المانيفست — المتاجر بتراجع الأذونات
الزايدة وبتطلب تبريرها.

## الخصوصية

- سياسة الخصوصية: انشر صفحة سياسة خصوصية وحط رابطها في متجر
  التطبيقات وفي شاشة «عن التطبيق» قبل الإرسال للمراجعة.
- أي إذن حساس (كاميرا، ميكروفون، موقع) لازم يقابله نص توضيحي
  للمستخدم في iOS (`NSCameraUsageDescription` وأخواتها) وشرح
  داخل التطبيق قبل طلب الإذن في أندرويد.
- الأسرار (مفاتيح، كلمات سر، ملفات توقيع) عمرها ما تدخل الريبو؛
  `.gitignore` المولّد بيحجب الأنواع الشائعة، والفحص قبل النشر
  (`SukoonPrePublishCheck` في سكون v26) بيدوّر على أشكالها الشائعة.

## قبل النشر

شغّل فحص ما قبل النشر على ملفات المشروع: بيتحقق من تطابق
الإصدارات، تثبيت مرجع سكون، غياب المهام المؤجلة والأسرار، مقاسات
الأيقونات، تبرير الأذونات، نصوص الخصوصية، ووجود نسخة عربية —
وبيديك درجة وملاحظات عربية بإصلاحات محددة.

## ملحوظات صادقة

- المشروع ده مولّد كنصوص؛ محدش كمّله أو جرّبه على جهاز نيابة عنك.
  `flutter analyze` و`flutter test` و`flutter run` هم إثباتك الأول.
- سكون UI لسه مش على pub.dev؛ الاعتمادية من GitHub بـ ref مثبّت
  `$sukoonProjectGenGitRef`، فالبناء قابل للتكرار طالما الريبو متاح.
- خدمات النظام (إشعارات فعلية، Live Activities، جلسة وسائط)
  محتاجة إعداد المنصة وحساباتك؛ المقتطفات دي هي نقطة البداية بس.
''';
  }

  static String _orgOf(String packageId) {
    final List<String> parts = packageId.split('.');
    return parts.length > 1
        ? parts.sublist(0, parts.length - 1).join('.')
        : packageId;
  }
}

// 4. Pre-publish check --------------------------------------------------------

/// How badly a [SukoonPublishFinding] blocks a store submission.
enum SukoonPublishSeverity {
  error('خطأ مانع'),
  warning('تنبيه'),
  info('ملحوظة');

  const SukoonPublishSeverity(this.labelAr);
  final String labelAr;
}

/// One Arabic finding from [SukoonPrePublishCheck], with its fix.
@immutable
class SukoonPublishFinding {
  const SukoonPublishFinding({
    required this.id,
    required this.severity,
    required this.titleAr,
    required this.detailAr,
    required this.fixAr,
    this.file,
    this.line,
  });

  /// Stable check id, e.g. `secret-scan`, `ref-pinned`.
  final String id;
  final SukoonPublishSeverity severity;
  final String titleAr;
  final String detailAr;

  /// The concrete next step, in Arabic.
  final String fixAr;
  final String? file;

  /// 1-based line inside [file], when known.
  final int? line;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'severity': severity.name,
    'titleAr': titleAr,
    'detailAr': detailAr,
    'fixAr': fixAr,
    if (file != null) 'file': file,
    if (line != null) 'line': line,
  };
}

/// The verdict of [SukoonPrePublishCheck.run].
@immutable
class SukoonPrePublishReport {
  const SukoonPrePublishReport({required this.findings});

  final List<SukoonPublishFinding> findings;

  int countOf(SukoonPublishSeverity s) =>
      findings.where((SukoonPublishFinding f) => f.severity == s).length;

  int get errors => countOf(SukoonPublishSeverity.error);
  int get warnings => countOf(SukoonPublishSeverity.warning);
  int get infos => countOf(SukoonPublishSeverity.info);

  /// 100 minus 15 per error, 5 per warning, 1 per info; clamped.
  int get score {
    final int raw = 100 - errors * 15 - warnings * 5 - infos;
    return raw < 0 ? 0 : (raw > 100 ? 100 : raw);
  }

  /// No blocking errors — the tree may go to store review. This is
  /// a text scan verdict, not a store approval promise.
  bool get readyToPublish => errors == 0;

  String get summaryAr => readyToPublish
      ? 'جاهز للنشر من ناحية الفحص النصي: الدرجة $score/100، '
            'من غير أخطاء مانعة، و$warnings تنبيه و$infos ملحوظة. '
            'لسه لازم بناء وتجربة حقيقية على جهاز قبل الإرسال.'
      : 'مش جاهز للنشر: الدرجة $score/100، وفيه $errors خطأ مانع '
            'و$warnings تنبيه. صلّح الأخطاء الأول وبعدين أعد الفحص.';

  Map<String, Object?> toJson() => <String, Object?>{
    'score': score,
    'readyToPublish': readyToPublish,
    'errors': errors,
    'warnings': warnings,
    'infos': infos,
    'summaryAr': summaryAr,
    'findings': findings.map((SukoonPublishFinding f) => f.toJson()).toList(),
  };
}

typedef _AddFinding = void Function(
  String id,
  SukoonPublishSeverity sev,
  String titleAr,
  String detailAr,
  String fixAr, {
  String? file,
  int? line,
});

/// Scans a project file map before store submission.
///
/// Checks: required files, version consistency (pubspec vs recipe /
/// icon spec vs Sukoon ref mentions), Sukoon ref pinned to an exact
/// release, TODO/FIXME/placeholder leftovers, icon-size coverage,
/// manifest permissions against a justification table, privacy
/// strings (policy mention + iOS usage descriptions for sensitive
/// permissions), leaked-secret regex shapes, `.gitignore` secret
/// hygiene, and Arabic copy presence. Pure text analysis: it reads
/// only the map you hand it and proves nothing about runtime
/// behaviour or store approval.
class SukoonPrePublishCheck {
  const SukoonPrePublishCheck({
    this.expectedSukoonRef = sukoonProjectGenGitRef,
    this.justifiedPermissions = const <String>{},
  });

  /// The exact Sukoon git ref the pubspec must pin.
  final String expectedSukoonRef;

  /// Extra permissions the caller can justify beyond the built-in
  /// table (full `android.permission.*` names).
  final Set<String> justifiedPermissions;

  /// Permissions with a standing Arabic justification (Sukoon
  /// bundle features + plain internet).
  static const Map<String, String> knownJustifications = <String, String>{
    'android.permission.INTERNET': 'اتصال الشبكة الأساسي للتطبيق',
    'android.permission.POST_NOTIFICATIONS': 'إشعارات سكون الهادية',
    'android.permission.FOREGROUND_SERVICE': 'خدمة أمامية للتشغيل المستمر',
    'android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK':
        'تشغيل وسائط في الخلفية',
    'android.permission.WAKE_LOCK': 'إبقاء التشغيل صاحي أثناء الوسائط',
    'android.permission.RECEIVE_BOOT_COMPLETED':
        'إعادة جدولة الملخص الصباحي بعد إعادة التشغيل',
  };

  /// Permissions stores treat as sensitive: unjustified = error,
  /// and each needs a matching iOS usage-description string.
  static const Map<String, String> sensitivePermissions = <String, String>{
    'android.permission.CAMERA': 'NSCameraUsageDescription',
    'android.permission.RECORD_AUDIO': 'NSMicrophoneUsageDescription',
    'android.permission.ACCESS_FINE_LOCATION':
        'NSLocationWhenInUseUsageDescription',
    'android.permission.ACCESS_COARSE_LOCATION':
        'NSLocationWhenInUseUsageDescription',
    'android.permission.READ_CONTACTS': 'NSContactsUsageDescription',
    'android.permission.READ_SMS': '',
    'android.permission.SEND_SMS': '',
    'android.permission.READ_CALL_LOG': '',
    'android.permission.BIND_NOTIFICATION_LISTENER_SERVICE': '',
  };

  static const List<String> _requiredFiles = <String>[
    'pubspec.yaml',
    'lib/main.dart',
    'README.md',
    'analysis_options.yaml',
    '.gitignore',
    'sukoon/icon_spec.json',
  ];

  static const List<int> _requiredAndroidIcons = <int>[48, 72, 96, 144, 192];
  static const List<int> _requiredIosIcons = <int>[120, 180, 1024];

  static SukoonPrePublishReport checkFiles(
    Map<String, String> files, {
    String expectedSukoonRef = sukoonProjectGenGitRef,
    Set<String> justifiedPermissions = const <String>{},
  }) => SukoonPrePublishCheck(
    expectedSukoonRef: expectedSukoonRef,
    justifiedPermissions: justifiedPermissions,
  ).run(files);

  SukoonPrePublishReport run(Map<String, String> files) {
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

    _checkRequiredFiles(files, add);
    final String pubspec = files['pubspec.yaml'] ?? '';
    _checkRefPinned(pubspec, add);
    _checkVersionConsistency(files, pubspec, add);
    _checkPlaceholders(files, add);
    _checkIcons(files, add);
    final List<String> permissions = _checkPermissions(files, add);
    _checkPrivacy(files, permissions, add);
    _checkSecrets(files, add);
    _checkGitignore(files, add);
    _checkArabicCopy(files, add);

    out.sort(
      (SukoonPublishFinding a, SukoonPublishFinding b) =>
          a.severity.index.compareTo(b.severity.index),
    );
    return SukoonPrePublishReport(
      findings: List<SukoonPublishFinding>.unmodifiable(out),
    );
  }

  void _checkRequiredFiles(Map<String, String> files, _AddFinding add) {
    for (final String path in _requiredFiles) {
      if (!files.containsKey(path)) {
        add(
          'required-files',
          SukoonPublishSeverity.error,
          'ملف أساسي ناقص: $path',
          'المشروع من غير $path مش هيتبنى أو مش هيتراجع صح.',
          'ولّد المشروع من جديد بالوصفة أو ضيف الملف يدويًا قبل النشر.',
          file: path,
        );
      }
    }
    final bool hasManifest = files.keys.any(
      (String p) =>
          p.endsWith('AndroidManifest.xml') ||
          p.contains('AndroidManifest.sukoon'),
    );
    if (!hasManifest) {
      add(
        'required-files',
        SukoonPublishSeverity.warning,
        'مفيش مانيفست أندرويد في الملفات',
        'من غير مانيفست (أو مقتطف سكون) الأذونات والخدمات مش هتتعلن.',
        'ضيف مقتطف AndroidManifest.sukoon-patch.xml وادمجه في '
            'android/app/src/main/AndroidManifest.xml.',
      );
    }
  }

  void _checkRefPinned(String pubspec, _AddFinding add) {
    if (pubspec.isEmpty) return;
    if (!pubspec.contains('sukoon_ui')) {
      add(
        'ref-pinned',
        SukoonPublishSeverity.error,
        'اعتمادية سكون مش موجودة في pubspec',
        'الكود بيستورد sukoon_ui لكن pubspec مش معلنها.',
        'ضيف اعتمادية sukoon_ui من GitHub بـ ref مثبّت '
            '$expectedSukoonRef.',
        file: 'pubspec.yaml',
      );
      return;
    }
    final RegExpMatch? ref = RegExp(r'ref:\s*([^\s#]+)').firstMatch(pubspec);
    if (ref == null) {
      add(
        'ref-pinned',
        SukoonPublishSeverity.error,
        'مرجع سكون مش مثبّت',
        'اعتمادية git من غير ref بتسحب أحدث فرع، فالبناء بيتغير '
            'من غير ما تحس.',
        'ثبّت ref: $expectedSukoonRef تحت sukoon_ui في pubspec.yaml.',
        file: 'pubspec.yaml',
      );
      return;
    }
    final String value = ref.group(1)!;
    if (!RegExp(r'^v\d+\.\d+\.\d+$').hasMatch(value)) {
      add(
        'ref-pinned',
        SukoonPublishSeverity.error,
        'مرجع سكون مش إصدار محدد: $value',
        'الفروع المتحركة (main/master) بتكسر قابلية تكرار البناء.',
        'استبدل $value بإصدار مثبّت زي $expectedSukoonRef.',
        file: 'pubspec.yaml',
      );
    } else if (value != expectedSukoonRef) {
      add(
        'ref-pinned',
        SukoonPublishSeverity.warning,
        'إصدار سكون مختلف عن المتوقع: $value',
        'الفحص متوقع $expectedSukoonRef؛ الاختلاف ممكن يكون مقصود '
            'بس لازم يتوثق.',
        'لو الترقية مقصودة حدّث الوصفة والـ README، ولو لا ارجع '
            'لـ $expectedSukoonRef.',
        file: 'pubspec.yaml',
      );
    }
  }

  void _checkVersionConsistency(
    Map<String, String> files,
    String pubspec,
    _AddFinding add,
  ) {
    final RegExpMatch? version = RegExp(
      r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+(?:\+\d+)?)',
      multiLine: true,
    ).firstMatch(pubspec);
    if (pubspec.isNotEmpty && version == null) {
      add(
        'version-consistency',
        SukoonPublishSeverity.error,
        'إصدار التطبيق مش معلن في pubspec',
        'المتاجر بتطلب versionName/versionCode واضحين لكل إرسال.',
        'ضيف سطر version: 1.0.0+1 في pubspec.yaml وزوّد رقم البناء '
            'مع كل إرسال.',
        file: 'pubspec.yaml',
      );
    }
    final String? appVersion = version?.group(1);
    for (final String path in <String>[
      'sukoon/recipe.json',
      'sukoon/icon_spec.json',
    ]) {
      final String? text = files[path];
      if (text == null || appVersion == null) continue;
      final RegExpMatch? m = RegExp(r'"(?:version|appVersion)":\s*"([^"]+)"')
          .firstMatch(text);
      if (m != null && m.group(1) != appVersion) {
        add(
          'version-consistency',
          SukoonPublishSeverity.warning,
          'إصدار غير متطابق في $path',
          'الملف بيقول ${m.group(1)} وpubspec بيقول $appVersion.',
          'وحّد الإصدار في كل الملفات أو أعد توليد المشروع من الوصفة.',
          file: path,
        );
      }
    }
    // Sukoon version mentions elsewhere must agree with the ref.
    final String expected = expectedSukoonRef.replaceFirst('v', '');
    for (final MapEntry<String, String> e in files.entries) {
      // Manifest patch snippets stamp their own generator version
      // (v25 patcher), which legitimately differs from the ref.
      if (e.key == 'pubspec.yaml' || e.key.contains('.sukoon-patch.')) {
        continue;
      }
      for (final RegExpMatch m in RegExp(
        r'[Ss]ukoon[^\n]{0,24}?v(\d+\.\d+\.\d+)',
      ).allMatches(e.value)) {
        if (m.group(1) != expected) {
          add(
            'version-consistency',
            SukoonPublishSeverity.warning,
            'ذكر إصدار سكون مختلف في ${e.key}',
            'النص بيذكر v${m.group(1)} والمرجع المثبّت '
                '$expectedSukoonRef.',
            'حدّث النص ليوافق الإصدار المثبّت فعليًا.',
            file: e.key,
          );
          break;
        }
      }
    }
  }

  void _checkPlaceholders(Map<String, String> files, _AddFinding add) {
    final List<(RegExp, SukoonPublishSeverity, String)>
    patterns = <(RegExp, SukoonPublishSeverity, String)>[
      (RegExp(r'\bTODO\b'), SukoonPublishSeverity.warning, 'مهمة مؤجلة TODO'),
      (RegExp(r'\bFIXME\b'), SukoonPublishSeverity.warning, 'إصلاح مؤجل FIXME'),
      (
        RegExp(r'lorem ipsum', caseSensitive: false),
        SukoonPublishSeverity.error,
        'نص حشو Lorem ipsum',
      ),
      (
        RegExp(r'\bplaceholder\b', caseSensitive: false),
        SukoonPublishSeverity.warning,
        'نص placeholder مؤقت',
      ),
      (
        RegExp(r'com\.example\.'),
        SukoonPublishSeverity.warning,
        'معرّف حزمة تجريبي com.example',
      ),
      (
        RegExp(r'your[_-]?(app|name|company|domain)', caseSensitive: false),
        SukoonPublishSeverity.warning,
        'قيمة قالب لم تُستبدل',
      ),
    ];
    for (final MapEntry<String, String> e in files.entries) {
      final List<String> lines = e.value.split('\n');
      for (int i = 0; i < lines.length; i++) {
        for (final (RegExp pattern, SukoonPublishSeverity sev, String what)
            in patterns) {
          if (pattern.hasMatch(lines[i])) {
            add(
              'placeholder-scan',
              sev,
              'باقي أثر قالب: $what',
              'السطر ${i + 1} في ${e.key} لسه فيه «$what» — '
                  'المراجع والمستخدم هيشوفوه.',
              'استبدله بالمحتوى الحقيقي أو احذفه قبل الإرسال.',
              file: e.key,
              line: i + 1,
            );
          }
        }
      }
    }
  }

  void _checkIcons(Map<String, String> files, _AddFinding add) {
    final String? specText = files['sukoon/icon_spec.json'];
    final Set<int> declared = <int>{};
    if (specText != null) {
      for (final RegExpMatch m in RegExp(
        r':\s*(\d{2,4})\b',
      ).allMatches(specText)) {
        declared.add(int.parse(m.group(1)!));
      }
      for (final RegExpMatch m in RegExp(
        r'\[([\d,\s]+)\]',
      ).allMatches(specText)) {
        for (final String n in m.group(1)!.split(',')) {
          final int? v = int.tryParse(n.trim());
          if (v != null) declared.add(v);
        }
      }
    }
    // Actual icon files in the map count too (mipmap-xxxhdpi etc.).
    const Map<String, int> mipmapPx = <String, int>{
      'mipmap-mdpi': 48,
      'mipmap-hdpi': 72,
      'mipmap-xhdpi': 96,
      'mipmap-xxhdpi': 144,
      'mipmap-xxxhdpi': 192,
    };
    for (final String path in files.keys) {
      for (final MapEntry<String, int> m in mipmapPx.entries) {
        if (path.contains(m.key)) declared.add(m.value);
      }
      final RegExpMatch? px = RegExp(r'Icon-(\d+)\.png').firstMatch(path);
      if (px != null) declared.add(int.parse(px.group(1)!));
    }
    final List<int> missingAndroid = _requiredAndroidIcons
        .where((int s) => !declared.contains(s))
        .toList();
    final List<int> missingIos = _requiredIosIcons
        .where((int s) => !declared.contains(s))
        .toList();
    if (missingAndroid.isNotEmpty) {
      add(
        'icon-sizes',
        SukoonPublishSeverity.error,
        'مقاسات أيقونة أندرويد ناقصة: ${missingAndroid.join('، ')}',
        'من غير كل كثافات mipmap الأيقونة هتبقى مشوّشة أو مرفوضة.',
        'ولّد الأيقونات بـ SukoonProjectPackageBuilder (سكون v25) '
            'أو حدّث sukoon/icon_spec.json بالمقاسات الكاملة.',
        file: 'sukoon/icon_spec.json',
      );
    }
    if (missingIos.isNotEmpty) {
      add(
        'icon-sizes',
        SukoonPublishSeverity.error,
        'مقاسات أيقونة iOS ناقصة: ${missingIos.join('، ')}',
        'أيقونة المتجر 1024 ومقاسات الشاشة الرئيسية شرط قبول في '
            'App Store.',
        'ضيف المقاسات الناقصة لمواصفة الأيقونة وولّد PNG معتمة '
            '(من غير شفافية) لـ iOS.',
        file: 'sukoon/icon_spec.json',
      );
    }
  }

  List<String> _checkPermissions(Map<String, String> files, _AddFinding add) {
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
      if (knownJustifications.containsKey(p) ||
          justifiedPermissions.contains(p)) {
        continue;
      }
      if (sensitivePermissions.containsKey(p)) {
        add(
          'manifest-permissions',
          SukoonPublishSeverity.error,
          'إذن حساس من غير تبرير: $p',
          'المتاجر بتراجع الأذونات الحساسة يدويًا وبترفض اللي '
              'مالوش ميزة واضحة.',
          'لو الميزة حقيقية وثّق تبريرها ومرّره في '
              'justifiedPermissions، ولو لا احذف الإذن من المانيفست.',
        );
      } else {
        add(
          'manifest-permissions',
          SukoonPublishSeverity.warning,
          'إذن غير موثّق التبرير: $p',
          'الفحص مش عارف الإذن ده بيخدم أنهي ميزة.',
          'وثّق سبب الإذن في README ومرّره في justifiedPermissions، '
              'أو احذفه لو مش لازم.',
        );
      }
    }
    return permissions.toList();
  }

  void _checkPrivacy(
    Map<String, String> files,
    List<String> permissions,
    _AddFinding add,
  ) {
    final String readme = files['README.md'] ?? '';
    final bool mentionsPolicy =
        readme.contains('سياسة الخصوصية') ||
        readme.toLowerCase().contains('privacy policy');
    if (!mentionsPolicy) {
      add(
        'privacy-strings',
        SukoonPublishSeverity.warning,
        'مفيش ذكر لسياسة الخصوصية',
        'المتجران بيطلبوا رابط سياسة خصوصية منشور قبل المراجعة.',
        'انشر صفحة سياسة الخصوصية وحط رابطها في README وفي '
            'بيانات المتجر وشاشة «عن التطبيق».',
        file: 'README.md',
      );
    }
    final String plist = files.entries
        .where((MapEntry<String, String> e) => e.key.contains('Info.plist'))
        .map((MapEntry<String, String> e) => e.value)
        .join('\n');
    for (final String p in permissions) {
      final String usageKey = sensitivePermissions[p] ?? '';
      if (usageKey.isNotEmpty && !plist.contains(usageKey)) {
        add(
          'privacy-strings',
          SukoonPublishSeverity.error,
          'نص خصوصية iOS ناقص: $usageKey',
          'الإذن $p معلن في أندرويد لكن iOS من غير '
              '$usageKey التطبيق بيقع وقت الطلب.',
          'ضيف $usageKey بنص عربي واضح في ios/Runner/Info.plist.',
        );
      }
    }
  }

  void _checkSecrets(Map<String, String> files, _AddFinding add) {
    final List<(RegExp, String)> patterns = <(RegExp, String)>[
      (RegExp(r'ghp_[A-Za-z0-9]{20,}'), 'توكن GitHub'),
      (RegExp(r'github_pat_[A-Za-z0-9_]{20,}'), 'توكن GitHub دقيق'),
      (RegExp(r'\bsk-[A-Za-z0-9]{20,}'), 'مفتاح API بصيغة sk-'),
      (RegExp(r'\bAKIA[A-Z0-9]{16}\b'), 'مفتاح AWS'),
      (RegExp(r'-----BEGIN [A-Z ]*PRIVATE KEY-----'), 'مفتاح خاص PEM'),
      (
        RegExp(
          r'''api[_-]?key\s*[:=]\s*['"][^'"]{8,}['"]''',
          caseSensitive: false,
        ),
        'قيمة api key مكتوبة في الكود',
      ),
      (
        RegExp(
          r'''password\s*[:=]\s*['"][^'"]{4,}['"]''',
          caseSensitive: false,
        ),
        'كلمة سر مكتوبة في الكود',
      ),
      (RegExp(r'Bearer\s+[A-Za-z0-9._-]{24,}'), 'توكن Bearer مكتوب في الكود'),
    ];
    for (final MapEntry<String, String> e in files.entries) {
      final List<String> lines = e.value.split('\n');
      for (int i = 0; i < lines.length; i++) {
        for (final (RegExp pattern, String what) in patterns) {
          if (pattern.hasMatch(lines[i])) {
            add(
              'secret-scan',
              SukoonPublishSeverity.error,
              'سر محتمل مكشوف: $what',
              'السطر ${i + 1} في ${e.key} شكله $what. أي سر '
                  'دخل ملف قابل للنشر يعتبر مكشوف خلاص.',
              'احذف السر من الملف، ودوّره (غيّره) عند مقدّم الخدمة، '
                  'وحمّله وقت التشغيل من مكان آمن بره الريبو.',
              file: e.key,
              line: i + 1,
            );
          }
        }
      }
    }
  }

  void _checkGitignore(Map<String, String> files, _AddFinding add) {
    final String ignore = files['.gitignore'] ?? '';
    if (ignore.isEmpty) return;
    final List<String> missing = <String>[
      if (!ignore.contains('.env')) '.env',
      if (!ignore.contains('keystore') && !ignore.contains('.jks'))
        'ملفات التوقيع keystore',
      if (!ignore.contains('build/')) 'build/',
    ];
    if (missing.isNotEmpty) {
      add(
        'gitignore-hygiene',
        SukoonPublishSeverity.warning,
        '.gitignore مش بيحجب: ${missing.join('، ')}',
        'من غير الحجب ده الأسرار ونواتج البناء ممكن تدخل الريبو '
            'بالغلط.',
        'ضيف الأنماط الناقصة لـ .gitignore قبل أول commit.',
        file: '.gitignore',
      );
    }
  }

  void _checkArabicCopy(Map<String, String> files, _AddFinding add) {
    final RegExp arabic = RegExp(r'[\u0600-\u06FF]');
    final String main = files['lib/main.dart'] ?? '';
    if (main.isNotEmpty && !arabic.hasMatch(main)) {
      add(
        'arabic-copy',
        SukoonPublishSeverity.warning,
        'مفيش نسخة عربية في lib/main.dart',
        'سكون عربي أولًا؛ تطبيق من غير أي نص عربي غالبًا ناسي '
            'الترجمة أو الاسم.',
        'ضيف اسم التطبيق والنصوص الأساسية بالعربي، وخلي الإنجليزي '
            'لغة تانية مش بديل.',
        file: 'lib/main.dart',
      );
    }
    final String readme = files['README.md'] ?? '';
    if (readme.isNotEmpty && !arabic.hasMatch(readme)) {
      add(
        'arabic-copy',
        SukoonPublishSeverity.info,
        'README من غير عربي',
        'التوثيق العربي بيخلي المشروع مفهوم لفريقك ومستخدمينك.',
        'ضيف قسم عربي في README بيشرح التشغيل والنشر.',
        file: 'README.md',
      );
    }
  }
}

// 5. Glass cards --------------------------------------------------------------

Widget _cardShell({required Widget child}) => Directionality(
  textDirection: TextDirection.rtl,
  child: Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: _ivory.withValues(alpha: 0.72),
      borderRadius: _petal(28),
      border: Border.all(color: _sage.withValues(alpha: 0.45)),
    ),
    child: child,
  ),
);

Widget _cardHeader(IconData icon, String title, String subtitle) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: <Widget>[
    Row(
      children: <Widget>[
        Icon(icon, size: 20, color: _deep),
        const SizedBox(width: 8),
        Expanded(
          child: Text(title, style: _style(15.5, FontWeight.w800, _island)),
        ),
        Container(
          width: 7,
          height: 7,
          decoration: const BoxDecoration(color: _gold, shape: BoxShape.circle),
        ),
      ],
    ),
    const SizedBox(height: 7),
    Text(subtitle, style: _style(13, FontWeight.w700, _deep)),
  ],
);

/// Frosted card for a generated project: recipe summary, file tree
/// with sizes, and a tap-to-preview of any file's text. The project
/// is generated by the caller — this widget never generates in build.
class SukoonProjectGenCard extends StatefulWidget {
  const SukoonProjectGenCard({
    super.key,
    required this.project,
    this.initialPreviewPath = 'pubspec.yaml',
    this.maxTreeRows = 12,
  });

  final SukoonGeneratedProject project;
  final String initialPreviewPath;
  final int maxTreeRows;

  @override
  State<SukoonProjectGenCard> createState() => _SukoonProjectGenCardState();
}

class _SukoonProjectGenCardState extends State<SukoonProjectGenCard> {
  late String _previewPath =
      widget.project.files.containsKey(widget.initialPreviewPath)
      ? widget.initialPreviewPath
      : widget.project.fileNames.first;

  @override
  Widget build(BuildContext context) {
    final SukoonGeneratedProject project = widget.project;
    final List<String> shown = project.fileNames
        .take(widget.maxTreeRows)
        .toList(growable: false);
    final String preview = project.textFile(_previewPath) ?? '';
    return _cardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _cardHeader(
            Icons.folder_open_rounded,
            'مولّد المشروع — ${project.spec.appNameAr}',
            '${project.files.length} ملف · '
                '${sukoonFormatBytesAr(project.totalBytes)} · '
                'سكون $sukoonProjectGenGitRef مثبّتة · '
                'بريست ${project.spec.preset.arabicLabel}',
          ),
          const SizedBox(height: 12),
          for (final String path in shown)
            GestureDetector(
              onTap: () => setState(() => _previewPath = path),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: <Widget>[
                    Icon(
                      path == _previewPath
                          ? Icons.description_rounded
                          : Icons.insert_drive_file_outlined,
                      size: 15,
                      color: path == _previewPath ? _gold : _deep,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        path,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.left,
                        style: _style(
                          12.5,
                          path == _previewPath
                              ? FontWeight.w800
                              : FontWeight.w600,
                          _island,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      sukoonFormatBytesAr(
                        utf8.encode(project.files[path]!).length,
                      ),
                      style: _style(11.5, FontWeight.w600, _deep),
                    ),
                  ],
                ),
              ),
            ),
          if (project.fileNames.length > shown.length)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'و${project.fileNames.length - shown.length} ملف كمان…',
                style: _style(12, FontWeight.w600, _deep),
              ),
            ),
          const SizedBox(height: 12),
          Container(
            constraints: const BoxConstraints(maxHeight: 220),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: _island, borderRadius: _petal(18)),
            child: SingleChildScrollView(
              child: SelectableText(
                preview,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontFamilyFallback: <String>['SukoonArabic', 'SukoonSans'],
                  fontSize: 11,
                  height: 1.45,
                  color: _ivory,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'معاينة $_previewPath — المشروع نصوص مولّدة؛ مجلدات المنصة '
            'من flutter create والبناء والتجربة عليك قبل النشر.',
            style: _style(12, FontWeight.w600, _deep),
          ),
        ],
      ),
    );
  }
}

/// Frosted card for a pre-publish report: score, verdict, severity
/// counts and the Arabic findings with their fixes.
class SukoonPrePublishCard extends StatelessWidget {
  const SukoonPrePublishCard({
    super.key,
    required this.report,
    this.maxFindings = 8,
  });

  final SukoonPrePublishReport report;
  final int maxFindings;

  Color _severityColor(SukoonPublishSeverity s) => switch (s) {
    SukoonPublishSeverity.error => _danger,
    SukoonPublishSeverity.warning => _gold,
    SukoonPublishSeverity.info => _sage,
  };

  IconData _severityIcon(SukoonPublishSeverity s) => switch (s) {
    SukoonPublishSeverity.error => Icons.error_rounded,
    SukoonPublishSeverity.warning => Icons.warning_amber_rounded,
    SukoonPublishSeverity.info => Icons.info_outline_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final List<SukoonPublishFinding> shown = report.findings
        .take(maxFindings)
        .toList(growable: false);
    return _cardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _cardHeader(
            Icons.fact_check_rounded,
            'فحص ما قبل النشر',
            report.summaryAr,
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(
                  color: _island,
                  borderRadius: _petal(24),
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      '${report.score}',
                      style: _style(26, FontWeight.w800, _ivory, height: 1),
                    ),
                    Text(
                      'من 100',
                      style: _style(10.5, FontWeight.w700, _sage, height: 1.2),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    for (final SukoonPublishSeverity s
                        in SukoonPublishSeverity.values)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              _severityIcon(s),
                              size: 16,
                              color: _severityColor(s),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${s.labelAr}: ${report.countOf(s)}',
                              style: _style(13, FontWeight.w700, _island),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      report.readyToPublish
                          ? 'جاهز للإرسال للمراجعة — بعد بناء وتجربة حقيقية.'
                          : 'لسه مش جاهز — صلّح الأخطاء المانعة الأول.',
                      style: _style(12.5, FontWeight.w800, _deep),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (shown.isEmpty) ...<Widget>[
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                const Icon(Icons.verified_rounded, size: 18, color: _deep),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    'مفيش ملاحظات خالص — المشروع نضيف على الفحص النصي.',
                    style: _style(13, FontWeight.w700, _island),
                  ),
                ),
              ],
            ),
          ],
          for (final SukoonPublishFinding f in shown) ...<Widget>[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _ivory.withValues(alpha: 0.85),
                borderRadius: _petal(18),
                border: Border.all(
                  color: _severityColor(f.severity).withValues(alpha: 0.55),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        _severityIcon(f.severity),
                        size: 16,
                        color: _severityColor(f.severity),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          f.titleAr,
                          style: _style(13.5, FontWeight.w800, _island),
                        ),
                      ),
                      if (f.file != null)
                        Text(
                          f.line == null ? f.file! : '${f.file}:${f.line}',
                          textDirection: TextDirection.ltr,
                          style: _style(11, FontWeight.w600, _deep),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(f.detailAr, style: _style(12.5, FontWeight.w600, _deep)),
                  const SizedBox(height: 5),
                  Text(
                    'الإصلاح: ${f.fixAr}',
                    style: _style(12.5, FontWeight.w700, _island),
                  ),
                ],
              ),
            ),
          ],
          if (report.findings.length > shown.length)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'و${report.findings.length - shown.length} ملاحظة كمان '
                'في التقرير الكامل…',
                style: _style(12, FontWeight.w600, _deep),
              ),
            ),
        ],
      ),
    );
  }
}
