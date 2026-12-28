// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// SukoonConnectivity — online/offline awareness with the Sukoon
// Island: going offline raises a persistent pill (or banner when no
// Island host exists), reconnecting dismisses it with a calm
// «عاد الاتصال».

import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import 'device_common.dart';

/// Kind of connection, Arabic-labelled.
enum SukoonConnectionKind {
  wifi('واي فاي'),
  mobile('بيانات الجوال'),
  ethernet('شبكة سلكية'),
  vpn('شبكة خاصة VPN'),
  satellite('اتصال فضائي'),
  bluetooth('بلوتوث'),
  other('اتصال آخر'),
  offline('غير متصل'),
  unknown('غير معروف');

  const SukoonConnectionKind(this.arabicLabel);

  /// Arabic display name.
  final String arabicLabel;

  /// Whether this kind counts as "online" for app purposes.
  /// Bluetooth alone (tethering aside) and satellite are treated
  /// carefully: satellite is online-but-constrained, bluetooth is not
  /// an internet path by itself.
  bool get isOnline => switch (this) {
    SukoonConnectionKind.wifi ||
    SukoonConnectionKind.mobile ||
    SukoonConnectionKind.ethernet ||
    SukoonConnectionKind.vpn ||
    SukoonConnectionKind.satellite ||
    SukoonConnectionKind.other => true,
    SukoonConnectionKind.bluetooth ||
    SukoonConnectionKind.offline ||
    SukoonConnectionKind.unknown => false,
  };

  /// Material icon for the kind.
  IconData get icon => switch (this) {
    SukoonConnectionKind.wifi => Icons.wifi_rounded,
    SukoonConnectionKind.mobile => Icons.signal_cellular_alt_rounded,
    SukoonConnectionKind.ethernet => Icons.lan_rounded,
    SukoonConnectionKind.vpn => Icons.vpn_lock_rounded,
    SukoonConnectionKind.satellite => Icons.satellite_alt_rounded,
    SukoonConnectionKind.bluetooth => Icons.bluetooth_rounded,
    SukoonConnectionKind.other => Icons.public_rounded,
    SukoonConnectionKind.offline => Icons.wifi_off_rounded,
    SukoonConnectionKind.unknown => Icons.signal_wifi_statusbar_null_rounded,
  };
}

/// A connectivity reading: every active kind plus the derived
/// online/offline verdict Sukoon reacts to.
class SukoonConnectivityState {
  const SukoonConnectivityState(this.kinds);

  /// Builds a state from connectivity_plus results. Pure.
  factory SukoonConnectivityState.fromResults(
    List<ConnectivityResult> results,
  ) {
    if (results.isEmpty) {
      return const SukoonConnectivityState(<SukoonConnectionKind>{
        SukoonConnectionKind.unknown,
      });
    }
    final Set<SukoonConnectionKind> kinds = results
        .map(SukoonConnectivity.mapResult)
        .toSet();
    // `none` alongside a real transport is noise from some platforms.
    if (kinds.length > 1) kinds.remove(SukoonConnectionKind.offline);
    return SukoonConnectivityState(kinds);
  }

  /// The "we could not ask the platform" state. Treated as online so
  /// the app never blocks itself on desktop/tests.
  static const SukoonConnectivityState unknown = SukoonConnectivityState(
    <SukoonConnectionKind>{SukoonConnectionKind.unknown},
  );

  /// All active connection kinds.
  final Set<SukoonConnectionKind> kinds;

  /// True when any active kind is a real internet path, or when the
  /// state is unknown (fail open — never punish the user for a
  /// platform that cannot report connectivity).
  bool get isOnline =>
      kinds.contains(SukoonConnectionKind.unknown) ||
      kinds.any((SukoonConnectionKind k) => k.isOnline);

  /// True only for a positively-reported offline state.
  bool get isOffline => !isOnline;

  /// Constrained link (satellite) — sync should defer big payloads.
  bool get isConstrained => kinds.contains(SukoonConnectionKind.satellite);

  /// Metered-ish link (mobile / satellite) — be frugal.
  bool get isMetered =>
      kinds.contains(SukoonConnectionKind.mobile) || isConstrained;

