// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Smooth (v13) — نظام النعومة: عزل إعادة الرسم، ضبط كاش
// الصور، إحماء الشيدرز، فيزياء تمرير (ارتداد iOS / هادئة)، انتقالات
// صفحات، تحوّل هيكل→محتوى، تحميل كسول، قوائم افتراضية، ومراقب
// تقطيع حيّ. الوصفة الكاملة في docs/PERFORMANCE.md.
//
// The smoothness system: repaint isolation, image-cache tuning,
// shader warm-up, scroll physics presets, page transitions,
// skeleton→content morph, deferred loading, virtualized lists and a
// live jank overlay. Full cookbook: docs/PERFORMANCE.md.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../icons.dart';
import '../../colors.dart' show Colors;
import '../../color_scheme.dart';
import '../../material.dart' show Material;
import '../../theme.dart';
import '../../page_transitions_theme.dart';
import '../sukoon_tokens.dart';
import '../v11/sukoon_devtools.dart' show SukoonFrameStats;

// ---------------------------------------------------------------------------
// Repaint isolation
// ---------------------------------------------------------------------------

/// حدود إعادة رسم سكون — repaint isolation with Sukoon defaults.
///
/// Wrap anything that animates on its own (island, loaders, charts,
/// glass) so its repaints never repaint the page behind it:
///
/// ```dart
/// SukoonRepaintBoundary(child: SukoonIslandPulse())
/// ```
class SukoonRepaintBoundary extends StatelessWidget {
  const SukoonRepaintBoundary({
    super.key,
    required this.child,
    this.debugLabel,
  });

  /// The isolated subtree.
  final Widget child;

  /// Optional label shown in debug paint tools.
  final String? debugLabel;

  @override
  Widget build(BuildContext context) => RepaintBoundary(child: child);
}

/// عزل سريع لأي ويدجت — `myWidget.isolated()`.
extension SukoonIsolated on Widget {
  /// Wrap this widget in a [SukoonRepaintBoundary].
  Widget isolated({String? debugLabel}) =>
      SukoonRepaintBoundary(debugLabel: debugLabel, child: this);
}

// ---------------------------------------------------------------------------
// Image cache + shader warm-up + one-call preset
// ---------------------------------------------------------------------------

/// إعدادات كاش الصور — image-cache size presets.
enum SukoonImageCachePreset {
  /// Small apps / low-memory phones: 100 images, 50 MB.
  calm(maximumSize: 100, maximumSizeBytes: 50 << 20),

  /// Default Sukoon balance: 250 images, 120 MB.
  balanced(maximumSize: 250, maximumSizeBytes: 120 << 20),

  /// Photo/gallery-heavy apps: 500 images, 250 MB.
  gallery(maximumSize: 500, maximumSizeBytes: 250 << 20);

  const SukoonImageCachePreset({
    required this.maximumSize,
    required this.maximumSizeBytes,
  });

  /// Max decoded images kept.
  final int maximumSize;

  /// Max decoded bytes kept.
  final int maximumSizeBytes;
}

/// مدخل نظام النعومة — one-call smoothness setup.
///
/// ```dart
/// void main() async {
///   WidgetsFlutterBinding.ensureInitialized();
///   await SukoonSmooth.apply(); // image cache + shader warm-up
///   runApp(const MyApp());
/// }
/// ```
abstract final class SukoonSmooth {
  /// Bundled Sukoon fragment shaders (see docs/SHADERS.md).
  static const List<String> sukoonShaders = <String>[
    'packages/sukoon_ui/shaders/ink_sparkle.frag',
    'packages/sukoon_ui/shaders/aurora_silk.frag',
    'packages/sukoon_ui/shaders/liquid_metal.frag',
    'packages/sukoon_ui/shaders/grain_gradient.frag',
    'packages/sukoon_ui/shaders/seed_constellation.frag',
  ];

  /// Tune Flutter's decoded-image cache. Call before `runApp` (or any
  /// time; it applies immediately). Returns the previous limits so a
  /// screen can restore them.
  static ({int size, int bytes}) tuneImageCache(SukoonImageCachePreset preset) {
    final ImageCache cache = PaintingBinding.instance.imageCache;
    final ({int size, int bytes}) previous = (
      size: cache.maximumSize,
      bytes: cache.maximumSizeBytes,
    );
    cache.maximumSize = preset.maximumSize;
    cache.maximumSizeBytes = preset.maximumSizeBytes;
    return previous;
  }

