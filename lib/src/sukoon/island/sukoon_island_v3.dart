// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Island v3: a third wave of presets (cast picker, hotspot,
// VPN, share-receive prompt, car now-playing, workout rings), a mini
// widget-controls row, and a standby clock — all in Sukoon's own
// stone-glass identity. No platform assets, names or trademarks.
//
// Approach: unlike the v2 *split* island (which needed its own
// overlay because the v1 host has a single tap target), every v3
// preset fits the existing [SukoonIslandContent] shape — the compact
// pill carries icon + label, and the expanded card hosts fully custom
// content including tappable rows and buttons (inner gesture
// detectors win the tap arena over the host's expand/collapse tap).
// So v3 is pure content builders + show helpers on the v1 queue/host,
// exactly like the v2 presets; live presets return the v1
// [SukoonLiveActivity] handle and update in place via
// `handle.update(SukoonIslandV3.xxxContent(...))`. No new overlay,
// no host changes.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../../icons.dart';
import '../../progress_indicator.dart';
import '../../theme.dart';
import '../charts/sukoon_charts.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';
import 'sukoon_island.dart';

// Island palette (deep stone glass) — shared with the v1/v2 presets.
const Color _mint = Color(0xFF7FD1B9);
const Color _gold = Color(0xFFE4B96E);
const Color _rose = Color(0xFFF2B8B5);
const Color _stone = Color(0xF20C1712);

TextStyle _islandText({
  double size = 14,
  FontWeight weight = FontWeight.w600,
  Color color = Colors.white,
}) {
  return TextStyle(
    color: color,
    fontSize: size,
    fontWeight: weight,
    fontFamily: SukoonType.arabicFamily,
    fontFamilyFallback: const <String>[SukoonType.latinFamily],
    decoration: TextDecoration.none,
  );
}

TextStyle get _title => _islandText(size: 17, weight: FontWeight.w700);

TextStyle get _sub =>
    _islandText(size: 13.5, color: Colors.white.withValues(alpha: 0.72));

Widget _compactRow(
  IconData icon,
  String text,
  Color color, {
  Widget? trailing,
}) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Icon(icon, size: 19, color: color),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _islandText(),
        ),
      ),
      if (trailing != null) ...<Widget>[const SizedBox(width: 8), trailing],
    ],
  );
}

Widget _iconTile(IconData icon, Color color, {double size = 52}) {
  return Container(
    width: size,
    height: size,
    decoration: ShapeDecoration(
      color: color.withValues(alpha: 0.18),
      shape: const SukoonPetalBorder(radius: 20, seedRadius: 9),
    ),
    child: Icon(icon, color: color, size: size * 0.52),
  );
}

