// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Fonts — خطوط سكون: a bundled, open-licensed type library.
//
// Every family here ships inside the package (assets/fonts/, registered in
// pubspec.yaml) under the SIL Open Font License 1.1; the license text of
// each family lives in assets/fonts/licenses/. No network fetch, no
// google_fonts dependency, works offline in an APK.
//
// The "iPhone" entry is special: Apple SF Pro / SF Arabic are proprietary
// and are NEVER bundled or downloaded by Sukoon. On Apple platforms the
// iphoneLike pairing names the *system* font (which the OS itself
// provides, legally) and everywhere else it falls back to the closest
// open metrics: Inter (Latin) + IBM Plex Sans Arabic / Readex Pro
// (Arabic). See docs/FONTS.md.

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../text_theme.dart';
import '../../theme_data.dart';
import '../sukoon_tokens.dart';

/// Category of a bundled Sukoon font family.
enum SukoonFontCategory {
  /// Arabic-first text families (also carry Latin glyphs).
  arabic('عربي', 'Arabic'),

  /// Latin text families (pair with an Arabic family for RTL).
  latin('لاتيني', 'Latin'),

  /// Display / headline families, Arabic or Latin.
  display('عرض', 'Display'),

  /// Monospace families for code, numbers and tabular data.
  mono('أحادي', 'Mono');

  const SukoonFontCategory(this.arabicLabel, this.englishLabel);

  /// Arabic chip label used by [SukoonFontPicker] (in the picker file).
  final String arabicLabel;

  /// English label.
  final String englishLabel;
}

/// Metadata for one bundled, open-licensed font family.
@immutable
class SukoonFontInfo {
  const SukoonFontInfo({
    required this.id,
    required this.family,
    required this.displayName,
    required this.arabicName,
    required this.category,
    required this.supportsArabic,
    required this.weights,
    required this.assets,
    required this.licenseAsset,
    required this.descriptionAr,
    this.supportsLatin = true,
    this.isVariable = false,
    this.license = 'SIL OFL 1.1',
    this.sampleAr = SukoonFonts.sampleArabic,
    this.sampleEn = SukoonFonts.sampleLatin,
  });

  /// Stable id, e.g. `cairo`, `readex-pro`, `jetbrains-mono`.
  final String id;

  /// Flutter font family name registered in pubspec.yaml, e.g. `SukoonCairo`.
  final String family;

  /// Latin display name, e.g. `Readex Pro`.
  final String displayName;

  /// Arabic display name, e.g. `ريدكس برو`.
  final String arabicName;

  /// Picker category.
  final SukoonFontCategory category;

  /// Whether the family contains Arabic glyphs.
  final bool supportsArabic;

  /// Whether the family contains Latin glyphs.
  final bool supportsLatin;

  /// Registered weights (100–900) in pubspec.yaml.
  final List<int> weights;

  /// Bundled TTF asset paths (relative to the package root).
  final List<String> assets;

  /// License text asset, e.g. `assets/fonts/licenses/Cairo.txt`.
  final String licenseAsset;

  /// One-line Arabic description for pickers and docs.
  final String descriptionAr;

  /// True when [assets] is a single variable-font TTF.
  final bool isVariable;

  /// License name. Every bundled family is SIL OFL 1.1.
  final String license;

  /// Arabic preview sample.
  final String sampleAr;

  /// Latin preview sample.
  final String sampleEn;

  /// A [TextStyle] previewing this family, with the complementary Sukoon
  /// default as fallback so mixed Arabic/Latin samples always render.
  TextStyle previewStyle({double fontSize = 20, FontWeight? fontWeight}) {
    return TextStyle(
      fontFamily: 'packages/sukoon_ui/$family',
      fontFamilyFallback: supportsArabic
          ? const <String>['packages/sukoon_ui/${SukoonType.latinFamily}']
          : const <String>[
              'packages/sukoon_ui/${SukoonType.arabicFamily}',
              'packages/sukoon_ui/${SukoonType.latinFamily}',
            ],
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: 1.35,
    );
  }

  @override
  bool operator ==(Object other) => other is SukoonFontInfo && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'SukoonFontInfo($id, $family)';
}

/// A curated display + body (+ mono) font combination.
@immutable
class SukoonFontPairing {
  const SukoonFontPairing({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.displayFontId,
    required this.bodyFontId,
    required this.descriptionAr,
    this.monoFontId = 'jetbrains-mono',
    this.displayLetterSpacing = 0,
    this.bodyLetterSpacing = 0,
    this.bodyHeight = 1.55,
    this.useSystemFontFirst = false,
  });