  /// Compile fragment shaders ahead of first use so the first glass /
  /// aurora frame does not hitch. Failures are swallowed (a missing
  /// shader must never block app start) and reported in debug mode.
  static Future<void> warmUpShaders([
    List<String> assetKeys = sukoonShaders,
  ]) async {
    for (final String key in assetKeys) {
      try {
        await ui.FragmentProgram.fromAsset(key);
      } catch (error) {
        if (kDebugMode) {
          debugPrint('SukoonSmooth: shader warm-up skipped for $key ($error)');
        }
      }
    }
  }

  /// Apply the recommended preset: balanced image cache + shader
  /// warm-up. Safe to call once at startup.
  static Future<void> apply({
    SukoonImageCachePreset imageCache = SukoonImageCachePreset.balanced,
    bool warmShaders = true,
  }) async {
    tuneImageCache(imageCache);
    if (warmShaders) await warmUpShaders();
  }

  /// Scroll physics for a [SukoonScrollPreset].
  static ScrollPhysics scrollPhysics(
    SukoonScrollPreset preset, {
    ScrollPhysics? parent,
  }) {
    return switch (preset) {
      SukoonScrollPreset.bounce => SukoonBounceScrollPhysics(parent: parent),
      SukoonScrollPreset.calm => SukoonCalmScrollPhysics(parent: parent),
      SukoonScrollPreset.paging => PageScrollPhysics(
        parent: SukoonBounceScrollPhysics(parent: parent),
      ),
    };
  }
}

// ---------------------------------------------------------------------------
// Scroll physics presets
// ---------------------------------------------------------------------------

/// إعدادات فيزياء التمرير — scroll-feel presets.
enum SukoonScrollPreset {
  /// iOS-like lively bounce.
  bounce('ارتداد حيوي', 'Bounce'),

  /// Calm Sukoon resistance (the library default feel).
  calm('هادئ', 'Calm'),

  /// Full-page snapping with bounce.
  paging('صفحات', 'Paging');

  const SukoonScrollPreset(this.nameAr, this.nameEn);

  /// الاسم بالعربية.
  final String nameAr;

  /// English name.
  final String nameEn;

  /// Ready-to-use physics for this preset.
  ScrollPhysics get physics => SukoonSmooth.scrollPhysics(this);
}

/// ارتداد بأسلوب iOS — lively iOS-like bouncing physics: fast
/// deceleration, light edge resistance, always scrollable feel.
class SukoonBounceScrollPhysics extends BouncingScrollPhysics {
  const SukoonBounceScrollPhysics({super.parent})
    : super(decelerationRate: ScrollDecelerationRate.fast);

  @override
  SukoonBounceScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      SukoonBounceScrollPhysics(parent: buildParent(ancestor));

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    if (!position.outOfRange) return offset;
    // Lighter resistance than stock: the edge feels springy, not sticky.
    return offset * 0.62;
  }
}

/// تمرير هادئ — calm physics: stronger edge resistance and normal
/// deceleration, so lists settle like a petal instead of snapping.
class SukoonCalmScrollPhysics extends BouncingScrollPhysics {
  const SukoonCalmScrollPhysics({super.parent})
    : super(decelerationRate: ScrollDecelerationRate.normal);

  @override
  SukoonCalmScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      SukoonCalmScrollPhysics(parent: buildParent(ancestor));

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    if (!position.outOfRange) return offset;
    final double overscroll = math.max(
      math.max(position.minScrollExtent - position.pixels, 0),
      math.max(position.pixels - position.maxScrollExtent, 0),
    );
    final double t = (1 - overscroll / position.viewportDimension).clamp(
      0.0,
      1.0,
    );
    return offset * 0.42 * t * t;
  }
}

// ---------------------------------------------------------------------------
// Page transitions
// ---------------------------------------------------------------------------

/// أنواع انتقال الصفحات — page-transition kinds.
enum SukoonPageTransition {
  /// تفتّح البذرة — seed bloom: gentle scale + fade (signature).
  bloom('تفتّح', 'Bloom'),