  /// The kind to show the user, best first.
  SukoonConnectionKind get primary {
    const List<SukoonConnectionKind> order = <SukoonConnectionKind>[
      SukoonConnectionKind.wifi,
      SukoonConnectionKind.ethernet,
      SukoonConnectionKind.mobile,
      SukoonConnectionKind.vpn,
      SukoonConnectionKind.satellite,
      SukoonConnectionKind.other,
      SukoonConnectionKind.bluetooth,
      SukoonConnectionKind.offline,
      SukoonConnectionKind.unknown,
    ];
    for (final SukoonConnectionKind kind in order) {
      if (kinds.contains(kind)) return kind;
    }
    return SukoonConnectionKind.unknown;
  }

  /// «متصل — واي فاي» / «غير متصل بالإنترنت».
  String get arabicLabel =>
      isOffline ? 'غير متصل بالإنترنت' : 'متصل — ${primary.arabicLabel}';

  @override
  bool operator ==(Object other) =>
      other is SukoonConnectivityState &&
      other.kinds.length == kinds.length &&
      other.kinds.containsAll(kinds);

  @override
  int get hashCode => Object.hashAllUnordered(kinds);

  @override
  String toString() => 'SukoonConnectivityState($kinds)';
}

/// Handle returned by [SukoonConnectivity.watchIsland]; call [cancel]
/// when the owning screen/app goes away.
class SukoonConnectivityWatcher {
  SukoonConnectivityWatcher._(this._sub, this._dismissOffline);

  final StreamSubscription<SukoonConnectivityState> _sub;
  final void Function() _dismissOffline;

  /// Stops watching and dismisses any offline pill it raised.
  Future<void> cancel() async {
    _dismissOffline();
    await _sub.cancel();
  }
}

/// Connectivity in two lines:
///
/// ```dart
/// final watcher = SukoonConnectivity.watchIsland(context);
/// SukoonConnectivity.watch().listen((s) => print(s.arabicLabel));
/// ```
abstract final class SukoonConnectivity {
  static Connectivity? _connectivity;

  static Connectivity get _plugin => _connectivity ??= Connectivity();

  /// Maps one connectivity_plus result. Pure.
  static SukoonConnectionKind mapResult(ConnectivityResult result) =>
      switch (result) {
        ConnectivityResult.wifi => SukoonConnectionKind.wifi,
        ConnectivityResult.mobile => SukoonConnectionKind.mobile,
        ConnectivityResult.ethernet => SukoonConnectionKind.ethernet,
        ConnectivityResult.vpn => SukoonConnectionKind.vpn,
        ConnectivityResult.satellite => SukoonConnectionKind.satellite,
        ConnectivityResult.bluetooth => SukoonConnectionKind.bluetooth,
        ConnectivityResult.other => SukoonConnectionKind.other,
        ConnectivityResult.none => SukoonConnectionKind.offline,
      };

  /// One guarded reading. Never throws; unknown platforms fail open.
  static Future<SukoonConnectivityState> current() => sukoonDeviceGuard(
    () async =>
        SukoonConnectivityState.fromResults(await _plugin.checkConnectivity()),
    SukoonConnectivityState.unknown,
  );

