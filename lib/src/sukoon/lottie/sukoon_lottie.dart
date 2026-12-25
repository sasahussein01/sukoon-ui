// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Lottie (v13) — نعم، Lottie لها مكتبة رسمية لـ Flutter
// (package:lottie) وهي مدمجة في Sukoon UI منذ v3. هذا الملف يقدّم
// الواجهة الكاملة: أصول/شبكة/ملف/ذاكرة، سرعة، عكس، مقطع (segment)،
// تلوين (tint)، تكرار، واحترام تقليل الحركة. كل الأنيميشن المدمجة
// أعمال أصلية مرسومة خصيصًا لسكون (بذرة/بتلة/جزيرة) — انظر
// docs/LOTTIE.md و tool/generate_lottie_v13.py.
//
// Yes — Lottie has an official Flutter library (`package:lottie`,
// verified latest 3.8.2 on pub.dev, 2026-12-24) and it has been
// integrated in Sukoon UI since v3. This file is the full-featured
// facade: asset/network/file/memory sources, speed, reverse, segment
// playback, tint, repeat, and reduced-motion respect. dotLottie
// (.lottie zip archives) is supported natively by the package — pass
// a `.lottie` asset/network/file/memory source exactly like JSON.

import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:lottie/lottie.dart';

import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

/// فئة الأنيميشن — animation category used by [SukoonLottieGallery].
enum SukoonLottieCategory {
  feedback('تغذية راجعة', 'Feedback'),
  loading('تحميل', 'Loading'),
  celebration('احتفال', 'Celebration'),
  empty('حالة فارغة', 'Empty state'),
  onboarding('ترحيب', 'Onboarding'),
  island('الجزيرة', 'Island'),
  notification('تنبيه', 'Notification');

  const SukoonLottieCategory(this.nameAr, this.nameEn);

  /// الاسم بالعربية.
  final String nameAr;

  /// English name.
  final String nameEn;
}

/// بيانات أنيميشن مدمج واحد — metadata for one bundled animation.
@immutable
class SukoonLottieInfo {
  const SukoonLottieInfo({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.category,
    required this.frames,
    this.loops = false,
  });

  /// Bundled name, e.g. `success_bloom` (file `assets/lottie/<id>.json`).
  final String id;

  /// الاسم بالعربية.
  final String nameAr;

  /// English name.
  final String nameEn;

  /// Category for galleries/filters.
  final SukoonLottieCategory category;

  /// Length in frames at 30 fps.
  final int frames;

  /// Whether it is designed to loop forever.
  final bool loops;

  /// Package asset path of the JSON.
  String get assetPath => 'assets/lottie/$id.json';

  /// Duration at natural speed.
  Duration get duration => Duration(milliseconds: (frames * 1000 / 30).round());

