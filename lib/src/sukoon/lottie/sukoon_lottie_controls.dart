// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Lottie Controls (v13) — محرّر أنيميشن داخل التطبيق: معاينة
// حيّة، سرعة، عكس/تكرار، مقطع تشغيل، منتقي تلوين، وكود Dart جاهز
// للنسخ. مبني على مكوّنات وتوكنز سكون نفسها (SukoonRangeSlider،
// SukoonRadius، ألوان الثيم) ويدعم RTL بالكامل.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../icon_button.dart';
import '../../icons.dart';
import '../../color_scheme.dart';
import '../../selectable_text.dart';
import '../../slider.dart';
import '../../switch.dart';
import '../../theme.dart';
import '../inputs/sukoon_inputs_v4.dart' show SukoonRangeSlider;
import '../sukoon_tokens.dart';
import 'sukoon_lottie.dart';

/// محرّر Lottie تفاعلي — interactive Lottie editor widget.
///
/// Drop it into a settings/dev screen: pick a bundled animation,
/// tune speed/reverse/repeat/segment/tint with a live preview, and
/// copy the generated Dart. Every change is reported through
/// [onChanged] as [SukoonLottieSettings].
///
/// ```dart
/// SukoonLottieControls(
///   initialId: 'confetti_burst',
///   onChanged: (SukoonLottieSettings s) => setState(() => settings = s),
/// )
/// ```
class SukoonLottieControls extends StatefulWidget {
  const SukoonLottieControls({
    super.key,
    this.initialId = 'success_bloom',
    this.initialSettings = const SukoonLottieSettings(repeat: true),
    this.onChanged,
    this.onAnimationChanged,
    this.showCode = true,
    this.previewSize = 180,
  });

  /// Bundled animation shown first (see [SukoonLottieGallery.all]).
  final String initialId;

  /// Settings the editor starts with.
  final SukoonLottieSettings initialSettings;

  /// Called on every settings change.
  final ValueChanged<SukoonLottieSettings>? onChanged;

  /// Called when another bundled animation is picked.
  final ValueChanged<SukoonLottieInfo>? onAnimationChanged;

  /// Show the generated Dart snippet with a copy button.
  final bool showCode;

  /// Preview animation size.
  final double previewSize;

  @override
  State<SukoonLottieControls> createState() => _SukoonLottieControlsState();
}

class _SukoonLottieControlsState extends State<SukoonLottieControls> {
  late SukoonLottieInfo _info =
      SukoonLottieGallery.byId(widget.initialId) ??
      SukoonLottieGallery.all.first;
  late SukoonLottieSettings _settings = widget.initialSettings;
  final SukoonLottiePlaybackController _playback =
      SukoonLottiePlaybackController();
  bool _copied = false;

  static const List<Color?> _tints = <Color?>[
    null,
    SukoonColors.lightPrimary,
    SukoonColors.lightSeed,
    SukoonColors.darkPrimary,
    SukoonColors.lightError,
    SukoonColors.lightSecondary,
  ];

  @override
  void dispose() {
    _playback.dispose();
    super.dispose();
  }

  void _update(SukoonLottieSettings next) {
    setState(() {
      _settings = next;
      _copied = false;
    });
    widget.onChanged?.call(next);
  }

