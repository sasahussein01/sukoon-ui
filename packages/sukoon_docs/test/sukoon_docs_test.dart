// Sukoon Docs tests — every generator must produce real bytes:
// PDF (%PDF header, >1 KB, Arabic font embedded when assets load),
// xlsx (zip signature), Arabic CSV round-trip, zip round-trip.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_docs/sukoon_docs.dart';

bool _startsWith(List<int> bytes, String prefix) =>
    bytes.length >= prefix.length &&
    String.fromCharCodes(bytes.sublist(0, prefix.length)) == prefix;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('models + formatting', () {
    test('invoice totals: subtotal, tax, total agree', () {
      final SukoonInvoice invoice = SukoonDocsDemo.invoice();
      expect(invoice.subtotal, 45000 + 36000 + 7500);
      expect(invoice.tax, closeTo(invoice.subtotal * 0.14, 0.001));
      expect(invoice.total, closeTo(invoice.subtotal * 1.14, 0.001));
    });

    test('Arabic money + date formatting', () {
      expect(sukoonMoney(1250.5), '١٬٢٥٠٫٥٠ ج.م');
      expect(sukoonMoney(99, currency: ''), '٩٩٫٠٠');
      expect(sukoonArabicDate(DateTime(2026, 12, 24)), '٢٤ ديسمبر ٢٠٢٦');
    });
  });

  group('SukoonPdf', () {
    test('invoice PDF is real: %PDF header and >1 KB', () async {
      final Uint8List bytes = await SukoonPdf.invoice(SukoonDocsDemo.invoice());
      expect(_startsWith(bytes, '%PDF'), isTrue);
      expect(bytes.length, greaterThan(1024));
      // IBM Plex Sans Arabic from sukoon_ui assets really embedded.
      expect(SukoonPdf.arabicFontEmbedded, isTrue);
    });

    test('report PDF is real and multi-row safe', () async {
      final SukoonReport big = SukoonReport(
        title: 'تقرير كبير',
        columns: const <String>['الاسم', 'القيمة'],
        rows: <List<Object?>>[
          for (int i = 0; i < 120; i++) <Object?>['صف $i', i * 10],
        ],
      );
      final Uint8List bytes = await SukoonPdf.report(big);
      expect(_startsWith(bytes, '%PDF'), isTrue);
      expect(bytes.length, greaterThan(1024));
    });

    test('empty invoice still produces a valid PDF', () async {
      final Uint8List bytes = await SukoonPdf.invoice(
        const SukoonInvoice(
          number: '0',
          seller: 'بائع',
          buyer: 'مشتري',
          items: <SukoonInvoiceLine>[],
        ),
      );
      expect(_startsWith(bytes, '%PDF'), isTrue);
    });
  });

  group('SukoonExcel', () {
    test('report workbook bytes are a real xlsx (zip signature)', () {
      final Uint8List bytes = SukoonExcel.report(SukoonDocsDemo.report());
      expect(bytes.length, greaterThan(1024));
      // xlsx is a zip container: PK\x03\x04
      expect(bytes.sublist(0, 2), <int>[0x50, 0x4B]);
      expect(SukoonZip.listNames(bytes), contains('[Content_Types].xml'));
    });

    test('invoice workbook generates', () {
      final Uint8List bytes = SukoonExcel.invoice(SukoonDocsDemo.invoice());
      expect(bytes.sublist(0, 2), <int>[0x50, 0x4B]);
    });
  });

  group('SukoonCsv', () {
    test('Arabic CSV carries BOM and round-trips', () {
      final String csv = SukoonCsv.report(SukoonDocsDemo.report());
      expect(csv.startsWith(SukoonCsv.bom), isTrue);
      expect(csv, contains('وسط البلد'));
      final List<List<dynamic>> parsed = SukoonCsv.parse(csv);
      expect(parsed.first.first, 'الفرع');
      expect(parsed.length, 5); // header + 4 rows
    });

    test('quoting survives commas and quotes in Arabic text', () {
      final String csv = SukoonCsv.table(
        columns: const <String>['الاسم'],
        rows: const <List<Object?>>[
          <Object?>['قهوة، شاي "خاص"'],
        ],
      );
      expect(SukoonCsv.parse(csv)[1].first, 'قهوة، شاي "خاص"');
    });

    test('bytes are valid UTF-8 with BOM bytes', () {
      final Uint8List bytes = SukoonCsv.tableBytes(
        columns: const <String>['أ'],
        rows: const <List<Object?>>[
          <Object?>['ب'],
        ],
      );
      expect(bytes.sublist(0, 3), <int>[0xEF, 0xBB, 0xBF]);
      expect(utf8.decode(bytes), contains('ب'));
    });
  });

  group('SukoonZip', () {
    test('create → list → extract round-trip with Arabic names', () {
      final Uint8List zip = SukoonZip.create(<String, List<int>>{
        'فاتورة.pdf': <int>[1, 2, 3],
        'تقرير.csv': utf8.encode('أ,ب'),
      });
      expect(zip.sublist(0, 2), <int>[0x50, 0x4B]);
      expect(
        SukoonZip.listNames(zip),
        containsAll(<String>['فاتورة.pdf', 'تقرير.csv']),
      );
      expect(SukoonZip.extract(zip, 'فاتورة.pdf'), <int>[1, 2, 3]);
      expect(SukoonZip.extract(zip, 'غير-موجود'), isNull);
    });

    test('corrupt bytes are guarded, empty zip is valid', () {
      expect(SukoonZip.listNames(<int>[9, 9, 9]), isEmpty);
      expect(SukoonZip.extract(<int>[9, 9], 'x'), isNull);
      final Uint8List empty = SukoonZip.create(const <String, List<int>>{});
      expect(SukoonZip.listNames(empty), isEmpty);
    });
  });

  group('SukoonPrint guards', () {
    test('empty bytes never reach the platform', () async {
      expect(await SukoonPrint.printPdf(Uint8List(0)), isFalse);
      expect(await SukoonPrint.sharePdf(Uint8List(0)), isFalse);
    });
  });
}
