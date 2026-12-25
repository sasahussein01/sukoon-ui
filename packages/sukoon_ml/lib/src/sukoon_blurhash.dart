// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// بدائل BlurHash — calm image placeholders. Decoding/widget rendering
// uses `flutter_blurhash`; that package is decode-only, so encoding is
// implemented here as a pure-Dart standard BlurHash encoder (RGBA
// pixels → hash string), unit-tested by round-tripping through the
// decoder. (blurhash_dart cannot resolve on Dart 3: SDK <3.0.0.)

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import 'sukoon_ml_common.dart';

/// أدوات BlurHash النقية — encode/validate/decode helpers.
abstract final class SukoonBlurHash {
  static const String _base83 =
      '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz'
      '#\$%*+,-.:;=?@[]^_{|}~';

  /// هل النص BlurHash صالح الشكل؟
  static bool isValid(String hash) {
    try {
      return validateBlurhash(hash);
    } on Object {
      return false;
    }
  }

  /// يشفّر بكسلات RGBA (صفاً صفاً) إلى BlurHash.
  ///
  /// [componentsX]/[componentsY] عدد مكوّنات التردد (1..9، الافتراضي
  /// 4×3 مثل أغلب الخدمات). يعيد نتيجة محروسة برسالة عربية عند
  /// مدخلات غير صالحة بدل الرمي.
  static SukoonMlResult<String> encodeRgba(
    Uint8List rgba, {
    required int width,
    required int height,
    int componentsX = 4,
    int componentsY = 3,
  }) {
    if (width <= 0 ||
        height <= 0 ||
        rgba.length < width * height * 4 ||
        componentsX < 1 ||
        componentsX > 9 ||
        componentsY < 1 ||
        componentsY > 9) {
      return const SukoonMlFailure(SukoonMlMessages.invalidImage);
    }
    try {
      return SukoonMlSuccess<String>(
        _encode(rgba, width, height, componentsX, componentsY),
      );
    } on Object catch (error) {
      return SukoonMlFailure<String>(
        SukoonMlMessages.invalidImage,
        cause: error,
      );
    }
  }

  /// يفكّ BlurHash إلى بكسلات RGBA بأمان.
  static Future<SukoonMlResult<Uint8List>> decodeRgba(
    String hash, {
    int width = 32,
    int height = 32,
    double punch = 1.0,
  }) async {
    if (!isValid(hash)) {
      return const SukoonMlFailure(SukoonMlMessages.invalidImage);
    }
    try {
      final Uint8List pixels = await blurHashDecode(
        blurHash: hash,
        width: width,
        height: height,
        punch: punch,
      );
      return SukoonMlSuccess<Uint8List>(pixels);
    } on Object catch (error) {
      return SukoonMlFailure<Uint8List>(
        sukoonMlArabicError(error),
        cause: error,
      );
    }
  }

  // --- standard BlurHash encoder (DCT over linear RGB) ---------------------

  static String _encode(
    Uint8List rgba,
    int width,
    int height,
    int componentsX,
    int componentsY,
  ) {
    final List<List<double>> factors = <List<double>>[];
    for (int y = 0; y < componentsY; y++) {
      for (int x = 0; x < componentsX; x++) {
        final double normalisation = (x == 0 && y == 0) ? 1 : 2;
        double r = 0, g = 0, b = 0;
        for (int j = 0; j < height; j++) {
          for (int i = 0; i < width; i++) {
            final double basis = math.cos(math.pi * x * i / width) *
                math.cos(math.pi * y * j / height);
            final int offset = (j * width + i) * 4;
            r += basis * _srgbToLinear(rgba[offset]);
            g += basis * _srgbToLinear(rgba[offset + 1]);
            b += basis * _srgbToLinear(rgba[offset + 2]);
          }
        }
        final double scale = normalisation / (width * height);
        factors.add(<double>[r * scale, g * scale, b * scale]);
      }
    }

    final List<double> dc = factors.first;
    final List<List<double>> ac = factors.sublist(1);

    final StringBuffer hash = StringBuffer();
    final int sizeFlag = (componentsX - 1) + (componentsY - 1) * 9;
    hash.write(_encode83(sizeFlag, 1));

    double maximumValue = 0;
    if (ac.isNotEmpty) {
      double actualMaximum = 0;
      for (final List<double> factor in ac) {
        for (final double v in factor) {
          actualMaximum = math.max(actualMaximum, v.abs());
        }
      }
      final int quantised = math.max(
        0,
        math.min(82, (actualMaximum * 166 - 0.5).floor()),
      );
      maximumValue = (quantised + 1) / 166;
      hash.write(_encode83(quantised, 1));
    } else {
      hash.write(_encode83(0, 1));
      maximumValue = 1;
    }

    hash.write(_encode83(_encodeDc(dc), 4));
    for (final List<double> factor in ac) {
      hash.write(_encode83(_encodeAc(factor, maximumValue), 2));
    }
    return hash.toString();
  }