  /// Stable id, e.g. `luxury`, `iphone-like`.
  final String id;

  /// Arabic name, e.g. `فاخر هادئ`.
  final String nameAr;

  /// English name, e.g. `Luxury`.
  final String nameEn;

  /// [SukoonFontInfo.id] for display/headline/title styles.
  final String displayFontId;

  /// [SukoonFontInfo.id] for body/label styles.
  final String bodyFontId;

  /// [SukoonFontInfo.id] for code/tabular styles.
  final String monoFontId;

  /// One-line Arabic description.
  final String descriptionAr;

  /// Tracking for display styles. Kept 0 for Arabic display fonts —
  /// letter-spacing breaks Arabic letter joining.
  final double displayLetterSpacing;

  /// Tracking for body styles (0 for Arabic safety).
  final double bodyLetterSpacing;

  /// Body line-height multiplier.
  final double bodyHeight;

  /// iPhone pairing only: name the Apple *system* font first so iOS/macOS
  /// render the real SF (provided by the OS, never bundled), while other
  /// platforms fall through to the open Inter + IBM Plex Sans Arabic stack.
  final bool useSystemFontFirst;

  /// Resolved display font metadata.
  SukoonFontInfo get displayFont => SukoonFonts.byId(displayFontId)!;

  /// Resolved body font metadata.
  SukoonFontInfo get bodyFont => SukoonFonts.byId(bodyFontId)!;

  /// Resolved mono font metadata.
  SukoonFontInfo get monoFont => SukoonFonts.byId(monoFontId)!;

  @override
  String toString() => 'SukoonFontPairing($id)';
}

/// Registry of every bundled Sukoon font + curated pairings.
///
/// ```dart
/// final cairo = SukoonFonts.byId('cairo')!;
/// final theme = SukoonFontTheme.apply(SukoonTheme.light(), font: cairo);
/// // or a whole pairing:
/// final royal = SukoonFontTheme.applyPairing(
///   SukoonTheme.dark(), SukoonFonts.royal);
/// ```
abstract final class SukoonFonts {
  /// Arabic preview sample used across the picker and docs.
  static const String sampleArabic = 'سكون هادئ ١٢٣';

  /// Latin preview sample used across the picker and docs.
  static const String sampleLatin = 'Sukoon 123';

  /// Id of the special picker entry «آيفون (نظامي/مشابه)». It is not a
  /// bundled family — see [iphoneLike].
  static const String iphoneId = 'iphone-like';

  /// Apple system-font names, named (never bundled) so Apple platforms use
  /// the OS-provided SF Pro / SF Arabic legally. On Android/web these
  /// names simply miss and Flutter falls through to the open stack.
  static const List<String> appleSystemFallback = <String>[
    '.SF UI Text',
    'SF Pro Text',
    'SF Arabic',
  ];

  /// Full iPhone-like fallback chain: Apple system first, then the open
  /// closest alternative (IBM Plex Sans Arabic + Inter, Readex Pro next).
  /// Primary family for the iPhone look on THIS platform: the real Apple
  /// system font on iOS/macOS (provided by the OS, never bundled), the
  /// closest open stack elsewhere. Naming an unknown family first breaks
  /// glyph fallback on some engines, so non-Apple platforms lead with the
  /// bundled open fonts and keep SF names in the fallback chain.
  static String get iphonePrimaryFamily =>
      (defaultTargetPlatform == TargetPlatform.iOS ||
              defaultTargetPlatform == TargetPlatform.macOS)
          ? appleSystemFallback.first
          : 'packages/sukoon_ui/${SukoonType.arabicFamily}';

  static const List<String> iphoneFallback = <String>[
    ...appleSystemFallback,
    'packages/sukoon_ui/${SukoonType.arabicFamily}',
    'packages/sukoon_ui/${SukoonType.latinFamily}',
    'packages/sukoon_ui/SukoonReadexPro',
  ];

