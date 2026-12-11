import 'package:flutter/material.dart';

import 'dart:async';

import '../data/appliance_data.dart';
import '../services/appliance_usage_store.dart';
import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../ui/motion.dart';
import '../utils/calculations.dart';
import '../utils/parse.dart';
import '../widgets/appliance_picker.dart';
import '../widgets/calculator_parts.dart';

class ElectricityBillScreen extends StatefulWidget {
  const ElectricityBillScreen({super.key});

  @override
  State<ElectricityBillScreen> createState() => _ElectricityBillScreenState();
}

class _ElectricityBillScreenState extends State<ElectricityBillScreen> {
  final _store = ApplianceUsageStore();
  final Map<String, ApplianceUsage> _appliances = {};
  final _unitPriceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    unawaited(_loadPersisted());
  }

  /// Restores appliance entries and the unit price saved last session,
  /// like the original app's SharedPrefHelper persistence.
  Future<void> _loadPersisted() async {
    final usages = await _store.loadAll(
      applianceDefinitions.map((definition) => definition.name),
    );
    final priceText = await _store.loadUnitPriceText();
    if (!mounted) {
      return;
    }
    setState(() {
      _appliances.addAll(usages);
      if (priceText.isNotEmpty && _unitPriceController.text.isEmpty) {
        _unitPriceController.text = priceText;
      }
    });
  }

  @override
  void dispose() {
    _unitPriceController.dispose();
    super.dispose();
  }

  Future<void> _editAppliance(ApplianceDefinition definition) async {
    final result = await showAppliancePicker(
      context,
      definition: definition,
      initialValue: _appliances[definition.name],
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() {
      if (result.removed) {
        _appliances.remove(definition.name);
      } else {
        _appliances[definition.name] = result.usage!;
      }
    });
    if (result.removed) {
      unawaited(_store.remove(definition.name));
    } else {
      unawaited(_store.save(result.usage!));
    }
  }

  void _calculate() {
    if (_appliances.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add appliance data first.')),
      );
      return;
    }
    // Original semantics: an empty price falls back to 1.0 PKR/unit, a
    // non-empty price is remembered for the next session.
    final rawPrice = _unitPriceController.text.trim();
    final parsedPrice = parseFiniteDouble(rawPrice);
    if (rawPrice.isNotEmpty && (parsedPrice == null || parsedPrice < 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid unit price.')),
      );
      return;
    }
    final price = parsedPrice ?? 1.0;
    if (rawPrice.isNotEmpty) {
      unawaited(_store.saveUnitPriceText(rawPrice));
    }

    final estimate = estimateElectricityBill(_appliances.values, price);
    final results = [
      estimate.dailyKwh,
      estimate.weeklyKwh,
      estimate.monthlyKwh,
      estimate.yearlyKwh,
      estimate.dailyCost,
      estimate.weeklyCost,
      estimate.monthlyCost,
      estimate.yearlyCost,
    ];
    if (results.any((value) => !value.isFinite)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('These values are too large. Please reduce them.'),
        ),
      );
      return;
    }
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bill estimate (before taxes)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Per-appliance breakdown, like the original result dialog's
              // equipment list.
              for (final usage in _appliances.values)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${usage.name} × ${formatNumber(usage.quantity)}',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${usage.dailyKwh.toStringAsFixed(2)} kWh/day',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.forest,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const Divider(height: 20),
              FadeSlideIn(
                child: _EstimateRow(
                  'Daily',
                  estimate.dailyKwh,
                  estimate.dailyCost,
                ),
              ),
              FadeSlideIn(
                delay: const Duration(milliseconds: 70),
                child: _EstimateRow(
                  'Weekly',
                  estimate.weeklyKwh,
                  estimate.weeklyCost,
                ),
              ),
              FadeSlideIn(
                delay: const Duration(milliseconds: 140),
                child: _EstimateRow(
                  'Monthly',
                  estimate.monthlyKwh,
                  estimate.monthlyCost,
                ),
              ),
              FadeSlideIn(
                delay: const Duration(milliseconds: 210),
                child: _EstimateRow(
                  'Yearly',
                  estimate.yearlyKwh,
                  estimate.yearlyCost,
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    Navigator.of(context).pop();
                    await _store.clearAll(
                      applianceDefinitions.map((definition) => definition.name),
                    );
                    if (!mounted) {
                      return;
                    }
                    setState(_appliances.clear);
                    messenger.showSnackBar(
                      const SnackBar(content: Text('Values Deleted')),
                    );
                  },
                  child: const Text('Delete'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Home Electricity Bill')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              children: [
                const CalculatorIntro(
                  eyebrow: 'Consumption',
                  title: 'What does your home use?',
                  description: 'Add the appliances you own, then set the tariff you pay per unit.',
                ),
                const SizedBox(height: 14),
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      // Below ~260dp of card width (fold covers, split
                      // screen) the fixed 108dp field squeezed the label
                      // into a few pixels. Stack the field under the label
                      // there; roomier widths keep the single row.
                      final narrow = constraints.maxWidth < 260;
                      final heading = Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                              color: AppColors.pale,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.currency_rupee_rounded,
                              color: AppColors.forest,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Price per unit (PKR/kWh)',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        ],
                      );
                      final field = TextField(
                        key: const Key('unit-price-field'),
                        controller: _unitPriceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textAlign: narrow ? TextAlign.start : TextAlign.end,
                        decoration: const InputDecoration(
                          labelText: 'Price',
                          isDense: true,
                        ),
                      );
                      if (narrow) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            heading,
                            const SizedBox(height: 12),
                            field,
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: heading),
                          const SizedBox(width: 12),
                          SizedBox(width: 108, child: field),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                for (
                  var index = 0;
                  index < applianceDefinitions.length;
                  index++
                )
                  FadeSlideIn(
                    delay: Duration(milliseconds: 40 * (index > 8 ? 8 : index)),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: _ApplianceTile(
                        definition: applianceDefinitions[index],
                        usage: _appliances[applianceDefinitions[index].name],
                        onTap: () =>
                            _editAppliance(applianceDefinitions[index]),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          CalculatorActionBar(
            label: 'Calculate Result',
            icon: Icons.calculate_outlined,
            onPressed: _calculate,
          ),
        ],
      ),
    );
  }
}

