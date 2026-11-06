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

  @override
  void initState() {
    super.initState();
    _referenceController.text = widget.company.sampleReference;
    _loadLastReference();
  }

  Future<void> _loadLastReference() async {
    final history = await _historyService.load(widget.company.id);
    if (!mounted || history.isEmpty) {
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
    final history = await _historyService.load(widget.company.id);
    if (!mounted) {
      return;
    }
    if (history.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No saved reference numbers yet.')),
      );
      return;
    }

    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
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
            ...history.map(
              (reference) => ListTile(
                leading: const Icon(Icons.history_rounded),
                title: Text(reference),
                onTap: () => Navigator.of(context).pop(reference),
              ),
            ),
          ],
        ),
      ),
    );

    if (selected != null) {
      _referenceController.text = selected;
    }
  }

  Future<void> _getBill() async {
    final reference = _referenceController.text.trim();
    if (reference.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Reference number cannot be empty or less than 10 digits.',
          ),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    await _historyService.save(widget.company.id, reference);
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);

    final uri = BillService.billUri(
      company: widget.company,
      referenceNumber: reference,
      category: _category,
    );

    if (widget.company.usesBillInquiryApi) {
      await Navigator.of(context).push(
        AppPageRoute<void>(
          builder: (context) => BillDetailScreen(
            company: widget.company,
            referenceNumber: reference,
            fallbackUri: uri,
            fetcher: widget.billFetcher,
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
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final company = widget.company;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Reference No.'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(26),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
              child: Text(
                '${company.name} Bill',
                style: const TextStyle(
                  color: AppColors.deepForest,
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
                      suffixIcon: IconButton(
                        tooltip: 'Saved reference numbers',
                        onPressed: _showHistory,
                        icon: const Icon(Icons.history_rounded),
                      ),
                    ),
                  ),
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
                        label: 'Domestic',
                        selected: _category == 'Domestic',
                        onTap: () => setState(() => _category = 'Domestic'),
                      ),
                      _CategoryPill(
                        label: 'Industrial',
                        selected: _category == 'Industrial',
                        onTap: () => setState(() => _category = 'Industrial'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  PillButton(
                    key: const Key('get-bill-button'),
                    label: company.usesBillInquiryApi
                        ? 'Get Bill'
                        : 'Get Duplicate Bill',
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
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.chip),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.mint,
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