  /// Live states: emits the current state first, then every change
  /// (duplicates suppressed). Platform errors become [unknown].
  static Stream<SukoonConnectivityState> watch() {
    late StreamController<SukoonConnectivityState> controller;
    StreamSubscription<List<ConnectivityResult>>? sub;
    SukoonConnectivityState? last;

    void emit(SukoonConnectivityState state) {
      if (controller.isClosed || state == last) return;
      last = state;
      controller.add(state);
    }

    controller = StreamController<SukoonConnectivityState>(
      onListen: () {
        unawaited(current().then(emit));
        sub =
            sukoonDeviceGuardSync<
              StreamSubscription<List<ConnectivityResult>>?
            >(
              () => _plugin.onConnectivityChanged.listen(
                (List<ConnectivityResult> results) =>
                    emit(SukoonConnectivityState.fromResults(results)),
                onError: (Object _) => emit(SukoonConnectivityState.unknown),
              ),
              null,
            );
      },
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }

  /// Watches connectivity and drives the Sukoon Island automatically:
  ///
  /// * offline → a persistent Island pill «غير متصل بالإنترنت»
  ///   (floating banner when no Island host is an ancestor),
  /// * back online → the pill is dismissed and a brief
  ///   «عاد الاتصال» confirmation shows.
  ///
  /// [onChanged] fires for every state (including the first).
  /// Nothing shows for the initial online state. Safe on desktop:
  /// unknown connectivity never raises the offline pill.
  static SukoonConnectivityWatcher watchIsland(
    BuildContext context, {
    void Function(SukoonConnectivityState state)? onChanged,
    SukoonNotifyCenter? center,
    String offlineTitle = 'غير متصل بالإنترنت',
    String offlineBody = 'سنواصل المحاولة تلقائيًا عند عودة الاتصال',
    String onlineTitle = 'عاد الاتصال',
  }) {
    // Dismiss callback, not the Island handle itself: sukoon_ui hides
    // that handle type from its export (the v18 data class reuses the
    // name SukoonLiveActivity), so it cannot be named here.
    void Function()? dismissOfflineActivity;
    bool? wasOnline;

    void dismissOffline() {
      dismissOfflineActivity?.call();
      dismissOfflineActivity = null;
    }

    final StreamSubscription<SukoonConnectivityState> sub = watch().listen((
      SukoonConnectivityState state,
    ) {
      onChanged?.call(state);
      final bool online = state.isOnline;
      final bool? previous = wasOnline;
      wasOnline = online;
      if (!context.mounted) return;
      if (!online && previous != false) {
        if (sukoonDeviceHasIslandHost(context)) {
          dismissOfflineActivity = sukoonDeviceGuardSync<void Function()?>(
            () => SukoonIsland.liveActivity(
              context,
              SukoonIslandContent(
                id: 'sukoon-device-offline',
                priority: SukoonIslandPriority.high,
                compact: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.wifi_off_rounded,
                      size: 19,
                      color: Color(0xFFF2B8B5),
                    ),
                    const SizedBox(width: SukoonSpacing.xs),
                    Flexible(
                      child: Text(
                        offlineTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          fontFamily: SukoonType.arabicFamily,
                          fontFamilyFallback: <String>[SukoonType.latinFamily],
                        ),
                      ),
                    ),
                  ],
                ),
                expanded: Padding(
                  padding: const EdgeInsets.all(SukoonSpacing.md),
                  child: Text(
                    offlineBody,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontFamily: SukoonType.arabicFamily,
                      fontFamilyFallback: <String>[SukoonType.latinFamily],
                    ),
                  ),
                ),
                expandedHeight: 96,
              ),
            ).dismiss,
            null,
          );
        } else {
          sukoonDeviceNotify(
            context,
            id: 'sukoon-device-offline',
            title: offlineTitle,
            body: offlineBody,
            icon: Icons.wifi_off_rounded,
            category: 'الاتصال',
            priority: SukoonNotifyPriority.high,
            center: center,
            duration: const Duration(seconds: 8),
          );
        }
      } else if (online && previous == false) {
        dismissOffline();
        sukoonDeviceNotify(
          context,
          id: 'sukoon-device-online',
          title: onlineTitle,
          body: state.arabicLabel,
          icon: state.primary.icon,
          category: 'الاتصال',
          center: center,
          duration: const Duration(seconds: 3),
        );
      }
    });

    return SukoonConnectivityWatcher._(sub, dismissOffline);
  }
}

/// Wraps [child] with a slim offline bar that slides in only while
/// positively offline — a quiet, persistent alternative/complement to
/// the Island pill. RTL-aware.
class SukoonConnectivityBanner extends StatelessWidget {
  const SukoonConnectivityBanner({
    super.key,
    required this.child,
    this.offlineLabel = 'غير متصل بالإنترنت — بعض الميزات قد لا تعمل',
  });

  /// The screen content.
  final Widget child;

  /// Bar text while offline.
  final String offlineLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return StreamBuilder<SukoonConnectivityState>(
      stream: SukoonConnectivity.watch(),
      builder:
          (
            BuildContext context,
            AsyncSnapshot<SukoonConnectivityState> snapshot,
          ) {
            final bool offline = snapshot.data?.isOffline ?? false;
            return Column(
              children: <Widget>[
                AnimatedSize(
                  duration: SukoonMotion.travel,
                  curve: SukoonMotion.travelCurve,
                  child: offline
                      ? Container(
                          width: double.infinity,
                          color: theme.colorScheme.errorContainer,
                          padding: const EdgeInsets.symmetric(
                            horizontal: SukoonSpacing.md,
                            vertical: SukoonSpacing.xs,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Icon(
                                Icons.wifi_off_rounded,
                                size: 16,
                                color: theme.colorScheme.onErrorContainer,
                              ),
                              const SizedBox(width: SukoonSpacing.xs),
                              Flexible(
                                child: Text(
                                  offlineLabel,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.onErrorContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
                Expanded(child: child),
              ],
            );
          },
    );
  }
}
