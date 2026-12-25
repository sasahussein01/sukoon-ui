// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// فيديو مخزّن مؤقتًا بهوية سكون — cached video helper: a small cache
// abstraction (memory + file LRU) in front of video_player/SukoonVideo,
// so repeat plays are instant and offline-friendly. Guarded: any
// cache/download failure falls back to streaming.

import 'dart:async';
import 'dart:collection';
import 'dart:io' as io;
import 'dart:typed_data';

import 'package:sukoon_ui/sukoon_ui.dart';

import 'sukoon_media_common.dart';
import 'sukoon_video.dart';

/// Stable cache key for a URL (FNV-1a 64-bit, hex). Pure.
String sukoonVideoCacheKey(Uri url) {
  final String input = url.toString();
  int hash = 0xcbf29ce484222325;
  for (final int unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x100000001b3) & 0xFFFFFFFFFFFFFFFF;
  }
  final String ext = url.pathSegments.isEmpty
      ? 'mp4'
      : url.pathSegments.last.split('.').last.toLowerCase();
  final String safeExt = RegExp(r'^[a-z0-9]{2,5}$').hasMatch(ext) ? ext : 'mp4';
  return '${hash.toRadixString(16).padLeft(16, '0')}.$safeExt';
}

/// LRU eviction plan: given entries (key → size, oldest first) and a
/// byte budget, which keys to evict. Pure + testable.
List<String> sukoonCacheEvictionPlan(
  LinkedHashMap<String, int> entriesOldestFirst,
  int maxBytes,
) {
  int total = entriesOldestFirst.values.fold<int>(0, (int a, int b) => a + b);
  final List<String> evict = <String>[];
  for (final MapEntry<String, int> entry in entriesOldestFirst.entries) {
    if (total <= maxBytes) break;
    evict.add(entry.key);
    total -= entry.value;
  }
  return evict;
}

/// مصدر فيديو محلول — resolved playable source.
@immutable
class SukoonResolvedVideo {
  const SukoonResolvedVideo({
    required this.url,
    this.filePath,
    this.fromCache = false,
  });

  final Uri url;

  /// Local cached file when available.
  final String? filePath;
  final bool fromCache;
}

/// تجريد كاش الفيديو — video cache abstraction.
///
/// Implementations must never throw from [resolve]: on any failure
/// return a streaming source (`filePath: null`).
abstract interface class SukoonVideoCache {
  Future<SukoonResolvedVideo> resolve(
    Uri url, {
    Map<String, String> headers = const <String, String>{},
  });

  Future<void> clear();
}

/// كاش ذاكرة — in-memory bytes cache (small clips / tests / previews).
class SukoonMemoryVideoCache implements SukoonVideoCache {
  SukoonMemoryVideoCache({this.maxBytes = 32 * 1024 * 1024, this.downloader});

  final int maxBytes;

  /// Optional fetcher; without it the cache only serves [put] bytes.
  final Future<Uint8List> Function(Uri, Map<String, String>)? downloader;
  final LinkedHashMap<String, Uint8List> _entries =
      LinkedHashMap<String, Uint8List>();

  int get totalBytes =>
      _entries.values.fold<int>(0, (int a, Uint8List b) => a + b.length);
  int get entryCount => _entries.length;
  bool contains(Uri url) => _entries.containsKey(sukoonVideoCacheKey(url));
  Uint8List? bytesFor(Uri url) => _entries[sukoonVideoCacheKey(url)];

  void put(Uri url, Uint8List bytes) {
    final String key = sukoonVideoCacheKey(url);
    _entries.remove(key);
    _entries[key] = bytes;
    final LinkedHashMap<String, int> sizes = LinkedHashMap<String, int>.from(
      _entries.map(
        (String k, Uint8List v) => MapEntry<String, int>(k, v.length),
      ),
    );
    for (final String evict in sukoonCacheEvictionPlan(sizes, maxBytes)) {
      if (evict != key) _entries.remove(evict);
    }
  }