  @override
  bool operator ==(Object other) => other is SukoonLottieInfo && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// سجلّ كل الأنيميشن المدمجة — registry of every bundled animation.
///
/// ```dart
/// for (final SukoonLottieInfo info in SukoonLottieGallery.all) {
///   SukoonLottie.bundled(info.id, repeat: info.loops);
/// }
/// ```
abstract final class SukoonLottieGallery {
  /// All 12 bundled original animations (5 since v3 + 7 new in v13).
  static const List<SukoonLottieInfo> all = <SukoonLottieInfo>[
    SukoonLottieInfo(
      id: 'success_bloom',
      nameAr: 'تفتّح النجاح',
      nameEn: 'Success Bloom',
      category: SukoonLottieCategory.feedback,
      frames: 90,
    ),
    SukoonLottieInfo(
      id: 'check_draw',
      nameAr: 'رسم علامة الصح',
      nameEn: 'Check Draw',
      category: SukoonLottieCategory.feedback,
      frames: 60,
    ),
    SukoonLottieInfo(
      id: 'error_shake',
      nameAr: 'اهتزاز الخطأ',
      nameEn: 'Error Shake',
      category: SukoonLottieCategory.feedback,
      frames: 60,
    ),
    SukoonLottieInfo(
      id: 'seed_loader',
      nameAr: 'بذرة التحميل',
      nameEn: 'Seed Loader',
      category: SukoonLottieCategory.loading,
      frames: 90,
      loops: true,
    ),
    SukoonLottieInfo(
      id: 'loading_dots',
      nameAr: 'نقاط التحميل',
      nameEn: 'Loading Dots',
      category: SukoonLottieCategory.loading,
      frames: 60,
      loops: true,
    ),
    SukoonLottieInfo(
      id: 'heart_burst',
      nameAr: 'انفجار القلب',
      nameEn: 'Heart Burst',
      category: SukoonLottieCategory.celebration,
      frames: 90,
    ),
    SukoonLottieInfo(
      id: 'confetti_burst',
      nameAr: 'انفجار الاحتفال',
      nameEn: 'Confetti Burst',
      category: SukoonLottieCategory.celebration,
      frames: 90,
    ),
    SukoonLottieInfo(
      id: 'empty_seed',
      nameAr: 'البذرة الفارغة',
      nameEn: 'Empty Seed',
      category: SukoonLottieCategory.empty,
      frames: 90,
      loops: true,
    ),
    SukoonLottieInfo(
      id: 'seed_growth',
      nameAr: 'نموّ البذرة',
      nameEn: 'Seed Growth',
      category: SukoonLottieCategory.empty,
      frames: 90,
    ),
    SukoonLottieInfo(
      id: 'onboarding_bloom',
      nameAr: 'تفتّح الترحيب',
      nameEn: 'Onboarding Bloom',
      category: SukoonLottieCategory.onboarding,
      frames: 120,
    ),
    SukoonLottieInfo(
      id: 'island_pulse',
      nameAr: 'نبض الجزيرة',
      nameEn: 'Island Pulse',
      category: SukoonLottieCategory.island,
      frames: 90,
      loops: true,
    ),
    SukoonLottieInfo(
      id: 'bell_ring',
      nameAr: 'رنين الجرس',
      nameEn: 'Bell Ring',
      category: SukoonLottieCategory.notification,
      frames: 90,
    ),
  ];

  /// Every bundled id.
  static List<String> get ids =>
      all.map((SukoonLottieInfo i) => i.id).toList(growable: false);

  /// Look up by [SukoonLottieInfo.id]; null when unknown.
  static SukoonLottieInfo? byId(String id) {
    for (final SukoonLottieInfo info in all) {
      if (info.id == id) return info;
    }
    return null;
  }

  /// Animations in one [category].
  static List<SukoonLottieInfo> byCategory(SukoonLottieCategory category) => all
      .where((SukoonLottieInfo i) => i.category == category)
      .toList(growable: false);
}

/// مقطع تشغيل — a normalized playback segment (0..1 of the timeline).
///
/// ```dart
/// SukoonLottie.bundled('onboarding_bloom',
///     segment: SukoonLottieSegment(0.25, 0.75), repeat: true)
/// ```
@immutable
class SukoonLottieSegment {
  const SukoonLottieSegment(this.start, this.end)
    : assert(start >= 0 && start < 1, 'start must be in [0, 1)'),
      assert(end > start && end <= 1, 'end must be in (start, 1]');

  /// The whole timeline.
  static const SukoonLottieSegment full = SukoonLottieSegment(0, 1);

  /// Segment start, normalized 0..1.
  final double start;

  /// Segment end, normalized 0..1.
  final double end;

  /// Fraction of the timeline covered.
  double get length => end - start;

  @override
  bool operator ==(Object other) =>
      other is SukoonLottieSegment && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'SukoonLottieSegment($start, $end)';
}

/// إعدادات تشغيل قابلة للتحرير — editable playback settings, produced
/// by `SukoonLottieControls` and consumable by [SukoonLottie].
@immutable
class SukoonLottieSettings {
  const SukoonLottieSettings({
    this.speed = 1,
    this.reverse = false,
    this.repeat = false,
    this.segment = SukoonLottieSegment.full,
    this.tint,
  });

  /// Playback speed multiplier (0.1 slow … 3 fast).
  final double speed;

  /// Play backwards (ping-pong when [repeat] is also true).
  final bool reverse;

  /// Loop forever.
  final bool repeat;

  /// Timeline segment to play.
  final SukoonLottieSegment segment;

  /// Optional recolor tint applied to every shape.
  final Color? tint;

  SukoonLottieSettings copyWith({
    double? speed,
    bool? reverse,
    bool? repeat,
    SukoonLottieSegment? segment,
    Color? tint,
    bool clearTint = false,
  }) {
    return SukoonLottieSettings(
      speed: speed ?? this.speed,
      reverse: reverse ?? this.reverse,
      repeat: repeat ?? this.repeat,
      segment: segment ?? this.segment,
      tint: clearTint ? null : (tint ?? this.tint),
    );
  }

