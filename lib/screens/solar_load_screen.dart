import 'package:flutter/material.dart';

import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../utils/calculations.dart';
import '../utils/parse.dart';
import '../widgets/calculator_parts.dart';

class SolarLoadScreen extends StatefulWidget {
  const SolarLoadScreen({super.key});

  @override
  State<SolarLoadScreen> createState() => _SolarLoadScreenState();
}

class _SolarLoadScreenState extends State<SolarLoadScreen> {
  final Map<String, TextEditingController> _counts = {};
  double _splitAcTons = 1;
  double _inverterAcTons = 1;
  double _panelWatts = 375;

  static const _splitAcOptions = [1.0, 1.5, 2.0, 3.5, 4.0];
  static const _inverterAcOptions = [1.0, 1.5, 2.0];
  static const _panelOptions = [
    100.0,
    125.0,
    150.0,
    175.0,
    200.0,
    225.0,
    250.0,
    275.0,
    300.0,
    325.0,
    350.0,
    375.0,
    400.0,
    425.0,
    450.0,
    500.0,
    545.0,
    575.0,
    1000.0,
  ];

  static const _items = [
    ('Inverter AC', 'inverteracs', 1000),
    ('Split AC', 'splitacs', 1800),
    ('Iron', 'irons', 1000),
    ('Water pump', 'waterpump', 700),
    ('Washing machine', 'washingmachine', 800),
    ('Tube lights', 'tubelights', 40),
    ('Energy savers', 'engrysaver', 25),
    ('LED bulbs', 'ledbulb', 7),
    ('Freezers', 'freezers', 350),
    ('Refrigerators', 'refrigerators', 350),
    ('Computers', 'computers', 250),
    ('LED TV', 'ledtv', 50),
    ('TV', 'tv', 250),
    ('Fans', 'fan', 100),
  ];

  @override
  void initState() {
    super.initState();
    for (final item in _items) {
      _counts[item.$2] = TextEditingController(text: '0');
    }
  }

  @override
  void dispose() {
    for (final controller in _counts.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Returns the entered count, 0 for a blank field, or null when the entry is
  /// not a whole number between 0 and 10,000.
  int? _count(String key) {
    final raw = _counts[key]?.text.trim() ?? '';
    if (raw.isEmpty) {
      return 0;
    }
    final value = parseFiniteInt(raw);
    if (value == null || value < 0 || value > 10000) {
      return null;
    }
    return value;
  }

  double _splitAcWatts() {
    const values = [1800.0, 2400.0, 3000.0, 7500.0, 8000.0];
    return values[_splitAcOptions.indexOf(_splitAcTons)];
  }

  double _inverterAcWatts() {
    const values = [1000.0, 1500.0, 2000.0];
    return values[_inverterAcOptions.indexOf(_inverterAcTons)];
  }

  void _calculate() {
    final counts = <String, int>{};
    for (final item in _items) {
      final count = _count(item.$2);
      if (count == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Enter a whole count between 0 and 10,000 for "${item.$1}".',
            ),
          ),
        );
        return;
      }
      counts[item.$2] = count;
    }

    var totalWatts = 0.0;
    totalWatts += counts['inverteracs']! * _inverterAcWatts();
    totalWatts += counts['splitacs']! * _splitAcWatts();
    totalWatts += counts['irons']! * 1000;
    totalWatts += counts['waterpump']! * 700;
    totalWatts += counts['washingmachine']! * 800;
    totalWatts += counts['tubelights']! * 40;
    totalWatts += counts['engrysaver']! * 25;
    totalWatts += counts['ledbulb']! * 7;
    totalWatts += counts['freezers']! * 350;
    totalWatts += counts['refrigerators']! * 350;
    totalWatts += counts['computers']! * 250;
    totalWatts += counts['ledtv']! * 50;
    totalWatts += counts['tv']! * 250;
    totalWatts += counts['fan']! * 100;

    final panelCount = solarPanelsNeeded(
      totalWatts: totalWatts,
      panelWatt: _panelWatts,
    );
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Solar load estimate'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ResultStat(
                label: 'Total load',
                value: '${totalWatts.toStringAsFixed(0)} W',
                icon: Icons.bolt_rounded,
              ),
              const SizedBox(height: 10),
              ResultStat(
                label: 'Solar panels needed',
                value: '$panelCount panels',
                icon: Icons.solar_power_outlined,
              ),
              const SizedBox(height: 8),
              Text(
                'Panel capacity: ${_panelWatts.toStringAsFixed(0)} W each',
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
      appBar: AppBar(title: const Text('Solar Panel Load Estimation')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              children: [
                const CalculatorIntro(
                  eyebrow: 'Solar load',
                  title: 'Count what you run',
                  description: 'Add the number of each appliance, then read the panel count.',
                ),
                const SizedBox(height: 14),
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Column(
                    children: [
                      DropdownButtonFormField<double>(
                        initialValue: _splitAcTons,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Split AC capacity',
                        ),
                        items: _splitAcOptions
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text('$value ton'),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _splitAcTons = value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<double>(
                        initialValue: _inverterAcTons,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Inverter AC capacity',
                        ),
                        items: _inverterAcOptions
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text('$value ton'),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _inverterAcTons = value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<double>(
                        initialValue: _panelWatts,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Solar panel capacity',
                        ),
                        items: _panelOptions
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text('$value W'),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _panelWatts = value);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                  child: Column(
                    children: [
                      for (final item in _items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.$1,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 92,
                                child: TextField(
                                  controller: _counts[item.$2],
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  decoration: const InputDecoration(
                                    labelText: 'Count',
                                    isDense: true,
                                  ),
                                ),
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
            label: 'Calculate Solar Requirement',
            icon: Icons.solar_power_outlined,
            onPressed: _calculate,
          ),
        ],
      ),
    );
  }
}
