import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class BillHistoryService {
  static const _prefix = 'bill_reference_history_';

  Future<List<String>> load(String companyId) async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString('$_prefix$companyId');
    if (raw == null || raw.isEmpty) {
      return const [];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) {
        return const [];
      }
      return decoded.whereType<String>().toList(growable: false);
    } on Object {
      // Corrupt or migrated history must never break the reference flow.
      return const [];
    }
  }

  /// Removes a single saved reference (the original app lets users delete
  /// individual history entries from its history list).
  Future<void> remove(String companyId, String referenceNumber) async {
    final preferences = await SharedPreferences.getInstance();
    final history = (await load(companyId))
        .where((entry) => entry != referenceNumber)
        .toList(growable: false);
    await preferences.setString('$_prefix$companyId', jsonEncode(history));
  }

  Future<void> save(String companyId, String referenceNumber) async {
    final preferences = await SharedPreferences.getInstance();
    final history = (await load(companyId)).toList(growable: true);
    history.remove(referenceNumber);
    history.insert(0, referenceNumber);
    await preferences.setString(
      '$_prefix$companyId',
      jsonEncode(history.take(10).toList(growable: false)),
    );
  }
}