Widget _pillButton({
  required String label,
  required IconData icon,
  required Color background,
  required Color foreground,
  required VoidCallback onTap,
}) {
  return Semantics(
    container: true,
    explicitChildNodes: true,
    button: true,
    label: label,
    child: GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(SukoonRadius.pill),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 19, color: foreground),
            const SizedBox(width: 6),
            Flexible(
              child: ExcludeSemantics(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _islandText(
                    color: foreground,
                    weight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Widget row + standby clock (standalone, usable in island / lock screen)
// ---------------------------------------------------------------------------

/// One mini control in a [SukoonIslandWidgetRow].
class SukoonIslandWidgetItem {
  const SukoonIslandWidgetItem({
    required this.icon,
    required this.label,
    this.onTap,
    this.active = false,
    this.badge,
  });

  /// Control glyph.
  final IconData icon;

  /// Control label (also its semantic label).
  final String label;

  /// Tap handler.
  final VoidCallback? onTap;

  /// Active controls glow seed-gold.
  final bool active;

  /// Optional badge text, e.g. `3`.
  final String? badge;
}

/// A row of mini widget controls — flashlight, camera, timer, notes —
/// sized for the island's expanded card or a lock-screen widget stack.
///
/// ```dart
/// SukoonIslandWidgetRow(items: [
///   SukoonIslandWidgetItem(
///     icon: Icons.flashlight_on_rounded, label: 'المصباح', active: true),
///   SukoonIslandWidgetItem(
///     icon: Icons.photo_camera_rounded, label: 'الكاميرا'),
/// ])
/// ```
class SukoonIslandWidgetRow extends StatelessWidget {
  const SukoonIslandWidgetRow({
    super.key,
    required this.items,
    this.dark = true,
  });

  /// Controls, laid out in reading order.
  final List<SukoonIslandWidgetItem> items;

  /// Dark stone-glass styling (island / lock screen) vs. theme surface.
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < items.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 10),
          Expanded(child: _control(context, items[i])),
        ],
      ],
    );
  }

  Widget _control(BuildContext context, SukoonIslandWidgetItem item) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Color tile = dark
        ? Colors.white.withValues(alpha: item.active ? 0.16 : 0.09)
        : (item.active
              ? colors.primaryContainer
              : colors.surfaceContainerHighest);
    final Color ink = item.active
        ? _gold
        : (dark ? Colors.white : colors.onSurfaceVariant);
    final Color labelInk = dark
        ? Colors.white.withValues(alpha: 0.78)
        : colors.onSurfaceVariant;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      button: true,
      selected: item.active,
      label: item.label,
      child: GestureDetector(
        onTap: item.onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                item.onTap!();
              },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: tile,
            borderRadius: SukoonRadius.petalSmall,
            border: Border.all(
              color: item.active
                  ? _gold.withValues(alpha: 0.65)
                  : (dark
                        ? Colors.white.withValues(alpha: 0.12)
                        : colors.outlineVariant),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Icon(item.icon, size: 24, color: ink),
                  if (item.badge != null)
                    PositionedDirectional(
                      top: -7,
                      end: -12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: _rose,
                          borderRadius: BorderRadius.circular(
                            SukoonRadius.pill,
                          ),
                        ),
                        child: Text(
                          item.badge!,
                          style: _islandText(
                            size: 10.5,
                            weight: FontWeight.w800,
                            color: const Color(0xFF3A1414),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 5),
              ExcludeSemantics(
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _islandText(size: 12, color: labelInk),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Standby clock for the island / lock screen: big calm numerals, an
/// Arabic weekday + date line, a golden seed dot and an optional
/// battery chip. Updates itself every minute.
///
/// ```dart
/// SukoonIslandClock(batteryPercent: 82)
/// ```
class SukoonIslandClock extends StatefulWidget {
  const SukoonIslandClock({
    super.key,
    this.initialTime,
    this.batteryPercent,
    this.showBackground = true,
    this.compact = false,
  });

  /// Starting time (defaults to now); mainly for previews/tests.
  final DateTime? initialTime;

  /// Optional battery percentage chip (0..100).
  final int? batteryPercent;

  /// Draw the stone-glass petal background.
  final bool showBackground;

  /// Compact numerals for the island pill / small widgets.
  final bool compact;

  @override
  State<SukoonIslandClock> createState() => _SukoonIslandClockState();
}

class _SukoonIslandClockState extends State<SukoonIslandClock> {
  late DateTime _now = widget.initialTime ?? DateTime.now();
  Timer? _timer;

  static const List<String> _weekdays = <String>[
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];
  static const List<String> _months = <String>[
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialTime == null) {
      _timer = Timer.periodic(const Duration(seconds: 20), (Timer _) {
        if (mounted) setState(() => _now = DateTime.now());
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _time {
    final int hour12 = _now.hour % 12 == 0 ? 12 : _now.hour % 12;
    return '$hour12:${_now.minute.toString().padLeft(2, '0')}';
  }

  String get _period => _now.hour < 12 ? 'صباحًا' : 'مساءً';

  String get _date =>
      '${_weekdays[_now.weekday - 1]} ${_now.day} ${_months[_now.month - 1]}';

  @override
  Widget build(BuildContext context) {
    final Widget clock = Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  _time,
                  style: _islandText(
                    size: widget.compact ? 40 : 64,
                    weight: FontWeight.w800,
                  ).copyWith(letterSpacing: -1),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: EdgeInsets.only(bottom: widget.compact ? 7 : 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const SukoonSeedDot(size: 8, color: _gold),
                    const SizedBox(height: 4),
                    Text(_period, style: _sub),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(_date, style: _islandText(size: 14, color: _mint)),
              if (widget.batteryPercent != null) ...<Widget>[
                const SizedBox(width: 10),
                Icon(
                  widget.batteryPercent! >= 50
                      ? Icons.battery_full_rounded
                      : Icons.battery_3_bar_rounded,
                  size: 17,
                  color: _gold,
                ),
                const SizedBox(width: 3),
                Text(
                  '${widget.batteryPercent}٪',
                  style: _islandText(size: 13, color: _gold),
                ),
              ],
            ],
          ),
        ),
      ],
    );
    if (!widget.showBackground) return clock;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: widget.compact ? 18 : 28,
        vertical: widget.compact ? 12 : 20,
      ),
      decoration: ShapeDecoration(
        color: _stone,
        shape: SukoonPetalBorder(
          radius: 34,
          seedRadius: 14,
          side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
        ),
        shadows: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: clock,
    );
  }
}

// ---------------------------------------------------------------------------
// Presets v3
// ---------------------------------------------------------------------------

/// One cast target in the cast-picker preset.
class SukoonCastDevice {
  const SukoonCastDevice({
    required this.id,
    required this.name,
    required this.icon,
    this.detail,
  });

  /// Stable id.
  final String id;

  /// Device name, e.g. `تلفاز الصالون`.
  final String name;

  /// Device glyph.
  final IconData icon;

  /// Optional detail line, e.g. `متاح الآن`.
  final String? detail;
}

/// Third wave of island presets. Each `xxxContent` builder returns a
/// plain [SukoonIslandContent] for the existing [SukoonIsland] host;
/// each `showXxx` is a one-call convenience on top of it. Live presets
/// return the v1 [SukoonLiveActivity] handle.
abstract final class SukoonIslandV3 {
  /// Default cast targets.
  static const List<SukoonCastDevice> defaultCastDevices = <SukoonCastDevice>[
    SukoonCastDevice(
      id: 'tv',
      name: 'تلفاز الصالون',
      icon: Icons.tv_rounded,
      detail: 'متاح الآن',
    ),
    SukoonCastDevice(
      id: 'speaker',
      name: 'مكبر المطبخ',
      icon: Icons.speaker_rounded,
      detail: 'متاح الآن',
    ),
    SukoonCastDevice(
      id: 'phones',
      name: 'سماعات سكون',
      icon: Icons.headphones_rounded,
      detail: 'البطارية ٨٢٪',
    ),
  ];

  // -- Cast picker ---------------------------------------------------------

  /// Pick a nearby screen/speaker to cast to. Expanded shows the
  /// device list; tapping one selects it (gold check) and fires
  /// [onSelect]. (Sukoon's own cast sheet — no platform branding.)
  static SukoonIslandContent castPickerContent({
    List<SukoonCastDevice> devices = defaultCastDevices,
    String? selectedId,
    ValueChanged<SukoonCastDevice>? onSelect,
    String title = 'البث إلى جهاز قريب',
  }) {
    return SukoonIslandContent(
      id: 'sukoon-cast-v3',
      compact: _compactRow(
        Icons.cast_rounded,
        title,
        _mint,
        trailing: const SukoonSeedDot(size: 7, color: _gold),
      ),
      expanded: _CastPickerBody(
        devices: devices,
        selectedId: selectedId,
        onSelect: onSelect,
        title: title,
      ),
      expandedHeight: 64 + devices.length * 52,
      duration: const Duration(seconds: 12),
    );
  }

  /// Show the cast picker (starts expanded via [SukoonIsland.expand]
  /// after presenting, so the device list is immediately visible).
  static void showCastPicker(
    BuildContext context, {
    List<SukoonCastDevice>? devices,
    String? selectedId,
    ValueChanged<SukoonCastDevice>? onSelect,
  }) {
    SukoonIsland.show(
      context,
      castPickerContent(
        devices: devices ?? defaultCastDevices,
        selectedId: selectedId,
        onSelect: onSelect,
      ),
    );
    SukoonIsland.expand();
  }

  // -- Hotspot -------------------------------------------------------------

  /// Personal-hotspot live activity: connected-device count and data
  /// used, with an optional stop button in the expanded card.
  static SukoonIslandContent hotspotContent({
    required int connectedDevices,
    String dataLabel = '١٫٤ غ.ب اليوم',
    VoidCallback? onStop,
  }) {
    return SukoonIslandContent(
      id: 'sukoon-hotspot-v3',
      compact: _compactRow(
        Icons.wifi_tethering_rounded,
        'نقطة الاتصال • $connectedDevices',
        _mint,
        trailing: const SukoonSeedDot(size: 7, color: _mint),
      ),
      expanded: Row(
        children: <Widget>[
          _iconTile(Icons.wifi_tethering_rounded, _mint),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('نقطة الاتصال الشخصية', style: _title),
                const SizedBox(height: 3),
                Text(
                  '$connectedDevices أجهزة متصلة • $dataLabel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _sub,
                ),
              ],
            ),
          ),
          if (onStop != null) ...<Widget>[
            const SizedBox(width: 10),
            SizedBox(
              width: 92,
              child: _pillButton(
                label: 'إيقاف',
                icon: Icons.stop_circle_rounded,
                background: _rose.withValues(alpha: 0.22),
                foreground: _rose,
                onTap: () {
                  SukoonIsland.dismiss();
                  onStop();
                },
              ),
            ),
          ],
        ],
      ),
      expandedHeight: 118,
      persistent: true,
    );
  }

  /// Start the hotspot live activity.
  static SukoonLiveActivity showHotspot(
    BuildContext context, {
    required int connectedDevices,
    String dataLabel = '١٫٤ غ.ب اليوم',
    VoidCallback? onStop,
  }) {
    return SukoonIsland.liveActivity(
      context,
      hotspotContent(
        connectedDevices: connectedDevices,
        dataLabel: dataLabel,
        onStop: onStop,
      ),
    );
  }

  // -- VPN -----------------------------------------------------------------

  /// VPN live activity: shield, server name and connection state.
  static SukoonIslandContent vpnContent({
    required String server,
    bool connected = true,
    String? detail,
    VoidCallback? onDisconnect,
  }) {
    final Color accent = connected ? _mint : _gold;
    return SukoonIslandContent(
      id: 'sukoon-vpn-v3',
      compact: _compactRow(
        connected ? Icons.shield_rounded : Icons.shield_outlined,
        connected ? 'اتصال آمن' : 'جارٍ الاتصال…',
        accent,
        trailing: SukoonSeedDot(size: 7, color: accent),
      ),
      expanded: Row(
        children: <Widget>[
          _iconTile(
            connected ? Icons.shield_rounded : Icons.shield_outlined,
            accent,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  connected ? 'متصل بأمان' : 'جارٍ إنشاء الاتصال الآمن',
                  style: _title,
                ),
                const SizedBox(height: 3),
                Text(
                  detail ?? 'الخادم: $server',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _sub,
                ),
              ],
            ),
          ),
          if (connected && onDisconnect != null) ...<Widget>[
            const SizedBox(width: 10),
            SizedBox(
              width: 104,
              child: _pillButton(
                label: 'قطع الاتصال',
                icon: Icons.link_off_rounded,
                background: Colors.white.withValues(alpha: 0.12),
                foreground: Colors.white,
                onTap: () {
                  SukoonIsland.dismiss();
                  onDisconnect();
                },
              ),
            ),
          ],
        ],
      ),
      expandedHeight: 118,
      persistent: true,
    );
  }

  /// Start the VPN live activity.
  static SukoonLiveActivity showVpn(
    BuildContext context, {
    required String server,
    bool connected = true,
    String? detail,
    VoidCallback? onDisconnect,
  }) {
    return SukoonIsland.liveActivity(
      context,
      vpnContent(
        server: server,
        connected: connected,
        detail: detail,
        onDisconnect: onDisconnect,
      ),
    );
  }

  // -- Share receive -------------------------------------------------------

  /// Incoming share prompt: who is sending what, with accept/decline
  /// buttons. Either choice dismisses the island, then fires its
  /// callback. High priority, stays until answered (60s cap).
  static SukoonIslandContent shareReceiveContent({
    required String from,
    required String item,
    required VoidCallback onAccept,
    required VoidCallback onDecline,
  }) {
    return SukoonIslandContent(
      id: 'sukoon-share-receive-v3',
      compact: _compactRow(
        Icons.ios_share_rounded,
        '$from يشارك معك',
        _gold,
        trailing: const SukoonSeedDot(size: 7, color: _gold),
      ),
      expanded: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              _iconTile(Icons.ios_share_rounded, _gold),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '$from يريد مشاركة',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _title,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _sub,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _pillButton(
                  label: 'قبول',
                  icon: Icons.check_rounded,
                  background: _mint,
                  foreground: const Color(0xFF0C241B),
                  onTap: () {
                    SukoonIsland.dismiss();
                    onAccept();
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _pillButton(
                  label: 'رفض',
                  icon: Icons.close_rounded,
                  background: Colors.white.withValues(alpha: 0.12),
                  foreground: Colors.white,
                  onTap: () {
                    SukoonIsland.dismiss();
                    onDecline();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
      expandedHeight: 168,
      duration: const Duration(seconds: 60),
      priority: SukoonIslandPriority.high,
    );
  }

  /// Show the share-receive prompt, expanded immediately.
  static void showShareReceive(
    BuildContext context, {
    required String from,
    required String item,
    required VoidCallback onAccept,
    required VoidCallback onDecline,
  }) {
    SukoonIsland.show(
      context,
      shareReceiveContent(
        from: from,
        item: item,
        onAccept: onAccept,
        onDecline: onDecline,
      ),
    );
    SukoonIsland.expand();
  }

  // -- Car now playing -----------------------------------------------------

  /// Car now-playing live activity: track, progress bar and big
  /// glove-friendly transport controls in the expanded card.
  static SukoonIslandContent carNowPlayingContent({
    required String title,
    required String artist,
    bool playing = true,
    double progress = 0.35,
    String elapsedLabel = '١:٢٤',
    String remainingLabel = '-٢:١٠',
    VoidCallback? onPlayPause,
    VoidCallback? onNext,
    VoidCallback? onPrevious,
  }) {
    final double p = progress.clamp(0, 1);
    return SukoonIslandContent(
      id: 'sukoon-car-music-v3',
      compact: _compactRow(
        Icons.directions_car_rounded,
        title,
        _gold,
        trailing: Icon(
          playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
          size: 19,
          color: _gold,
        ),
      ),
      expanded: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              _iconTile(Icons.album_rounded, _gold),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _title,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _sub,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.directions_car_rounded,
                size: 22,
                color: Colors.white.withValues(alpha: 0.6),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Text(elapsedLabel, style: _sub),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(SukoonRadius.pill),
                  child: LinearProgressIndicator(
                    value: p,
                    minHeight: 6,
                    backgroundColor: Colors.white.withValues(alpha: 0.16),
                    valueColor: const AlwaysStoppedAnimation<Color>(_gold),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(remainingLabel, style: _sub),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _transportButton(
                Icons.skip_previous_rounded,
                'السابق',
                onPrevious,
              ),
              const SizedBox(width: 18),
              _transportButton(
                playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                playing ? 'إيقاف مؤقت' : 'تشغيل',
                onPlayPause,
                big: true,
              ),
              const SizedBox(width: 18),
              _transportButton(Icons.skip_next_rounded, 'التالي', onNext),
            ],
          ),
        ],
      ),
      expandedHeight: 196,
      persistent: true,
    );
  }

  /// Start the car now-playing live activity.
  static SukoonLiveActivity showCarNowPlaying(
    BuildContext context, {
    required String title,
    required String artist,
    bool playing = true,
    double progress = 0.35,
    VoidCallback? onPlayPause,
    VoidCallback? onNext,
    VoidCallback? onPrevious,
  }) {
    return SukoonIsland.liveActivity(
      context,
      carNowPlayingContent(
        title: title,
        artist: artist,
        playing: playing,
        progress: progress,
        onPlayPause: onPlayPause,
        onNext: onNext,
        onPrevious: onPrevious,
      ),
    );
  }

  static Widget _transportButton(
    IconData icon,
    String label,
    VoidCallback? onTap, {
    bool big = false,
  }) {
    final double size = big ? 56 : 46;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap();
              },
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: big ? _gold : Colors.white.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: big ? 30 : 25,
            color: big ? const Color(0xFF2A1E05) : Colors.white,
          ),
        ),
      ),
    );
  }

  // -- Workout rings -------------------------------------------------------

  /// Workout live activity: activity rings (move / exercise / stand)
  /// with heart-rate and elapsed stats. Update the fractions through
  /// the returned handle as the workout progresses.
  static SukoonIslandContent workoutRingsContent({
    required double move,
    required double exercise,
    required double stand,
    String heartRateLabel = '١٢٨ نبضة',
    String elapsedLabel = '٢٤:١٠',
    String workoutName = 'جري صباحي',
  }) {
    return SukoonIslandContent(
      id: 'sukoon-workout-v3',
      compact: _compactRow(
        Icons.directions_run_rounded,
        workoutName,
        _rose,
        trailing: Text(
          elapsedLabel,
          style: _islandText(color: _gold, weight: FontWeight.w800),
        ),
      ),
      expanded: Row(
        children: <Widget>[
          SukoonActivityRings(
            size: 104,
            strokeWidth: 11,
            ringGap: 4,
            rings: <SukoonRingData>[
              SukoonRingData(value: move, label: 'الحركة', color: _rose),
              SukoonRingData(value: exercise, label: 'التمرين', color: _mint),
              SukoonRingData(value: stand, label: 'الوقوف', color: _gold),
            ],
            center: Icon(Icons.favorite_rounded, size: 22, color: _rose),
            semanticLabel: 'حلقات النشاط',
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(workoutName, style: _title),
                const SizedBox(height: 8),
                _statLine(Icons.favorite_rounded, _rose, heartRateLabel),
                const SizedBox(height: 5),
                _statLine(Icons.timer_rounded, _gold, elapsedLabel),
                const SizedBox(height: 5),
                _statLine(
                  Icons.local_fire_department_rounded,
                  _mint,
                  'الحركة ${(move.clamp(0, 1) * 100).round()}٪',
                ),
              ],
            ),
          ),
        ],
      ),
      expandedHeight: 156,
      persistent: true,
    );
  }

  /// Start the workout-rings live activity.
  static SukoonLiveActivity showWorkoutRings(
    BuildContext context, {
    required double move,
    required double exercise,
    required double stand,
    String heartRateLabel = '١٢٨ نبضة',
    String elapsedLabel = '٢٤:١٠',
    String workoutName = 'جري صباحي',
  }) {
    return SukoonIsland.liveActivity(
      context,
      workoutRingsContent(
        move: move,
        exercise: exercise,
        stand: stand,
        heartRateLabel: heartRateLabel,
        elapsedLabel: elapsedLabel,
        workoutName: workoutName,
      ),
    );
  }

  static Widget _statLine(IconData icon, Color color, String text) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _islandText(size: 14.5),
          ),
        ),
      ],
    );
  }

  // -- Widget row preset ---------------------------------------------------

  /// Lock-screen / island widget row as an island preset: compact
  /// shows a sparkle label, expanded shows [SukoonIslandWidgetRow].
  static SukoonIslandContent widgetRowContent({
    required List<SukoonIslandWidgetItem> items,
    String title = 'أدوات سريعة',
  }) {
    return SukoonIslandContent(
      id: 'sukoon-widget-row-v3',
      compact: _compactRow(
        Icons.widgets_rounded,
        title,
        _mint,
        trailing: const SukoonSeedDot(size: 7, color: _gold),
      ),
      expanded: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(title, style: _title),
          const SizedBox(height: 12),
          SukoonIslandWidgetRow(items: items),
        ],
      ),
      expandedHeight: 148,
      duration: const Duration(seconds: 10),
    );
  }

  /// Show the widget-row preset, expanded immediately.
  static void showWidgetRow(
    BuildContext context, {
    required List<SukoonIslandWidgetItem> items,
    String title = 'أدوات سريعة',
  }) {
    SukoonIsland.show(context, widgetRowContent(items: items, title: title));
    SukoonIsland.expand();
  }
}

