// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Scanner: mobile_scanner in Sukoon dress — petal scan frame with
// a breathing seed line, torch + camera-switch controls, Arabic hints,
// and a Sukoon Island confirmation on every successful scan.
//
//   final code = await SukoonScannerScreen.push(context);
//   // or embed: SukoonScannerScreen(onResult: (r) => pay(r.value))

import 'dart:async';

import 'package:mobile_scanner/mobile_scanner.dart' as ms;
import 'package:sukoon_ui/sukoon_ui.dart';

import 'sukoon_media_common.dart';

/// نتيجة مسح — one scanned code, plugin-agnostic.
class SukoonScanResult {
  const SukoonScanResult({
    required this.value,
    required this.format,
    this.displayValue,
  });

  /// Raw payload (URL, EMV pay string, otpauth URI, …).
  final String value;

  /// Symbology name, e.g. `qrCode`, `ean13`.
  final String format;

  /// Human-friendly rendering when the scanner provides one.
  final String? displayValue;

  @override
  bool operator ==(Object other) =>
      other is SukoonScanResult &&
      other.value == value &&
      other.format == format;

  @override
  int get hashCode => Object.hash(value, format);

  @override
  String toString() => 'SukoonScanResult($format, $value)';
}

/// شاشة المسح — full-screen Sukoon scanner.
///
/// On the first valid code it fires [onResult], confirms on the Sukoon
/// Island (when a host is present) and — with [popOnResult] — pops the
/// route returning the [SukoonScanResult]. Duplicate reads of the same
/// code are de-duplicated. Permission denial renders the calm error seed
/// with Arabic guidance instead of a black screen.
class SukoonScannerScreen extends StatefulWidget {
  const SukoonScannerScreen({
    super.key,
    this.onResult,
    this.title = 'مسح الرمز',
    this.hint = 'وجّه الكاميرا نحو الرمز داخل الإطار',
    this.formats = const <ms.BarcodeFormat>[ms.BarcodeFormat.qrCode],
    this.popOnResult = true,
    this.confirmOnIsland = true,
    this.validator,
  });

  /// Called once per distinct accepted code.
  final ValueChanged<SukoonScanResult>? onResult;

  final String title;
  final String hint;

  /// Symbologies to accept (QR only by default; pass
  /// `[BarcodeFormat.all]` for retail barcodes too).
  final List<ms.BarcodeFormat> formats;

  /// Pop the route with the result after the first accepted scan.
  final bool popOnResult;

  /// Show «تم المسح بنجاح» on the Sukoon Island.
  final bool confirmOnIsland;

  /// Optional gate: return false to keep scanning (e.g. only accept
  /// payloads starting with your scheme). Rejected codes show a hint.
  final bool Function(SukoonScanResult result)? validator;

  /// فتح الماسح — push the scanner and await its result.
  static Future<SukoonScanResult?> push(
    BuildContext context, {
    String title = 'مسح الرمز',
    List<ms.BarcodeFormat> formats = const <ms.BarcodeFormat>[
      ms.BarcodeFormat.qrCode,
    ],
    bool Function(SukoonScanResult result)? validator,
  }) {
    return Navigator.of(context).push<SukoonScanResult>(
      MaterialPageRoute<SukoonScanResult>(
        builder: (BuildContext context) => SukoonScannerScreen(
          title: title,
          formats: formats,
          validator: validator,
        ),
      ),
    );
  }

  @override
  State<SukoonScannerScreen> createState() => _SukoonScannerScreenState();
}

