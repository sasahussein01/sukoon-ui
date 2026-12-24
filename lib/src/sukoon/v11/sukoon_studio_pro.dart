// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// استوديو سكون برو (v11) — أدوات تصميم داخل التطبيق نفسه، كمكتبة
// قابلة للتضمين في أي تطبيق مطوّر: ملعب مكوّنات بخصائص حيّة وتوليد
// كود Dart، سوق ثيمات، استوديو أيقونات وحركة وصوت، وشبكة تخطيط
// للفحص. كل قسم ويدجت مستقلة بمدخل من سطر واحد.
// Sukoon Studio Pro (v11): embeddable in-app design-studio library —
// a component playground with live props + Dart code generation, a
// theme marketplace, icon / animation / sound studios, and a layout
// grid overlay with a spacing inspector. Every section is also a
// standalone widget other developers can drop into their own tools:
//
// ```dart
// SukoonStudioPro(onPresetApplied: (p) => setState(() => preset = p))
// SukoonComponentPlayground()
// SukoonGridOverlay(child: MyScreen())
// ```

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../filled_button.dart';
import '../../icon_button.dart';
import '../../icons.dart';
import '../../input_border.dart';
import '../../input_decorator.dart';
import '../../selectable_text.dart';
import '../../outlined_button.dart';
import '../../slider.dart';
import '../../switch.dart';
import '../../text_button.dart';
import '../../text_field.dart';
import '../../theme.dart';
import '../foundation/sukoon_icons.dart';
import '../foundation/sukoon_presets.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

// ---------------------------------------------------------------------------
// Playground model (pure, testable)
// ---------------------------------------------------------------------------

/// المكوّن المعروض في الملعب.
/// The component being edited in [SukoonComponentPlayground].
enum SukoonPlaygroundComponent {
  /// زر.
  button('Button', 'زر'),

  /// مفتاح تبديل.
  toggle('Toggle', 'مفتاح'),

  /// منزلق.
  slider('Slider', 'منزلق'),

  /// بطاقة.
  card('Card', 'بطاقة'),

  /// جزيرة سكون.
  island('Island', 'جزيرة');

  const SukoonPlaygroundComponent(this.label, this.arabicLabel);

  /// English display name.
  final String label;

  /// Arabic display name.
  final String arabicLabel;
}

/// نمط المكوّن في الملعب.
/// Visual variant of the playground component.
enum SukoonPlaygroundVariant {
  /// ممتلئ.
  filled('Filled', 'ممتلئ'),

  /// ملوّن خفيف.
  tonal('Tonal', 'ملوّن'),

  /// محدّد بإطار.
  outlined('Outlined', 'محدّد'),

  /// نصي.
  text('Text', 'نصي');

  const SukoonPlaygroundVariant(this.label, this.arabicLabel);

  /// English display name.
  final String label;

  /// Arabic display name.
  final String arabicLabel;
}

/// حجم المكوّن في الملعب.
/// Size step of the playground component.
enum SukoonPlaygroundSize {
  /// صغير.
  small('Small', 'صغير', 0.85),

  /// متوسط.
  medium('Medium', 'متوسط', 1.0),

  /// كبير.
  large('Large', 'كبير', 1.2);

  const SukoonPlaygroundSize(this.label, this.arabicLabel, this.scale);

  /// English display name.
  final String label;

  /// Arabic display name.
  final String arabicLabel;

  /// Multiplier applied to padding / type / control size.
  final double scale;
}

/// مواصفات مكوّن الملعب — قيمة ثابتة قابلة للنسخ والمقارنة، وهي
/// المدخل الوحيد لمولّد الكود.
/// Immutable playground specification; the single input of
/// [SukoonPlaygroundCodeGen.generate].
///
/// ```dart
/// const spec = SukoonPlaygroundSpec(label: 'ابدأ الآن');
/// final code = SukoonPlaygroundCodeGen.generate(spec);
/// ```
class SukoonPlaygroundSpec {
  const SukoonPlaygroundSpec({
    this.component = SukoonPlaygroundComponent.button,
    this.label = 'ابدأ الآن',
    this.variant = SukoonPlaygroundVariant.filled,
    this.size = SukoonPlaygroundSize.medium,
    this.enabled = true,
    this.preset = SukoonPreset.sukoon,
    this.value = 0.6,
  });

  /// Which component is previewed.
  final SukoonPlaygroundComponent component;

  /// Visible label text.
  final String label;

  /// Visual variant.
  final SukoonPlaygroundVariant variant;

  /// Size step.
  final SukoonPlaygroundSize size;

  /// Whether the previewed control is enabled.
  final bool enabled;

  /// Color preset applied to the preview.
  final SukoonPreset preset;

  /// Slider position / toggle threshold, 0..1.
  final double value;

