// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// نماذج المستندات — invoice / report / table data shared by every
// generator (PDF, Excel, CSV) so one model feeds all formats.

import 'package:sukoon_ui/sukoon_ui.dart';

/// One line of a [SukoonInvoice]: «تصميم واجهة × ٢».
@immutable
class SukoonInvoiceLine {
  const SukoonInvoiceLine({
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });

  final String name;
  final double quantity;
  final double unitPrice;

  double get total => quantity * unitPrice;
}

/// فاتورة — everything a Sukoon invoice template needs. Totals are
/// computed, never stored, so they cannot disagree with the items.
@immutable
class SukoonInvoice {
  const SukoonInvoice({
    required this.number,
    required this.seller,
    required this.buyer,
    required this.items,
    this.date,
    this.currency = 'ج.م',
    this.taxRate = 0,
    this.discount = 0,
    this.notes,
    this.sellerDetail,
    this.buyerDetail,
  });

  /// رقم الفاتورة, e.g. «INV-2026-001» or «١٢٣».
  final String number;

  /// اسم البائع / الشركة.
  final String seller;

  /// اسم العميل.
  final String buyer;

  final List<SukoonInvoiceLine> items;

  /// Defaults to today at generation time when null.
  final DateTime? date;

  /// عملة العرض — appended after amounts, e.g. «ج.م» / «ر.س» / «$».
  final String currency;

  /// ضريبة القيمة المضافة as a fraction (0.14 = ١٤٪). 0 hides the row.
  final double taxRate;

  /// خصم ثابت يُطرح قبل الضريبة.
  final double discount;

  final String? notes;

  /// سطر تفاصيل تحت اسم البائع (عنوان / رقم ضريبي…).
  final String? sellerDetail;

  /// سطر تفاصيل تحت اسم العميل.
  final String? buyerDetail;

  double get subtotal =>
      items.fold(0, (double sum, SukoonInvoiceLine i) => sum + i.total);

  double get taxable => (subtotal - discount).clamp(0, double.infinity);

  double get tax => taxable * taxRate;

  double get total => taxable + tax;
}

/// تقرير جدولي — a titled table for PDF reports / Excel / CSV.
@immutable
class SukoonReport {
  const SukoonReport({
    required this.title,
    required this.columns,
    required this.rows,
    this.subtitle,
    this.generatedAt,
    this.footer,
  });

  final String title;
  final String? subtitle;

  /// عناوين الأعمدة — Arabic headers welcome.
  final List<String> columns;

  /// صفوف البيانات؛ القيم نص/رقم/منطقي — formatted per generator.
  final List<List<Object?>> rows;

  final DateTime? generatedAt;
  final String? footer;
}

/// Formats money the calm Arabic way: «١٬٢٥٠٫٥٠ ج.م» (Arabic-Indic
/// digits, thousands separator). Set [arabicDigits] false for Latin.
String sukoonMoney(
  double amount, {
  String currency = 'ج.م',
  bool arabicDigits = true,
}) {
  final String fixed = amount.abs().toStringAsFixed(2);
  final List<String> parts = fixed.split('.');
  final StringBuffer grouped = StringBuffer();
  final String whole = parts[0];
  for (int i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) grouped.write(',');
    grouped.write(whole[i]);
  }
  String value = '${amount < 0 ? '-' : ''}$grouped.${parts[1]}';
  if (arabicDigits) value = sukoonDocsArabicDigits(value);
  return currency.isEmpty ? value : '$value $currency';
}

/// Latin digits → Arabic-Indic (٠١٢٣٤٥٦٧٨٩), '.' → '٫', ',' → '٬'.
String sukoonDocsArabicDigits(String input) {
  const List<String> digits = <String>[
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];
  final StringBuffer out = StringBuffer();
  for (final int rune in input.runes) {
    if (rune >= 0x30 && rune <= 0x39) {
      out.write(digits[rune - 0x30]);
    } else if (rune == 0x2E) {
      out.write('٫');
    } else if (rune == 0x2C) {
      out.write('٬');
    } else {
      out.writeCharCode(rune);
    }
  }
  return out.toString();
}

/// «٢٤ ديسمبر ٢٠٢٦» — Arabic month names, no intl locale data needed.
String sukoonArabicDate(DateTime date) {
  const List<String> months = <String>[
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];
  return sukoonDocsArabicDigits(
    '${date.day} ${months[date.month - 1]} ${date.year}',
  );
}

/// بيانات تجريبية — a ready invoice + report so examples/tests and a
/// first screen produce real documents before any backend exists.
abstract final class SukoonDocsDemo {
  static SukoonInvoice invoice({DateTime? date}) => SukoonInvoice(
    number: 'INV-2026-001',
    seller: 'استوديو سكون',
    sellerDetail: 'القاهرة، مصر — سجل تجاري ١٢٣٤٥',
    buyer: 'شركة النيل للتقنية',
    buyerDetail: 'القرية الذكية، الجيزة',
    date: date ?? DateTime(2026, 12, 24),
    taxRate: 0.14,
    items: const <SukoonInvoiceLine>[
      SukoonInvoiceLine(
        name: 'تصميم نظام واجهات سكون',
        quantity: 1,
        unitPrice: 45000,
      ),
      SukoonInvoiceLine(
        name: 'تطوير تطبيق Flutter',
        quantity: 2,
        unitPrice: 18000,
      ),
      SukoonInvoiceLine(name: 'دعم وصيانة شهرية', quantity: 3, unitPrice: 2500),
    ],
    notes: 'شكرًا لثقتكم — الدفع خلال ١٤ يومًا من تاريخ الفاتورة.',
  );

  static SukoonReport report({DateTime? date}) => SukoonReport(
    title: 'تقرير المبيعات الشهري',
    subtitle: 'ديسمبر ٢٠٢٦ — كل الفروع',
    generatedAt: date ?? DateTime(2026, 12, 24),
    columns: const <String>['الفرع', 'الطلبات', 'الإيراد (ج.م)', 'النمو'],
    rows: const <List<Object?>>[
      <Object?>['وسط البلد', 1240, 386500, '١٢٪'],
      <Object?>['مدينة نصر', 980, 274300, '٨٪'],
      <Object?>['المعادي', 760, 231900, '١٥٪'],
      <Object?>['الإسكندرية', 640, 178200, '٥٪'],
    ],
    footer: 'أُنشئ بواسطة سكون — Sukoon UI',
  );
}
