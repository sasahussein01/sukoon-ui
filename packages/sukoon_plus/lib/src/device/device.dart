// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// الجهاز — معلومات الجهاز/التطبيق/الواي فاي، ترميز جغرافي، وفتح
// الروابط، كلها محمية وتعيد نماذج عربية جاهزة للعرض.
// Device — device/app/Wi-Fi info, geocoding and link opening, all
// guarded and returning Arabic-ready models.

import 'package:device_info_plus/device_info_plus.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:network_info_plus/network_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sukoon_ui/sukoon_ui.dart';
import 'package:url_launcher/url_launcher.dart' as launcher;

import '../common/guarded.dart';

/// لقطة معلومات الجهاز والتطبيق والشبكة (كل حقل قد يكون «غير متاح»).
class SukoonDeviceSnapshot {
  const SukoonDeviceSnapshot({
    this.deviceNameAr = 'جهاز تجريبي',
    this.model = 'Sukoon Demo',
    this.osLabel = 'Android 14 (تجريبي)',
    this.isPhysicalDevice = true,
    this.appName = 'Sukoon',
    this.appVersion = '12.0.0',
    this.buildNumber = '1',
    this.packageName = 'com.sukoon.demo',
    this.wifiName,
    this.wifiIp,
    this.isMock = true,
  });

  final String deviceNameAr;
  final String model;
  final String osLabel;
  final bool isPhysicalDevice;
  final String appName;
  final String appVersion;
  final String buildNumber;
  final String packageName;
  final String? wifiName;
  final String? wifiIp;
  final bool isMock;

  static const SukoonDeviceSnapshot mock = SukoonDeviceSnapshot(
    wifiName: 'Sukoon-Home',
    wifiIp: '192.168.1.42',
  );
}

/// استخراج اسم/موديل/نظام من خريطة device_info الخام بنقاء.
/// Pure extraction from a raw device_info map (unit-testable).
({String name, String model, String os, bool physical}) sukoonParseDeviceMap(
  Map<String, dynamic> data,
) {
  String pick(List<String> keys, String fallback) {
    for (final String key in keys) {
      final Object? value = data[key];
      if (value != null && value.toString().isNotEmpty) {
        return value.toString();
      }
    }
    return fallback;
  }

  final Object? version = data['version'];
  final String os = version is Map
      ? 'Android ${version['release'] ?? ''} (SDK ${version['sdkInt'] ?? ''})'
            .trim()
      : pick(<String>['systemName', 'prettyName', 'osRelease'], 'غير معروف') +
            (data['systemVersion'] != null ? ' ${data['systemVersion']}' : '');
  return (
    name: pick(<String>['name', 'brand', 'computerName'], 'جهازي'),
    model: pick(<String>['model', 'machine', 'product'], 'غير معروف'),
    os: os,
    physical: data['isPhysicalDevice'] != false,
  );
}

/// قارئ معلومات الجهاز المحمي.
/// Guarded device-info reader. In mock mode (default) returns the demo
/// snapshot; in live mode each source is read independently so one
/// failure never blanks the rest.
class SukoonDeviceInfo {
  SukoonDeviceInfo({this.mode = SukoonPlusMode.mock});

  final SukoonPlusMode mode;

  Future<SukoonDeviceSnapshot> snapshot() async {
    if (mode == SukoonPlusMode.mock) return SukoonDeviceSnapshot.mock;
    String name = 'جهازي';
    String model = 'غير معروف';
    String os = 'غير معروف';
    bool physical = true;
    try {
      final BaseDeviceInfo info = await DeviceInfoPlugin().deviceInfo;
      final parsed = sukoonParseDeviceMap(info.data);
      name = parsed.name;
      model = parsed.model;
      os = parsed.os;
      physical = parsed.physical;
    } catch (_) {}
    String appName = 'Sukoon';
    String version = '—';
    String build = '—';
    String packageName = '—';
    try {
      final PackageInfo pkg = await PackageInfo.fromPlatform();
      appName = pkg.appName;
      version = pkg.version;
      build = pkg.buildNumber;
      packageName = pkg.packageName;
    } catch (_) {}
    String? wifiName;
    String? wifiIp;
    try {
      final NetworkInfo network = NetworkInfo();
      wifiName = await network.getWifiName();
      wifiIp = await network.getWifiIP();
    } catch (_) {}
    return SukoonDeviceSnapshot(
      deviceNameAr: name,
      model: model,
      osLabel: os,
      isPhysicalDevice: physical,
      appName: appName,
      appVersion: version,
      buildNumber: build,
      packageName: packageName,
      wifiName: wifiName,
      wifiIp: wifiIp,
      isMock: false,
    );
  }
}

