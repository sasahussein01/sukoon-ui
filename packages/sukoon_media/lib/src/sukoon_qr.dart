// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon QR: real, scannable QR codes (qr_flutter) in Sukoon dress —
// petal frame, circular seed eyes, calm caption — plus pure payload
// builders for the three jobs QR codes actually do in Sukoon apps:
// pay (EMVCo merchant-presented payload), 2FA enrolment (otpauth TOTP),
// and share (link / Wi-Fi / contact).
//
//   SukoonQrCode(data: SukoonQrData.pay(merchantName: 'متجر النور',
//       accountId: '01001234567', amount: 250))
//   SukoonQrCode(data: SukoonQrData.twoFactor(issuer: 'Sukoon',
//       account: 'ar@example.com', secret: base32Secret))

import 'package:qr_flutter/qr_flutter.dart' as qr;
import 'package:sukoon_ui/sukoon_ui.dart';

import 'sukoon_media_common.dart';

/// بناء بيانات QR — pure payload builders (unit-tested, no widgets).
abstract final class SukoonQrData {
  /// دفع — EMVCo merchant-presented QR payload (the format banking and
  /// wallet apps scan), with a correct CRC-16/CCITT checksum.
  ///
  /// [amount] null → static code (payer types the amount); with an amount
  /// the code is dynamic. [currencyCode] is the ISO 4217 numeric code
  /// (818 = EGP by default, 682 = SAR, 784 = AED, 840 = USD).
  /// [gui] identifies the payment scheme inside the merchant-account
  /// template; pass your acquirer's GUI in production.
  static String pay({
    required String merchantName,
    required String accountId,
    double? amount,
    String currencyCode = '818',
    String countryCode = 'EG',
    String city = 'Cairo',
    String gui = 'sukoon.pay',
    String? reference,
  }) {
    String tlv(String id, String value) =>
        '$id${value.length.toString().padLeft(2, '0')}$value';
    final String merchantAccount = tlv('00', gui) + tlv('01', accountId);
    final StringBuffer payload = StringBuffer()
      ..write(tlv('00', '01')) // payload format indicator
      ..write(tlv('01', amount == null ? '11' : '12')) // static / dynamic
      ..write(tlv('26', merchantAccount))
      ..write(tlv('52', '0000')) // merchant category (unspecified)
      ..write(tlv('53', currencyCode));
    if (amount != null) {
      payload.write(tlv('54', amount.toStringAsFixed(2)));
    }
    payload
      ..write(tlv('58', countryCode))
      ..write(tlv('59', _truncate(merchantName, 25)))
      ..write(tlv('60', _truncate(city, 15)));
    if (reference != null && reference.isNotEmpty) {
      payload.write(tlv('62', tlv('01', _truncate(reference, 25))));
    }
    final String body = '${payload}6304';
    final String crc = emvCrc16(body)
        .toRadixString(16)
        .toUpperCase()
        .padLeft(4, '0');
    return '$body$crc';
  }

  /// CRC-16/CCITT-FALSE (poly 0x1021, init 0xFFFF) as EMVCo requires.
  static int emvCrc16(String input) {
    int crc = 0xFFFF;
    for (final int byte in input.codeUnits) {
      crc ^= byte << 8;
      for (int i = 0; i < 8; i++) {
        crc = (crc & 0x8000) != 0 ? ((crc << 1) ^ 0x1021) : (crc << 1);
        crc &= 0xFFFF;
      }
    }
    return crc;
  }

  /// تحقّق بخطوتين — `otpauth://totp/…` enrolment URI scanned by
  /// authenticator apps. [secret] is the Base32 shared secret; spaces and
  /// lowercase are normalised away.
  static String twoFactor({
    required String issuer,
    required String account,
    required String secret,
    int digits = 6,
    int periodSeconds = 30,
    String algorithm = 'SHA1',
  }) {
    final String cleanSecret = secret.replaceAll(' ', '').toUpperCase();
    final String label =
        '${Uri.encodeComponent(issuer)}:${Uri.encodeComponent(account)}';
    final Map<String, String> params = <String, String>{
      'secret': cleanSecret,
      'issuer': issuer,
      'algorithm': algorithm,
      'digits': '$digits',
      'period': '$periodSeconds',
    };
    final String query = params.entries
        .map(
          (MapEntry<String, String> e) =>
              '${e.key}=${Uri.encodeQueryComponent(e.value)}',
        )
        .join('&');
    return 'otpauth://totp/$label?$query';
  }

