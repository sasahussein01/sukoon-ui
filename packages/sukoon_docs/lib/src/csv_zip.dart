// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// CSV عربي + أرشيف Zip — CSV export that opens correctly in Excel with
// Arabic text (UTF-8 BOM), and zip bundling for document packs.

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart' as ar;
import 'package:csv/csv.dart' as csv_pkg;

import 'models.dart';

/// تصدير CSV — Arabic-safe: a UTF-8 BOM prefix makes Excel detect the
/// encoding instead of mangling Arabic into mojibake.
abstract final class SukoonCsv {
  /// UTF-8 byte-order mark.
  static const String bom = '\uFEFF';

  /// جدول إلى نص CSV (مع BOM افتراضيًا).
  static String table({
    required List<String> columns,
    required List<List<Object?>> rows,
    bool includeBom = true,
  }) {
    final String encoded = csv_pkg.Csv().encode(<List<dynamic>>[
      columns,
      for (final List<Object?> row in rows)
        <dynamic>[for (final Object? v in row) v ?? ''],
    ]);
    return includeBom ? '$bom$encoded' : encoded;
  }

  /// نفس الجدول كبايتات UTF-8 جاهزة للحفظ/المشاركة.
  static Uint8List tableBytes({
    required List<String> columns,
    required List<List<Object?>> rows,
  }) => Uint8List.fromList(utf8.encode(table(columns: columns, rows: rows)));

  /// تقرير إلى CSV.
  static String report(SukoonReport report) =>
      table(columns: report.columns, rows: report.rows);

  /// فاتورة إلى CSV — بنود ثم مجاميع.
  static String invoice(SukoonInvoice invoice) => table(
    columns: const <String>['البند', 'الكمية', 'سعر الوحدة', 'الإجمالي'],
    rows: <List<Object?>>[
      for (final SukoonInvoiceLine item in invoice.items)
        <Object?>[item.name, item.quantity, item.unitPrice, item.total],
      <Object?>['المجموع الفرعي', '', '', invoice.subtotal],
      if (invoice.taxRate > 0) <Object?>['الضريبة', '', '', invoice.tax],
      <Object?>['الإجمالي (${invoice.currency})', '', '', invoice.total],
    ],
  );

  /// قراءة CSV (للاستيراد/الاختبار) — BOM is stripped automatically.
  static List<List<dynamic>> parse(String text) {
    final String clean = text.startsWith(bom) ? text.substring(1) : text;
    if (clean.trim().isEmpty) return const <List<dynamic>>[];
    return csv_pkg.Csv().decode(clean);
  }
}

/// أرشيف Zip — bundle a document pack (PDF + Excel + CSV) into one file.
abstract final class SukoonZip {
  /// Creates a zip from `name → bytes`. Arabic file names are stored as
  /// UTF-8. Empty input yields a valid empty zip, never a crash.
  static Uint8List create(Map<String, List<int>> files) {
    final ar.Archive archive = ar.Archive();
    files.forEach((String name, List<int> bytes) {
      archive.addFile(ar.ArchiveFile(name, bytes.length, bytes));
    });
    return ar.ZipEncoder().encodeBytes(archive);
  }

  /// Convenience: zip text files (CSV/notes) as UTF-8.
  static Uint8List createText(Map<String, String> files) =>
      create(<String, List<int>>{
        for (final MapEntry<String, String> e in files.entries)
          e.key: utf8.encode(e.value),
      });

  /// أسماء الملفات داخل أرشيف — empty list for invalid/corrupt bytes
  /// (guarded: never throws).
  static List<String> listNames(List<int> zipBytes) {
    try {
      final ar.Archive archive = ar.ZipDecoder().decodeBytes(zipBytes);
      return <String>[
        for (final ar.ArchiveFile file in archive.files) file.name,
      ];
    } catch (_) {
      return const <String>[];
    }
  }

  /// استخراج ملف واحد بالاسم — null when missing/corrupt (guarded).
  static Uint8List? extract(List<int> zipBytes, String name) {
    try {
      final ar.Archive archive = ar.ZipDecoder().decodeBytes(zipBytes);
      for (final ar.ArchiveFile file in archive.files) {
        if (file.name == name && file.isFile) {
          return file.content;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
