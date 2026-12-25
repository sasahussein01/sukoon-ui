// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon ML — optional on-device ML adapters for Sukoon UI.
///
/// Guarded bridges (try/catch, platform checks, Arabic error messages,
/// deterministic mock mode — never crash) over:
///
/// * [SukoonTextRecognizer] — ML Kit text recognition
///   (note: ML Kit has no Arabic script model)
/// * [SukoonFaceDetector] — ML Kit face detection + Arabic mood label
/// * [SukoonBarcodeScanner] — ML Kit barcode scanning (still images)
/// * [SukoonImageLabeler] — ML Kit image labeling
/// * [SukoonPaletteFromPhoto] — palette_generator → Sukoon seed/accent
///   palette and full [ColorScheme] (theme-from-photo)
/// * [SukoonBlurHash] / [SukoonBlurHashPlaceholder] — BlurHash
///   encode (pure Dart here) + decode/widget via flutter_blurhash
///
/// ML Kit models run on Android/iOS devices only and may download on
/// first use; see the README for platform setup. The core `sukoon_ui`
/// package stays dependency-light without this package.
library;

export 'package:google_mlkit_commons/google_mlkit_commons.dart'
    show InputImage, InputImageMetadata, InputImageRotation, InputImageFormat;
export 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart'
    show BarcodeFormat, BarcodeType;
export 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart'
    show TextRecognitionScript;

export 'src/sukoon_blurhash.dart';
export 'src/sukoon_ml_bridges.dart';
export 'src/sukoon_ml_common.dart';
export 'src/sukoon_palette.dart';
