import 'package:flutter/material.dart';

import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../ui/motion.dart';

class HomeHero extends StatelessWidget {
  const HomeHero({
    required this.onFindCompany,
    required this.onCalculators,
    required this.pakistanCount,
    required this.overseasCount,
    super.key,
  });

  final VoidCallback onFindCompany;
  final VoidCallback onCalculators;
  final int pakistanCount;
  final int overseasCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primaryLight,
            AppColors.softGreen,
          ],
          stops: [0, 0.58, 1],
        ),
      ),
      child: Stack(
        children: [
          const Positioned(
            right: -80,
            top: -90,
            child: AmbientDrift(
              phase: 0,
              child: _Glow(size: 250, color: Colors.white),
            ),
          ),
          const Positioned(
            left: -70,
            top: 180,
            child: AmbientDrift(
              phase: 0.5,
              amplitude: 14,
              period: Duration(seconds: 11),
              child: _Glow(size: 190, color: AppColors.mint),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 34),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FadeSlideIn(
                  delay: Duration(milliseconds: 40),
                  child: _HeroEyebrow(),
                ),
                const SizedBox(height: 18),
                const FadeSlideIn(
                  delay: Duration(milliseconds: 110),
                  offset: Offset(0, 0.12),
                  child: DisplayHeading(
                    lines: [
                      DisplayLine('KNOW YOUR', color: AppColors.ink),
                      // White on this gradient was only ~2.1-2.4:1. Forest
                      // passes AA on every gradient stop and keeps the
                      // two-tone headline.
                      DisplayLine('BILL.', color: AppColors.forest),
                    ],
                    size: 40,
                  ),
                ),
                const SizedBox(height: 14),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 180),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 330),
                    child: Text(
                      'Duplicate bills for Pakistan and overseas providers, plus the calculators that size your generator, solar plant and battery.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        // deepForest was only ~3.1-3.6:1 on the gradient for
                        // this body text; ink passes AA on every stop.
                        color: AppColors.ink,
                        fontWeight: FontWeight.w600,
                        height: 1.55,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 250),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      PillButton(
                        label: 'Find my company',
                        icon: Icons.arrow_forward_rounded,
                        onPressed: onFindCompany,
                      ),
                      PillButton(
                        label: 'Open calculators',
                        variant: PillVariant.outline,
                        onPressed: onCalculators,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 320),
                  child: _HeroStats(
                    pakistanCount: pakistanCount,
                    overseasCount: overseasCount,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.13),
      ),
    );
  }
}

class _HeroEyebrow extends StatelessWidget {
  const _HeroEyebrow();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AmbientPulse(
            minScale: 0.7,
            maxScale: 1.4,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                // deepForest on the white pill (7.3:1) instead of primary
                // (2.4:1), so the pulsing dot stays clearly visible.
                color: AppColors.deepForest,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'BILL VIEWER · ENERGY TOOLS',
                maxLines: 1,
                softWrap: false,
                style: AppTheme.eyebrow(color: AppColors.deepForest, size: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStats extends StatelessWidget {
  const _HeroStats({required this.pakistanCount, required this.overseasCount});

  final int pakistanCount;
  final int overseasCount;

  @override
  Widget build(BuildContext context) {
    final stats = <(String, String, int?)>[
      ('$pakistanCount', 'Pakistan DISCOs', pakistanCount),
      ('$overseasCount', 'Overseas', overseasCount),
      ('06', 'Calculators', null),
    ];

    // Ink on the translucent white pill over the gradient passes AA; the
    // previous white values were ~1.8-2.0:1 and the deepForest labels
    // ~3.6-4.1:1, both below the minimum for their text sizes.
    final valueStyle = AppTheme.display(
      size: 22,
      color: AppColors.ink,
      letterSpacing: -0.8,
    );

    Widget statValue((String, String, int?) stat) {
      final count = stat.$3;
      if (count == null) {
        return Text(stat.$1, style: valueStyle);
      }
      return AnimatedCounter(value: count, style: valueStyle);
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          for (var index = 0; index < stats.length; index++) ...[
            if (index > 0)
              Container(
                width: 1,
                height: 30,
                color: AppColors.ink.withValues(alpha: 0.35),
              ),
            Expanded(
              child: Column(
                children: [
                  statValue(stats[index]),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      stats[index].$2.toUpperCase(),
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: AppTheme.bodyFont,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.9,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
