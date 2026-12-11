import 'package:billchecker/data/company_data.dart';
import 'package:billchecker/models/bill_detail.dart';
import 'package:billchecker/models/company.dart';
import 'package:billchecker/screens/bill_detail_screen.dart';
import 'package:billchecker/screens/reference_screen.dart';
import 'package:billchecker/services/bill_api_service.dart';
import 'package:billchecker/ui/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, String>{}));

  testWidgets('strips dashes and spaces from a copied reference number', (
    tester,
  ) async {
    final fetcher = _CapturingFetcher();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ReferenceScreen(
          company: const Company(
            id: 'KESC0001',
            name: 'K-ELECTRIC',
            area: 'Pay from outside Pakistan',
            logoAsset: '',
            billCode: 'KESC0001',
            group: CompanyGroup.overseasBill,
          ),
          billFetcher: fetcher,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('reference-number-field')),
      '1234-5678 9012',
    );
    await tester.tap(find.byKey(const Key('get-bill-button')));
    await tester.pumpAndSettle();

    expect(fetcher.referenceNumber, '123456789012');
    expect(find.byType(BillDetailScreen), findsOneWidget);
  });

  Future<void> pumpReferenceScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ReferenceScreen(company: pakistanCompanies.first),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('rejects a reference number that is not all digits', (
    tester,
  ) async {
    await pumpReferenceScreen(tester);

    await tester.enterText(
      find.byKey(const Key('reference-number-field')),
      'abcdefghij',
    );
    await tester.tap(find.byKey(const Key('get-bill-button')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Reference number must be at least 10 digits and contain digits only.',
      ),
      findsOneWidget,
    );
    expect(find.byType(BillDetailScreen), findsNothing);
  });

  testWidgets('a long company name fits the app bar at 320dp and 130%', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(960, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: const ReferenceScreen(
          company: Company(
            id: 'SCO00000',
            name: 'Special Communication Organization',
            area: 'Overseas payment',
            logoAsset: '',
            billCode: 'SCO00000',
            group: CompanyGroup.overseas,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      find.text('Special Communication Organization Bill'),
      findsOneWidget,
    );
  });

  testWidgets('rejects a short numeric reference number', (tester) async {
    await pumpReferenceScreen(tester);

    await tester.enterText(
      find.byKey(const Key('reference-number-field')),
      '12345',
    );
    await tester.tap(find.byKey(const Key('get-bill-button')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Reference number must be at least 10 digits and contain digits only.',
      ),
      findsOneWidget,
    );
  });
}

class _CapturingFetcher implements BillFetcher {
  String? referenceNumber;

  @override
  Future<BillInquiryResult> fetchBill({
    required String companyCode,
    required String referenceNumber,
  }) async {
    this.referenceNumber = referenceNumber;
    return BillInquirySuccess(
      BillDetail.fromBillInfo(<String, dynamic>{
        'CompanyName': 'K-Electric',
        'ConsumerNo': referenceNumber,
        'ConsumerName': 'Consumer Name|Aisha Khan;Bill Status|UNPAID',
        'BillStatus': 'UNPAID',
        'BillingMonth': 'February 2026',
        'DueDate': '25-03-2026',
        'PayableAmount': '2450',
      }),
    );
  }
}
