import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:printing/printing.dart';

import '../models/bill_detail.dart';
import '../models/company.dart';
import '../services/bill_pdf_service.dart';
import '../ui/app_theme.dart';

/// Full-screen PDF view of a bill: renders the generated statement with
/// zoom/pinch and printing, plus a share action for the PDF file.
class BillPdfScreen extends StatefulWidget {
  const BillPdfScreen({
    required this.bill,
    required this.company,
    required this.referenceNumber,
    super.key,
  });

  final BillDetail bill;
  final Company company;
  final String referenceNumber;

  @override
  State<BillPdfScreen> createState() => _BillPdfScreenState();
}

class _BillPdfScreenState extends State<BillPdfScreen> {
  final _pdfService = const BillPdfService();
  late final Future<Uint8List> _bytesFuture;

  @override
  void initState() {
    super.initState();
    _bytesFuture = _generate();
  }

  Future<Uint8List> _generate() async {
    final logoBytes = await _pdfService.loadCompanyLogoBytes(widget.company);
    return _pdfService.generate(
      bill: widget.bill,
      company: widget.company,
      referenceNumber: widget.referenceNumber,
      logoBytes: logoBytes,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Bill PDF')),
      body: FutureBuilder<Uint8List>(
        future: _bytesFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Could not generate the bill PDF. Please try again.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          final bytes = snapshot.data;
          if (bytes == null) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: AppColors.forest),
                  SizedBox(height: 16),
                  Text('Preparing PDF…'),
                ],
              ),
            );
          }
          return PdfPreview(
            build: (_) async => bytes,
            initialPageFormat: PdfPageFormat.a4,
            canChangePageFormat: false,
            canChangeOrientation: false,
            pdfFileName: billPdfFileName(
              widget.company,
              widget.referenceNumber,
            ),
          );
        },
      ),
    );
  }
}