  static int _encodeDc(List<double> rgb) {
    final int r = _linearToSrgb(rgb[0]);
    final int g = _linearToSrgb(rgb[1]);
    final int b = _linearToSrgb(rgb[2]);
    return (r << 16) + (g << 8) + b;
  }

  static int _encodeAc(List<double> rgb, double maximumValue) {
    int quantise(double v) {
      final double signed = _signPow(v / maximumValue, 0.5);
      return math.max(0, math.min(18, (signed * 9 + 9.5).floor()));
    }

    return quantise(rgb[0]) * 19 * 19 +
        quantise(rgb[1]) * 19 +
        quantise(rgb[2]);
  }

  static String _encode83(int value, int length) {
    final StringBuffer out = StringBuffer();
    for (int i = 1; i <= length; i++) {
      final int digit =
          (value ~/ math.pow(83, length - i).toInt()) % 83;
      out.write(_base83[digit]);
    }
    return out.toString();
  }

  static double _srgbToLinear(int value) {
    final double v = value / 255;
    return v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  }

  static int _linearToSrgb(double value) {
    final double v = value.clamp(0.0, 1.0);
    final double srgb =
        v <= 0.0031308 ? v * 12.92 : 1.055 * math.pow(v, 1 / 2.4) - 0.055;
    return (srgb * 255 + 0.5).floor().clamp(0, 255);
  }

  static double _signPow(double value, double exp) =>
      (value < 0 ? -1 : 1) * math.pow(value.abs(), exp).toDouble();
}

/// بديل صورة BlurHash بهوية سكون — blurred placeholder clipped to a
/// petal radius, with [child] (the real image) faded over it when
/// provided. Invalid hashes render the calm surface color instead of
/// crashing.
class SukoonBlurHashPlaceholder extends StatelessWidget {
  const SukoonBlurHashPlaceholder({
    super.key,
    required this.hash,
    this.child,
    this.borderRadius,
    this.fallbackColor,
    this.decodingWidth = 32,
    this.decodingHeight = 32,
  });

  /// نص BlurHash.
  final String hash;

  /// الصورة الحقيقية فوق البديل (اختياري).
  final Widget? child;

  /// قصّ الحواف؛ الافتراضي بتلة سكون.
  final BorderRadiusGeometry? borderRadius;

  /// لون بديل عند هاش غير صالح.
  final Color? fallbackColor;

  /// عرض فك التشفير.
  final int decodingWidth;

  /// ارتفاع فك التشفير.
  final int decodingHeight;

  @override
  Widget build(BuildContext context) {
    final Color fallback =
        fallbackColor ?? context.colors.surfaceContainer;
    final Widget base = SukoonBlurHash.isValid(hash)
        ? BlurHash(
            hash: hash,
            color: fallback,
            decodingWidth: decodingWidth,
            decodingHeight: decodingHeight,
          )
        : ColoredBox(color: fallback);
    final Widget body = Stack(
      fit: StackFit.expand,
      children: <Widget>[base, ?child],
    );
    return ClipRRect(
      borderRadius: borderRadius ??
          const BorderRadiusDirectional.only(
            topStart: Radius.circular(SukoonRadius.lg),
            topEnd: Radius.circular(SukoonRadius.lg),
            bottomEnd: Radius.circular(SukoonRadius.lg),
            bottomStart: Radius.circular(SukoonRadius.xs),
          ),
      child: body,
    );
  }
}
