// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Video: video_player bound to the core SukoonVideoChrome
// (seek bar with buffered track, speed menu, captions toggle, fullscreen
// action, double-tap ±10s). Loading shows the seed loader over a petal
// frame; failure shows the error seed with retry.
//
//   SukoonVideo.network(Uri.parse(url), title: 'درس اليوم',
//       onFullscreen: () => pushFullscreenRoute())

import 'dart:async';
import 'dart:io' as io;

import 'package:sukoon_ui/sukoon_ui.dart';
import 'package:video_player/video_player.dart' as vp;

import 'sukoon_media_common.dart';

/// فيديو بهوية سكون — a real video_player surface inside Sukoon chrome.
///
/// Owns its controller unless [controller] is supplied (then the caller
/// owns disposal). [onFullscreen] is a callback — the host decides how
/// fullscreen works (route push, orientation lock, …); when omitted the
/// fullscreen button is hidden by the chrome.
class SukoonVideo extends StatefulWidget {
  const SukoonVideo.network(
    Uri url, {
    super.key,
    this.controller,
    this.title,
    this.subtitle,
    this.autoPlay = false,
    this.looping = false,
    this.headers = const <String, String>{},
    this.aspectRatio,
    this.captionText,
    this.onFullscreen,
    this.onError,
    this.errorMessage = 'تعذّر تشغيل الفيديو',
  }) : _url = url,
       _asset = null,
       _file = null;

  const SukoonVideo.asset(
    String asset, {
    super.key,
    this.controller,
    this.title,
    this.subtitle,
    this.autoPlay = false,
    this.looping = false,
    this.aspectRatio,
    this.captionText,
    this.onFullscreen,
    this.onError,
    this.errorMessage = 'تعذّر تشغيل الفيديو',
  }) : _asset = asset,
       _url = null,
       _file = null,
       headers = const <String, String>{};

  // ignore: prefer_const_constructors_in_immutables
  SukoonVideo.file(
    io.File file, {
    super.key,
    this.controller,
    this.title,
    this.subtitle,
    this.autoPlay = false,
    this.looping = false,
    this.aspectRatio,
    this.captionText,
    this.onFullscreen,
    this.onError,
    this.errorMessage = 'تعذّر تشغيل الفيديو',
  }) : _file = file,
       _url = null,
       _asset = null,
       headers = const <String, String>{};

  final Uri? _url;
  final String? _asset;
  final io.File? _file;

  /// External controller (caller owns disposal). When set, the source
  /// arguments above are ignored and this controller is used as-is.
  final vp.VideoPlayerController? controller;

  final String? title;
  final String? subtitle;
  final bool autoPlay;
  final bool looping;
  final Map<String, String> headers;

  /// Overrides the video's own aspect ratio when set.
  final double? aspectRatio;

  /// Caption line shown when the chrome's captions toggle is on.
  final String? captionText;

  /// Fullscreen requested — host pushes its fullscreen route.
  final VoidCallback? onFullscreen;

  /// Arabic, user-safe error message callback.
  final ValueChanged<String>? onError;

  final String errorMessage;

  @override
  State<SukoonVideo> createState() => _SukoonVideoState();
}

class _SukoonVideoState extends State<SukoonVideo> {
  late vp.VideoPlayerController _controller;
  bool _ownsController = false;
  bool _captionsOn = false;
  double _speed = 1;
  String? _error;
  int _attempt = 0;

  @override
  void initState() {
    super.initState();
    _setup();
  }

  void _setup() {
    _error = null;
    if (widget.controller != null) {
      _controller = widget.controller!;
      _ownsController = false;
    } else if (widget._url != null) {
      _controller = vp.VideoPlayerController.networkUrl(
        widget._url!,
        httpHeaders: widget.headers,
      );
      _ownsController = true;
    } else if (widget._asset != null) {
      _controller = vp.VideoPlayerController.asset(widget._asset!);
      _ownsController = true;
    } else {
      _controller = vp.VideoPlayerController.file(widget._file!);
      _ownsController = true;
    }
    _controller.addListener(_onValue);
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    try {
      if (!_controller.value.isInitialized) {
        await _controller.initialize();
      }
      await _controller.setLooping(widget.looping);
      if (widget.autoPlay) await _controller.play();
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = widget.errorMessage);
      widget.onError?.call(widget.errorMessage);
    }
  }

  void _onValue() {
    if (!mounted) return;
    final vp.VideoPlayerValue value = _controller.value;
    if (value.hasError && _error == null) {
      _error = widget.errorMessage;
      widget.onError?.call(widget.errorMessage);
    }
    setState(() {});
  }

  Future<void> _retry() async {
    _controller.removeListener(_onValue);
    if (_ownsController) await _controller.dispose();
    if (!mounted) return;
    setState(() => _attempt++);
    _setup();
  }

  Future<void> _toggle() async {
    try {
      if (_controller.value.isPlaying) {
        await _controller.pause();
      } else {
        if (_controller.value.isCompleted) {
          await _controller.seekTo(Duration.zero);
        }
        await _controller.play();
      }
    } catch (_) {
      if (mounted) setState(() => _error = widget.errorMessage);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onValue);
    if (_ownsController) unawaited(_controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vp.VideoPlayerValue value = _controller.value;
    final double ratio =
        widget.aspectRatio ??
        (value.isInitialized ? value.aspectRatio : 16 / 9);
    final Duration buffered = value.buffered.isEmpty
        ? Duration.zero
        : value.buffered
              .map((range) => range.end)
              .reduce((Duration a, Duration b) => a > b ? a : b);
    final SukoonVideoPlaybackState playbackState = !value.isInitialized
        ? SukoonVideoPlaybackState.buffering
        : value.isBuffering
        ? SukoonVideoPlaybackState.buffering
        : value.isCompleted
        ? SukoonVideoPlaybackState.ended
        : value.isPlaying
        ? SukoonVideoPlaybackState.playing
        : SukoonVideoPlaybackState.paused;

    final Widget surface;
    if (_error != null) {
      surface = ColoredBox(
        color: context.colors.surfaceContainer,
        child: SukoonMediaErrorSeed(
          message: _error!,
          icon: Icons.videocam_off_rounded,
          onRetry: () => unawaited(_retry()),
        ),
      );
    } else if (!value.isInitialized) {
      surface = ColoredBox(
        color: SukoonColors.darkBackground,
        child: const Center(child: SukoonSeedLoader()),
      );
    } else {
      surface = vp.VideoPlayer(_controller);
    }

    return ClipRRect(
      borderRadius: SukoonRadius.petal.resolve(Directionality.of(context)),
      child: SukoonVideoChrome(
        key: ValueKey<int>(_attempt),
        title: widget.title,
        subtitle: widget.subtitle,
        position: value.position,
        duration: value.duration,
        buffered: buffered,
        state: playbackState,
        speed: _speed,
        captionsOn: _captionsOn,
        captionText: widget.captionText,
        aspectRatio: ratio,
        onPlayPause: _error == null ? () => unawaited(_toggle()) : null,
        onSeek: (Duration position) => unawaited(_controller.seekTo(position)),
        onSpeedChanged: (double speed) {
          setState(() => _speed = speed);
          unawaited(_controller.setPlaybackSpeed(speed));
        },
        onCaptionsChanged: widget.captionText == null
            ? null
            : (bool on) => setState(() => _captionsOn = on),
        onFullscreen: widget.onFullscreen,
        child: surface,
      ),
    );
  }
}
