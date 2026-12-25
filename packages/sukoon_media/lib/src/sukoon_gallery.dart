// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// photo_view gallery: swipe + pinch-zoom viewer in Sukoon identity
// (calm dark backdrop, petal caption chip, Arabic counter «٢ / ٥»).

import 'package:flutter/material.dart' as fm;
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import 'sukoon_media_common.dart';

/// صورة في المعرض — one gallery item.
class SukoonGalleryItem {
  const SukoonGalleryItem({
    required this.imageProvider,
    this.caption,
    this.semanticLabel,
    this.heroTag,
  });

  factory SukoonGalleryItem.network(
    String url, {
    String? caption,
    String? semanticLabel,
    Object? heroTag,
  }) => SukoonGalleryItem(
    imageProvider: NetworkImage(url),
    caption: caption,
    semanticLabel: semanticLabel,
    heroTag: heroTag,
  );

  factory SukoonGalleryItem.asset(
    String path, {
    String? caption,
    String? semanticLabel,
    Object? heroTag,
  }) => SukoonGalleryItem(
    imageProvider: AssetImage(path),
    caption: caption,
    semanticLabel: semanticLabel,
    heroTag: heroTag,
  );

  final ImageProvider imageProvider;
  final String? caption;
  final String? semanticLabel;
  final Object? heroTag;
}

String _arabicDigits(int value) {
  const List<String> digits = <String>[
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];
  return value.toString().replaceAllMapped(
    RegExp(r'[0-9]'),
    (Match m) => digits[int.parse(m[0]!)],
  );
}

/// عدّاد المعرض — pure counter label, unit-tested.
String sukoonGalleryCounter(int index, int count, {bool arabicDigits = true}) {
  if (count <= 0) return '';
  final int current = (index + 1).clamp(1, count);
  return arabicDigits
      ? '${_arabicDigits(current)} / ${_arabicDigits(count)}'
      : '$current / $count';
}

/// عارض معرض سكون — full-screen swipe/zoom gallery (photo_view).
///
/// ```dart
/// SukoonPhotoGalleryViewer.show(context, items: [
///   SukoonGalleryItem.network(url, caption: 'الواجهة'),
/// ]);
/// ```
/// Or embed [SukoonPhotoGalleryViewer] directly in a page. Empty items show
/// the calm error seed instead of a black void.
class SukoonPhotoGalleryViewer extends StatefulWidget {
  const SukoonPhotoGalleryViewer({
    super.key,
    required this.items,
    this.initialIndex = 0,
    this.onPageChanged,
    this.showCloseButton = true,
    this.onClose,
    this.arabicDigits = true,
    this.enableRotation = false,
  });

  final List<SukoonGalleryItem> items;
  final int initialIndex;
  final ValueChanged<int>? onPageChanged;
  final bool showCloseButton;
  final VoidCallback? onClose;
  final bool arabicDigits;
  final bool enableRotation;

  /// Push as a full-screen dialog route.
  static Future<void> show(
    BuildContext context, {
    required List<SukoonGalleryItem> items,
    int initialIndex = 0,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (BuildContext context) => Scaffold(
          backgroundColor: Colors.black,
          body: SukoonPhotoGalleryViewer(
            items: items,
            initialIndex: initialIndex,
          ),
        ),
      ),
    );
  }

  @override
  State<SukoonPhotoGalleryViewer> createState() =>
      _SukoonPhotoGalleryViewerState();
}

class _SukoonPhotoGalleryViewerState extends State<SukoonPhotoGalleryViewer> {
  late final PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.items.isEmpty
        ? 0
        : widget.initialIndex.clamp(0, widget.items.length - 1);
    _controller = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return const ColoredBox(
        color: Colors.black,
        child: SukoonMediaErrorSeed(
          message: 'لا صور لعرضها بعد',
          icon: Icons.photo_library_outlined,
        ),
      );
    }
    final SukoonGalleryItem current = widget.items[_index];
    return ColoredBox(
      color: Colors.black,
      child: Stack(
        children: <Widget>[
          PhotoViewGallery.builder(
            itemCount: widget.items.length,
            pageController: _controller,
            enableRotation: widget.enableRotation,
            backgroundDecoration: const BoxDecoration(color: Colors.black),
            onPageChanged: (int index) {
              setState(() => _index = index);
              widget.onPageChanged?.call(index);
            },
            loadingBuilder: (BuildContext context, ImageChunkEvent? event) =>
                const Center(
                  child: CircularProgressIndicator(color: Colors.white70),
                ),
            builder: (BuildContext context, int index) {
              final SukoonGalleryItem item = widget.items[index];
              return PhotoViewGalleryPageOptions(
                imageProvider: item.imageProvider,
                semanticLabel: item.semanticLabel ?? item.caption,
                minScale: PhotoViewComputedScale.contained,
                maxScale: PhotoViewComputedScale.covered * 3,
                initialScale: PhotoViewComputedScale.contained,
                heroAttributes: item.heroTag == null
                    ? null
                    : PhotoViewHeroAttributes(tag: item.heroTag!),
                errorBuilder:
                    (BuildContext context, Object error, StackTrace? stack) =>
                        const SukoonMediaErrorSeed(
                          message: 'تعذّر تحميل الصورة',
                          icon: Icons.broken_image_outlined,
                        ),
              );
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(SukoonSpacing.md),
              child: Row(
                children: <Widget>[
                  if (widget.showCloseButton)
                    _GalleryChipButton(
                      icon: Icons.close_rounded,
                      label: 'إغلاق',
                      onTap:
                          widget.onClose ??
                          () => Navigator.of(context).maybePop(),
                    ),
                  const Spacer(),
                  _GalleryChip(
                    child: Text(
                      sukoonGalleryCounter(
                        _index,
                        widget.items.length,
                        arabicDigits: widget.arabicDigits,
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (current.caption != null)
            PositionedDirectional(
              start: SukoonSpacing.lg,
              end: SukoonSpacing.lg,
              bottom: SukoonSpacing.xl,
              child: SafeArea(
                child: _GalleryChip(
                  child: Text(
                    current.caption!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
          if (widget.items.length > 1)
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: SukoonSpacing.sm,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  for (int i = 0; i < widget.items.length; i++)
                    AnimatedContainer(
                      duration: SukoonMotion.quick,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _index ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == _index
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _GalleryChip extends StatelessWidget {
  const _GalleryChip({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SukoonSpacing.md,
        vertical: SukoonSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(SukoonRadius.pill),
      ),
      child: child,
    );
  }
}

class _GalleryChipButton extends StatelessWidget {
  const _GalleryChipButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: fm.Material(
        type: fm.MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }
}

/// Alias matching the v12 spec name. NOTE: core `sukoon_ui` also exports
/// a `SukoonGalleryViewer` (lightweight built-in); when importing both
/// packages use [SukoonPhotoGalleryViewer] (this photo_view version) or
/// `hide SukoonGalleryViewer` on one import.
typedef SukoonGalleryViewer = SukoonPhotoGalleryViewer;
