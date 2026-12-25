// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// تأثيرات شيدر بهوية سكون — guarded wrappers over `flutter_shaders`:
// load a fragment shader asset, feed it Sukoon uniforms, and always
// fall back to the plain child while loading or if the asset is
// missing (never a crash, never a blank hole).

import 'dart:ui' as ui;

import 'package:flutter_shaders/flutter_shaders.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

/// ضبط يونيفورمات الشيدر قبل الرسم — receives the shader and the
/// paint size; use `shader.setFloatUniforms(...)` from flutter_shaders
/// (re-exported by this package) to fill values in declaration order.
typedef SukoonUniformsCallback = void Function(
  ui.FragmentShader shader,
  Size size,
);

/// صندوق تأثير شيدر — paints [assetKey]'s fragment shader as the
/// background of [child] (or fills its box when child is null).
///
/// The shader asset must be declared under `flutter: shaders:` in the
/// host app pubspec. While it loads — or if it fails — [fallback]
/// (default: [child] alone) is shown, so the UI stays calm.
///
/// ```dart
/// SukoonShaderBox(
///   assetKey: 'shaders/aurora.frag',
///   onUniforms: (shader, size) => shader.setFloatUniforms((s) {
///     s.setSize(size);
///     s.setFloat(progress);
///     s.setColor(SukoonColors.lightPrimary);
///   }),
///   child: const Center(child: Text('أورورا')),
/// )
/// ```
class SukoonShaderBox extends StatelessWidget {
  const SukoonShaderBox({
    super.key,
    required this.assetKey,
    this.onUniforms,
    this.child,
    this.fallback,
    this.borderRadius,
  });

  /// مفتاح أصل الشيدر المعلن في pubspec التطبيق.
  final String assetKey;

  /// ضبط اليونيفورمات قبل كل رسم.
  final SukoonUniformsCallback? onUniforms;

  /// محتوى فوق الشيدر.
  final Widget? child;

  /// ما يُعرض أثناء التحميل أو عند الفشل؛ الافتراضي [child] وحده.
  final Widget? fallback;

  /// قصّ الحواف.
  final BorderRadiusGeometry? borderRadius;

  @override
  Widget build(BuildContext context) {
    final Widget plain = fallback ?? child ?? const SizedBox.expand();
    final Widget shaded = ShaderBuilder(
      (BuildContext context, ui.FragmentShader shader, Widget? child) {
        return CustomPaint(
          painter: _SukoonShaderPainter(shader, onUniforms),
          child: child,
        );
      },
      assetKey: assetKey,
      child: child,
    );
    // ShaderBuilder renders its child while loading; wrap so the
    // fallback shows instead of a bare child when one is provided.
    final Widget body = fallback == null
        ? shaded
        : _ShaderOrFallback(
            assetKey: assetKey,
            shaded: shaded,
            fallback: plain,
          );
    if (borderRadius == null) return body;
    return ClipRRect(borderRadius: borderRadius!, child: body);
  }
}

/// Shows [fallback] until the shader program is known to load, then
/// [shaded]. Uses [ShaderBuilder.precacheShader] semantics via a direct
/// FragmentProgram load so failures stay silent and calm.
class _ShaderOrFallback extends StatefulWidget {
  const _ShaderOrFallback({
    required this.assetKey,
    required this.shaded,
    required this.fallback,
  });

  final String assetKey;
  final Widget shaded;
  final Widget fallback;

  @override
  State<_ShaderOrFallback> createState() => _ShaderOrFallbackState();
}

class _ShaderOrFallbackState extends State<_ShaderOrFallback> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    ui.FragmentProgram.fromAsset(widget.assetKey).then(
      (_) {
        if (mounted) setState(() => _ready = true);
      },
      onError: (Object _) {
        // أصل مفقود/غير صالح: نبقى على البديل الهادئ دون انهيار.
        if (mounted) setState(() => _ready = false);
      },
    );
  }

  @override
  Widget build(BuildContext context) =>
      _ready ? widget.shaded : widget.fallback;
}

class _SukoonShaderPainter extends CustomPainter {
  _SukoonShaderPainter(this.shader, this.onUniforms);

  final ui.FragmentShader shader;
  final SukoonUniformsCallback? onUniforms;

  @override
  void paint(Canvas canvas, Size size) {
    try {
      onUniforms?.call(shader, size);
    } on Object {
      // يونيفورمات غير متطابقة مع الشيدر: لا نرسم شيئاً بدل الانهيار.
      return;
    }
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_SukoonShaderPainter oldDelegate) => true;
}

/// عيّنة متحركة من المحتوى — captures [child] as a texture each frame
/// and lets [builder] repaint it (liquid distortion, grain, melt).
/// Guarded: any error inside [builder] leaves the frame unpainted
/// instead of crashing; set [enabled] false to render the child as-is
/// (reduced motion / low-end devices).
class SukoonShaderSampler extends StatelessWidget {
  const SukoonShaderSampler({
    super.key,
    required this.builder,
    required this.child,
    this.enabled = true,
  });

  /// يرسم صورة المحتوى الملتقطة على اللوحة.
  final void Function(ui.Image image, Size size, Canvas canvas) builder;

  /// المحتوى الملتقط.
  final Widget child;

  /// تفعيل التأثير؛ عند الإيقاف يُعرض الطفل كما هو.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return AnimatedSampler(
      (ui.Image image, Size size, Canvas canvas) {
        try {
          builder(image, size, canvas);
        } on Object {
          canvas.drawImage(image, Offset.zero, Paint());
        }
      },
      child: child,
    );
  }
}
