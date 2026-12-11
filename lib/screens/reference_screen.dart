import 'dart:async';

import 'package:flutter/material.dart';

import '../models/company.dart';
import '../services/bill_api_service.dart';
import '../services/bill_history_service.dart';
import '../services/bill_service.dart';
import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../ui/motion.dart';
import 'bill_detail_screen.dart';
import 'bill_web_view_screen.dart';

class ReferenceScreen extends StatefulWidget {
  const ReferenceScreen({
    required this.company,
    this.billFetcher = const BillApiService(),
    super.key,
  });

  final Company company;
  final BillFetcher billFetcher;

  @override
  State<ReferenceScreen> createState() => _ReferenceScreenState();
}

class _ReferenceScreenState extends State<ReferenceScreen> {
  final _referenceController = TextEditingController();
  final _historyService = BillHistoryService();
  String _category = 'Domestic';
  bool _saving = false;

  /// LESCO is the exception in the original app: its bill page takes an
  /// Urban/Rural flag instead of Domestic/Industrial, and the button reads
  /// "Get Bill" rather than "Get Duplicate Bill".
  bool get _isLesco =>
      widget.company.id == 'LESCO001' && widget.company.isPakistan;

  @override
  void initState() {
    super.initState();
    if (_isLesco) {
      _category = 'U';
    }
    // Deliberately start empty: the sample reference is shown as a hint
    // only. Prefilling it as real input meant one tap submitted a sample
    // (potentially real) consumer's reference number.
    _loadLastReference();
  }

  Future<void> _rememberReference(String reference) async {
    try {
      await _historyService.save(widget.company.historyKey, reference);
    } on Object {
      // Losing the history entry must not block or break the bill flow.
    }
  }

  Future<void> _loadLastReference() async {
    final initial = _referenceController.text;
    final List<String> history;
    try {
      history = await _historyService.load(widget.company.historyKey);
    } on Object {
      return;
    }
    if (!mounted || history.isEmpty) {
      return;
    }
    // Don't overwrite anything the user typed while the history was loading.
    if (_referenceController.text != initial) {
      return;
    }
    _referenceController.text = history.first;
  }

  @override
  void dispose() {
    _referenceController.dispose();
    super.dispose();
  }

