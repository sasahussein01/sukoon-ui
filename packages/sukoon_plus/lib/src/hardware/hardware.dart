// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// العتاد القريب — ماسح بلوتوث (واجهة + تجريبي؛ انظر ملاحظة التعارض
// أدناه) وقارئ NFC حقيقي محمي عبر nfc_manager.
// Nearby hardware — a BLE scanner (interface + mock; see the conflict
// note below) and a real guarded NFC reader via nfc_manager.
//
// BLE note: flutter_blue_plus 2.3.17 cannot resolve together with
// network_info_plus 8.2.2 (flutter_blue_plus_linux → bluez → dbus
// ^0.6.0/^0.7.0 vs network_info_plus → nm → dbus ^0.8.0; verified with
// `flutter pub get` on 2026-12-24). Rather than pinning an older
// network_info_plus, BLE ships as an interface + mock UI here, with
// drop-in wiring documented in README. NFC is a real dependency.

import 'dart:async';

import 'package:nfc_manager/nfc_manager.dart' as nfc;
import 'package:sukoon_ui/sukoon_ui.dart';

import '../common/guarded.dart';

// ---------------------------------------------------------------------------
// BLE (interface + mock)
// ---------------------------------------------------------------------------

/// جهاز بلوتوث مكتشف.
class SukoonBleDevice {
  const SukoonBleDevice({
    required this.id,
    required this.nameAr,
    required this.rssi,
    this.isConnectable = true,
    this.services = const <String>[],
  });

  final String id;
  final String nameAr;

  /// قوة الإشارة dBm (الأقرب للصفر أقوى).
  final int rssi;
  final bool isConnectable;
  final List<String> services;

  /// قوة إشارة ٠..١ للعرض. نقية.
  double get signalStrength => ((rssi + 100) / 60).clamp(0.0, 1.0);

  String get signalLabelAr => rssi >= -55
      ? 'ممتازة'
      : rssi >= -70
      ? 'جيدة'
      : rssi >= -85
      ? 'ضعيفة'
      : 'بعيدة جدًا';
}

/// ترتيب/تصفية أجهزة BLE بنقاء (الأقوى إشارة أولًا).
List<SukoonBleDevice> sukoonSortBleDevices(
  List<SukoonBleDevice> devices, {
  String query = '',
  bool connectableOnly = false,
}) {
  final List<SukoonBleDevice> filtered = devices
      .where(
        (SukoonBleDevice d) =>
            (!connectableOnly || d.isConnectable) &&
            (query.isEmpty ||
                d.nameAr.contains(query) ||
                d.id.toLowerCase().contains(query.toLowerCase())),
      )
      .toList();
  filtered.sort(
    (SukoonBleDevice a, SukoonBleDevice b) => b.rssi.compareTo(a.rssi),
  );
  return filtered;
}

/// واجهة ماسح BLE — نفّذها فوق flutter_blue_plus في تطبيقك إن لم
/// تتعارض اعتمادياتك (التوصيل الكامل في README).
/// BLE scanner interface; implement over flutter_blue_plus in your app
/// when your dependency set allows it (full wiring in README).
abstract interface class SukoonBleScanner {
  SukoonPlusStatus get status;
  Stream<List<SukoonBleDevice>> scan({
    Duration timeout = const Duration(seconds: 8),
  });
  Future<void> stop();
}

/// ماسح BLE تجريبي: أجهزة عربية حتمية تظهر تدريجيًا.
/// Mock BLE scanner: deterministic Arabic devices appearing gradually.
class SukoonMockBleScanner implements SukoonBleScanner {
  SukoonMockBleScanner({this.stepDelay = const Duration(milliseconds: 350)});

  final Duration stepDelay;
  bool _stopped = false;

  static const List<SukoonBleDevice> demoDevices = <SukoonBleDevice>[
    SukoonBleDevice(
      id: 'AA:BB:CC:01',
      nameAr: 'سماعات سكون',
      rssi: -48,
      services: <String>['audio'],
    ),
    SukoonBleDevice(
      id: 'AA:BB:CC:02',
      nameAr: 'ساعة اللياقة',
      rssi: -63,
      services: <String>['heart_rate'],
    ),
    SukoonBleDevice(
      id: 'AA:BB:CC:03',
      nameAr: 'ميزان الحمّام',
      rssi: -78,
      services: <String>['weight'],
    ),
    SukoonBleDevice(
      id: 'AA:BB:CC:04',
      nameAr: 'جهاز غير مسمّى',
      rssi: -91,
      isConnectable: false,
    ),
  ];

  @override
  SukoonPlusStatus get status => SukoonPlusStatus.mockReady;