  /// تلاشي — plain calm fade.
  fade('تلاشي', 'Fade'),

  /// انزلاق — slide from the reading-end edge (RTL-aware).
  slide('انزلاق', 'Slide'),

  /// محور مشترك — shared axis: slide + fade, outgoing page parallaxes.
  sharedAxis('محور مشترك', 'Shared axis');

  const SukoonPageTransition(this.nameAr, this.nameEn);

  /// الاسم بالعربية.
  final String nameAr;

  /// English name.
  final String nameEn;
}

/// انتقالات صفحات سكون — the page-transition suite.
///
/// ```dart
/// Navigator.of(context).push(
///   SukoonPageTransitions.route<void>(
///     kind: SukoonPageTransition.bloom,
///     builder: (_) => const DetailsScreen(),
///   ),
/// );
/// // Or app-wide:
/// ThemeData(pageTransitionsTheme: SukoonPageTransitions.theme())
/// ```
abstract final class SukoonPageTransitions {
  /// Default transition duration (Seed Bloom travel).
  static const Duration duration = SukoonMotion.travel;

  /// Build the transition widget for [kind]. RTL-aware: slide and
  /// shared-axis enter from the reading-end edge.
  static Widget build(
    SukoonPageTransition kind,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double dir = rtl ? -1 : 1;
    final Animation<double> curved = CurvedAnimation(
      parent: animation,
      curve: SukoonMotion.travelCurve,
      reverseCurve: SukoonMotion.travelCurve.flipped,
    );
    return switch (kind) {
      SukoonPageTransition.fade => FadeTransition(
        opacity: curved,
        child: child,
      ),
      SukoonPageTransition.bloom => FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1).animate(
            CurvedAnimation(parent: animation, curve: SukoonMotion.bloomCurve),
          ),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.03),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        ),
      ),
      SukoonPageTransition.slide => SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0.28 * dir, 0),
          end: Offset.zero,
        ).animate(curved),
        child: FadeTransition(opacity: curved, child: child),
      ),
      SukoonPageTransition.sharedAxis => SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0.18 * dir, 0),
          end: Offset.zero,
        ).animate(curved),
        child: FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position:
                Tween<Offset>(
                  begin: Offset.zero,
                  end: Offset(-0.06 * dir, 0),
                ).animate(
                  CurvedAnimation(
                    parent: secondaryAnimation,
                    curve: SukoonMotion.travelCurve,
                  ),
                ),
            child: child,
          ),
        ),
      ),
    };
  }

  /// A [PageRoute] using [kind].
  static Route<T> route<T>({
    required WidgetBuilder builder,
    SukoonPageTransition kind = SukoonPageTransition.bloom,
    Duration transitionDuration = duration,
    RouteSettings? settings,
    bool fullscreenDialog = false,
  }) {
    return PageRouteBuilder<T>(
      settings: settings,
      fullscreenDialog: fullscreenDialog,
      transitionDuration: transitionDuration,
      reverseTransitionDuration: transitionDuration,
      pageBuilder: (BuildContext context, _, _) => builder(context),
      transitionsBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
        Widget child,
      ) => build(kind, context, animation, secondaryAnimation, child),
    );
  }

  /// A [PageTransitionsBuilder] for `ThemeData.pageTransitionsTheme`.
  static PageTransitionsBuilder builder([
    SukoonPageTransition kind = SukoonPageTransition.bloom,
  ]) {
    return _SukoonPageTransitionsBuilder(kind);
  }

  /// App-wide transitions theme applying [kind] on every platform.
  static PageTransitionsTheme theme([
    SukoonPageTransition kind = SukoonPageTransition.bloom,
  ]) {
    final PageTransitionsBuilder b = builder(kind);
    return PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        for (final TargetPlatform p in TargetPlatform.values) p: b,
      },
    );
  }
}

class _SukoonPageTransitionsBuilder extends PageTransitionsBuilder {
  const _SukoonPageTransitionsBuilder(this.kind);