  Future<void> _showHistory() async {
    final List<String> history;
    try {
      history = await _historyService.load(widget.company.historyKey);
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not load saved reference numbers.'),
          ),
        );
      }
      return;
    }
    if (!mounted) {
      return;
    }
    if (history.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No saved reference numbers yet.')),
      );
      return;
    }

    var items = history;
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: 12),
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 10),
                child: Text(
                  'Saved reference numbers',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 4, 20, 16),
                  child: Text('No saved reference numbers yet.'),
                )
              else
                ...items.map(
                  (reference) => ListTile(
                    leading: const Icon(Icons.history_rounded),
                    title: Text(reference),
                    trailing: IconButton(
                      tooltip: 'Delete saved reference number',
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () async {
                        await _historyService.remove(
                          widget.company.historyKey,
                          reference,
                        );
                        if (!mounted) {
                          return;
                        }
                        setSheetState(() {
                          items = items
                              .where((entry) => entry != reference)
                              .toList(growable: false);
                        });
                      },
                    ),
                    onTap: () => Navigator.of(context).pop(reference),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (selected != null && mounted) {
      _referenceController.text = selected;
    }
  }

  Future<void> _getBill() async {
    if (_saving) {
      return;
    }
    // Reference numbers are often copied from bills with grouping spaces
    // or dashes (e.g. "1234-5678-9012"); strip those separators so the
    // digits-only validation, history and bill lookup all see the plain
    // number the utilities expect.
    final reference = _referenceController.text.trim().replaceAll(
      RegExp(r'[\s-]'),
      '',
    );
    if (reference.length < 10 || !RegExp(r'^\d+$').hasMatch(reference)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Reference number must be at least 10 digits and contain digits only.',
          ),
        ),
      );
      return;
    }

    // The reference is remembered only after a bill actually loads (see
    // onBillLoaded/onPageLoadedSuccessfully below), so mistyped numbers
    // and failed lookups never pollute the saved history.
    final uri = BillService.billUri(
      company: widget.company,
      referenceNumber: reference,
      category: _category,
    );

    setState(() => _saving = true);
    try {
      if (widget.company.usesBillInquiryApi) {
        await Navigator.of(context).push(
          AppPageRoute<void>(
            builder: (context) => BillDetailScreen(
              company: widget.company,
              referenceNumber: reference,
              fallbackUri: uri,
              fetcher: widget.billFetcher,
              onBillLoaded: () => unawaited(_rememberReference(reference)),
            ),
          ),
        );
        return;
      }

      await Navigator.of(context).push(
        AppPageRoute<void>(
          builder: (context) => BillWebViewScreen(
            company: widget.company,
            uri: uri,
            referenceNumber: reference,
            onPageLoadedSuccessfully: () =>
                unawaited(_rememberReference(reference)),
            // The original shows the QR-scan FAB only in its main PITC
            // web-view activity, not in the LESCO (WOZoom) variant.
            showQrButton: !_isLesco,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final company = widget.company;
    // Long overseas names (and large system text) need more than the default
    // 26 dp strip, otherwise the subtitle wraps past the AppBar bottom.
    final subtitleHeight =
        MediaQuery.textScalerOf(context).scale(13) * 1.3 + 10;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Reference No.'),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(subtitleHeight),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
              child: Text(
                '${company.name} Bill',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  // Forest on the primary AppBar is 5.1:1; deepForest was
                  // only 3.1:1 for this 13px subtitle.
                  color: AppColors.forest,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
        children: [
          const FadeSlideIn(
            child: Eyebrow(
              'Step 02 · Your reference',
              color: AppColors.deepForest,
            ),
          ),
          const SizedBox(height: 10),
          FadeSlideIn(
            delay: const Duration(milliseconds: 60),
            child: Text(
              'Enter your reference number',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 120),
            child: SoftCard(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    key: const Key('reference-number-field'),
                    controller: _referenceController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _getBill(),
                    decoration: InputDecoration(
                      labelText: 'Reference number of ${company.name} bill',
                      hintText: company.sampleReference.isEmpty
                          ? null
                          : 'e.g. ${company.sampleReference}',
                      suffixIcon: IconButton(
                        tooltip: 'Saved reference numbers',
                        onPressed: _showHistory,
                        icon: const Icon(Icons.history_rounded),
                      ),
                    ),
                  ),
                  if (widget.company.isPakistan) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Bill category',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _CategoryPill(
                          label: _isLesco ? 'Urban' : 'Domestic',
                          selected: _category == (_isLesco ? 'U' : 'Domestic'),
                          onTap: () => setState(
                            () => _category = _isLesco ? 'U' : 'Domestic',
                          ),
                        ),
                        _CategoryPill(
                          label: _isLesco ? 'Rural' : 'Industrial',
                          selected:
                              _category == (_isLesco ? 'R' : 'Industrial'),
                          onTap: () => setState(
                            () => _category = _isLesco ? 'R' : 'Industrial',
                          ),
                        ),
                      ],
                    ),
                  ] else
                    const SizedBox(height: 4),
                  const SizedBox(height: 20),
                  PillButton(
                    key: const Key('get-bill-button'),
                    label: company.isPakistan && !_isLesco
                        ? 'Get Duplicate Bill'
                        : 'Get Bill',
                    icon: Icons.receipt_long_outlined,
                    expand: true,
                    onPressed: _saving ? null : _getBill,
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.pale,
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                    ),
                    child: const Text(
                      '* Please write the correct reference number (and make sure the selected company is correct) from your E-bill.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.danger,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 180),
            child: SoftCard(
              color: AppColors.pale,
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                          'Where do I find my reference number?',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'It is printed on your previous electricity bill and in the reference-number field of your e-bill.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            // 13dp vertical padding keeps the pill at/over the 48dp minimum
            // touch target (12dp measured 46.8dp).
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.chip),
              // primaryText/muted borders pass 3:1 on the white card;
              // primary (2.4:1) and mint (1.5:1) left the pill edges faint.
              border: Border.all(
                color: selected ? AppColors.primaryText : AppColors.muted,
                width: 1.4,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppTheme.bodyFont,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: selected ? AppColors.ink : AppColors.deepForest,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
