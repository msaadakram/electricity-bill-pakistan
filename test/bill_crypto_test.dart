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