  @override
  Future<SukoonResolvedVideo> resolve(
    Uri url, {
    Map<String, String> headers = const <String, String>{},
  }) async {
    final String key = sukoonVideoCacheKey(url);
    final Uint8List? hit = _entries.remove(key);
    if (hit != null) {
      _entries[key] = hit; // refresh LRU position
      return SukoonResolvedVideo(url: url, fromCache: true);
    }
    final Future<Uint8List> Function(Uri, Map<String, String>)? download =
        downloader;
    if (download == null) {
      return SukoonResolvedVideo(url: url);
    }
    try {
      final Uint8List bytes = await download(url, headers);
      if (bytes.isNotEmpty && bytes.length <= maxBytes) {
        put(url, bytes);
        return SukoonResolvedVideo(url: url, fromCache: true);
      }
    } catch (_) {
      // Fall through to streaming.
    }
    return SukoonResolvedVideo(url: url);
  }

  @override
  Future<void> clear() async => _entries.clear();
}

/// كاش ملفات — file cache under a host-provided [directory]
/// (e.g. app cache dir from path_provider in the host app — this
/// package adds no path_provider dependency). Downloads with
/// dart:io HttpClient; failures fall back to streaming.
class SukoonFileVideoCache implements SukoonVideoCache {
  SukoonFileVideoCache({
    required this.directory,
    this.maxBytes = 256 * 1024 * 1024,
    this.maxAge = const Duration(days: 14),
  });

  final io.Directory directory;
  final int maxBytes;
  final Duration maxAge;

  io.File _fileFor(Uri url) =>
      io.File('${directory.path}/${sukoonVideoCacheKey(url)}');

  @override
  Future<SukoonResolvedVideo> resolve(
    Uri url, {
    Map<String, String> headers = const <String, String>{},
  }) async {
    try {
      final io.File file = _fileFor(url);
      if (await file.exists()) {
        final io.FileStat stat = await file.stat();
        final bool fresh =
            DateTime.now().difference(stat.modified) <= maxAge && stat.size > 0;
        if (fresh) {
          // Touch for LRU ordering.
          unawaited(file.setLastModified(DateTime.now()));
          return SukoonResolvedVideo(
            url: url,
            filePath: file.path,
            fromCache: true,
          );
        }
        await file.delete();
      }
      await directory.create(recursive: true);
      final io.File tmp = io.File('${file.path}.part');
      final io.HttpClient client = io.HttpClient();
      try {
        final io.HttpClientRequest request = await client.getUrl(url);
        headers.forEach(request.headers.set);
        final io.HttpClientResponse response = await request.close();
        if (response.statusCode < 200 || response.statusCode >= 300) {
          return SukoonResolvedVideo(url: url);
        }
        final io.IOSink sink = tmp.openWrite();
        await response.pipe(sink);
      } finally {
        client.close(force: true);
      }
      if (await tmp.exists() && await tmp.length() > 0) {
        await tmp.rename(file.path);
        await _evict();
        return SukoonResolvedVideo(
          url: url,
          filePath: file.path,
          fromCache: true,
        );
      }
    } catch (_) {
      // Fall through to streaming.
    }
    return SukoonResolvedVideo(url: url);
  }

  Future<void> _evict() async {
    try {
      if (!await directory.exists()) return;
      final List<io.File> files = await directory
          .list()
          .where((io.FileSystemEntity e) => e is io.File)
          .cast<io.File>()
          .toList();
      final List<(io.File, io.FileStat)> stats = <(io.File, io.FileStat)>[];
      for (final io.File f in files) {
        stats.add((f, await f.stat()));
      }
      stats.sort(
        ((io.File, io.FileStat) a, (io.File, io.FileStat) b) =>
            a.$2.modified.compareTo(b.$2.modified),
      );
      final LinkedHashMap<String, int> sizes =
          LinkedHashMap<String, int>.fromEntries(
            stats.map(
              ((io.File, io.FileStat) e) =>
                  MapEntry<String, int>(e.$1.path, e.$2.size),
            ),
          );
      for (final String path in sukoonCacheEvictionPlan(sizes, maxBytes)) {
        await io.File(path).delete();
      }
    } catch (_) {
      // Eviction is best-effort.
    }
  }

