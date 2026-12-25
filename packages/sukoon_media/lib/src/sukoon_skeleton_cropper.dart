// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// 1) Skeletonizer-style shimmer, own implementation (skeletonizer
//    would duplicate core SukoonSkeleton/SukoonShimmer and add a dep
//    for bones we already render): SukoonSkeletonize swaps real
//    content for calm bones while loading.
// 2) image_cropper wrapper, guarded: never throws, Arabic toolbar,
//    Sukoon colors. Native setup (host app, once):
//    Android — add to AndroidManifest.xml inside <application>:
//      <activity android:name="com.yalantis.ucrop.UCropActivity"
//          android:screenOrientation="portrait"
//          android:theme="@style/Theme.AppCompat.Light.NoActionBar"/>
//    iOS — no setup. Web — pass webUiSettings (WebUiSettings needs a
//    BuildContext); without it crop() returns a calm error result.

import 'package:flutter/foundation.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

/// عظمة تحميل — one shimmering bone (skeletonizer-style).
class SukoonBone extends StatelessWidget {
  const SukoonBone({
    super.key,
    this.width,
    this.height = 16,
    this.radius = SukoonRadius.sm,
    this.circle = false,
  });

  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    return SukoonSkeleton(
      width: circle ? height : width,
      height: height,
      radius: circle ? height / 2 : radius,
    );
  }
}

/// بطاقة هيكلية — card-shaped bones: avatar + two lines + block.
class SukoonSkeletonCard extends StatelessWidget {
  const SukoonSkeletonCard({super.key, this.showBlock = true});

  final bool showBlock;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(SukoonRadius.lg),
        border: Border.all(
          color: context.colors.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Row(
            children: <Widget>[
              SukoonBone(height: 48, circle: true),
              SizedBox(width: SukoonSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SukoonBone(width: 140, height: 14),
                    SizedBox(height: SukoonSpacing.xs),
                    SukoonBone(width: 90, height: 12),
                  ],
                ),
              ),
            ],
          ),
          if (showBlock) ...<Widget>[
            const SizedBox(height: SukoonSpacing.md),
            const SukoonBone(height: 72, radius: SukoonRadius.md),
          ],
        ],
      ),
    );
  }
}

/// أسطر نص هيكلية — text-line bones, last line shorter (natural look).
class SukoonSkeletonText extends StatelessWidget {
  const SukoonSkeletonText({super.key, this.lines = 3});

  final int lines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = 0; i < lines; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: SukoonSpacing.xs),
          FractionallySizedBox(
            widthFactor: i == lines - 1 && lines > 1 ? 0.55 : 1,
            child: const SukoonBone(height: 13),
          ),
        ],
      ],
    );
  }
}

/// هيكلنة المحتوى — skeletonizer-style switch: while [loading], show
/// [skeleton] (or a default card) with a calm cross-fade to [child].
///
/// ```dart
/// SukoonSkeletonize(loading: state.isLoading, child: WalletCard(...))
/// ```
class SukoonSkeletonize extends StatelessWidget {
  const SukoonSkeletonize({
    super.key,
    required this.loading,
    required this.child,
    this.skeleton,
  });

  final bool loading;
  final Widget child;
  final Widget? skeleton;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: SukoonMotion.bloom,
      switchInCurve: SukoonMotion.bloomCurve,
      child: loading
          ? KeyedSubtree(
              key: const ValueKey<String>('sukoon-skeleton'),
              child: Semantics(
                label: 'جارٍ التحميل',
                child: skeleton ?? const SukoonSkeletonCard(),
              ),
            )
          : KeyedSubtree(
              key: const ValueKey<String>('sukoon-content'),
              child: child,
            ),
    );
  }
}

/// Custom 4:5 preset (plugin ships 5:4 landscape only).
class _Preset4x5 implements CropAspectRatioPresetData {
  const _Preset4x5();
  @override
  String get name => '4x5';
  @override
  (int, int)? get data => (4, 5);
}

/// نسبة قص — crop aspect presets.
enum SukoonCropAspect { free, square, portrait45, landscape169, circle }

/// نتيجة القص — crop outcome; exactly one of path/cancelled/error.
@immutable
class SukoonCropResult {
  const SukoonCropResult._({this.path, this.cancelled = false, this.error});

  const SukoonCropResult.success(String path) : this._(path: path);
  const SukoonCropResult.cancelled() : this._(cancelled: true);
  const SukoonCropResult.failure(String error) : this._(error: error);

  final String? path;
  final bool cancelled;

  /// Arabic user-safe message.
  final String? error;

  bool get isSuccess => path != null;
}

