// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// الإعلانات — جسر google_mobile_ads محمي: تهيئة آمنة، وبطاقات بانر/
// أصلية تجريبية أنيقة بدون حساب AdMob، وبانر حقيقي عند الإعداد.
// Ads — a guarded google_mobile_ads bridge: safe init, elegant mock
// banner/native cards with no AdMob account, and a real banner once
// configured. Native ads additionally need a platform factory
// registration (documented in README); until then the native card is
// a clearly-labelled placeholder.

import 'package:google_mobile_ads/google_mobile_ads.dart' as ads;
import 'package:sukoon_ui/sukoon_ui.dart';

import '../common/guarded.dart';

/// إعدادات الإعلانات. بدون معرّفات وحدات يبقى كل شيء تجريبيًا.
/// Ads config. Without unit ids everything stays in mock mode.
class SukoonAdsConfig {
  const SukoonAdsConfig({
    this.mode = SukoonPlusMode.mock,
    this.bannerUnitId,
    this.nativeUnitId,
    this.nativeFactoryId,
    this.testDeviceIds = const <String>[],
  });

  final SukoonPlusMode mode;
  final String? bannerUnitId;
  final String? nativeUnitId;

  /// معرّف مصنع الإعلان الأصلي المسجّل في Android/iOS (انظر README).
  final String? nativeFactoryId;
  final List<String> testDeviceIds;

  bool get bannerConfigured =>
      mode == SukoonPlusMode.live &&
      bannerUnitId != null &&
      bannerUnitId!.isNotEmpty;

  bool get nativeConfigured =>
      mode == SukoonPlusMode.live &&
      nativeUnitId != null &&
      nativeUnitId!.isNotEmpty &&
      nativeFactoryId != null &&
      nativeFactoryId!.isNotEmpty;
}

/// تهيئة AdMob محمية: لا ترمي أبدًا، وتعيد الحالة فقط.
/// Guarded AdMob init: never throws, just reports status. Call once
/// at startup only when you actually configured ads.
abstract final class SukoonAds {
  static bool _initialized = false;

  static Future<SukoonPlusStatus> initialize(SukoonAdsConfig config) async {
    if (config.mode == SukoonPlusMode.mock) {
      return SukoonPlusStatus.mockReady;
    }
    if (!config.bannerConfigured && !config.nativeConfigured) {
      return SukoonPlusStatus.needsConfig;
    }
    if (_initialized) return SukoonPlusStatus.ready;
    try {
      if (config.testDeviceIds.isNotEmpty) {
        await ads.MobileAds.instance.updateRequestConfiguration(
          ads.RequestConfiguration(testDeviceIds: config.testDeviceIds),
        );
      }
      await ads.MobileAds.instance.initialize();
      _initialized = true;
      return SukoonPlusStatus.ready;
    } catch (_) {
      return SukoonPlusStatus.unavailable;
    }
  }
}

/// بطاقة بانر: تجريبية أنيقة افتراضيًا، وحقيقية عند الإعداد والتحميل.
/// Banner card: elegant mock by default; real once configured+loaded.
/// A failed load falls back to the mock card instead of a blank hole.
class SukoonBannerAdCard extends StatefulWidget {
  const SukoonBannerAdCard({
    super.key,
    this.config = const SukoonAdsConfig(),
    this.height = 88,
  });

  final SukoonAdsConfig config;
  final double height;

  @override
  State<SukoonBannerAdCard> createState() => _SukoonBannerAdCardState();
}

