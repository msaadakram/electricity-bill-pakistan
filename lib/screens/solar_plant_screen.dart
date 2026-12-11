import 'package:flutter/material.dart';

import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../utils/calculations.dart';
import '../utils/parse.dart';
import '../widgets/calculator_parts.dart';

class SolarPlantScreen extends StatefulWidget {
  const SolarPlantScreen({super.key});

  @override
  State<SolarPlantScreen> createState() => _SolarPlantScreenState();
}

class _SolarPlantScreenState extends State<SolarPlantScreen> {
  static const _labels = <String, String>{
    'batteries': 'Number of batteries',
    'load': 'Connected load (W)',
    'capacity': 'Battery capacity (Ah)',
    'voltage': 'Battery voltage (V)',
    'efficiency': 'Inverter efficiency (%)',
    'sunHours': 'Average sun hours per day',
    'panel': 'Panel capacity (W)',
  };

  final _controllers = <String, TextEditingController>{
    'batteries': TextEditingController(text: '4'),
    'load': TextEditingController(text: '1000'),
    'capacity': TextEditingController(text: '100'),
    'voltage': TextEditingController(text: '12'),
    'efficiency': TextEditingController(text: '80'),
    'sunHours': TextEditingController(text: '5'),
    'panel': TextEditingController(text: '375'),
  };

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _calculate() {
    final values = <String, double>{};
    for (final entry in _controllers.entries) {
      final parsed = parseFiniteDouble(entry.value.text);
      if (parsed == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Enter a valid number for "${_labels[entry.key] ?? entry.key}".',
            ),
          ),
        );
        return;
      }
      values[entry.key] = parsed;
    }

    final batteries = values['batteries']!;
    final load = values['load']!;
    final capacity = values['capacity']!;
    final voltage = values['voltage']!;
    final efficiencyPercent = values['efficiency']!;
    final sunHours = values['sunHours']!;
    final panel = values['panel']!;
    final dailyEnergyKwh = load * sunHours / 1000;
    final rawPanelCount = panel > 0 ? dailyEnergyKwh * 1000 / panel : 0.0;

    String? error;
    if (batteries < 1 ||
        batteries > 64 ||
        batteries != batteries.roundToDouble()) {
      error = 'Number of batteries must be a whole number between 1 and 64.';
    } else if (load < 0) {
      error = 'Connected load cannot be negative.';
    } else if (capacity <= 0) {
      error = 'Battery capacity must be greater than 0 Ah.';
    } else if (voltage <= 0) {
      error = 'Battery voltage must be greater than 0 V.';
    } else if (efficiencyPercent <= 0 || efficiencyPercent > 100) {
      error = 'Inverter efficiency must be greater than 0 and at most 100.';
    } else if (sunHours < 0 || sunHours > 24) {
      error = 'Average sun hours must be between 0 and 24.';
    } else if (panel <= 0) {
      error = 'Panel capacity must be greater than 0 W.';
    } else if (!(capacity * voltage * batteries).isFinite ||
        !(load * sunHours).isFinite ||
        !rawPanelCount.isFinite) {
      error = 'These values are too large. Please reduce them.';
    }

    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    final estimate = estimateSolarPlant(
      numberOfBatteries: batteries,
      loadWatts: load,
      batteryCapacityAh: capacity,
      batteryVoltage: voltage,
      efficiency: efficiencyPercent / 100,
      panelWatt: panel,
      sunHours: sunHours,
    );
    if (!estimate.inverterKw.isFinite ||
        !estimate.backupHours.isFinite ||
        !estimate.panelKw.isFinite) {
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
        title: const Text('Solar plant estimate'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ResultStat(
                label: 'Recommended inverter',
                value: '${estimate.inverterKw.toStringAsFixed(2)} kW',
                icon: Icons.electrical_services_rounded,
              ),
              const SizedBox(height: 10),
              ResultStat(
                label: 'Battery backup',
                value: '${estimate.backupHours.toStringAsFixed(1)} hours',
                icon: Icons.battery_charging_full_rounded,
              ),
              const SizedBox(height: 10),
              ResultStat(
                label: 'Solar panels',
                value:
                    '${estimate.panelCount} (${estimate.panelKw.toStringAsFixed(2)} kW)',
                icon: Icons.solar_power_outlined,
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
      appBar: AppBar(title: const Text('Solar Plant Calculator')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              children: [
                const CalculatorIntro(
                  eyebrow: 'Solar plant',
                  title: 'Size the whole system',
                  description: 'Set your battery bank, connected load and the panels you plan to use.',
                ),
                const SizedBox(height: 14),
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Column(
                    children: [
                      _NumberField(
                        controller: _controllers['batteries']!,
                        label: 'Number of batteries',
                        wholeNumber: true,
                      ),
                      _NumberField(
                        controller: _controllers['load']!,
                        label: 'Connected load (W)',
                      ),
                      _NumberField(
                        controller: _controllers['capacity']!,
                        label: 'Battery capacity (Ah)',
                      ),
                      _NumberField(
                        controller: _controllers['voltage']!,
                        label: 'Battery voltage (V)',
                      ),
                      _NumberField(
                        controller: _controllers['efficiency']!,
                        label: 'Inverter efficiency (%)',
                      ),
                      _NumberField(
                        controller: _controllers['sunHours']!,
                        label: 'Average sun hours per day',
                      ),
                      _NumberField(
                        controller: _controllers['panel']!,
                        label: 'Panel capacity (W)',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SoftCard(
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
                              'How the estimate works',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Battery backup is based on stored energy and inverter efficiency. Panel count uses the connected load, average sun hours and selected panel wattage.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          CalculatorActionBar(
            label: 'Calculate Solar Plant',
            icon: Icons.solar_power_outlined,
            onPressed: _calculate,
          ),
        ],
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
    this.wholeNumber = false,
  });

  final TextEditingController controller;
  final String label;
  final bool wholeNumber;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: wholeNumber
            ? TextInputType.number
            : const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
