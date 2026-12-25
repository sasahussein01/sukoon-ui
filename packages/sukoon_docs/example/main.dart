// Sukoon Docs — مثال كامل: فاتورة عربية تُعاين وتُطبع وتُشارك،
// مع تصدير Excel/CSV وحزمة Zip.
//
// Run inside a Flutter app that depends on sukoon_docs by path.

import 'dart:typed_data';

import 'package:sukoon_docs/sukoon_docs.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const SukoonDocsExample());

class SukoonDocsExample extends StatelessWidget {
  const SukoonDocsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: SukoonTheme.light(),
      darkTheme: SukoonTheme.dark(),
      home: const _DocsHome(),
    );
  }
}

class _DocsHome extends StatelessWidget {
  const _DocsHome();

  @override
  Widget build(BuildContext context) {
    final SukoonInvoice invoice = SukoonDocsDemo.invoice();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('مستندات سكون — فاتورة'),
          actions: <Widget>[
            IconButton(
              tooltip: 'مشاركة PDF',
              icon: const Icon(Icons.share_rounded),
              onPressed: () async {
                final Uint8List pdf = await SukoonPdf.invoice(invoice);
                await SukoonPrint.sharePdf(pdf, filename: 'invoice.pdf');
              },
            ),
            IconButton(
              tooltip: 'حزمة Zip (PDF + Excel + CSV)',
              icon: const Icon(Icons.folder_zip_rounded),
              onPressed: () async {
                final Uint8List pdf = await SukoonPdf.invoice(invoice);
                final Uint8List zip = SukoonZip.create(<String, List<int>>{
                  'فاتورة.pdf': pdf,
                  'فاتورة.xlsx': SukoonExcel.invoice(invoice),
                  'فاتورة.csv': SukoonCsv.tableBytes(
                    columns: const <String>['البند', 'الإجمالي'],
                    rows: <List<Object?>>[
                      for (final SukoonInvoiceLine item in invoice.items)
                        <Object?>[item.name, item.total],
                    ],
                  ),
                });
                // Hand `zip` to your saver/share sheet of choice.
                debugPrint('Zip pack: ${zip.length} bytes');
              },
            ),
          ],
        ),
        body: SukoonPdfPreview(
          builder: () => SukoonPdf.invoice(invoice),
          fileName: 'invoice-${invoice.number}.pdf',
        ),
      ),
    );
  }
}
