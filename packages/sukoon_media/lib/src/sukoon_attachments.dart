// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Attachments: image_picker + file_picker (v13 API —
// FilePicker.pickFiles returns List<PlatformFile> directly) behind one
// calm model, a Sukoon attachment sheet, and removable petal chips.
//
//   final files = await SukoonAttachments.showSheet(context);
//   SukoonAttachmentChips(attachments: files, onRemove: remove)

import 'dart:async';

import 'package:file_picker/file_picker.dart' as fp;
import 'package:image_picker/image_picker.dart' as ip;
import 'package:sukoon_ui/sukoon_ui.dart';

import 'sukoon_media_common.dart';

/// نوع المرفق — attachment kind, derived from the file extension.
enum SukoonAttachmentKind {
  image('صورة', Icons.image_rounded),
  video('فيديو', Icons.movie_rounded),
  audio('صوت', Icons.audiotrack_rounded),
  document('مستند', Icons.description_rounded),
  archive('أرشيف', Icons.folder_zip_rounded),
  other('ملف', Icons.insert_drive_file_rounded);

  const SukoonAttachmentKind(this.arabicLabel, this.icon);

  final String arabicLabel;
  final IconData icon;
}

/// تصنيف امتداد — pure extension → kind mapping (unit-tested).
/// Case-insensitive; unknown / missing extensions are [other].
SukoonAttachmentKind sukoonAttachmentKindFor(String nameOrExtension) {
  String ext = nameOrExtension.trim().toLowerCase();
  final int dot = ext.lastIndexOf('.');
  if (dot >= 0) ext = ext.substring(dot + 1);
  return switch (ext) {
    'jpg' ||
    'jpeg' ||
    'png' ||
    'gif' ||
    'webp' ||
    'heic' ||
    'heif' ||
    'bmp' ||
    'svg' => SukoonAttachmentKind.image,
    'mp4' ||
    'mov' ||
    'mkv' ||
    'webm' ||
    'avi' ||
    'm4v' => SukoonAttachmentKind.video,
    'mp3' ||
    'm4a' ||
    'aac' ||
    'wav' ||
    'ogg' ||
    'opus' ||
    'flac' => SukoonAttachmentKind.audio,
    'pdf' ||
    'doc' ||
    'docx' ||
    'xls' ||
    'xlsx' ||
    'ppt' ||
    'pptx' ||
    'txt' ||
    'md' ||
    'csv' ||
    'rtf' ||
    'odt' => SukoonAttachmentKind.document,
    'zip' || 'rar' || '7z' || 'tar' || 'gz' => SukoonAttachmentKind.archive,
    _ => SukoonAttachmentKind.other,
  };
}

/// مرفق واحد — one picked attachment, plugin-agnostic.
class SukoonAttachment {
  const SukoonAttachment({
    required this.name,
    this.path,
    this.sizeBytes,
    this.mimeType,
  });

  final String name;

  /// Local path when available (null on web / content-URI picks).
  final String? path;

  final int? sizeBytes;
  final String? mimeType;

  SukoonAttachmentKind get kind => sukoonAttachmentKindFor(name);

  /// «صورة • ٢٫٤ م.ب» style subtitle (size omitted when unknown).
  String get subtitle => sizeBytes == null
      ? kind.arabicLabel
      : '${kind.arabicLabel} • ${sukoonFormatBytes(sizeBytes!)}';

  @override
  bool operator ==(Object other) =>
      other is SukoonAttachment &&
      other.name == name &&
      other.path == path &&
      other.sizeBytes == sizeBytes;

  @override
  int get hashCode => Object.hash(name, path, sizeBytes);

  @override
  String toString() => 'SukoonAttachment($name, $subtitle)';
}

/// اختيار المرفقات — picker entry points. Every method returns an empty
/// list on cancel *and* on failure (permission denied, no camera, …),
/// reporting failures through [onError] with an Arabic message and,
/// optionally, the Sukoon Island.
abstract final class SukoonAttachments {
  static final ip.ImagePicker _imagePicker = ip.ImagePicker();