  final SukoonPageTransition kind;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return SukoonPageTransitions.build(
      kind,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}

// ---------------------------------------------------------------------------
// Skeleton -> content morph
// ---------------------------------------------------------------------------

/// تحوّل الهيكل إلى المحتوى — morphs a skeleton placeholder into real
/// content with a calm crossfade + bloom scale, keeping layout size
/// stable so nothing jumps.
///
/// ```dart
/// SukoonSkeletonMorph(
///   loading: state.isLoading,
///   skeleton: const SukoonSkeleton(height: 120),
///   child: ProductCard(product),
/// )
/// ```
class SukoonSkeletonMorph extends StatelessWidget {
  const SukoonSkeletonMorph({
    super.key,
    required this.loading,
    required this.skeleton,
    required this.child,
    this.duration = SukoonMotion.settle,
  });

  /// True shows [skeleton], false morphs to [child].
  final bool loading;

  /// Placeholder shown while loading.
  final Widget skeleton;

  /// Real content.
  final Widget child;

  /// Morph duration.
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: reduce ? Duration.zero : duration,
      switchInCurve: SukoonMotion.bloomCurve,
      switchOutCurve: Curves.easeOut,
      layoutBuilder: (Widget? current, List<Widget> previous) => Stack(
        alignment: AlignmentDirectional.topStart,
        children: <Widget>[...previous, if (current != null) current],
      ),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.97, end: 1).animate(animation),
            child: child,
          ),
        );
      },
      child: loading
          ? KeyedSubtree(
              key: const ValueKey<String>('skeleton'),
              child: skeleton,
            )
          : KeyedSubtree(key: const ValueKey<String>('content'), child: child),
    );
  }
}

// ---------------------------------------------------------------------------
// Deferred / lazy loading
// ---------------------------------------------------------------------------

/// تحميل مؤجّل — builds [loader] after the first frame (or on demand),
/// showing [placeholder] meanwhile. Keeps heavy screens (charts, maps,
/// editors) off the startup path.
///
/// ```dart
/// SukoonDeferred(
///   loader: () async => const HeavyChart(),
///   placeholder: const SukoonSkeleton(height: 220),
/// )
/// ```
class SukoonDeferred extends StatefulWidget {
  const SukoonDeferred({
    super.key,
    required this.loader,
    this.placeholder = const SizedBox.shrink(),
    this.errorBuilder,
    this.delay = Duration.zero,
  });

  /// Builds the real widget, possibly asynchronously (deferred import).
  final Future<Widget> Function() loader;

  /// Shown until [loader] completes.
  final Widget placeholder;

  /// Shown if [loader] throws.
  final Widget Function(BuildContext context, Object error)? errorBuilder;

  /// Extra delay before loading starts (stagger heavy sections).
  final Duration delay;

  @override
  State<SukoonDeferred> createState() => _SukoonDeferredState();
}

class _SukoonDeferredState extends State<SukoonDeferred> {
  Widget? _child;
  Object? _error;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Never compete with the first frame / route transition.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.delay == Duration.zero) {
        _load();
      } else {
        _timer = Timer(widget.delay, _load);
      }
    });
  }

  Future<void> _load() async {
    try {
      final Widget child = await widget.loader();
      if (mounted) setState(() => _child = child);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return widget.errorBuilder?.call(context, _error!) ?? widget.placeholder;
    }
    final Widget? child = _child;
    if (child == null) return widget.placeholder;
    return SukoonSkeletonMorph(
      loading: false,
      skeleton: widget.placeholder,
      child: child,
    );
  }
}

// ---------------------------------------------------------------------------
// Virtualized list helper
// ---------------------------------------------------------------------------

/// إعدادات منطقة التخزين المؤقت للقوائم — list cache-extent presets.
enum SukoonCacheExtentPreset {
  /// Memory-tight: ~1 screen ahead (250px).
  tight(250),

  /// Balanced default: ~2 screens ahead (600px).
  balanced(600),

  /// Silky fast-scroll: ~4 screens ahead (1200px), more memory.
  generous(1200);

  const SukoonCacheExtentPreset(this.pixels);

  /// Cache extent in logical pixels.
  final double pixels;
}

