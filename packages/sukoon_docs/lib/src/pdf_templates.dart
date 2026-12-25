// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// قوالب PDF عربية — real PDF invoices/reports in Sukoon dress: warm
// paper, deep-green primary, golden seed accent, IBM Plex Sans Arabic
// embedded from the sukoon_ui core assets (Helvetica fallback if the
// asset cannot be read, e.g. in a bare unit test without assets).

import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:sukoon_ui/sukoon_ui.dart';

import 'models.dart';

/// مولّد PDF سكون — static, guarded generators returning PDF bytes.
///
/// ```dart
/// final Uint8List bytes = await SukoonPdf.invoice(SukoonDocsDemo.invoice());
/// await SukoonPrint.share(bytes, filename: 'invoice.pdf');
/// ```
abstract final class SukoonPdf {
  static pw.Font? _regular;
  static pw.Font? _bold;
  static bool _fontTried = false;

  /// Whether the embedded Arabic font loaded (false → Helvetica fallback;
  /// Latin text still renders, Arabic glyphs would not).
  static bool get arabicFontEmbedded => _regular != null;

  static Future<void> _loadFonts() async {
    if (_fontTried) return;
    _fontTried = true;
    try {
      final ByteData regular = await rootBundle.load(
        'packages/sukoon_ui/assets/fonts/IBMPlexSansArabic-Regular.ttf',
      );
      final ByteData bold = await rootBundle.load(
        'packages/sukoon_ui/assets/fonts/IBMPlexSansArabic-Bold.ttf',
      );
      _regular = pw.Font.ttf(regular);
      _bold = pw.Font.ttf(bold);
    } catch (_) {
      // Asset unavailable (bare test / trimmed bundle): fall back calmly.
      _regular = null;
      _bold = null;
    }
  }

  /// Test hook: forget cached fonts so the next build reloads them.
  static void resetFontCacheForTest() {
    _regular = null;
    _bold = null;
    _fontTried = false;
  }

  static pw.ThemeData _theme() {
    final pw.Font base = _regular ?? pw.Font.helvetica();
    final pw.Font bold = _bold ?? pw.Font.helveticaBold();
    return pw.ThemeData.withFont(base: base, bold: bold);
  }

  static PdfColor _color(Color color) => PdfColor.fromInt(color.toARGB32());

  static PdfColor get _primary => _color(SukoonColors.lightPrimary);
  static PdfColor get _ink => _color(SukoonColors.lightInk);
  static PdfColor get _muted => _color(SukoonColors.lightMuted);
  static PdfColor get _seed => _color(SukoonColors.lightSeed);
  static PdfColor get _paper => _color(SukoonColors.lightBackground);
  static PdfColor get _container => _color(SukoonColors.lightPrimaryContainer);
  static PdfColor get _outline => _color(SukoonColors.lightOutlineVariant);

