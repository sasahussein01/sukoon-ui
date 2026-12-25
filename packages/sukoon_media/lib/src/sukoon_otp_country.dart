// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// OTP field (pinput) + country picker (built-in curated Arab+world
// list — deliberately no country_picker dependency: ~55 entries cover
// Sukoon's audience, search is instant, and nothing extra ships).

import 'package:flutter/material.dart' as fm;
import 'package:material_ui/material_ui.dart' as mui;
import 'package:pinput/pinput.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

/// تطبيع رمز OTP — normalize Arabic-Indic digits to Latin (pure, tested).
String sukoonNormalizeOtp(String input) {
  return input
      .replaceAllMapped(RegExp(r'[٠-٩۰-۹]'), (Match m) {
        final int code = m.group(0)!.codeUnitAt(0);
        return (code >= 0x06F0 ? code - 0x06F0 : code - 0x0660).toString();
      })
      .replaceAll(RegExp(r'[^0-9]'), '');
}

/// هل الرمز مكتمل؟ — complete numeric OTP check (pure, tested).
bool sukoonIsValidOtp(String input, {int length = 6}) =>
    sukoonNormalizeOtp(input).length == length;

/// حقل رمز التحقق — Sukoon OTP field (pinput under the hood).
///
/// Petal-rounded boxes, seed-colored focus ring, SMS autofill hint,
/// digits always LTR (even in RTL screens), Arabic-Indic input is
/// normalized before [onCompleted]/[onChanged] fire.
class SukoonOtpField extends StatelessWidget {
  const SukoonOtpField({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onCompleted,
    this.onChanged,
    this.errorText,
    this.obscureText = false,
    this.autofocus = false,
    this.enabled = true,
  });

  final int length;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onCompleted;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final bool obscureText;
  final bool autofocus;
  final bool enabled;

  PinTheme _theme(
    BuildContext context, {
    required Color border,
    required Color fill,
    double borderWidth = 1.2,
  }) {
    return PinTheme(
      width: 52,
      height: 60,
      textStyle: (context.textTheme.headlineSmall ?? const TextStyle())
          .copyWith(fontWeight: FontWeight.w700),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(SukoonRadius.md),
        border: Border.all(color: border, width: borderWidth),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    // pinput 7 is built on material_ui and checks for *its* Material
    // ancestor — neither Flutter's nor Sukoon's fork satisfies it.
    return mui.Material(
      type: mui.MaterialType.transparency,
      child: Localizations(
        locale: Localizations.localeOf(context),
        delegates: const <LocalizationsDelegate<dynamic>>[
          mui.GlobalMaterialLocalizations.delegate,
          mui.DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Pinput(
            length: length,
            controller: controller,
            focusNode: focusNode,
            autofocus: autofocus,
            enabled: enabled,
            obscureText: obscureText,
            forceErrorState: errorText != null,
            errorText: errorText,
            keyboardType: TextInputType.number,
            autofillHints: const <String>[AutofillHints.oneTimeCode],
            separatorBuilder: (int index) =>
                const SizedBox(width: SukoonSpacing.xs),
            defaultPinTheme: _theme(
              context,
              border: colors.outlineVariant,
              fill: colors.surfaceContainerHighest.withValues(alpha: 0.5),
            ),
            focusedPinTheme: _theme(
              context,
              border: colors.primary,
              fill: colors.surface,
              borderWidth: 2,
            ),
            submittedPinTheme: _theme(
              context,
              border: colors.primaryContainer,
              fill: colors.primaryContainer.withValues(alpha: 0.45),
            ),
            errorPinTheme: _theme(
              context,
              border: colors.error,
              fill: colors.errorContainer.withValues(alpha: 0.4),
              borderWidth: 1.6,
            ),
            onChanged: (String value) =>
                onChanged?.call(sukoonNormalizeOtp(value)),
            onCompleted: (String value) =>
                onCompleted?.call(sukoonNormalizeOtp(value)),
          ),
        ),
      ),
    );
  }
}

/// دولة — one curated country entry.
class SukoonCountry {
  const SukoonCountry({
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.dialCode,
  });

  /// ISO 3166-1 alpha-2, e.g. `EG`.
  final String code;
  final String nameAr;
  final String nameEn;

