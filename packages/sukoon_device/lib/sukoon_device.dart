// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Device — the optional device adapter for Sukoon UI v10.
///
/// One import wires the phone into Sukoon: battery-driven adaptive
/// effects, an offline Island, sensor parallax, shake-to-hide
/// privacy, named rich haptics, biometrics, calm permission sheets,
/// location, sharing, deep links, right-moment review prompts,
/// background sync and system notifications that mirror into the
/// Sukoon notification center.
///
/// ```dart
/// import 'package:sukoon_device/sukoon_device.dart';
///
/// SukoonConnectivity.watchIsland(context);
/// final ok = await SukoonBiometric.prompt(context);
/// await SukoonShare.text(context, 'جرّب سكون!');
/// ```
///
/// Contract: every API is guarded — unsupported platforms (desktop,
/// tests, missing permissions) degrade to a calm no-op / "unavailable"
/// result instead of crashing. Labels are Arabic by default and all
/// widgets are RTL-aware.
library;

export 'src/background_sync.dart';
export 'src/battery.dart';
export 'src/biometric.dart';
export 'src/connectivity.dart';
export 'src/deep_links.dart';
export 'src/device_common.dart'
    show
        SukoonDeviceSheet,
        sukoonArabicDigits,
        sukoonDeviceGuard,
        sukoonDeviceGuardSync,
        sukoonDeviceHasIslandHost,
        sukoonDeviceNotify,
        sukoonDeviceShowSheet;
export 'src/haptics.dart';
export 'src/location.dart';
export 'src/permissions.dart';
export 'src/review.dart';
export 'src/sensors.dart';
export 'src/share.dart';
export 'src/system_notifications.dart';

// Convenience re-exports: the plugin value types that appear in the
// public signatures above, so one import is enough.
export 'package:battery_plus/battery_plus.dart' show BatteryState;
export 'package:connectivity_plus/connectivity_plus.dart'
    show ConnectivityResult;
export 'package:geolocator/geolocator.dart'
    show LocationAccuracy, LocationPermission, Position;
export 'package:local_auth/local_auth.dart' show BiometricType;
export 'package:permission_handler/permission_handler.dart'
    show Permission, PermissionStatus, PermissionStatusGetters;
export 'package:share_plus/share_plus.dart'
    show ShareResult, ShareResultStatus, XFile;
export 'src/media_session.dart';