  /// Copy-paste Dart for these settings on a bundled animation [id].
  String toCode(String id) {
    final StringBuffer b = StringBuffer("SukoonLottie.bundled('$id'");
    if (speed != 1) b.write(', speed: ${speed.toStringAsFixed(2)}');
    if (reverse) b.write(', reverse: true');
    if (repeat) b.write(', repeat: true');
    if (segment != SukoonLottieSegment.full) {
      b.write(
        ', segment: SukoonLottieSegment('
        '${segment.start.toStringAsFixed(2)}, '
        '${segment.end.toStringAsFixed(2)})',
      );
    }
    if (tint != null) {
      final int v = tint!.toARGB32();
      b.write(
        ', tint: Color(0x${v.toRadixString(16).padLeft(8, '0').toUpperCase()})',
      );
    }
    b.write(')');
    return b.toString();
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonLottieSettings &&
      other.speed == speed &&
      other.reverse == reverse &&
      other.repeat == repeat &&
      other.segment == segment &&
      other.tint == tint;

  @override
  int get hashCode => Object.hash(speed, reverse, repeat, segment, tint);
}

/// متحكّم تشغيل — imperative playback control for a [SukoonLottie].
///
/// ```dart
/// final SukoonLottiePlaybackController c = SukoonLottiePlaybackController();
/// SukoonLottie.bundled('heart_burst', controller: c, autoPlay: false);
/// c.replay(); // on like tap
/// ```
class SukoonLottiePlaybackController extends ChangeNotifier {
  void Function()? _play;
  void Function()? _pause;
  void Function()? _reverse;
  void Function(double)? _seek;

  bool _isPlaying = false;

  /// Whether the attached animation is currently playing.
  bool get isPlaying => _isPlaying;

  /// Play from the segment start (or end, when reversed).
  void play() => _play?.call();

  /// Replay from the beginning of the segment.
  void replay() => _play?.call();

  /// Pause in place.
  void pause() => _pause?.call();

  /// Play backwards from the current position.
  void reverse() => _reverse?.call();

  /// Jump to a normalized position (0..1 of the full timeline).
  void seek(double value) => _seek?.call(value.clamp(0, 1));

  void _attach({
    required void Function() play,
    required void Function() pause,
    required void Function() reverse,
    required void Function(double) seek,
  }) {
    _play = play;
    _pause = pause;
    _reverse = reverse;
    _seek = seek;
  }

  void _detach() {
    _play = _pause = _reverse = null;
    _seek = null;
    _isPlaying = false;
  }

  void _setPlaying(bool value) {
    if (_isPlaying == value) return;
    _isPlaying = value;
    notifyListeners();
  }
}

enum _SukoonLottieSource { asset, network, file, memory }

/// أنيميشن Lottie بإعدادات سكون — Lottie animation with Sukoon defaults.
///
/// Sources: bundled Sukoon animations, your own asset, network URL,
/// file, or in-memory bytes. JSON and dotLottie (`.lottie`) both work —
/// the underlying `lottie` package decodes `.lottie` zip archives
/// natively. Reduced motion (`MediaQuery.disableAnimations`) shows a
/// static final frame instead of playing.
///
/// ```dart
/// SukoonLottie.bundled('confetti_burst', size: 180)
/// SukoonLottie.asset('assets/animations/welcome.json', repeat: true)
/// SukoonLottie.network('https://example.com/anim.lottie', speed: 1.5)
/// SukoonLottie.memory(bytes, tint: SukoonColors.lightPrimary)
/// ```
class SukoonLottie extends StatefulWidget {
  /// Your own asset (or a package asset when [package] is set).
  const SukoonLottie({
    super.key,
    required String asset,
    this.package,
    this.size = 160,
    this.width,
    this.height,
    this.repeat = false,
    this.autoPlay = true,
    this.speed = 1,
    this.reverse = false,
    this.segment = SukoonLottieSegment.full,
    this.tint,
    this.colorFilter,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.controller,
    this.onComplete,
    this.onCompleted,
    this.semanticLabel,
    this.respectReducedMotion = true,
    this.decoder,
  }) : _source = _SukoonLottieSource.asset,
       _asset = asset,
       _url = null,
       _headers = null,
       _file = null,
       _bytes = null;