  @override
  Future<void> clear() async {
    try {
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    } catch (_) {
      // Guarded.
    }
  }
}

/// فيديو مخزّن بهوية سكون — cached Sukoon video.
///
/// Resolves [url] through [cache] (file when cached/downloaded,
/// stream otherwise) and plays it in the existing [SukoonVideo]
/// chrome. While resolving, shows a calm seed loader.
class SukoonCachedVideo extends StatefulWidget {
  const SukoonCachedVideo({
    super.key,
    required this.url,
    required this.cache,
    this.title,
    this.subtitle,
    this.autoPlay = false,
    this.looping = false,
    this.headers = const <String, String>{},
    this.aspectRatio,
    this.onResolved,
    this.onError,
  });

  final Uri url;
  final SukoonVideoCache cache;
  final String? title;
  final String? subtitle;
  final bool autoPlay;
  final bool looping;
  final Map<String, String> headers;
  final double? aspectRatio;
  final ValueChanged<SukoonResolvedVideo>? onResolved;
  final ValueChanged<String>? onError;

  @override
  State<SukoonCachedVideo> createState() => _SukoonCachedVideoState();
}

class _SukoonCachedVideoState extends State<SukoonCachedVideo> {
  SukoonResolvedVideo? _resolved;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_resolve());
  }

  @override
  void didUpdateWidget(SukoonCachedVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url || oldWidget.cache != widget.cache) {
      _resolved = null;
      _error = null;
      unawaited(_resolve());
    }
  }

  Future<void> _resolve() async {
    try {
      final SukoonResolvedVideo resolved = await widget.cache.resolve(
        widget.url,
        headers: widget.headers,
      );
      if (!mounted) return;
      setState(() => _resolved = resolved);
      widget.onResolved?.call(resolved);
    } catch (e) {
      // Caches are contractually non-throwing; stay guarded anyway and
      // stream directly.
      if (!mounted) return;
      setState(() => _resolved = SukoonResolvedVideo(url: widget.url));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    if (_error != null) {
      return SukoonMediaErrorSeed(
        message: 'تعذّر تشغيل الفيديو',
        detail: _error,
        icon: Icons.videocam_off_rounded,
        onRetry: () {
          setState(() => _error = null);
          unawaited(_resolve());
        },
      );
    }
    final SukoonResolvedVideo? resolved = _resolved;
    if (resolved == null) {
      return AspectRatio(
        aspectRatio: widget.aspectRatio ?? 16 / 9,
        child: Container(
          decoration: ShapeDecoration(
            color: colors.surfaceContainerLow,
            shape: const SukoonPetalBorder(
              radius: SukoonRadius.lg,
              seedRadius: SukoonRadius.sm,
            ),
          ),
          child: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                CircularProgressIndicator(),
                SizedBox(height: SukoonSpacing.sm),
                Text('بنجهّز الفيديو بهدوء…'),
              ],
            ),
          ),
        ),
      );
    }
    if (resolved.filePath != null) {
      return SukoonVideo.file(
        io.File(resolved.filePath!),
        title: widget.title,
        subtitle: widget.subtitle,
        autoPlay: widget.autoPlay,
        looping: widget.looping,
        aspectRatio: widget.aspectRatio,
        onError: widget.onError,
      );
    }
    return SukoonVideo.network(
      widget.url,
      title: widget.title,
      subtitle: widget.subtitle,
      autoPlay: widget.autoPlay,
      looping: widget.looping,
      headers: widget.headers,
      aspectRatio: widget.aspectRatio,
      onError: widget.onError,
    );
  }
}