class _SukoonScannerScreenState extends State<SukoonScannerScreen>
    with SingleTickerProviderStateMixin {
  late final ms.MobileScannerController _controller =
      ms.MobileScannerController(
        formats: widget.formats,
        detectionSpeed: ms.DetectionSpeed.noDuplicates,
        facing: ms.CameraFacing.back,
      );
  late final AnimationController _line = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  String? _lastValue;
  bool _handled = false;
  String? _rejectedHint;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !MediaQuery.disableAnimationsOf(context)) {
        _line.repeat(reverse: true);
      }
    });
  }

  @override
  void dispose() {
    _line.dispose();
    unawaited(_controller.dispose());
    super.dispose();
  }

  void _onDetect(ms.BarcodeCapture capture) {
    if (_handled) return;
    for (final ms.Barcode barcode in capture.barcodes) {
      final String? raw = barcode.rawValue;
      if (raw == null || raw.isEmpty || raw == _lastValue) continue;
      _lastValue = raw;
      final SukoonScanResult result = SukoonScanResult(
        value: raw,
        format: barcode.format.name,
        displayValue: barcode.displayValue,
      );
      if (widget.validator != null && !widget.validator!(result)) {
        setState(
          () => _rejectedHint = 'هذا الرمز غير مقبول هنا — جرّب رمزًا آخر',
        );
        // Allow the same code to be re-evaluated after a pause.
        Timer(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() {
              _rejectedHint = null;
              _lastValue = null;
            });
          }
        });
        return;
      }
      _handled = true;
      unawaited(_controller.stop());
      widget.onResult?.call(result);
      if (widget.confirmOnIsland && mounted) {
        SukoonIsland.success(context, 'تم المسح بنجاح');
      }
      if (widget.popOnResult && mounted) {
        Navigator.of(context).pop(result);
      }
      return;
    }
  }

  Future<void> _toggleTorch() async {
    try {
      await _controller.toggleTorch();
    } catch (_) {
      if (mounted) SukoonIsland.error(context, 'الفلاش غير متاح هنا');
    }
  }

  Future<void> _switchCamera() async {
    try {
      await _controller.switchCamera();
    } catch (_) {
      if (mounted) SukoonIsland.error(context, 'تعذّر تبديل الكاميرا');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SukoonColors.darkBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(widget.title),
        actions: <Widget>[
          ValueListenableBuilder<ms.MobileScannerState>(
            valueListenable: _controller,
            builder:
                (BuildContext context, ms.MobileScannerState state, Widget? _) {
                  final bool torchOn = state.torchState == ms.TorchState.on;
                  final bool torchAvailable =
                      state.torchState != ms.TorchState.unavailable;
                  return IconButton(
                    tooltip: torchOn ? 'إطفاء الفلاش' : 'تشغيل الفلاش',
                    onPressed: torchAvailable
                        ? () => unawaited(_toggleTorch())
                        : null,
                    icon: Icon(
                      torchOn
                          ? Icons.flashlight_on_rounded
                          : Icons.flashlight_off_rounded,
                    ),
                  );
                },
          ),
          IconButton(
            tooltip: 'تبديل الكاميرا',
            onPressed: () => unawaited(_switchCamera()),
            icon: const Icon(Icons.cameraswitch_rounded),
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          ms.MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            errorBuilder:
                (BuildContext context, ms.MobileScannerException error) {
                  final bool denied =
                      error.errorCode ==
                      ms.MobileScannerErrorCode.permissionDenied;
                  return ColoredBox(
                    color: context.colors.surface,
                    child: SukoonMediaErrorSeed(
                      message: denied
                          ? 'إذن الكاميرا مطلوب للمسح'
                          : 'تعذّرت الكاميرا بهدوء',
                      detail: denied
                          ? 'فعّل إذن الكاميرا من إعدادات التطبيق ثم عُد'
                          : 'تأكد أن الكاميرا غير مستخدمة في تطبيق آخر',
                      icon: Icons.no_photography_rounded,
                    ),
                  );
                },
            placeholderBuilder: (BuildContext context) => const ColoredBox(
              color: SukoonColors.darkBackground,
              child: Center(child: SukoonSeedLoader()),
            ),
          ),
          // Petal scan frame + breathing seed line.
          Center(
            child: AnimatedBuilder(
              animation: _line,
              builder: (BuildContext context, Widget? child) {
                return CustomPaint(
                  size: const Size(260, 260),
                  painter: _PetalFramePainter(progress: _line.value),
                );
              },
            ),
          ),
          PositionedDirectional(
            start: SukoonSpacing.page,
            end: SukoonSpacing.page,
            bottom: SukoonSpacing.xxl,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const SukoonSeedDot(size: 7),
                const SizedBox(height: SukoonSpacing.sm),
                Text(
                  _rejectedHint ?? widget.hint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    fontFamily: SukoonType.arabicFamily,
                    fontFamilyFallback: <String>[SukoonType.latinFamily],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// إطار البتلة — four petal corners around the scan window plus a soft
/// golden seed line travelling vertically.
class _PetalFramePainter extends CustomPainter {
  const _PetalFramePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint corner = Paint()
      ..color = SukoonColors.darkSeed
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    const double len = 44;
    const double radius = 28;
    final Rect rect = Offset.zero & size;

    void drawCorner(Offset origin, double dx, double dy) {
      final Path path = Path()
        ..moveTo(origin.dx + dx * len, origin.dy)
        ..lineTo(origin.dx + dx * radius, origin.dy)
        ..quadraticBezierTo(
          origin.dx,
          origin.dy,
          origin.dx,
          origin.dy + dy * radius,
        )
        ..lineTo(origin.dx, origin.dy + dy * len);
      canvas.drawPath(path, corner);
    }

    drawCorner(rect.topLeft, 1, 1);
    drawCorner(rect.topRight, -1, 1);
    drawCorner(rect.bottomLeft, 1, -1);
    drawCorner(rect.bottomRight, -1, -1);

    // Seed line: soft gradient bar sweeping the frame.
    final double y = rect.top + 18 + (size.height - 36) * progress;
    final Paint line = Paint()
      ..shader = LinearGradient(
        colors: <Color>[
          SukoonColors.darkSeed.withValues(alpha: 0),
          SukoonColors.darkSeed.withValues(alpha: 0.9),
          SukoonColors.darkSeed.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromLTWH(rect.left + 16, y, size.width - 32, 3));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(rect.left + 16, y, size.width - 32, 3),
        const Radius.circular(99),
      ),
      line,
    );
    // The seed dot riding the line.
    canvas.drawCircle(
      Offset(rect.center.dx, y + 1.5),
      4,
      Paint()..color = SukoonColors.darkSeed,
    );
  }

  @override
  bool shouldRepaint(_PetalFramePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
