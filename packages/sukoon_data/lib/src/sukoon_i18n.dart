// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// i18n helper built on easy_localization (chosen over slang: runtime
// JSON, zero codegen/build_runner, hot-reloadable translations, and a
// tiny API — slang's type safety is nice but needs a build step for
// every string change, which fights Sukoon's "just run it" ethos).
//
// Setup:
//   1. Put ar.json / en.json in assets/translations/ (sample below:
//      sukoonSampleTranslationsJson('ar')) and declare the folder in
//      your pubspec flutter.assets.
//   2. await SukoonI18n.ensureInitialized(); in main().
//   3. runApp(SukoonI18n.wrap(child: MyApp()));
//   4. In MaterialApp/SukoonApp pass:
//        localizationsDelegates: context.localizationDelegates,
//        supportedLocales: context.supportedLocales,
//        locale: context.locale,
//      (from package:easy_localization — re-exported below).
//   5. Translate with 'wallet.balance'.tr() or context.sukoonTr(...).

import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

export 'package:easy_localization/easy_localization.dart'
    show
        BuildContextEasyLocalizationExtension,
        EasyLocalization,
        StringTranslateExtension,
        TextTranslateExtension;

/// ترجمات سكون — Sukoon i18n wiring (Arabic first, English fallback).
abstract final class SukoonI18n {
  static const Locale arabic = Locale('ar');
  static const Locale english = Locale('en');
  static const List<Locale> supportedLocales = <Locale>[arabic, english];

  /// Call once in `main()` before `runApp`.
  static Future<void> ensureInitialized() =>
      EasyLocalization.ensureInitialized();

  /// Wrap the app with easy_localization, Sukoon defaults:
  /// Arabic start/fallback, language-code files (`ar.json`, `en.json`),
  /// fallback translations on (a missing Arabic key shows English
  /// instead of the raw key).
  static Widget wrap({
    required Widget child,
    String path = 'assets/translations',
    Locale startLocale = arabic,
    List<Locale> locales = supportedLocales,
  }) {
    return EasyLocalization(
      supportedLocales: locales,
      path: path,
      fallbackLocale: arabic,
      startLocale: startLocale,
      useOnlyLangCode: true,
      useFallbackTranslations: true,
      child: child,
    );
  }

  /// Sample translation tree (ar/en, identical key sets — unit-tested).
  /// Copy into `assets/translations/ar.json` + `en.json` and grow it.
  static const Map<String, Map<String, Object>> sampleTranslations =
      <String, Map<String, Object>>{
        'ar': <String, Object>{
          'app': <String, Object>{
            'title': 'سكون',
            'tagline': 'هدوء يليق بيومك',
          },
          'common': <String, Object>{
            'retry': 'حاول مرة أخرى',
            'loading': 'جارٍ التحميل بهدوء…',
            'empty': 'لا شيء هنا بعد',
            'error': 'حدث خطأ بهدوء',
            'save': 'حفظ',
            'cancel': 'إلغاء',
            'search': 'ابحث…',
          },
          'wallet': <String, Object>{
            'balance': 'الرصيد',
            'send': 'إرسال',
            'request': 'طلب',
            'topUp': 'شحن',
            'greeting': 'أهلًا، {name}',
          },
          'auth': <String, Object>{
            'otpTitle': 'رمز التحقق',
            'otpHint': 'أدخل الرمز المكوّن من {count} أرقام',
          },
        },
        'en': <String, Object>{
          'app': <String, Object>{
            'title': 'Sukoon',
            'tagline': 'Calm that fits your day',
          },
          'common': <String, Object>{
            'retry': 'Try again',
            'loading': 'Loading calmly…',
            'empty': 'Nothing here yet',
            'error': 'Something went wrong, calmly',
            'save': 'Save',
            'cancel': 'Cancel',
            'search': 'Search…',
          },
          'wallet': <String, Object>{
            'balance': 'Balance',
            'send': 'Send',
            'request': 'Request',
            'topUp': 'Top up',
            'greeting': 'Hello, {name}',
          },
          'auth': <String, Object>{
            'otpTitle': 'Verification code',
            'otpHint': 'Enter the {count}-digit code',
          },
        },
      };

  /// Pretty JSON for `assets/translations/<lang>.json` from the sample.
  static String sampleTranslationsJson(String languageCode) {
    final Map<String, Object> tree =
        sampleTranslations[languageCode] ?? sampleTranslations['ar']!;
    return const JsonEncoder.withIndent('  ').convert(tree);
  }

  /// Flattened dotted keys of a translation tree (parity checks/tests).
  static Set<String> flattenedKeys(Map<String, Object> tree) {
    final Set<String> keys = <String>{};
    void walk(Map<String, Object> node, String prefix) {
      node.forEach((String key, Object value) {
        final String path = prefix.isEmpty ? key : '$prefix.$key';
        if (value is Map<String, Object>) {
          walk(value, path);
        } else {
          keys.add(path);
        }
      });
    }

    walk(tree, '');
    return keys;
  }
}

/// ترجمة من السياق — translate from context with named args.
extension SukoonTrContext on BuildContext {
  /// `context.sukoonTr('wallet.greeting', namedArgs: {'name': 'سارة'})`
  String sukoonTr(
    String key, {
    Map<String, String>? namedArgs,
    List<String>? args,
  }) => key.tr(namedArgs: namedArgs, args: args);

  /// Whether the active locale is Arabic (RTL layouts, digit choice).
  bool get isArabic => locale.languageCode == 'ar';
}

/// مبدّل لغة هادئ — calm عربي / EN segmented toggle.
///
/// Requires the [SukoonI18n.wrap] ancestor; guarded (no-op + disabled
/// look) when easy_localization is not in the tree.
class SukoonLocaleToggle extends StatelessWidget {
  const SukoonLocaleToggle({super.key, this.onChanged});

  final ValueChanged<Locale>? onChanged;

  @override
  Widget build(BuildContext context) {
    Locale current = SukoonI18n.arabic;
    bool available = true;
    try {
      current = context.locale;
    } catch (_) {
      available = false;
    }
    final ColorScheme colors = context.colors;
    Widget segment(Locale locale, String label) {
      final bool selected = current.languageCode == locale.languageCode;
      return Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(SukoonRadius.pill),
          onTap: !available || selected
              ? null
              : () async {
                  await context.setLocale(locale);
                  onChanged?.call(locale);
                },
          child: AnimatedContainer(
            duration: SukoonMotion.quick,
            padding: const EdgeInsets.symmetric(
              horizontal: SukoonSpacing.md,
              vertical: SukoonSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: selected ? colors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(SukoonRadius.pill),
            ),
            child: Text(
              label,
              style: context.textTheme.labelLarge?.copyWith(
                color: selected ? colors.onPrimary : colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(SukoonRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          segment(SukoonI18n.arabic, 'عربي'),
          segment(SukoonI18n.english, 'EN'),
        ],
      ),
    );
  }
}
