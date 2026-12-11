import 'package:flutter/material.dart';

import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../utils/calculations.dart';
import '../utils/parse.dart';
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
    final count = parseFiniteDouble(_batteries.text);
    final capacity = parseFiniteDouble(_capacity.text);
    final voltage = parseFiniteDouble(_voltage.text);
    final load = parseFiniteDouble(_load.text);
    final efficiencyInput = parseFiniteDouble(_efficiency.text);

    final wiring = switch (_connection) {
      'Series Batteries' => BatteryWiring.series,
      'Parallel Batteries' => BatteryWiring.parallel,
      _ => BatteryWiring.single,
    };
    // A single battery ignores the (disabled) battery-count field entirely.
    final countValid =
        wiring == BatteryWiring.single ||
        (count != null &&
            count >= 1 &&
            count == count.roundToDouble() &&
            count <= 64);
    final efficiency = efficiencyInput == null ? null : efficiencyInput / 100;
    if (!countValid ||
        capacity == null ||
        capacity <= 0 ||
        voltage == null ||
        voltage <= 0 ||
        load == null ||
        load <= 0 ||
        efficiency == null ||
        efficiency <= 0 ||
        efficiency > 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter valid battery and load values. The number of batteries must be a whole number from 1 to 64, and efficiency must be greater than 0 and at most 100.',
          ),
        ),
      );
      return;
    }

    final estimate = estimateBatteryBackup(
      batteryCount: count?.toInt() ?? 1,
      batteryCapacityAh: capacity,
      batteryVoltage: voltage,
      efficiency: efficiency,
      loadWatts: load,
      wiring: wiring,
    );
    if (!estimate.hours.isFinite ||
        !estimate.totalCapacityAh.isFinite ||
        !estimate.totalVoltage.isFinite) {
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
        title: const Text('Battery life estimate'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ResultStat(
                label: 'Backup time',
                value: '${estimate.hours.toStringAsFixed(2)} hours',
                icon: Icons.battery_charging_full_rounded,
              ),
              const SizedBox(height: 10),
              Text(
                '${estimate.totalCapacityAh.toStringAsFixed(0)} Ah at '
                '${estimate.totalVoltage.toStringAsFixed(0)} V',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w600,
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
                  description: 'Enter the bank capacity, the load it carries and the discharge efficiency.',
                ),
                const SizedBox(height: 14),
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: _connection,
                        isExpanded: true,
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
                                    child: Text(
                                      value,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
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
                        enabled: _connection != 'Single Battery',
                        helperText: _connection == 'Single Battery'
                            ? 'Ignored for a single battery'
                            : null,
                        wholeNumber: true,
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
  const _Field({
    required this.controller,
    required this.label,
    this.enabled = true,
    this.helperText,
    this.wholeNumber = false,
  });

  final TextEditingController controller;
  final String label;
  final bool enabled;
  final String? helperText;
  final bool wholeNumber;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        enabled: enabled,
        keyboardType: wholeNumber
            ? TextInputType.number
            : const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label, helperText: helperText),
      ),
    );
  }
}
