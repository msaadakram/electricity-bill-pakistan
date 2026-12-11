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
  const iesco = Company(
    id: 'IESCO001',
    name: 'IESCO',
    area: 'Islamabad',
    logoAsset: '',
    billCode: 'iescobill',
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
          company: iesco,
          referenceNumber: reference,
          category: 'Domestic',
        ).toString(),
        'https://bill.pitc.com.pk/iescobill/general?refno=$reference',
      );
      expect(
        BillService.billUri(
          company: iesco,
          referenceNumber: reference,
          category: 'Industrial',
        ).toString(),
        'https://bill.pitc.com.pk/iescobill/industrial?refno=$reference',
      );
    });

    test('builds LESCO BillNew links from the split reference number', () {
      // Original app: BatchNo=ref[0:2], SubDiv=ref[2:7], RefNo=ref[7:],
      // RU=U (Urban) or R (Rural) instead of a PITC link.
      expect(
        BillService.billUri(
          company: lesco,
          referenceNumber: reference,
          category: 'U',
        ).toString(),
        'http://www.lesco.gov.pk:36269/BillNew.aspx'
        '?BatchNo=12&SubDiv=34567&RefNo=8901234&RU=U',
      );
      expect(
        BillService.billUri(
          company: lesco,
          referenceNumber: reference,
          category: 'R',
        ).toString(),
        contains('&RU=R'),
      );
      // Legacy Domestic/Industrial values still map to Urban/Rural.
      expect(
        BillService.billUri(
          company: lesco,
          referenceNumber: reference,
          category: 'Domestic',
        ).toString(),
        contains('&RU=U'),
      );
      expect(
        BillService.billUri(
          company: lesco,
          referenceNumber: reference,
          category: 'Industrial',
        ).toString(),
        contains('&RU=R'),
      );
    });

    test('keLocal opens the K-Electric portal directly', () {
      expect(
        BillService.billUri(
          company: keLocal,
          referenceNumber: reference,
          category: 'Domestic',
        ).toString(),
        'https://staging.ke.com.pk:24555/',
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
