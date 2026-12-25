// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Glass Studio (v14): tune frost tokens live, design island
/// states, and pick a procedural backdrop — then export Dart code.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../icons.dart';
import '../../selectable_text.dart';
import '../../theme.dart';
import 'sukoon_glass_controls.dart';
import 'sukoon_glass_surface.dart';
import 'sukoon_glass_tokens.dart';
import 'sukoon_island_v4.dart';

bool _dark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

Widget _sectionLabel(BuildContext context, String text) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 10, top: 18),
    child: Row(
      children: <Widget>[
        SukoonGlassSeed(
          size: 6,
          color: _dark(context)
              ? SukoonGlassColors.gold
              : SukoonGlassColors.sage,
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            height: 1.4,
            color: sukoonGlassInk(_dark(context)).withValues(alpha: 0.72),
          ),
        ),
      ],
    ),
  );
}

/// Live frost-token designer: blur / tint / edge / radius sliders, a glass
/// preview over a calm backdrop, and exportable Dart code with a copy
/// button.
class SukoonGlassStudio extends StatefulWidget {
  const SukoonGlassStudio({super.key, this.initial, this.onChanged});

  final SukoonGlassTokens? initial;
  final ValueChanged<SukoonGlassTokens>? onChanged;

  @override
  State<SukoonGlassStudio> createState() => _SukoonGlassStudioState();
}

class _SukoonGlassStudioState extends State<SukoonGlassStudio> {
  late SukoonGlassTokens _tokens = widget.initial ?? SukoonGlassTokens.ivory;
  bool _copied = false;

  void _update(SukoonGlassTokens tokens) {
    setState(() {
      _tokens = tokens;
      _copied = false;
    });
    widget.onChanged?.call(tokens);
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = _dark(context);
    final SukoonGlassTokens preview = _tokens.copyWith(dark: dark);
    final String code = 'final tokens = ${preview.toDartCode()};';
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'استوديو الزجاج',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              height: 1.3,
              color: sukoonGlassInk(dark),
            ),
          ),
          _sectionLabel(context, 'المعاينة'),
          ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: SizedBox(
              height: 190,
              child: SukoonBackdrop(
                preset: dark
                    ? SukoonGlassPreset.onyxOliveGlass
                    : SukoonGlassPreset.ivoryGlass,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: SukoonGlassCard(
                    tokens: preview,
                    seedDot: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          'زجاج هادئ، ببصمة سكون',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                            color: sukoonGlassInk(dark),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'ضبابية ${_tokens.blur.round()} · صبغة '
                          '${(_tokens.tintOpacity * 100).round()}٪ · حافة '
                          '${(_tokens.edgeOpacity * 100).round()}٪',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.45,
                            color: sukoonGlassMutedInk(dark),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          _sectionLabel(context, 'الضبابية'),
          SukoonGlassSlider(
            label: 'الضبابية',
            value: _tokens.blur,
            min: 0,
            max: 40,
            onChanged: (double v) => _update(_tokens.copyWith(blur: v)),
          ),
          _sectionLabel(context, 'الصبغة'),
          SukoonGlassSlider(
            label: 'الصبغة',
            value: _tokens.tintOpacity,
            onChanged: (double v) => _update(_tokens.copyWith(tintOpacity: v)),
          ),
          _sectionLabel(context, 'الحافة'),
          SukoonGlassSlider(
            label: 'الحافة',
            value: _tokens.edgeOpacity,
            onChanged: (double v) => _update(_tokens.copyWith(edgeOpacity: v)),
          ),
          _sectionLabel(context, 'الاستدارة'),
          SukoonGlassSlider(
            label: 'الاستدارة',
            value: _tokens.radius,
            min: 8,
            max: 40,
            onChanged: (double v) => _update(_tokens.copyWith(radius: v)),
          ),
          _sectionLabel(context, 'تصدير الكود'),
          SukoonGlassSurface(
            radius: 20,
            petal: true,
            padding: const EdgeInsets.all(16),
            child: SelectableText(
              code,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.55,
                fontFamily: 'SukoonJetBrainsMono',
                color: sukoonGlassInk(dark),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SukoonGlassButton(
            label: _copied ? 'تم النسخ' : 'نسخ الكود',
            icon: _copied ? Icons.check_rounded : Icons.content_copy_rounded,
            primary: true,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (mounted) setState(() => _copied = true);
            },
          ),
        ],
      ),
    );
  }
}

