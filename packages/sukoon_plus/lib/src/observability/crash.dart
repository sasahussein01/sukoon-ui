// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// تقارير الأعطال — جسر Sentry محمي: بدون DSN لا يحدث شيء (سجل محلي
// فقط لفتات الخبز)، ومع DSN تُرسل الأعطال وفتات الخبز فعليًا.
// Crash reporting — a guarded Sentry bridge: without a DSN it is a
// local breadcrumb log only; with a DSN it really reports.

import 'dart:async';

import 'package:sentry_flutter/sentry_flutter.dart' as sentry;

import '../common/guarded.dart';

/// فتات خبز محلي (يُحتفظ به حتى بدون Sentry لعرضه في التصحيح).
class SukoonBreadcrumb {
  SukoonBreadcrumb({
    required this.messageAr,
    this.category = 'sukoon',
    DateTime? at,
  }) : at = at ?? DateTime.now();

  final String messageAr;
  final String category;
  final DateTime at;
}

/// إعدادات تقارير الأعطال.
class SukoonCrashConfig {
  const SukoonCrashConfig({
    this.mode = SukoonPlusMode.mock,
    this.dsn,
    this.environment = 'production',
    this.tracesSampleRate = 0.2,
    this.release,
  });

  final SukoonPlusMode mode;

  /// DSN مشروعك في Sentry؛ بدونه يبقى كل شيء محليًا.
  final String? dsn;
  final String environment;
  final double tracesSampleRate;
  final String? release;

  bool get isConfigured =>
      mode == SukoonPlusMode.live && dsn != null && dsn!.isNotEmpty;
}

/// جسر أعطال محمي مع سجل فتات خبز محلي دائمًا.
/// Guarded crash bridge with an always-on local breadcrumb log.
class SukoonCrash {
  SukoonCrash({this.config = const SukoonCrashConfig()});

  final SukoonCrashConfig config;
  final List<SukoonBreadcrumb> _breadcrumbs = <SukoonBreadcrumb>[];
  bool _initialized = false;

  List<SukoonBreadcrumb> get breadcrumbs =>
      List<SukoonBreadcrumb>.unmodifiable(_breadcrumbs);

  SukoonPlusStatus get status => config.mode == SukoonPlusMode.mock
      ? SukoonPlusStatus.mockReady
      : config.isConfigured
      ? SukoonPlusStatus.ready
      : SukoonPlusStatus.needsConfig;

  /// تهيئة Sentry حول تشغيل التطبيق. بدون DSN يشغّل التطبيق مباشرة.
  /// Initializes Sentry around your app runner; without a DSN it just
  /// runs the app. Safe to call exactly once from main().
  Future<void> init(FutureOr<void> Function() appRunner) async {
    if (!config.isConfigured) {
      await appRunner();
      return;
    }
    try {
      await sentry.SentryFlutter.init((sentry.SentryFlutterOptions options) {
        options.dsn = config.dsn;
        options.environment = config.environment;
        options.tracesSampleRate = config.tracesSampleRate;
        if (config.release != null) options.release = config.release;
      }, appRunner: appRunner);
      _initialized = true;
    } catch (_) {
      // فشل Sentry لا يمنع تشغيل التطبيق أبدًا.
      await appRunner();
    }
  }

  /// إضافة فتات خبز (محلي دائمًا + Sentry إن كان مهيّأ).
  Future<void> breadcrumb(
    String messageAr, {
    String category = 'sukoon',
  }) async {
    _breadcrumbs.add(
      SukoonBreadcrumb(messageAr: messageAr, category: category),
    );
    if (_breadcrumbs.length > 100) {
      _breadcrumbs.removeRange(0, _breadcrumbs.length - 100);
    }
    if (!_initialized) return;
    try {
      await sentry.Sentry.addBreadcrumb(
        sentry.Breadcrumb(message: messageAr, category: category),
      );
    } catch (_) {}
  }

  /// الإبلاغ عن استثناء يدويًا (محمي؛ صامت بدون تهيئة).
  Future<void> captureException(
    Object error, {
    StackTrace? stackTrace,
    String? hintAr,
  }) async {
    await breadcrumb(hintAr ?? 'استثناء: $error', category: 'error');
    if (!_initialized) return;
    try {
      await sentry.Sentry.captureException(error, stackTrace: stackTrace);
    } catch (_) {}
  }

  /// الإبلاغ عن رسالة (محمي).
  Future<void> captureMessage(String messageAr) async {
    await breadcrumb(messageAr, category: 'message');
    if (!_initialized) return;
    try {
      await sentry.Sentry.captureMessage(messageAr);
    } catch (_) {}
  }
}
