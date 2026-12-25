// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// تصدير Excel — .xlsx workbooks with Arabic RTL sheets and a Sukoon
// header row. Uses excel_community (maintained fork of `excel`): the
// original package pins archive 3.x / xml <7 and cannot resolve next to
// sukoon_ui + pdf. See pubspec.yaml.

import 'dart:typed_data';

import 'package:excel_community/excel_community.dart' as xl;
import 'package:sukoon_ui/sukoon_ui.dart';

import 'models.dart';

/// تصدير جداول وفواتير إلى Excel — returns workbook bytes, ready to
/// save/share. Never throws for ordinary data; empty input still yields
/// a valid workbook with a header row.
abstract final class SukoonExcel {
  static xl.CellValue _value(Object? value) {
    return switch (value) {
      null => xl.TextCellValue(''),
      final int v => xl.IntCellValue(v),
      final double v => xl.DoubleCellValue(v),
      final bool v => xl.BoolCellValue(v),
      final DateTime v => xl.DateCellValue(
        year: v.year,
        month: v.month,
        day: v.day,
      ),
      _ => xl.TextCellValue('$value'),
    };
  }

  static xl.CellStyle _headerStyle() => xl.CellStyle(
    bold: true,
    fontColorHex: xl.ExcelColor.white,
    backgroundColorHex: xl.ExcelColor.fromHexString(
      '#${SukoonColors.lightPrimary.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
    ),
    horizontalAlign:
        xl.HorizontalAlign.Center, // ignore: constant_identifier_names
  );

  /// جدول عام — one RTL sheet named [sheetName] (Arabic names fine,
  /// max 31 chars per the xlsx spec; longer names are trimmed).
  static Uint8List table({
    required List<String> columns,
    required List<List<Object?>> rows,
    String sheetName = 'بيانات سكون',
    bool rtl = true,
  }) {
    final xl.Excel excel = xl.Excel.createExcel();
    final String name = sheetName.length > 31
        ? sheetName.substring(0, 31)
        : sheetName;
    final xl.Sheet sheet = excel[name];
    // Remove the default empty sheet when we created a differently-named one.
    if (name != 'Sheet1' && excel.sheets.containsKey('Sheet1')) {
      excel.delete('Sheet1');
    }
    sheet.isRTL = rtl;
    sheet.appendRow(<xl.CellValue?>[
      for (final String column in columns) xl.TextCellValue(column),
    ]);
    for (int c = 0; c < columns.length; c++) {
      sheet
              .cell(xl.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0))
              .cellStyle =
          _headerStyle();
      sheet.setColumnWidth(c, 22);
    }
    for (final List<Object?> row in rows) {
      sheet.appendRow(<xl.CellValue?>[
        for (final Object? value in row) _value(value),
      ]);
    }
    return Uint8List.fromList(excel.encode() ?? const <int>[]);
  }

  /// تقرير كامل إلى Excel.
  static Uint8List report(SukoonReport report) =>
      table(columns: report.columns, rows: report.rows, sheetName: 'التقرير');

  /// فاتورة إلى Excel — item lines plus totals block under the table.
  static Uint8List invoice(SukoonInvoice invoice) {
    final List<List<Object?>> rows = <List<Object?>>[
      for (final SukoonInvoiceLine item in invoice.items)
        <Object?>[item.name, item.quantity, item.unitPrice, item.total],
      <Object?>[],
      <Object?>['المجموع الفرعي', null, null, invoice.subtotal],
      if (invoice.discount > 0)
        <Object?>['الخصم', null, null, -invoice.discount],
      if (invoice.taxRate > 0)
        <Object?>[
          'ضريبة القيمة المضافة ${(invoice.taxRate * 100).round()}٪',
          null,
          null,
          invoice.tax,
        ],
      <Object?>[
        'الإجمالي المستحق (${invoice.currency})',
        null,
        null,
        invoice.total,
      ],
    ];
    return table(
      columns: const <String>['البند', 'الكمية', 'سعر الوحدة', 'الإجمالي'],
      rows: rows,
      sheetName: 'فاتورة ${invoice.number}',
    );
  }
}
