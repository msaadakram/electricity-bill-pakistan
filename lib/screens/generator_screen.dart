import 'dart:async';

import 'package:flutter/material.dart';

import '../data/appliance_data.dart';
import '../services/appliance_usage_store.dart';
import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../ui/motion.dart';
import '../utils/calculations.dart';
import '../utils/parse.dart';
import '../widgets/appliance_picker.dart';
import '../widgets/calculator_parts.dart';

class GeneratorScreen extends StatefulWidget {
  const GeneratorScreen({super.key});

  @override
  State<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends State<GeneratorScreen> {
  final _store = ApplianceUsageStore();
  final Map<String, ApplianceUsage> _appliances = {};

  @override
  void initState() {
    super.initState();
    unawaited(_loadPersisted());
  }

  Future<void> _loadPersisted() async {
    final usages = await _store.loadAll(
      applianceDefinitions.map((definition) => definition.name),
    );
    if (!mounted) {
      return;
    }
    setState(() => _appliances.addAll(usages));
  }

  Future<void> _edit(ApplianceDefinition definition) async {
    final result = await showAppliancePicker(
      context,
      definition: definition,
      initialValue: _appliances[definition.name],
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() {
      if (result.removed) {
        _appliances.remove(definition.name);
      } else {
        _appliances[definition.name] = result.usage!;
      }
    });
    if (result.removed) {
      unawaited(_store.remove(definition.name));
    } else {
      unawaited(_store.save(result.usage!));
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
    if (!watts.isFinite) {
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
        title: const Text('Generator size'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Per-appliance breakdown, like the original result dialog.
              for (final usage in _appliances.values)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${usage.name} × ${formatNumber(usage.quantity)}',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${usage.runningWatts.toStringAsFixed(0)} W',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.forest,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const Divider(height: 20),
              FadeSlideIn(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: watts),
                  duration: AppMotion.slower,
                  curve: AppMotion.emphasized,
                  builder: (context, animated, child) {
                    // Reduced motion: show the final wattage immediately.
                    final shown = MediaQuery.disableAnimationsOf(context)
                        ? watts
                        : animated;
                    return Text(
                      '${shown.toStringAsFixed(0)} Watt',
                      style: AppTheme.display(size: 26, color: AppColors.ink),
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),
              FadeSlideIn(
                delay: const Duration(milliseconds: 90),
                child: Text(
                  'Generator Size Should be greater than '
                  '${(watts / 1000).toStringAsFixed(2)} KW',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    Navigator.of(context).pop();
                    await _store.clearAll(
                      applianceDefinitions.map((definition) => definition.name),
                    );
                    if (!mounted) {
                      return;
                    }
                    setState(_appliances.clear);
                    messenger.showSnackBar(
                      const SnackBar(content: Text('Values Deleted')),
                    );
                  },
                  child: const Text('Delete'),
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
                  description: 'Add the appliances that run during an outage to size the generator.',
                ),
                const SizedBox(height: 14),
                for (final (index, definition) in applianceDefinitions.indexed)
                  FadeSlideIn(
                    delay: Duration(milliseconds: 40 * (index > 8 ? 8 : index)),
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
                                    // Match the electricity screen: the icon
                                    // chip turns primary once the appliance
                                    // is added. It previously stayed pale on
                                    // an already-pale tile and disappeared.
                                    color:
                                        _appliances.containsKey(definition.name)
                                        ? AppColors.primary
                                        : AppColors.pale,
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
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _appliances[definition.name] == null
                                            ? 'Not included'
                                            : '${formatNumber(_appliances[definition.name]!.watts)} W × '
                                                  '${formatNumber(_appliances[definition.name]!.quantity)}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                RoundActionButton(
                                  icon: _appliances.containsKey(definition.name)
                                      ? Icons.edit_outlined
                                      : Icons.add_rounded,
                                  onTap: () => _edit(definition),
                                  size: 34,
                                  semanticLabel:
                                      _appliances.containsKey(definition.name)
                                      ? 'Edit ${definition.name}'
                                      : 'Add ${definition.name}',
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