  /// Alias of the default constructor, mirroring `Lottie.asset`.
  const SukoonLottie.asset(
    String asset, {
    super.key,
    this.package,
    this.size = 160,
    this.width,
    this.height,
    this.repeat = false,
    this.autoPlay = true,
    this.speed = 1,
    this.reverse = false,
    this.segment = SukoonLottieSegment.full,
    this.tint,
    this.colorFilter,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.controller,
    this.onComplete,
    this.onCompleted,
    this.semanticLabel,
    this.respectReducedMotion = true,
    this.decoder,
  }) : _source = _SukoonLottieSource.asset,
       _asset = asset,
       _url = null,
       _headers = null,
       _file = null,
       _bytes = null;

  /// Bundled Sukoon animation by name — see [SukoonLottieGallery.all].
  const SukoonLottie.bundled(
    String name, {
    super.key,
    this.size = 160,
    this.width,
    this.height,
    this.repeat = false,
    this.autoPlay = true,
    this.speed = 1,
    this.reverse = false,
    this.segment = SukoonLottieSegment.full,
    this.tint,
    this.colorFilter,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.controller,
    this.onComplete,
    this.onCompleted,
    this.semanticLabel,
    this.respectReducedMotion = true,
    this.decoder,
  }) : _source = _SukoonLottieSource.asset,
       _asset = 'assets/lottie/$name.json',
       package = 'sukoon_ui',
       _url = null,
       _headers = null,
       _file = null,
       _bytes = null;

  /// Animation from a network URL (JSON or `.lottie`).
  const SukoonLottie.network(
    String url, {
    super.key,
    Map<String, String>? headers,
    this.size = 160,
    this.width,
    this.height,
    this.repeat = false,
    this.autoPlay = true,
    this.speed = 1,
    this.reverse = false,
    this.segment = SukoonLottieSegment.full,
    this.tint,
    this.colorFilter,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.controller,
    this.onComplete,
    this.onCompleted,
    this.semanticLabel,
    this.respectReducedMotion = true,
    this.decoder,
  }) : _source = _SukoonLottieSource.network,
       _url = url,
       _headers = headers,
       package = null,
       _asset = null,
       _file = null,
       _bytes = null;

  /// Animation from a file. [file] is a `dart:io` `File` on IO
  /// platforms (typed as [Object] so this library stays web-safe).
  const SukoonLottie.file(
    Object file, {
    super.key,
    this.size = 160,
    this.width,
    this.height,
    this.repeat = false,
    this.autoPlay = true,
    this.speed = 1,
    this.reverse = false,
    this.segment = SukoonLottieSegment.full,
    this.tint,
    this.colorFilter,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.controller,
    this.onComplete,
    this.onCompleted,
    this.semanticLabel,
    this.respectReducedMotion = true,
    this.decoder,
  }) : _source = _SukoonLottieSource.file,
       _file = file,
       package = null,
       _asset = null,
       _url = null,
       _headers = null,
       _bytes = null;

  /// Animation from raw bytes (JSON, `.lottie` zip, or `.tgs` with a
  /// gzip [decoder]).
  const SukoonLottie.memory(
    Uint8List bytes, {
    super.key,
    this.size = 160,
    this.width,
    this.height,
    this.repeat = false,
    this.autoPlay = true,
    this.speed = 1,
    this.reverse = false,
    this.segment = SukoonLottieSegment.full,
    this.tint,
    this.colorFilter,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.controller,
    this.onComplete,
    this.onCompleted,
    this.semanticLabel,
    this.respectReducedMotion = true,
    this.decoder,
  }) : _source = _SukoonLottieSource.memory,
       _bytes = bytes,
       package = null,
       _asset = null,
       _url = null,
       _headers = null,
       _file = null;

  final _SukoonLottieSource _source;
  final String? _asset;
  final String? _url;
  final Map<String, String>? _headers;
  final Object? _file;
  final Uint8List? _bytes;

  /// Package that owns the asset (null for your own app assets).
  final String? package;

  /// Width and height when [width]/[height] are not given.
  final double size;

  /// Explicit width (overrides [size]).
  final double? width;

  /// Explicit height (overrides [size]).
  final double? height;

  /// Loop forever (ping-pong when [reverse] is true).
  final bool repeat;

  /// Start playing once loaded.
  final bool autoPlay;

  /// Playback speed multiplier (0.1 … 3).
  final double speed;

  /// Play backwards from the segment end.
  final bool reverse;

