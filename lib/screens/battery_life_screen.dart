import 'package:flutter/material.dart';

import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../widgets/calculator_parts.dart';

class BatteryLifeScreen extends StatefulWidget {
  const BatteryLifeScreen({super.key});

  @override
  State<BatteryLifeScreen> createState() => _BatteryLifeScreenState();
}

class _BatteryLifeScreenState extends State<BatteryLifeScreen> {
  final _batteries = TextEditingController(text: '1');
  final _capacity = TextEditingController(text: '100');
  final _voltage = TextEditingController(text: '12');
  final _load = TextEditingController(text: '500');
  final _efficiency = TextEditingController(text: '85');
  String _connection = 'Single Battery';

  @override
  void dispose() {
    _batteries.dispose();
    _capacity.dispose();
    _voltage.dispose();
    _load.dispose();
    _efficiency.dispose();
    super.dispose();
  }

  void _calculate() {
    final count = double.tryParse(_batteries.text) ?? 0;
    final capacity = double.tryParse(_capacity.text) ?? 0;
    final voltage = double.tryParse(_voltage.text) ?? 0;
    final load = double.tryParse(_load.text) ?? 0;
    final efficiency = (double.tryParse(_efficiency.text) ?? 0) / 100;
    if (count <= 0 ||
        capacity <= 0 ||
        voltage <= 0 ||
        load <= 0 ||
        efficiency <= 0 ||
        efficiency > 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter valid battery and load values.')),
      );
      return;
    }

    final totalCapacity = _connection == 'Parallel Batteries'
        ? capacity * count
        : capacity;
    final totalVoltage = _connection == 'Series Batteries'
        ? voltage * count
        : voltage;
    final hours = totalCapacity * totalVoltage * efficiency / load;

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Battery life estimate'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ResultStat(
              label: 'Backup time',
              value: '${hours.toStringAsFixed(2)} hours',
              icon: Icons.battery_charging_full_rounded,
            ),
            const SizedBox(height: 10),
            Text(
              '${totalCapacity.toStringAsFixed(0)} Ah at ${totalVoltage.toStringAsFixed(0)} V',
              style: const TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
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
      appBar: AppBar(title: const Text('Battery Life Calculator')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              children: [
                const CalculatorIntro(
                  eyebrow: 'Battery backup',
                  title: 'How long will it run?',
                  description:
                      'Enter the bank capacity, the load it carries and the discharge efficiency.',
                ),
                const SizedBox(height: 14),
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: _connection,
                        decoration: const InputDecoration(
                          labelText: 'Battery connection',
                        ),
                        items:
                            const [
                              'Single Battery',
                              'Series Batteries',
                              'Parallel Batteries',
                            ]
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text(value),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _connection = value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      _Field(
                        controller: _batteries,
                        label: 'Number of batteries',
                      ),
                      _Field(
                        controller: _capacity,
                        label: 'Battery capacity (Ah)',
                      ),
                      _Field(
                        controller: _voltage,
                        label: 'Battery voltage (V)',
                      ),
                      _Field(controller: _load, label: 'Load (W)'),
                      _Field(
                        controller: _efficiency,
                        label: 'Discharge efficiency (%)',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          CalculatorActionBar(
            label: 'Calculate Battery Life',
            icon: Icons.battery_charging_full_rounded,
            onPressed: _calculate,
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
