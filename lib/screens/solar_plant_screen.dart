import 'package:flutter/material.dart';

import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../utils/calculations.dart';
import '../widgets/calculator_parts.dart';

class SolarPlantScreen extends StatefulWidget {
  const SolarPlantScreen({super.key});

  @override
  State<SolarPlantScreen> createState() => _SolarPlantScreenState();
}

class _SolarPlantScreenState extends State<SolarPlantScreen> {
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
    double read(String key) =>
        double.tryParse(_controllers[key]!.text.trim()) ?? double.nan;
    final values = {
      for (final entry in _controllers.entries) entry.key: read(entry.key),
    };
    if (values.values.any((value) => value.isNaN || value < 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter valid values for every field.')),
      );
      return;
    }

    final estimate = estimateSolarPlant(
      numberOfBatteries: values['batteries']!,
      loadWatts: values['load']!,
      batteryCapacityAh: values['capacity']!,
      batteryVoltage: values['voltage']!,
      efficiency: values['efficiency']! / 100,
      panelWatt: values['panel']!,
      sunHours: values['sunHours']!,
    );

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Solar plant estimate'),
        content: Column(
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
                  description:
                      'Set your battery bank, connected load and the panels you plan to use.',
                ),
                const SizedBox(height: 14),
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Column(
                    children: [
                      _NumberField(
                        controller: _controllers['batteries']!,
                        label: 'Number of batteries',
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
  const _NumberField({required this.controller, required this.label});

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