  static void _report(
    BuildContext? context,
    ValueChanged<String>? onError,
    String message,
  ) {
    onError?.call(message);
    if (context != null && context.mounted) {
      SukoonIsland.error(context, message);
    }
  }

  /// صورة من المعرض — pick one image from the gallery.
  static Future<List<SukoonAttachment>> pickImage({
    BuildContext? context,
    ValueChanged<String>? onError,
    int? imageQuality = 85,
    double? maxWidth,
  }) async {
    try {
      final ip.XFile? file = await _imagePicker.pickImage(
        source: ip.ImageSource.gallery,
        imageQuality: imageQuality,
        maxWidth: maxWidth,
      );
      if (file == null) return const <SukoonAttachment>[];
      return <SukoonAttachment>[await _fromXFile(file)];
    } catch (_) {
      _report(
        context != null && context.mounted ? context : null,
        onError,
        'تعذّر فتح المعرض بهدوء',
      );
      return const <SukoonAttachment>[];
    }
  }

  /// صور متعددة — pick several images from the gallery.
  static Future<List<SukoonAttachment>> pickImages({
    BuildContext? context,
    ValueChanged<String>? onError,
    int? limit,
    int? imageQuality = 85,
  }) async {
    try {
      final List<ip.XFile> files = await _imagePicker.pickMultiImage(
        limit: limit,
        imageQuality: imageQuality,
      );
      return await Future.wait(files.map(_fromXFile));
    } catch (_) {
      _report(
        context != null && context.mounted ? context : null,
        onError,
        'تعذّر فتح المعرض بهدوء',
      );
      return const <SukoonAttachment>[];
    }
  }

  /// التقاط بالكاميرا — take a photo with the camera.
  static Future<List<SukoonAttachment>> takePhoto({
    BuildContext? context,
    ValueChanged<String>? onError,
    int? imageQuality = 85,
  }) async {
    try {
      final ip.XFile? file = await _imagePicker.pickImage(
        source: ip.ImageSource.camera,
        imageQuality: imageQuality,
      );
      if (file == null) return const <SukoonAttachment>[];
      return <SukoonAttachment>[await _fromXFile(file)];
    } catch (_) {
      _report(
        context != null && context.mounted ? context : null,
        onError,
        'تعذّرت الكاميرا — تأكد من إذن الكاميرا',
      );
      return const <SukoonAttachment>[];
    }
  }

  /// ملفات — pick files of any kind (or filtered by [extensions]).
  static Future<List<SukoonAttachment>> pickFiles({
    BuildContext? context,
    ValueChanged<String>? onError,
    List<String>? extensions,
    String dialogTitle = 'اختر ملفًا',
  }) async {
    try {
      // file_picker v13: static API, returns List<PlatformFile> directly
      // (empty on cancel) — no FilePickerResult wrapper any more.
      final List<fp.PlatformFile> files = await fp.FilePicker.pickFiles(
        dialogTitle: dialogTitle,
        type: extensions == null ? fp.FileType.any : fp.FileType.custom,
        allowedExtensions: extensions,
      );
      return files
          .map(
            (fp.PlatformFile f) => SukoonAttachment(
              name: f.name,
              path: f.path,
              sizeBytes: f.lengthSync(),
            ),
          )
          .toList();
    } catch (_) {
      _report(
        context != null && context.mounted ? context : null,
        onError,
        'تعذّر اختيار الملف بهدوء',
      );
      return const <SukoonAttachment>[];
    }
  }

  static Future<SukoonAttachment> _fromXFile(ip.XFile file) async {
    int? size;
    try {
      size = await file.length();
    } catch (_) {
      size = null;
    }
    return SukoonAttachment(
      name: file.name,
      path: file.path,
      sizeBytes: size,
      mimeType: file.mimeType,
    );
  }