  /// Timeline segment to play.
  final SukoonLottieSegment segment;

  /// Recolor every shape with this tint (srcIn). Ignored when
  /// [colorFilter] is set.
  final Color? tint;

  /// Full color filter override, applied to every shape.
  final ColorFilter? colorFilter;

  /// How the animation fits its box.
  final BoxFit fit;

  /// Alignment inside the box.
  final AlignmentGeometry alignment;

  /// Imperative playback controller.
  final SukoonLottiePlaybackController? controller;

  /// Called when a non-repeating playback finishes (either direction).
  final VoidCallback? onComplete;

  /// Alias of [onComplete] kept for v3–v12 call-site compatibility.
  final VoidCallback? onCompleted;

  /// Accessibility label; the animation is decorative when null.
  final String? semanticLabel;

  /// Show a static final frame under reduced-motion settings.
  final bool respectReducedMotion;

  /// Custom decoder (e.g. pick one animation inside a `.lottie`
  /// archive, or `LottieComposition.decodeGZip` for Telegram `.tgs`).
  final LottieDecoder? decoder;

  @override
  State<SukoonLottie> createState() => _SukoonLottieState();
}

class _SukoonLottieState extends State<SukoonLottie>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  LottieComposition? _composition;
  bool _reduceMotion = false;

  double get _speed => widget.speed.clamp(0.1, 3).toDouble();

  @override
  void initState() {
    super.initState();
    _controller = _createController();
    _attachController();
  }

  AnimationController _createController() {
    final AnimationController c = AnimationController(
      vsync: this,
      lowerBound: widget.segment.start,
      upperBound: widget.segment.end,
      value: widget.reverse ? widget.segment.end : widget.segment.start,
    );
    c.addStatusListener(_onStatus);
    return c;
  }

  void _attachController() {
    widget.controller?._attach(
      play: _play,
      pause: () {
        _controller.stop();
        widget.controller?._setPlaying(false);
      },
      reverse: () {
        _controller.reverse();
        widget.controller?._setPlaying(true);
      },
      seek: (double v) {
        _controller.value = v
            .clamp(widget.segment.start, widget.segment.end)
            .toDouble();
      },
    );
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed ||
        status == AnimationStatus.dismissed) {
      widget.controller?._setPlaying(false);
      if (!widget.repeat) {
        widget.onComplete?.call();
        widget.onCompleted?.call();
      }
    }
  }

  void _applyDuration() {
    final LottieComposition? comp = _composition;
    if (comp == null) return;
    final double micros =
        comp.duration.inMicroseconds * widget.segment.length / _speed;
    _controller.duration = Duration(microseconds: micros.round());
  }

  void _play() {
    if (_composition == null) return;
    if (_reduceMotion && widget.respectReducedMotion) {
      _controller.value = widget.reverse
          ? widget.segment.start
          : widget.segment.end;
      widget.controller?._setPlaying(false);
      return;
    }
    widget.controller?._setPlaying(true);
    if (widget.repeat) {
      _controller.repeat(
        min: widget.segment.start,
        max: widget.segment.end,
        reverse: widget.reverse,
        period: _controller.duration,
      );
    } else if (widget.reverse) {
      _controller.reverse(from: widget.segment.end);
    } else {
      _controller.forward(from: widget.segment.start);
    }
  }

  void _onLoaded(LottieComposition composition) {
    _composition = composition;
    _applyDuration();
    if (widget.autoPlay) {
      _play();
    } else if (_reduceMotion && widget.respectReducedMotion) {
      _controller.value = widget.reverse
          ? widget.segment.start
          : widget.segment.end;
    }
  }

