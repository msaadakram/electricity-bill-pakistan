enum CompanyGroup {
  /// Distribution companies whose bills are shown on the PITC bill pages.
  pakistan,

  /// Water and internet companies payable through the HBLPay payment page.
  overseas,

  /// Electricity companies payable from outside Pakistan through the HBLPay
  /// bill inquiry service.
  overseasBill,
}

class Company {
  const Company({
    required this.id,
    required this.name,
    required this.area,
    required this.logoAsset,
    required this.billCode,
    this.sampleReference = '',
    this.group = CompanyGroup.pakistan,
  });

  final String id;
  final String name;
  final String area;
  final String logoAsset;
  final String billCode;
  final String sampleReference;
  final CompanyGroup group;

  bool get isPakistan => group == CompanyGroup.pakistan;

  bool get isOverseas => !isPakistan;

  /// Companies whose bills are requested from the bill inquiry service instead
  /// of a utility web page. Only the overseas electricity companies support
  /// inquiry; the overseas water and internet companies open the payment
  /// page directly.
  bool get usesBillInquiryApi => group == CompanyGroup.overseasBill;

  /// Key used to store saved reference numbers.
  ///
  /// Several companies share an ID across the local and overseas lists (the
  /// inquiry service uses the local utility code for overseas payments), so
  /// the group is included to keep their history separate. Pakistan keeps the
  /// plain ID so existing saved references remain available.
  String get historyKey => isPakistan ? id : '${group.name}:$id';
}
