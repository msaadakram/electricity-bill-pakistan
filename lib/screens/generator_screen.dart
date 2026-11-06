import 'package:flutter/material.dart';

import '../data/appliance_data.dart';
import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../ui/motion.dart';
import '../utils/calculations.dart';
import '../widgets/appliance_picker.dart';
import '../widgets/calculator_parts.dart';

class GeneratorScreen extends StatefulWidget {
  const GeneratorScreen({super.key});

  @override
  State<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends State<GeneratorScreen> {
  final Map<String, ApplianceUsage> _appliances = {};

  Future<void> _edit(ApplianceDefinition definition) async {
    final result = await showAppliancePicker(
      context,
      definition: definition,
      initialValue: _appliances[definition.name],
    );
    if (result != null) {
      setState(() => _appliances[definition.name] = result);
    }
  }

  void _calculate() {
    if (_appliances.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one appliance.')),
      );
      return;
    }
    final watts = generatorSizeWatts(_appliances.values);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Generator size'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FadeSlideIn(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: watts),
                duration: AppMotion.slower,
                curve: AppMotion.emphasized,
                builder: (context, animated, child) {
                  return Text(
                    '${animated.toStringAsFixed(0)} Watt',
                    style: AppTheme.display(size: 26, color: AppColors.ink),
                  );
                },
              ),
            ),
            const SizedBox(height: 6),
            FadeSlideIn(
              delay: const Duration(milliseconds: 90),
              child: Text(
                '${(watts / 1000).toStringAsFixed(2)} kW running load',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 14),
            FadeSlideIn(
              delay: const Duration(milliseconds: 170),
              child: const Text(
                'Choose a generator with at least this running load and additional starting headroom.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.forest, height: 1.45),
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
      appBar: AppBar(title: const Text('Home Generator Design')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              children: [
                const CalculatorIntro(
                  eyebrow: 'Generator sizing',
                  title: 'What must stay running?',
                  description:
                      'Add the appliances that run during an outage to size the generator.',
                ),
                const SizedBox(height: 14),
                for (final definition in applianceDefinitions)
                  FadeSlideIn(
                    delay: Duration(
                      milliseconds: 40 *
                          (applianceDefinitions.indexOf(definition) > 8
                              ? 8
                              : applianceDefinitions.indexOf(definition)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: Material(
                        color: _appliances.containsKey(definition.name)
                            ? AppColors.pale
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.chip),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _edit(definition),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 13, 12, 13),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: AppColors.pale,
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  child: Icon(
                                    definition.icon,
                                    size: 20,
                                    color: AppColors.forest,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        definition.name,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _appliances[definition.name] == null
                                            ? 'Not included'
                                            : '${_appliances[definition.name]!.watts.toStringAsFixed(0)} W × ${_appliances[definition.name]!.quantity.toStringAsFixed(0)}',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                RoundActionButton(
                                  icon: Icons.edit_outlined,
                                  onTap: () => _edit(definition),
                                  size: 34,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          CalculatorActionBar(
            label: 'Calculate Generator Size',
            icon: Icons.power_outlined,
            onPressed: _calculate,
          ),
        ],
      ),
    );
  }
}