  /// With leading `+`, e.g. `+20`.
  final String dialCode;

  /// Flag emoji derived from the ISO code (regional indicators).
  String get flag => code
      .toUpperCase()
      .codeUnits
      .map((int c) => String.fromCharCode(0x1F1E6 + c - 0x41))
      .join();

  bool matches(String query) {
    final String q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return nameAr.contains(query.trim()) ||
        nameEn.toLowerCase().contains(q) ||
        code.toLowerCase() == q ||
        dialCode.contains(q) ||
        dialCode.replaceAll('+', '').startsWith(q.replaceAll('+', ''));
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonCountry && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'SukoonCountry($code $dialCode)';
}

/// قائمة دول سكون — curated countries: all 22 Arab League states first
/// (Egypt first — Sukoon's home), then major world countries.
abstract final class SukoonCountries {
  static const List<SukoonCountry> all = <SukoonCountry>[
    SukoonCountry(code: 'EG', nameAr: 'مصر', nameEn: 'Egypt', dialCode: '+20'),
    SukoonCountry(
      code: 'SA',
      nameAr: 'السعودية',
      nameEn: 'Saudi Arabia',
      dialCode: '+966',
    ),
    SukoonCountry(
      code: 'AE',
      nameAr: 'الإمارات',
      nameEn: 'UAE',
      dialCode: '+971',
    ),
    SukoonCountry(
      code: 'KW',
      nameAr: 'الكويت',
      nameEn: 'Kuwait',
      dialCode: '+965',
    ),
    SukoonCountry(code: 'QA', nameAr: 'قطر', nameEn: 'Qatar', dialCode: '+974'),
    SukoonCountry(
      code: 'BH',
      nameAr: 'البحرين',
      nameEn: 'Bahrain',
      dialCode: '+973',
    ),
    SukoonCountry(
      code: 'OM',
      nameAr: 'عُمان',
      nameEn: 'Oman',
      dialCode: '+968',
    ),
    SukoonCountry(
      code: 'JO',
      nameAr: 'الأردن',
      nameEn: 'Jordan',
      dialCode: '+962',
    ),
    SukoonCountry(
      code: 'LB',
      nameAr: 'لبنان',
      nameEn: 'Lebanon',
      dialCode: '+961',
    ),
    SukoonCountry(
      code: 'SY',
      nameAr: 'سوريا',
      nameEn: 'Syria',
      dialCode: '+963',
    ),
    SukoonCountry(
      code: 'IQ',
      nameAr: 'العراق',
      nameEn: 'Iraq',
      dialCode: '+964',
    ),
    SukoonCountry(
      code: 'PS',
      nameAr: 'فلسطين',
      nameEn: 'Palestine',
      dialCode: '+970',
    ),
    SukoonCountry(
      code: 'YE',
      nameAr: 'اليمن',
      nameEn: 'Yemen',
      dialCode: '+967',
    ),
    SukoonCountry(
      code: 'LY',
      nameAr: 'ليبيا',
      nameEn: 'Libya',
      dialCode: '+218',
    ),
    SukoonCountry(
      code: 'TN',
      nameAr: 'تونس',
      nameEn: 'Tunisia',
      dialCode: '+216',
    ),
    SukoonCountry(
      code: 'DZ',
      nameAr: 'الجزائر',
      nameEn: 'Algeria',
      dialCode: '+213',
    ),
    SukoonCountry(
      code: 'MA',
      nameAr: 'المغرب',
      nameEn: 'Morocco',
      dialCode: '+212',
    ),
    SukoonCountry(
      code: 'SD',
      nameAr: 'السودان',
      nameEn: 'Sudan',
      dialCode: '+249',
    ),
    SukoonCountry(
      code: 'MR',
      nameAr: 'موريتانيا',
      nameEn: 'Mauritania',
      dialCode: '+222',
    ),
    SukoonCountry(
      code: 'SO',
      nameAr: 'الصومال',
      nameEn: 'Somalia',
      dialCode: '+252',
    ),
    SukoonCountry(
      code: 'DJ',
      nameAr: 'جيبوتي',
      nameEn: 'Djibouti',
      dialCode: '+253',
    ),
    SukoonCountry(
      code: 'KM',
      nameAr: 'جزر القمر',
      nameEn: 'Comoros',
      dialCode: '+269',
    ),
    SukoonCountry(
      code: 'US',
      nameAr: 'أمريكا',
      nameEn: 'United States',
      dialCode: '+1',
    ),
    SukoonCountry(
      code: 'GB',
      nameAr: 'بريطانيا',
      nameEn: 'United Kingdom',
      dialCode: '+44',
    ),
    SukoonCountry(
      code: 'DE',
      nameAr: 'ألمانيا',
      nameEn: 'Germany',
      dialCode: '+49',
    ),
    SukoonCountry(
      code: 'FR',
      nameAr: 'فرنسا',
      nameEn: 'France',
      dialCode: '+33',
    ),
    SukoonCountry(
      code: 'IT',
      nameAr: 'إيطاليا',
      nameEn: 'Italy',
      dialCode: '+39',
    ),
    SukoonCountry(
      code: 'ES',
      nameAr: 'إسبانيا',
      nameEn: 'Spain',
      dialCode: '+34',
    ),
    SukoonCountry(
      code: 'NL',
      nameAr: 'هولندا',
      nameEn: 'Netherlands',
      dialCode: '+31',
    ),
    SukoonCountry(
      code: 'SE',
      nameAr: 'السويد',
      nameEn: 'Sweden',
      dialCode: '+46',
    ),
    SukoonCountry(
      code: 'CH',
      nameAr: 'سويسرا',
      nameEn: 'Switzerland',
      dialCode: '+41',
    ),
    SukoonCountry(
      code: 'TR',
      nameAr: 'تركيا',
      nameEn: 'Turkey',
      dialCode: '+90',
    ),
    SukoonCountry(
      code: 'RU',
      nameAr: 'روسيا',
      nameEn: 'Russia',
      dialCode: '+7',
    ),
    SukoonCountry(
      code: 'UA',
      nameAr: 'أوكرانيا',
      nameEn: 'Ukraine',
      dialCode: '+380',
    ),
    SukoonCountry(
      code: 'IN',
      nameAr: 'الهند',
      nameEn: 'India',
      dialCode: '+91',
    ),
    SukoonCountry(
      code: 'PK',
      nameAr: 'باكستان',
      nameEn: 'Pakistan',
      dialCode: '+92',
    ),
    SukoonCountry(
      code: 'BD',
      nameAr: 'بنغلاديش',
      nameEn: 'Bangladesh',
      dialCode: '+880',
    ),
    SukoonCountry(
      code: 'ID',
      nameAr: 'إندونيسيا',
      nameEn: 'Indonesia',
      dialCode: '+62',
    ),
    SukoonCountry(
      code: 'MY',
      nameAr: 'ماليزيا',
      nameEn: 'Malaysia',
      dialCode: '+60',
    ),
    SukoonCountry(
      code: 'CN',
      nameAr: 'الصين',
      nameEn: 'China',
      dialCode: '+86',
    ),
    SukoonCountry(
      code: 'JP',
      nameAr: 'اليابان',
      nameEn: 'Japan',
      dialCode: '+81',
    ),
    SukoonCountry(
      code: 'KR',
      nameAr: 'كوريا الجنوبية',
      nameEn: 'South Korea',
      dialCode: '+82',
    ),
    SukoonCountry(
      code: 'AU',
      nameAr: 'أستراليا',
      nameEn: 'Australia',
      dialCode: '+61',
    ),
    SukoonCountry(code: 'CA', nameAr: 'كندا', nameEn: 'Canada', dialCode: '+1'),
    SukoonCountry(
      code: 'BR',
      nameAr: 'البرازيل',
      nameEn: 'Brazil',
      dialCode: '+55',
    ),
    SukoonCountry(
      code: 'MX',
      nameAr: 'المكسيك',
      nameEn: 'Mexico',
      dialCode: '+52',
    ),
    SukoonCountry(
      code: 'ZA',
      nameAr: 'جنوب أفريقيا',
      nameEn: 'South Africa',
      dialCode: '+27',
    ),
    SukoonCountry(
      code: 'NG',
      nameAr: 'نيجيريا',
      nameEn: 'Nigeria',
      dialCode: '+234',
    ),
    SukoonCountry(
      code: 'KE',
      nameAr: 'كينيا',
      nameEn: 'Kenya',
      dialCode: '+254',
    ),
    SukoonCountry(
      code: 'GR',
      nameAr: 'اليونان',
      nameEn: 'Greece',
      dialCode: '+30',
    ),
    SukoonCountry(
      code: 'CY',
      nameAr: 'قبرص',
      nameEn: 'Cyprus',
      dialCode: '+357',
    ),
    SukoonCountry(
      code: 'MT',
      nameAr: 'مالطا',
      nameEn: 'Malta',
      dialCode: '+356',
    ),
  ];

