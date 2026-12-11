import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../models/bill_detail.dart';
import '../models/company.dart';
import '../services/bill_api_service.dart';
import '../services/bill_pdf_service.dart';
import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../ui/motion.dart';
import 'bill_pdf_screen.dart';
import 'bill_web_view_screen.dart';

/// Shows the bill information returned by the bill inquiry service.
///
/// Mirrors the original `BillDetailActivity`: a loading state, an error state
/// that offers the remote payment page as a fallback, and two cards with the
/// consumer and payment details.
class BillDetailScreen extends StatefulWidget {
  const BillDetailScreen({
    required this.company,
    required this.referenceNumber,
    required this.fallbackUri,
    this.fetcher = const BillApiService(),
    this.onBillLoaded,
    super.key,
  });

  final Company company;
  final String referenceNumber;
  final Uri fallbackUri;
  final BillFetcher fetcher;

  /// Invoked once per successful load (including retries) so the caller can
  /// remember the reference number. Failed lookups never trigger it, so
  /// mistyped numbers do not pollute the saved history.
  final VoidCallback? onBillLoaded;

  @override
  State<BillDetailScreen> createState() => _BillDetailScreenState();
}

class _BillDetailScreenState extends State<BillDetailScreen> {
  final _pdfService = const BillPdfService();
  BillInquiryResult? _result;
  bool _loading = true;

  Future<Uint8List> _generatePdfBytes(BillDetail bill) async {
    final logoBytes = await _pdfService.loadCompanyLogoBytes(widget.company);
    return _pdfService.generate(
      bill: bill,
      company: widget.company,
      referenceNumber: widget.referenceNumber,
      logoBytes: logoBytes,
    );
  }