/// قاصّ صور سكون — guarded image_cropper wrapper. Never throws:
/// missing native setup / unsupported platform / user cancel all come
/// back as a [SukoonCropResult]. See file header for native setup.
class SukoonImageCropper {
  SukoonImageCropper({ImageCropper? cropper})
    : _cropper = cropper ?? ImageCropper();

  final ImageCropper _cropper;

  /// Pure settings builder (unit-tested): Sukoon colors + Arabic title.
  static List<PlatformUiSettings> buildUiSettings({
    required Color toolbarColor,
    required Color toolbarWidgetColor,
    required Color activeControlsColor,
    String toolbarTitle = 'قص الصورة',
    SukoonCropAspect aspect = SukoonCropAspect.free,
    WebUiSettings? webUiSettings,
  }) {
    final List<CropAspectRatioPresetData> presets = switch (aspect) {
      SukoonCropAspect.square => <CropAspectRatioPresetData>[
        CropAspectRatioPreset.square,
      ],
      SukoonCropAspect.portrait45 => <CropAspectRatioPresetData>[
        const _Preset4x5(),
      ],
      SukoonCropAspect.landscape169 => <CropAspectRatioPresetData>[
        CropAspectRatioPreset.ratio16x9,
      ],
      SukoonCropAspect.circle ||
      SukoonCropAspect.free => <CropAspectRatioPresetData>[
        CropAspectRatioPreset.original,
        CropAspectRatioPreset.square,
        const _Preset4x5(),
        CropAspectRatioPreset.ratio16x9,
      ],
    };
    return <PlatformUiSettings>[
      AndroidUiSettings(
        toolbarTitle: toolbarTitle,
        toolbarColor: toolbarColor,
        toolbarWidgetColor: toolbarWidgetColor,
        activeControlsWidgetColor: activeControlsColor,
        cropStyle: aspect == SukoonCropAspect.circle
            ? CropStyle.circle
            : CropStyle.rectangle,
        aspectRatioPresets: presets,
        lockAspectRatio: aspect != SukoonCropAspect.free,
      ),
      IOSUiSettings(
        title: toolbarTitle,
        cropStyle: aspect == SukoonCropAspect.circle
            ? CropStyle.circle
            : CropStyle.rectangle,
        aspectRatioPresets: presets,
        aspectRatioLockEnabled: aspect != SukoonCropAspect.free,
      ),
      ?webUiSettings,
    ];
  }

  static CropAspectRatio? _ratioFor(SukoonCropAspect aspect) =>
      switch (aspect) {
        SukoonCropAspect.square ||
        SukoonCropAspect.circle => const CropAspectRatio(ratioX: 1, ratioY: 1),
        SukoonCropAspect.portrait45 => const CropAspectRatio(
          ratioX: 4,
          ratioY: 5,
        ),
        SukoonCropAspect.landscape169 => const CropAspectRatio(
          ratioX: 16,
          ratioY: 9,
        ),
        SukoonCropAspect.free => null,
      };

  /// Crop [sourcePath]. Pass [context] for Sukoon toolbar colors.
  Future<SukoonCropResult> crop(
    String sourcePath, {
    BuildContext? context,
    SukoonCropAspect aspect = SukoonCropAspect.free,
    String toolbarTitle = 'قص الصورة',
    int compressQuality = 90,
    int? maxWidth,
    int? maxHeight,
    WebUiSettings? webUiSettings,
    List<PlatformUiSettings>? uiSettingsOverride,
  }) async {
    if (sourcePath.trim().isEmpty) {
      return const SukoonCropResult.failure('لا توجد صورة لقصّها');
    }
    if (kIsWeb && webUiSettings == null && uiSettingsOverride == null) {
      return const SukoonCropResult.failure(
        'القص على الويب يحتاج WebUiSettings — مرّرها من الشاشة',
      );
    }
    final ColorScheme? colors = (context != null && context.mounted)
        ? context.colors
        : null;
    try {
      final CroppedFile? result = await _cropper.cropImage(
        sourcePath: sourcePath,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        aspectRatio: _ratioFor(aspect),
        compressQuality: compressQuality.clamp(0, 100),
        uiSettings:
            uiSettingsOverride ??
            buildUiSettings(
              toolbarColor: colors?.surface ?? const Color(0xFF1C2A22),
              toolbarWidgetColor: colors?.onSurface ?? Colors.white,
              activeControlsColor: colors?.primary ?? const Color(0xFF2E7D5B),
              toolbarTitle: toolbarTitle,
              aspect: aspect,
              webUiSettings: webUiSettings,
            ),
      );
      if (result == null) return const SukoonCropResult.cancelled();
      return SukoonCropResult.success(result.path);
    } catch (_) {
      return const SukoonCropResult.failure(
        'تعذّر قص الصورة بهدوء — تأكد من إعداد UCropActivity على أندرويد',
      );
    }
  }
}