  /// Every bundled family, Arabic first, then display, Latin and mono.
  static const List<SukoonFontInfo> all = <SukoonFontInfo>[
    // — Arabic text —
    SukoonFontInfo(
      id: 'ibm-plex-sans-arabic',
      family: SukoonType.arabicFamily,
      displayName: 'IBM Plex Sans Arabic',
      arabicName: 'آي بي إم بلكس عربي',
      category: SukoonFontCategory.arabic,
      supportsArabic: true,
      weights: <int>[300, 400, 500, 600, 700],
      assets: <String>[
        'assets/fonts/IBMPlexSansArabic-Light.ttf',
        'assets/fonts/IBMPlexSansArabic-Regular.ttf',
        'assets/fonts/IBMPlexSansArabic-Medium.ttf',
        'assets/fonts/IBMPlexSansArabic-SemiBold.ttf',
        'assets/fonts/IBMPlexSansArabic-Bold.ttf',
      ],
      licenseAsset: 'assets/fonts/licenses/IBMPlexSansArabic.txt',
      descriptionAr: 'الافتراضي في سكون — هادئ وواضح للنصوص العربية الطويلة.',
    ),
    SukoonFontInfo(
      id: 'cairo',
      family: 'SukoonCairo',
      displayName: 'Cairo',
      arabicName: 'القاهرة',
      category: SukoonFontCategory.arabic,
      supportsArabic: true,
      weights: <int>[300, 400, 500, 600, 700, 800],
      assets: <String>['assets/fonts/Cairo-Variable.ttf'],
      licenseAsset: 'assets/fonts/licenses/Cairo.txt',
      descriptionAr: 'هندسي عصري بأوزان كثيرة — واجهات وعناوين جريئة.',
      isVariable: true,
    ),
    SukoonFontInfo(
      id: 'tajawal',
      family: 'SukoonTajawal',
      displayName: 'Tajawal',
      arabicName: 'تجوال',
      category: SukoonFontCategory.arabic,
      supportsArabic: true,
      weights: <int>[400, 500, 700],
      assets: <String>[
        'assets/fonts/Tajawal-Regular.ttf',
        'assets/fonts/Tajawal-Medium.ttf',
        'assets/fonts/Tajawal-Bold.ttf',
      ],
      licenseAsset: 'assets/fonts/licenses/Tajawal.txt',
      descriptionAr: 'نظيف وخفيف — نصوص واجهات عربية يومية.',
    ),
    SukoonFontInfo(
      id: 'almarai',
      family: 'SukoonAlmarai',
      displayName: 'Almarai',
      arabicName: 'المراعي',
      category: SukoonFontCategory.arabic,
      supportsArabic: true,
      weights: <int>[400, 700],
      assets: <String>[
        'assets/fonts/Almarai-Regular.ttf',
        'assets/fonts/Almarai-Bold.ttf',
      ],
      licenseAsset: 'assets/fonts/licenses/Almarai.txt',
      descriptionAr: 'مقروئية عالية في الأحجام الصغيرة — تطبيقات ومحتوى.',
    ),
    SukoonFontInfo(
      id: 'rubik',
      family: 'SukoonRubik',
      displayName: 'Rubik',
      arabicName: 'روبيك',
      category: SukoonFontCategory.arabic,
      supportsArabic: true,
      weights: <int>[400, 500, 600, 700],
      assets: <String>['assets/fonts/Rubik-Variable.ttf'],
      licenseAsset: 'assets/fonts/licenses/Rubik.txt',
      descriptionAr: 'زوايا ناعمة وودود — عربي ولاتيني متناسقان.',
      isVariable: true,
    ),
    SukoonFontInfo(
      id: 'readex-pro',
      family: 'SukoonReadexPro',
      displayName: 'Readex Pro',
      arabicName: 'ريدكس برو',
      category: SukoonFontCategory.arabic,
      supportsArabic: true,
      weights: <int>[300, 400, 500, 600, 700],
      assets: <String>['assets/fonts/ReadexPro-Variable.ttf'],
      licenseAsset: 'assets/fonts/licenses/ReadexPro.txt',
      descriptionAr:
          'مصمم لسرعة القراءة — أقرب بديل مفتوح لإحساس آيفون عربيًا.',
      isVariable: true,
    ),
    // — Arabic display —
    SukoonFontInfo(
      id: 'el-messiri',
      family: 'SukoonElMessiri',
      displayName: 'El Messiri',
      arabicName: 'المسيري',
      category: SukoonFontCategory.display,
      supportsArabic: true,
      weights: <int>[400, 500, 600, 700],
      assets: <String>['assets/fonts/ElMessiri-Variable.ttf'],
      licenseAsset: 'assets/fonts/licenses/ElMessiri.txt',
      descriptionAr: 'أنيق بلمسة كلاسيكية — عناوين فاخرة وهادئة.',
      isVariable: true,
    ),
    SukoonFontInfo(
      id: 'changa',
      family: 'SukoonChanga',
      displayName: 'Changa',
      arabicName: 'تشانغا',
      category: SukoonFontCategory.display,
      supportsArabic: true,
      weights: <int>[300, 400, 500, 600, 700],
      assets: <String>['assets/fonts/Changa-Variable.ttf'],
      licenseAsset: 'assets/fonts/licenses/Changa.txt',
      descriptionAr: 'مضغوط وقوي — عناوين رياضية وتقنية.',
      isVariable: true,
    ),
    SukoonFontInfo(
      id: 'lemonada',
      family: 'SukoonLemonada',
      displayName: 'Lemonada',
      arabicName: 'ليمونادة',
      category: SukoonFontCategory.display,
      supportsArabic: true,
      weights: <int>[300, 400, 500, 600, 700],
      assets: <String>['assets/fonts/Lemonada-Variable.ttf'],
      licenseAsset: 'assets/fonts/licenses/Lemonada.txt',
      descriptionAr: 'منحنٍ وناعم — علامات ودودة وواجهات مرحة راقية.',
      isVariable: true,
    ),
    SukoonFontInfo(
      id: 'amiri',
      family: 'SukoonAmiri',
      displayName: 'Amiri',
      arabicName: 'أميري',
      category: SukoonFontCategory.display,
      supportsArabic: true,
      weights: <int>[400, 700],
      assets: <String>[
        'assets/fonts/Amiri-Regular.ttf',
        'assets/fonts/Amiri-Bold.ttf',
      ],
      licenseAsset: 'assets/fonts/licenses/Amiri.txt',
      descriptionAr: 'نسخ كلاسيكي فخم — نصوص أدبية ودينية وعناوين ملكية.',
    ),
    SukoonFontInfo(
      id: 'aref-ruqaa',
      family: 'SukoonArefRuqaa',
      displayName: 'Aref Ruqaa',
      arabicName: 'عارف رقعة',
      category: SukoonFontCategory.display,
      supportsArabic: true,
      weights: <int>[400, 700],
      assets: <String>[
        'assets/fonts/ArefRuqaa-Regular.ttf',
        'assets/fonts/ArefRuqaa-Bold.ttf',
      ],
      licenseAsset: 'assets/fonts/licenses/ArefRuqaa.txt',
      descriptionAr: 'رقعة خطية مميزة — شعارات وعناوين تراثية.',
    ),
    // — Latin —
    SukoonFontInfo(
      id: 'inter',
      family: SukoonType.latinFamily,
      displayName: 'Inter',
      arabicName: 'إنتر',
      category: SukoonFontCategory.latin,
      supportsArabic: false,
      weights: <int>[400, 500, 600, 700, 800],
      assets: <String>['assets/fonts/Inter-Variable.ttf'],
      licenseAsset: 'assets/fonts/licenses/Inter.txt',
      descriptionAr: 'الافتراضي اللاتيني في سكون — أقرب مقاييس مفتوحة لـ SF.',
      isVariable: true,
    ),
    SukoonFontInfo(
      id: 'manrope',
      family: 'SukoonManrope',
      displayName: 'Manrope',
      arabicName: 'مانروب',
      category: SukoonFontCategory.latin,
      supportsArabic: false,
      weights: <int>[400, 500, 600, 700, 800],
      assets: <String>['assets/fonts/Manrope-Variable.ttf'],
      licenseAsset: 'assets/fonts/licenses/Manrope.txt',
      descriptionAr: 'هندسي دافئ — واجهات منتجات عصرية.',
      isVariable: true,
    ),
    SukoonFontInfo(
      id: 'plus-jakarta-sans',
      family: 'SukoonPlusJakartaSans',
      displayName: 'Plus Jakarta Sans',
      arabicName: 'بلس جاكرتا',
      category: SukoonFontCategory.latin,
      supportsArabic: false,
      weights: <int>[400, 500, 600, 700, 800],
      assets: <String>['assets/fonts/PlusJakartaSans-Variable.ttf'],
      licenseAsset: 'assets/fonts/licenses/PlusJakartaSans.txt',
      descriptionAr: 'حيوي ومتوازن — عناوين ونصوص لاتينية.',
      isVariable: true,
    ),
    SukoonFontInfo(
      id: 'space-grotesk',
      family: 'SukoonSpaceGrotesk',
      displayName: 'Space Grotesk',
      arabicName: 'سبيس غروتسك',
      category: SukoonFontCategory.latin,
      supportsArabic: false,
      weights: <int>[300, 400, 500, 600, 700],
      assets: <String>['assets/fonts/SpaceGrotesk-Variable.ttf'],
      licenseAsset: 'assets/fonts/licenses/SpaceGrotesk.txt',
      descriptionAr: 'تقني مستقبلي — منتجات رقمية وأرقام مميزة.',
      isVariable: true,
    ),
    SukoonFontInfo(
      id: 'poppins',
      family: 'SukoonPoppins',
      displayName: 'Poppins',
      arabicName: 'بوبينز',
      category: SukoonFontCategory.latin,
      supportsArabic: false,
      weights: <int>[400, 500, 700],
      assets: <String>[
        'assets/fonts/Poppins-Regular.ttf',
        'assets/fonts/Poppins-Medium.ttf',
        'assets/fonts/Poppins-Bold.ttf',
      ],
      licenseAsset: 'assets/fonts/licenses/Poppins.txt',
      descriptionAr: 'دائري هندسي — علامات ودودة وعناوين لاتينية.',
    ),
    SukoonFontInfo(
      id: 'montserrat',
      family: 'SukoonMontserrat',
      displayName: 'Montserrat',
      arabicName: 'مونتسرات',
      category: SukoonFontCategory.latin,
      supportsArabic: false,
      weights: <int>[400, 500, 600, 700, 800],
      assets: <String>['assets/fonts/Montserrat-Variable.ttf'],
      licenseAsset: 'assets/fonts/licenses/Montserrat.txt',
      descriptionAr: 'كلاسيكي واثق — عناوين كبيرة وهويات.',
      isVariable: true,
    ),
    // — Latin display —
    SukoonFontInfo(
      id: 'playfair-display',
      family: 'SukoonPlayfairDisplay',
      displayName: 'Playfair Display',
      arabicName: 'بلايفير',
      category: SukoonFontCategory.display,
      supportsArabic: false,
      weights: <int>[400, 500, 600, 700, 800],
      assets: <String>['assets/fonts/PlayfairDisplay-Variable.ttf'],
      licenseAsset: 'assets/fonts/licenses/PlayfairDisplay.txt',
      descriptionAr: 'سيريف تحريري فاخر — مجلات وعناوين لاتينية راقية.',
      isVariable: true,
    ),
    // — Mono —
    SukoonFontInfo(
      id: 'jetbrains-mono',
      family: 'SukoonJetBrainsMono',
      displayName: 'JetBrains Mono',
      arabicName: 'جيت برينز مونو',
      category: SukoonFontCategory.mono,
      supportsArabic: false,
      weights: <int>[400, 500, 600, 700],
      assets: <String>['assets/fonts/JetBrainsMono-Variable.ttf'],
      licenseAsset: 'assets/fonts/licenses/JetBrainsMono.txt',
      descriptionAr: 'أحادي المسافة للكود والأرقام الجدولية.',
      isVariable: true,
      sampleEn: 'Sukoon 123 {}',
    ),
    SukoonFontInfo(
      id: 'fira-code',
      family: 'SukoonFiraCode',
      displayName: 'Fira Code',
      arabicName: 'فيرا كود',
      category: SukoonFontCategory.mono,
      supportsArabic: false,
      weights: <int>[300, 400, 500, 600, 700],
      assets: <String>['assets/fonts/FiraCode-Variable.ttf'],
      licenseAsset: 'assets/fonts/licenses/FiraCode.txt',
      descriptionAr: 'أحادي مع روابط برمجية (ligatures) للكود.',
      isVariable: true,
      sampleEn: 'Sukoon 123 =>',
    ),
  ];

