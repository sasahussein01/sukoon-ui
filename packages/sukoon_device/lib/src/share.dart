// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// SukoonShare — share text / links / files through the OS sheet,
// with a Sukoon Island «تمت المشاركة» when it lands. Dismissals stay
// silent; unavailable platforms explain themselves calmly.

import 'package:share_plus/share_plus.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import 'device_common.dart';
import 'haptics.dart';

/// Sharing in one line:
///
/// ```dart
/// await SukoonShare.text(context, 'جرّب سكون!');
/// await SukoonShare.files(context, [XFile(path)], text: 'إيصالك');
/// ```
abstract final class SukoonShare {
  /// Share plain [text] (optionally with [subject] for mail apps).
  static Future<ShareResultStatus> text(
    BuildContext? context,
    String text, {
    String? subject,
    String? title,
    bool islandConfirmation = true,
    SukoonNotifyCenter? center,
  }) => _share(
    context,
    ShareParams(text: text, subject: subject, title: title),
    islandConfirmation: islandConfirmation,
    center: center,
  );

  /// Share a [uri] (deep link, store link, …).
  static Future<ShareResultStatus> link(
    BuildContext? context,
    Uri uri, {
    String? title,
    bool islandConfirmation = true,
    SukoonNotifyCenter? center,
  }) => _share(
    context,
    ShareParams(uri: uri, title: title),
    islandConfirmation: islandConfirmation,
    center: center,
  );

  /// Share [files] with an optional accompanying [text].
  static Future<ShareResultStatus> files(
    BuildContext? context,
    List<XFile> files, {
    String? text,
    String? subject,
    bool islandConfirmation = true,
    SukoonNotifyCenter? center,
  }) => _share(
    context,
    ShareParams(files: files, text: text, subject: subject),
    islandConfirmation: islandConfirmation,
    center: center,
  );

  /// Share files by path — the no-XFile-import convenience.
  static Future<ShareResultStatus> filePaths(
    BuildContext? context,
    List<String> paths, {
    String? text,
    String? subject,
    bool islandConfirmation = true,
    SukoonNotifyCenter? center,
  }) => files(
    context,
    paths.map(XFile.new).toList(),
    text: text,
    subject: subject,
    islandConfirmation: islandConfirmation,
    center: center,
  );

  static Future<ShareResultStatus> _share(
    BuildContext? context,
    ShareParams params, {
    required bool islandConfirmation,
    SukoonNotifyCenter? center,
  }) async {
    final ShareResult result = await sukoonDeviceGuard(
      () => SharePlus.instance.share(
        ShareParams(
          text: params.text,
          subject: params.subject,
          title: params.title,
          uri: params.uri,
          files: params.files,
          // iPad popover anchor; harmless elsewhere.
          sharePositionOrigin: _originOf(context),
        ),
      ),
      ShareResult.unavailable,
    );
    if (islandConfirmation && context != null && context.mounted) {
      switch (result.status) {
        case ShareResultStatus.success:
          await SukoonRichHaptics.play(SukoonRichHapticPattern.bloom);
          if (!context.mounted) break;
          sukoonDeviceNotify(
            context,
            id: 'sukoon-device-share-ok',
            title: 'تمت المشاركة',
            icon: Icons.ios_share_rounded,
            category: 'المشاركة',
            center: center,
            duration: const Duration(seconds: 3),
          );
        case ShareResultStatus.unavailable:
          sukoonDeviceNotify(
            context,
            id: 'sukoon-device-share-unavailable',
            title: 'المشاركة غير متاحة هنا',
            body: 'جرّب النسخ بدلًا من ذلك',
            icon: Icons.ios_share_rounded,
            category: 'المشاركة',
            priority: SukoonNotifyPriority.high,
            center: center,
          );
        case ShareResultStatus.dismissed:
          break; // The user changed their mind — stay silent.
      }
    }
    return result.status;
  }

  static Rect? _originOf(BuildContext? context) {
    if (context == null) return null;
    return sukoonDeviceGuardSync<Rect?>(() {
      final RenderObject? box = context.findRenderObject();
      if (box is RenderBox && box.hasSize) {
        return box.localToGlobal(Offset.zero) & box.size;
      }
      return null;
    }, null);
  }
}
