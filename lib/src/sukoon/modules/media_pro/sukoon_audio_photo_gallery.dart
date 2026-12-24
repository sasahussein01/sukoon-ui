// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 media pro: an animated audio equalizer visualizer with named
// presets, a photo-editor toolbar (painted filter thumbnails + brightness /
// contrast / saturation sliders driving a real ColorFilter matrix), and a
// masonry gallery grid with a tap-to-view viewer stub.

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../colors.dart';
import '../../../icons.dart';
import '../../../ink_well.dart';
import '../../../material.dart';
import '../../../slider.dart';
import '../../app/sukoon_app.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';

// ---------------------------------------------------------------------------
// Audio equalizer visualizer
// ---------------------------------------------------------------------------

/// إعدادات معادل صوتي جاهزة — named equalizer presets.
enum SukoonEqPreset {
  /// مسطّح — flat response.
  flat('مسطّح', <double>[0, 0, 0, 0, 0, 0, 0, 0]),

  /// باس قوي — bass boost.
  bass('باس قوي', <double>[6, 5, 3, 1, 0, 0, -1, -1]),

  /// صوت واضح — vocal clarity.
  vocal('صوت واضح', <double>[-2, -1, 1, 4, 4, 3, 1, 0]),

  /// هادئ ليلي — calm night listening.
  night('ليلي هادئ', <double>[2, 1, 0, -1, -2, -2, -3, -4]),

  /// حيوي — lively / party.
  lively('حيوي', <double>[4, 3, 0, -1, 1, 3, 4, 5]);

  const SukoonEqPreset(this.arabicLabel, this.gains);

  /// الاسم بالعربية — Arabic display name.
  final String arabicLabel;

  /// مكاسب النطاقات بالديسيبل — per-band gains in dB (−6…+6).
  final List<double> gains;
}

/// معادل صوتي مرئي بأعمدة متحركة وإعدادات جاهزة قابلة للسحب.
///
/// Animated equalizer visualizer: [bands] bars dance (deterministic
/// pseudo-spectrum, no audio plugin needed) while [playing], each bar can
/// be dragged to set its gain, and preset chips apply [SukoonEqPreset]
/// curves with a smooth tween. Honours reduced-motion by freezing bars.
class SukoonEqualizerVisualizer extends StatefulWidget {
  const SukoonEqualizerVisualizer({
    super.key,
    this.bands = 8,
    this.playing = true,
    this.initialPreset = SukoonEqPreset.flat,
    this.height = 160,
    this.onGainsChanged,
    this.onPresetChanged,
  });

  /// عدد النطاقات — number of bands (presets define 8; extras interpolate).
  final int bands;

  /// هل الصوت يعمل — whether audio is playing (bars animate).
  final bool playing;

  /// الإعداد الابتدائي — initial preset.
  final SukoonEqPreset initialPreset;

  /// ارتفاع منطقة الأعمدة — bar area height.
  final double height;

  /// تغيّرت المكاسب — gains changed (drag or preset), in dB.
  final ValueChanged<List<double>>? onGainsChanged;

  /// اختير إعداد جاهز — a preset chip was chosen.
  final ValueChanged<SukoonEqPreset>? onPresetChanged;

  @override
  State<SukoonEqualizerVisualizer> createState() =>
      _SukoonEqualizerVisualizerState();
}