  /// Look up by [SukoonFontInfo.id]; null for unknown ids and for
  /// [iphoneId] (a system-font pairing, not a bundled family).
  static SukoonFontInfo? byId(String id) {
    for (final SukoonFontInfo font in all) {
      if (font.id == id) return font;
    }
    return null;
  }

  /// Look up by pubspec family name, e.g. `SukoonCairo`.
  static SukoonFontInfo? byFamily(String family) {
    for (final SukoonFontInfo font in all) {
      if (font.family == family) return font;
    }
    return null;
  }

  /// Families in one [category], registry order.
  static List<SukoonFontInfo> byCategory(SukoonFontCategory category) =>
      all.where((SukoonFontInfo f) => f.category == category).toList();

  /// Families that can render Arabic.
  static List<SukoonFontInfo> get arabicFonts =>
      all.where((SukoonFontInfo f) => f.supportsArabic).toList();

  /// Case-insensitive search over id, Latin/Arabic names and description,
  /// optionally restricted to [category].
  static List<SukoonFontInfo> search(
    String query, {
    SukoonFontCategory? category,
  }) {
    final String q = query.trim().toLowerCase();
    return all.where((SukoonFontInfo f) {
      if (category != null && f.category != category) return false;
      if (q.isEmpty) return true;
      return f.id.contains(q) ||
          f.displayName.toLowerCase().contains(q) ||
          f.arabicName.contains(query.trim()) ||
          f.descriptionAr.contains(query.trim());
    }).toList();
  }

