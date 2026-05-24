import 'dart:io';

import 'package:csv/csv.dart';
import 'package:file_saver/file_saver.dart';
import 'package:finguard/models/transaction_item.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class ExportService {
  Future<void> exportCsv(List<TransactionItem> transactions) async {
    final data = [
      ['Date', 'Type', 'Category', 'Amount', 'Note'],
      ...transactions.map((t) => [t.date.toIso8601String(), t.type.name, t.category.name, t.amount, t.note]),
    ];
    final csv = const ListToCsvConverter().convert(data);
    await FileSaver.instance.saveFile(name: 'finguard_transactions', bytes: csv.codeUnits, ext: 'csv', mimeType: MimeType.csv);
  }

  Future<void> exportPdf(List<TransactionItem> transactions) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text('FinGuard Transactions', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 12),
          ...transactions.map((t) => pw.Text('${t.date.toLocal()} | ${t.category.name} | ${t.amount.toStringAsFixed(2)}')),
        ],
      ),
    );

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/finguard_transactions.pdf');
    await file.writeAsBytes(await pdf.save());
    await FileSaver.instance.saveFile(name: 'finguard_transactions', bytes: await file.readAsBytes(), ext: 'pdf', mimeType: MimeType.pdf);
  }
}
