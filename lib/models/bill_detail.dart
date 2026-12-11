/// A bill returned by the bill inquiry service.
///
/// The original app renders a small subset of the returned fields and prefers
/// the values embedded in the consumer details string (a `label|value` list
/// separated by `;`) over the top level ones.
class BillDetail {
  const BillDetail({
    required this.company,
    required this.consumerName,
    required this.consumerNumber,
    required this.status,
    required this.billingMonth,
    required this.dueDate,
    required this.payableBeforeDueDate,
    required this.payableAfterDueDate,
    required this.applicableCharges,
    required this.fedPayment,
    required this.totalPayable,
  });

  factory BillDetail.fromBillInfo(Map<String, dynamic> billInfo) {
    final rawConsumerName = billInfo['ConsumerName'] is String
        ? billInfo['ConsumerName'] as String
        : '';
    final details = _parseConsumerDetails(rawConsumerName);
    // Some responses put the consumer's name directly in ConsumerName instead
    // of the label|value list. Only use it directly when it is not a details
    // string, otherwise a list without a Consumer Name entry would be shown
    // verbatim as the name.
    final plainConsumerName =
        rawConsumerName.contains('|') || rawConsumerName.contains(';')
        ? ''
        : rawConsumerName.trim();

    String firstAvailable(String key, List<String> fallbacks, String orElse) {
      final fromDetails = details[key];
      if (fromDetails != null && fromDetails.isNotEmpty) {
        return fromDetails;
      }
      for (final fallback in fallbacks) {
        final value = billInfo[fallback];
        if (value is String && value.isNotEmpty) {
          return value;
        }
        if (value is num || value is bool) {
          return value.toString();
        }
      }
      return orElse;
    }

    return BillDetail(
      company: firstAvailable('Company', ['CompanyName'], _notAvailable),
      consumerName: firstAvailable(
        'Consumer Name',
        plainConsumerName.isEmpty ? const [] : const ['ConsumerName'],
        _notAvailable,
      ),
      consumerNumber: firstAvailable('Consumer No', [
        'ConsumerNo',
      ], _notAvailable),
      status: firstAvailable('Bill Status', ['BillStatus'], _notAvailable),
      billingMonth: firstAvailable('Billing Month', [
        'BillingMonth',
      ], _notAvailable),
      dueDate: firstAvailable('Due Date', ['DueDate'], _notAvailable),
      payableBeforeDueDate: firstAvailable('Payable By Due Date', const [], ''),
      payableAfterDueDate: firstAvailable(
        'Payable After Due Date',
        const [],
        '',
      ),
      applicableCharges: firstAvailable(
        'Applicable Charges (PKR)',
        const [],
        '',
      ),
      fedPayment: firstAvailable('FED (PKR)', const [], ''),
      totalPayable: firstAvailable('Total Payment (PKR)', [
        'PayableAmount',
      ], '0'),
    );
  }

  static const _notAvailable = 'N/A';

  final String company;
  final String consumerName;
  final String consumerNumber;
  final String status;
  final String billingMonth;
  final String dueDate;
  final String payableBeforeDueDate;
  final String payableAfterDueDate;
  final String applicableCharges;
  final String fedPayment;
  final String totalPayable;

  /// Bill states the inquiry service reports for a consumer.
  static const _unpaidStatus = 'UNPAID';
  static const _paidStatus = 'PAID';
  static const _blockedStatus = 'BLOCKED';

  /// Normalised status used for colour coding the bill status badge.
  BillStatusKind get statusKind {
    switch (status.toUpperCase()) {
      case _unpaidStatus:
        return BillStatusKind.unpaid;
      case _paidStatus:
        return BillStatusKind.paid;
      case _blockedStatus:
        return BillStatusKind.blocked;
      default:
        return BillStatusKind.other;
    }
  }

  /// Label shown inside the status badge.
  String get statusLabel {
    switch (statusKind) {
      case BillStatusKind.unpaid:
        return _unpaidStatus;
      case BillStatusKind.paid:
        return _paidStatus;
      case BillStatusKind.blocked:
        return _blockedStatus;
      case BillStatusKind.other:
        return status;
    }
  }

  static Map<String, String> _parseConsumerDetails(String consumerDetails) {
    final result = <String, String>{};
    if (consumerDetails.isEmpty) {
      return result;
    }

    for (final entry in consumerDetails.split(';')) {
      final parts = entry.split('|');
      if (parts.length == 2) {
        result[parts[0].trim()] = parts[1].trim();
      }
    }
    return result;
  }
}

enum BillStatusKind { unpaid, paid, blocked, other }
