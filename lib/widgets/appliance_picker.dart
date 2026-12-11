import 'package:flutter/material.dart';

import '../data/appliance_data.dart';
import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../utils/calculations.dart';
import '../utils/parse.dart';

/// Outcome of the appliance editor. A null result means the user cancelled;
/// [removed] distinguishes deleting an existing appliance from saving one.
class AppliancePickerResult {
  const AppliancePickerResult.saved(ApplianceUsage this.usage)
    : removed = false;

  const AppliancePickerResult.removed() : usage = null, removed = true;

  final ApplianceUsage? usage;
  final bool removed;
}

Future<AppliancePickerResult?> showAppliancePicker(
  BuildContext context, {
  required ApplianceDefinition definition,
  ApplianceUsage? initialValue,
}) {
  return showDialog<AppliancePickerResult>(
    context: context,
    builder: (context) => _AppliancePickerDialog(
      definition: definition,
      initialValue: initialValue,
    ),
  );
}

class _AppliancePickerDialog extends StatefulWidget {
  const _AppliancePickerDialog({required this.definition, this.initialValue});

  final ApplianceDefinition definition;
  final ApplianceUsage? initialValue;

  @override
  State<_AppliancePickerDialog> createState() => _AppliancePickerDialogState();
}

class _AppliancePickerDialogState extends State<_AppliancePickerDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _wattsController;
  late final TextEditingController _quantityController;
  late final TextEditingController _hoursController;

  @override
  void initState() {
    super.initState();
    final initialValue = widget.initialValue;
    _wattsController = TextEditingController(
      text: formatNumber(initialValue?.watts ?? widget.definition.defaultWatts),
    );
    _quantityController = TextEditingController(
      text: (initialValue?.quantity ?? 1).toStringAsFixed(0),
    );
    _hoursController = TextEditingController(
      text: formatNumber(initialValue?.hoursPerDay ?? 1),
    );
  }

  @override
  void dispose() {
    // Controllers live as long as the dialog widget, which includes the
    // route's exit animation. Disposing them when the showDialog future
    // completes used to tear them down while the fields were still building.
    _wattsController.dispose();
    _quantityController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final watts = parseFiniteDouble(_wattsController.text);
    final quantity = parseFiniteInt(_quantityController.text);
    final hours = parseFiniteDouble(_hoursController.text);
    if (watts == null || quantity == null || hours == null) {
      return;
    }
    Navigator.of(context).pop(
      AppliancePickerResult.saved(
        ApplianceUsage(
          name: widget.definition.name,
          watts: watts,
          quantity: quantity.toDouble(),
          hoursPerDay: hours,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(widget.definition.icon, color: AppColors.ink, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.definition.name,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ],
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _wattsController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Wattage',
                  suffixText: 'watt',
                ),
                validator: (value) {
                  final number = parseFiniteDouble(value ?? '');
                  if (number == null || number <= 0) {
                    return 'Enter a valid wattage';
                  }
                  if (number > 1000000) {
                    return 'Wattage must be 1,000,000 W or less';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Number of items'),
                validator: (value) {
                  final number = parseFiniteInt(value ?? '');
                  if (number == null || number <= 0) {
                    return 'Enter a whole number of items';
                  }
                  if (number > 10000) {
                    return 'Quantity must be 10,000 or less';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _hoursController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Usage per day',
                  suffixText: 'hours',
                ),
                validator: (value) {
                  final number = parseFiniteDouble(value ?? '');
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
        if (widget.initialValue != null)
          TextButton(
            onPressed: () =>
                Navigator.of(context)
                    .pop(const AppliancePickerResult.removed()),
            child: const Text(
              'Remove',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        PillButton(label: 'Save', icon: Icons.check_rounded, onPressed: _save),
      ],
    );
  }
}
