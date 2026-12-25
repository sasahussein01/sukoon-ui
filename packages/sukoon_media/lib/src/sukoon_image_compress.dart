// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// ضغط صور بهوية سكون (flutter_image_compress) — guarded image
// compression with calm presets (avatar / chat / upload / thumbnail),
// Arabic results, never throws.

import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart' as fic;
import 'package:sukoon_ui/sukoon_ui.dart';

import 'sukoon_media_common.dart';

/// إعداد ضغط جاهز — compression preset.
@immutable
class SukoonCompressPreset {
  const SukoonCompressPreset({
    required this.nameAr,
    required this.maxWidth,
    required this.maxHeight,
    required this.quality,
    this.format = fic.CompressFormat.jpeg,
  });

  final String nameAr;
  final int maxWidth;
  final int maxHeight;

  /// 0..100 JPEG/WebP quality.
  final int quality;
  final fic.CompressFormat format;

  static const SukoonCompressPreset avatar = SukoonCompressPreset(
    nameAr: 'صورة شخصية',
    maxWidth: 512,
    maxHeight: 512,
    quality: 82,
  );

  static const SukoonCompressPreset chat = SukoonCompressPreset(
    nameAr: 'صورة محادثة',
    maxWidth: 1280,
    maxHeight: 1280,
    quality: 80,
  );

  static const SukoonCompressPreset upload = SukoonCompressPreset(
    nameAr: 'رفع عام',
    maxWidth: 1920,
    maxHeight: 1920,
    quality: 85,
  );

  static const SukoonCompressPreset thumbnail = SukoonCompressPreset(
    nameAr: 'مصغّرة',
    maxWidth: 320,
    maxHeight: 320,
    quality: 72,
  );

  SukoonCompressPreset copyWith({
    int? maxWidth,
    int? maxHeight,
    int? quality,
    fic.CompressFormat? format,
  }) {
    return SukoonCompressPreset(
      nameAr: nameAr,
      maxWidth: maxWidth ?? this.maxWidth,
      maxHeight: maxHeight ?? this.maxHeight,
      quality: (quality ?? this.quality).clamp(1, 100),
      format: format ?? this.format,
    );
  }

  /// File extension for [format].
  String get extension => switch (format) {
    fic.CompressFormat.jpeg => 'jpg',
    fic.CompressFormat.png => 'png',
    fic.CompressFormat.heic => 'heic',
    fic.CompressFormat.webp => 'webp',
  };
}

/// نتيجة ضغط — compression outcome (success or calm Arabic failure).
@immutable
class SukoonCompressResult {
  const SukoonCompressResult._({
    this.bytes,
    this.outputPath,
    required this.originalBytes,
    this.compressedBytes = 0,
    this.errorAr,
  });

  factory SukoonCompressResult.success({
    Uint8List? bytes,
    String? outputPath,
    required int originalBytes,
    required int compressedBytes,
  }) {
    return SukoonCompressResult._(
      bytes: bytes,
      outputPath: outputPath,
      originalBytes: originalBytes,
      compressedBytes: compressedBytes,
    );
  }

  factory SukoonCompressResult.failure({
    required int originalBytes,
    required String errorAr,
  }) {
    return SukoonCompressResult._(
      originalBytes: originalBytes,
      errorAr: errorAr,
    );
  }

  final Uint8List? bytes;
  final String? outputPath;
  final int originalBytes;
  final String? errorAr;
  final int compressedBytes;

  bool get isSuccess => errorAr == null;

  /// 0..1 saved fraction (0 when unknown/no saving).
  double get savedFraction {
    if (originalBytes <= 0 || compressedBytes <= 0) return 0;
    return (1 - compressedBytes / originalBytes).clamp(0.0, 1.0);
  }

  /// «من ٢٫٤ م.ب إلى ٣١٠ ك.ب — وفّرنا ٨٧٪» (Western digits).
  String get summaryAr {
    if (!isSuccess) return errorAr!;
    final int percent = (savedFraction * 100).round();
    return 'من ${sukoonFormatBytes(originalBytes)} إلى '
        '${sukoonFormatBytes(compressedBytes)} — وفّرنا $percent٪';
  }
}