  static const SukoonCountry egypt = SukoonCountry(
    code: 'EG',
    nameAr: 'مصر',
    nameEn: 'Egypt',
    dialCode: '+20',
  );

  /// Search by Arabic/English name, ISO code or dial code (pure, tested).
  static List<SukoonCountry> search(String query) =>
      all.where((SukoonCountry c) => c.matches(query)).toList();

  /// By ISO code, Egypt on unknown (never throws).
  static SukoonCountry byCode(String code) => all.firstWhere(
    (SukoonCountry c) => c.code == code.toUpperCase(),
    orElse: () => egypt,
  );
}

/// منتقي دولة — searchable bottom-sheet country picker.
/// Returns null when dismissed.
Future<SukoonCountry?> showSukoonCountryPicker(
  BuildContext context, {
  SukoonCountry? selected,
  String title = 'اختر الدولة',
}) {
  return showModalBottomSheet<SukoonCountry>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext context) =>
        _CountryPickerSheet(selected: selected, title: title),
  );
}

class _CountryPickerSheet extends StatefulWidget {
  const _CountryPickerSheet({required this.title, this.selected});
  final String title;
  final SukoonCountry? selected;

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final List<SukoonCountry> results = SukoonCountries.search(_query);
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: SukoonSpacing.lg),
              child: Row(
                children: <Widget>[
                  Text(widget.title, style: context.textTheme.titleLarge),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'إغلاق',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(SukoonSpacing.md),
              child: TextField(
                autofocus: false,
                decoration: const InputDecoration(
                  hintText: 'ابحث بالاسم أو رمز الدولة…',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
                onChanged: (String value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? const Center(child: Text('لا نتائج بهدوء'))
                  : ListView.builder(
                      itemCount: results.length,
                      itemBuilder: (BuildContext context, int index) {
                        final SukoonCountry country = results[index];
                        final bool isSelected = country == widget.selected;
                        return ListTile(
                          leading: Text(
                            country.flag,
                            style: const TextStyle(fontSize: 26),
                          ),
                          title: Text(country.nameAr),
                          subtitle: Text(country.nameEn),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                country.dialCode,
                                textDirection: TextDirection.ltr,
                                style: context.textTheme.bodyMedium?.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                              if (isSelected) ...<Widget>[
                                const SizedBox(width: SukoonSpacing.xs),
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: context.colors.primary,
                                ),
                              ],
                            ],
                          ),
                          onTap: () => Navigator.of(context).pop(country),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// حقل منتقي دولة — tappable field showing flag + dial code, opens
/// [showSukoonCountryPicker]. Pair with a phone TextField.
class SukoonCountryPickerField extends StatelessWidget {
  const SukoonCountryPickerField({
    super.key,
    required this.country,
    required this.onChanged,
    this.label = 'الدولة',
  });

  final SukoonCountry country;
  final ValueChanged<SukoonCountry> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label: ${country.nameAr} ${country.dialCode}',
      child: fm.Material(
        type: fm.MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(SukoonRadius.md),
          onTap: () async {
            final SukoonCountry? picked = await showSukoonCountryPicker(
              context,
              selected: country,
            );
            if (picked != null) onChanged(picked);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: SukoonSpacing.md,
              vertical: SukoonSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerHighest.withValues(
                alpha: 0.5,
              ),
              borderRadius: BorderRadius.circular(SukoonRadius.md),
              border: Border.all(color: context.colors.outlineVariant),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(country.flag, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: SukoonSpacing.xs),
                Text(
                  country.dialCode,
                  textDirection: TextDirection.ltr,
                  style: context.textTheme.titleSmall,
                ),
                const Icon(Icons.expand_more_rounded, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
