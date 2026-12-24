// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// SukoonDeepLinks — incoming links as a calm stream of parsed
// routes, announced on the Island and handed to your router.

import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import 'device_common.dart';

/// A parsed incoming link: normalised route, segments and query,
/// ready to hand to any router. Pure value type.
class SukoonDeepLink {
  const SukoonDeepLink(this.uri);

  /// Parses [raw]; null when it is not a usable absolute link. Pure.
  static SukoonDeepLink? parse(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final Uri? uri = Uri.tryParse(raw.trim());
    if (uri == null || !uri.hasScheme) return null;
    return SukoonDeepLink(uri);
  }

  /// The original URI.
  final Uri uri;

  /// Scheme (`sukoon`, `https`, …), lower-cased by [Uri].
  String get scheme => uri.scheme;

  /// Host for https / app links ('' for custom schemes without one).
  String get host => uri.host;

  /// True for http(s) universal / app links.
  bool get isWebLink => scheme == 'https' || scheme == 'http';

  /// Normalised route: `/wallet/send` — host becomes the first
  /// segment for custom schemes (`sukoon://wallet/send` →
  /// `/wallet/send`), trailing slashes trimmed, root stays `/`.
  String get route {
    final List<String> parts = <String>[
      if (!isWebLink && host.isNotEmpty) host,
      ...uri.pathSegments.where((String s) => s.isNotEmpty),
    ];
    return parts.isEmpty ? '/' : '/${parts.join('/')}';
  }

  /// Route segments, e.g. `['wallet', 'send']` for `/wallet/send`.
  List<String> get segments =>
      route.split('/').where((String s) => s.isNotEmpty).toList();

  /// First segment (feature name), or '' for the root route.
  String get feature => segments.isEmpty ? '' : segments.first;

  /// Query parameters.
  Map<String, String> get query => uri.queryParameters;

  /// One query parameter, or null.
  String? param(String name) => uri.queryParameters[name];

  /// One query parameter as an int, or null.
  int? intParam(String name) {
    final String? raw = param(name);
    return raw == null ? null : int.tryParse(raw);
  }

  /// «رابط وارد — /wallet/send» for Island / logs.
  String get arabicLabel => 'رابط وارد — $route';

  @override
  bool operator ==(Object other) => other is SukoonDeepLink && other.uri == uri;

  @override
  int get hashCode => uri.hashCode;

  @override
  String toString() => 'SukoonDeepLink($uri)';
}

/// Handle returned by [SukoonDeepLinks.listen].
class SukoonDeepLinkWatcher {
  SukoonDeepLinkWatcher._(this._sub);

  final StreamSubscription<SukoonDeepLink> _sub;

  /// Stops listening.
  Future<void> cancel() => _sub.cancel();
}

/// Deep links in two lines:
///
/// ```dart
/// final watcher = SukoonDeepLinks.listen(context, onLink: (link) {
///   router.go(link.route, extra: link.query);
/// });
/// ```
abstract final class SukoonDeepLinks {
  static AppLinks? _appLinks;

  static AppLinks get _plugin => _appLinks ??= AppLinks();

  /// The link that cold-started the app, when any. Guarded null.
  static Future<SukoonDeepLink?> initial() => sukoonDeviceGuard(() async {
    final Uri? uri = await _plugin.getInitialLink();
    return uri == null ? null : SukoonDeepLink(uri);
  }, null);

  /// Every incoming link: the initial one first (unless
  /// [includeInitial] is false), then live arrivals. Platform errors
  /// end the stream quietly instead of crashing it.
  static Stream<SukoonDeepLink> watch({bool includeInitial = true}) {
    late StreamController<SukoonDeepLink> controller;
    StreamSubscription<Uri>? sub;
    controller = StreamController<SukoonDeepLink>(
      onListen: () async {
        if (includeInitial) {
          final SukoonDeepLink? first = await initial();
          if (first != null && !controller.isClosed) controller.add(first);
        }
        sub = sukoonDeviceGuardSync<StreamSubscription<Uri>?>(
          () => _plugin.uriLinkStream.listen((Uri uri) {
            if (!controller.isClosed) {
              controller.add(SukoonDeepLink(uri));
            }
          }, onError: (Object _) {}),
          null,
        );
      },
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }

  /// Listens and, for each link, pops an Island announcement
  /// («رابط وارد») and calls [onLink] — your router decides the rest.
  /// Cancel the returned watcher when done.
  static SukoonDeepLinkWatcher listen(
    BuildContext context, {
    required void Function(SukoonDeepLink link) onLink,
    bool island = true,
    bool includeInitial = true,
    SukoonNotifyCenter? center,
    String Function(SukoonDeepLink link)? titleBuilder,
  }) {
    final StreamSubscription<SukoonDeepLink> sub =
        watch(includeInitial: includeInitial).listen((SukoonDeepLink link) {
          if (island && context.mounted) {
            sukoonDeviceNotify(
              context,
              id: 'sukoon-device-deeplink-${link.route}',
              title: titleBuilder?.call(link) ?? 'رابط وارد',
              body: link.route,
              icon: Icons.link_rounded,
              category: 'الروابط',
              center: center,
              duration: const Duration(seconds: 3),
            );
          }
          onLink(link);
        });
    return SukoonDeepLinkWatcher._(sub);
  }
}