/// قائمة افتراضية ناعمة — virtualized list with Sukoon defaults:
/// cache-extent preset, calm/bounce physics, repaint-isolated items.
///
/// ```dart
/// SukoonVirtualList(
///   itemCount: products.length,
///   itemBuilder: (_, i) => ProductTile(products[i]),
/// )
/// ```
class SukoonVirtualList extends StatelessWidget {
  const SukoonVirtualList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.separatorBuilder,
    this.cacheExtent = SukoonCacheExtentPreset.balanced,
    this.scrollPreset = SukoonScrollPreset.calm,
    this.padding,
    this.itemExtent,
    this.prototypeItem,
    this.shrinkWrap = false,
    this.controller,
    this.reverse = false,
  });

  /// Number of items.
  final int itemCount;

  /// Builds item [index]; keep it cheap and const where possible.
  final IndexedWidgetBuilder itemBuilder;

  /// Optional separator between items.
  final IndexedWidgetBuilder? separatorBuilder;

  /// How far ahead items are pre-built.
  final SukoonCacheExtentPreset cacheExtent;

  /// Scroll feel.
  final SukoonScrollPreset scrollPreset;

  /// List padding.
  final EdgeInsetsGeometry? padding;

  /// Fixed item extent (fastest layout) when items are uniform.
  final double? itemExtent;

  /// Prototype item for extent estimation.
  final Widget? prototypeItem;

  /// Size the list to its content (avoid inside another scrollable).
  final bool shrinkWrap;

  /// Scroll controller.
  final ScrollController? controller;

  /// Reverse scroll direction.
  final bool reverse;

  @override
  Widget build(BuildContext context) {
    final ScrollPhysics physics = scrollPreset.physics;
    if (separatorBuilder != null) {
      return ListView.separated(
        itemCount: itemCount,
        itemBuilder: itemBuilder,
        separatorBuilder: separatorBuilder!,
        cacheExtent: cacheExtent.pixels,
        physics: physics,
        padding: padding,
        shrinkWrap: shrinkWrap,
        controller: controller,
        reverse: reverse,
        addRepaintBoundaries: true,
        addAutomaticKeepAlives: false,
      );
    }
    return ListView.builder(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      cacheExtent: cacheExtent.pixels,
      physics: physics,
      padding: padding,
      itemExtent: itemExtent,
      prototypeItem: prototypeItem,
      shrinkWrap: shrinkWrap,
      controller: controller,
      reverse: reverse,
      addRepaintBoundaries: true,
      addAutomaticKeepAlives: false,
    );
  }
}

// ---------------------------------------------------------------------------
// Jank overlay v2
// ---------------------------------------------------------------------------

/// مراقب التقطيع — live frame-time overlay (v2): bar chart of recent
/// frames, fps / average / p95, worst-frames list, tap to collapse.
///
/// ```dart
/// SukoonJankOverlay(enabled: kDebugMode, child: MyApp())
/// ```
///
/// Frame times come from [SchedulerBinding.addTimingsCallback]
/// (`FrameTiming.totalSpan`), so it measures real build+raster time
/// on device — profile mode gives the truest numbers.
class SukoonJankOverlay extends StatefulWidget {
  const SukoonJankOverlay({
    super.key,
    required this.child,
    this.enabled = true,
    this.alignment = AlignmentDirectional.topEnd,
    this.maxSamples = 90,
    this.initiallyExpanded = true,
  });

  /// App content under the overlay.
  final Widget child;

  /// Master switch (wire to `kDebugMode`/`kProfileMode`).
  final bool enabled;

  /// Corner the panel sits in.
  final AlignmentGeometry alignment;

  /// Frames kept for the chart/stats.
  final int maxSamples;

  /// Start expanded (chart visible) or as a compact fps pill.
  final bool initiallyExpanded;

  @override
  State<SukoonJankOverlay> createState() => _SukoonJankOverlayState();
}

class _SukoonJankOverlayState extends State<SukoonJankOverlay> {
  final List<Duration> _samples = <Duration>[];
  late bool _expanded = widget.initiallyExpanded;
  bool _listening = false;

  @override
  void initState() {
    super.initState();
    _syncListener();
  }

  @override
  void didUpdateWidget(SukoonJankOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncListener();
  }

  void _syncListener() {
    if (widget.enabled && !_listening) {
      SchedulerBinding.instance.addTimingsCallback(_onTimings);
      _listening = true;
    } else if (!widget.enabled && _listening) {
      SchedulerBinding.instance.removeTimingsCallback(_onTimings);
      _listening = false;
    }
  }

