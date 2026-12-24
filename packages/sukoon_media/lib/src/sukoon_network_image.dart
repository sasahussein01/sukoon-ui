// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Network Image: cached_network_image in Sukoon dress — petal
// corners, a calm shimmer placeholder with the seed dot, and the error
// seed (with retry) when a URL dies. Never throws into the host app.

import 'package:cached_network_image/cached_network_image.dart' as cni;
import 'package:sukoon_ui/sukoon_ui.dart';

import 'sukoon_media_common.dart';

/// صورة شبكية بهوية سكون — cached network image with petal radius,
/// shimmer placeholder and graceful error seed.
///
/// ```dart
/// SukoonNetworkImage(url: product.imageUrl, height: 180, fit: BoxFit.cover)
/// SukoonNetworkImage.avatar(url: user.avatarUrl, size: 56)
/// ```
class SukoonNetworkImage extends StatefulWidget {
  const SukoonNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.radius = SukoonRadius.petal,
    this.headers,
    this.cacheKey,
    this.semanticsLabel,
    this.placeholder,
    this.errorMessage = 'تعذّرت الصورة',
    this.showRetry = true,
    this.memCacheWidth,
  });

  /// صورة شخصية — circular avatar variant with the seed corner kept.
  const SukoonNetworkImage.avatar({
    super.key,
    required this.url,
    double size = 56,
    this.headers,
    this.cacheKey,
    this.semanticsLabel,
    this.placeholder,
    this.errorMessage = 'تعذّرت الصورة',
    this.showRetry = false,
  }) : width = size,
       height = size,
       fit = BoxFit.cover,
       radius = const BorderRadiusDirectional.all(Radius.circular(999)),
       memCacheWidth = null;

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;

  /// Petal radius by default; mirrors automatically in RTL.
  final BorderRadiusDirectional radius;

  final Map<String, String>? headers;
  final String? cacheKey;
  final String? semanticsLabel;

  /// Custom loading placeholder; defaults to the Sukoon shimmer.
  final WidgetBuilder? placeholder;

  /// Arabic message on the error seed.
  final String errorMessage;

  /// Offer a retry button on the error seed (evicts the cache entry).
  final bool showRetry;

  /// Decode width cap for large images in lists.
  final int? memCacheWidth;

  @override
  State<SukoonNetworkImage> createState() => _SukoonNetworkImageState();
}

class _SukoonNetworkImageState extends State<SukoonNetworkImage> {
  int _attempt = 0;

  Future<void> _retry() async {
    try {
      await cni.CachedNetworkImage.evictFromCache(
        widget.url,
        cacheKey: widget.cacheKey,
      );
    } catch (_) {
      // Eviction is best-effort; rebuilding with a fresh key still retries.
    }
    if (mounted) setState(() => _attempt++);
  }

  @override
  Widget build(BuildContext context) {
    final TextDirection direction = Directionality.of(context);
    final BorderRadius resolved = widget.radius.resolve(direction);
    final Widget child = widget.url.trim().isEmpty
        ? _errorSeed()
        : cni.CachedNetworkImage(
            key: ValueKey<String>('${widget.url}#$_attempt'),
            imageUrl: widget.url,
            width: widget.width,
            height: widget.height,
            fit: widget.fit,
            httpHeaders: widget.headers,
            cacheKey: widget.cacheKey,
            memCacheWidth: widget.memCacheWidth,
            fadeInDuration: SukoonMotion.bloom,
            fadeInCurve: SukoonMotion.travelCurve,
            fadeOutDuration: SukoonMotion.quick,
            placeholder: (BuildContext context, String url) =>
                widget.placeholder?.call(context) ??
                _SukoonShimmer(width: widget.width, height: widget.height),
            errorWidget: (BuildContext context, String url, Object error) =>
                _errorSeed(),
          );
    return Semantics(
      label: widget.semanticsLabel,
      image: true,
      child: ClipRRect(borderRadius: resolved, child: child),
    );
  }

  Widget _errorSeed() {
    final bool small =
        (widget.width != null && widget.width! < 96) ||
        (widget.height != null && widget.height! < 96);
    return Container(
      width: widget.width,
      height: widget.height,
      color: context.colors.surfaceContainer,
      child: SukoonMediaErrorSeed(
        message: widget.errorMessage,
        icon: Icons.image_not_supported_rounded,
        compact: small,
        onRetry: widget.showRetry && !small ? _retry : null,
      ),
    );
  }
}

/// لمعان هادئ — calm shimmer sweep over the surface container with a
/// breathing seed dot. Static when reduced-motion is on.
class _SukoonShimmer extends StatefulWidget {
  const _SukoonShimmer({this.width, this.height});

  final double? width;
  final double? height;

  @override
  State<_SukoonShimmer> createState() => _SukoonShimmerState();
}

class _SukoonShimmerState extends State<_SukoonShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) {
          final double t = _controller.value;
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional(-1 + 2 * t, -0.4),
                end: AlignmentDirectional(1 + 2 * t, 0.4),
                colors: <Color>[
                  colors.surfaceContainer,
                  colors.surfaceContainerHigh,
                  colors.surfaceContainer,
                ],
                stops: const <double>[0.25, 0.5, 0.75],
              ),
            ),
            child: child,
          );
        },
        child: const Center(child: SukoonSeedDot(size: 8)),
      ),
    );
  }
}
