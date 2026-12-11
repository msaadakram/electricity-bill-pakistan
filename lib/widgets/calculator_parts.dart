import 'package:flutter/material.dart';

import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../ui/motion.dart';

class CalculatorIntro extends StatelessWidget {
  const CalculatorIntro({
    required this.eyebrow,
    required this.title,
    this.description,
    super.key,
  });

  final String eyebrow;
  final String title;
  final String? description;

  @override
  Widget build(BuildContext context) {
    return FadeSlideIn(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
        decoration: BoxDecoration(
          color: AppColors.pale,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Eyebrow(eyebrow, color: AppColors.deepForest),
            const SizedBox(height: 10),
            Text(title, style: Theme.of(context).textTheme.headlineMedium),
            if (description != null) ...[
              const SizedBox(height: 8),
              Text(description!, style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

class ResultStat extends StatelessWidget {
  const ResultStat({
    required this.label,
    required this.value,
    this.icon,
    this.accent = AppColors.primary,
    super.key,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return FadeSlideIn(
      offset: const Offset(0, 0.05),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: accent,
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: AppColors.ink),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      // Forest on the primary accent is 5.1:1; deepForest
                      // was only 3.1:1 for this small label.
                      color: AppColors.forest,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: AppTheme.display(
                      size: 21,
                      color: AppColors.ink,
                      letterSpacing: -0.7,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Numeric field with a unit dropdown beside it, matching the original
/// calculators' EditText + unit Spinner rows.
class UnitNumberField extends StatelessWidget {
  const UnitNumberField({
    required this.controller,
    required this.label,
    required this.units,
    required this.unitIndex,
    required this.onUnitChanged,
    this.enabled = true,
    this.helperText,
    this.wholeNumber = false,
    super.key,
  });

  final TextEditingController controller;
  final String label;

  /// Unit labels in conversion-table order (see calculations.dart).
  final List<String> units;
  final int unitIndex;
  final ValueChanged<int> onUnitChanged;
  final bool enabled;
  final String? helperText;
  final bool wholeNumber;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              enabled: enabled,
              keyboardType: wholeNumber
                  ? TextInputType.number
                  : const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: label,
                helperText: helperText,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 92,
            child: DropdownButtonFormField<int>(
              initialValue: unitIndex,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Unit'),
              items: [
                for (var i = 0; i < units.length; i++)
                  DropdownMenuItem(
                    value: i,
                    child: Text(
                      units[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: enabled
                  ? (value) {
                      if (value != null) {
                        onUnitChanged(value);
                      }
                    }
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class CalculatorActionBar extends StatelessWidget {
  const CalculatorActionBar({
    required this.label,
    required this.icon,
    required this.onPressed,
    super.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        color: AppColors.background,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
        child: PillButton(
          label: label,
          icon: icon,
          expand: true,
          onPressed: onPressed,
        ),
      ),
    );
  }
}