  /// نسخة معدّلة من المواصفات.
  /// Returns a copy with the given fields replaced.
  SukoonPlaygroundSpec copyWith({
    SukoonPlaygroundComponent? component,
    String? label,
    SukoonPlaygroundVariant? variant,
    SukoonPlaygroundSize? size,
    bool? enabled,
    SukoonPreset? preset,
    double? value,
  }) {
    return SukoonPlaygroundSpec(
      component: component ?? this.component,
      label: label ?? this.label,
      variant: variant ?? this.variant,
      size: size ?? this.size,
      enabled: enabled ?? this.enabled,
      preset: preset ?? this.preset,
      value: value ?? this.value,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonPlaygroundSpec &&
      other.component == component &&
      other.label == label &&
      other.variant == variant &&
      other.size == size &&
      other.enabled == enabled &&
      other.preset == preset &&
      other.value == value;

  @override
  int get hashCode =>
      Object.hash(component, label, variant, size, enabled, preset, value);
}

/// تأثير الحركة في استوديو الحركة.
/// Entrance effect edited in [SukoonAnimationStudio].
enum SukoonStudioEffect {
  /// تلاشي.
  fade('Fade', 'تلاشي'),

  /// انزلاق.
  slide('Slide', 'انزلاق'),

  /// تكبير.
  scale('Scale', 'تكبير'),

  /// إزهار البذرة (توقيع سكون).
  bloom('Seed Bloom', 'إزهار البذرة'),

  /// مرن.
  elastic('Elastic', 'مرن');

  const SukoonStudioEffect(this.label, this.arabicLabel);

  /// English display name.
  final String label;

  /// Arabic display name.
  final String arabicLabel;
}

/// منحنى الحركة في استوديو الحركة.
/// Easing curve edited in [SukoonAnimationStudio].
enum SukoonStudioCurve {
  /// منحنى الإزهار بتجاوز لطيف.
  bloom('SukoonMotion.bloomCurve', 'إزهار'),

  /// منحنى السفر الهادئ.
  travel('SukoonMotion.travelCurve', 'سفر'),

  /// خروج سلس.
  easeOut('Curves.easeOutCubic', 'خروج سلس'),

  /// خروج مرن.
  elasticOut('Curves.elasticOut', 'مرن خارج'),

  /// ارتداد.
  bounceOut('Curves.bounceOut', 'ارتداد');

  const SukoonStudioCurve(this.codeName, this.arabicLabel);

  /// Dart expression emitted by the code generator.
  final String codeName;

  /// Arabic display name.
  final String arabicLabel;

  /// The live [Curve] this entry previews with.
  Curve get curve => switch (this) {
    SukoonStudioCurve.bloom => SukoonMotion.bloomCurve,
    SukoonStudioCurve.travel => SukoonMotion.travelCurve,
    SukoonStudioCurve.easeOut => Curves.easeOutCubic,
    SukoonStudioCurve.elasticOut => Curves.elasticOut,
    SukoonStudioCurve.bounceOut => Curves.bounceOut,
  };
}

/// أصوات واجهة سكون كما تظهر في استوديو الصوت — مرآة خفيفة لأسماء
/// `SukoonSound` دون سحب مشغّل الصوت نفسه إلى أداة التصميم.
/// Sukoon UI sound names for the sound studio: a light mirror of
/// `SukoonSound` so the studio does not pull in the audio player.
/// [codeName] is the `SukoonSound` expression the generator emits.
enum SukoonStudioSound {
  /// نقرة.
  tap('نقرة', 'SukoonSound.tap'),

  /// تشغيل مفتاح.
  toggleOn('تشغيل مفتاح', 'SukoonSound.toggleOn'),

  /// إطفاء مفتاح.
  toggleOff('إطفاء مفتاح', 'SukoonSound.toggleOff'),

  /// نجاح.
  success('نجاح', 'SukoonSound.success'),

  /// خطأ.
  error('خطأ', 'SukoonSound.error'),

  /// إزهار.
  bloom('إزهار', 'SukoonSound.bloom'),

  /// تكة منزلق.
  tick('تكة', 'SukoonSound.tick');

  const SukoonStudioSound(this.arabicLabel, this.codeName);

  /// Arabic display name.
  final String arabicLabel;

  /// `SukoonSound` expression emitted by the code generator.
  final String codeName;
}

/// مولّد كود Dart النقي لاستوديو برو — بلا ويدجت، قابل للاختبار
/// وإعادة الاستخدام في أدوات أخرى (CLI، إضافات محرّر…).
/// Pure Dart code generator for Studio Pro: no widgets, fully
/// testable, reusable from CLIs or editor tooling.
///
/// ```dart
/// final code = SukoonPlaygroundCodeGen.generate(
///   const SukoonPlaygroundSpec(label: 'تابع'),
/// );
/// ```
abstract final class SukoonPlaygroundCodeGen {
  /// يولّد كود المكوّن من [spec].
  /// Generates the component snippet for [spec].
  static String generate(SukoonPlaygroundSpec spec) {
    final String label = _escape(spec.label);
    final String presetNote = spec.preset == SukoonPreset.sukoon
        ? ''
        : '// الثيم: SukoonTheme.light(preset: SukoonPreset.${spec.preset.name})\n';
    final String body = switch (spec.component) {
      SukoonPlaygroundComponent.button => _button(spec, label),
      SukoonPlaygroundComponent.toggle => _toggle(spec),
      SukoonPlaygroundComponent.slider => _slider(spec),
      SukoonPlaygroundComponent.card => _card(spec, label),
      SukoonPlaygroundComponent.island => _island(spec, label),
    };
    return '$presetNote$body';
  }

  static String _button(SukoonPlaygroundSpec spec, String label) {
    final String widget = switch (spec.variant) {
      SukoonPlaygroundVariant.filled => 'FilledButton',
      SukoonPlaygroundVariant.tonal => 'FilledButton.tonal',
      SukoonPlaygroundVariant.outlined => 'OutlinedButton',
      SukoonPlaygroundVariant.text => 'TextButton',
    };
    final double padH = (24 * spec.size.scale).roundToDouble();
    final double padV = (14 * spec.size.scale).roundToDouble();
    return '$widget(\n'
        '  onPressed: ${spec.enabled ? '() {}' : 'null'},\n'
        '  style: $widget.styleFrom(\n'
        '    padding: const EdgeInsets.symmetric(\n'
        '      horizontal: ${padH.toStringAsFixed(0)},\n'
        '      vertical: ${padV.toStringAsFixed(0)},\n'
        '    ),\n'
        '    shape: const SukoonPetalBorder(),\n'
        '  ),\n'
        "  child: const Text('$label'),\n"
        ')';
  }

  static String _toggle(SukoonPlaygroundSpec spec) {
    final bool on = spec.value >= 0.5;
    return 'Switch(\n'
        '  value: $on,\n'
        '  onChanged: ${spec.enabled ? '(bool v) {}' : 'null'},\n'
        ')';
  }

  static String _slider(SukoonPlaygroundSpec spec) {
    return 'Slider(\n'
        '  value: ${spec.value.toStringAsFixed(2)},\n'
        '  onChanged: ${spec.enabled ? '(double v) {}' : 'null'},\n'
        ')';
  }

  static String _card(SukoonPlaygroundSpec spec, String label) {
    final double pad = (SukoonSpacing.lg * spec.size.scale).roundToDouble();
    return 'Container(\n'
        '  padding: const EdgeInsets.all(${pad.toStringAsFixed(0)}),\n'
        '  decoration: BoxDecoration(\n'
        '    color: Theme.of(context).colorScheme.surfaceContainerLow,\n'
        '    borderRadius: SukoonRadius.petal,\n'
        '  ),\n'
        '  child: Row(\n'
        '    children: [\n'
        '      const SukoonSeedDot(),\n'
        '      const SizedBox(width: SukoonSpacing.sm),\n'
        "      Text('$label'),\n"
        '    ],\n'
        '  ),\n'
        ')';
  }

  static String _island(SukoonPlaygroundSpec spec, String label) {
    return 'Container(\n'
        '  padding: const EdgeInsets.symmetric(\n'
        '    horizontal: SukoonSpacing.lg,\n'
        '    vertical: SukoonSpacing.sm,\n'
        '  ),\n'
        '  decoration: BoxDecoration(\n'
        '    color: Theme.of(context).colorScheme.inverseSurface,\n'
        '    borderRadius: BorderRadius.circular(SukoonRadius.pill),\n'
        '  ),\n'
        '  child: Row(\n'
        '    mainAxisSize: MainAxisSize.min,\n'
        '    children: [\n'
        '      const SukoonSeedDot(),\n'
        '      const SizedBox(width: SukoonSpacing.sm),\n'
        "      Text('$label'),\n"
        '    ],\n'
        '  ),\n'
        ')';
  }

  /// كود أيقونة بذرة واحدة.
  /// Snippet for one seed icon.
  static String iconCode(
    SukoonIconName name, {
    double size = 28,
    bool filled = false,
    String? colorExpression,
  }) {
    final StringBuffer out = StringBuffer()
      ..write('SukoonIcon(\n  SukoonIconName.${name.name},\n')
      ..write('  size: ${size.toStringAsFixed(0)},\n');
    if (filled) {
      out.write('  filled: true,\n');
    }
    if (colorExpression != null) {
      out.write('  color: $colorExpression,\n');
    }
    out.write(')');
    return out.toString();
  }

  /// كود تأثير دخول واحد.
  /// Snippet for one entrance effect.
  static String animationCode({
    required SukoonStudioEffect effect,
    required int durationMs,
    required SukoonStudioCurve curve,
  }) {
    final String duration = 'Duration(milliseconds: $durationMs)';
    final String tween = switch (effect) {
      SukoonStudioEffect.fade =>
        'Tween<double>(begin: 0, end: 1).animate(\n'
            '    CurvedAnimation(parent: controller, curve: ${curve.codeName}),\n'
            '  )',
      SukoonStudioEffect.slide =>
        'Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)\n'
            '      .animate(CurvedAnimation(\n'
            '        parent: controller,\n'
            '        curve: ${curve.codeName},\n'
            '      ))',
      SukoonStudioEffect.scale ||
      SukoonStudioEffect.bloom ||
      SukoonStudioEffect.elastic =>
        'Tween<double>(begin: ${effect == SukoonStudioEffect.bloom ? '0.86' : '0.8'}, end: 1)\n'
            '      .animate(CurvedAnimation(\n'
            '        parent: controller,\n'
            '        curve: ${curve.codeName},\n'
            '      ))',
    };
    final String wrapper = switch (effect) {
      SukoonStudioEffect.fade =>
        'FadeTransition(opacity: animation, child: child)',
      SukoonStudioEffect.slide =>
        'SlideTransition(position: animation, child: child)',
      SukoonStudioEffect.scale ||
      SukoonStudioEffect.bloom ||
      SukoonStudioEffect.elastic =>
        'ScaleTransition(scale: animation, child: child)',
    };
    return 'final controller = AnimationController(\n'
        '  vsync: this,\n'
        '  duration: const $duration,\n'
        ');\n'
        'final animation = $tween;\n'
        'controller.forward();\n'
        '// في build:\n'
        '$wrapper';
  }

  /// كود تسلسل أصوات مركّب في الاستوديو.
  /// Snippet for a composed sound sequence.
  static String soundSequenceCode(List<SukoonStudioSound> sequence) {
    if (sequence.isEmpty) {
      return '// أضف أصواتًا من الاستوديو لتوليد التسلسل';
    }
    final StringBuffer out = StringBuffer()
      ..writeln('Future<void> playSukoonSequence() async {')
      ..writeln('  SukoonSounds.instance.enabled = true;');
    for (int i = 0; i < sequence.length; i++) {
      out.writeln(
        '  await SukoonSounds.instance.play(${sequence[i].codeName});',
      );
      if (i < sequence.length - 1) {
        out.writeln(
          '  await Future<void>.delayed(const Duration(milliseconds: 260));',
        );
      }
    }
    out.write('}');
    return out.toString();
  }

  /// كود تطبيق ثيم من السوق.
  /// Snippet applying a marketplace preset.
  static String presetCode(SukoonPreset preset) {
    return 'MaterialApp(\n'
        '  theme: SukoonTheme.light(preset: SukoonPreset.${preset.name}),\n'
        '  darkTheme: SukoonTheme.dark(preset: SukoonPreset.${preset.name}),\n'
        '  home: const HomePage(),\n'
        ')';
  }

  static String _escape(String text) =>
      text.replaceAll(r'\', r'\\').replaceAll("'", r"\'").replaceAll('\n', ' ');
}

// ---------------------------------------------------------------------------
// Shared studio chrome
// ---------------------------------------------------------------------------

/// لوحة كود مع زر نسخ — تُستخدم في كل أقسام الاستوديو وقابلة
/// لإعادة الاستخدام وحدها في أدوات المطوّر.
/// Code panel with a copy button; used by every studio section and
/// reusable on its own in developer tooling.
///
/// ```dart
/// SukoonCodePanel(code: SukoonPlaygroundCodeGen.generate(spec))
/// ```
class SukoonCodePanel extends StatefulWidget {
  const SukoonCodePanel({super.key, required this.code, this.onCopied});

  /// Dart source to display (LTR, monospaced).
  final String code;

  /// Called after the code was copied to the clipboard.
  final VoidCallback? onCopied;

  @override
  State<SukoonCodePanel> createState() => _SukoonCodePanelState();
}

class _SukoonCodePanelState extends State<SukoonCodePanel> {
  bool _copied = false;
  Timer? _timer;

  @override
  void didUpdateWidget(SukoonCodePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.code != widget.code) {
      _copied = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) {
      return;
    }
    setState(() => _copied = true);
    widget.onCopied?.call();
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'الكود المولّد',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsetsDirectional.fromSTEB(
          SukoonSpacing.md,
          SukoonSpacing.sm,
          SukoonSpacing.xs,
          SukoonSpacing.md,
        ),
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: SukoonRadius.petal,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                const SukoonSeedDot(size: 7),
                const SizedBox(width: SukoonSpacing.xs),
                Text(
                  'Dart',
                  style: TextStyle(
                    color: scheme.onInverseSurface.withValues(alpha: 0.7),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Semantics(
                  button: true,
                  label: _copied ? 'تم نسخ الكود' : 'نسخ الكود',
                  child: GestureDetector(
                    onTap: _copy,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SukoonSpacing.sm,
                        vertical: SukoonSpacing.xs,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            _copied ? Icons.check : Icons.content_copy,
                            size: 16,
                            color: scheme.inversePrimary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _copied ? 'تم النسخ' : 'نسخ',
                            style: TextStyle(
                              color: scheme.inversePrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Directionality(
              textDirection: TextDirection.ltr,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SelectableText(
                  widget.code,
                  style: TextStyle(
                    color: scheme.onInverseSurface,
                    fontFamily: 'monospace',
                    fontSize: 12.5,
                    height: 1.45,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// عنوان قسم داخل الاستوديو مع نقطة البذرة.
/// Studio section heading with the golden seed dot.
class _StudioHeading extends StatelessWidget {
  const _StudioHeading(this.title, {this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.only(top: 7),
          child: SukoonSeedDot(size: 8),
        ),
        const SizedBox(width: SukoonSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: TextStyle(
                  color: scheme.onSurface,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// شريحة اختيار بتلة الشكل.
/// Petal-shaped selectable chip used across the studio.
class _StudioChip extends StatelessWidget {
  const _StudioChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.leading,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: reduceMotion ? Duration.zero : SukoonMotion.quick,
          curve: SukoonMotion.travelCurve,
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(
            horizontal: SukoonSpacing.md,
            vertical: SukoonSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: selected
                ? scheme.primaryContainer
                : scheme.surfaceContainerLow,
            borderRadius: SukoonRadius.petalSmall,
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (leading != null) ...<Widget>[
                leading!,
                const SizedBox(width: SukoonSpacing.xs),
              ],
              Text(
                label,
                style: TextStyle(
                  color: selected
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                  fontSize: 13.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// صف تسمية + أداة تحكّم في لوحة الخصائص.
/// Label + control row in a props panel.
class _PropRow extends StatelessWidget {
  const _PropRow({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SukoonSpacing.xs),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// سطح معاينة هادئ بنقاط شبكية خفيفة.
/// Calm dotted preview stage.
class _PreviewStage extends StatelessWidget {
  const _PreviewStage({required this.child, this.minHeight = 150});

  final Widget child;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: minHeight),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: SukoonRadius.petal,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: CustomPaint(
        painter: _DotGridPainter(color: scheme.outlineVariant),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(SukoonSpacing.lg),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color.withValues(alpha: 0.55);
    const double step = 24;
    for (double x = step; x < size.width; x += step) {
      for (double y = step; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotGridPainter oldDelegate) => oldDelegate.color != color;
}

// ---------------------------------------------------------------------------
// Component playground
// ---------------------------------------------------------------------------

/// ملعب المكوّنات: اختر مكوّنًا وعدّل خصائصه حيًّا، عاينه بثيمه،
/// وانسخ كود Dart المولّد. ويدجت مكتبة مستقلة.
/// Component playground: pick a component, edit its props live,
/// preview it under any preset, and copy the generated Dart.
/// A standalone library widget — embed it in your own dev tools:
///
/// ```dart
/// SukoonComponentPlayground(
///   onSpecChanged: (spec) => debugPrint('$spec'),
/// )
/// ```
class SukoonComponentPlayground extends StatefulWidget {
  const SukoonComponentPlayground({
    super.key,
    this.initialSpec = const SukoonPlaygroundSpec(),
    this.onSpecChanged,
  });

  /// Starting specification.
  final SukoonPlaygroundSpec initialSpec;

  /// Called on every prop edit with the new specification.
  final ValueChanged<SukoonPlaygroundSpec>? onSpecChanged;

  @override
  State<SukoonComponentPlayground> createState() =>
      _SukoonComponentPlaygroundState();
}

class _SukoonComponentPlaygroundState extends State<SukoonComponentPlayground> {
  late SukoonPlaygroundSpec _spec;
  late final TextEditingController _labelController;

  @override
  void initState() {
    super.initState();
    _spec = widget.initialSpec;
    _labelController = TextEditingController(text: _spec.label);
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  void _update(SukoonPlaygroundSpec next) {
    setState(() => _spec = next);
    widget.onSpecChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      children: <Widget>[
        const _StudioHeading(
          'ملعب المكوّنات',
          subtitle: 'عدّل الخصائص وشاهد المعاينة والكود يتحدّثان فورًا',
        ),
        const SizedBox(height: SukoonSpacing.md),
        Wrap(
          spacing: SukoonSpacing.xs,
          runSpacing: SukoonSpacing.xs,
          children: <Widget>[
            for (final SukoonPlaygroundComponent c
                in SukoonPlaygroundComponent.values)
              _StudioChip(
                label: c.arabicLabel,
                selected: _spec.component == c,
                onTap: () => _update(_spec.copyWith(component: c)),
              ),
          ],
        ),
        const SizedBox(height: SukoonSpacing.md),
        _PreviewStage(child: _preview(context)),
        const SizedBox(height: SukoonSpacing.md),
        _PropRow(
          label: 'النص',
          child: TextField(
            controller: _labelController,
            onChanged: (String v) => _update(_spec.copyWith(label: v)),
            decoration: InputDecoration(
              isDense: true,
              hintText: 'نص المكوّن',
              border: const OutlineInputBorder(
                borderRadius: SukoonRadius.petalSmallFixed,
              ),
            ),
          ),
        ),
        _PropRow(
          label: 'النمط',
          child: Wrap(
            spacing: SukoonSpacing.xs,
            runSpacing: SukoonSpacing.xs,
            children: <Widget>[
              for (final SukoonPlaygroundVariant v
                  in SukoonPlaygroundVariant.values)
                _StudioChip(
                  label: v.arabicLabel,
                  selected: _spec.variant == v,
                  onTap: () => _update(_spec.copyWith(variant: v)),
                ),
            ],
          ),
        ),
        _PropRow(
          label: 'الحجم',
          child: Wrap(
            spacing: SukoonSpacing.xs,
            runSpacing: SukoonSpacing.xs,
            children: <Widget>[
              for (final SukoonPlaygroundSize s in SukoonPlaygroundSize.values)
                _StudioChip(
                  label: s.arabicLabel,
                  selected: _spec.size == s,
                  onTap: () => _update(_spec.copyWith(size: s)),
                ),
            ],
          ),
        ),
        _PropRow(
          label: 'القيمة',
          child: Slider(
            value: _spec.value.clamp(0, 1),
            onChanged: _spec.enabled
                ? (double v) => _update(_spec.copyWith(value: v))
                : null,
          ),
        ),
        _PropRow(
          label: 'مفعّل',
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Switch(
              value: _spec.enabled,
              onChanged: (bool v) => _update(_spec.copyWith(enabled: v)),
            ),
          ),
        ),
        _PropRow(
          label: 'الثيم',
          child: SizedBox(
            height: 44,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  for (final SukoonPreset p in SukoonPreset.values)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: SukoonSpacing.xs,
                      ),
                      child: _StudioChip(
                        label: p.arabicLabel,
                        selected: _spec.preset == p,
                        leading: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: p.seed,
                            shape: BoxShape.circle,
                            border: Border.all(color: p.accent, width: 2),
                          ),
                        ),
                        onTap: () => _update(_spec.copyWith(preset: p)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: SukoonSpacing.sm),
        Text(
          'الكود المولّد',
          style: TextStyle(
            color: scheme.onSurface,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: SukoonSpacing.xs),
        SukoonCodePanel(code: SukoonPlaygroundCodeGen.generate(_spec)),
      ],
    );
  }

  Widget _preview(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final ThemeData previewTheme = Theme.of(context)
        .copyWith(colorScheme: _spec.preset.colorScheme(brightness));
    return Theme(
      data: previewTheme,
      child: Builder(
        builder: (BuildContext context) {
          final ColorScheme scheme = Theme.of(context).colorScheme;
          final double scale = _spec.size.scale;
          final String label = _spec.label.isEmpty ? 'سكون' : _spec.label;
          return switch (_spec.component) {
            SukoonPlaygroundComponent.button => _previewButton(label, scale),
            SukoonPlaygroundComponent.toggle => Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Switch(
                  value: _spec.value >= 0.5,
                  onChanged: _spec.enabled
                      ? (bool v) => _update(_spec.copyWith(value: v ? 1 : 0))
                      : null,
                ),
                const SizedBox(width: SukoonSpacing.sm),
                Text(
                  label,
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 15 * scale,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SukoonPlaygroundComponent.slider => SizedBox(
              width: 260,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const SukoonSeedDot(size: 7),
                      const SizedBox(width: SukoonSpacing.xs),
                      Expanded(
                        child: Text(
                          label,
                          style: TextStyle(
                            color: scheme.onSurface,
                            fontSize: 15 * scale,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '${(_spec.value * 100).round()}٪',
                        style: TextStyle(color: scheme.primary),
                      ),
                    ],
                  ),
                  Slider(
                    value: _spec.value.clamp(0, 1),
                    onChanged: _spec.enabled
                        ? (double v) => _update(_spec.copyWith(value: v))
                        : null,
                  ),
                ],
              ),
            ),
            SukoonPlaygroundComponent.card => Container(
              width: 280,
              padding: EdgeInsets.all(SukoonSpacing.lg * scale),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: SukoonRadius.petal,
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const SukoonSeedDot(),
                      const SizedBox(width: SukoonSpacing.sm),
                      Expanded(
                        child: Text(
                          label,
                          style: TextStyle(
                            color: scheme.onSurface,
                            fontSize: 17 * scale,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: SukoonSpacing.xs),
                  Text(
                    'بطاقة بتلة هادئة بنقطة بذرة ذهبية',
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontSize: 13 * scale,
                    ),
                  ),
                ],
              ),
            ),
            SukoonPlaygroundComponent.island => Container(
              padding: EdgeInsets.symmetric(
                horizontal: SukoonSpacing.lg * scale,
                vertical: SukoonSpacing.sm * scale,
              ),
              decoration: BoxDecoration(
                color: scheme.inverseSurface,
                borderRadius: BorderRadius.circular(SukoonRadius.pill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const SukoonSeedDot(),
                  const SizedBox(width: SukoonSpacing.sm),
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: scheme.onInverseSurface,
                        fontSize: 14 * scale,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          };
        },
      ),
    );
  }

  Widget _previewButton(String label, double scale) {
    final EdgeInsets padding = EdgeInsets.symmetric(
      horizontal: 24 * scale,
      vertical: 14 * scale,
    );
    final Text child = Text(label, style: TextStyle(fontSize: 15 * scale));
    final VoidCallback? onPressed = _spec.enabled ? () {} : null;
    return switch (_spec.variant) {
      SukoonPlaygroundVariant.filled => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          padding: padding,
          shape: const SukoonPetalBorder(),
        ),
        child: child,
      ),
      SukoonPlaygroundVariant.tonal => FilledButton.tonal(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          padding: padding,
          shape: const SukoonPetalBorder(),
        ),
        child: child,
      ),
      SukoonPlaygroundVariant.outlined => OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: padding,
          shape: const SukoonPetalBorder(),
        ),
        child: child,
      ),
      SukoonPlaygroundVariant.text => TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          padding: padding,
          shape: const SukoonPetalBorder(),
        ),
        child: child,
      ),
    };
  }
}

// ---------------------------------------------------------------------------
// Theme marketplace
// ---------------------------------------------------------------------------

/// سوق الثيمات: كل [SukoonPreset] ببطاقة معاينة مصغّرة؛ اللمس يطبّق
/// عبر [onPresetApplied] ويعرض كود التطبيق.
/// Theme marketplace: every [SukoonPreset] as a mini-preview card;
/// tapping applies it through [onPresetApplied] and shows the code.
///
/// ```dart
/// SukoonThemeMarketplace(
///   onPresetApplied: (p) => setState(() => preset = p),
/// )
/// ```
class SukoonThemeMarketplace extends StatefulWidget {
  const SukoonThemeMarketplace({
    super.key,
    this.initialPreset = SukoonPreset.sukoon,
    this.onPresetApplied,
  });

  /// Preset marked selected at first build.
  final SukoonPreset initialPreset;

  /// Called when the user taps a preset card.
  final ValueChanged<SukoonPreset>? onPresetApplied;

  @override
  State<SukoonThemeMarketplace> createState() => _SukoonThemeMarketplaceState();
}

class _SukoonThemeMarketplaceState extends State<SukoonThemeMarketplace> {
  late SukoonPreset _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialPreset;
  }

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    return ListView(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      children: <Widget>[
        const _StudioHeading(
          'سوق الثيمات',
          subtitle: 'المس أي ثيم لتطبيقه على تطبيقك فورًا',
        ),
        const SizedBox(height: SukoonSpacing.md),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 190,
            mainAxisExtent: 168,
            crossAxisSpacing: SukoonSpacing.sm,
            mainAxisSpacing: SukoonSpacing.sm,
          ),
          itemCount: SukoonPreset.values.length,
          itemBuilder: (BuildContext context, int index) {
            final SukoonPreset preset = SukoonPreset.values[index];
            return _PresetCard(
              preset: preset,
              scheme: preset.colorScheme(brightness),
              selected: preset == _selected,
              onTap: () {
                setState(() => _selected = preset);
                widget.onPresetApplied?.call(preset);
              },
            );
          },
        ),
        const SizedBox(height: SukoonSpacing.md),
        SukoonCodePanel(code: SukoonPlaygroundCodeGen.presetCode(_selected)),
      ],
    );
  }
}

class _PresetCard extends StatelessWidget {
  const _PresetCard({
    required this.preset,
    required this.scheme,
    required this.selected,
    required this.onTap,
  });

  final SukoonPreset preset;
  final ColorScheme scheme;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme ambient = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'ثيم ${preset.arabicLabel}',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(SukoonSpacing.sm),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: SukoonRadius.petal,
            border: Border.all(
              color: selected ? scheme.primary : ambient.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      preset.arabicLabel,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (selected)
                    Icon(Icons.check_circle, size: 18, color: scheme.primary),
                ],
              ),
              Text(
                preset.label,
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontSize: 11.5,
                ),
              ),
              const SizedBox(height: SukoonSpacing.sm),
              // Mini preview: card + button + seed dot in preset colors.
              Container(
                padding: const EdgeInsets.all(SukoonSpacing.xs),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: SukoonRadius.petalSmall,
                ),
                child: Row(
                  children: <Widget>[
                    SukoonSeedDot(size: 7, color: scheme.tertiary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: SukoonSpacing.xs),
              Container(
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: SukoonRadius.petalSmall,
                ),
                child: Text(
                  'ابدأ',
                  style: TextStyle(
                    color: scheme.onPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              Row(
                children: <Widget>[
                  for (final Color swatch in <Color>[
                    scheme.primary,
                    scheme.primaryContainer,
                    scheme.tertiary,
                    scheme.surfaceContainerHigh,
                  ])
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 4),
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: swatch,
                          shape: BoxShape.circle,
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Icon studio
// ---------------------------------------------------------------------------

/// استوديو الأيقونات: شبكة أيقونات البذرة كلها مع تحكّم بالحجم
/// والامتلاء واللون وكود جاهز للنسخ.
/// Icon studio: the full seed-icon grid with size / fill / color
/// controls and copyable code.
///
/// ```dart
/// const SukoonIconStudio()
/// ```
class SukoonIconStudio extends StatefulWidget {
  const SukoonIconStudio({super.key, this.onIconSelected});

  /// Called when an icon cell is tapped.
  final ValueChanged<SukoonIconName>? onIconSelected;

  @override
  State<SukoonIconStudio> createState() => _SukoonIconStudioState();
}

class _SukoonIconStudioState extends State<SukoonIconStudio> {
  SukoonIconName _selected = SukoonIconName.home;
  double _size = 32;
  bool _filled = false;
  int _colorIndex = 0;

  static const List<(String, String)> _colorChoices = <(String, String)>[
    ('أساسي', 'Theme.of(context).colorScheme.primary'),
    ('بذرة ذهبية', 'Theme.of(context).colorScheme.tertiary'),
    ('حبر', 'Theme.of(context).colorScheme.onSurface'),
  ];

  Color _resolveColor(ColorScheme scheme) => switch (_colorIndex) {
    0 => scheme.primary,
    1 => scheme.tertiary,
    _ => scheme.onSurface,
  };

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color iconColor = _resolveColor(scheme);
    return ListView(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      children: <Widget>[
        const _StudioHeading(
          'استوديو الأيقونات',
          subtitle: 'أيقونات بذرة سكون الأصلية — اختر وعدّل وانسخ',
        ),
        const SizedBox(height: SukoonSpacing.md),
        _PreviewStage(
          minHeight: 130,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SukoonIcon(
                _selected,
                size: _size,
                color: iconColor,
                filled: _filled,
                semanticLabel: _selected.arabicLabel,
              ),
              const SizedBox(height: SukoonSpacing.xs),
              Text(
                '${_selected.arabicLabel} · ${_selected.label}',
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        _PropRow(
          label: 'الحجم',
          child: Slider(
            value: _size,
            min: 16,
            max: 64,
            divisions: 24,
            label: _size.round().toString(),
            onChanged: (double v) => setState(() => _size = v),
          ),
        ),
        _PropRow(
          label: 'اللون',
          child: Wrap(
            spacing: SukoonSpacing.xs,
            runSpacing: SukoonSpacing.xs,
            children: <Widget>[
              for (int i = 0; i < _colorChoices.length; i++)
                _StudioChip(
                  label: _colorChoices[i].$1,
                  selected: _colorIndex == i,
                  onTap: () => setState(() => _colorIndex = i),
                ),
            ],
          ),
        ),
        _PropRow(
          label: 'ممتلئة',
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Switch(
              value: _filled,
              onChanged: (bool v) => setState(() => _filled = v),
            ),
          ),
        ),
        const SizedBox(height: SukoonSpacing.sm),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 76,
            mainAxisExtent: 76,
            crossAxisSpacing: SukoonSpacing.xs,
            mainAxisSpacing: SukoonSpacing.xs,
          ),
          itemCount: SukoonIconName.values.length,
          itemBuilder: (BuildContext context, int index) {
            final SukoonIconName name = SukoonIconName.values[index];
            final bool selected = name == _selected;
            return Semantics(
              button: true,
              selected: selected,
              label: 'أيقونة ${name.arabicLabel}',
              child: GestureDetector(
                onTap: () {
                  setState(() => _selected = name);
                  widget.onIconSelected?.call(name);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: selected
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerLow,
                    borderRadius: SukoonRadius.petalSmall,
                    border: Border.all(
                      color: selected ? scheme.primary : scheme.outlineVariant,
                      width: selected ? 1.6 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      SukoonIcon(
                        name,
                        size: 26,
                        color: selected
                            ? scheme.onPrimaryContainer
                            : scheme.onSurfaceVariant,
                        filled: _filled,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        name.arabicLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: SukoonSpacing.md),
        SukoonCodePanel(
          code: SukoonPlaygroundCodeGen.iconCode(
            _selected,
            size: _size,
            filled: _filled,
            colorExpression: _colorChoices[_colorIndex].$2,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Animation studio
// ---------------------------------------------------------------------------

/// استوديو الحركة: اختر التأثير والمدة والمنحنى، أعد التشغيل،
/// وانسخ الكود. يحترم تقليل الحركة في النظام.
/// Animation studio: pick effect, duration and curve, replay the
/// preview, copy the code. Honors reduced-motion.
///
/// ```dart
/// const SukoonAnimationStudio()
/// ```
class SukoonAnimationStudio extends StatefulWidget {
  const SukoonAnimationStudio({super.key});

  @override
  State<SukoonAnimationStudio> createState() => _SukoonAnimationStudioState();
}

class _SukoonAnimationStudioState extends State<SukoonAnimationStudio>
    with SingleTickerProviderStateMixin {
  SukoonStudioEffect _effect = SukoonStudioEffect.bloom;
  SukoonStudioCurve _curve = SukoonStudioCurve.bloom;
  double _durationMs = 460;
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _durationMs.round()),
      value: 1,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _replay() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      return;
    }
    _controller.duration = Duration(milliseconds: _durationMs.round());
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    return ListView(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      children: <Widget>[
        const _StudioHeading(
          'استوديو الحركة',
          subtitle: 'إزهار البذرة وتأثيرات الدخول الهادئة',
        ),
        const SizedBox(height: SukoonSpacing.md),
        _PreviewStage(child: _animatedPreview(context)),
        if (reduceMotion)
          Padding(
            padding: const EdgeInsets.only(top: SukoonSpacing.xs),
            child: Text(
              'تقليل الحركة مفعّل في النظام — المعاينة ثابتة احترامًا له',
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12.5),
            ),
          ),
        const SizedBox(height: SukoonSpacing.sm),
        _PropRow(
          label: 'التأثير',
          child: Wrap(
            spacing: SukoonSpacing.xs,
            runSpacing: SukoonSpacing.xs,
            children: <Widget>[
              for (final SukoonStudioEffect e in SukoonStudioEffect.values)
                _StudioChip(
                  label: e.arabicLabel,
                  selected: _effect == e,
                  onTap: () {
                    setState(() {
                      _effect = e;
                      if (e == SukoonStudioEffect.elastic) {
                        _curve = SukoonStudioCurve.elasticOut;
                      }
                    });
                    _replay();
                  },
                ),
            ],
          ),
        ),
        _PropRow(
          label: 'المنحنى',
          child: Wrap(
            spacing: SukoonSpacing.xs,
            runSpacing: SukoonSpacing.xs,
            children: <Widget>[
              for (final SukoonStudioCurve c in SukoonStudioCurve.values)
                _StudioChip(
                  label: c.arabicLabel,
                  selected: _curve == c,
                  onTap: () {
                    setState(() => _curve = c);
                    _replay();
                  },
                ),
            ],
          ),
        ),
        _PropRow(
          label: 'المدة',
          child: Row(
            children: <Widget>[
              Expanded(
                child: Slider(
                  value: _durationMs,
                  min: 120,
                  max: 1600,
                  divisions: 37,
                  onChanged: (double v) => setState(() => _durationMs = v),
                  onChangeEnd: (_) => _replay(),
                ),
              ),
              SizedBox(
                width: 64,
                child: Text(
                  '${_durationMs.round()}ms',
                  textAlign: TextAlign.end,
                  style: TextStyle(color: scheme.primary),
                ),
              ),
            ],
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            onPressed: _replay,
            style: FilledButton.styleFrom(shape: const SukoonPetalBorder()),
            icon: const Icon(Icons.replay, size: 18),
            label: const Text('إعادة التشغيل'),
          ),
        ),
        const SizedBox(height: SukoonSpacing.md),
        SukoonCodePanel(
          code: SukoonPlaygroundCodeGen.animationCode(
            effect: _effect,
            durationMs: _durationMs.round(),
            curve: _curve,
          ),
        ),
      ],
    );
  }

  Widget _animatedPreview(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Widget card = Container(
      width: 220,
      padding: const EdgeInsets.all(SukoonSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: SukoonRadius.petal,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const SukoonSeedDot(size: 12),
          const SizedBox(height: SukoonSpacing.sm),
          Text(
            'إزهار البذرة',
            style: TextStyle(
              color: scheme.onPrimaryContainer,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            _effect.arabicLabel,
            style: TextStyle(
              color: scheme.onPrimaryContainer.withValues(alpha: 0.75),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
    final Animation<double> curved = CurvedAnimation(
      parent: _controller,
      curve: _curve.curve,
    );
    return AnimatedBuilder(
      animation: curved,
      builder: (BuildContext context, Widget? child) {
        final double t = curved.value;
        return switch (_effect) {
          SukoonStudioEffect.fade => Opacity(
            opacity: t.clamp(0, 1),
            child: child,
          ),
          SukoonStudioEffect.slide => Transform.translate(
            offset: Offset(0, (1 - t) * 36),
            child: Opacity(opacity: t.clamp(0, 1), child: child),
          ),
          SukoonStudioEffect.scale => Transform.scale(
            scale: 0.8 + 0.2 * t,
            child: child,
          ),
          SukoonStudioEffect.bloom => Transform.scale(
            scale: 0.86 + 0.14 * t,
            child: Opacity(opacity: t.clamp(0, 1), child: child),
          ),
          SukoonStudioEffect.elastic => Transform.scale(
            scale: 0.8 + 0.2 * t,
            child: child,
          ),
        };
      },
      child: card,
    );
  }
}

// ---------------------------------------------------------------------------
// Sound studio
// ---------------------------------------------------------------------------

/// استوديو الصوت: شغّل أصوات الواجهة، ركّب تسلسلًا من رقائق،
/// شغّله وانسخ كوده. التشغيل الفعلي عبر [onPlaySound] حتى تبقى
/// الأداة خفيفة؛ بدونها يُبثّ الاسم فقط عبر [onSequenceChanged].
/// Sound studio: play UI sounds, compose a sequence from chips,
/// play it back and copy its code. Actual playback goes through
/// [onPlaySound] (wire it to `SukoonSounds`) so the tool stays light.
///
/// ```dart
/// SukoonSoundStudio(
///   onPlaySound: (s) => SukoonSounds.instance.play(
///     SukoonSound.values.byName(s.name),
///   ),
/// )
/// ```
class SukoonSoundStudio extends StatefulWidget {
  const SukoonSoundStudio({
    super.key,
    this.onPlaySound,
    this.onSequenceChanged,
  });

  /// Plays one sound. Null = silent preview (sequence still composes).
  final ValueChanged<SukoonStudioSound>? onPlaySound;

  /// Called whenever the composed sequence changes.
  final ValueChanged<List<SukoonStudioSound>>? onSequenceChanged;

  @override
  State<SukoonSoundStudio> createState() => _SukoonSoundStudioState();
}

class _SukoonSoundStudioState extends State<SukoonSoundStudio> {
  final List<SukoonStudioSound> _sequence = <SukoonStudioSound>[];
  int _playingIndex = -1;
  bool _playing = false;

  void _notify() =>
      widget.onSequenceChanged?.call(List<SukoonStudioSound>.of(_sequence));

  Future<void> _playSequence() async {
    if (_playing || _sequence.isEmpty) {
      return;
    }
    setState(() => _playing = true);
    for (int i = 0; i < _sequence.length; i++) {
      if (!mounted) {
        return;
      }
      setState(() => _playingIndex = i);
      widget.onPlaySound?.call(_sequence[i]);
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    if (mounted) {
      setState(() {
        _playing = false;
        _playingIndex = -1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      children: <Widget>[
        const _StudioHeading(
          'استوديو الصوت',
          subtitle: 'شغّل، أضف إلى التسلسل، ثم انسخ الكود',
        ),
        const SizedBox(height: SukoonSpacing.md),
        for (final SukoonStudioSound sound in SukoonStudioSound.values)
          Padding(
            padding: const EdgeInsets.only(bottom: SukoonSpacing.xs),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: SukoonSpacing.md,
                vertical: SukoonSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: SukoonRadius.petalSmall,
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Row(
                children: <Widget>[
                  const SukoonSeedDot(size: 7),
                  const SizedBox(width: SukoonSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          sound.arabicLabel,
                          style: TextStyle(
                            color: scheme.onSurface,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          sound.codeName,
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            color: scheme.onSurfaceVariant,
                            fontSize: 11.5,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'تشغيل ${sound.arabicLabel}',
                    child: IconButton(
                      onPressed: () => widget.onPlaySound?.call(sound),
                      icon: Icon(Icons.play_arrow, color: scheme.primary),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'إضافة ${sound.arabicLabel} إلى التسلسل',
                    child: IconButton(
                      onPressed: () {
                        setState(() => _sequence.add(sound));
                        _notify();
                      },
                      icon: Icon(Icons.add, color: scheme.tertiary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: SukoonSpacing.sm),
        Text(
          'التسلسل المركّب',
          style: TextStyle(
            color: scheme.onSurface,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: SukoonSpacing.xs),
        if (_sequence.isEmpty)
          Text(
            'فارغ بعد — اضغط + بجانب أي صوت',
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
          )
        else
          Wrap(
            spacing: SukoonSpacing.xs,
            runSpacing: SukoonSpacing.xs,
            children: <Widget>[
              for (int i = 0; i < _sequence.length; i++)
                Semantics(
                  button: true,
                  label: 'حذف ${_sequence[i].arabicLabel} من التسلسل',
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _sequence.removeAt(i));
                      _notify();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SukoonSpacing.sm,
                        vertical: SukoonSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: i == _playingIndex
                            ? scheme.tertiaryContainer
                            : scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(SukoonRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            '${i + 1}. ${_sequence[i].arabicLabel}',
                            style: TextStyle(
                              color: scheme.onPrimaryContainer,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.close,
                            size: 14,
                            color: scheme.onPrimaryContainer,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        const SizedBox(height: SukoonSpacing.sm),
        Wrap(
          spacing: SukoonSpacing.xs,
          children: <Widget>[
            FilledButton.icon(
              onPressed: _sequence.isEmpty || _playing ? null : _playSequence,
              style: FilledButton.styleFrom(shape: const SukoonPetalBorder()),
              icon: const Icon(Icons.play_arrow, size: 18),
              label: Text(_playing ? 'يُشغَّل…' : 'تشغيل التسلسل'),
            ),
            OutlinedButton(
              onPressed: _sequence.isEmpty
                  ? null
                  : () {
                      setState(_sequence.clear);
                      _notify();
                    },
              style: OutlinedButton.styleFrom(shape: const SukoonPetalBorder()),
              child: const Text('مسح'),
            ),
          ],
        ),
        const SizedBox(height: SukoonSpacing.md),
        SukoonCodePanel(
          code: SukoonPlaygroundCodeGen.soundSequenceCode(_sequence),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Layout grid overlay + spacing inspector
// ---------------------------------------------------------------------------

/// رسّام شبكة التخطيط: أعمدة بهوامش ومزاريب، خطوط أساس، ومساطر
/// بأرقام. نقيّ وقابل للاختبار عبر [columnRects].
/// Layout-grid painter: margin/gutter columns, baseline rows and
/// numbered rulers. Pure geometry is exposed via [columnRects].
class SukoonGridPainter extends CustomPainter {
  const SukoonGridPainter({
    required this.columns,
    required this.gutter,
    required this.margin,
    required this.baseline,
    required this.columnColor,
    required this.baselineColor,
    required this.rulerColor,
    this.showBaseline = true,
    this.showRulers = true,
    this.textDirection = TextDirection.rtl,
  });

  /// Number of layout columns.
  final int columns;

  /// Gutter between columns, in logical pixels.
  final double gutter;

  /// Page margin on both sides.
  final double margin;

  /// Baseline grid step (0 hides baselines).
  final double baseline;

  /// Column fill color.
  final Color columnColor;

  /// Baseline rule color.
  final Color baselineColor;

  /// Ruler tick / label color.
  final Color rulerColor;

  /// Whether baseline rows are drawn.
  final bool showBaseline;

  /// Whether numbered rulers are drawn.
  final bool showRulers;

  /// Reading direction; columns start from the reading-start edge.
  final TextDirection textDirection;

  /// مستطيلات الأعمدة داخل [size] — منطق نقي للاختبار وإعادة الاستخدام.
  /// Column rectangles inside [size]; pure logic for tests/reuse.
  List<Rect> columnRects(Size size) {
    final int count = math.max(1, columns);
    final double available = size.width - margin * 2 - gutter * (count - 1);
    final double columnWidth = math.max(0, available / count);
    return <Rect>[
      for (int i = 0; i < count; i++)
        Rect.fromLTWH(
          textDirection == TextDirection.rtl
              ? size.width - margin - columnWidth - i * (columnWidth + gutter)
              : margin + i * (columnWidth + gutter),
          0,
          columnWidth,
          size.height,
        ),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Paint columnPaint = Paint()
      ..color = columnColor.withValues(alpha: 0.10);
    final Paint edgePaint = Paint()
      ..color = columnColor.withValues(alpha: 0.45)
      ..strokeWidth = 1;
    for (final Rect rect in columnRects(size)) {
      canvas.drawRect(rect, columnPaint);
      canvas.drawLine(rect.topLeft, rect.bottomLeft, edgePaint);
      canvas.drawLine(rect.topRight, rect.bottomRight, edgePaint);
    }
    if (showBaseline && baseline > 0) {
      final Paint baselinePaint = Paint()
        ..color = baselineColor.withValues(alpha: 0.35)
        ..strokeWidth = 0.7;
      for (double y = baseline; y < size.height; y += baseline) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), baselinePaint);
      }
    }
    if (showRulers) {
      _paintRuler(canvas, size);
    }
  }

  void _paintRuler(Canvas canvas, Size size) {
    final Paint tick = Paint()
      ..color = rulerColor.withValues(alpha: 0.8)
      ..strokeWidth = 1;
    for (double x = 0; x <= size.width; x += 20) {
      final bool major = x % 100 == 0;
      canvas.drawLine(Offset(x, 0), Offset(x, major ? 12 : 6), tick);
      if (major && x > 0) {
        _paintLabel(canvas, x.round().toString(), Offset(x + 2, 12));
      }
    }
    for (double y = 0; y <= size.height; y += 20) {
      final bool major = y % 100 == 0;
      canvas.drawLine(Offset(0, y), Offset(major ? 12 : 6, y), tick);
      if (major && y > 0) {
        _paintLabel(canvas, y.round().toString(), Offset(13, y - 4));
      }
    }
  }

  void _paintLabel(Canvas canvas, String text, Offset offset) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: rulerColor, fontSize: 9),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(SukoonGridPainter oldDelegate) =>
      oldDelegate.columns != columns ||
      oldDelegate.gutter != gutter ||
      oldDelegate.margin != margin ||
      oldDelegate.baseline != baseline ||
      oldDelegate.columnColor != columnColor ||
      oldDelegate.baselineColor != baselineColor ||
      oldDelegate.rulerColor != rulerColor ||
      oldDelegate.showBaseline != showBaseline ||
      oldDelegate.showRulers != showRulers ||
      oldDelegate.textDirection != textDirection;
}

/// شبكة تخطيط فوق أي شاشة مع فاحص مسافات: المس أي نقطة لترى بُعدها
/// عن الحواف وأقرب عمود. أداة مكتبة تُلفّ حول شاشتك أثناء التطوير.
/// Layout grid over any screen plus a spacing inspector: tap a point
/// to see its distance to the edges and nearest column. Wrap your
/// screen with it during development:
///
/// ```dart
/// SukoonGridOverlay(visible: kDebugMode, child: HomeScreen())
/// ```
class SukoonGridOverlay extends StatefulWidget {
  const SukoonGridOverlay({
    super.key,
    required this.child,
    this.visible = true,
    this.columns = 4,
    this.gutter = SukoonSpacing.md,
    this.margin = SukoonSpacing.page,
    this.baseline = 8,
    this.showBaseline = true,
    this.showRulers = true,
    this.inspect = true,
  });

  /// Screen under the grid.
  final Widget child;

  /// Master toggle; false renders [child] untouched.
  final bool visible;

  /// Layout columns.
  final int columns;

  /// Gutter between columns.
  final double gutter;

  /// Page margin.
  final double margin;

  /// Baseline step.
  final double baseline;

  /// Draw baseline rows.
  final bool showBaseline;

  /// Draw numbered rulers.
  final bool showRulers;

  /// Tap-to-inspect spacing guides.
  final bool inspect;

  @override
  State<SukoonGridOverlay> createState() => _SukoonGridOverlayState();
}

class _SukoonGridOverlayState extends State<SukoonGridOverlay> {
  Offset? _tapPoint;
  Size _size = Size.zero;

  @override
  Widget build(BuildContext context) {
    if (!widget.visible) {
      return widget.child;
    }
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextDirection direction = Directionality.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        _size = constraints.biggest;
        final Widget stack = Stack(
          children: <Widget>[
            widget.child,
            Positioned.fill(
              child: IgnorePointer(
                ignoring: !widget.inspect,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: widget.inspect
                      ? (TapDownDetails d) =>
                            setState(() => _tapPoint = d.localPosition)
                      : null,
                  child: CustomPaint(
                    painter: SukoonGridPainter(
                      columns: widget.columns,
                      gutter: widget.gutter,
                      margin: widget.margin,
                      baseline: widget.baseline,
                      columnColor: scheme.primary,
                      baselineColor: scheme.tertiary,
                      rulerColor: scheme.onSurfaceVariant,
                      showBaseline: widget.showBaseline,
                      showRulers: widget.showRulers,
                      textDirection: direction,
                    ),
                    foregroundPainter: _tapPoint == null
                        ? null
                        : _SpacingGuidePainter(
                            point: _tapPoint!,
                            color: scheme.error,
                            labelColor: scheme.onError,
                          ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
            if (_tapPoint != null && widget.inspect)
              PositionedDirectional(
                start: SukoonSpacing.sm,
                bottom: SukoonSpacing.sm,
                child: Semantics(
                  label: 'قياسات المسافة عند نقطة اللمس',
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SukoonSpacing.sm,
                      vertical: SukoonSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.inverseSurface,
                      borderRadius: SukoonRadius.petalSmall,
                    ),
                    child: Text(
                      _measurementLabel(direction),
                      style: TextStyle(
                        color: scheme.onInverseSurface,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
        if (constraints.hasBoundedWidth && constraints.hasBoundedHeight) {
          return SizedBox.expand(child: stack);
        }
        return stack;
      },
    );
  }

  String _measurementLabel(TextDirection direction) {
    final Offset p = _tapPoint!;
    final double fromStart = direction == TextDirection.rtl
        ? _size.width - p.dx
        : p.dx;
    return 'من البداية ${fromStart.round()} · من الأعلى ${p.dy.round()} · '
        'للحافة المقابلة ${(_size.width - fromStart).round()} · '
        'للأسفل ${(_size.height - p.dy).round()}';
  }
}

class _SpacingGuidePainter extends CustomPainter {
  const _SpacingGuidePainter({
    required this.point,
    required this.color,
    required this.labelColor,
  });

  final Offset point;
  final Color color;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint line = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..strokeWidth = 1.2;
    canvas.drawLine(Offset(0, point.dy), Offset(size.width, point.dy), line);
    canvas.drawLine(Offset(point.dx, 0), Offset(point.dx, size.height), line);
    canvas.drawCircle(point, 5, Paint()..color = color);
    canvas.drawCircle(point, 2, Paint()..color = labelColor);
    _label(canvas, '${point.dx.round()}', Offset(point.dx + 8, 4));
    _label(canvas, '${point.dy.round()}', Offset(4, point.dy + 8));
  }

  void _label(Canvas canvas, String text, Offset offset) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(_SpacingGuidePainter oldDelegate) =>
      oldDelegate.point != point || oldDelegate.color != color;
}

/// قسم شبكة التخطيط داخل الاستوديو: معاينة حية مع أدوات التحكم.
/// Layout-grid section of the studio: live preview plus controls.
/// Also usable standalone in developer tooling.
class SukoonLayoutStudio extends StatefulWidget {
  const SukoonLayoutStudio({super.key});

  @override
  State<SukoonLayoutStudio> createState() => _SukoonLayoutStudioState();
}

class _SukoonLayoutStudioState extends State<SukoonLayoutStudio> {
  double _columns = 4;
  bool _baseline = true;
  bool _rulers = true;
  bool _inspect = true;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      children: <Widget>[
        const _StudioHeading(
          'شبكة التخطيط',
          subtitle: 'أعمدة وخطوط أساس ومساطر — المس المعاينة لفحص المسافات',
        ),
        const SizedBox(height: SukoonSpacing.md),
        Container(
          height: 340,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: SukoonRadius.petal,
            border: Border.all(color: scheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: SukoonGridOverlay(
            columns: _columns.round(),
            showBaseline: _baseline,
            showRulers: _rulers,
            inspect: _inspect,
            child: Padding(
              padding: const EdgeInsets.all(SukoonSpacing.page),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const SizedBox(height: SukoonSpacing.lg),
                  Text(
                    'شاشة تجريبية',
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: SukoonSpacing.md),
                  Container(
                    height: 84,
                    padding: const EdgeInsets.all(SukoonSpacing.md),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: SukoonRadius.petal,
                    ),
                    child: Row(
                      children: <Widget>[
                        const SukoonSeedDot(size: 10),
                        const SizedBox(width: SukoonSpacing.sm),
                        Text(
                          'بطاقة على الشبكة',
                          style: TextStyle(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: SukoonSpacing.md),
                  FilledButton(
                    onPressed: () {},
                    style: FilledButton.styleFrom(
                      shape: const SukoonPetalBorder(),
                    ),
                    child: const Text('زر بعرض الأعمدة'),
                  ),
                ],
              ),
            ),
          ),
        ),
        _PropRow(
          label: 'الأعمدة',
          child: Row(
            children: <Widget>[
              Expanded(
                child: Slider(
                  value: _columns,
                  min: 2,
                  max: 12,
                  divisions: 10,
                  onChanged: (double v) => setState(() => _columns = v),
                ),
              ),
              Text(
                '${_columns.round()}',
                style: TextStyle(color: scheme.primary),
              ),
            ],
          ),
        ),
        _PropRow(
          label: 'خطوط الأساس',
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Switch(
              value: _baseline,
              onChanged: (bool v) => setState(() => _baseline = v),
            ),
          ),
        ),
        _PropRow(
          label: 'المساطر',
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Switch(
              value: _rulers,
              onChanged: (bool v) => setState(() => _rulers = v),
            ),
          ),
        ),
        _PropRow(
          label: 'فحص المسافات',
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Switch(
              value: _inspect,
              onChanged: (bool v) => setState(() => _inspect = v),
            ),
          ),
        ),
        const SizedBox(height: SukoonSpacing.sm),
        const SukoonCodePanel(
          code:
              'SukoonGridOverlay(\n'
              '  visible: kDebugMode,\n'
              '  columns: 4,\n'
              '  child: HomeScreen(),\n'
              ')',
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Studio Pro shell
// ---------------------------------------------------------------------------

/// أقسام استوديو سكون برو.
/// Sections of [SukoonStudioPro].
enum SukoonStudioSection {
  /// ملعب المكوّنات.
  playground('Playground', 'الملعب'),

  /// سوق الثيمات.
  themes('Themes', 'الثيمات'),

  /// الأيقونات.
  icons('Icons', 'الأيقونات'),

  /// الحركة.
  animation('Animation', 'الحركة'),

  /// الصوت.
  sound('Sound', 'الصوت'),

  /// شبكة التخطيط.
  layout('Layout', 'التخطيط');

  const SukoonStudioSection(this.label, this.arabicLabel);

  /// English display name.
  final String label;

  /// Arabic display name.
  final String arabicLabel;
}

/// استوديو سكون برو — شاشة أدوات تصميم كاملة داخل التطبيق، بسطر
/// واحد. كل قسم متاح أيضًا كويدجت مستقلة أعلاه.
/// Sukoon Studio Pro: a complete in-app design studio in one line.
/// Every section is also available as a standalone widget above, so
/// other developers can embed just the piece they need.
///
/// ```dart
/// SukoonStudioPro(
///   onPresetApplied: (preset) => setState(() => _preset = preset),
///   onPlaySound: (sound) => SukoonSounds.instance.play(
///     SukoonSound.values.byName(sound.name),
///   ),
/// )
/// ```
class SukoonStudioPro extends StatefulWidget {
  const SukoonStudioPro({
    super.key,
    this.initialSection = SukoonStudioSection.playground,
    this.initialPreset = SukoonPreset.sukoon,
    this.onPresetApplied,
    this.onPlaySound,
    this.onSpecChanged,
  });

  /// Section shown first.
  final SukoonStudioSection initialSection;

  /// Preset selected in the marketplace / playground at first build.
  final SukoonPreset initialPreset;

  /// Called when a marketplace preset is applied.
  final ValueChanged<SukoonPreset>? onPresetApplied;

  /// Plays one UI sound from the sound studio.
  final ValueChanged<SukoonStudioSound>? onPlaySound;

  /// Called on every playground prop edit.
  final ValueChanged<SukoonPlaygroundSpec>? onSpecChanged;

  @override
  State<SukoonStudioPro> createState() => _SukoonStudioProState();
}

class _SukoonStudioProState extends State<SukoonStudioPro> {
  late SukoonStudioSection _section;

  @override
  void initState() {
    super.initState();
    _section = widget.initialSection;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              SukoonSpacing.page,
              SukoonSpacing.md,
              SukoonSpacing.page,
              SukoonSpacing.xs,
            ),
            child: Row(
              children: <Widget>[
                const SukoonSeedDot(size: 10),
                const SizedBox(width: SukoonSpacing.sm),
                Expanded(
                  child: Text(
                    'استوديو سكون برو',
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  'Studio Pro',
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 52,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: SukoonSpacing.page,
                vertical: SukoonSpacing.xs,
              ),
              child: Row(
                children: <Widget>[
                  for (final SukoonStudioSection section
                      in SukoonStudioSection.values)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: SukoonSpacing.xs,
                      ),
                      child: _StudioChip(
                        label: section.arabicLabel,
                        selected: _section == section,
                        onTap: () => setState(() => _section = section),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: switch (_section) {
              SukoonStudioSection.playground => SukoonComponentPlayground(
                initialSpec: SukoonPlaygroundSpec(preset: widget.initialPreset),
                onSpecChanged: widget.onSpecChanged,
              ),
              SukoonStudioSection.themes => SukoonThemeMarketplace(
                initialPreset: widget.initialPreset,
                onPresetApplied: widget.onPresetApplied,
              ),
              SukoonStudioSection.icons => const SukoonIconStudio(),
              SukoonStudioSection.animation => const SukoonAnimationStudio(),
              SukoonStudioSection.sound => SukoonSoundStudio(
                onPlaySound: widget.onPlaySound,
              ),
              SukoonStudioSection.layout => const SukoonLayoutStudio(),
            },
          ),
        ],
      ),
    );
  }
}
