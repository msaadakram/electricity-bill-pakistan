import 'package:flutter/material.dart';

import '../data/appliance_data.dart';
import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../ui/motion.dart';
import '../utils/calculations.dart';
import '../widgets/appliance_picker.dart';
import '../widgets/calculator_parts.dart';

class ElectricityBillScreen extends StatefulWidget {
  const ElectricityBillScreen({super.key});

  @override
  State<ElectricityBillScreen> createState() => _ElectricityBillScreenState();
}

class _ElectricityBillScreenState extends State<ElectricityBillScreen> {
  final Map<String, ApplianceUsage> _appliances = {};
  final _unitPriceController = TextEditingController(text: '50');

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
    if (result != null) {
      setState(() => _appliances[definition.name] = result);
    }
  }

  void _calculate() {
    if (_appliances.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add appliance data first.')),
      );
      return;
    }
    final price = double.tryParse(_unitPriceController.text.trim());
    if (price == null || price < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid unit price.')),
      );
      return;
    }

    final estimate = estimateElectricityBill(_appliances.values, price);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bill estimate (before taxes)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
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
                  description:
                      'Add the appliances you own, then set the tariff you pay per unit.',
                ),
                const SizedBox(height: 14),
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: Row(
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
                      SizedBox(
                        width: 108,
                        child: TextField(
                          key: const Key('unit-price-field'),
                          controller: _unitPriceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textAlign: TextAlign.end,
                          decoration: const InputDecoration(
                            labelText: 'Price',
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                for (var index = 0; index < applianceDefinitions.length; index++)
                  FadeSlideIn(
                    delay: Duration(milliseconds: 40 * (index > 8 ? 8 : index)),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: _ApplianceTile(
                        definition: applianceDefinitions[index],
                        usage: _appliances[applianceDefinitions[index].name],
                        onTap: () => _editAppliance(applianceDefinitions[index]),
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
                child: Icon(
                  definition.icon,
                  size: 20,
                  color: AppColors.forest,
                ),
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
                          : '${usage!.watts.toStringAsFixed(0)} W × ${usage!.quantity.toStringAsFixed(0)} × ${usage!.hoursPerDay.toStringAsFixed(1)} h/day',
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
          Text('${units.toStringAsFixed(2)} kWh'),
          const SizedBox(width: 14),
          SizedBox(
            width: 92,
            child: Text(
              'PKR ${cost.toStringAsFixed(2)}',
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: AppColors.forest,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
