// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v17 — shareable island/glass recipe gallery.
///
/// A recipe is a small JSON document describing one island state on one
/// glass theme. Recipes can be copied, shared as text, pasted back in,
/// and rendered live in the gallery — so a design someone loves in one
/// app travels to another in a single paste. Built-in recipes cover
/// music, delivery, focus, prayer, charging and agent work, all calm:
/// black island, gold seed, no glow.
library;

import 'dart:convert';

import 'package:flutter/material.dart' show Icons;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter/widgets.dart';

import '../glass/sukoon_glass_tokens.dart';
import 'sukoon_theme_studio_v17.dart';

/// One shareable island + glass recipe.
@immutable
class SukoonShareableRecipe {
  const SukoonShareableRecipe({
    required this.id,
    required this.title,
    required this.subtitle,
    this.icon = 'seed',
    this.progress,
    this.theme = const SukoonThemeRecipe(),
    this.author = 'سكون',
  });

  final String id;
  final String title;
  final String subtitle;

  /// Icon key: seed, music, delivery, focus, prayer, charge, agent.
  final String icon;

  /// Optional 0–1 progress shown as a quiet ring/bar.
  final double? progress;

  final SukoonThemeRecipe theme;
  final String author;

  Map<String, Object?> toJson() => <String, Object?>{
    'sukoonRecipe': 17,
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'icon': icon,
    'progress': progress,
    'author': author,
    'theme': theme.toJson(),
  };

  /// Compact shareable text (single-line JSON).
  String encode() => jsonEncode(toJson());

  /// Parse a shared recipe; returns null on anything malformed so a
  /// bad paste never crashes the gallery.
  static SukoonShareableRecipe? tryDecode(String text) {
    try {
      final Object? raw = jsonDecode(text.trim());
      if (raw is! Map<String, Object?>) return null;
      if (raw['sukoonRecipe'] != 17) return null;
      final Object? themeRaw = raw['theme'];
      return SukoonShareableRecipe(
        id: raw['id'] as String? ?? 'shared',
        title: raw['title'] as String? ?? 'وصفة مشتركة',
        subtitle: raw['subtitle'] as String? ?? '',
        icon: raw['icon'] as String? ?? 'seed',
        progress: (raw['progress'] as num?)?.toDouble().clamp(0.0, 1.0),
        author: raw['author'] as String? ?? 'مشاركة',
        theme: themeRaw is Map<String, Object?>
            ? SukoonThemeRecipe.fromJson(themeRaw)
            : const SukoonThemeRecipe(),
      );
    } catch (_) {
      return null;
    }
  }

  IconData get iconData => switch (icon) {
    'music' => Icons.music_note_rounded,
    'delivery' => Icons.delivery_dining_rounded,
    'focus' => Icons.spa_rounded,
    'prayer' => Icons.nightlight_round,
    'charge' => Icons.bolt_rounded,
    'agent' => Icons.auto_awesome_rounded,
    _ => Icons.eco_rounded,
  };
}

/// Built-in calm recipes shipped with the library.
abstract final class SukoonRecipeGalleryData {
  static const List<SukoonShareableRecipe> builtIn = <SukoonShareableRecipe>[
    SukoonShareableRecipe(
      id: 'music-calm',
      title: 'ليالي هادئة',
      subtitle: 'يُشغَّل الآن • قائمة سكون',
      icon: 'music',
      progress: 0.42,
    ),
    SukoonShareableRecipe(
      id: 'delivery-live',
      title: 'طلبك في الطريق',
      subtitle: 'يصل خلال ١٢ دقيقة',
      icon: 'delivery',
      progress: 0.68,
      theme: SukoonThemeRecipe(
        name: 'زيتوني ليلي',
        seed: SukoonGlassColors.olive,
        backdrop: Color(0xFF23281E),
        dark: true,
      ),
    ),
    SukoonShareableRecipe(
      id: 'focus-seed',
      title: 'جلسة تركيز',
      subtitle: 'باقي ٢٤ دقيقة من الهدوء',
      icon: 'focus',
      progress: 0.6,
    ),
    SukoonShareableRecipe(
      id: 'prayer-quiet',
      title: 'المغرب بعد قليل',
      subtitle: 'تبقّى ١٨ دقيقة',
      icon: 'prayer',
      theme: SukoonThemeRecipe(
        name: 'ليلي هادئ',
        seed: Color(0xFF4A6B6B),
        backdrop: Color(0xFF1B2226),
        dark: true,
      ),
    ),
    SukoonShareableRecipe(
      id: 'charge-soft',
      title: 'يُشحن بهدوء',
      subtitle: '٨٢٪ • يكفي يومك',
      icon: 'charge',
      progress: 0.82,
    ),
    SukoonShareableRecipe(
      id: 'agent-working',
      title: 'الوكيل يعمل',
      subtitle: 'يبني شاشتك الزجاجية…',
      icon: 'agent',
      progress: 0.86,
    ),
  ];
}