  void _onTimings(List<FrameTiming> timings) {
    if (!mounted) return;
    setState(() {
      for (final FrameTiming t in timings) {
        _samples.add(t.totalSpan);
      }
      if (_samples.length > widget.maxSamples) {
        _samples.removeRange(0, _samples.length - widget.maxSamples);
      }
    });
  }

  @override
  void dispose() {
    if (_listening) {
      SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    final SukoonFrameStats stats = SukoonFrameStats.fromDurations(_samples);
    final List<double> worst =
        _samples.map((Duration d) => d.inMicroseconds / 1000).toList()
          ..sort((double a, double b) => b.compareTo(a));
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    final Color fpsColor = stats.jankRatio < 0.05
        ? SukoonColors.lightPrimary
        : stats.jankRatio < 0.2
        ? SukoonColors.lightSeed
        : SukoonColors.lightError;
    return Stack(
      children: <Widget>[
        widget.child,
        Align(
          alignment: widget.alignment,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(SukoonSpacing.sm),
              child: Material(
                color: Colors.transparent,
                child: GestureDetector(
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: Container(
                    width: _expanded ? 232 : null,
                    padding: const EdgeInsets.all(SukoonSpacing.sm),
                    decoration: BoxDecoration(
                      color: scheme.surface.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(SukoonRadius.md),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.speed_rounded,
                              size: 16,
                              color: fpsColor,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${stats.fps.toStringAsFixed(0)} fps · '
                              '${stats.averageMs.toStringAsFixed(1)}ms',
                              textDirection: TextDirection.ltr,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurface,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              _expanded
                                  ? Icons.expand_less_rounded
                                  : Icons.expand_more_rounded,
                              size: 16,
                              color: scheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                        if (_expanded) ...<Widget>[
                          const SizedBox(height: SukoonSpacing.xs),
                          SizedBox(
                            height: 56,
                            child: CustomPaint(
                              painter: _SukoonFrameChartPainter(
                                samplesMs: _samples
                                    .map(
                                      (Duration d) => d.inMicroseconds / 1000,
                                    )
                                    .toList(),
                                budgetColor: scheme.outline,
                              ),
                              size: const Size(216, 56),
                            ),
                          ),
                          const SizedBox(height: SukoonSpacing.xs),
                          Text(
                            'p95 ${stats.p95Ms.toStringAsFixed(1)}ms · '
                            '${arabic ? 'تقطيع' : 'jank'} '
                            '${stats.jankCount}/${stats.sampleCount}',
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                              fontSize: 11,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          if (worst.isNotEmpty)
                            Text(
                              '${arabic ? 'الأسوأ' : 'Worst'}: '
                              '${worst.take(5).map((double v) => v.toStringAsFixed(0)).join(' · ')}ms',
                              textDirection: TextDirection.ltr,
                              style: TextStyle(
                                fontSize: 11,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SukoonFrameChartPainter extends CustomPainter {
  const _SukoonFrameChartPainter({
    required this.samplesMs,
    required this.budgetColor,
  });

  final List<double> samplesMs;
  final Color budgetColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (samplesMs.isEmpty) return;
    final double maxMs = math.max(34, samplesMs.reduce(math.max));
    final double barW = size.width / samplesMs.length;
    final Paint paint = Paint();
    for (int i = 0; i < samplesMs.length; i++) {
      final double ms = samplesMs[i];
      paint.color = ms <= SukoonFrameStats.budgetMs
          ? SukoonColors.lightPrimary
          : ms <= SukoonFrameStats.budgetMs * 2
          ? SukoonColors.lightSeed
          : SukoonColors.lightError;
      final double h = (ms / maxMs).clamp(0.04, 1.0) * size.height;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(i * barW, size.height - h, math.max(1, barW - 1), h),
          const Radius.circular(1),
        ),
        paint,
      );
    }
    // 60fps budget line.
    final double budgetY =
        size.height - (SukoonFrameStats.budgetMs / maxMs) * size.height;
    paint
      ..color = budgetColor
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, budgetY), Offset(size.width, budgetY), paint);
  }

  @override
  bool shouldRepaint(_SukoonFrameChartPainter old) =>
      old.samplesMs != samplesMs || old.budgetColor != budgetColor;
}
