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
  final _length = TextEditingController(text: '12');
  final _width = TextEditingController(text: '10');
  final _height = TextEditingController(text: '8');
  final _people = TextEditingController(text: '2');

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
      lengthFeet: length,
      widthFeet: width,
      heightFeet: height,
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
                value: '${tons.toStringAsFixed(2)} ton',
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
                  description: 'Measure the room in feet and count the people who use it.',
                ),
                const SizedBox(height: 14),
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Column(
                    children: [
                      _Field(controller: _length, label: 'Room length (feet)'),
                      _Field(controller: _width, label: 'Room width (feet)'),
                      _Field(controller: _height, label: 'Room height (feet)'),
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