  @override
  Stream<List<SukoonBleDevice>> scan({
    Duration timeout = const Duration(seconds: 8),
  }) async* {
    _stopped = false;
    final List<SukoonBleDevice> found = <SukoonBleDevice>[];
    for (final SukoonBleDevice device in demoDevices) {
      if (_stopped) break;
      if (stepDelay > Duration.zero) {
        await Future<void>.delayed(stepDelay);
      }
      found.add(device);
      yield sukoonSortBleDevices(found);
    }
  }

  @override
  Future<void> stop() async => _stopped = true;
}

/// بطاقة ماسح بلوتوث عربية مع أشرطة إشارة.
/// Arabic BLE scanner card with signal bars.
class SukoonBleScannerCard extends StatefulWidget {
  const SukoonBleScannerCard({super.key, this.scanner, this.onDeviceTap});

  final SukoonBleScanner? scanner;
  final void Function(SukoonBleDevice device)? onDeviceTap;

  @override
  State<SukoonBleScannerCard> createState() => _SukoonBleScannerCardState();
}

class _SukoonBleScannerCardState extends State<SukoonBleScannerCard> {
  late final SukoonBleScanner _scanner =
      widget.scanner ?? SukoonMockBleScanner();
  List<SukoonBleDevice> _devices = const <SukoonBleDevice>[];
  bool _scanning = false;
  StreamSubscription<List<SukoonBleDevice>>? _sub;

  @override
  void dispose() {
    _sub?.cancel();
    _scanner.stop();
    super.dispose();
  }

