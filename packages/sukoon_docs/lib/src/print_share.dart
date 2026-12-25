// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// طباعة ومشاركة — guarded print/share helpers + a Sukoon-styled preview.
// Every call returns false instead of throwing when the platform has no
// printer/share sheet (desktop tests, missing plugin, user cancel is
// reported by the platform itself).

import 'dart:typed_data';

import 'package:printing/printing.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

/// طباعة ومشاركة PDF — all guarded, all `Future<bool>`.
abstract final class SukoonPrint {
  /// Opens the system print dialog for [bytes]. False when printing is
  /// unavailable or the dialog could not be shown.
  static Future<bool> printPdf(
    Uint8List bytes, {
    String name = 'مستند سكون',
  }) async {
    if (bytes.isEmpty) return false;
    try {
      return await Printing.layoutPdf(onLayout: (_) async => bytes, name: name);
    } catch (_) {
      return false;
    }
  }

  /// Opens the share sheet for [bytes] as a PDF file.
  static Future<bool> sharePdf(
    Uint8List bytes, {
    String filename = 'sukoon-document.pdf',
    String? subject,
  }) async {
    if (bytes.isEmpty) return false;
    try {
      return await Printing.sharePdf(
        bytes: bytes,
        filename: filename,
        subject: subject,
      );
    } catch (_) {
      return false;
    }
  }

  /// هل الطباعة متاحة على هذا الجهاز؟ False on error/unsupported.
  static Future<bool> get isPrintingAvailable async {
    try {
      final PrintingInfo info = await Printing.info();
      return info.canPrint;
    } catch (_) {
      return false;
    }
  }
}

/// معاينة PDF داخل التطبيق — PdfPreview dressed in Sukoon colors, with
/// print/share actions. [build] is called by the preview whenever the
/// page format changes, so pass a generator, not prebuilt bytes:
///
/// ```dart
/// SukoonPdfPreview(builder: (_) => SukoonPdf.invoice(invoice))
/// ```
class SukoonPdfPreview extends StatelessWidget {
  const SukoonPdfPreview({
    super.key,
    required this.builder,
    this.fileName = 'sukoon-document.pdf',
    this.allowPrinting = true,
    this.allowSharing = true,
  });

  final Future<Uint8List> Function() builder;
  final String fileName;
  final bool allowPrinting;
  final bool allowSharing;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return PdfPreview(
      build: (_) => builder(),
      pdfFileName: fileName,
      allowPrinting: allowPrinting,
      allowSharing: allowSharing,
      canChangePageFormat: false,
      canDebug: false,
      scrollViewDecoration: BoxDecoration(color: scheme.surfaceContainerLow),
      pdfPreviewPageDecoration: BoxDecoration(
        color: scheme.surface,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.15),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      loadingWidget: const Center(child: CircularProgressIndicator()),
      onError: (BuildContext context, Object error) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'تعذّرت معاينة المستند على هذا الجهاز.',
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}
