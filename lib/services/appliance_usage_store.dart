import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../utils/calculations.dart';

/// Persists calculator appliance entries between sessions, mirroring the
/// original app's SharedPrefHelper behaviour: each appliance's
/// wattage/quantity/hours triple and the electricity unit price survive
/// app restarts.
class ApplianceUsageStore {
  ApplianceUsageStore({this._preferences});

  final SharedPreferences? _preferences;

  static const _prefix = 'appliance_usage_v1_';

  /// Pref key for the electricity unit price (same name the original
  /// app uses: `unitPrice`).
  static const unitPriceKey = 'unitPrice';

  Future<SharedPreferences> get _prefs async =>
      _preferences ?? await SharedPreferences.getInstance();

  Future<Map<String, ApplianceUsage>> loadAll(Iterable<String> names) async {
    final preferences = await _prefs;
    final result = <String, ApplianceUsage>{};
    for (final name in names) {
      final raw = preferences.getString('$_prefix$name');
      if (raw == null || raw.isEmpty) {
        continue;
      }
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List<dynamic> && decoded.length == 3) {
          final watts = (decoded[0] as num?)?.toDouble();
          final quantity = (decoded[1] as num?)?.toDouble();
          final hours = (decoded[2] as num?)?.toDouble();
          if (watts != null &&
              quantity != null &&
              hours != null &&
              watts.isFinite &&
              quantity.isFinite &&
              hours.isFinite) {
            result[name] = ApplianceUsage(
              name: name,
              watts: watts,
              quantity: quantity,
              hoursPerDay: hours,
            );
          }
        }
      } on Object {
        // Corrupt entry: skip it rather than breaking the calculator.
      }
    }
    return result;
  }

  Future<void> save(ApplianceUsage usage) async {
    final preferences = await _prefs;
    await preferences.setString(
      '$_prefix${usage.name}',
      jsonEncode([usage.watts, usage.quantity, usage.hoursPerDay]),
    );
  }

  Future<void> remove(String name) async {
    final preferences = await _prefs;
    await preferences.remove('$_prefix$name');
  }

  Future<void> clearAll(Iterable<String> names) async {
    final preferences = await _prefs;
    for (final name in names) {
      await preferences.remove('$_prefix$name');
    }
  }

  Future<String> loadUnitPriceText() async {
    final preferences = await _prefs;
    return preferences.getString(unitPriceKey) ?? '';
  }

  Future<void> saveUnitPriceText(String text) async {
    final preferences = await _prefs;
    await preferences.setString(unitPriceKey, text);
  }
}
