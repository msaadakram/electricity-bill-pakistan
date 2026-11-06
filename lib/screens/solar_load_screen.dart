import 'package:flutter/material.dart';

import '../ui/app_theme.dart';
import '../ui/design.dart';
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

  int _count(String key) =>
      int.tryParse(_counts[key]?.text.trim() ?? '0')?.clamp(0, 10000) ?? 0;

  double _splitAcWatts() {
    const values = [1800.0, 2400.0, 3000.0, 7500.0, 8000.0];
    return values[_splitAcOptions.indexOf(_splitAcTons)];
  }

  double _inverterAcWatts() {
    const values = [1000.0, 1500.0, 2000.0];
    return values[_inverterAcOptions.indexOf(_inverterAcTons)];
  }

  void _calculate() {
    var totalWatts = 0.0;
    totalWatts += _count('inverteracs') * _inverterAcWatts();
    totalWatts += _count('splitacs') * _splitAcWatts();
    totalWatts += _count('irons') * 1000;
    totalWatts += _count('waterpump') * 700;
    totalWatts += _count('washingmachine') * 800;
    totalWatts += _count('tubelights') * 40;
    totalWatts += _count('engrysaver') * 25;
    totalWatts += _count('ledbulb') * 7;
    totalWatts += _count('freezers') * 350;
    totalWatts += _count('refrigerators') * 350;
    totalWatts += _count('computers') * 250;
    totalWatts += _count('ledtv') * 50;
    totalWatts += _count('tv') * 250;
    totalWatts += _count('fan') * 100;

    final panelCount = totalWatts == 0
        ? 0
        : (totalWatts / _panelWatts).floor() + 1;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Solar load estimate'),
        content: Column(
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
                  description:
                      'Add the number of each appliance, then read the panel count.',
                ),
                const SizedBox(height: 14),
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Column(
                    children: [
                      DropdownButtonFormField<double>(
                        initialValue: _splitAcTons,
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