  /// ورقة المرفقات — the Sukoon attachment sheet: camera / gallery /
  /// files as calm petal rows. Resolves with the picked attachments
  /// (empty list when dismissed or cancelled).
  static Future<List<SukoonAttachment>> showSheet(
    BuildContext context, {
    String title = 'إضافة مرفق',
    bool allowCamera = true,
    bool allowGallery = true,
    bool allowFiles = true,
    bool multiImage = true,
    List<String>? fileExtensions,
    ValueChanged<String>? onError,
  }) async {
    final int? choice = await SukoonSheets.show<int>(
      context,
      builder: (BuildContext sheetContext) {
        final ColorScheme colors = sheetContext.colors;
        Widget row(int index, IconData icon, String label, String subtitle) {
          return ListTile(
            leading: Container(
              width: 48,
              height: 48,
              decoration: ShapeDecoration(
                color: colors.primaryContainer,
                shape: const SukoonPetalBorder(radius: 16, seedRadius: 7),
              ),
              child: Icon(icon, color: colors.onPrimaryContainer),
            ),
            title: Text(label),
            subtitle: Text(subtitle),
            trailing: const SukoonSeedDot(size: 6),
            onTap: () => Navigator.pop(sheetContext, index),
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: sheetContext.textTheme.titleLarge),
            const SizedBox(height: SukoonSpacing.sm),
            if (allowCamera)
              row(0, Icons.photo_camera_rounded, 'الكاميرا', 'التقط صورة الآن'),
            if (allowGallery)
              row(
                1,
                Icons.photo_library_rounded,
                'المعرض',
                multiImage ? 'اختر صورة أو أكثر' : 'اختر صورة',
              ),
            if (allowFiles)
              row(2, Icons.attach_file_rounded, 'الملفات', 'مستندات وأي ملف'),
            const SizedBox(height: SukoonSpacing.xs),
          ],
        );
      },
    );
    if (choice == null || !context.mounted) {
      return const <SukoonAttachment>[];
    }
    return switch (choice) {
      0 => takePhoto(context: context, onError: onError),
      1 =>
        multiImage
            ? pickImages(context: context, onError: onError)
            : pickImage(context: context, onError: onError),
      _ => pickFiles(
        context: context,
        onError: onError,
        extensions: fileExtensions,
      ),
    };
  }
}

/// رقائق المرفقات — removable petal chips for picked attachments,
/// RTL-aware, with kind icon, name and Arabic size subtitle.
class SukoonAttachmentChips extends StatelessWidget {
  const SukoonAttachmentChips({
    super.key,
    required this.attachments,
    this.onRemove,
    this.onTap,
  });

  final List<SukoonAttachment> attachments;

  /// Called with the attachment to remove (chip gets a close button).
  final ValueChanged<SukoonAttachment>? onRemove;

  /// Called when a chip body is tapped (preview, …).
  final ValueChanged<SukoonAttachment>? onTap;

  @override
  Widget build(BuildContext context) {
    if (attachments.isEmpty) return const SizedBox.shrink();
    final ColorScheme colors = context.colors;
    return Wrap(
      spacing: SukoonSpacing.xs,
      runSpacing: SukoonSpacing.xs,
      children: <Widget>[
        for (final SukoonAttachment attachment in attachments)
          InputChip(
            avatar: Icon(
              attachment.kind.icon,
              size: 18,
              color: colors.onPrimaryContainer,
            ),
            label: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 180),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    attachment.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    attachment.subtitle,
                    style: context.textTheme.labelSmall,
                  ),
                ],
              ),
            ),
            deleteIcon: onRemove == null
                ? null
                : const Icon(Icons.close_rounded, size: 18),
            deleteIconColor: colors.onSurfaceVariant,
            onDeleted: onRemove == null ? null : () => onRemove!(attachment),
            onPressed: onTap == null ? null : () => onTap!(attachment),
            tooltip: attachment.name,
          ),
      ],
    );
  }
}