  // — Curated pairings —

  /// Luxury: El Messiri headlines over calm Tajawal text.
  static const SukoonFontPairing luxury = SukoonFontPairing(
    id: 'luxury',
    nameAr: 'فاخر هادئ',
    nameEn: 'Luxury',
    displayFontId: 'el-messiri',
    bodyFontId: 'tajawal',
    descriptionAr: 'عناوين المسيري الأنيقة فوق نص تجوال الهادئ.',
    bodyHeight: 1.6,
  );

  /// Editorial: Playfair Display (Latin) / Amiri (Arabic) over IBM Plex.
  static const SukoonFontPairing editorial = SukoonFontPairing(
    id: 'editorial',
    nameAr: 'تحريري',
    nameEn: 'Editorial',
    displayFontId: 'playfair-display',
    bodyFontId: 'ibm-plex-sans-arabic',
    descriptionAr: 'بلايفير للاتيني وأميري عبر الاحتياطي للعربي، ونص بلكس.',
    displayLetterSpacing: -0.3,
    bodyHeight: 1.65,
  );

  /// Tech: Space Grotesk + Readex Pro + JetBrains Mono.
  static const SukoonFontPairing tech = SukoonFontPairing(
    id: 'tech',
    nameAr: 'تقني',
    nameEn: 'Tech',
    displayFontId: 'space-grotesk',
    bodyFontId: 'readex-pro',
    monoFontId: 'jetbrains-mono',
    descriptionAr: 'سبيس غروتسك للعناوين وريدكس برو للنص العربي السريع.',
    displayLetterSpacing: -0.4,
  );