/// Island state designer: pick a state, see it morph live over a backdrop.
class SukoonIslandStudio extends StatefulWidget {
  const SukoonIslandStudio({super.key, this.onChanged});

  final ValueChanged<SukoonIslandV4State>? onChanged;

  @override
  State<SukoonIslandStudio> createState() => _SukoonIslandStudioState();
}

class _SukoonIslandStudioState extends State<SukoonIslandStudio> {
  final SukoonIslandV4Controller _controller = SukoonIslandV4Controller(
    data: const SukoonIslandV4Data(
      title: 'طلبك في الطريق',
      subtitle: 'يصل خلال ١٢ دقيقة',
      icon: Icons.delivery_dining_rounded,
      progress: 0.62,
      trailingText: '١٢ د',
    ),
    notifications: const <SukoonIslandV4Data>[
      SukoonIslandV4Data(
        title: 'بريد جديد',
        subtitle: 'من فريق سكون: إصدارك جاهز للمراجعة',
        icon: Icons.mail_rounded,
        trailingText: 'الآن',
      ),
      SukoonIslandV4Data(
        title: 'سارة',
        subtitle: 'شكل الجزيرة الجديد خرافي فعلًا',
        icon: Icons.chat_bubble_rounded,
        trailingText: 'قبل ٥ دقائق',
        accent: Color(0xFF3E7C4F),
      ),
    ],
  );

  static const Map<SukoonIslandV4State, String> _labels =
      <SukoonIslandV4State, String>{
        SukoonIslandV4State.compact: 'مدمجة',
        SukoonIslandV4State.expanded: 'موسّعة',
        SukoonIslandV4State.split: 'منقسمة',
        SukoonIslandV4State.liveActivity: 'نشاط حي',
        SukoonIslandV4State.lockStack: 'قفل الشاشة',
        SukoonIslandV4State.hidden: 'مخفية',
      };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = _dark(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'استوديو الجزيرة',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              height: 1.3,
              color: sukoonGlassInk(dark),
            ),
          ),
          _sectionLabel(context, 'الحالة'),
          ListenableBuilder(
            listenable: _controller,
            builder: (BuildContext context, Widget? child) => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final SukoonIslandV4State s in SukoonIslandV4State.values)
                  SukoonGlassChip(
                    label: _labels[s]!,
                    selected: _controller.state == s,
                    onTap: () {
                      _controller.setState(s);
                      widget.onChanged?.call(s);
                    },
                  ),
              ],
            ),
          ),
          _sectionLabel(context, 'المعاينة'),
          ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: SizedBox(
              height: 300,
              child: SukoonBackdrop(
                preset: SukoonGlassPreset.midnightGlass,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: SukoonIslandV4(controller: _controller),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Procedural backdrop swatches; tapping one reports the preset.
class SukoonBackdropGallery extends StatefulWidget {
  const SukoonBackdropGallery({super.key, this.onSelected, this.selected});

  final ValueChanged<SukoonGlassPreset>? onSelected;
  final SukoonGlassPreset? selected;

  @override
  State<SukoonBackdropGallery> createState() => _SukoonBackdropGalleryState();
}

class _SukoonBackdropGalleryState extends State<SukoonBackdropGallery> {
  SukoonGlassPreset? _selected;

  @override
  Widget build(BuildContext context) {
    final SukoonGlassPreset? selected = widget.selected ?? _selected;
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 14,
      crossAxisSpacing: 14,
      childAspectRatio: 0.82,
      children: <Widget>[
        for (final SukoonGlassPreset preset in SukoonGlassPreset.values)
          Semantics(
            button: true,
            selected: selected == preset,
            label: preset.labelAr,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                setState(() => _selected = preset);
                widget.onSelected?.call(preset);
              },
              child: ClipRRect(
                borderRadius: sukoonGlassPetalRadius(
                  26,
                  Directionality.of(context),
                ),
                child: SukoonBackdrop(
                  preset: preset,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        SukoonGlassSurface(
                          tokens: preset.tokens(preset.isDark),
                          radius: 20,
                          petal: true,
                          seedDot: selected == preset,
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            'سكون',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: sukoonGlassInk(preset.isDark),
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          preset.labelAr,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: sukoonGlassInk(preset.isDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
