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
  // Original field order: total load, battery voltage, battery capacity,
  // required backup time, solar panel watt, connected load to solar panel.
  static const _labels = <String, String>{
    'load': 'Total Load',
    'voltage': 'Battery Voltage',
    'capacity': 'Battery Capacity',
    'backup': 'Required Backup Time',
    'panel': 'Solar Panel Watt',
    'connected': 'Connected Load to Solar Panel',
  };

  final _controllers = <String, TextEditingController>{
    for (final key in _labels.keys) key: TextEditingController(),
  };

  int _loadUnit = 0;
  int _voltageUnit = 0;
  int _capacityUnit = 0;
  int _panelUnit = 0;
  int _connectedUnit = 0;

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

    final load = prefixedValue(values['load']!, _loadUnit);
    final voltage = prefixedValue(values['voltage']!, _voltageUnit);
    final capacity = prefixedValue(values['capacity']!, _capacityUnit);
    final backup = values['backup']!;
    final panel = prefixedValue(values['panel']!, _panelUnit);
    final connected = prefixedValue(values['connected']!, _connectedUnit);

    String? error;
    if (load <= 0) {
      error = 'Total load must be greater than 0.';
    } else if (voltage <= 0) {
      error = 'Battery voltage must be greater than 0.';
    } else if (capacity <= 0) {
      error = 'Battery capacity must be greater than 0.';
    } else if (backup < 0) {
      error = 'Required backup time cannot be negative.';
    } else if (panel <= 0) {
      error = 'Solar panel watt must be greater than 0.';
    } else if (connected < 0) {
      error = 'Connected load cannot be negative.';
    }

    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    final estimate = estimateSolarPlant(
      totalLoadWatts: load,
      batteryVoltage: voltage,
      batteryCapacityAh: capacity,
      requiredBackupHours: backup,
      panelWatt: panel,
      connectedLoad: connected,
    );
    if (!estimate.isFinite) {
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
                label: 'Inverter Size Should be',
                value: '${estimate.inverterWatts.toStringAsFixed(0)} watts',
                icon: Icons.electrical_services_rounded,
              ),
              const SizedBox(height: 10),
              ResultStat(
                label: 'Backup Time of Single Battery',
                value:
                    '${estimate.backupHoursSingleBattery.toStringAsFixed(2)} '
                    'hours',
                icon: Icons.battery_charging_full_rounded,
              ),
              const SizedBox(height: 10),
              ResultStat(
                label: 'Charging Current of Battery',
                value: '${estimate.chargingCurrentAmps.toStringAsFixed(2)} Amp',
                icon: Icons.bolt_rounded,
              ),
              const SizedBox(height: 10),
              ResultStat(
                label: 'Number of Batteries',
                value: '${estimate.batteryCount.round()} battery',
                icon: Icons.battery_full_rounded,
              ),
              const SizedBox(height: 10),
              ResultStat(
                label: 'Solar Panels',
                value:
                    '${estimate.panelCount.round()} panels '
                    '(${estimate.solarWattage.toStringAsFixed(0)} watt)',
                icon: Icons.solar_power_outlined,
              ),
              const SizedBox(height: 10),
              ResultStat(
                label: 'Solar Panels + Connected Load',
                value:
                    '${estimate.panelCountWithConnectedLoad.round()} panels '
                    '(${estimate.solarWattageWithConnectedLoad.toStringAsFixed(0)} watt)',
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
                  description:
                      'Calculate your Solar Energy requirement by completing '
                      'the below form.',
                ),
                const SizedBox(height: 14),
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Column(
                    children: [
                      UnitNumberField(
                        controller: _controllers['load']!,
                        label: 'Total Load',
                        units: wattUnitLabels,
                        unitIndex: _loadUnit,
                        onUnitChanged: (value) =>
                            setState(() => _loadUnit = value),
                      ),
                      UnitNumberField(
                        controller: _controllers['voltage']!,
                        label: 'Battery Voltage',
                        units: voltageUnitLabels,
                        unitIndex: _voltageUnit,
                        onUnitChanged: (value) =>
                            setState(() => _voltageUnit = value),
                      ),
                      UnitNumberField(
                        controller: _controllers['capacity']!,
                        label: 'Battery Capacity',
                        units: ampereHourUnitLabels,
                        unitIndex: _capacityUnit,
                        onUnitChanged: (value) =>
                            setState(() => _capacityUnit = value),
                      ),
                      _NumberField(
                        controller: _controllers['backup']!,
                        label: 'Required Backup Time (hour)',
                      ),
                      UnitNumberField(
                        controller: _controllers['panel']!,
                        label: 'Solar Panel Watt',
                        units: wattUnitLabels,
                        unitIndex: _panelUnit,
                        onUnitChanged: (value) =>
                            setState(() => _panelUnit = value),
                      ),
                      UnitNumberField(
                        controller: _controllers['connected']!,
                        label: 'Connected Load to Solar Panel',
                        units: ampereUnitLabels,
                        unitIndex: _connectedUnit,
                        onUnitChanged: (value) =>
                            setState(() => _connectedUnit = value),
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