  /// Soft: Lemonada + Rubik, rounded and friendly.
  static const SukoonFontPairing soft = SukoonFontPairing(
    id: 'soft',
    nameAr: 'ناعم ودود',
    nameEn: 'Soft',
    displayFontId: 'lemonada',
    bodyFontId: 'rubik',
    descriptionAr: 'ليمونادة المنحنية فوق روبيك الناعم.',
    bodyHeight: 1.6,
  );

  /// Royal: Aref Ruqaa calligraphy over Amiri Naskh.
  static const SukoonFontPairing royal = SukoonFontPairing(
    id: 'royal',
    nameAr: 'ملكي تراثي',
    nameEn: 'Royal',
    displayFontId: 'aref-ruqaa',
    bodyFontId: 'amiri',
    descriptionAr: 'رقعة عارف للعناوين ونسخ أميري للنصوص الفخمة.',
    bodyHeight: 1.8,
  );

  /// iPhone-like: real Apple system font on Apple platforms (named, never
  /// bundled — SF Pro is proprietary), open Inter + IBM Plex Sans Arabic
  /// (Readex Pro in the chain) with SF-tuned metrics everywhere else.
  static const SukoonFontPairing iphoneLike = SukoonFontPairing(
    id: iphoneId,
    nameAr: 'آيفون (نظامي/مشابه)',
    nameEn: 'iPhone (system / alike)',
    displayFontId: 'inter',
    bodyFontId: 'ibm-plex-sans-arabic',
    descriptionAr:
        'على أجهزة آبل: خط النظام الحقيقي. غيرها: إنتر + بلكس عربي '
        'بمقاييس مضبوطة على إحساس آيفون. لا يُضمَّن SF أبدًا.',
    displayLetterSpacing: -0.4,
    bodyHeight: 1.5,
    useSystemFontFirst: true,
  );

  /// All curated pairings, iPhone-like last.
  static const List<SukoonFontPairing> pairings = <SukoonFontPairing>[
    luxury,
    editorial,
    tech,
    soft,
    royal,
    iphoneLike,
  ];

  /// Look up a pairing by id.
  static SukoonFontPairing? pairingById(String id) {
    for (final SukoonFontPairing pairing in pairings) {
      if (pairing.id == id) return pairing;
    }
    return null;
  }
}

