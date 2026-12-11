import '../models/company.dart';

abstract final class BillService {
  /// K-Electric's bill portal as hard-coded by the original app
  /// (`ViewBillWebActivityLK`): Pakistan-list taps open this page directly
  /// without a reference-number screen, and the user searches on the
  /// KE website itself.
  static final Uri keDirectUri = Uri.parse('https://staging.ke.com.pk:24555/');

  /// Desktop Safari user agent the original app sets in its K-Electric
  /// (and net-metering) web views.
  static const keUserAgent =
      'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_11_6) AppleWebKit/605.1.15 '
      '(KHTML, like Gecko) Version/11.1.2 Safari/605.1.15';

  /// LESCO's own bill page (the original app never used PITC for LESCO by
  /// default): the reference number is split into batch (first 2 digits),
  /// subdivision (next 5) and the remainder, with an Urban/Rural flag.
  static Uri lescoBillUri({
    required String referenceNumber,
    required bool rural,
  }) {
    final batch = referenceNumber.substring(0, 2);
    final subDiv = referenceNumber.substring(2, 7);
    final rest = referenceNumber.substring(7);
    return Uri.parse('http://www.lesco.gov.pk:36269/BillNew.aspx').replace(
      queryParameters: {
        'BatchNo': batch,
        'SubDiv': subDiv,
        'RefNo': rest,
        'RU': rural ? 'R' : 'U',
      },
    );
  }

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
      return keDirectUri;
    }

    if (company.id == 'LESCO001') {
      // ReferenceScreen passes 'U'/'R' as the category for LESCO; the
      // legacy Domestic/Industrial values map to Urban/Rural.
      final rural = category == 'R' || normalizedCategory == 'industrial';
      return lescoBillUri(referenceNumber: referenceNumber, rural: rural);
    }

    return Uri.parse(
      'https://bill.pitc.com.pk/${company.billCode}/$normalizedCategory',
    ).replace(queryParameters: {'refno': referenceNumber});
  }
}