  @override
  void didUpdateWidget(SukoonLottie oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach();
      _attachController();
    }
    if (oldWidget.segment != widget.segment) {
      _controller.dispose();
      _controller = _createController();
      _attachController();
      _applyDuration();
      if (widget.autoPlay) _play();
    } else if (oldWidget.speed != widget.speed ||
        oldWidget.reverse != widget.reverse ||
        oldWidget.repeat != widget.repeat) {
      _applyDuration();
      if (widget.autoPlay) _play();
    }
  }

  @override
  void dispose() {
    widget.controller?._detach();
    _controller.dispose();
    super.dispose();
  }

  ColorFilter? get _filter =>
      widget.colorFilter ??
      (widget.tint == null
          ? null
          : ColorFilter.mode(widget.tint!, BlendMode.srcIn));

  @override
  Widget build(BuildContext context) {
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    final double w = widget.width ?? widget.size;
    final double h = widget.height ?? widget.size;
    Widget errorFallback(
      BuildContext context,
      Object error,
      StackTrace? stack,
    ) => SukoonSeedLoader(size: (w < h ? w : h) * 0.5);
    final Widget animation = switch (widget._source) {
      _SukoonLottieSource.asset => Lottie.asset(
        widget._asset!,
        package: widget.package,
        width: w,
        height: h,
        fit: widget.fit,
        alignment: widget.alignment,
        controller: _controller,
        decoder: widget.decoder,
        onLoaded: _onLoaded,
        errorBuilder: errorFallback,
      ),
      _SukoonLottieSource.network => Lottie.network(
        widget._url!,
        headers: widget._headers,
        width: w,
        height: h,
        fit: widget.fit,
        alignment: widget.alignment,
        controller: _controller,
        decoder: widget.decoder,
        onLoaded: _onLoaded,
        errorBuilder: errorFallback,
      ),
      _SukoonLottieSource.file => Lottie.file(
        widget._file!,
        width: w,
        height: h,
        fit: widget.fit,
        alignment: widget.alignment,
        controller: _controller,
        decoder: widget.decoder,
        onLoaded: _onLoaded,
        errorBuilder: errorFallback,
      ),
      _SukoonLottieSource.memory => Lottie.memory(
        widget._bytes!,
        width: w,
        height: h,
        fit: widget.fit,
        alignment: widget.alignment,
        controller: _controller,
        decoder: widget.decoder,
        onLoaded: _onLoaded,
        errorBuilder: errorFallback,
      ),
    };
    // Tint via ColorFiltered, not ValueDelegate.colorFilter(['**']):
    // the '**' keypath crashes lottie 3.8.2's resolveKeyPath on
    // unnamed shape contents (verified in tests).
    final Widget tinted = _filter == null
        ? animation
        : ColorFiltered(colorFilter: _filter!, child: animation);
    if (widget.semanticLabel == null) return tinted;
    return Semantics(label: widget.semanticLabel, child: tinted);
  }
}

/// اختصارات جاهزة للأنيميشن الجديدة — one-liner widgets for the v13
/// bundled animations (the v3 five keep their widgets in
/// `sukoon_media.dart`).
abstract final class SukoonLottiePresets {
  /// اهتزاز الخطأ — error shake for failed actions.
  static Widget error({double size = 120, VoidCallback? onComplete}) =>
      SukoonLottie.bundled('error_shake', size: size, onComplete: onComplete);

  /// نقاط التحميل — bouncing loading dots (loops).
  static Widget loadingDots({double size = 96}) =>
      SukoonLottie.bundled('loading_dots', size: size, repeat: true);

  /// انفجار الاحتفال — confetti burst for wins/purchases.
  static Widget confetti({double size = 200, VoidCallback? onComplete}) =>
      SukoonLottie.bundled(
        'confetti_burst',
        size: size,
        onComplete: onComplete,
      );

  /// نموّ البذرة — seed growth for empty states that will fill up.
  static Widget seedGrowth({double size = 160, bool repeat = false}) =>
      SukoonLottie.bundled('seed_growth', size: size, repeat: repeat);

  /// نبض الجزيرة — island pulse for notifications/activity.
  static Widget islandPulse({double size = 140}) =>
      SukoonLottie.bundled('island_pulse', size: size, repeat: true);

  /// رسم علامة الصح — drawn check ring for confirmations.
  static Widget checkDraw({double size = 120, VoidCallback? onComplete}) =>
      SukoonLottie.bundled('check_draw', size: size, onComplete: onComplete);

  /// رنين الجرس — ringing bell for reminders.
  static Widget bellRing({double size = 120, VoidCallback? onComplete}) =>
      SukoonLottie.bundled('bell_ring', size: size, onComplete: onComplete);
}

/// لون البذرة الذهبي كتلوين جاهز — ready-made tints in Sukoon colors.
abstract final class SukoonLottieTints {
  /// Deep teal primary.
  static const Color primary = SukoonColors.lightPrimary;

  /// Golden seed.
  static const Color seed = SukoonColors.lightSeed;

  /// Error red.
  static const Color error = SukoonColors.lightError;

  /// Dark-mode mint.
  static const Color mint = SukoonColors.darkPrimary;
}