/// Applies a Sukoon font or pairing to a [ThemeData] / [TextTheme].
///
/// Arabic safety: letter-spacing is only applied to Latin display styles;
/// Arabic styles always get 0 tracking so letters keep joining.
abstract final class SukoonFontTheme {
  /// Fallback chain for [font]: the complementary Sukoon default, so an
  /// Arabic family still renders Latin (and vice versa).
  static List<String> fallbackFor(SukoonFontInfo font) => font.supportsArabic
      ? const <String>['packages/sukoon_ui/${SukoonType.latinFamily}']
      : const <String>[
          'packages/sukoon_ui/${SukoonType.arabicFamily}',
          'packages/sukoon_ui/${SukoonType.latinFamily}',
        ];

  /// Restyle [base] so every style uses [font] (display and body alike).
  static TextTheme textTheme(TextTheme base, SukoonFontInfo font) {
    TextStyle? restyle(TextStyle? style) => style?.copyWith(
      fontFamily: 'packages/sukoon_ui/${font.family}',
      fontFamilyFallback: fallbackFor(font),
      // Arabic must not be tracked; Latin keeps the theme's tracking.
      letterSpacing: font.supportsArabic ? 0 : style.letterSpacing,
    );
    return _map(base, restyle);
  }

  /// Restyle [base] with a [pairing]: display/headline/title from the
  /// display font, body/label from the body font. For
  /// [SukoonFonts.iphoneLike] the Apple system font is named first.
  static TextTheme pairingTextTheme(TextTheme base, SukoonFontPairing pairing) {
    final SukoonFontInfo display = pairing.displayFont;
    final SukoonFontInfo body = pairing.bodyFont;
    TextStyle? displayStyle(TextStyle? style) {
      if (style == null) return null;
      if (pairing.useSystemFontFirst) {
        return style.copyWith(
          fontFamily: SukoonFonts.iphonePrimaryFamily,
          fontFamilyFallback: SukoonFonts.iphoneFallback,
          letterSpacing: pairing.displayLetterSpacing,
        );
      }
      // Editorial: Latin display font, Arabic falls back to Amiri.
      final List<String> fallback = display.supportsArabic
          ? fallbackFor(display)
          : <String>[
              if (pairing.id == 'editorial') 'packages/sukoon_ui/SukoonAmiri',
              ...fallbackFor(display),
            ];
      return style.copyWith(
        fontFamily: 'packages/sukoon_ui/${display.family}',
        fontFamilyFallback: fallback,
        letterSpacing: display.supportsArabic
            ? 0
            : pairing.displayLetterSpacing,
      );
    }

    TextStyle? bodyStyle(TextStyle? style) {
      if (style == null) return null;
      if (pairing.useSystemFontFirst) {
        return style.copyWith(
          fontFamily: SukoonFonts.iphonePrimaryFamily,
          fontFamilyFallback: SukoonFonts.iphoneFallback,
          letterSpacing: 0,
          height: pairing.bodyHeight,
        );
      }
      return style.copyWith(
        fontFamily: 'packages/sukoon_ui/${body.family}',
        fontFamilyFallback: fallbackFor(body),
        letterSpacing: body.supportsArabic ? 0 : pairing.bodyLetterSpacing,
        height: pairing.bodyHeight,
      );
    }

    return TextTheme(
      displayLarge: displayStyle(base.displayLarge),
      displayMedium: displayStyle(base.displayMedium),
      displaySmall: displayStyle(base.displaySmall),
      headlineLarge: displayStyle(base.headlineLarge),
      headlineMedium: displayStyle(base.headlineMedium),
      headlineSmall: displayStyle(base.headlineSmall),
      titleLarge: displayStyle(base.titleLarge),
      titleMedium: bodyStyle(base.titleMedium),
      titleSmall: bodyStyle(base.titleSmall),
      bodyLarge: bodyStyle(base.bodyLarge),
      bodyMedium: bodyStyle(base.bodyMedium),
      bodySmall: bodyStyle(base.bodySmall),
      labelLarge: bodyStyle(base.labelLarge),
      labelMedium: bodyStyle(base.labelMedium),
      labelSmall: bodyStyle(base.labelSmall),
    );
  }

  /// [theme] with [font] applied to its text theme.
  ///
  /// ```dart
  /// MaterialApp(
  ///   theme: SukoonFontTheme.apply(
  ///     SukoonTheme.light(), font: SukoonFonts.byId('cairo')!),
  /// )
  /// ```
  static ThemeData apply(ThemeData theme, {required SukoonFontInfo font}) {
    return theme.copyWith(textTheme: textTheme(theme.textTheme, font));
  }

  /// [theme] with a whole [pairing] applied (incl. the iPhone pairing).
  static ThemeData applyPairing(ThemeData theme, SukoonFontPairing pairing) {
    return theme.copyWith(
      textTheme: pairingTextTheme(theme.textTheme, pairing),
    );
  }