  Widget _label(BuildContext context, String ar, String value) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            ar,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
        ),
        Text(
          value,
          textDirection: TextDirection.ltr,
          style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: SukoonRadius.petal.resolve(Directionality.of(context)),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Animation picker (horizontal chips of the whole registry).
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: SukoonLottieGallery.all.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: SukoonSpacing.xs),
              itemBuilder: (BuildContext context, int i) {
                final SukoonLottieInfo info = SukoonLottieGallery.all[i];
                final bool selected = info.id == _info.id;
                return GestureDetector(
                  onTap: () {
                    setState(() => _info = info);
                    widget.onAnimationChanged?.call(info);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SukoonSpacing.md,
                      vertical: SukoonSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? scheme.primaryContainer
                          : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(SukoonRadius.pill),
                      border: Border.all(
                        color: selected
                            ? scheme.primary
                            : scheme.outlineVariant,
                      ),
                    ),
                    child: Text(
                      arabic ? info.nameAr : info.nameEn,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected
                            ? scheme.onPrimaryContainer
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          // Live preview.
          Container(
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(SukoonRadius.lg),
            ),
            padding: const EdgeInsets.all(SukoonSpacing.md),
            child: Column(
              children: <Widget>[
                SukoonLottie.bundled(
                  _info.id,
                  size: widget.previewSize,
                  speed: _settings.speed,
                  reverse: _settings.reverse,
                  repeat: _settings.repeat,
                  segment: _settings.segment,
                  tint: _settings.tint,
                  controller: _playback,
                  semanticLabel: arabic ? _info.nameAr : _info.nameEn,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    IconButton(
                      icon: const Icon(Icons.replay_rounded),
                      tooltip: arabic ? 'إعادة' : 'Replay',
                      onPressed: _playback.replay,
                    ),
                    IconButton(
                      icon: const Icon(Icons.pause_rounded),
                      tooltip: arabic ? 'إيقاف مؤقت' : 'Pause',
                      onPressed: _playback.pause,
                    ),
                    IconButton(
                      icon: const Icon(Icons.play_arrow_rounded),
                      tooltip: arabic ? 'تشغيل' : 'Play',
                      onPressed: _playback.play,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: SukoonSpacing.lg),
          _label(
            context,
            arabic ? 'السرعة' : 'Speed',
            '${_settings.speed.toStringAsFixed(2)}×',
          ),
          Slider(
            value: _settings.speed,
            min: 0.25,
            max: 2.5,
            divisions: 45,
            onChanged: (double v) => _update(_settings.copyWith(speed: v)),
          ),
          _label(
            context,
            arabic ? 'مقطع التشغيل' : 'Segment',
            '${(_settings.segment.start * 100).round()}% – '
            '${(_settings.segment.end * 100).round()}%',
          ),
          SukoonRangeSlider(
            start: _settings.segment.start * 100,
            end: _settings.segment.end * 100,
            min: 0,
            max: 100,
            divisions: 100,
            minGap: 5,
            showLabels: false,
            semanticLabel: arabic ? 'مقطع التشغيل' : 'Playback segment',
            onChanged: (double start, double end) {
              if (end - start < 5) return;
              _update(
                _settings.copyWith(
                  segment: SukoonLottieSegment(start / 100, end / 100),
                ),
              );
            },
          ),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  arabic ? 'تشغيل عكسي' : 'Reverse',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              Switch(
                value: _settings.reverse,
                onChanged: (bool v) => _update(_settings.copyWith(reverse: v)),
              ),
              const SizedBox(width: SukoonSpacing.lg),
              Text(
                arabic ? 'تكرار' : 'Repeat',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              Switch(
                value: _settings.repeat,
                onChanged: (bool v) => _update(_settings.copyWith(repeat: v)),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          _label(
            context,
            arabic ? 'التلوين' : 'Tint',
            _settings.tint == null ? (arabic ? 'الأصلي' : 'Original') : '',
          ),
          const SizedBox(height: SukoonSpacing.xs),
          Row(
            children: <Widget>[
              for (final Color? tint in _tints)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: SukoonSpacing.sm,
                  ),
                  child: GestureDetector(
                    onTap: () => _update(
                      tint == null
                          ? _settings.copyWith(clearTint: true)
                          : _settings.copyWith(tint: tint),
                    ),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: tint ?? scheme.surfaceContainerHighest,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _settings.tint == tint
                              ? scheme.primary
                              : scheme.outlineVariant,
                          width: _settings.tint == tint ? 3 : 1,
                        ),
                      ),
                      child: tint == null
                          ? Icon(
                              Icons.block_rounded,
                              size: 18,
                              color: scheme.onSurfaceVariant,
                            )
                          : null,
                    ),
                  ),
                ),
            ],
          ),
          if (widget.showCode) ...<Widget>[
            const SizedBox(height: SukoonSpacing.lg),
            Container(
              padding: const EdgeInsets.all(SukoonSpacing.md),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(SukoonRadius.md),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: SelectableText(
                      _settings.toCode(_info.id),
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        fontFamily: 'SukoonJetBrainsMono',
                        fontSize: 12,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      _copied
                          ? Icons.check_rounded
                          : Icons.content_copy_rounded,
                    ),
                    tooltip: arabic ? 'نسخ الكود' : 'Copy code',
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: _settings.toCode(_info.id)),
                      );
                      if (mounted) setState(() => _copied = true);
                    },
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// شبكة معرض الأنيميشن — grid of every bundled animation with names.
///
/// ```dart
/// SukoonLottieGalleryGrid(onTap: (info) => openEditor(info))
/// ```
class SukoonLottieGalleryGrid extends StatelessWidget {
  const SukoonLottieGalleryGrid({
    super.key,
    this.onTap,
    this.category,
    this.crossAxisCount,
    this.animate = true,
  });

  /// Called when a tile is tapped.
  final ValueChanged<SukoonLottieInfo>? onTap;

  /// Filter to one category (null shows all 12).
  final SukoonLottieCategory? category;

  /// Columns; defaults to 3 on phone, 4–6 on wider layouts.
  final int? crossAxisCount;

  /// Play the previews (disable for a static, battery-cheap grid).
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    final List<SukoonLottieInfo> items = category == null
        ? SukoonLottieGallery.all
        : SukoonLottieGallery.byCategory(category!);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int columns =
            crossAxisCount ??
            (constraints.maxWidth >= 900
                ? 6
                : constraints.maxWidth >= 600
                ? 4
                : 3);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: SukoonSpacing.sm,
            crossAxisSpacing: SukoonSpacing.sm,
            childAspectRatio: 0.82,
          ),
          itemBuilder: (BuildContext context, int i) {
            final SukoonLottieInfo info = items[i];
            return GestureDetector(
              onTap: onTap == null ? null : () => onTap!(info),
              child: Container(
                padding: const EdgeInsets.all(SukoonSpacing.sm),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(SukoonRadius.lg),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Expanded(
                      child: SukoonLottie.bundled(
                        info.id,
                        size: 84,
                        repeat: info.loops,
                        autoPlay: animate,
                        semanticLabel: arabic ? info.nameAr : info.nameEn,
                      ),
                    ),
                    Text(
                      arabic ? info.nameAr : info.nameEn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                    Text(
                      info.id,
                      textDirection: TextDirection.ltr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