/// Expanded body of the cast picker (selection state lives here so
/// the content builder stays a pure function).
class _CastPickerBody extends StatefulWidget {
  const _CastPickerBody({
    required this.devices,
    required this.title,
    this.selectedId,
    this.onSelect,
  });

  final List<SukoonCastDevice> devices;
  final String title;
  final String? selectedId;
  final ValueChanged<SukoonCastDevice>? onSelect;

  @override
  State<_CastPickerBody> createState() => _CastPickerBodyState();
}

class _CastPickerBodyState extends State<_CastPickerBody> {
  late String? _selectedId = widget.selectedId;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Icon(Icons.cast_rounded, size: 21, color: _mint),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _title,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final SukoonCastDevice device in widget.devices)
          _deviceRow(device),
      ],
    );
  }

  Widget _deviceRow(SukoonCastDevice device) {
    final bool selected = device.id == _selectedId;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      button: true,
      selected: selected,
      label: device.name,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _selectedId = device.id);
          widget.onSelect?.call(device);
        },
        child: Container(
          height: 48,
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: selected
                ? _gold.withValues(alpha: 0.18)
                : Colors.white.withValues(alpha: 0.07),
            borderRadius: SukoonRadius.petalSmall,
            border: Border.all(
              color: selected
                  ? _gold.withValues(alpha: 0.7)
                  : Colors.white.withValues(alpha: 0.10),
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                device.icon,
                size: 22,
                color: selected ? _gold : Colors.white,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      device.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _islandText(weight: FontWeight.w700),
                    ),
                    if (device.detail != null)
                      Text(
                        device.detail!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _islandText(
                          size: 12,
                          color: Colors.white.withValues(alpha: 0.62),
                        ),
                      ),
                  ],
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle_rounded, size: 21, color: _gold),
            ],
          ),
        ),
      ),
    );
  }
}
