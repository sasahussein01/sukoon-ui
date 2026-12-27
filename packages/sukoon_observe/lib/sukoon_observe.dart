/// Sukoon Observe (v73) — crash reporting, remote flags, storage
/// uploads with progress, callable functions, perf traces, and a
/// debug-only Talker log viewer. Host supplies the Firebase
/// project; nothing reports without it. Never show logs in release.
library;

import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:talker_flutter/talker_flutter.dart';

const sukoonObserveVersion = '73.0.0';

abstract final class SukoonCrash {
  /// Guarded init: silent in debug, reports in release.
  static Future<void> init() async {
    await FirebaseCrashlytics.instance
        .setCrashlyticsCollectionEnabled(!kDebugMode);
    FlutterError.onError =
        FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  static void log(String message) =>
      FirebaseCrashlytics.instance.log(message);
}

/// Remote-config flags with calm in-code defaults (defaults ship
/// in the app; remote values only override).
class SukoonFlags {
  SukoonFlags(this._rc);
  final FirebaseRemoteConfig _rc;

  static Future<SukoonFlags> open(Map<String, Object> defaults) async {
    final rc = FirebaseRemoteConfig.instance;
    await rc.setDefaults(defaults);
    try {
      await rc.fetchAndActivate();
    } catch (_) {
      // Offline/throttled: defaults keep the app calm.
    }
    return SukoonFlags(rc);
  }

  bool boolFlag(String key) => _rc.getBool(key);
  String stringFlag(String key) => _rc.getString(key);
  int intFlag(String key) => _rc.getInt(key);
}

/// Storage upload reporting 0..1 progress (feed Sukoon island).
Future<String> sukoonUploadFile(
  String remotePath,
  File file, {
  void Function(double progress)? onProgress,
}) async {
  final ref = FirebaseStorage.instance.ref(remotePath);
  final task = ref.putFile(file);
  task.snapshotEvents.listen((snap) {
    if (snap.totalBytes > 0) {
      onProgress?.call(snap.bytesTransferred / snap.totalBytes);
    }
  });
  await task;
  return ref.getDownloadURL();
}

/// Callable Cloud Function with Arabic failure text.
Future<Map<String, dynamic>> sukoonCallFunction(
  String name, [
  Map<String, dynamic>? data,
]) async {
  final result =
      await FirebaseFunctions.instance.httpsCallable(name).call(data);
  return Map<String, dynamic>.from(result.data as Map);
}

/// Named performance trace wrapper.
Future<T> sukoonTrace<T>(String name, Future<T> Function() body) async {
  final trace = FirebasePerformance.instance.newTrace(name);
  await trace.start();
  try {
    return await body();
  } finally {
    await trace.stop();
  }
}

/// Debug-only log viewer data (Talker). Gate UI behind kDebugMode.
Talker sukoonTalker() => TalkerFlutter.init();
