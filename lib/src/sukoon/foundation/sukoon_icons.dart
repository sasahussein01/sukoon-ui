// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../theme.dart';

/// Names of the original Sukoon seed icon set. Every glyph is drawn
/// from simple geometric paths on a 24-unit grid with round caps and
/// joins, and most carry the signature seed dot — a small accent circle
/// in the scheme's tertiary (golden seed) color.
enum SukoonIconName {
  home('Home', 'الرئيسية'),
  music('Music', 'موسيقى'),
  wallet('Wallet', 'محفظة'),
  heart('Health', 'صحة'),
  focus('Focus', 'تركيز'),
  island('Island', 'الجزيرة'),
  palette('Studio', 'استوديو'),
  charts('Charts', 'رسوم بيانية'),
  chat('Chat', 'محادثة'),
  bag('Shop', 'متجر'),
  gear('Settings', 'الإعدادات'),
  camera('Camera', 'كاميرا'),
  mic('Microphone', 'ميكروفون'),
  compass('Compass', 'بوصلة'),
  radar('Radar', 'رادار'),
  clock('Clock', 'ساعة'),
  calendar('Calendar', 'تقويم'),
  battery('Battery', 'بطارية'),
  sun('Weather', 'طقس'),
  moon('Moon', 'قمر'),
  star('Star', 'نجمة'),
  shield('Shield', 'حماية'),
  bell('Bell', 'تنبيهات'),
  search('Search', 'بحث'),
  plus('Add', 'إضافة'),
  check('Check', 'تم'),
  arrow('Arrow', 'سهم'),
  play('Play', 'تشغيل'),
  pause('Pause', 'إيقاف مؤقت'),
  phone('Phone', 'هاتف'),
  mail('Mail', 'بريد'),
  note('Note', 'ملاحظة'),
  folder('Folder', 'مجلد'),
  mapPin('Location', 'موقع'),
  flashlight('Flashlight', 'كشاف'),
  wifi('Wi-Fi', 'واي فاي'),
  bluetooth('Bluetooth', 'بلوتوث'),
  airplane('Airplane', 'طائرة'),
  lock('Lock', 'قفل'),
  face('Face', 'وجه'),
  qr('QR code', 'رمز QR'),
  timer('Timer', 'مؤقت');

  const SukoonIconName(this.label, this.arabicLabel);

  /// English display / accessibility name.
  final String label;

  /// Arabic display / accessibility name.
  final String arabicLabel;
}

/// An original Sukoon seed icon.
///
/// ```dart
/// SukoonIcon(SukoonIconName.home, size: 26)
/// SukoonIcons.wallet(filled: true)
/// ```
///
/// [color] defaults to the ambient [IconTheme] color, then the scheme's
/// `onSurface`. The seed dot uses [seedColor], defaulting to the
/// scheme's tertiary; pass `seedColor: color` for a monochrome glyph.
/// The [SukoonIconName.arrow] glyph mirrors automatically in RTL.
class SukoonIcon extends StatelessWidget {
  const SukoonIcon(
    this.name, {
    super.key,
    this.size,
    this.color,
    this.seedColor,
    this.filled = false,
    this.strokeWidth = 1.8,
    this.semanticLabel,
  });

  /// Which glyph to draw.
  final SukoonIconName name;

  /// Edge length; defaults to the ambient [IconTheme] size, then 24.
  final double? size;

  /// Main glyph color.
  final Color? color;

  /// Seed-dot accent color; defaults to the scheme tertiary.
  final Color? seedColor;

  /// Fill closed silhouettes instead of only stroking them.
  final bool filled;

  /// Stroke width in 24-grid units (scales with [size]).
  final double strokeWidth;

  /// Accessibility label. When null the icon is decorative and excluded
  /// from semantics; pass [SukoonIconName.arabicLabel] for labelled use.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final IconThemeData iconTheme = IconTheme.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final double resolvedSize = size ?? iconTheme.size ?? 24;
    final Color resolvedColor = color ?? iconTheme.color ?? scheme.onSurface;
    final bool flip =
        name == SukoonIconName.arrow &&
        Directionality.of(context) == TextDirection.rtl;
    Widget icon = CustomPaint(
      size: Size.square(resolvedSize),
      painter: _SukoonIconPainter(
        name: name,
        color: resolvedColor,
        seedColor: seedColor ?? scheme.tertiary,
        filled: filled,
        strokeWidth: strokeWidth,
        flipHorizontally: flip,
      ),
    );
    icon = semanticLabel == null
        ? ExcludeSemantics(child: icon)
        : Semantics(label: semanticLabel, child: icon);
    return icon;
  }
}

