import 'package:billchecker/models/bill_detail.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _billInfo({
  String consumerName = '',
  String companyName = 'LESCO',
  String consumerNo = '03118311146300',
  String billStatus = 'UNPAID',
  String billingMonth = 'Feb 2026',
  String dueDate = '25-03-2026',
  String payableAmount = '2450',
}) {
  return <String, dynamic>{
    'CompanyName': companyName,
    'ConsumerNo': consumerNo,
    'BillStatus': billStatus,
    'BillingMonth': billingMonth,
    'DueDate': dueDate,
    'PayableAmount': payableAmount,
    'ConsumerName': consumerName,
  };
}

void main() {
  group('BillDetail.fromBillInfo', () {
    test('uses the top level fields when no consumer details are embedded', () {
      final bill = BillDetail.fromBillInfo(_billInfo());

      expect(bill.company, 'LESCO');
      expect(bill.consumerName, 'N/A');
      expect(bill.consumerNumber, '03118311146300');
      expect(bill.status, 'UNPAID');
      expect(bill.billingMonth, 'Feb 2026');
      expect(bill.dueDate, '25-03-2026');
      expect(bill.totalPayable, '2450');
      expect(bill.payableBeforeDueDate, '');
      expect(bill.payableAfterDueDate, '');
      expect(bill.applicableCharges, '');
      expect(bill.fedPayment, '');
    });

    test('prefers the values embedded in the consumer details', () {
      final bill = BillDetail.fromBillInfo(
        _billInfo(
          consumerName:
              'Company|K-Electric;'
              'Consumer No|1234567890;'
              'Consumer Name|Aisha Khan;'
              'Bill Status|PAID;'
              'Billing Month|Feb 2026;'
              'Due Date|02-04-2026;'
              'Payable By Due Date|4100;'
              'Payable After Due Date|4550;'
              'Applicable Charges (PKR)|4100;'
              'FED (PKR)|450;'
              'Total Payment (PKR)|4550',
          companyName: 'unused',
        ),
      );

      expect(bill.company, 'K-Electric');
      expect(bill.consumerName, 'Aisha Khan');
      expect(bill.consumerNumber, '1234567890');
      expect(bill.status, 'PAID');
      expect(bill.billingMonth, 'Feb 2026');
      expect(bill.dueDate, '02-04-2026');
      expect(bill.payableBeforeDueDate, '4100');
      expect(bill.payableAfterDueDate, '4550');
      expect(bill.applicableCharges, '4100');
      expect(bill.fedPayment, '450');
      expect(bill.totalPayable, '4550');
    });

    test('uses a plain top level consumer name', () {
      final bill = BillDetail.fromBillInfo(
        _billInfo(consumerName: 'Aisha Khan'),
      );

      expect(bill.consumerName, 'Aisha Khan');
    });

    test('does not show a details string that has no consumer name', () {
      final bill = BillDetail.fromBillInfo(
        _billInfo(consumerName: 'Company|LESCO;Bill Status|UNPAID'),
      );

      expect(bill.consumerName, 'N/A');
    });

    test('ignores malformed consumer detail fragments', () {
      final bill = BillDetail.fromBillInfo(
        _billInfo(consumerName: 'nodigit;Consumer Name|Ali|extra'),
      );

      expect(bill.consumerName, 'N/A');
    });

    test('falls back to N/A for missing fields', () {
      final bill = BillDetail.fromBillInfo(<String, dynamic>{});

      expect(bill.company, 'N/A');
      expect(bill.consumerName, 'N/A');
      expect(bill.consumerNumber, 'N/A');
      expect(bill.status, 'N/A');
      expect(bill.billingMonth, 'N/A');
      expect(bill.dueDate, 'N/A');
      expect(bill.totalPayable, '0');
    });

    test('coerces numeric bill fields to strings', () {
      final bill = BillDetail.fromBillInfo(<String, dynamic>{
        'CompanyName': 'FESCO',
        'PayableAmount': 2450.5,
        'ConsumerNo': 1234567890,
      });

      expect(bill.company, 'FESCO');
      expect(bill.totalPayable, '2450.5');
      expect(bill.consumerNumber, '1234567890');
    });

    test('maps bill statuses to the badge colours', () {
      BillStatusKind kindFor(String status) =>
          BillDetail.fromBillInfo(_billInfo(billStatus: status)).statusKind;

      expect(kindFor('UNPAID'), BillStatusKind.unpaid);
      expect(kindFor('Paid'), BillStatusKind.paid);
      expect(kindFor('blocked'), BillStatusKind.blocked);
      expect(kindFor('Under Review'), BillStatusKind.other);

      expect(
        BillDetail.fromBillInfo(_billInfo(billStatus: 'unpaid')).statusLabel,
        'UNPAID',
      );
      expect(
        BillDetail.fromBillInfo(_billInfo(billStatus: 'Under Review'))
            .statusLabel,
        'Under Review',
      );
    });
  });
}
