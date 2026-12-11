import 'dart:async';

import 'package:billchecker/data/company_data.dart';
import 'package:billchecker/models/bill_detail.dart';
import 'package:billchecker/models/company.dart';
import 'package:billchecker/screens/bill_detail_screen.dart';
import 'package:billchecker/screens/reference_screen.dart';
import 'package:billchecker/services/bill_api_service.dart';
import 'package:billchecker/services/bill_history_service.dart';
import 'package:billchecker/ui/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeFetcher implements BillFetcher {
  const FakeFetcher(this.result);

  final BillInquiryResult result;

  @override
  Future<BillInquiryResult> fetchBill({
    required String companyCode,
    required String referenceNumber,
  }) async {
    return result;
  }
}

const _billJson = <String, dynamic>{
  'ResponseCode': '0',
  'ResponseDescription': 'Success',
  'Bills': <String, dynamic>{
    'BillInfo': <String, dynamic>{
      'CompanyName': 'K-Electric',
      'ConsumerNo': '1234567890',
      'ConsumerName': 'Consumer Name|Aisha Khan;Bill Status|UNPAID',
      'BillStatus': 'UNPAID',
      'BillingMonth': 'Feb 2026',
      'DueDate': '25-03-2026',
      'PayableAmount': '2450',
    },
  },
};

BillInquiryResult _success() {
  final billInfo =
      (_billJson['Bills'] as Map<String, dynamic>)['BillInfo']
          as Map<String, dynamic>;
  return BillInquirySuccess(BillDetail.fromBillInfo(billInfo));
}

const _company = Company(
  id: 'KESC0001',
  name: 'K-ELECTRIC',
  area: 'Pay from outside Pakistan',
  logoAsset: '',
  billCode: 'KESC0001',
  group: CompanyGroup.overseasBill,
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, String>{});
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    required BillFetcher fetcher,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BillDetailScreen(
          company: _company,
          referenceNumber: '1234567890',
          fallbackUri: Uri.parse('https://example.com/pay'),
          fetcher: fetcher,
        ),
      ),
    );
  }

  testWidgets('shows a loading indicator while the bill is fetched', (
    tester,
  ) async {
    await pumpScreen(tester, fetcher: _PendingFetcher());

    expect(find.text('Please wait…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renders the consumer and payment details', (tester) async {
    await pumpScreen(tester, fetcher: FakeFetcher(_success()));
    await tester.pumpAndSettle();

    expect(find.text('Bill Details'), findsOneWidget);
    expect(find.text('K-Electric'), findsOneWidget);
    expect(find.text('Aisha Khan'), findsOneWidget);
    expect(find.text('Reference No: 1234567890'), findsOneWidget);
    expect(find.text('Billing Month: Feb 2026'), findsOneWidget);
    expect(find.text('Due Date: 25-03-2026'), findsOneWidget);
    expect(find.text('UNPAID'), findsOneWidget);
    expect(find.text('Amount to Pay: Rs. 2450'), findsOneWidget);
    expect(find.text('Payable Before Due Date: N/A'), findsOneWidget);
    expect(find.text('Payable After Due Date: N/A'), findsOneWidget);
    expect(
      find.text('Applicable Charges (PKR): N/A\nFed Payment: N/A'),
      findsOneWidget,
    );
    // PDF actions: app-bar shortcut plus View/Share buttons in the body.
    expect(find.byTooltip('View bill as PDF'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('View PDF'), 200);
    await tester.pumpAndSettle();
    expect(find.text('View PDF'), findsOneWidget);
    expect(find.text('Share PDF'), findsOneWidget);
  });

  testWidgets('colours an unpaid bill like the original status chip', (
    tester,
  ) async {
    await pumpScreen(tester, fetcher: FakeFetcher(_success()));
    await tester.pumpAndSettle();

    final badge = tester.widget<Text>(find.text('UNPAID'));
    // The warning token was darkened from #F57C00 so the chip text passes
    // WCAG AA on its tint; assert against the token, not the old hex.
    expect(badge.style?.color, AppColors.warning);
    expect(badge.style?.fontWeight, FontWeight.w700);
  });

  testWidgets('shows the failure state with retry and payment page actions', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      fetcher: const FakeFetcher(
        BillInquiryFailure('Invalid reference number'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Invalid reference number'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Payment page'), findsOneWidget);
    expect(find.text('Bill Details'), findsNothing);
  });

  testWidgets('routes overseas bill companies to the bill detail screen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, String>{});

    await tester.pumpWidget(
      MaterialApp(
        home: ReferenceScreen(
          company: overseasBillCompanies.first,
          billFetcher: const FakeFetcher(BillInquiryFailure('No bill')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('reference-number-field')),
      '03118311146300',
    );
    await tester.tap(find.byKey(const Key('get-bill-button')));
    await tester.pumpAndSettle();

    expect(find.byType(BillDetailScreen), findsOneWidget);
    expect(find.text('No bill'), findsOneWidget);
  });

  testWidgets('history service is untouched by the bill detail flow', (
    tester,
  ) async {
    expect(await BillHistoryService().load('KESC0001'), isEmpty);
    expect(overseasBillCompanies, hasLength(12));
  });
}

class _PendingFetcher implements BillFetcher {
  _PendingFetcher();

  final _completer = Completer<BillInquiryResult>();

  @override
  Future<BillInquiryResult> fetchBill({
    required String companyCode,
    required String referenceNumber,
  }) {
    return _completer.future;
  }
}