class _SukoonEqualizerVisualizerState extends State<SukoonEqualizerVisualizer>
    with SingleTickerProviderStateMixin {
  late List<double> _gains;
  late SukoonEqPreset? _preset;
  late final AnimationController _ticker;

  static const List<String> _bandLabels = <String>[
    '٦٠',
    '١٥٠',
    '٤٠٠',
    '١ك',
    '٢٫٥ك',
    '٦ك',
    '١٠ك',
    '١٤ك',
  ];

  @override
  void initState() {
    super.initState();
    _preset = widget.initialPreset;
    _gains = _expand(widget.initialPreset.gains);
    _ticker = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    if (widget.playing) _ticker.repeat();
  }

  List<double> _expand(List<double> src) {
    return List<double>.generate(widget.bands, (int i) {
      if (widget.bands == src.length) return src[i];
      final double t = widget.bands == 1 ? 0 : i / (widget.bands - 1);
      final double pos = t * (src.length - 1);
      final int lo = pos.floor();
      final int hi = math.min(lo + 1, src.length - 1);
      return src[lo] + (src[hi] - src[lo]) * (pos - lo);
    });
  }

  @override
  void didUpdateWidget(SukoonEqualizerVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playing && !_ticker.isAnimating) {
      _ticker.repeat();
    } else if (!widget.playing && _ticker.isAnimating) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _applyPreset(SukoonEqPreset preset) {
    HapticFeedback.selectionClick();
    setState(() {
      _preset = preset;
      _gains = _expand(preset.gains);
    });
    widget.onPresetChanged?.call(preset);
    widget.onGainsChanged?.call(List<double>.of(_gains));
  }

  void _setBand(int i, double gainDb) {
    setState(() {
      _gains[i] = gainDb.clamp(-6.0, 6.0);
      _preset = null;
    });
    widget.onGainsChanged?.call(List<double>.of(_gains));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      container: true,
      label: 'معادل صوتي، ${_preset?.arabicLabel ?? 'مخصص'}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            height: widget.height,
            padding: const EdgeInsetsDirectional.fromSTEB(
              SukoonSpacing.md,
              SukoonSpacing.md,
              SukoonSpacing.md,
              SukoonSpacing.xs,
            ),
            decoration: ShapeDecoration(
              color: colors.surfaceContainerLow,
              shape: SukoonPetalBorder(
                side: BorderSide(color: colors.outlineVariant),
              ),
            ),
            child: AnimatedBuilder(
              animation: _ticker,
              builder: (BuildContext context, _) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    for (int i = 0; i < widget.bands; i++)
                      Expanded(child: _band(context, i, reduce)),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          Wrap(
            spacing: SukoonSpacing.xs,
            runSpacing: SukoonSpacing.xs,
            children: <Widget>[
              for (final SukoonEqPreset p in SukoonEqPreset.values)
                _presetChip(context, p),
            ],
          ),
        ],
      ),
    );
  }

  Widget _band(BuildContext context, int i, bool reduce) {
    final colors = context.colors;
    // Deterministic pseudo-spectrum: layered sines per band.
    final double t = _ticker.value * math.pi * 2;
    final double energy = (!widget.playing || reduce)
        ? 0.35
        : (0.45 +
                  0.3 * math.sin(t * (1 + i * 0.37) + i * 1.7) +
                  0.2 * math.sin(t * 2.3 + i * 0.9))
              .clamp(0.05, 1.0);
    final double gainNorm = (_gains[i] + 6) / 12; // 0..1
    final double level = (energy * (0.35 + gainNorm * 0.85)).clamp(0.04, 1.0);
    final double barArea = widget.height - 52;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragUpdate: (DragUpdateDetails d) {
        final double deltaDb = -d.delta.dy / barArea * 12;
        _setBand(i, _gains[i] + deltaDb);
      },
      onTap: () => _setBand(i, 0),
      child: Semantics(
        slider: true,
        label: 'نطاق ${_bandLabels[i % _bandLabels.length]} هرتز',
        value: '${_gains[i].toStringAsFixed(0)} ديسيبل',
        increasedValue:
            '${(_gains[i] + 1).clamp(-6, 6).toStringAsFixed(0)} ديسيبل',
        decreasedValue:
            '${(_gains[i] - 1).clamp(-6, 6).toStringAsFixed(0)} ديسيبل',
        onIncrease: () => _setBand(i, _gains[i] + 1),
        onDecrease: () => _setBand(i, _gains[i] - 1),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            SizedBox(
              height: barArea,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: <Widget>[
                  // Zero-dB guide line.
                  Positioned(
                    bottom: barArea / 2,
                    left: 6,
                    right: 6,
                    child: Container(height: 1, color: colors.outlineVariant),
                  ),
                  AnimatedContainer(
                    duration: reduce
                        ? Duration.zero
                        : const Duration(milliseconds: 90),
                    width: 14,
                    height: barArea * level,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: <Color>[colors.primary, colors.tertiary],
                      ),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(7),
                        bottom: Radius.circular(3),
                      ),
                    ),
                  ),
                  // Gain handle (seed dot).
                  Positioned(
                    bottom: barArea * gainNorm - 5,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: colors.secondary,
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.surface, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: SukoonSpacing.xxs),
            Text(
              _bandLabels[i % _bandLabels.length],
              style: context.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _presetChip(BuildContext context, SukoonEqPreset preset) {
    final colors = context.colors;
    final bool selected = _preset == preset;
    return Semantics(
      button: true,
      selected: selected,
      label: 'إعداد ${preset.arabicLabel}',
      child: Material(
        color: selected ? colors.primaryContainer : colors.surfaceContainer,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? colors.primary : colors.outlineVariant,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => _applyPreset(preset),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SukoonSpacing.md,
              vertical: SukoonSpacing.xs,
            ),
            child: Text(
              preset.arabicLabel,
              style: context.textTheme.labelLarge?.copyWith(
                color: selected
                    ? colors.onPrimaryContainer
                    : colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Photo editor toolbar
// ---------------------------------------------------------------------------

/// فلتر صورة جاهز بمصفوفة ألوان — a named photo filter (color matrix).
class SukoonPhotoFilter {
  const SukoonPhotoFilter({
    required this.id,
    required this.arabicLabel,
    required this.matrix,
  });

  /// معرّف ثابت — stable id.
  final String id;

  /// الاسم بالعربية — Arabic display name.
  final String arabicLabel;

  /// مصفوفة ٥×٤ — 5×4 color matrix for [ColorFilter.matrix].
  final List<double> matrix;

  static const List<double> _identity = <double>[
    1, 0, 0, 0, 0, //
    0, 1, 0, 0, 0, //
    0, 0, 1, 0, 0, //
    0, 0, 0, 1, 0, //
  ];

  /// الفلاتر الجاهزة — built-in filter catalog.
  static const List<SukoonPhotoFilter> catalog = <SukoonPhotoFilter>[
    SukoonPhotoFilter(id: 'original', arabicLabel: 'الأصلي', matrix: _identity),
    SukoonPhotoFilter(
      id: 'sukoon',
      arabicLabel: 'سكون',
      matrix: <double>[
        1.05, 0.05, 0, 0, 6, //
        0, 1.02, 0.03, 0, 4, //
        0, 0.02, 0.94, 0, -2, //
        0, 0, 0, 1, 0, //
      ],
    ),
    SukoonPhotoFilter(
      id: 'warm',
      arabicLabel: 'دافئ',
      matrix: <double>[
        1.12, 0.08, 0, 0, 10, //
        0.02, 1.0, 0, 0, 2, //
        0, 0, 0.86, 0, -8, //
        0, 0, 0, 1, 0, //
      ],
    ),
    SukoonPhotoFilter(
      id: 'cool',
      arabicLabel: 'بارد',
      matrix: <double>[
        0.92, 0, 0.04, 0, -4, //
        0, 1.0, 0.05, 0, 2, //
        0.02, 0.06, 1.14, 0, 8, //
        0, 0, 0, 1, 0, //
      ],
    ),
    SukoonPhotoFilter(
      id: 'mono',
      arabicLabel: 'أحادي',
      matrix: <double>[
        0.2126, 0.7152, 0.0722, 0, 0, //
        0.2126, 0.7152, 0.0722, 0, 0, //
        0.2126, 0.7152, 0.0722, 0, 0, //
        0, 0, 0, 1, 0, //
      ],
    ),
    SukoonPhotoFilter(
      id: 'sepia',
      arabicLabel: 'عتيق',
      matrix: <double>[
        0.393, 0.769, 0.189, 0, 0, //
        0.349, 0.686, 0.168, 0, 0, //
        0.272, 0.534, 0.131, 0, 0, //
        0, 0, 0, 1, 0, //
      ],
    ),
    SukoonPhotoFilter(
      id: 'vivid',
      arabicLabel: 'نابض',
      matrix: <double>[
        1.25, -0.12, -0.05, 0, -8, //
        -0.08, 1.22, -0.06, 0, -8, //
        -0.05, -0.12, 1.28, 0, -8, //
        0, 0, 0, 1, 0, //
      ],
    ),
    SukoonPhotoFilter(
      id: 'fade',
      arabicLabel: 'باهت',
      matrix: <double>[
        0.82, 0.08, 0.04, 0, 28, //
        0.04, 0.84, 0.06, 0, 26, //
        0.06, 0.08, 0.8, 0, 30, //
        0, 0, 0, 1, 0, //
      ],
    ),
  ];
}

/// تعديلات يدوية على الصورة — manual photo adjustments (−1…+1 each).
class SukoonPhotoAdjustments {
  const SukoonPhotoAdjustments({
    this.brightness = 0,
    this.contrast = 0,
    this.saturation = 0,
  });

  /// السطوع — brightness offset.
  final double brightness;

  /// التباين — contrast scale.
  final double contrast;

  /// التشبع — saturation scale.
  final double saturation;

  SukoonPhotoAdjustments copyWith({
    double? brightness,
    double? contrast,
    double? saturation,
  }) {
    return SukoonPhotoAdjustments(
      brightness: brightness ?? this.brightness,
      contrast: contrast ?? this.contrast,
      saturation: saturation ?? this.saturation,
    );
  }

  /// هل التعديلات صفرية — true when untouched.
  bool get isIdentity => brightness == 0 && contrast == 0 && saturation == 0;

  /// مصفوفة الألوان لهذه التعديلات — the 5×4 matrix for these adjustments.
  List<double> get matrix {
    final double b = brightness * 80;
    final double c = 1 + contrast * 0.6;
    final double t = (1 - c) * 127.5;
    final double s = 1 + saturation;
    const double lr = 0.2126, lg = 0.7152, lb = 0.0722;
    final double sr = (1 - s) * lr, sg = (1 - s) * lg, sb = (1 - s) * lb;
    // saturation ∘ (contrast+brightness)
    return <double>[
      c * (sr + s), c * sg, c * sb, 0, t + b, //
      c * sr, c * (sg + s), c * sb, 0, t + b, //
      c * sr, c * sg, c * (sb + s), 0, t + b, //
      0, 0, 0, 1, 0, //
    ];
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonPhotoAdjustments &&
      other.brightness == brightness &&
      other.contrast == contrast &&
      other.saturation == saturation;

  @override
  int get hashCode => Object.hash(brightness, contrast, saturation);
}

/// دمج مصفوفتي ألوان — compose two 5×4 color matrices (b after a).
List<double> sukoonComposeColorMatrix(List<double> a, List<double> b) {
  final List<double> out = List<double>.filled(20, 0);
  for (int row = 0; row < 4; row++) {
    for (int col = 0; col < 4; col++) {
      double sum = 0;
      for (int k = 0; k < 4; k++) {
        sum += b[row * 5 + k] * a[k * 5 + col];
      }
      out[row * 5 + col] = sum;
    }
    double offset = b[row * 5 + 4];
    for (int k = 0; k < 4; k++) {
      offset += b[row * 5 + k] * a[k * 5 + 4];
    }
    out[row * 5 + 4] = offset;
  }
  return out;
}

/// شريط أدوات تحرير صورة: فلاتر مرسومة ومنزلقات سطوع/تباين/تشبع.
///
/// Photo-editor toolbar. Shows a horizontally scrolling strip of filters
/// (thumbnails are painted seed landscapes run through each filter's real
/// [ColorFilter]) plus brightness / contrast / saturation sliders. The
/// host wraps its image in `ColorFiltered(colorFilter: ColorFilter.matrix(
/// sukoonComposeColorMatrix(filter.matrix, adjustments.matrix)))` — or
/// simply uses [SukoonFilteredPhoto] which does exactly that.
class SukoonPhotoEditorToolbar extends StatefulWidget {
  const SukoonPhotoEditorToolbar({
    super.key,
    this.filters = SukoonPhotoFilter.catalog,
    this.initialFilter,
    this.initialAdjustments = const SukoonPhotoAdjustments(),
    this.onChanged,
    this.onReset,
    this.onDone,
  });

  /// الفلاتر المعروضة — filters to offer.
  final List<SukoonPhotoFilter> filters;

  /// الفلتر الابتدائي — initial filter (defaults to the first).
  final SukoonPhotoFilter? initialFilter;

  /// التعديلات الابتدائية — initial adjustments.
  final SukoonPhotoAdjustments initialAdjustments;

  /// تغيّر الفلتر أو التعديلات — filter/adjustments changed.
  final void Function(SukoonPhotoFilter, SukoonPhotoAdjustments)? onChanged;

  /// إعادة تعيين — reset requested (also resets internal state).
  final VoidCallback? onReset;

  /// تم — done tapped.
  final VoidCallback? onDone;

  @override
  State<SukoonPhotoEditorToolbar> createState() =>
      _SukoonPhotoEditorToolbarState();
}

class _SukoonPhotoEditorToolbarState extends State<SukoonPhotoEditorToolbar> {
  late SukoonPhotoFilter _filter;
  late SukoonPhotoAdjustments _adj;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter ?? widget.filters.first;
    _adj = widget.initialAdjustments;
  }

  void _emit() => widget.onChanged?.call(_filter, _adj);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      label: 'أدوات تحرير الصورة',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: 104,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: SukoonSpacing.page,
              ),
              itemCount: widget.filters.length,
              separatorBuilder: (BuildContext c, int i) =>
                  const SizedBox(width: SukoonSpacing.sm),
              itemBuilder: (BuildContext context, int i) {
                final SukoonPhotoFilter f = widget.filters[i];
                final bool selected = f.id == _filter.id;
                return Semantics(
                  button: true,
                  selected: selected,
                  label: 'فلتر ${f.arabicLabel}',
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _filter = f);
                      _emit();
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          width: 64,
                          height: 64,
                          decoration: ShapeDecoration(
                            shape: SukoonPetalBorder(
                              radius: SukoonRadius.md,
                              side: BorderSide(
                                color: selected
                                    ? colors.primary
                                    : colors.outlineVariant,
                                width: selected ? 2.5 : 1,
                              ),
                            ),
                          ),
                          child: ClipPath(
                            clipper: const _PetalClipper(SukoonRadius.md),
                            child: ColorFiltered(
                              colorFilter: ColorFilter.matrix(f.matrix),
                              child: const CustomPaint(
                                painter: _SeedLandscapePainter(),
                                size: Size(64, 64),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: SukoonSpacing.xxs),
                        Text(
                          f.arabicLabel,
                          style: context.textTheme.labelMedium?.copyWith(
                            color: selected
                                ? colors.primary
                                : colors.onSurfaceVariant,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          _sliderRow(
            context,
            icon: Icons.brightness_6_outlined,
            label: 'السطوع',
            value: _adj.brightness,
            onChanged: (double v) {
              setState(() => _adj = _adj.copyWith(brightness: v));
              _emit();
            },
          ),
          _sliderRow(
            context,
            icon: Icons.contrast,
            label: 'التباين',
            value: _adj.contrast,
            onChanged: (double v) {
              setState(() => _adj = _adj.copyWith(contrast: v));
              _emit();
            },
          ),
          _sliderRow(
            context,
            icon: Icons.palette_outlined,
            label: 'التشبع',
            value: _adj.saturation,
            onChanged: (double v) {
              setState(() => _adj = _adj.copyWith(saturation: v));
              _emit();
            },
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              SukoonSpacing.page,
              SukoonSpacing.xs,
              SukoonSpacing.page,
              0,
            ),
            child: Row(
              children: <Widget>[
                SukoonMediaTextButton(
                  label: 'إعادة تعيين',
                  icon: Icons.restart_alt,
                  onTap: () {
                    setState(() {
                      _filter = widget.filters.first;
                      _adj = const SukoonPhotoAdjustments();
                    });
                    widget.onReset?.call();
                    _emit();
                  },
                ),
                const Spacer(),
                if (widget.onDone != null)
                  SukoonMediaTextButton(
                    label: 'تم',
                    icon: Icons.check,
                    filled: true,
                    onTap: widget.onDone!,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sliderRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SukoonSpacing.page),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 20, color: colors.onSurfaceVariant),
          const SizedBox(width: SukoonSpacing.xs),
          SizedBox(
            width: 52,
            child: Text(label, style: context.textTheme.labelLarge),
          ),
          Expanded(
            child: Slider(
              value: value,
              min: -1,
              max: 1,
              semanticFormatterCallback: (double v) =>
                  '$label ${(v * 100).round()} بالمئة',
              onChanged: onChanged,
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              '${(value * 100).round()}',
              textAlign: TextAlign.end,
              style: context.textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// زر نصي بسيط بأسلوب سكون — small Sukoon text/pill button (module-local).
class SukoonMediaTextButton extends StatelessWidget {
  const SukoonMediaTextButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.filled = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: filled ? colors.primary : Colors.transparent,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SukoonSpacing.md,
              vertical: SukoonSpacing.xs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(
                    icon,
                    size: 18,
                    color: filled ? colors.onPrimary : colors.primary,
                  ),
                  const SizedBox(width: SukoonSpacing.xxs),
                ],
                Text(
                  label,
                  style: context.textTheme.labelLarge?.copyWith(
                    color: filled ? colors.onPrimary : colors.primary,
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

/// صورة مع تطبيق فلتر وتعديلات — photo with filter + adjustments applied.
class SukoonFilteredPhoto extends StatelessWidget {
  const SukoonFilteredPhoto({
    super.key,
    required this.child,
    required this.filter,
    this.adjustments = const SukoonPhotoAdjustments(),
  });

  /// الصورة — the image widget.
  final Widget child;

  /// الفلتر المختار — selected filter.
  final SukoonPhotoFilter filter;

  /// التعديلات اليدوية — manual adjustments.
  final SukoonPhotoAdjustments adjustments;

  @override
  Widget build(BuildContext context) {
    return ColorFiltered(
      colorFilter: ColorFilter.matrix(
        sukoonComposeColorMatrix(filter.matrix, adjustments.matrix),
      ),
      child: child,
    );
  }
}

class _PetalClipper extends CustomClipper<Path> {
  const _PetalClipper(this.radius);

  final double radius;

  @override
  Path getClip(Size size) {
    return Path()..addRRect(
      RRect.fromRectAndCorners(
        Offset.zero & size,
        topLeft: Radius.circular(radius),
        topRight: Radius.circular(radius),
        bottomRight: Radius.circular(radius),
        bottomLeft: const Radius.circular(SukoonRadius.xs),
      ),
    );
  }

  @override
  bool shouldReclip(_PetalClipper old) => old.radius != radius;
}

/// منظر طبيعي مرسوم ببذرة ذهبية — painted seed landscape (filter thumbs).
class _SeedLandscapePainter extends CustomPainter {
  const _SeedLandscapePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF9FD8C9), Color(0xFFF6E7C8)],
        ).createShader(rect),
    );
    // Golden seed sun.
    canvas.drawCircle(
      Offset(size.width * 0.68, size.height * 0.3),
      size.width * 0.16,
      Paint()..color = SukoonColors.lightSeed,
    );
    // Petal hills.
    final Path hill = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.45,
        size.width * 0.58,
        size.height * 0.7,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height * 0.9,
        size.width,
        size.height * 0.66,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hill, Paint()..color = SukoonColors.lightPrimary);
    final Path hill2 = Path()
      ..moveTo(0, size.height * 0.88)
      ..quadraticBezierTo(
        size.width * 0.4,
        size.height * 0.66,
        size.width,
        size.height * 0.92,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      hill2,
      Paint()..color = SukoonColors.lightPrimaryDeep.withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(_SeedLandscapePainter old) => false;
}

// ---------------------------------------------------------------------------
// Masonry gallery
// ---------------------------------------------------------------------------

/// عنصر في معرض الصور — one gallery photo (painted placeholder or child).
class SukoonGalleryPhoto {
  const SukoonGalleryPhoto({
    required this.id,
    this.title,
    this.aspectRatio = 1,
    this.child,
    this.seedColor,
  });

  /// معرّف ثابت — stable id.
  final String id;

  /// عنوان اختياري — optional caption.
  final String? title;

  /// نسبة العرض/الارتفاع — width/height; drives the staggered heights.
  final double aspectRatio;

  /// محتوى مخصص (صورة حقيقية) — custom content, e.g. an Image.
  final Widget? child;

  /// لون البذرة للعنصر المرسوم — seed tint for the painted placeholder.
  final Color? seedColor;
}

/// معرض صور بأعمدة متداخلة الارتفاعات — masonry (staggered) photo grid.
///
/// Lays [photos] into [columns] balanced columns by aspect ratio, each tile
/// petal-clipped with an optional caption gradient. Tapping a tile calls
/// [onPhotoTap]; when null, a built-in viewer stub (dialog with the photo,
/// caption and prev/next) opens instead.
class SukoonMasonryGallery extends StatelessWidget {
  const SukoonMasonryGallery({
    super.key,
    required this.photos,
    this.columns = 2,
    this.spacing = SukoonSpacing.sm,
    this.onPhotoTap,
    this.showCaptions = true,
  });

  /// الصور — photos to lay out.
  final List<SukoonGalleryPhoto> photos;

  /// عدد الأعمدة — column count.
  final int columns;

  /// المسافة بين العناصر — gap between tiles.
  final double spacing;

  /// عند النقر على صورة — photo tapped (index). Null = built-in viewer.
  final ValueChanged<int>? onPhotoTap;

  /// إظهار العناوين — show caption gradients.
  final bool showCaptions;

  @override
  Widget build(BuildContext context) {
    // Greedy balanced columns: always append to the currently shortest.
    final List<List<int>> cols = List<List<int>>.generate(
      columns,
      (_) => <int>[],
    );
    final List<double> heights = List<double>.filled(columns, 0);
    for (int i = 0; i < photos.length; i++) {
      int target = 0;
      for (int c = 1; c < columns; c++) {
        if (heights[c] < heights[target]) target = c;
      }
      cols[target].add(i);
      heights[target] += 1 / photos[i].aspectRatio;
    }
    return Semantics(
      container: true,
      label: 'معرض صور، ${photos.length} صورة',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int c = 0; c < columns; c++) ...<Widget>[
            if (c > 0) SizedBox(width: spacing),
            Expanded(
              child: Column(
                children: <Widget>[
                  for (final int i in cols[c]) ...<Widget>[
                    _tile(context, i),
                    SizedBox(height: spacing),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, int index) {
    final SukoonGalleryPhoto photo = photos[index];
    final colors = context.colors;
    return Semantics(
      button: true,
      label: photo.title ?? 'صورة ${index + 1}',
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          if (onPhotoTap != null) {
            onPhotoTap!(index);
          } else {
            SukoonGalleryViewerStub.show(context, photos, index);
          }
        },
        child: AspectRatio(
          aspectRatio: photo.aspectRatio,
          child: ClipPath(
            clipper: const _PetalClipper(SukoonRadius.md),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                photo.child ??
                    CustomPaint(
                      painter: _GalleryArtPainter(
                        seed: photo.id.hashCode,
                        tint: photo.seedColor ?? colors.primary,
                        seedTint: colors.secondary,
                      ),
                    ),
                if (showCaptions && photo.title != null)
                  PositionedDirectional(
                    start: 0,
                    end: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        SukoonSpacing.sm,
                        SukoonSpacing.lg,
                        SukoonSpacing.sm,
                        SukoonSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: <Color>[
                            Colors.black.withValues(alpha: 0.55),
                            Colors.black.withValues(alpha: 0),
                          ],
                        ),
                      ),
                      child: Text(
                        photo.title!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.labelMedium?.copyWith(
                          color: Colors.white,
                        ),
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

/// عارض صور مبسّط — minimal full-screen viewer stub with prev/next.
class SukoonGalleryViewerStub extends StatefulWidget {
  const SukoonGalleryViewerStub({
    super.key,
    required this.photos,
    this.initialIndex = 0,
  });

  final List<SukoonGalleryPhoto> photos;
  final int initialIndex;

  /// فتح العارض — open the viewer as a dialog route.
  static Future<void> show(
    BuildContext context,
    List<SukoonGalleryPhoto> photos,
    int index,
  ) {
    return showGeneralDialog<void>(
      context: context,
      barrierLabel: 'إغلاق العارض',
      barrierColor: Colors.black.withValues(alpha: 0.85),
      pageBuilder: (BuildContext context, _, _) =>
          SukoonGalleryViewerStub(photos: photos, initialIndex: index),
    );
  }

  @override
  State<SukoonGalleryViewerStub> createState() =>
      _SukoonGalleryViewerStubState();
}

class _SukoonGalleryViewerStubState extends State<SukoonGalleryViewerStub> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.photos.length - 1);
  }

  void _move(int delta) {
    setState(() {
      _index = (_index + delta) % widget.photos.length;
      if (_index < 0) _index += widget.photos.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final SukoonGalleryPhoto photo = widget.photos[_index];
    final colors = context.colors;
    return SafeArea(
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              SukoonMediaIconButton(
                icon: Icons.close,
                label: 'إغلاق',
                color: Colors.white,
                onTap: () => Navigator.of(context).pop(),
              ),
              const Spacer(),
              Text(
                '${_index + 1} / ${widget.photos.length}',
                style: context.textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              const SizedBox(width: 48),
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(SukoonSpacing.lg),
              child: Center(
                child: AspectRatio(
                  aspectRatio: photo.aspectRatio,
                  child: ClipPath(
                    clipper: const _PetalClipper(SukoonRadius.lg),
                    child:
                        photo.child ??
                        CustomPaint(
                          painter: _GalleryArtPainter(
                            seed: photo.id.hashCode,
                            tint: photo.seedColor ?? colors.primary,
                            seedTint: colors.secondary,
                          ),
                          size: Size.infinite,
                        ),
                  ),
                ),
              ),
            ),
          ),
          if (photo.title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: SukoonSpacing.sm),
              child: Text(
                photo.title!,
                style: context.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: SukoonSpacing.lg),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                SukoonMediaIconButton(
                  icon: Icons.chevron_right,
                  label: 'السابقة',
                  color: Colors.white,
                  onTap: () => _move(-1),
                ),
                const SizedBox(width: SukoonSpacing.xl),
                SukoonMediaIconButton(
                  icon: Icons.chevron_left,
                  label: 'التالية',
                  color: Colors.white,
                  onTap: () => _move(1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// زر أيقونة دائري بسيط — small round icon button (module-local).
class SukoonMediaIconButton extends StatelessWidget {
  const SukoonMediaIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Icon(icon, color: color ?? context.colors.onSurface),
          ),
        ),
      ),
    );
  }
}

class _GalleryArtPainter extends CustomPainter {
  const _GalleryArtPainter({
    required this.seed,
    required this.tint,
    required this.seedTint,
  });

  final int seed;
  final Color tint;
  final Color seedTint;

  @override
  void paint(Canvas canvas, Size size) {
    final math.Random rng = math.Random(seed);
    final Rect rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color.lerp(tint, Colors.white, 0.45)!,
            Color.lerp(tint, Colors.black, 0.25)!,
          ],
        ).createShader(rect),
    );
    // Petal blobs.
    for (int i = 0; i < 5; i++) {
      final Offset c = Offset(
        rng.nextDouble() * size.width,
        rng.nextDouble() * size.height,
      );
      final double r = size.shortestSide * (0.18 + rng.nextDouble() * 0.3);
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = Colors.white.withValues(
            alpha: 0.10 + rng.nextDouble() * 0.12,
          ),
      );
    }
    // Golden seed dot.
    canvas.drawCircle(
      Offset(
        size.width * (0.25 + rng.nextDouble() * 0.5),
        size.height * (0.2 + rng.nextDouble() * 0.4),
      ),
      size.shortestSide * 0.07,
      Paint()..color = seedTint,
    );
  }

  @override
  bool shouldRepaint(_GalleryArtPainter old) =>
      old.seed != seed || old.tint != tint || old.seedTint != seedTint;
}
