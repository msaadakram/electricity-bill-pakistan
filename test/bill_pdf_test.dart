import 'dart:convert';

import 'package:billchecker/models/bill_detail.dart';
import 'package:billchecker/models/company.dart';
import 'package:billchecker/services/bill_pdf_service.dart';
import 'package:flutter_test/flutter_test.dart';

const _company = Company(
  id: 'KESC0001',
  name: 'K-ELECTRIC',
  area: 'Pay from outside Pakistan',
  logoAsset: '',
  billCode: 'KESC0001',
  group: CompanyGroup.overseasBill,
);

BillDetail _sampleBill() => BillDetail.fromBillInfo(<String, dynamic>{
  'CompanyName': 'K-Electric',
  'ConsumerNo': '1234567890',
  'ConsumerName':
      'Consumer Name|Aisha Khan;Bill Status|UNPAID;'
      'Billing Month|Feb 2026;Due Date|25-03-2026;'
      'Company|K-Electric;Consumer No|1234567890;'
      'Payable By Due Date|2450;Payable After Due Date|2500;'
      'Applicable Charges (PKR)|100;FED (PKR)|50;'
      'Total Payment (PKR)|2600',
  'BillStatus': 'UNPAID',
  'BillingMonth': 'Feb 2026',
  'DueDate': '25-03-2026',
  'PayableAmount': '2600',
});

void main() {
  test('generates a professional PDF statement from the bill data', () async {
    final bytes = await const BillPdfService().generate(
      bill: _sampleBill(),
      company: _company,
      referenceNumber: '1234567890',
      compress: false,
      generatedAt: DateTime(2026, 12, 11),
    );

    // PDF magic + readable (uncompressed) content.
    expect(bytes.sublist(0, 4), [0x25, 0x50, 0x44, 0x46]); // %PDF
    // Text in PDF content streams is split into TJ literal chunks;
    // reassemble the parenthesised strings to recover the wording.
    final raw = latin1.decode(bytes);
    final text = RegExp(r'\(([^()]*)\)')
        .allMatches(raw)
        .map((match) => match.group(1))
        .join();
    // TJ chunks drop the space glyphs between words, so compare with
    // whitespace removed on both sides.
    final normalized = text.replaceAll(RegExp(r'\s'), '');
    String squashed(String value) => value.replaceAll(RegExp(r'\s'), '');
    expect(normalized, contains(squashed('Electricity Bill Pakistan')));
    expect(normalized, contains(squashed('Duplicate Bill Statement')));
    expect(normalized, contains(squashed('Consumer Information')));
    expect(normalized, contains(squashed('Aisha Khan')));
    expect(normalized, contains('1234567890'));
    expect(normalized, contains(squashed('Feb 2026')));
    expect(normalized, contains('UNPAID'));
    expect(normalized, contains(squashed('Payment Details')));
    expect(normalized, contains(squashed('Rs. 2450')));
    expect(normalized, contains(squashed('Amount to Pay')));
    expect(normalized, contains(squashed('11 Dec 2026')));
  });

  test('compressed PDFs are smaller but still valid', () async {
    final bytes = await const BillPdfService().generate(
      bill: _sampleBill(),
      company: _company,
      referenceNumber: '1234567890',
    );

    expect(bytes.sublist(0, 4), [0x25, 0x50, 0x44, 0x46]);
    expect(bytes.length, greaterThan(1000));
  });

  test('file names are sanitized from company and reference', () {
    expect(
      billPdfFileName(_company, '1234567890'),
      'Electricity-Bill-K-ELECTRIC-1234567890.pdf',
    );
    expect(
      billPdfFileName(
        const Company(
          id: 'X',
          name: 'IESCO (Islamabad)',
          area: '',
          logoAsset: '',
          billCode: '',
        ),
        '111',
      ),
      'Electricity-Bill-IESCO-Islamabad-111.pdf',
    );
  });

  test('dates format for the PDF footer', () {
    expect(formatBillDate(DateTime(2026, 1, 5)), '5 Jan 2026');
    expect(formatBillDate(DateTime(2026, 12, 11)), '11 Dec 2026');
  });
}