/// Live preview of one recipe: island on its theme backdrop.
class SukoonRecipePreview extends StatelessWidget {
  const SukoonRecipePreview({super.key, required this.recipe});

  final SukoonShareableRecipe recipe;

  @override
  Widget build(BuildContext context) {
    final SukoonThemeRecipe t = recipe.theme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: t.backdrop,
        borderRadius: sukoonGlassPetalRadius(24, Directionality.of(context)),
        border: Border.all(
          color: const Color(0xFF000000).withValues(alpha: 0.06),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 320),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: t.island,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(recipe.iconData, size: 18, color: t.accent),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          recipe.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: SukoonGlassColors.inkDark,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                        ),
                        Text(
                          recipe.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: SukoonGlassColors.inkDark.withValues(
                              alpha: 0.62,
                            ),
                            fontSize: 11.5,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (recipe.progress != null) ...<Widget>[
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 26,
                      height: 26,
                      child: CustomPaint(
                        painter: _RingPainter(
                          progress: recipe.progress!,
                          color: t.accent,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              SukoonGlassSeed(size: 6, color: t.accent),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  '${t.name} • بواسطة ${recipe.author}',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: sukoonGlassMutedInk(t.dark),
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset centre = size.center(Offset.zero);
    final double radius = size.shortestSide / 2 - 2;
    final Paint track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.18);
    final Paint arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawCircle(centre, radius, track);
    canvas.drawArc(
      Rect.fromCircle(center: centre, radius: radius),
      -1.5708,
      6.2832 * progress.clamp(0.0, 1.0),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color;
}

/// The gallery: built-in + shared recipes, copy/share and paste-import.
class SukoonRecipeGallery extends StatefulWidget {
  const SukoonRecipeGallery({
    super.key,
    this.recipes = SukoonRecipeGalleryData.builtIn,
    this.onApply,
  });

  final List<SukoonShareableRecipe> recipes;
  final ValueChanged<SukoonShareableRecipe>? onApply;

  @override
  State<SukoonRecipeGallery> createState() => _SukoonRecipeGalleryState();
}

class _SukoonRecipeGalleryState extends State<SukoonRecipeGallery> {
  late List<SukoonShareableRecipe> _recipes = List<SukoonShareableRecipe>.of(
    widget.recipes,
  );
  String? _copiedId;
  String? _notice;

  Future<void> _pasteImport() async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    final SukoonShareableRecipe? recipe = data?.text == null
        ? null
        : SukoonShareableRecipe.tryDecode(data!.text!);
    if (!mounted) return;
    setState(() {
      if (recipe == null) {
        _notice = 'ما لقيناش وصفة سكون في الحافظة';
      } else {
        _recipes = <SukoonShareableRecipe>[recipe, ..._recipes];
        _notice = 'اتضافت وصفة «${recipe.title}»';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color ink = sukoonGlassInk(false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'وصفات جزيرة وزجاج قابلة للمشاركة',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: ink,
                  height: 1.35,
                ),
              ),
            ),
            GestureDetector(
              onTap: _pasteImport,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: SukoonGlassColors.sage,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Text(
                  'الصق وصفة',
                  style: TextStyle(
                    color: Color(0xFFF7F5EC),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (_notice != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            _notice!,
            style: const TextStyle(
              fontSize: 12.5,
              color: SukoonGlassColors.sage,
              height: 1.35,
            ),
          ),
        ],
        const SizedBox(height: 14),
        for (final SukoonShareableRecipe recipe in _recipes) ...<Widget>[
          SukoonRecipePreview(recipe: recipe),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              GestureDetector(
                onTap: () => widget.onApply?.call(recipe),
                child: Text(
                  'طبّق الوصفة',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: SukoonGlassColors.sage,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(width: 18),
              GestureDetector(
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: recipe.encode()));
                  if (mounted) setState(() => _copiedId = recipe.id);
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      _copiedId == recipe.id
                          ? Icons.check_rounded
                          : Icons.share_rounded,
                      size: 15,
                      color: sukoonGlassMutedInk(false),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _copiedId == recipe.id ? 'اتنسخت' : 'شارك الوصفة',
                      style: TextStyle(
                        fontSize: 13,
                        color: sukoonGlassMutedInk(false),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
        ],
      ],
    );
  }
}
