import 'package:flutter/material.dart';

import '../app_info.dart';
import '../ui/app_theme.dart';
import '../ui/motion.dart';

class HomeFooter extends StatelessWidget {
  const HomeFooter({
    required this.onAbout,
    required this.onDisclaimer,
    required this.onPrivacy,
    super.key,
  });

  final VoidCallback onAbout;
  final VoidCallback onDisclaimer;
  final VoidCallback onPrivacy;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.forest,
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                padding: const EdgeInsets.all(5),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                ),
                child: Image.asset('assets/images/brand_mark.png'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'ELECTRICITY BILL PAKISTAN',
                      style: AppTheme.display(
                        size: 15,
                        color: Colors.white,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'A convenient bill viewer and energy planner. Bill data is supplied by the respective utility websites.',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppColors.mint),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          FadeSlideIn(
            delay: const Duration(milliseconds: 120),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                PressableScale(
                  child: _FooterLink(label: 'About us', onTap: onAbout),
                ),
                PressableScale(
                  child: _FooterLink(label: 'Disclaimer', onTap: onDisclaimer),
                ),
                PressableScale(
                  child: _FooterLink(label: 'Privacy policy', onTap: onPrivacy),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: AppColors.deepForest),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.eco_rounded, size: 14, color: AppColors.primary),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Built for Pakistan and overseas providers · V: ${AppInfo.version}',
                  style: const TextStyle(
                    fontFamily: AppTheme.bodyFont,
                    color: AppColors.mint,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.deepForest,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          // 16dp vertical padding keeps the link at/over the 48dp minimum
          // touch target (9dp measured only ~36dp tall).
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontFamily: AppTheme.bodyFont,
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.north_east_rounded,
                size: 13,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
