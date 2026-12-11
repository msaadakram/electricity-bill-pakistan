import 'package:flutter/material.dart';

import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../ui/motion.dart';

class HomeHowItWorks extends StatelessWidget {
  const HomeHowItWorks({super.key});

  static const _steps = [
    (
      '01',
      'Pick your company',
      'Choose your DISCO from the list of supported providers.',
      ['Domestic', 'Industrial'],
    ),
    (
      '02',
      'Enter reference number',
      'Use the consumer number printed on your previous bill.',
      ['Last bill', 'E-bill'],
    ),
    (
      '03',
      'View your bill',
      'Check the due date, the charges and the amount to pay.',
      ['No sign-up', 'Secure'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final steps = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < _steps.length; index++)
          FadeSlideIn(
            delay: Duration(milliseconds: 90 + 90 * index),
            child: _Step(
              step: _steps[index],
              isLast: index == _steps.length - 1,
            ),
          ),
      ],
    );

    return DarkSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FadeSlideIn(
            child: SectionHeader(
              eyebrow: 'How it works',
              title: 'Three steps. One bill.',
              titleSize: 30,
              eyebrowColor: AppColors.primary,
              titleColor: Colors.white,
              description: 'Tell us your provider and your reference number. The bill breakdown appears the moment the utility page answers.',
              descriptionColor: AppColors.mint,
            ),
          ),
          const SizedBox(height: 28),
          LayoutBuilder(
            builder: (context, constraints) {
              const panel = _BillPreviewPanel();
              if (constraints.maxWidth < 620) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    steps,
                    const SizedBox(height: 10),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 360),
                      child: panel,
                    ),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: steps),
                  const SizedBox(width: 26),
                  Expanded(
                    flex: 6,
                    child: FadeSlideIn(
                      delay: const Duration(milliseconds: 360),
                      child: panel,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.step, required this.isLast});

  final (String, String, String, List<String>) step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  step.$1,
                  style: const TextStyle(
                    fontFamily: AppTheme.bodyFont,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ),
              if (!isLast)
                Expanded(
                  // deepForest on the forest section was ~1.2:1, almost
                  // invisible. Half-strength mint reads as a soft connector
                  // line while staying clearly visible.
                  child: Container(
                    width: 2,
                    color: AppColors.mint.withValues(alpha: 0.5),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.$2,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(color: Colors.white, fontSize: 18),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    step.$3,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: AppColors.mint),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final tag in step.$4)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.deepForest,
                            borderRadius: BorderRadius.circular(AppRadius.chip),
                          ),
                          child: Text(
                            tag,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BillPreviewPanel extends StatelessWidget {
  const _BillPreviewPanel();

  static const _cards = [
    ('01', 'FEB 2026', 'Billing month', Icons.calendar_month_rounded),
    ('02', 'Rs 2,450', 'Amount to pay', Icons.payments_outlined),
    ('03', 'UNPAID', 'Bill status', Icons.info_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      decoration: BoxDecoration(
        color: AppColors.deepForest,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'YOUR BILL AT A GLANCE',
                  style: AppTheme.display(
                    size: 17,
                    color: Colors.white,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth > 460;
              final tiles = [
                for (var index = 0; index < _cards.length; index++)
                  FadeSlideIn(
                    delay: Duration(milliseconds: 420 + 80 * index),
                    child: _PreviewTile(
                      index: _cards[index].$1,
                      value: _cards[index].$2,
                      label: _cards[index].$3,
                      icon: _cards[index].$4,
                    ),
                  ),
              ];
              if (wide) {
                // The panel sits inside a vertically unbounded scroll view, so
                // the row must measure its own intrinsic height before the
                // stretched tiles can share it.
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var index = 0; index < tiles.length; index++) ...[
                        if (index > 0) const SizedBox(width: 10),
                        Expanded(child: tiles[index]),
                      ],
                    ],
                  ),
                );
              }
              return Column(
                children: [
                  for (var index = 0; index < tiles.length; index++) ...[
                    if (index > 0) const SizedBox(height: 10),
                    tiles[index],
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PreviewTile extends StatelessWidget {
  const _PreviewTile({
    required this.index,
    required this.value,
    required this.label,
    required this.icon,
  });

  final String index;
  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            index,
            style: const TextStyle(
              // Ink on primary is 6.3:1; deepForest was only 3.1:1 for this
              // small label.
              color: AppColors.ink,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTheme.display(
                size: 22,
                color: AppColors.ink,
                letterSpacing: -0.8,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(icon, size: 14, color: AppColors.ink),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Updated live',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const RoundActionButton(
                icon: Icons.arrow_forward_rounded,
                onTap: null,
                size: 30,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