  void _toggleScan() {
    if (_scanning) {
      _sub?.cancel();
      _scanner.stop();
      setState(() => _scanning = false);
      return;
    }
    setState(() {
      _scanning = true;
      _devices = const <SukoonBleDevice>[];
    });
    _sub = _scanner.scan().listen(
      (List<SukoonBleDevice> devices) {
        if (mounted) setState(() => _devices = devices);
      },
      onDone: () {
        if (mounted) setState(() => _scanning = false);
      },
      onError: (Object _) {
        if (mounted) setState(() => _scanning = false);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return SukoonPlusCard(
      titleAr: 'أجهزة بلوتوث قريبة',
      subtitleAr: 'مسح BLE منخفض الطاقة',
      icon: Icons.bluetooth_rounded,
      status: _scanner.status,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (_devices.isEmpty)
            Text(
              _scanning
                  ? 'جارٍ البحث عن أجهزة قريبة…'
                  : 'اضغط «ابدأ المسح» لاكتشاف الأجهزة',
            )
          else
            for (final SukoonBleDevice device in _devices)
              Material(
                type: MaterialType.transparency,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.bluetooth_connected_rounded,
                    color: scheme.primary,
                  ),
                  title: Text(device.nameAr),
                  subtitle: Text(
                    '${device.id} · إشارة ${device.signalLabelAr} '
                    '(${sukoonPlusArabicDigits(device.rssi)} dBm)',
                  ),
                  trailing: SizedBox(
                    width: 56,
                    child: LinearProgressIndicator(
                      value: device.signalStrength,
                    ),
                  ),
                  onTap: widget.onDeviceTap == null
                      ? null
                      : () => widget.onDeviceTap!(device),
                ),
              ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: _toggleScan,
            icon: Icon(_scanning ? Icons.stop_rounded : Icons.radar_rounded),
            label: Text(_scanning ? 'إيقاف المسح' : 'ابدأ المسح'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// NFC (real, guarded)
// ---------------------------------------------------------------------------

/// حالة توفر NFC.
enum SukoonNfcAvailability { enabled, disabled, unsupported, mock }

/// بطاقة/وسم NFC مقروء (ملخص آمن للعرض).
class SukoonNfcTag {
  const SukoonNfcTag({required this.labelAr, this.isMock = false});

  final String labelAr;
  final bool isMock;
}

/// قارئ NFC محمي عبر nfc_manager، مع محاكاة تجريبية افتراضية.
/// Guarded NFC reader via nfc_manager; mock simulation by default.
/// On unsupported devices it reports status instead of crashing.
class SukoonNfcReader {
  SukoonNfcReader({this.mode = SukoonPlusMode.mock});

  final SukoonPlusMode mode;
  bool _sessionActive = false;

  Future<SukoonNfcAvailability> availability() async {
    if (mode == SukoonPlusMode.mock) return SukoonNfcAvailability.mock;
    try {
      final nfc.NfcAvailability result = await nfc.NfcManager.instance
          .checkAvailability();
      return switch (result) {
        nfc.NfcAvailability.enabled => SukoonNfcAvailability.enabled,
        nfc.NfcAvailability.disabled => SukoonNfcAvailability.disabled,
        nfc.NfcAvailability.unsupported => SukoonNfcAvailability.unsupported,
      };
    } catch (_) {
      return SukoonNfcAvailability.unsupported;
    }
  }

  /// بدء جلسة قراءة؛ كل وسم يصل عبر [onTag]. يعيد false بهدوء إن
  /// كان NFC غير متاح. في التجريبي يسلّم وسمًا وهميًا بعد لحظة.
  Future<bool> start({required void Function(SukoonNfcTag tag) onTag}) async {
    if (mode == SukoonPlusMode.mock) {
      _sessionActive = true;
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (_sessionActive) {
        onTag(
          const SukoonNfcTag(
            labelAr: 'بطاقة سكون التجريبية · NDEF',
            isMock: true,
          ),
        );
      }
      return true;
    }
    if (await availability() != SukoonNfcAvailability.enabled) {
      return false;
    }
    try {
      _sessionActive = true;
      await nfc.NfcManager.instance.startSession(
        pollingOptions: <nfc.NfcPollingOption>{
          nfc.NfcPollingOption.iso14443,
          nfc.NfcPollingOption.iso15693,
          nfc.NfcPollingOption.iso18092,
        },
        alertMessageIos: 'قرّب البطاقة من الهاتف',
        onDiscovered: (nfc.NfcTag tag) {
          onTag(const SukoonNfcTag(labelAr: 'وسم NFC مقروء بنجاح'));
        },
      );
      return true;
    } catch (_) {
      _sessionActive = false;
      return false;
    }
  }

  Future<void> stop() async {
    _sessionActive = false;
    if (mode == SukoonPlusMode.mock) return;
    try {
      await nfc.NfcManager.instance.stopSession();
    } catch (_) {}
  }
}

/// بطاقة قارئ NFC عربية.
/// Arabic NFC reader card.
class SukoonNfcCard extends StatefulWidget {
  const SukoonNfcCard({super.key, this.reader, this.onTag});

  final SukoonNfcReader? reader;
  final void Function(SukoonNfcTag tag)? onTag;

  @override
  State<SukoonNfcCard> createState() => _SukoonNfcCardState();
}

class _SukoonNfcCardState extends State<SukoonNfcCard> {
  late final SukoonNfcReader _reader = widget.reader ?? SukoonNfcReader();
  SukoonNfcAvailability? _availability;
  SukoonNfcTag? _lastTag;
  bool _reading = false;

  @override
  void initState() {
    super.initState();
    _reader.availability().then((SukoonNfcAvailability value) {
      if (mounted) setState(() => _availability = value);
    });
  }

  @override
  void dispose() {
    _reader.stop();
    super.dispose();
  }

  Future<void> _read() async {
    setState(() => _reading = true);
    final bool started = await _reader.start(
      onTag: (SukoonNfcTag tag) {
        if (mounted) {
          setState(() {
            _lastTag = tag;
            _reading = false;
          });
        }
        widget.onTag?.call(tag);
      },
    );
    if (mounted && !started) {
      setState(() => _reading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String availabilityAr = switch (_availability) {
      SukoonNfcAvailability.enabled => 'NFC مفعّل على هذا الجهاز',
      SukoonNfcAvailability.disabled => 'NFC موجود لكنه مغلق من الإعدادات',
      SukoonNfcAvailability.unsupported => 'هذا الجهاز لا يدعم NFC',
      SukoonNfcAvailability.mock => 'وضع تجريبي — محاكاة قراءة بطاقة',
      null => 'جارٍ فحص NFC…',
    };
    return SukoonPlusCard(
      titleAr: 'قارئ NFC',
      subtitleAr: availabilityAr,
      icon: Icons.nfc_rounded,
      status: _availability == SukoonNfcAvailability.mock
          ? SukoonPlusStatus.mockReady
          : _availability == SukoonNfcAvailability.enabled
          ? SukoonPlusStatus.ready
          : SukoonPlusStatus.unavailable,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (_lastTag != null)
            SukoonPlusInfoRow(
              labelAr: 'آخر وسم مقروء',
              value: _lastTag!.labelAr,
              icon: Icons.contactless_rounded,
            )
          else
            const Text('قرّب بطاقة أو وسم NFC من ظهر الهاتف'),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: _reading ? null : _read,
            icon: const Icon(Icons.nfc_rounded),
            label: Text(_reading ? 'بانتظار البطاقة…' : 'ابدأ القراءة'),
          ),
        ],
      ),
    );
  }
}
