import 'dart:convert';

import 'package:billchecker/services/bill_history_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, String>{}));

  test('saves newest first, de-duplicates and caps at ten entries', () async {
    final service = BillHistoryService();

    for (var index = 0; index < 12; index++) {
      await service.save('company', 'reference-$index');
    }
    await service.save('company', 'reference-5');

    final history = await service.load('company');
    expect(history, hasLength(10));
    expect(history.first, 'reference-5');
    expect(history.where((entry) => entry == 'reference-5'), hasLength(1));
  });

  test('ignores corrupt or unexpected stored values', () async {
    SharedPreferences.setMockInitialValues(<String, String>{
      'bill_reference_history_broken_json': 'not json',
      'bill_reference_history_object': '{"unexpected":true}',
    });

    final service = BillHistoryService();
    expect(await service.load('broken_json'), isEmpty);
    expect(await service.load('object'), isEmpty);
  });

  test('removes a single entry and leaves the rest untouched', () async {
    final service = BillHistoryService();
    await service.save('company', '1111111111');
    await service.save('company', '2222222222');
    await service.save('company', '3333333333');

    await service.remove('company', '2222222222');

    expect(await service.load('company'), ['3333333333', '1111111111']);
  });

  test('keeps only string entries from a mixed list', () async {
    SharedPreferences.setMockInitialValues(<String, String>{
      'bill_reference_history_mixed': jsonEncode(['123', 4, null, '456']),
    });

    expect(await BillHistoryService().load('mixed'), ['123', '456']);
  });
}
