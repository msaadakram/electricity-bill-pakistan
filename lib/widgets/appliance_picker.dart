import 'package:flutter/material.dart';

import '../data/appliance_data.dart';
import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../utils/calculations.dart';

Future<ApplianceUsage?> showAppliancePicker(
  BuildContext context, {
  required ApplianceDefinition definition,
  ApplianceUsage? initialValue,
}) {
  final wattsController = TextEditingController(
    text: (initialValue?.watts ?? definition.defaultWatts).toStringAsFixed(0),
  );
  final quantityController = TextEditingController(
    text: (initialValue?.quantity ?? 1).toStringAsFixed(0),
  );
  final hoursController = TextEditingController(
    text: (initialValue?.hoursPerDay ?? 1).toStringAsFixed(1),
  );
  final formKey = GlobalKey<FormState>();

  return showDialog<ApplianceUsage>(
    context: context,
    builder: (context) => AlertDialog(
      title: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              definition.icon,
              color: AppColors.ink,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              definition.name,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ],
      ),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: wattsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Wattage',
                  suffixText: 'watt',
                ),
                validator: (value) {
                  final number = double.tryParse(value ?? '');
                  if (number == null || number <= 0) {
                    return 'Enter a valid wattage';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Number of items'),
                validator: (value) {
                  final number = double.tryParse(value ?? '');
                  if (number == null || number <= 0) {
                    return 'Enter a valid quantity';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: hoursController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Usage per day',
                  suffixText: 'hours',
                ),
                validator: (value) {
                  final number = double.tryParse(value ?? '');
                  if (number == null || number < 0 || number > 24) {
                    return 'Enter hours between 0 and 24';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        PillButton(
          label: 'Save',
          icon: Icons.check_rounded,
          onPressed: () {
            if (!formKey.currentState!.validate()) {
              return;
            }
            Navigator.of(context).pop(
              ApplianceUsage(
                name: definition.name,
                watts: double.parse(wattsController.text),
                quantity: double.parse(quantityController.text),
                hoursPerDay: double.parse(hoursController.text),
              ),
            );
          },
        ),
      ],
    ),
  ).whenComplete(() {
    wattsController.dispose();
    quantityController.dispose();
    hoursController.dispose();
  });
}
