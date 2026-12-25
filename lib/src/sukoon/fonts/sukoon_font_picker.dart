// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// SukoonFontPicker — منتقي خطوط سكون: search + category chips + live
// Arabic/Latin preview of every bundled open-licensed family, plus the
// special «آيفون (نظامي/مشابه)» entry (Apple system font on Apple
// platforms, open Inter + IBM Plex Sans Arabic elsewhere; SF Pro is
// proprietary and is never bundled). Arabic RTL first, calm luxury cards
// with the golden seed dot marking the selection.

import 'package:flutter/widgets.dart';

import '../../choice_chip.dart';
import '../../colors.dart';
import '../../color_scheme.dart';
import '../../icons.dart';
import '../../ink_well.dart';
import '../../input_decorator.dart';
import '../../material.dart';
import '../../text_field.dart';
import '../../text_theme.dart';
import '../../input_border.dart';
import '../app/sukoon_app.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';
import 'sukoon_fonts.dart';

/// Font picker: search field, category chips (الكل / عربي / لاتيني / عرض /
/// أحادي) and a scrollable list of preview cards.
///
/// [selectedId] is a [SukoonFontInfo.id] or [SukoonFonts.iphoneId];
/// [onChanged] reports the newly picked id — apply it with
/// [SukoonFontTheme.apply] / [SukoonFontTheme.applyPairing] (see
/// [SukoonFontExport.dartCode] for copy-paste code).
///
/// ```dart
/// SukoonFontPicker(
///   selectedId: _fontId,
///   onChanged: (String id) => setState(() => _fontId = id),
/// )
/// ```
class SukoonFontPicker extends StatefulWidget {
  const SukoonFontPicker({
    super.key,
    required this.selectedId,
    required this.onChanged,
    this.showIphoneEntry = true,
    this.maxHeight = 520,
    this.searchHint = 'ابحث عن خط… Cairo / القاهرة',
  });

  /// Currently selected font id (or [SukoonFonts.iphoneId]).
  final String selectedId;

  /// Called with the picked font id (or [SukoonFonts.iphoneId]).
  final ValueChanged<String> onChanged;

  /// Show the «آيفون (نظامي/مشابه)» entry at the top of the list.
  final bool showIphoneEntry;

  /// Height cap for the scrolling list.
  final double maxHeight;

  /// Search field hint.
  final String searchHint;

  @override
  State<SukoonFontPicker> createState() => _SukoonFontPickerState();
}

class _SukoonFontPickerState extends State<SukoonFontPicker> {
  String _query = '';
  SukoonFontCategory? _category;

  bool get _showIphone {
    if (!widget.showIphoneEntry) return false;
    if (_category != null) return false;
    final String q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return 'iphone'.contains(q) ||
        'آيفون'.contains(_query.trim()) ||
        'ايفون'.contains(_query.trim()) ||
        'نظامي'.contains(_query.trim()) ||
        'sf'.contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final List<SukoonFontInfo> fonts = SukoonFonts.search(
      _query,
      category: _category,
    );
    return Material(
      color: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            key: const ValueKey<String>('sukoon-font-search'),
            onChanged: (String value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: widget.searchHint,
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: scheme.surfaceContainerLow,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(SukoonRadius.md),
                borderSide: BorderSide(color: scheme.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(SukoonRadius.md),
                borderSide: BorderSide(color: scheme.outlineVariant),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(SukoonRadius.md),
                borderSide: BorderSide(color: scheme.primary, width: 1.6),
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                _chip(context, null, 'الكل'),
                for (final SukoonFontCategory category
                    in SukoonFontCategory.values)
                  _chip(context, category, category.arabicLabel),
              ],
            ),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: widget.maxHeight),
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              children: <Widget>[
                if (_showIphone) _iphoneCard(context),
                for (final SukoonFontInfo font in fonts)
                  _fontCard(context, font),
                if (fonts.isEmpty && !_showIphone)
                  Padding(
                    padding: const EdgeInsets.all(SukoonSpacing.lg),
                    child: Text(
                      'لا خطوط مطابقة — جرّب اسمًا آخر',
                      textAlign: TextAlign.center,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(
    BuildContext context,
    SukoonFontCategory? category,
    String label,
  ) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: SukoonSpacing.xs),
      child: ChoiceChip(
        label: Text(label),
        selected: _category == category,
        onSelected: (_) => setState(() => _category = category),
      ),
    );
  }

  Widget _iphoneCard(BuildContext context) {
    final SukoonFontPairing pairing = SukoonFonts.iphoneLike;
    final TextStyle preview = TextStyle(
      fontFamily: SukoonFonts.iphonePrimaryFamily,
      fontFamilyFallback: SukoonFonts.iphoneFallback,
      fontSize: 20,
      height: 1.35,
      letterSpacing: pairing.displayLetterSpacing,
    );
    return _card(
      context,
      id: SukoonFonts.iphoneId,
      title: pairing.nameAr,
      subtitle: '${pairing.nameEn} · ${pairing.descriptionAr}',
      previewStyle: preview,
      sampleAr: SukoonFonts.sampleArabic,
      sampleEn: SukoonFonts.sampleLatin,
      badge: 'نظامي',
    );
  }

  Widget _fontCard(BuildContext context, SukoonFontInfo font) {
    return _card(
      context,
      id: font.id,
      title: '${font.arabicName} · ${font.displayName}',
      subtitle:
          '${font.category.arabicLabel} · ${font.license} · '
          'أوزان ${font.weights.join('، ')} — ${font.descriptionAr}',
      previewStyle: font.previewStyle(),
      sampleAr: font.sampleAr,
      sampleEn: font.sampleEn,
      badge: font.isVariable ? 'متغير' : null,
    );
  }

  Widget _card(
    BuildContext context, {
    required String id,
    required String title,
    required String subtitle,
    required TextStyle previewStyle,
    required String sampleAr,
    required String sampleEn,
    String? badge,
  }) {
    final ColorScheme scheme = context.colors;
    final TextTheme text = context.textTheme;
    final bool selected = widget.selectedId == id;
    return Padding(
      padding: const EdgeInsets.only(bottom: SukoonSpacing.sm),
      child: Material(
        color: selected
            ? scheme.primaryContainer.withValues(alpha: 0.55)
            : scheme.surfaceContainerLow,
        shape: SukoonPetalBorder(
          radius: SukoonRadius.md,
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 1.6 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey<String>('sukoon-font-$id'),
          onTap: () => widget.onChanged(id),
          child: Padding(
            padding: const EdgeInsets.all(SukoonSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    // Golden seed dot = the Sukoon signature mark.
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: selected
                            ? SukoonColors.lightSeed
                            : scheme.outlineVariant,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: SukoonSpacing.sm),
                    Expanded(
                      child: Text(
                        title,
                        style: text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (badge != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(
                            SukoonRadius.pill,
                          ),
                        ),
                        child: Text(
                          badge,
                          style: text.labelSmall?.copyWith(
                            color: scheme.onSecondaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    if (selected) ...<Widget>[
                      const SizedBox(width: SukoonSpacing.xs),
                      Icon(Icons.check_circle, size: 20, color: scheme.primary),
                    ],
                  ],
                ),
                const SizedBox(height: SukoonSpacing.xs),
                Text(
                  subtitle,
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: SukoonSpacing.sm),
                Text(sampleAr, style: previewStyle),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      sampleEn,
                      style: previewStyle.copyWith(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