  /// Mono [TextStyle] for code/tabular numbers from [pairing] (or the
  /// default JetBrains Mono), Arabic-safe via the default fallback.
  static TextStyle monoStyle({
    SukoonFontPairing? pairing,
    double fontSize = 13.5,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
  }) {
    final SukoonFontInfo mono =
        pairing?.monoFont ?? SukoonFonts.byId('jetbrains-mono')!;
    return TextStyle(
      fontFamily: 'packages/sukoon_ui/${mono.family}',
      fontFamilyFallback: fallbackFor(mono),
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: 1.45,
      color: color,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
  }

  static TextTheme _map(TextTheme base, TextStyle? Function(TextStyle?) f) {
    return TextTheme(
      displayLarge: f(base.displayLarge),
      displayMedium: f(base.displayMedium),
      displaySmall: f(base.displaySmall),
      headlineLarge: f(base.headlineLarge),
      headlineMedium: f(base.headlineMedium),
      headlineSmall: f(base.headlineSmall),
      titleLarge: f(base.titleLarge),
      titleMedium: f(base.titleMedium),
      titleSmall: f(base.titleSmall),
      bodyLarge: f(base.bodyLarge),
      bodyMedium: f(base.bodyMedium),
      bodySmall: f(base.bodySmall),
      labelLarge: f(base.labelLarge),
      labelMedium: f(base.labelMedium),
      labelSmall: f(base.labelSmall),
    );
  }
}

/// Copy-paste code snippets for a chosen font / pairing (Studio export).
abstract final class SukoonFontExport {
  /// Dart snippet applying [fontId] (a font id or [SukoonFonts.iphoneId]).
  static String dartCode(String fontId) {
    if (fontId == SukoonFonts.iphoneId) {
      return '''
// Sukoon Fonts — آيفون (نظامي/مشابه): SF is Apple-proprietary and is
// never bundled; Apple platforms use the OS system font, others fall
// back to open Inter + IBM Plex Sans Arabic.
MaterialApp(
  theme: SukoonFontTheme.applyPairing(
    SukoonTheme.light(), SukoonFonts.iphoneLike),
  darkTheme: SukoonFontTheme.applyPairing(
    SukoonTheme.dark(), SukoonFonts.iphoneLike),
)''';
    }
    final SukoonFontInfo? font = SukoonFonts.byId(fontId);
    final SukoonFontPairing? pairing = SukoonFonts.pairingById(fontId);
    if (pairing != null && font == null) {
      return '''
// Sukoon Fonts — pairing: ${pairing.nameEn} (${pairing.nameAr})
MaterialApp(
  theme: SukoonFontTheme.applyPairing(
    SukoonTheme.light(), SukoonFonts.pairingById('${pairing.id}')!),
  darkTheme: SukoonFontTheme.applyPairing(
    SukoonTheme.dark(), SukoonFonts.pairingById('${pairing.id}')!),
)''';
    }
    if (font == null) return '// Sukoon Fonts: unknown font id "$fontId"';
    return '''
// Sukoon Fonts — ${font.displayName} (${font.arabicName}), ${font.license},
// bundled in sukoon_ui; no extra pubspec entry needed in your app.
MaterialApp(
  theme: SukoonFontTheme.apply(
    SukoonTheme.light(), font: SukoonFonts.byId('${font.id}')!),
  darkTheme: SukoonFontTheme.apply(
    SukoonTheme.dark(), font: SukoonFonts.byId('${font.id}')!),
)

// …or a single style:
Text('سكون هادئ', style: TextStyle(fontFamily: '${font.family}'))''';
  }

  /// CSS variables snippet for the web package (`--sk-font-*`).
  static String cssVariables(String fontId) {
    if (fontId == SukoonFonts.iphoneId) {
      return ":root { --sk-font-family: -apple-system, 'SF Pro Text', "
          "'SF Arabic', 'IBM Plex Sans Arabic', Inter, system-ui, "
          'sans-serif; }';
    }
    final SukoonFontInfo? font = SukoonFonts.byId(fontId);
    if (font == null) return '/* Sukoon Fonts: unknown font id "$fontId" */';
    final String fallback = font.supportsArabic
        ? "'IBM Plex Sans Arabic', Inter, sans-serif"
        : "Inter, 'IBM Plex Sans Arabic', sans-serif";
    return ":root { --sk-font-family: '${font.displayName}', $fallback; }";
  }
}
