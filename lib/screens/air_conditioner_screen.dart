import 'package:flutter/material.dart';

import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../utils/calculations.dart';
import '../utils/parse.dart';
import '../widgets/calculator_parts.dart';

class AirConditionerScreen extends StatefulWidget {
  const AirConditionerScreen({super.key});

  @override
  State<AirConditionerScreen> createState() => _AirConditionerScreenState();
}

class _AirConditionerScreenState extends State<AirConditionerScreen> {
  // Original defaults: height "8" and persons "1", length/width empty.
  final _length = TextEditingController();
  final _width = TextEditingController();
  final _height = TextEditingController(text: '8');
  final _people = TextEditingController(text: '1');
  int _lengthUnit = 0;
  int _widthUnit = 0;
  int _heightUnit = 0;

  @override
  void dispose() {
    _length.dispose();
    _width.dispose();
    _height.dispose();
    _people.dispose();
    super.dispose();
  }

  void _calculate() {
    final length = parseFiniteDouble(_length.text);
    final width = parseFiniteDouble(_width.text);
    final height = parseFiniteDouble(_height.text);
    final people = parseFiniteInt(_people.text);
    if (length == null ||
        width == null ||
        height == null ||
        people == null ||
        length <= 0 ||
        width <= 0 ||
        height <= 0 ||
        people <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter valid room dimensions.')),
      );
      return;
    }

    final tons = requiredAcTons(
      lengthFeet: lengthToFeet(length, _lengthUnit),
      widthFeet: lengthToFeet(width, _widthUnit),
      heightFeet: lengthToFeet(height, _heightUnit),
      people: people,
    );
    if (!tons.isFinite) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('These dimensions are too large. Please reduce them.'),
        ),
      );
      return;
    }
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Recommended AC size'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ResultStat(
                label: 'Required capacity',
                value: '${tons.toStringAsFixed(4)} ton',
                icon: Icons.ac_unit_rounded,
              ),
              const SizedBox(height: 12),
              const Text(
                'Room size and occupancy are included in the estimate. Climate and room insulation can change the final choice.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.forest, height: 1.45),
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
      appBar: AppBar(title: const Text('AC Size Calculator')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              children: [
                const CalculatorIntro(
                  eyebrow: 'Air conditioning',
                  title: 'How big is the room?',
                  description:
                      'Measure the room and count the people who use it.',
                ),
                const SizedBox(height: 14),
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Column(
                    children: [
                      UnitNumberField(
                        controller: _length,
                        label: 'Room length',
                        units: lengthUnitLabels,
                        unitIndex: _lengthUnit,
                        onUnitChanged: (value) =>
                            setState(() => _lengthUnit = value),
                      ),
                      UnitNumberField(
                        controller: _width,
                        label: 'Room width',
                        units: lengthUnitLabels,
                        unitIndex: _widthUnit,
                        onUnitChanged: (value) =>
                            setState(() => _widthUnit = value),
                      ),
                      UnitNumberField(
                        controller: _height,
                        label: 'Room height',
                        units: lengthUnitLabels,
                        unitIndex: _heightUnit,
                        onUnitChanged: (value) =>
                            setState(() => _heightUnit = value),
                      ),
                      _Field(
                        controller: _people,
                        label: 'Number of people',
                        wholeNumber: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          CalculatorActionBar(
            label: 'Calculate AC Size',
            icon: Icons.ac_unit_rounded,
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