  /// فاتورة PDF — A4, RTL, itemised table + totals + notes.
  static Future<Uint8List> invoice(SukoonInvoice invoice) async {
    await _loadFonts();
    final pw.Document doc = pw.Document(
      title: 'فاتورة ${invoice.number}',
      author: invoice.seller,
    );
    final DateTime date = invoice.date ?? DateTime.now();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: _theme(),
        margin: const pw.EdgeInsets.all(36),
        build: (pw.Context context) => pw.Directionality(
          textDirection: pw.TextDirection.rtl,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: <pw.Widget>[
              _header(
                title: 'فاتورة',
                subtitle: 'رقم ${invoice.number} — ${sukoonArabicDate(date)}',
              ),
              pw.SizedBox(height: 18),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: <pw.Widget>[
                  pw.Expanded(
                    child: _party('من', invoice.seller, invoice.sellerDetail),
                  ),
                  pw.SizedBox(width: 16),
                  pw.Expanded(
                    child: _party('إلى', invoice.buyer, invoice.buyerDetail),
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
              _itemsTable(invoice),
              pw.SizedBox(height: 16),
              pw.Row(
                children: <pw.Widget>[
                  pw.Spacer(),
                  pw.SizedBox(width: 240, child: _totals(invoice)),
                ],
              ),
              if (invoice.notes != null) ...<pw.Widget>[
                pw.SizedBox(height: 22),
                pw.Container(
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    color: _paper,
                    borderRadius: pw.BorderRadius.circular(12),
                  ),
                  child: pw.Text(
                    invoice.notes!,
                    style: pw.TextStyle(color: _muted, fontSize: 10.5),
                  ),
                ),
              ],
              pw.Spacer(),
              _footer(),
            ],
          ),
        ),
      ),
    );
    return doc.save();
  }

  /// تقرير PDF — multi-page table report with repeating header row.
  static Future<Uint8List> report(SukoonReport report) async {
    await _loadFonts();
    final pw.Document doc = pw.Document(title: report.title);
    final DateTime date = report.generatedAt ?? DateTime.now();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: _theme(),
        margin: const pw.EdgeInsets.all(36),
        header: (pw.Context context) => pw.Directionality(
          textDirection: pw.TextDirection.rtl,
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 14),
            child: _header(
              title: report.title,
              subtitle: report.subtitle ?? 'أُنشئ في ${sukoonArabicDate(date)}',
            ),
          ),
        ),
        footer: (pw.Context context) => pw.Directionality(
          textDirection: pw.TextDirection.rtl,
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: <pw.Widget>[
              pw.Text(
                report.footer ?? 'سكون — Sukoon UI',
                style: pw.TextStyle(color: _muted, fontSize: 9),
              ),
              pw.Text(
                sukoonDocsArabicDigits(
                  'صفحة ${context.pageNumber} من ${context.pagesCount}',
                ),
                style: pw.TextStyle(color: _muted, fontSize: 9),
              ),
            ],
          ),
        ),
        build: (pw.Context context) => <pw.Widget>[
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: _reportTable(report),
          ),
        ],
      ),
    );
    return doc.save();
  }

  static pw.Widget _header({required String title, required String subtitle}) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: <pw.Widget>[
        // بذرة سكون الذهبية — the golden seed mark.
        pw.Container(
          width: 34,
          height: 34,
          decoration: pw.BoxDecoration(
            color: _primary,
            borderRadius: const pw.BorderRadius.only(
              topLeft: pw.Radius.circular(17),
              topRight: pw.Radius.circular(17),
              bottomLeft: pw.Radius.circular(17),
              bottomRight: pw.Radius.circular(5),
            ),
          ),
          child: pw.Center(
            child: pw.Container(
              width: 10,
              height: 10,
              decoration: pw.BoxDecoration(
                color: _seed,
                shape: pw.BoxShape.circle,
              ),
            ),
          ),
        ),
        pw.SizedBox(width: 12),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: <pw.Widget>[
            pw.Text(
              title,
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
            ),
            pw.Text(subtitle, style: pw.TextStyle(fontSize: 11, color: _muted)),
          ],
        ),
      ],
    );
  }

  static pw.Widget _party(String label, String name, String? detail) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: _paper,
        borderRadius: pw.BorderRadius.circular(14),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: <pw.Widget>[
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 10,
              color: _primary,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            name,
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: _ink,
            ),
          ),
          if (detail != null)
            pw.Text(detail, style: pw.TextStyle(fontSize: 10.5, color: _muted)),
        ],
      ),
    );
  }

  static pw.Widget _cell(
    String text, {
    bool bold = false,
    PdfColor? color,
    pw.TextAlign align = pw.TextAlign.right,
    double size = 11,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: size,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: color ?? _ink,
        ),
      ),
    );
  }

  static pw.Widget _itemsTable(SukoonInvoice invoice) {
    pw.TableRow row(List<pw.Widget> cells, {PdfColor? bg}) => pw.TableRow(
      decoration: bg == null ? null : pw.BoxDecoration(color: bg),
      children: cells,
    );
    return pw.Table(
      border: pw.TableBorder.all(color: _outline, width: 0.7),
      columnWidths: const <int, pw.TableColumnWidth>{
        0: pw.FlexColumnWidth(3),
        1: pw.FlexColumnWidth(1),
        2: pw.FlexColumnWidth(1.4),
        3: pw.FlexColumnWidth(1.4),
      },
      children: <pw.TableRow>[
        row(<pw.Widget>[
          _cell('البند', bold: true, color: PdfColors.white),
          _cell(
            'الكمية',
            bold: true,
            color: PdfColors.white,
            align: pw.TextAlign.center,
          ),
          _cell('سعر الوحدة', bold: true, color: PdfColors.white),
          _cell('الإجمالي', bold: true, color: PdfColors.white),
        ], bg: _primary),
        for (int i = 0; i < invoice.items.length; i++)
          row(<pw.Widget>[
            _cell(invoice.items[i].name),
            _cell(
              sukoonDocsArabicDigits(
                invoice.items[i].quantity % 1 == 0
                    ? '${invoice.items[i].quantity.toInt()}'
                    : '${invoice.items[i].quantity}',
              ),
              align: pw.TextAlign.center,
            ),
            _cell(
              sukoonMoney(
                invoice.items[i].unitPrice,
                currency: invoice.currency,
              ),
            ),
            _cell(
              sukoonMoney(invoice.items[i].total, currency: invoice.currency),
            ),
          ], bg: i.isOdd ? _paper : null),
      ],
    );
  }

  static pw.Widget _totals(SukoonInvoice invoice) {
    pw.Widget line(String label, double value, {bool strong = false}) {
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 3),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: <pw.Widget>[
            pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: strong ? 13 : 11,
                fontWeight: strong ? pw.FontWeight.bold : pw.FontWeight.normal,
                color: strong ? _primary : _muted,
              ),
            ),
            pw.Text(
              sukoonMoney(value, currency: invoice.currency),
              style: pw.TextStyle(
                fontSize: strong ? 13 : 11,
                fontWeight: strong ? pw.FontWeight.bold : pw.FontWeight.normal,
                color: strong ? _primary : _ink,
              ),
            ),
          ],
        ),
      );
    }

    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: _container,
        borderRadius: pw.BorderRadius.circular(14),
      ),
      child: pw.Column(
        children: <pw.Widget>[
          line('المجموع الفرعي', invoice.subtotal),
          if (invoice.discount > 0) line('الخصم', -invoice.discount),
          if (invoice.taxRate > 0)
            line(
              'ضريبة القيمة المضافة ${sukoonDocsArabicDigits('${(invoice.taxRate * 100).round()}٪')}',
              invoice.tax,
            ),
          pw.Divider(color: _outline),
          line('الإجمالي المستحق', invoice.total, strong: true),
        ],
      ),
    );
  }

  static pw.Widget _reportTable(SukoonReport report) {
    String formatCell(Object? value) {
      if (value == null) return '—';
      if (value is num) {
        return sukoonDocsArabicDigits(
          value % 1 == 0 ? '${value.toInt()}' : '$value',
        );
      }
      return '$value';
    }

    return pw.Table(
      border: pw.TableBorder.all(color: _outline, width: 0.7),
      children: <pw.TableRow>[
        pw.TableRow(
          decoration: pw.BoxDecoration(color: _primary),
          repeat: true,
          children: <pw.Widget>[
            for (final String column in report.columns)
              _cell(column, bold: true, color: PdfColors.white),
          ],
        ),
        for (int i = 0; i < report.rows.length; i++)
          pw.TableRow(
            decoration: i.isOdd ? pw.BoxDecoration(color: _paper) : null,
            children: <pw.Widget>[
              for (final Object? value in report.rows[i])
                _cell(formatCell(value)),
            ],
          ),
      ],
    );
  }

  static pw.Widget _footer() {
    return pw.Center(
      child: pw.Text(
        'أُنشئ بواسطة سكون — Sukoon UI',
        style: pw.TextStyle(fontSize: 9, color: _muted),
      ),
    );
  }
}
