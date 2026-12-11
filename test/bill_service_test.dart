import 'package:billchecker/models/company.dart';
import 'package:billchecker/services/bill_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const reference = '12345678901234';

  const lesco = Company(
    id: 'LESCO001',
    name: 'LESCO',
    area: 'Lahore',
    logoAsset: '',
    billCode: 'lescobill',
  );
  const keLocal = Company(
    id: 'KESC0001',
    name: 'K-Electric',
    area: 'Karachi',
    logoAsset: '',
    billCode: 'kelectric',
  );
  const keOverseas = Company(
    id: 'KESC0001',
    name: 'K-ELECTRIC',
    area: 'Pay from outside Pakistan',
    logoAsset: '',
    billCode: 'KESC0001',
    group: CompanyGroup.overseasBill,
  );
  const waterOverseas = Company(
    id: 'RWASA',
    name: 'RWASA',
    area: 'Pay from outside Pakistan',
    logoAsset: '',
    billCode: 'RWASA',
    group: CompanyGroup.overseas,
  );

  group('BillService.billUri', () {
    test('builds PITC duplicate-bill links with the selected category', () {
      expect(
        BillService.billUri(
          company: lesco,
          referenceNumber: reference,
          category: 'Domestic',
        ).toString(),
        'https://bill.pitc.com.pk/lescobill/general?refno=$reference',
      );
      expect(
        BillService.billUri(
          company: lesco,
          referenceNumber: reference,
          category: 'Industrial',
        ).toString(),
        'https://bill.pitc.com.pk/lescobill/industrial?refno=$reference',
      );
    });

    test('keeps the special K-Electric local link', () {
      expect(
        BillService.billUri(
          company: keLocal,
          referenceNumber: reference,
          category: 'Domestic',
        ).toString(),
        'https://www.ke.com.pk/?reference=$reference',
      );
    });

    test('routes overseas companies to the HBLPay payment page', () {
      expect(
        BillService.billUri(
          company: keOverseas,
          referenceNumber: reference,
          category: 'Domestic',
        ).toString(),
        'https://www.hblpay.com/HBLPay/Payment/'
        '?company=KESC0001&reference=$reference',
      );
      expect(
        BillService.billUri(
          company: waterOverseas,
          referenceNumber: reference,
          category: 'Domestic',
        ).toString(),
        'https://www.hblpay.com/HBLPay/Payment/'
        '?company=RWASA&reference=$reference',
      );
    });
  });
}
