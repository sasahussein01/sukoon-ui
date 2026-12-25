// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Docs — the optional documents adapter for Sukoon UI v12.
///
/// One model, every format: Arabic PDF invoices/reports (IBM Plex Sans
/// Arabic embedded from the sukoon_ui core assets), guarded print/share
/// + in-app preview, Excel workbooks with RTL sheets, Arabic-safe CSV
/// (UTF-8 BOM for Excel), and zip document packs.
///
/// ```dart
/// import 'package:sukoon_docs/sukoon_docs.dart';
///
/// final invoice = SukoonDocsDemo.invoice();
/// final pdf = await SukoonPdf.invoice(invoice);
/// await SukoonPrint.sharePdf(pdf, filename: 'invoice.pdf');
/// final xlsx = SukoonExcel.invoice(invoice);
/// final csv = SukoonCsv.invoice(invoice);
/// ```
///
/// Contract: generators return real bytes and never throw for ordinary
/// data; print/share return `false` when unavailable instead of crashing.
library;

export 'src/csv_zip.dart';
export 'src/excel_export.dart';
export 'src/models.dart';
export 'src/pdf_templates.dart';
export 'src/print_share.dart';
