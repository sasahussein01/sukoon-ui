# Sukoon Docs — مستندات سكون

Optional documents adapter for **Sukoon UI v12**. One model, every
format: Arabic PDF invoices/reports (IBM Plex Sans Arabic embedded from
the `sukoon_ui` core assets), guarded print/share + in-app preview,
Excel workbooks with RTL sheets, Arabic-safe CSV, and zip packs.

**Contract:** generators return real bytes and never throw for ordinary
data; print/share return `false` when unavailable instead of crashing.

## Install

Optional monorepo package (`publish_to: none`); depend on it by path:

```yaml
dependencies:
  sukoon_ui:
    path: ../sukoon-ui-v12
  sukoon_docs:
    path: ../sukoon-ui-v12/packages/sukoon_docs
```

```dart
import 'package:sukoon_docs/sukoon_docs.dart';

final invoice = SukoonInvoice(
  number: 'INV-2026-001',
  seller: 'استوديو سكون',
  buyer: 'شركة النيل للتقنية',
  taxRate: 0.14,
  items: [SukoonInvoiceLine(name: 'تصميم واجهات', quantity: 1, unitPrice: 45000)],
);

final pdf = await SukoonPdf.invoice(invoice);      // Uint8List, real PDF
await SukoonPrint.sharePdf(pdf, filename: 'invoice.pdf');
final xlsx = SukoonExcel.invoice(invoice);          // workbook bytes
final csv = SukoonCsv.invoice(invoice);             // Arabic + UTF-8 BOM
final pack = SukoonZip.create({'فاتورة.pdf': pdf, 'فاتورة.xlsx': xlsx});
```

Preview inside the app with `SukoonPdfPreview(builder: () => SukoonPdf.invoice(invoice))`
(see `example/main.dart`).

> Version note: this package uses **`excel_community`** (maintained fork
> of `excel`), not `excel` itself. The original `excel` 4.0.6 pins
> `archive ^3.6.1` + `xml <7`, which cannot co-resolve with `sukoon_ui`
> (lottie → `archive ^4`) or `pdf >=3.13` (`xml ^7`). The fork's API is
> the same shape; you never import it directly.

## Platform setup

No AndroidManifest permissions or iOS plist keys are needed for
generation, printing, or sharing (the system print/share sheets handle
the rest). If you save files yourself, use your app's documents
directory — no storage permission required there.

## What's inside

| API | What it does |
|---|---|
| `SukoonInvoice` / `SukoonInvoiceLine` | Invoice model, computed subtotal/tax/total |
| `SukoonReport` | Titled table model for reports |
| `SukoonPdf.invoice` / `.report` | A4 RTL PDF, embedded Arabic font, Sukoon styling |
| `SukoonPrint.printPdf` / `.sharePdf` / `.isPrintingAvailable` | Guarded platform print/share |
| `SukoonPdfPreview` | In-app preview with print/share actions |
| `SukoonExcel.table` / `.report` / `.invoice` | `.xlsx` bytes, RTL sheet, styled header |
| `SukoonCsv.table` / `.report` / `.invoice` / `.parse` | Arabic CSV with BOM (opens cleanly in Excel) |
| `SukoonZip.create` / `.createText` / `.listNames` / `.extract` | Zip document packs, guarded reads |
| `sukoonMoney`, `sukoonArabicDate` | «١٬٢٥٠٫٥٠ ج.م», «٢٤ ديسمبر ٢٠٢٦» |
| `SukoonDocsDemo` | Ready invoice + sales report |

## Limits (honest)

- PDF templates are two (invoice, table report) — not a general
  document designer. Arabic shaping/RTL is handled by the `pdf`
  package with the embedded font; very complex mixed-direction text
  may still need visual checking.
- If the core font asset cannot be read (trimmed bundle), PDF falls
  back to Helvetica: Latin renders, Arabic glyphs do not.
  `SukoonPdf.arabicFontEmbedded` tells you which happened.
- Excel export is one styled sheet per call (no charts/formulas).
- Print/share need a real device/desktop session; in tests they are
  guarded to `false`.