  void _openPdfPreview(BillDetail bill) {
    Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (context) => BillPdfScreen(
          bill: bill,
          company: widget.company,
          referenceNumber: widget.referenceNumber,
        ),
      ),
    );
  }

  Future<void> _sharePdf(BillDetail bill) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final bytes = await _generatePdfBytes(bill);
      await Printing.sharePdf(
        bytes: bytes,
        filename: billPdfFileName(widget.company, widget.referenceNumber),
      );
    } on Object {
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Could not share the PDF.')),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadBill();
  }

  Future<void> _loadBill() async {
    setState(() => _loading = true);

    BillInquiryResult result;
    try {
      result = await widget.fetcher.fetchBill(
        companyCode: widget.company.id,
        referenceNumber: widget.referenceNumber,
      );
    } on Object {
      result = const BillInquiryFailure('Failed to load bill');
    }

    if (!mounted) {
      return;
    }
    setState(() {
      _result = result;
      _loading = false;
    });
    if (result is BillInquirySuccess) {
      widget.onBillLoaded?.call();
    }
  }

  Future<void> _openPaymentPage() async {
    await Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (context) => BillWebViewScreen(
          company: widget.company,
          uri: widget.fallbackUri,
          referenceNumber: widget.referenceNumber,
          onPageLoadedSuccessfully: widget.onBillLoaded,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final bill = result is BillInquirySuccess ? result.bill : null;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail'),
        actions: [
          if (bill != null)
            IconButton(
              tooltip: 'View bill as PDF',
              icon: const Icon(Icons.picture_as_pdf_outlined),
              onPressed: () => _openPdfPreview(bill),
            ),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) {
      return const _LoadingView();
    }

    final result = _result;
    if (result is BillInquiryFailure) {
      return _ErrorView(
        message: result.message,
        onRetry: _loadBill,
        onOpenPaymentPage: _openPaymentPage,
      );
    }
    if (result is! BillInquirySuccess) {
      return const _LoadingView();
    }

    return _BillContent(
      bill: result.bill,
      company: widget.company,
      onViewPdf: () => _openPdfPreview(result.bill),
      onSharePdf: () => unawaited(_sharePdf(result.bill)),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.forest),
          const SizedBox(height: 16),
          Text(
            'Please wait…',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: AppColors.deepForest),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.onRetry,
    required this.onOpenPaymentPage,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onOpenPaymentPage;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: AppColors.pale,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 44,
                color: AppColors.danger,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                PillButton(
                  label: 'Payment page',
                  icon: Icons.open_in_new_rounded,
                  variant: PillVariant.outline,
                  onPressed: onOpenPaymentPage,
                ),
                PillButton(
                  label: 'Try again',
                  icon: Icons.refresh_rounded,
                  onPressed: onRetry,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BillContent extends StatelessWidget {
  const _BillContent({
    required this.bill,
    required this.company,
    required this.onViewPdf,
    required this.onSharePdf,
  });

  final BillDetail bill;
  final Company company;
  final VoidCallback onViewPdf;
  final VoidCallback onSharePdf;

  Color _statusColor(BillStatusKind kind) => switch (kind) {
    // Token instead of a duplicated hex literal: the warning token now
    // passes AA on its tint (the old #F57C00 was 2.4:1).
    BillStatusKind.unpaid => AppColors.warning,
    BillStatusKind.paid => AppColors.success,
    BillStatusKind.blocked => AppColors.danger,
    BillStatusKind.other => AppColors.primaryDark,
  };

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
      children: [
        const FadeSlideIn(
          child: Eyebrow('Step 03 · Your bill', color: AppColors.deepForest),
        ),
        const SizedBox(height: 10),
        FadeSlideIn(
          delay: const Duration(milliseconds: 60),
          child: Text(
            'Bill Details',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        const SizedBox(height: 16),
        FadeSlideIn(
          delay: const Duration(milliseconds: 120),
          child: SoftCard(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailText(
                  bill.company,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                  icon: Icons.business_rounded,
                ),
                const SizedBox(height: 8),
                _DetailText(
                  bill.consumerName,
                  fontSize: 15,
                  color: AppColors.forest,
                  icon: Icons.person_outline_rounded,
                ),
                const SizedBox(height: 8),
                _DetailText(
                  'Reference No: ${bill.consumerNumber}',
                  fontSize: 14,
                  color: AppColors.muted,
                  icon: Icons.confirmation_number_outlined,
                ),
                const SizedBox(height: 8),
                _DetailText(
                  'Billing Month: ${bill.billingMonth}',
                  fontSize: 14,
                  color: AppColors.muted,
                  icon: Icons.calendar_month_outlined,
                ),
                const SizedBox(height: 8),
                _DetailText(
                  'Due Date: ${bill.dueDate}',
                  fontSize: 14,
                  color: AppColors.muted,
                  icon: Icons.event_outlined,
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: _statusColor(bill.statusKind)
                          .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                    ),
                    child: Text(
                      bill.statusLabel,
                      style: TextStyle(
                        color: _statusColor(bill.statusKind),
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        FadeSlideIn(
          delay: const Duration(milliseconds: 190),
          child: SoftCard(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Payment Details',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                _DetailText(
                  'Payable Before Due Date: ${_rupees(bill.payableBeforeDueDate)}',
                ),
                const SizedBox(height: 8),
                _DetailText(
                  'Payable After Due Date: ${_rupees(bill.payableAfterDueDate)}',
                ),
                const SizedBox(height: 8),
                _DetailText(
                  'Applicable Charges (PKR): ${bill.applicableCharges.isEmpty ? 'N/A' : bill.applicableCharges}'
                  '\nFed Payment: ${bill.fedPayment.isEmpty ? 'N/A' : 'Rs ${bill.fedPayment}'}',
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                  ),
                  child: Text(
                    'Amount to Pay: ${_rupees(bill.totalPayable)}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        FadeSlideIn(
          delay: const Duration(milliseconds: 260),
          child: SoftCard(
            color: AppColors.pale,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.forest,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Reference number used',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${company.name} • ${bill.consumerNumber}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        FadeSlideIn(
          delay: const Duration(milliseconds: 330),
          child: Row(
            children: [
              Expanded(
                child: PillButton(
                  label: 'View PDF',
                  icon: Icons.picture_as_pdf_outlined,
                  expand: true,
                  onPressed: onViewPdf,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PillButton(
                  label: 'Share PDF',
                  icon: Icons.share_outlined,
                  variant: PillVariant.outline,
                  expand: true,
                  onPressed: onSharePdf,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _rupees(String value) => value.isEmpty ? 'N/A' : 'Rs. $value';
}

class _DetailText extends StatelessWidget {
  const _DetailText(
    this.text, {
    this.fontSize = 14,
    this.color = AppColors.forest,
    this.fontWeight = FontWeight.w500,
    this.icon,
  });

  final String text;
  final double fontSize;
  final Color color;
  final FontWeight fontWeight;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final textWidget = Text(
      text,
      style: TextStyle(
        fontFamily: AppTheme.bodyFont,
        fontSize: fontSize,
        color: color,
        fontWeight: fontWeight,
        height: 1.4,
      ),
    );

    if (icon == null) {
      return textWidget;
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 10),
        Expanded(child: textWidget),
      ],
    );
  }
}
