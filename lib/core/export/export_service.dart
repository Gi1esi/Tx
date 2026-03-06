import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../features/transactions/domain/transaction.dart';

class ExportService {
  /// Export transactions as CSV and share
  Future<void> exportCsv(List<Transaction> transactions, String accountName) async {
    final buffer = StringBuffer();

    // Header
    buffer.writeln('Date,Description,Amount,Type,Account,Source');

    // Rows
    for (final tx in transactions) {
      final date   = _formatDate(tx.transactionDate);
      final desc   = _escapeCsv(tx.description);
      final amount = tx.amount.toStringAsFixed(2);
      final type   = tx.transactionType == TransactionType.credit ? 'Credit' : 'Debit';
      final source = tx.source == TransactionSource.manual ? 'Manual' : 'SMS';
      buffer.writeln('$date,$desc,$amount,$type,${_escapeCsv(accountName)},$source');
    }

    final file = await _writeTempFile('transactly_export.csv', buffer.toString());
    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'text/csv')],
      subject: 'Transactly Export — $accountName',
    );
  }

  /// Export transactions as PDF and share
  Future<void> exportPdf(List<Transaction> transactions, String accountName) async {
    final doc = pw.Document();

    // Load logo
    final logoData  = await rootBundle.load('assets/images/logo.png');
    final logoImage = pw.MemoryImage(logoData.buffer.asUint8List());

    // Split into pages of 30 rows each
    const rowsPerPage = 30;
    final pages = <List<Transaction>>[];
    for (var i = 0; i < transactions.length; i += rowsPerPage) {
      pages.add(transactions.sublist(
          i, (i + rowsPerPage).clamp(0, transactions.length)));
    }
    if (pages.isEmpty) pages.add([]);

    final headerStyle = pw.TextStyle(
      fontWeight: pw.FontWeight.bold,
      fontSize: 8,
      color: PdfColors.white,
    );
    final cellStyle = const pw.TextStyle(fontSize: 8);
    final mutedStyle = pw.TextStyle(fontSize: 8, color: PdfColors.grey600);
    final accentGreen = PdfColor.fromHex('#4CAF50');
    final accentRed   = PdfColor.fromHex('#F44336');
    final headerBg    = PdfColor.fromHex('#1A1A2E');

    for (var pageIndex = 0; pageIndex < pages.length; pageIndex++) {
      final rows = pages[pageIndex];
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (ctx) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Title
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        children: [
                          pw.Image(logoImage, width: 28, height: 28),
                          pw.SizedBox(width: 8),
                          pw.Text('Transactly',
                              style: pw.TextStyle(
                                  fontSize: 20,
                                  fontWeight: pw.FontWeight.bold)),
                        ],
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text('Transaction Export — $accountName',
                          style: pw.TextStyle(
                              fontSize: 11, color: PdfColors.grey600)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(_formatDate(DateTime.now()),
                          style: pw.TextStyle(
                              fontSize: 9, color: PdfColors.grey500)),
                      pw.Text(
                          'Page ${pageIndex + 1} of ${pages.length}',
                          style: pw.TextStyle(
                              fontSize: 9, color: PdfColors.grey500)),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 4),
              pw.Divider(color: PdfColors.grey300),
              pw.SizedBox(height: 8),

              // Summary on first page
              if (pageIndex == 0) ...[
                _buildSummary(transactions, accentGreen, accentRed),
                pw.SizedBox(height: 16),
              ],

              // Table
              pw.Table(
                columnWidths: {
                  0: const pw.FlexColumnWidth(1.8), // Date
                  1: const pw.FlexColumnWidth(4.0), // Description
                  2: const pw.FlexColumnWidth(1.8), // Amount
                  3: const pw.FlexColumnWidth(1.2), // Type
                  4: const pw.FlexColumnWidth(1.2), // Source
                },
                children: [
                  // Header row
                  pw.TableRow(
                    decoration: pw.BoxDecoration(color: headerBg),
                    children: [
                      _headerCell('Date',        headerStyle),
                      _headerCell('Description', headerStyle),
                      _headerCell('Amount',      headerStyle, align: pw.TextAlign.right),
                      _headerCell('Type',        headerStyle),
                      _headerCell('Source',      headerStyle),
                    ],
                  ),
                  // Data rows
                  ...rows.asMap().entries.map((entry) {
                    final i  = entry.key;
                    final tx = entry.value;
                    final isCredit = tx.transactionType == TransactionType.credit;
                    final rowBg    = i.isEven ? PdfColors.grey100 : PdfColors.white;
                    final amtColor = isCredit ? accentGreen : accentRed;
                    final amtText  = '${isCredit ? '+' : '-'}MWK ${tx.amount.toStringAsFixed(2)}';

                    return pw.TableRow(
                      decoration: pw.BoxDecoration(color: rowBg),
                      children: [
                        _cell(_formatDate(tx.transactionDate), cellStyle),
                        _cell(tx.description, cellStyle, maxLines: 2),
                        _cell(amtText,
                            pw.TextStyle(
                                fontSize: 8,
                                fontWeight: pw.FontWeight.bold,
                                color: amtColor),
                            align: pw.TextAlign.right),
                        _cell(isCredit ? 'Credit' : 'Debit', mutedStyle),
                        _cell(
                            tx.source == TransactionSource.manual
                                ? 'Manual'
                                : 'SMS',
                            mutedStyle),
                      ],
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
      );
    }

    final bytes = await doc.save();
    final file  = await _writeTempFileBytes('transactly_export.pdf', bytes);
    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/pdf')],
      subject: 'Transactly Export — $accountName',
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  pw.Widget _buildSummary(
    List<Transaction> txs,
    PdfColor green,
    PdfColor red,
  ) {
    final totalIn  = txs.where((t) => t.transactionType == TransactionType.credit)
        .fold(0.0, (s, t) => s + t.amount);
    final totalOut = txs.where((t) => t.transactionType == TransactionType.debit)
        .fold(0.0, (s, t) => s + t.amount);
    final net = totalIn - totalOut;

    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
        children: [
          _summaryItem('Total In',  'MWK ${totalIn.toStringAsFixed(2)}',  green),
          _summaryItem('Total Out', 'MWK ${totalOut.toStringAsFixed(2)}', red),
          _summaryItem('Net',       'MWK ${net.toStringAsFixed(2)}',
              net >= 0 ? green : red),
          _summaryItem('Transactions', '${txs.length}', PdfColors.grey700),
        ],
      ),
    );
  }

  pw.Widget _summaryItem(String label, String value, PdfColor color) =>
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text(label,
              style: pw.TextStyle(fontSize: 8, color: PdfColors.grey500)),
          pw.SizedBox(height: 2),
          pw.Text(value,
              style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                  color: color)),
        ],
      );

  pw.Widget _headerCell(String text, pw.TextStyle style,
      {pw.TextAlign align = pw.TextAlign.left}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        child: pw.Text(text, style: style, textAlign: align),
      );

  pw.Widget _cell(String text, pw.TextStyle style,
      {pw.TextAlign align = pw.TextAlign.left, int maxLines = 1}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: pw.Text(text,
            style: style,
            textAlign: align,
            maxLines: maxLines,
            overflow: pw.TextOverflow.clip),
      );

  String _formatDate(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  String _escapeCsv(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  Future<File> _writeTempFile(String name, String content) async {
    final dir  = await getTemporaryDirectory();
    final file = File('${dir.path}/$name');
    await file.writeAsString(content);
    return file;
  }

  Future<File> _writeTempFileBytes(String name, List<int> bytes) async {
    final dir  = await getTemporaryDirectory();
    final file = File('${dir.path}/$name');
    await file.writeAsBytes(bytes);
    return file;
  }
}