/// Convenience constructors for every [SukoonIconName].
abstract final class SukoonIcons {
  /// Generic helper; the named helpers below read better at call sites.
  static SukoonIcon icon(
    SukoonIconName name, {
    double? size,
    Color? color,
    Color? seedColor,
    bool filled = false,
    double strokeWidth = 1.8,
    String? semanticLabel,
  }) => SukoonIcon(
    name,
    size: size,
    color: color,
    seedColor: seedColor,
    filled: filled,
    strokeWidth: strokeWidth,
    semanticLabel: semanticLabel,
  );

  static SukoonIcon home({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.home, size: size, color: color, filled: filled);
  static SukoonIcon music({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.music, size: size, color: color, filled: filled);
  static SukoonIcon wallet({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.wallet, size: size, color: color, filled: filled);
  static SukoonIcon heart({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.heart, size: size, color: color, filled: filled);
  static SukoonIcon focus({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.focus, size: size, color: color, filled: filled);
  static SukoonIcon island({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.island, size: size, color: color, filled: filled);
  static SukoonIcon palette({
    double? size,
    Color? color,
    bool filled = false,
  }) => icon(SukoonIconName.palette, size: size, color: color, filled: filled);
  static SukoonIcon charts({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.charts, size: size, color: color, filled: filled);
  static SukoonIcon chat({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.chat, size: size, color: color, filled: filled);
  static SukoonIcon bag({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.bag, size: size, color: color, filled: filled);
  static SukoonIcon gear({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.gear, size: size, color: color, filled: filled);
  static SukoonIcon camera({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.camera, size: size, color: color, filled: filled);
  static SukoonIcon mic({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.mic, size: size, color: color, filled: filled);
  static SukoonIcon compass({
    double? size,
    Color? color,
    bool filled = false,
  }) => icon(SukoonIconName.compass, size: size, color: color, filled: filled);
  static SukoonIcon radar({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.radar, size: size, color: color, filled: filled);
  static SukoonIcon clock({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.clock, size: size, color: color, filled: filled);
  static SukoonIcon calendar({
    double? size,
    Color? color,
    bool filled = false,
  }) => icon(SukoonIconName.calendar, size: size, color: color, filled: filled);
  static SukoonIcon battery({
    double? size,
    Color? color,
    bool filled = false,
  }) => icon(SukoonIconName.battery, size: size, color: color, filled: filled);
  static SukoonIcon sun({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.sun, size: size, color: color, filled: filled);
  static SukoonIcon moon({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.moon, size: size, color: color, filled: filled);
  static SukoonIcon star({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.star, size: size, color: color, filled: filled);
  static SukoonIcon shield({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.shield, size: size, color: color, filled: filled);
  static SukoonIcon bell({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.bell, size: size, color: color, filled: filled);
  static SukoonIcon search({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.search, size: size, color: color, filled: filled);
  static SukoonIcon plus({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.plus, size: size, color: color, filled: filled);
  static SukoonIcon check({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.check, size: size, color: color, filled: filled);
  static SukoonIcon arrow({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.arrow, size: size, color: color, filled: filled);
  static SukoonIcon play({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.play, size: size, color: color, filled: filled);
  static SukoonIcon pause({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.pause, size: size, color: color, filled: filled);
  static SukoonIcon phone({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.phone, size: size, color: color, filled: filled);
  static SukoonIcon mail({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.mail, size: size, color: color, filled: filled);
  static SukoonIcon note({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.note, size: size, color: color, filled: filled);
  static SukoonIcon folder({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.folder, size: size, color: color, filled: filled);
  static SukoonIcon mapPin({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.mapPin, size: size, color: color, filled: filled);
  static SukoonIcon flashlight({
    double? size,
    Color? color,
    bool filled = false,
  }) =>
      icon(SukoonIconName.flashlight, size: size, color: color, filled: filled);
  static SukoonIcon wifi({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.wifi, size: size, color: color, filled: filled);
  static SukoonIcon bluetooth({
    double? size,
    Color? color,
    bool filled = false,
  }) =>
      icon(SukoonIconName.bluetooth, size: size, color: color, filled: filled);
  static SukoonIcon airplane({
    double? size,
    Color? color,
    bool filled = false,
  }) => icon(SukoonIconName.airplane, size: size, color: color, filled: filled);
  static SukoonIcon lock({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.lock, size: size, color: color, filled: filled);
  static SukoonIcon face({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.face, size: size, color: color, filled: filled);
  static SukoonIcon qr({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.qr, size: size, color: color, filled: filled);
  static SukoonIcon timer({double? size, Color? color, bool filled = false}) =>
      icon(SukoonIconName.timer, size: size, color: color, filled: filled);
}

class _SukoonIconPainter extends CustomPainter {
  const _SukoonIconPainter({
    required this.name,
    required this.color,
    required this.seedColor,
    required this.filled,
    required this.strokeWidth,
    required this.flipHorizontally,
  });

  final SukoonIconName name;
  final Color color;
  final Color seedColor;
  final bool filled;
  final double strokeWidth;
  final bool flipHorizontally;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    if (flipHorizontally) {
      canvas.translate(24, 0);
      canvas.scale(-1, 1);
    }
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Paint fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final Paint seed = Paint()
      ..color = seedColor
      ..style = PaintingStyle.fill;
    // Detail lines stay visible on filled silhouettes by switching to
    // the seed color; on outline glyphs they use the main color.
    final Paint detailFill = Paint()
      ..color = filled ? seedColor : color
      ..style = PaintingStyle.fill;
    final Paint detail = Paint()
      ..color = filled ? seedColor : color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void line(double x1, double y1, double x2, double y2, [Paint? paint]) =>
        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint ?? stroke);

    void poly(List<Offset> points, {bool close = false, Paint? paint}) {
      final Path path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final Offset p in points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      if (close) {
        path.close();
      }
      canvas.drawPath(path, paint ?? stroke);
    }

    /// A closed silhouette: filled when [filled], stroked otherwise.
    void shape(Path path) => canvas.drawPath(path, filled ? fill : stroke);

    void rrect(double l, double t, double w, double h, double r) {
      shape(
        Path()..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(l, t, w, h),
            Radius.circular(r),
          ),
        ),
      );
    }

    void circle(double cx, double cy, double r, {bool solid = false}) {
      canvas.drawCircle(Offset(cx, cy), r, solid || filled ? fill : stroke);
    }

    void dot(double cx, double cy, [double r = 1.35]) =>
        canvas.drawCircle(Offset(cx, cy), r, seed);

    void arc(
      double cx,
      double cy,
      double r,
      double startDeg,
      double sweepDeg, [
      Paint? paint,
    ]) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: r),
        startDeg * math.pi / 180,
        sweepDeg * math.pi / 180,
        false,
        paint ?? stroke,
      );
    }

    switch (name) {
      case SukoonIconName.home:
        poly(<Offset>[Offset(4, 11), Offset(12, 4), Offset(20, 11)]);
        poly(<Offset>[
          Offset(6.2, 9.6),
          Offset(6.2, 20),
          Offset(17.8, 20),
          Offset(17.8, 9.6),
        ]);
        arc(12, 16.4, 2.1, 180, 180, detail);
        line(9.9, 16.4, 9.9, 20, detail);
        line(14.1, 16.4, 14.1, 20, detail);
        dot(12, 7.6, 1.15);
      case SukoonIconName.music:
        circle(8.6, 17.2, 2.9, solid: filled);
        line(11.5, 17.2, 11.5, 5);
        canvas.drawPath(
          Path()
            ..moveTo(11.5, 5)
            ..quadraticBezierTo(15.5, 5.6, 17.2, 9)
            ..quadraticBezierTo(14.6, 7.6, 11.5, 7.8),
          stroke,
        );
        dot(17.6, 16.8);
      case SukoonIconName.wallet:
        rrect(3.5, 6.5, 17, 12, 3);
        line(3.5, 10, 20.5, 10, detail);
        rrect(14.6, 13.2, 5.9, 3.6, 1.8);
        dot(17.5, 15, 1.1);
      case SukoonIconName.heart:
        shape(
          Path()
            ..moveTo(12, 20)
            ..cubicTo(5.5, 15.5, 4, 12.2, 4, 9.4)
            ..cubicTo(4, 6.4, 6.2, 4.6, 8.6, 4.6)
            ..cubicTo(10.2, 4.6, 11.4, 5.5, 12, 6.6)
            ..cubicTo(12.6, 5.5, 13.8, 4.6, 15.4, 4.6)
            ..cubicTo(17.8, 4.6, 20, 6.4, 20, 9.4)
            ..cubicTo(20, 12.2, 18.5, 15.5, 12, 20)
            ..close(),
        );
        dot(12, 11.2, 1.2);
      case SukoonIconName.focus:
        for (final (double sx, double sy) in <(double, double)>[
          (1, 1),
          (-1, 1),
          (1, -1),
          (-1, -1),
        ]) {
          final double cx = 12 + sx * 7.5;
          final double cy = 12 + sy * 7.5;
          poly(<Offset>[
            Offset(cx - sx * 3.6, cy),
            Offset(cx, cy),
            Offset(cx, cy - sy * 3.6),
          ]);
        }
        circle(12, 12, 3.4);
        dot(12, 12, 1.3);
      case SukoonIconName.island:
        rrect(3.5, 7.5, 17, 6.4, 3.2);
        dot(12, 10.7, 1.5);
        canvas.drawPath(
          Path()
            ..moveTo(5, 18.6)
            ..quadraticBezierTo(8.5, 16.9, 12, 18.6)
            ..quadraticBezierTo(15.5, 20.3, 19, 18.6),
          stroke,
        );
      case SukoonIconName.palette:
        circle(12, 12, 8.2);
        dot(8.6, 9.2, 1.25);
        canvas.drawCircle(const Offset(13.4, 7.8), 1.25, detailFill);
        canvas.drawCircle(const Offset(16.2, 12.2), 1.25, detailFill);
        canvas.drawPath(
          Path()
            ..moveTo(9.5, 17.8)
            ..quadraticBezierTo(12.5, 15.6, 15.6, 16.8),
          detail,
        );
      case SukoonIconName.charts:
        line(4.5, 4, 4.5, 19.5);
        line(4.5, 19.5, 20.5, 19.5);
        for (final (double x, double h) in <(double, double)>[
          (8.2, 5),
          (12.4, 8.5),
          (16.6, 12),
        ]) {
          final Path bar = Path()
            ..addRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(x - 1.5, 19.5 - h, 3, h),
                const Radius.circular(1.2),
              ),
            );
          canvas.drawPath(bar, fill);
        }
        dot(16.6, 5.2, 1.2);
      case SukoonIconName.chat:
        shape(
          Path()..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(4, 5, 16, 11.5),
              const Radius.circular(4),
            ),
          ),
        );
        poly(<Offset>[
          Offset(8.5, 16.5),
          Offset(8.5, 20.5),
          Offset(12.5, 16.5),
        ]);
        dot(8.4, 10.8, 1.15);
        canvas.drawCircle(const Offset(12, 10.8), 1.15, detailFill);
        canvas.drawCircle(const Offset(15.6, 10.8), 1.15, detailFill);
      case SukoonIconName.bag:
        shape(
          Path()
            ..moveTo(5.5, 8)
            ..lineTo(18.5, 8)
            ..lineTo(17.6, 19.2)
            ..quadraticBezierTo(17.5, 20.4, 16.2, 20.4)
            ..lineTo(7.8, 20.4)
            ..quadraticBezierTo(6.5, 20.4, 6.4, 19.2)
            ..close(),
        );
        arc(12, 8, 3.4, 180, 180);
        dot(12, 14.6, 1.35);
      case SukoonIconName.gear:
        for (int i = 0; i < 8; i++) {
          final double a = i * math.pi / 4;
          line(
            12 + math.cos(a) * 6.4,
            12 + math.sin(a) * 6.4,
            12 + math.cos(a) * 8.6,
            12 + math.sin(a) * 8.6,
          );
        }
        circle(12, 12, 5.2);
        dot(12, 12, 1.5);
      case SukoonIconName.camera:
        rrect(3.5, 8, 17, 11.5, 3);
        poly(<Offset>[
          Offset(8.6, 8),
          Offset(10, 5.4),
          Offset(14, 5.4),
          Offset(15.4, 8),
        ]);
        circle(12, 13.8, 3.6, solid: false);
        dot(12, 13.8, 1.25);
        dot(17.8, 11, 0.95);
      case SukoonIconName.mic:
        rrect(9.2, 3.5, 5.6, 10.5, 2.8);
        arc(12, 11.5, 6.2, 15, 150);
        line(12, 17.7, 12, 20.6);
        line(8.6, 20.6, 15.4, 20.6);
        dot(12, 7.6, 1.15);
      case SukoonIconName.compass:
        circle(12, 12, 8.4);
        poly(
          <Offset>[
            Offset(15.8, 8.2),
            Offset(13.4, 13.4),
            Offset(8.2, 15.8),
            Offset(10.6, 10.6),
          ],
          close: true,
          paint: fill,
        );
        dot(12, 12, 1.2);
      case SukoonIconName.radar:
        arc(7, 17, 12.5, -90, 90);
        arc(7, 17, 8.2, -90, 90);
        arc(7, 17, 3.9, -90, 90);
        line(7, 17, 15.8, 8.2);
        dot(7, 17, 1.4);
        dot(15.4, 12.6, 1.2);
      case SukoonIconName.clock:
        circle(12, 12, 8.4);
        line(12, 12, 12, 7.4, detail);
        line(12, 12, 15.6, 13.8, detail);
        dot(12, 12, 1.2);
      case SukoonIconName.calendar:
        rrect(4, 5.5, 16, 14.5, 3);
        line(4, 10, 20, 10, detail);
        line(8, 3.8, 8, 7.2);
        line(16, 3.8, 16, 7.2);
        dot(8.4, 14, 1.1);
        canvas.drawCircle(const Offset(12, 14), 1.1, detailFill);
        canvas.drawCircle(const Offset(15.6, 14), 1.1, detailFill);
        canvas.drawCircle(const Offset(8.4, 17.2), 1.1, detailFill);
        canvas.drawCircle(const Offset(12, 17.2), 1.1, detailFill);
      case SukoonIconName.battery:
        rrect(3, 8, 16.5, 8.5, 2.6);
        line(21.6, 10.8, 21.6, 13.7);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(5.2, 10.2, 9.5, 4.1),
            const Radius.circular(1.4),
          ),
          seed,
        );
      case SukoonIconName.sun:
        for (int i = 0; i < 8; i++) {
          final double a = i * math.pi / 4;
          line(
            12 + math.cos(a) * 6.6,
            12 + math.sin(a) * 6.6,
            12 + math.cos(a) * 9,
            12 + math.sin(a) * 9,
          );
        }
        circle(12, 12, 4.4);
        dot(12, 12, 1.35);
      case SukoonIconName.moon:
        shape(
          Path()
            ..moveTo(19.5, 15.5)
            ..cubicTo(16.8, 18.6, 13.2, 20.2, 10, 19)
            ..cubicTo(5.9, 17.5, 3.8, 13.4, 5, 9.3)
            ..cubicTo(5.9, 6.2, 8.4, 4, 11.6, 3.6)
            ..cubicTo(9.6, 6, 9, 9.2, 10.2, 12)
            ..cubicTo(11.7, 15.4, 15.4, 16.8, 19.5, 15.5)
            ..close(),
        );
        dot(17.8, 6.2, 1.25);
      case SukoonIconName.star:
        final Path star = Path();
        for (int i = 0; i < 10; i++) {
          final double r = i.isEven ? 8.6 : 3.9;
          final double a = -math.pi / 2 + i * math.pi / 5;
          final Offset p = Offset(12 + math.cos(a) * r, 12.4 + math.sin(a) * r);
          if (i == 0) {
            star.moveTo(p.dx, p.dy);
          } else {
            star.lineTo(p.dx, p.dy);
          }
        }
        star.close();
        shape(star);
        dot(12, 12.4, 1.2);
      case SukoonIconName.shield:
        shape(
          Path()
            ..moveTo(12, 3.6)
            ..lineTo(19, 6.2)
            ..lineTo(19, 11.5)
            ..cubicTo(19, 16.4, 16, 19.4, 12, 20.8)
            ..cubicTo(8, 19.4, 5, 16.4, 5, 11.5)
            ..lineTo(5, 6.2)
            ..close(),
        );
        poly(<Offset>[
          Offset(9, 12),
          Offset(11.2, 14.2),
          Offset(15.2, 9.8),
        ], paint: detail);
      case SukoonIconName.bell:
        shape(
          Path()
            ..moveTo(6, 17.5)
            ..cubicTo(7.6, 15.6, 8, 13.8, 8, 10.8)
            ..cubicTo(8, 7.2, 9.8, 5, 12, 5)
            ..cubicTo(14.2, 5, 16, 7.2, 16, 10.8)
            ..cubicTo(16, 13.8, 16.4, 15.6, 18, 17.5)
            ..close(),
        );
        line(4.8, 17.5, 19.2, 17.5);
        dot(12, 20, 1.5);
      case SukoonIconName.search:
        circle(10.8, 10.8, 6.4);
        line(15.6, 15.6, 20.4, 20.4);
        dot(10.8, 10.8, 1.3);
      case SukoonIconName.plus:
        line(12, 5, 12, 19);
        line(5, 12, 19, 12);
        dot(12, 12, 1.25);
      case SukoonIconName.check:
        poly(<Offset>[Offset(4.5, 12.8), Offset(9.6, 17.8), Offset(19.5, 6.4)]);
        dot(4.5, 12.8, 1.2);
      case SukoonIconName.arrow:
        line(4.5, 12, 19, 12);
        poly(<Offset>[Offset(13.4, 6), Offset(19.4, 12), Offset(13.4, 18)]);
        dot(4.5, 12, 1.25);
      case SukoonIconName.play:
        shape(
          Path()
            ..moveTo(8, 5.4)
            ..lineTo(18.6, 12)
            ..lineTo(8, 18.6)
            ..close(),
        );
        dot(10.6, 12, 1.1);
      case SukoonIconName.pause:
        rrect(7, 5.4, 3.4, 13.2, 1.7);
        rrect(13.6, 5.4, 3.4, 13.2, 1.7);
      case SukoonIconName.phone:
        shape(
          Path()
            ..moveTo(6.8, 4.2)
            ..cubicTo(5.4, 4.2, 4.4, 5.4, 4.6, 7)
            ..cubicTo(5.4, 13.6, 10.4, 18.6, 17, 19.4)
            ..cubicTo(18.6, 19.6, 19.8, 18.6, 19.8, 17.2)
            ..lineTo(19.8, 15.4)
            ..cubicTo(19.8, 14.4, 19.1, 13.6, 18.2, 13.3)
            ..lineTo(15.4, 12.4)
            ..cubicTo(14.5, 12.1, 13.6, 12.4, 13, 13.1)
            ..lineTo(12.2, 14)
            ..cubicTo(10, 12.8, 8.2, 11, 7, 8.8)
            ..lineTo(7.9, 8)
            ..cubicTo(8.6, 7.4, 8.9, 6.5, 8.6, 5.6)
            ..lineTo(7.7, 4.9)
            ..cubicTo(7.4, 4.4, 7.1, 4.2, 6.8, 4.2)
            ..close(),
        );
        dot(17.6, 6.4, 1.25);
      case SukoonIconName.mail:
        rrect(3.5, 6, 17, 12.5, 3);
        poly(<Offset>[
          Offset(4.6, 7.6),
          Offset(12, 13.2),
          Offset(19.4, 7.6),
        ], paint: detail);
        dot(12, 16.4, 1.1);
      case SukoonIconName.note:
        shape(
          Path()
            ..moveTo(6.5, 3.8)
            ..lineTo(14.5, 3.8)
            ..lineTo(18.2, 7.6)
            ..lineTo(18.2, 20.2)
            ..lineTo(6.5, 20.2)
            ..close(),
        );
        poly(<Offset>[
          Offset(14.5, 3.8),
          Offset(14.5, 7.6),
          Offset(18.2, 7.6),
        ], paint: detail);
        line(9.2, 12, 15.6, 12, detail);
        line(9.2, 15.6, 13.4, 15.6, detail);
        dot(15.6, 17.8, 1.1);
      case SukoonIconName.folder:
        shape(
          Path()
            ..moveTo(3.8, 19)
            ..lineTo(3.8, 6.6)
            ..quadraticBezierTo(3.8, 5.2, 5.2, 5.2)
            ..lineTo(9.6, 5.2)
            ..lineTo(11.6, 7.8)
            ..lineTo(18.8, 7.8)
            ..quadraticBezierTo(20.2, 7.8, 20.2, 9.2)
            ..lineTo(20.2, 19)
            ..close(),
        );
        line(3.8, 10.6, 20.2, 10.6, detail);
        dot(12, 15.2, 1.3);
      case SukoonIconName.mapPin:
        shape(
          Path()
            ..moveTo(12, 21)
            ..cubicTo(8, 16.8, 5.4, 13.8, 5.4, 10.2)
            ..cubicTo(5.4, 6.4, 8.4, 3.8, 12, 3.8)
            ..cubicTo(15.6, 3.8, 18.6, 6.4, 18.6, 10.2)
            ..cubicTo(18.6, 13.8, 16, 16.8, 12, 21)
            ..close(),
        );
        dot(12, 10.2, 1.9);
      case SukoonIconName.flashlight:
        shape(
          Path()
            ..moveTo(8.4, 3.8)
            ..lineTo(15.6, 3.8)
            ..lineTo(14.2, 8.6)
            ..lineTo(9.8, 8.6)
            ..close(),
        );
        rrect(9.8, 8.6, 4.4, 11, 2);
        dot(12, 13.4, 1.15);
        line(4.6, 5.4, 6.2, 6.4);
        line(19.4, 5.4, 17.8, 6.4);
      case SukoonIconName.wifi:
        arc(12, 17.5, 10, -140, 100);
        arc(12, 17.5, 6.4, -140, 100);
        arc(12, 17.5, 2.9, -140, 100);
        dot(12, 18.6, 1.45);
      case SukoonIconName.bluetooth:
        poly(<Offset>[
          Offset(7, 6),
          Offset(16.5, 15.5),
          Offset(12, 19.8),
          Offset(12, 4.2),
          Offset(16.5, 8.5),
          Offset(7, 18),
        ]);
        dot(12, 12, 1.1);
      case SukoonIconName.airplane:
        shape(
          Path()
            ..moveTo(21.5, 12)
            ..lineTo(15, 13)
            ..lineTo(11, 19.5)
            ..lineTo(8.6, 19.5)
            ..lineTo(10.4, 13.2)
            ..lineTo(5.5, 13.2)
            ..lineTo(4, 16)
            ..lineTo(3, 16)
            ..lineTo(3.8, 12)
            ..lineTo(3, 8)
            ..lineTo(4, 8)
            ..lineTo(5.5, 10.8)
            ..lineTo(10.4, 10.8)
            ..lineTo(8.6, 4.5)
            ..lineTo(11, 4.5)
            ..lineTo(15, 11)
            ..close(),
        );
        dot(17.6, 12, 1.05);
      case SukoonIconName.lock:
        arc(12, 10.5, 4.6, 180, 180);
        line(7.4, 10.5, 7.4, 12);
        line(16.6, 10.5, 16.6, 12);
        rrect(5.2, 11.6, 13.6, 8.8, 2.8);
        dot(12, 15.2, 1.35);
        line(
          12,
          16.2,
          12,
          17.8,
          Paint()
            ..color = seedColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeWidth
            ..strokeCap = StrokeCap.round,
        );
      case SukoonIconName.face:
        circle(12, 12, 8.4);
        dot(9, 10.2, 1.2);
        canvas.drawCircle(const Offset(15, 10.2), 1.2, detailFill);
        arc(12, 12.6, 4.4, 25, 130, detail);
      case SukoonIconName.qr:
        for (final (double x, double y) in <(double, double)>[
          (4, 4),
          (14.4, 4),
          (4, 14.4),
        ]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, 5.6, 5.6),
              const Radius.circular(1.6),
            ),
            stroke,
          );
          dot(x + 2.8, y + 2.8, 1.25);
        }
        canvas.drawCircle(const Offset(16.8, 13.2), 1.2, fill);
        canvas.drawCircle(const Offset(13.6, 16.8), 1.2, fill);
        canvas.drawCircle(const Offset(19.2, 17.6), 1.2, fill);
        canvas.drawCircle(const Offset(16.4, 20), 1.2, fill);
      case SukoonIconName.timer:
        circle(12, 13.4, 7.4);
        line(12, 3.6, 12, 6);
        line(9, 3.6, 15, 3.6);
        line(12, 13.4, 12, 9.4, detail);
        line(12, 13.4, 15, 15.2, detail);
        dot(12, 13.4, 1.2);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SukoonIconPainter oldDelegate) {
    return name != oldDelegate.name ||
        color != oldDelegate.color ||
        seedColor != oldDelegate.seedColor ||
        filled != oldDelegate.filled ||
        strokeWidth != oldDelegate.strokeWidth ||
        flipHorizontally != oldDelegate.flipHorizontally;
  }
}
