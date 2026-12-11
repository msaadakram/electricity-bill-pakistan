import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/bill_detail.dart';
import '../models/company.dart';

/// Builds a professional, print-ready PDF statement from structured bill
/// data (the HBLPay inquiry response shown on the Bill Details screen),
/// mirroring that screen's sections: consumer information, payment
/// details and the highlighted amount to pay.
class BillPdfService {
  const BillPdfService();

  static const _forest = PdfColor.fromInt(0xFF093E22);
  static const _ink = PdfColor.fromInt(0xFF0A2D16);
  static const _primaryText = PdfColor.fromInt(0xFF177245);
  static const _muted = PdfColor.fromInt(0xFF336F52);
  static const _pale = PdfColor.fromInt(0xFFDEF5E3);
  static const _warning = PdfColor.fromInt(0xFF9C4F00);
  static const _danger = PdfColor.fromInt(0xFFB71C1C);
  static const _success = PdfColor.fromInt(0xFF116335);

  static final _regular = pw.Font.helvetica();
  static final _bold = pw.Font.helveticaBold();

  /// Loads the company's bundled logo for the PDF header, if it has one.
  Future<Uint8List?> loadCompanyLogoBytes(Company company) async {
    if (company.logoAsset.isEmpty) {
      return null;
    }
    try {
      final data = await rootBundle.load(company.logoAsset);
      return data.buffer.asUint8List();
    } on Object {
      return null;
    }
  }

  Future<Uint8List> generate({
    required BillDetail bill,
    required Company company,
    required String referenceNumber,
    Uint8List? logoBytes,
    bool compress = true,
    DateTime? generatedAt,
  }) async {
    final document = pw.Document(
      title: 'Electricity Bill - ${bill.company}',
      author: 'Electricity Bill Pakistan',
      creator: 'Electricity Bill Pakistan',
      subject: 'Duplicate electricity bill statement',
      compress: compress,
    );

    final statusColor = switch (bill.statusKind) {
      BillStatusKind.unpaid => _warning,
      BillStatusKind.paid => _success,
      BillStatusKind.blocked => _danger,
      BillStatusKind.other => _primaryText,
    };

    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _header(company, logoBytes),
            pw.SizedBox(height: 20),
            _sectionTitle('Consumer Information'),
            _row('Company', bill.company),
            _row('Consumer Name', bill.consumerName),
            _row('Reference No', bill.consumerNumber),
            _row('Billing Month', bill.billingMonth),
            _row('Due Date', bill.dueDate),
            _row('Bill Status', bill.statusLabel, valueColor: statusColor),
            pw.SizedBox(height: 18),
            _sectionTitle('Payment Details'),
            _row('Payable Before Due Date', _rupees(bill.payableBeforeDueDate)),
            _row('Payable After Due Date', _rupees(bill.payableAfterDueDate)),
            _row(
              'Applicable Charges (PKR)',
              bill.applicableCharges.isEmpty ? 'N/A' : bill.applicableCharges,
            ),
            _row(
              'FED (PKR)',
              bill.fedPayment.isEmpty ? 'N/A' : 'Rs ${bill.fedPayment}',
            ),
            pw.SizedBox(height: 14),
            _totalBar(bill),
            pw.SizedBox(height: 14),
            _referenceNote(company, bill),
            pw.Spacer(),
            _footer(referenceNumber, generatedAt ?? DateTime.now()),
          ],
        ),
      ),
    );

    return document.save();
  }

  pw.Widget _header(Company company, Uint8List? logoBytes) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(18),
      decoration: pw.BoxDecoration(
        color: _forest,
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Row(
        children: [
          if (logoBytes != null) ...[
            pw.Container(
              width: 44,
              height: 44,
              decoration: const pw.BoxDecoration(
                color: PdfColors.white,
                shape: pw.BoxShape.circle,
              ),
              padding: const pw.EdgeInsets.all(4),
              child: pw.Image(pw.MemoryImage(logoBytes)),
            ),
            pw.SizedBox(width: 12),
          ],
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Electricity Bill Pakistan',
                  style: pw.TextStyle(
                    font: _bold,
                    fontSize: 17,
                    color: PdfColors.white,
                  ),
                ),
                pw.SizedBox(height: 3),
                pw.Text(
                  'Duplicate Bill Statement',
                  style: pw.TextStyle(
                    font: _regular,
                    fontSize: 10.5,
                    color: PdfColors.white,
                  ),
                ),
              ],
            ),
          ),
          pw.Text(
            company.name,
            style: pw.TextStyle(
              font: _bold,
              fontSize: 12,
              color: PdfColors.white,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _sectionTitle(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Text(
        text,
        style: pw.TextStyle(font: _bold, fontSize: 14, color: _ink),
      ),
    );
  }

  pw.Widget _row(String label, String value, {PdfColor? valueColor}) {
    return pw.Column(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 5),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                flex: 2,
                child: pw.Text(
                  label,
                  style: pw.TextStyle(
                    font: _regular,
                    fontSize: 11,
                    color: _muted,
                  ),
                ),
              ),
              pw.Expanded(
                flex: 3,
                child: pw.Text(
                  value,
                  style: pw.TextStyle(
                    font: _bold,
                    fontSize: 11.5,
                    color: valueColor ?? _ink,
                  ),
                ),
              ),
            ],
          ),
        ),
        pw.Divider(color: PdfColor.fromInt(0xFFD8EBDD), thickness: 0.7),
      ],
    );
  }

  pw.Widget _totalBar(BillDetail bill) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: pw.BoxDecoration(
        color: _ink,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        children: [
          pw.Expanded(
            child: pw.Text(
              'Amount to Pay',
              style: pw.TextStyle(
                font: _bold,
                fontSize: 13,
                color: PdfColors.white,
              ),
            ),
          ),
          pw.Text(
            _rupees(bill.totalPayable),
            style: pw.TextStyle(
              font: _bold,
              fontSize: 15,
              color: PdfColors.white,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _referenceNote(Company company, BillDetail bill) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: _pale,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Text(
        'Reference number used: ${company.name} - ${bill.consumerNumber}',
        style: pw.TextStyle(font: _regular, fontSize: 10.5, color: _forest),
      ),
    );
  }

  pw.Widget _footer(String referenceNumber, DateTime generatedAt) {
    return pw.Column(
      children: [
        pw.Divider(color: PdfColor.fromInt(0xFFD8EBDD), thickness: 0.7),
        pw.SizedBox(height: 8),
        pw.Text(
          'Generated by Electricity Bill Pakistan on '
          '${formatBillDate(generatedAt)} - Reference: $referenceNumber',
          style: pw.TextStyle(font: _regular, fontSize: 9, color: _muted),
        ),
        pw.SizedBox(height: 3),
        pw.Text(
          'This is a computer-generated duplicate bill statement for '
          'convenience. Please verify the amount from your official '
          'utility bill before making any payment.',
          style: pw.TextStyle(font: _regular, fontSize: 8.5, color: _muted),
        ),
      ],
    );
  }

  static String _rupees(String value) => value.isEmpty ? 'N/A' : 'Rs. $value';
}

/// Formats a date like `11 Dec 2026` for the PDF footer/generated line.
String formatBillDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

/// Download/share file name for a bill PDF, e.g.
/// `Electricity-Bill-K-ELECTRIC-123456789012.pdf`.
String billPdfFileName(Company company, String referenceNumber) {
  final companyPart = company.name.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-');
  final trimmed = companyPart.replaceAll(RegExp(r'^-+|-+$'), '');
  return 'Electricity-Bill-$trimmed-$referenceNumber.pdf';
}
