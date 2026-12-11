import 'package:flutter/material.dart';

import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../ui/motion.dart';

class EnergySavingScreen extends StatelessWidget {
  const EnergySavingScreen({super.key});

  static const tips = [
    (
      'Switch off unnecessary lights',
      'Turn lights off as soon as you leave a room.',
    ),
    (
      'Use natural daylight',
      'Arrange rooms so daylight can reach working areas.',
    ),
    (
      'Use water efficiently',
      'Shorter showers and full washing loads reduce pump use.',
    ),
    ('Unplug idle appliances', 'Standby power can add up across many devices.'),
    (
      'Set the geyser thermostat carefully',
      'Avoid continuously heating an empty tank.',
    ),
    (
      'Wash clothes in cold water',
      'Use cold water whenever the clothes allow it.',
    ),
    (
      'Maintain the refrigerator',
      'Leave airflow around the coils and avoid overfilling.',
    ),
    (
      'Use the microwave wisely',
      'Use it for small portions instead of long cycles.',
    ),
    (
      'Choose efficient appliances',
      'Look for low-power and energy-star labels.',
    ),
    (
      'Schedule heavy appliances',
      'Run washing machines and dishwashers during cooler, off-peak hours.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Energy Saving Tips')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
        children: [
          const FadeSlideIn(
            child: Eyebrow('Save energy', color: AppColors.deepForest),
          ),
          const SizedBox(height: 10),
          const FadeSlideIn(
            delay: Duration(milliseconds: 60),
            child: DisplayHeading(
              lines: [
                DisplayLine('CUT THE', color: AppColors.ink),
                // primaryText instead of primary (2.2:1 on background).
                DisplayLine('WASTE.', color: AppColors.primaryText),
              ],
              size: 34,
            ),
          ),
          const SizedBox(height: 10),
          FadeSlideIn(
            delay: const Duration(milliseconds: 120),
            child: Text(
              'Ten small changes that lower the monthly bill without changing the way you live.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 20),
          for (var index = 0; index < tips.length; index++)
            FadeSlideIn(
              delay: Duration(milliseconds: 150 + 50 * (index > 8 ? 8 : index)),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _TipCard(index: index, tip: tips[index]),
              ),
            ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.index, required this.tip});

  final int index;
  final (String, String) tip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: index.isEven ? AppColors.surface : AppColors.pale,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.ink,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tip.$1, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(tip.$2, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
