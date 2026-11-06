import '../models/company.dart';

abstract final class BillService {
  static Uri billUri({
    required Company company,
    required String referenceNumber,
    required String category,
  }) {
    final normalizedCategory = category.toLowerCase() == 'industrial'
        ? 'industrial'
        : 'general';

    if (company.isOverseas) {
      return Uri.parse('https://www.hblpay.com/HBLPay/Payment/').replace(
        queryParameters: {'company': company.id, 'reference': referenceNumber},
      );
    }

    if (company.id == 'KESC0001') {
      return Uri.parse('https://www.ke.com.pk/')
          .replace(queryParameters: {'reference': referenceNumber});
    }

    return Uri.parse(
      'https://bill.pitc.com.pk/${company.billCode}/$normalizedCategory',
    ).replace(queryParameters: {'refno': referenceNumber});
  }
}
