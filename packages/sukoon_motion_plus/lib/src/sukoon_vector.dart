// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// رسوم متجهية بهوية سكون — SVG vector rendering via `vector_graphics`
// (compiled .vec assets / network), with a calm petal placeholder while
// loading and an Arabic error seed on failure. For raw .svg strings
// the core sukoon_ui flutter_svg support remains the light path; this
// adapter is for precompiled vector assets at runtime speed.

import 'package:sukoon_ui/sukoon_ui.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// رسم متجهي سكون — renders a compiled vector graphic (.vec) from an
/// asset or the network, sized like an icon/illustration slot.
///
/// Compile SVGs ahead of time, e.g.:
/// `dart run vector_graphics_compiler --input-dir assets/svg --out-dir assets/vec`
/// then declare the .vec files as assets.
///
/// ```dart
/// SukoonVectorGraphic.asset('assets/vec/seed.vec', width: 96, height: 96)
/// SukoonVectorGraphic.network(Uri.parse('https://…/art.vec'))
/// ```
class SukoonVectorGraphic extends StatelessWidget {
  const SukoonVectorGraphic({
    super.key,
    required this.loader,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.semanticsLabel,
    this.placeholder,
    this.errorMessage = 'تعذّر تحميل الرسم',
  });

  /// رسم من أصل مجمّع داخل التطبيق.
  SukoonVectorGraphic.asset(
    String assetName, {
    super.key,
    String? packageName,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.semanticsLabel,
    this.placeholder,
    this.errorMessage = 'تعذّر تحميل الرسم',
  }) : loader = AssetBytesLoader(assetName, packageName: packageName);

  /// رسم من الشبكة (ملف .vec مجمّع).
  SukoonVectorGraphic.network(
    Uri url, {
    super.key,
    Map<String, String>? headers,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.semanticsLabel,
    this.placeholder,
    this.errorMessage = 'تعذّر تحميل الرسم',
  }) : loader = NetworkBytesLoader(url, headers: headers);

  /// محمّل البايتات (أصل/شبكة/مخصص).
  final BytesLoader loader;

  /// العرض المطلوب.
  final double? width;

  /// الارتفاع المطلوب.
  final double? height;

  /// ملاءمة الرسم داخل الصندوق.
  final BoxFit fit;

  /// محاذاة الرسم.
  final AlignmentGeometry alignment;

  /// وصف لقارئات الشاشة.
  final String? semanticsLabel;

  /// بديل أثناء التحميل؛ الافتراضي بذرة نابضة هادئة.
  final Widget? placeholder;

  /// رسالة عربية عند الفشل.
  final String errorMessage;

  @override
  Widget build(BuildContext context) {
    return VectorGraphic(
      loader: loader,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      semanticsLabel: semanticsLabel,
      placeholderBuilder: (BuildContext context) =>
          placeholder ?? const _SukoonVectorPlaceholder(),
      errorBuilder: (BuildContext context, Object error, StackTrace? stack) =>
          _SukoonVectorError(message: errorMessage),
    );
  }
}

/// بذرة انتظار هادئة أثناء تحميل الرسم.
class _SukoonVectorPlaceholder extends StatelessWidget {
  const _SukoonVectorPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 44,
        height: 44,
        decoration: ShapeDecoration(
          color: context.colors.primaryContainer,
          shape: const SukoonPetalBorder(radius: 16, seedRadius: 7),
        ),
        child: const Center(child: SukoonSeedDot(size: 9)),
      ),
    );
  }
}

/// بذرة خطأ عربية عند فشل الرسم.
class _SukoonVectorError extends StatelessWidget {
  const _SukoonVectorError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: message,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.broken_image_rounded,
              color: context.colors.onSurfaceVariant,
              size: 28,
            ),
            const SizedBox(height: SukoonSpacing.xs),
            Text(
              message,
              style: context.theme.textTheme.bodySmall
                  ?.copyWith(color: context.colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
