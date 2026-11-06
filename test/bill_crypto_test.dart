import 'dart:convert';

import 'package:billchecker/data/bill_api_config.dart';
import 'package:billchecker/utils/bill_crypto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BillCrypto', () {
    test('decrypts the bill inquiry base url payload', () {
      final decrypted = BillCrypto.decrypt(
        BillApiConfig.billInquiryBaseUrlPayload,
        BillApiConfig.encryptionPassphrase,
      );

      expect(decrypted, 'https://www.hblpay.com/HBLPay/Payment/ ');
    });

    test('decrypts the wapda company list payload', () {
      final decrypted = BillCrypto.decrypt(
        BillApiConfig.wapdaCompaniesPayload,
        BillApiConfig.encryptionPassphrase,
      );

      expect(decrypted, isNotNull);
      final companies = jsonDecode(decrypted!) as List<dynamic>;
      expect(companies, hasLength(12));
      expect(
        companies.map((company) => (company as Map<String, dynamic>)['id']),
        containsAll(<String>[
          'AJKED002',
          'NIESCO01',
          'KESC0001',
          'KESC0002',
          'LESCO001',
          'SEPCO001',
        ]),
      );
    });

    test('decrypts the water and internet company payloads', () {
      final water = BillCrypto.decrypt(
        BillApiConfig.waterCompaniesPayload,
        BillApiConfig.encryptionPassphrase,
      );
      final internet = BillCrypto.decrypt(
        BillApiConfig.internetCompaniesPayload,
        BillApiConfig.encryptionPassphrase,
      );

      expect(water, contains('WASAR001'));
      expect(water, contains('KWSB0001'));
      expect(internet, contains('NAYATEL1'));
      expect(internet, contains('PTCL0000'));
    });

    test('round trips encrypted payloads', () {
      const plainText = 'Electricity Bill Check • بل • 44 units';
      final payload = BillCrypto.encrypt(
        plainText: plainText,
        passphrase: BillApiConfig.encryptionPassphrase,
      );

      expect(
        BillCrypto.decrypt(payload, BillApiConfig.encryptionPassphrase),
        plainText,
      );
    });

    test('returns null for malformed or wrongly keyed payloads', () {
      final payload = BillCrypto.encrypt(
        plainText: 'hello world',
        passphrase: BillApiConfig.encryptionPassphrase,
      );

      expect(BillCrypto.decrypt('not-a-payload', 'pass'), isNull);
      expect(BillCrypto.decrypt('AAAA:BBBB', 'pass'), isNull);
      expect(BillCrypto.decrypt(payload, 'UyrstckBnm#lzx&Apw*000'), isNull);
    });
  });
}