class _SukoonBannerAdCardState extends State<SukoonBannerAdCard> {
  ads.BannerAd? _banner;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (widget.config.bannerConfigured) {
      _load();
    }
  }

  Future<void> _load() async {
    final SukoonPlusStatus status = await SukoonAds.initialize(widget.config);
    if (status != SukoonPlusStatus.ready || !mounted) return;
    try {
      final ads.BannerAd banner = ads.BannerAd(
        size: ads.AdSize.banner,
        adUnitId: widget.config.bannerUnitId!,
        request: const ads.AdRequest(),
        listener: ads.BannerAdListener(
          onAdLoaded: (ads.Ad ad) {
            if (mounted) setState(() => _loaded = true);
          },
          onAdFailedToLoad: (ads.Ad ad, ads.LoadAdError error) {
            ad.dispose();
            if (mounted) {
              setState(() {
                _banner = null;
                _loaded = false;
              });
            }
          },
        ),
      );
      _banner = banner;
      await banner.load();
    } catch (_) {
      _banner = null;
    }
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loaded && _banner != null) {
      return SizedBox(
        width: _banner!.size.width.toDouble(),
        height: _banner!.size.height.toDouble(),
        child: ads.AdWidget(ad: _banner!),
      );
    }
    return _MockAdSurface(
      height: widget.height,
      titleAr: 'مساحة إعلانية',
      subtitleAr: widget.config.bannerConfigured
          ? 'جارٍ تحميل الإعلان…'
          : 'وضع تجريبي — وصّل AdMob لتظهر إعلانات حقيقية',
    );
  }
}

/// بطاقة إعلان أصلي (native): تجريبية حتى تسجّل مصنعًا في المنصة.
/// Native ad card: mock until you register a platform factory; then it
/// loads a real NativeAd with that factory id.
class SukoonNativeAdCard extends StatefulWidget {
  const SukoonNativeAdCard({
    super.key,
    this.config = const SukoonAdsConfig(),
    this.height = 132,
  });

  final SukoonAdsConfig config;
  final double height;

  @override
  State<SukoonNativeAdCard> createState() => _SukoonNativeAdCardState();
}

class _SukoonNativeAdCardState extends State<SukoonNativeAdCard> {
  ads.NativeAd? _native;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (widget.config.nativeConfigured) {
      _load();
    }
  }

  Future<void> _load() async {
    final SukoonPlusStatus status = await SukoonAds.initialize(widget.config);
    if (status != SukoonPlusStatus.ready || !mounted) return;
    try {
      final ads.NativeAd native = ads.NativeAd(
        adUnitId: widget.config.nativeUnitId!,
        factoryId: widget.config.nativeFactoryId!,
        request: const ads.AdRequest(),
        listener: ads.NativeAdListener(
          onAdLoaded: (ads.Ad ad) {
            if (mounted) setState(() => _loaded = true);
          },
          onAdFailedToLoad: (ads.Ad ad, ads.LoadAdError error) {
            ad.dispose();
            if (mounted) {
              setState(() {
                _native = null;
                _loaded = false;
              });
            }
          },
        ),
      );
      _native = native;
      await native.load();
    } catch (_) {
      _native = null;
    }
  }

  @override
  void dispose() {
    _native?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loaded && _native != null) {
      return SizedBox(
        height: widget.height,
        child: ads.AdWidget(ad: _native!),
      );
    }
    return _MockAdSurface(
      height: widget.height,
      titleAr: 'إعلان مموّل',
      subtitleAr: widget.config.nativeConfigured
          ? 'جارٍ تحميل الإعلان…'
          : 'بطاقة إعلان أصلية تجريبية بمظهر سكون',
      native: true,
    );
  }
}

class _MockAdSurface extends StatelessWidget {
  const _MockAdSurface({
    required this.height,
    required this.titleAr,
    required this.subtitleAr,
    this.native = false,
  });

  final double height;
  final String titleAr;
  final String subtitleAr;
  final bool native;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        height: height,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: SukoonRadius.petalLarge,
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: native ? 72 : 44,
              height: native ? 72 : 44,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(SukoonRadius.md),
              ),
              child: Icon(
                Icons.campaign_rounded,
                color: scheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        titleAr,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const SukoonPlusStatusChip(
                        status: SukoonPlusStatus.mockReady,
                      ),
                    ],
                  ),
                  Text(
                    subtitleAr,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
