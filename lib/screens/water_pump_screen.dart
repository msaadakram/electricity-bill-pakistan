import 'package:flutter/material.dart';

import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../utils/calculations.dart';
import '../utils/parse.dart';
import '../widgets/calculator_parts.dart';

class WaterPumpScreen extends StatefulWidget {
  const WaterPumpScreen({super.key});

  @override
  State<WaterPumpScreen> createState() => _WaterPumpScreenState();
}

class _WaterPumpScreenState extends State<WaterPumpScreen> {
  final _flow = TextEditingController(text: '100');
  final _head = TextEditingController(text: '50');
  PumpPowerUnit _unit = PumpPowerUnit.horsepower;

  @override
  void dispose() {
    _flow.dispose();
    _head.dispose();
    super.dispose();
  }

  void _calculate() {
    final flow = parseFiniteDouble(_flow.text);
    final head = parseFiniteDouble(_head.text);
    if (flow == null || head == null || flow <= 0 || head <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid flow rate and head height.'),
        ),
      );
      return;
    }
    final power = waterPumpPower(
      flowGallonsPerMinute: flow,
      headFeet: head,
      outputUnit: _unit,
    );
    if (!power.isFinite) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('These values are too large. Please reduce them.'),
        ),
      );
      return;
    }
    final unitText = switch (_unit) {
      PumpPowerUnit.horsepower => 'hp',
      PumpPowerUnit.watts => 'W',
      PumpPowerUnit.kilowatts => 'kW',
    };
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Water pump power'),
        content: SingleChildScrollView(
          child: ResultStat(
            label: 'Required output',
            value: '${power.toStringAsFixed(3)} $unitText',
            icon: Icons.water_drop_outlined,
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
      appBar: AppBar(title: const Text('Water Pump Horsepower')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              children: [
                const CalculatorIntro(
                  eyebrow: 'Water pump',
                  title: 'How much power is needed?',
                  description: 'Enter the flow rate you need and the height the pump must lift.',
                ),
                const SizedBox(height: 14),
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Column(
                    children: [
                      TextField(
                        controller: _flow,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Flow rate (gallons per minute)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _head,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Total head (feet)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<PumpPowerUnit>(
                        initialValue: _unit,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Result unit',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: PumpPowerUnit.horsepower,
                            child: Text(
                              'Horsepower (hp)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DropdownMenuItem(
                            value: PumpPowerUnit.watts,
                            child: Text(
                              'Watts (W)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DropdownMenuItem(
                            value: PumpPowerUnit.kilowatts,
                            child: Text(
                              'Kilowatts (kW)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _unit = value);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          CalculatorActionBar(
            label: 'Calculate Pump Power',
            icon: Icons.water_drop_outlined,
            onPressed: _calculate,
          ),
        ],
      ),
    );
  }
}
