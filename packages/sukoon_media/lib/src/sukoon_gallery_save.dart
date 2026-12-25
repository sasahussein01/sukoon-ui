// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// حفظ في المعرض بهوية سكون (gal) — save images/videos to the device
// gallery, guarded permission + Arabic results, never throws.

import 'dart:typed_data';

import 'package:gal/gal.dart' as gal;
import 'package:sukoon_ui/sukoon_ui.dart';

/// نتيجة الحفظ في المعرض — gallery save outcome.
@immutable
class SukoonGallerySaveResult {
  const SukoonGallerySaveResult._({required this.saved, this.errorAr});

  factory SukoonGallerySaveResult.success() =>
      const SukoonGallerySaveResult._(saved: true);

  factory SukoonGallerySaveResult.failure(String errorAr) =>
      SukoonGallerySaveResult._(saved: false, errorAr: errorAr);

  final bool saved;
  final String? errorAr;

  String get messageAr =>
      saved ? 'اتحفظت في المعرض بهدوء.' : (errorAr ?? 'تعذّر الحفظ في المعرض.');
}

/// حافظ معرض سكون — guarded gallery saver (gal ^3.0).
///
/// ```dart
/// final result = await SukoonGallerySaver.saveImageBytes(bytes,
///     name: 'sukoon-${DateTime.now().millisecondsSinceEpoch}',
///     album: 'Sukoon');
/// if (context.mounted) {
///   result.saved
///       ? SukoonIsland.success(context, result.messageAr)
///       : SukoonIsland.error(context, result.messageAr);
/// }
/// ```
///
/// Permission is requested only when needed. Native setup: iOS
/// `NSPhotoLibraryAddUsageDescription` (+ `NSPhotoLibraryUsageDescription`
/// for album saves); Android needs nothing on API 29+ for MediaStore
/// inserts (see README for older versions).
abstract final class SukoonGallerySaver {
  static Future<bool> hasPermission({bool toAlbum = false}) async {
    try {
      return await gal.Gal.hasPermission(toAlbum: toAlbum);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> _ensurePermission({bool toAlbum = false}) async {
    try {
      if (await gal.Gal.hasPermission(toAlbum: toAlbum)) return true;
      return await gal.Gal.requestPermission(toAlbum: toAlbum);
    } catch (_) {
      return false;
    }
  }

  static SukoonGallerySaveResult _mapError(Object e) {
    if (e is gal.GalException) {
      return SukoonGallerySaveResult.failure(switch (e.type) {
        gal.GalExceptionType.permissionDenied =>
          'إذن المعرض مرفوض، فعّله من إعدادات الجهاز.',
        gal.GalExceptionType.notEnoughSpace => 'مساحة الجهاز مش كفاية للحفظ.',
        gal.GalExceptionType.notSupportedFormat =>
          'صيغة الملف غير مدعومة في المعرض.',
        gal.GalExceptionType.unexpected => 'تعذّر الحفظ في المعرض، جرّب تاني.',
      });
    }
    return SukoonGallerySaveResult.failure('تعذّر الحفظ في المعرض، جرّب تاني.');
  }

  /// Save image [bytes] (PNG/JPEG) to the gallery.
  static Future<SukoonGallerySaveResult> saveImageBytes(
    Uint8List bytes, {
    String? name,
    String? album,
  }) async {
    if (bytes.isEmpty) {
      return SukoonGallerySaveResult.failure('الصورة فاضية، مفيش حاجة تتحفظ.');
    }
    if (!await _ensurePermission(toAlbum: album != null)) {
      return SukoonGallerySaveResult.failure(
        'إذن المعرض مرفوض، فعّله من إعدادات الجهاز.',
      );
    }
    try {
      await gal.Gal.putImageBytes(bytes, album: album, name: name ?? 'image');
      return SukoonGallerySaveResult.success();
    } catch (e) {
      return _mapError(e);
    }
  }

  /// Save the image file at [path] to the gallery.
  static Future<SukoonGallerySaveResult> saveImageFile(
    String path, {
    String? album,
  }) async {
    if (path.trim().isEmpty) {
      return SukoonGallerySaveResult.failure('مسار الصورة فاضي.');
    }
    if (!await _ensurePermission(toAlbum: album != null)) {
      return SukoonGallerySaveResult.failure(
        'إذن المعرض مرفوض، فعّله من إعدادات الجهاز.',
      );
    }
    try {
      await gal.Gal.putImage(path, album: album);
      return SukoonGallerySaveResult.success();
    } catch (e) {
      return _mapError(e);
    }
  }

  /// Save the video file at [path] to the gallery.
  static Future<SukoonGallerySaveResult> saveVideoFile(
    String path, {
    String? album,
  }) async {
    if (path.trim().isEmpty) {
      return SukoonGallerySaveResult.failure('مسار الفيديو فاضي.');
    }
    if (!await _ensurePermission(toAlbum: album != null)) {
      return SukoonGallerySaveResult.failure(
        'إذن المعرض مرفوض، فعّله من إعدادات الجهاز.',
      );
    }
    try {
      await gal.Gal.putVideo(path, album: album);
      return SukoonGallerySaveResult.success();
    } catch (e) {
      return _mapError(e);
    }
  }

  /// Open the system gallery app (guarded).
  static Future<void> openGallery() async {
    try {
      await gal.Gal.open();
    } catch (_) {
      // Guarded: some platforms have no gallery intent.
    }
  }
}

/// زرار حفظ في المعرض — save-to-gallery button with Island feedback.
class SukoonSaveToGalleryButton extends StatefulWidget {
  const SukoonSaveToGalleryButton({
    super.key,
    required this.onSave,
    this.label = 'احفظ في المعرض',
    this.album,
  });

  /// Performs the save (e.g. SukoonGallerySaver.saveImageBytes).
  final Future<SukoonGallerySaveResult> Function() onSave;
  final String label;
  final String? album;

  @override
  State<SukoonSaveToGalleryButton> createState() =>
      _SukoonSaveToGalleryButtonState();
}

class _SukoonSaveToGalleryButtonState extends State<SukoonSaveToGalleryButton> {
  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final SukoonGallerySaveResult result = await widget.onSave();
    if (!mounted) return;
    setState(() => _saving = false);
    if (result.saved) {
      SukoonIsland.success(context, result.messageAr);
    } else {
      SukoonIsland.error(context, result.messageAr);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: _saving ? null : _save,
      icon: _saving
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.photo_library_rounded),
      label: Text(_saving ? 'بيحفظ…' : widget.label),
    );
  }
}