class _ApplianceTile extends StatelessWidget {
  const _ApplianceTile({
    required this.definition,
    required this.usage,
    required this.onTap,
  });

  final ApplianceDefinition definition;
  final ApplianceUsage? usage;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final added = usage != null;
    return Material(
      color: added ? AppColors.pale : AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.chip),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: added ? AppColors.primary : AppColors.pale,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(definition.icon, size: 20, color: AppColors.forest),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      definition.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      usage == null
                          ? 'Tap to add wattage, quantity and usage'
                          : '${formatNumber(usage!.watts)} W × '
                                '${formatNumber(usage!.quantity)} × '
                                '${formatNumber(usage!.hoursPerDay)} h/day',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              RoundActionButton(
                icon: added ? Icons.edit_outlined : Icons.add_rounded,
                onTap: onTap,
                size: 34,
                semanticLabel: added
                    ? 'Edit ${definition.name}'
                    : 'Add ${definition.name}',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EstimateRow extends StatelessWidget {
  const _EstimateRow(this.label, this.units, this.cost);

  final String label;
  final double units;
  final double cost;

  @override
  Widget build(BuildContext context) {
    // No LayoutBuilder here: this row lives inside an AlertDialog, whose
    // short-height layout measures content intrinsics, and LayoutBuilder
    // throws under intrinsic measurement. The dialog content width is the
    // screen width minus dialog insets/padding (~128dp), so the old
    // "<300dp content" threshold is a <428dp screen width.
    final narrow = MediaQuery.sizeOf(context).width < 428;
    final labelText = Text(
      label,
      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink),
    );
    final unitsText = Text('${units.toStringAsFixed(2)} kWh');
    final costText = Text(
      'PKR ${cost.toStringAsFixed(2)}',
      textAlign: TextAlign.end,
      style: const TextStyle(
        color: AppColors.forest,
        fontWeight: FontWeight.w800,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: narrow
          ? Column(
              // Phone dialogs are too narrow for three columns once the user
              // raises the system text size, so stack the values under the
              // label and let the cost scale down rather than overflow.
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                labelText,
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(child: unitsText),
                    const SizedBox(width: 10),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: costText,
                      ),
                    ),
                  ],
                ),
              ],
            )
          : Row(
              children: [
                Expanded(child: labelText),
                // Flexible + scale-down (instead of fixed widths) so long
                // amounts at large system text sizes shrink to fit instead
                // of clipping inside a rigid 92dp box.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: unitsText,
                  ),
                ),
                const SizedBox(width: 14),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: costText,
                  ),
                ),
              ],
            ),
    );
  }
}