  /// مشاركة رابط — a plain link payload (validated to be http/https).
  static String link(String url) {
    final Uri? uri = Uri.tryParse(url.trim());
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      throw ArgumentError.value(url, 'url', 'رابط غير صالح — expected http(s)');
    }
    return uri.toString();
  }

  /// مشاركة واي فاي — `WIFI:` payload phones join automatically.
  static String wifi({
    required String ssid,
    String password = '',
    String security = 'WPA',
    bool hidden = false,
  }) {
    String escape(String v) =>
        v.replaceAllMapped(RegExp(r'([\\;,":])'), (Match m) => '\\${m[1]}');
    final StringBuffer b = StringBuffer('WIFI:T:$security;S:${escape(ssid)};');
    if (password.isNotEmpty) b.write('P:${escape(password)};');
    if (hidden) b.write('H:true;');
    b.write(';');
    return b.toString();
  }

  /// مشاركة جهة اتصال — minimal vCard 3.0 payload.
  static String contact({required String name, String? phone, String? email}) {
    final StringBuffer b = StringBuffer()
      ..writeln('BEGIN:VCARD')
      ..writeln('VERSION:3.0')
      ..writeln('FN:$name');
    if (phone != null && phone.isNotEmpty) b.writeln('TEL:$phone');
    if (email != null && email.isNotEmpty) b.writeln('EMAIL:$email');
    b.write('END:VCARD');
    return b.toString();
  }

  static String _truncate(String value, int max) =>
      value.length <= max ? value : value.substring(0, max);
}

/// رمز QR بهوية سكون — a real QR code in a petal frame with circular
/// seed eyes and an optional golden seed medallion at the centre
/// (error-correction is raised to H automatically when the seed is shown,
/// so the code stays scannable).
///
/// Empty or oversized [data] renders the calm error seed instead of
/// throwing. Pair with [SukoonQrData] builders for pay / 2FA / share.
class SukoonQrCode extends StatelessWidget {
  const SukoonQrCode({
    super.key,
    required this.data,
    this.size = 220,
    this.caption,
    this.showSeed = true,
    this.foregroundColor,
    this.backgroundColor,
    this.semanticsLabel = 'رمز QR',
  });

  /// Payload — see [SukoonQrData.pay] / [SukoonQrData.twoFactor] / …
  final String data;

  /// Edge length of the QR square (frame padding excluded).
  final double size;

  /// Arabic caption under the code, e.g. «امسح للدفع».
  final String? caption;

  /// Golden seed medallion at the centre.
  final bool showSeed;

  /// Module/eye color; defaults to the theme ink on surface.
  final Color? foregroundColor;
  final Color? backgroundColor;

  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final Color fg = foregroundColor ?? colors.onSurface;
    final Color bg = backgroundColor ?? colors.surface;
    final Widget code = data.trim().isEmpty
        ? SizedBox(
            width: size,
            height: size,
            child: const SukoonMediaErrorSeed(
              message: 'لا توجد بيانات للرمز',
              icon: Icons.qr_code_2_rounded,
            ),
          )
        : Stack(
            alignment: Alignment.center,
            children: <Widget>[
              qr.QrImageView(
                data: data,
                size: size,
                padding: EdgeInsets.zero,
                backgroundColor: bg,
                version: qr.QrVersions.auto,
                errorCorrectionLevel: showSeed
                    ? qr.QrErrorCorrectLevel.H
                    : qr.QrErrorCorrectLevel.M,
                gapless: true,
                semanticsLabel: semanticsLabel,
                eyeStyle: qr.QrEyeStyle(
                  eyeShape: qr.QrEyeShape.circle,
                  color: fg,
                ),
                dataModuleStyle: qr.QrDataModuleStyle(
                  dataModuleShape: qr.QrDataModuleShape.circle,
                  color: fg,
                ),
                errorStateBuilder: (BuildContext context, Object? error) =>
                    SizedBox(
                      width: size,
                      height: size,
                      child: const SukoonMediaErrorSeed(
                        message: 'البيانات أطول من سعة الرمز',
                        icon: Icons.qr_code_2_rounded,
                      ),
                    ),
              ),
              if (showSeed)
                Container(
                  width: size * 0.16,
                  height: size * 0.16,
                  decoration: ShapeDecoration(
                    color: bg,
                    shape: const SukoonPetalBorder(radius: 12, seedRadius: 5),
                  ),
                  alignment: Alignment.center,
                  child: SukoonSeedDot(size: size * 0.055),
                ),
            ],
          );
    return Semantics(
      label: semanticsLabel,
      child: Container(
        padding: const EdgeInsets.all(SukoonSpacing.md),
        decoration: ShapeDecoration(
          color: bg,
          shape: SukoonPetalBorder(
            radius: SukoonRadius.lg,
            seedRadius: SukoonRadius.xs,
            side: BorderSide(color: colors.outlineVariant),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            code,
            if (caption != null) ...<Widget>[
              const SizedBox(height: SukoonSpacing.sm),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const SukoonSeedDot(size: 6),
                  const SizedBox(width: SukoonSpacing.xs),
                  Flexible(
                    child: Text(
                      caption!,
                      textAlign: TextAlign.center,
                      style: context.textTheme.labelLarge,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