/// بطاقة معلومات الجهاز والتطبيق والواي فاي.
/// Device/app/Wi-Fi info card.
class SukoonDeviceInfoCard extends StatefulWidget {
  const SukoonDeviceInfoCard({super.key, this.info, this.snapshot});

  final SukoonDeviceInfo? info;

  /// لقطة جاهزة (للعرض/الاختبار) تتجاوز القراءة.
  final SukoonDeviceSnapshot? snapshot;

  @override
  State<SukoonDeviceInfoCard> createState() => _SukoonDeviceInfoCardState();
}

class _SukoonDeviceInfoCardState extends State<SukoonDeviceInfoCard> {
  SukoonDeviceSnapshot? _snapshot;

  @override
  void initState() {
    super.initState();
    _snapshot = widget.snapshot;
    if (_snapshot == null) {
      (widget.info ?? SukoonDeviceInfo()).snapshot().then((
        SukoonDeviceSnapshot value,
      ) {
        if (mounted) setState(() => _snapshot = value);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final SukoonDeviceSnapshot? s = _snapshot;
    return SukoonPlusCard(
      titleAr: 'الجهاز والتطبيق',
      subtitleAr: 'معلومات سريعة عن بيئة التشغيل',
      icon: Icons.phone_android_rounded,
      status: s == null
          ? SukoonPlusStatus.mockReady
          : s.isMock
          ? SukoonPlusStatus.mockReady
          : SukoonPlusStatus.ready,
      child: s == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: <Widget>[
                SukoonPlusInfoRow(
                  labelAr: 'الجهاز',
                  value: '${s.deviceNameAr} · ${s.model}',
                  icon: Icons.smartphone_rounded,
                ),
                SukoonPlusInfoRow(
                  labelAr: 'النظام',
                  value: s.osLabel,
                  icon: Icons.settings_system_daydream_rounded,
                ),
                SukoonPlusInfoRow(
                  labelAr: 'التطبيق',
                  value:
                      '${s.appName} ${sukoonPlusArabicDigits(s.appVersion)} '
                      '(${sukoonPlusArabicDigits(s.buildNumber)})',
                  icon: Icons.apps_rounded,
                ),
                SukoonPlusInfoRow(
                  labelAr: 'شبكة الواي فاي',
                  value: s.wifiName ?? 'غير متصلة/غير متاحة',
                  icon: Icons.wifi_rounded,
                ),
                if (s.wifiIp != null)
                  SukoonPlusInfoRow(
                    labelAr: 'عنوان IP',
                    value: s.wifiIp!,
                    icon: Icons.router_rounded,
                  ),
              ],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// Geocoding
// ---------------------------------------------------------------------------

/// نتيجة ترميز جغرافي مبسّطة.
class SukoonPlace {
  const SukoonPlace({
    required this.labelAr,
    required this.latitude,
    required this.longitude,
    this.isMock = false,
  });

  final String labelAr;
  final double latitude;
  final double longitude;
  final bool isMock;
}

/// مساعد ترميز جغرافي محمي (عنوان ⇄ إحداثيات) مع تجريبي القاهرة.
/// Guarded geocoding helper with a Cairo mock.
class SukoonGeocoder {
  SukoonGeocoder({this.mode = SukoonPlusMode.mock, this.locale = 'ar_EG'});

  final SukoonPlusMode mode;
  final String locale;

  static const SukoonPlace mockCairo = SukoonPlace(
    labelAr: 'ميدان التحرير، القاهرة (تجريبي)',
    latitude: 30.0444,
    longitude: 31.2357,
    isMock: true,
  );

  Future<SukoonPlusResult<SukoonPlace>> fromAddress(String address) async {
    if (mode == SukoonPlusMode.mock || address.trim().isEmpty) {
      return const SukoonPlusResult<SukoonPlace>.ok(
        mockCairo,
        status: SukoonPlusStatus.mockReady,
      );
    }
    return sukoonPlusGuard<SukoonPlace>(() async {
      final geo.Geocoding geocoding = geo.Geocoding(
        locale: Locale(locale.split('_').first, locale.split('_').last),
      );
      final List<geo.Location> locations = await geocoding.locationFromAddress(
        address,
      );
      if (locations.isEmpty) {
        throw StateError('no location');
      }
      final geo.Location first = locations.first;
      return SukoonPlace(
        labelAr: address,
        latitude: first.latitude,
        longitude: first.longitude,
      );
    }, errorAr: 'تعذّر تحديد موقع هذا العنوان');
  }

  Future<SukoonPlusResult<SukoonPlace>> fromCoordinates(
    double latitude,
    double longitude,
  ) async {
    if (mode == SukoonPlusMode.mock) {
      return const SukoonPlusResult<SukoonPlace>.ok(
        mockCairo,
        status: SukoonPlusStatus.mockReady,
      );
    }
    return sukoonPlusGuard<SukoonPlace>(() async {
      final geo.Geocoding geocoding = geo.Geocoding(
        locale: Locale(locale.split('_').first, locale.split('_').last),
      );
      final List<geo.Placemark> marks = await geocoding
          .placemarkFromCoordinates(latitude, longitude);
      final geo.Placemark? mark = marks.firstOrNull;
      final String label = <String?>[
        mark?.street,
        mark?.locality,
        mark?.administrativeArea,
        mark?.country,
      ].whereType<String>().where((String s) => s.isNotEmpty).join('، ');
      return SukoonPlace(
        labelAr: label.isEmpty ? 'موقع غير مسمّى' : label,
        latitude: latitude,
        longitude: longitude,
      );
    }, errorAr: 'تعذّر تسمية هذا الموقع');
  }
}

// ---------------------------------------------------------------------------
// URL launcher
// ---------------------------------------------------------------------------

/// نوع الرابط الخارجي.
enum SukoonLinkKind { web, phone, email, sms, maps, other }

/// تصنيف رابط بنقاء (قابل للاختبار).
SukoonLinkKind sukoonClassifyLink(String url) {
  final String lower = url.trim().toLowerCase();
  if (lower.startsWith('tel:')) return SukoonLinkKind.phone;
  if (lower.startsWith('mailto:')) return SukoonLinkKind.email;
  if (lower.startsWith('sms:')) return SukoonLinkKind.sms;
  if (lower.startsWith('geo:') ||
      lower.contains('maps.google') ||
      lower.contains('maps.apple')) {
    return SukoonLinkKind.maps;
  }
  if (lower.startsWith('http://') || lower.startsWith('https://')) {
    return SukoonLinkKind.web;
  }
  return SukoonLinkKind.other;
}

/// فتح روابط خارجية بأمان (هاتف/بريد/ويب/خرائط) بدون انهيار.
/// Safe external-link opening; returns false instead of throwing.
abstract final class SukoonLinks {
  static Future<bool> open(String url, {bool inAppBrowserView = false}) async {
    try {
      final Uri? uri = Uri.tryParse(url.trim());
      if (uri == null || !uri.hasScheme) return false;
      if (!await launcher.canLaunchUrl(uri)) return false;
      return await launcher.launchUrl(
        uri,
        mode: inAppBrowserView
            ? launcher.LaunchMode.inAppBrowserView
            : launcher.LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }

  static Future<bool> call(String phone) =>
      open('tel:${phone.replaceAll(RegExp(r'[^+0-9]'), '')}');

  static Future<bool> email(String address, {String? subjectAr}) => open(
    Uri(
      scheme: 'mailto',
      path: address,
      queryParameters: subjectAr == null
          ? null
          : <String, String>{'subject': subjectAr},
    ).toString(),
  );

  static Future<bool> whatsapp(String phone, {String? messageAr}) {
    final String digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final Uri uri = Uri.https('wa.me', '/$digits', <String, String>{
      'text': ?messageAr,
    });
    return open(uri.toString());
  }
}