/// ضاغط صور سكون — guarded compressor. Every method returns a
/// [SukoonCompressResult]; plugin failures become Arabic errors.
abstract final class SukoonImageCompressor {
  /// Compress in-memory [bytes] (e.g. from image_picker XFile).
  static Future<SukoonCompressResult> compressBytes(
    Uint8List bytes, {
    SukoonCompressPreset preset = SukoonCompressPreset.chat,
  }) async {
    if (bytes.isEmpty) {
      return SukoonCompressResult.failure(
        originalBytes: 0,
        errorAr: 'الصورة فاضية، اختار صورة تانية.',
      );
    }
    try {
      final Uint8List out = await fic.FlutterImageCompress.compressWithList(
        bytes,
        minWidth: preset.maxWidth,
        minHeight: preset.maxHeight,
        quality: preset.quality.clamp(1, 100),
        format: preset.format,
      );
      if (out.isEmpty) {
        return SukoonCompressResult.failure(
          originalBytes: bytes.length,
          errorAr: 'تعذّر ضغط الصورة، جرّب صورة تانية.',
        );
      }
      // Never grow the file: keep the smaller of the two.
      final Uint8List best = out.length < bytes.length ? out : bytes;
      return SukoonCompressResult.success(
        bytes: best,
        originalBytes: bytes.length,
        compressedBytes: best.length,
      );
    } catch (e) {
      return SukoonCompressResult.failure(
        originalBytes: bytes.length,
        errorAr: 'تعذّر ضغط الصورة على الجهاز ده، جرّب تاني.',
      );
    }
  }

  /// Compress the file at [path] to bytes.
  static Future<SukoonCompressResult> compressFile(
    String path, {
    SukoonCompressPreset preset = SukoonCompressPreset.chat,
    int originalBytes = 0,
  }) async {
    try {
      final Uint8List? out = await fic.FlutterImageCompress.compressWithFile(
        path,
        minWidth: preset.maxWidth,
        minHeight: preset.maxHeight,
        quality: preset.quality.clamp(1, 100),
        format: preset.format,
      );
      if (out == null || out.isEmpty) {
        return SukoonCompressResult.failure(
          originalBytes: originalBytes,
          errorAr: 'تعذّر ضغط الصورة، اتأكد إن الملف موجود.',
        );
      }
      return SukoonCompressResult.success(
        bytes: out,
        originalBytes: originalBytes,
        compressedBytes: out.length,
      );
    } catch (e) {
      return SukoonCompressResult.failure(
        originalBytes: originalBytes,
        errorAr: 'تعذّر ضغط الصورة على الجهاز ده، جرّب تاني.',
      );
    }
  }

  /// Compress [path] into [targetPath] (must differ from [path]).
  static Future<SukoonCompressResult> compressToFile(
    String path,
    String targetPath, {
    SukoonCompressPreset preset = SukoonCompressPreset.upload,
    int originalBytes = 0,
  }) async {
    if (path == targetPath) {
      return SukoonCompressResult.failure(
        originalBytes: originalBytes,
        errorAr: 'مسار الحفظ لازم يختلف عن مسار الصورة الأصلية.',
      );
    }
    try {
      final fic.XFile? out = await fic.FlutterImageCompress.compressAndGetFile(
        path,
        targetPath,
        minWidth: preset.maxWidth,
        minHeight: preset.maxHeight,
        quality: preset.quality.clamp(1, 100),
        format: preset.format,
      );
      if (out == null) {
        return SukoonCompressResult.failure(
          originalBytes: originalBytes,
          errorAr: 'تعذّر ضغط الصورة، اتأكد إن الملف موجود.',
        );
      }
      final int length = await out.length();
      return SukoonCompressResult.success(
        outputPath: out.path,
        originalBytes: originalBytes,
        compressedBytes: length,
      );
    } catch (e) {
      return SukoonCompressResult.failure(
        originalBytes: originalBytes,
        errorAr: 'تعذّر ضغط الصورة على الجهاز ده، جرّب تاني.',
      );
    }
  }

  /// Pick a preset by purpose + source size: tiny images skip heavy
  /// downscaling, huge ones get the upload preset. Pure.
  static SukoonCompressPreset presetFor({
    required int originalBytes,
    SukoonCompressPreset preferred = SukoonCompressPreset.chat,
  }) {
    if (originalBytes > 6 * 1024 * 1024) {
      return SukoonCompressPreset.upload.copyWith(quality: 78);
    }
    if (originalBytes < 200 * 1024) {
      return preferred.copyWith(quality: 92);
    }
    return preferred;
  }
}
