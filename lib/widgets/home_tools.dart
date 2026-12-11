import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../ui/motion.dart';

class HomeToolsSection extends StatelessWidget {
  const HomeToolsSection({
    required this.onElectricityBill,
    required this.onGenerator,
    required this.onSolarPlant,
    required this.onSolarLoad,
    required this.onBattery,
    required this.onWaterPump,
    required this.onEnergySaving,
    super.key,
  });

  final VoidCallback onElectricityBill;
  final VoidCallback onGenerator;
  final VoidCallback onSolarPlant;
  final VoidCallback onSolarLoad;
  final VoidCallback onBattery;
  final VoidCallback onWaterPump;
  final VoidCallback onEnergySaving;

  @override
  Widget build(BuildContext context) {
    final cards = <_ToolEntry>[
      _ToolEntry(
        icon: Icons.electrical_services_rounded,
        title: 'Electricity bill',
        caption: 'Monthly and yearly usage.',
        onTap: onElectricityBill,
      ),
      _ToolEntry(
        icon: Icons.power_outlined,
        title: 'Generator',
        caption: 'Load for generator sizing.',
        onTap: onGenerator,
      ),
      _ToolEntry(
        icon: Icons.solar_power_outlined,
        title: 'Solar plant',
        caption: 'Inverter, battery, panels.',
        onTap: onSolarPlant,
      ),
      _ToolEntry(
        icon: Icons.bolt_rounded,
        title: 'Solar load',
        caption: 'Panels for your devices.',
        onTap: onSolarLoad,
      ),
      _ToolEntry(
        icon: Icons.battery_charging_full_rounded,
        title: 'Battery life',
        caption: 'Backup time from capacity.',
        onTap: onBattery,
      ),
      _ToolEntry(
        icon: Icons.water_drop_outlined,
        title: 'Water pump',
        caption: 'Power from flow and head.',
        onTap: onWaterPump,
      ),
    ];

    return Container(
      width: double.infinity,
      color: AppColors.pale,
      padding: const EdgeInsets.fromLTRB(20, 34, 20, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            eyebrow: 'Energy tools',
            title: 'Save power. Save money.',
            titleSize: 30,
            description:
                'Every plan ships with its own calculator. Estimate consumption, size a generator or solar plant and find simple ways to cut the monthly bill.',
          ),
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth > 620 ? 3 : 2;
              final cellWidth =
                  (constraints.maxWidth - 12 * (columns - 1)) / columns;
              // Keep the original proportions on roomy screens, but grow the
              // cells on narrow displays and with large text so the caption
              // and OPEN row never get squeezed out of the card.
              final scaler = MediaQuery.textScalerOf(context);
              final minimumHeight =
                  130 +
                  scaler.scale(14.5) * 1.35 +
                  scaler.scale(11.5) * 1.3 * 2 +
                  6;
              final cellHeight = math.max(cellWidth / 0.85, minimumHeight);
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: cards.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: cellHeight,
                ),
                itemBuilder: (context, index) => FadeSlideIn(
                  delay: Duration(milliseconds: 55 * index),
                  child: PressableScale(
                    child: _ToolCard(entry: cards[index]),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          _EnergySavingBanner(onTap: onEnergySaving),
        ],
      ),
    );
  }
}

class _ToolEntry {
  const _ToolEntry({
    required this.icon,
    required this.title,
    required this.caption,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String caption;
  final VoidCallback onTap;
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({required this.entry});

  final _ToolEntry entry;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.mint,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: entry.onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.surface, AppColors.paleAlt],
                  ),
                  borderRadius: BorderRadius.all(Radius.circular(15)),
                ),
                child: Icon(entry.icon, color: AppColors.forest, size: 23),
              ),
              const SizedBox(height: 12),
              Text(
                entry.title.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 4),
              Flexible(
                child: Text(
                  entry.caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.deepForest,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'OPEN',
                      style: TextStyle(
                        fontFamily: AppTheme.bodyFont,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                        color: AppColors.deepForest,
                      ),
                    ),
                  ),
                  Container(
                    width: 26,
                    height: 26,
                    decoration: const BoxDecoration(
                      color: AppColors.ink,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EnergySavingBanner extends StatelessWidget {
  const _EnergySavingBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      child: Material(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(AppRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Row(
              children: [
                AmbientPulse(
                  minScale: 0.9,
                  maxScale: 1.12,
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.energy_savings_leaf_outlined,
                      color: AppColors.ink,
                      size: 23,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'ENERGY SAVING',
                        style: AppTheme.display(
                          size: 16,
                          color: Colors.white,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Ten practical ways to lower the monthly bill.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.mint,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                const RoundActionButton(
                  icon: Icons.arrow_forward_rounded,
                  onTap: null,
                  size: 34,
                  background: AppColors.primary,
                  foreground: AppColors.ink,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
